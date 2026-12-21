#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_OUTPUT:?GITHUB_OUTPUT must be set}"

ignore_ios_release=false
while (($#)); do
    case "$1" in
        --ignore-ios-release)
            ignore_ios_release=true
            ;;
        *)
            echo "error: unknown argument: $1" >&2
            exit 2
            ;;
    esac
    shift
done

upstream_api="https://api.github.com/repos/CleverRaven/Cataclysm-DDA/releases?per_page=100"
api_headers=(-H "X-GitHub-Api-Version: 2022-11-28")
if [[ -n "${GH_TOKEN:-}" ]]; then
    api_headers+=(-H "Authorization: Bearer $GH_TOKEN")
fi
source cdda.env
release_json="$(curl -fsSL "${api_headers[@]}" "$upstream_api")"
release="$(jq -c '[.[] | select(.draft == false and (.tag_name | test("^cdda-experimental-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{4}$")))][0] // empty' <<<"$release_json")"
if [[ -z "$release" ]]; then
    echo "error: no published cdda-experimental release was found" >&2
    exit 1
fi

ref="$(jq -r '.tag_name' <<<"$release")"
version="${ref#cdda-experimental-}"
translations_name="cdda-translations-$version.tar.gz"
translations_asset="$(jq -c --arg name "$translations_name" '[.assets[]? | select(.name == $name)][0] // empty' <<<"$release")"
translations_digest=""
translations_available=false
if [[ -n "$translations_asset" ]]; then
    translations_digest="$(jq -r '.digest // empty' <<<"$translations_asset")"
    if [[ "$translations_digest" =~ ^sha256:[0-9a-f]{64}$ ]]; then
        translations_digest="${translations_digest#sha256:}"
        translations_available=true
    fi
fi
{
    echo "translations_available=$translations_available"
    echo "translations_sha256=$translations_digest"
} >> "$GITHUB_OUTPUT"

if [[ "$translations_available" != "true" ]]; then
    echo "should_build=false" >> "$GITHUB_OUTPUT"
    echo "upstream_ref=$ref" >> "$GITHUB_OUTPUT"
    echo "No verified upstream translation archive found for $ref; skipping build."
    exit 0
fi

releases_api="https://api.github.com/repos/$GITHUB_REPOSITORY/releases?per_page=100"
if [[ "$CDDA_REF" == "$ref" && "$ignore_ios_release" != "true" ]]; then
    page=1
    published=false
    while true; do
        published_releases="$(curl -fsSL "${api_headers[@]}" "${releases_api}&page=$page")"
        if jq -e --arg ref "$ref" 'any(.[]; .draft == false and .name == $ref)' \
            <<<"$published_releases" >/dev/null; then
            published=true
            break
        fi
        release_count="$(jq 'length' <<<"$published_releases")"
        if (( release_count < 100 )); then
            break
        fi
        ((page += 1))
    done
    if [[ "$published" == "true" ]]; then
        echo "Upstream $ref is already pinned and has a published iOS release; skipping."
        echo "should_build=false" >> "$GITHUB_OUTPUT"
        echo "upstream_ref=$ref" >> "$GITHUB_OUTPUT"
        exit 0
    fi
    echo "Upstream $ref is pinned but its iOS release is missing; rebuilding."
fi

tag_refs="$(git ls-remote https://github.com/CleverRaven/Cataclysm-DDA.git "refs/tags/$ref" "refs/tags/$ref^{}")"
commit="$(awk '$2 ~ /\^\{\}$/ { print $1; exit }' <<<"$tag_refs")"
if [[ -z "$commit" ]]; then
    commit="$(awk -v ref="refs/tags/$ref" '$2 == ref { print $1; exit }' <<<"$tag_refs")"
fi
if [[ ! "$commit" =~ ^[0-9a-f]{40}$ ]]; then
    echo "error: could not resolve upstream tag $ref to a commit" >&2
    exit 1
fi

{
    echo "should_build=true"
    echo "upstream_ref=$ref"
    echo "upstream_commit=$commit"
} >> "$GITHUB_OUTPUT"
echo "A new upstream release is ready: $ref ($commit)."

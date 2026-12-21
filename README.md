# Cataclysm: Dark Days Ahead for iOS

An unofficial iPhone and iPad port. Install the latest IPA from
[Releases](../../releases) using [AltStore](https://altstore.io/) or [Sideloadly](https://sideloadly.io/).

Upstream: [CleverRaven/CataclysmDDA](https://github.com/CleverRaven/Cataclysm-DDA)

<table>
  <tr>
    <td width="33.33%">
      <img src="https://github.com/user-attachments/assets/0f660bfe-07d6-40ca-acd8-3ad61e96b919" alt="Screenshot 1" />
    </td>
    <td width="33.33%">
      <img src="https://github.com/user-attachments/assets/70a1140a-829b-49f4-a99d-589a44c8219b" alt="Screenshot 2" />
    </td>
    <td width="33.33%">
      <img src="https://github.com/user-attachments/assets/73c6b8d2-ebf0-4bb3-982d-7f32ee66a42b" alt="Screenshot 3" />
    </td>
  </tr>
</table>

## Installing
There is no App Store release. Install the app with your own Apple ID:

1. Download the unsigned IPA from the [Releases](../../releases) page, or the
   **Cataclysm-unsigned-ipa** artifact from a successful run of the
   [iOS workflow](../../actions/workflows/ios.yml) (unzip it to get
   `Cataclysm-...-unsigned.ipa`).
2. Sign and install it with a sideloading tool such as [AltStore](https://altstore.io/) or
   [Sideloadly](https://sideloadly.io/). With a free Apple ID the signature lasts 7 days,
   after which the tool has to refresh it; your saves are kept.

## Controls & Gestures

| Gesture | Effect |
|---|---|
| Tap | Wait a turn (`.`) in game, confirm in menus |
| Double tap | Escape / back |
| Swipe, or touch and hold then slide | Move or scroll in that direction; holding repeats, like a virtual joystick |
| Two-finger tap | Inventory (`i`) |
| Two-finger swipe | Wide-move keys (`H` `J` `K` `L`), e.g. to pan the view while looking around |
| Pinch | Zoom in and out |
| Three-finger tap | Show or hide the shortcut bar |
| Three-finger swipe | Tab, back-tab, page up and page down |
| Shortcut bar | Context-sensitive keys along the bottom edge; flick one upward to remove it |
| Vehicle controls | On-screen 8-direction D-pad while driving |
| ⌨ button | Tap to show or hide the keyboard, touch and hold to show or hide the shortcut bar |
## Build
> **iOS Build:**
> [iOS workflow](https://github.com/tranducvuong03/Cataclysm-IOS-Experimental/actions/workflows/ios.yml).
> To rebuild the latest pinned version, run the workflow manually and enable **Rebuild latest upstream version**.

> **Android Build (support d-pad):**
> [Android workflow](https://github.com/tranducvuong03/Cataclysm-DDA-iOS/actions/workflows/android.yml).
> Android builds also run automatically for upstream updates and pushes to `main`.

The workflows check the latest upstream experimental release before scheduled
builds. Tilesets are composed from the source repository used by upstream,
[`I-am-Erk/CDDA-Tilesets`](https://github.com/I-am-Erk/CDDA-Tilesets), rather
than extracted from a Windows game build.

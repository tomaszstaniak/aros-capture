# AROS Capture

Screenshots and annotations for AROS. Select an area or capture a screen, add arrows, shapes or freehand marks, then save as PNG, copy to the clipboard or drag the image into a Wanderer drawer.

## Download

| Your system | AROS Capture 0.1.2 |
|---|---|
| PC, x86_64 ABIv1 (mainline AROS), nightly build of 24 November 2026 or later | [ZIP, revision 4](https://github.com/tomaszstaniak/aros-capture/releases/download/v0.1.2-r4/AROSCapture-0.1.2-r4-aros-x86_64-abiv1-pc.zip) |
| PC, x86_64 ABIv11 | [ZIP, revision 3](https://github.com/tomaszstaniak/aros-capture/releases/download/v0.1.2-r3/AROSCapture-0.1.2-r3-aros-x86_64-abiv11-pc.zip) |
| Raspberry Pi, AArch64 ABIv1, nightly build of 24 November 2026 or later | [ZIP, revision 3](https://github.com/tomaszstaniak/aros-capture/releases/download/v0.1.2-r3/AROSCapture-0.1.2-r3-aros-aarch64-abiv1-raspi.zip) |

The program is the same in all three. ABIv1 and ABIv11 programs do not run on each other's systems.

## Install

Unpack the archive and copy the `AROSCapture` drawer wherever you keep your applications. Keep its contents together.

## Use

Open AROS Capture and select an area. The editor lets you annotate, save or copy the image. Screenshots go to `SYS:Pictures/Captures`; choose another folder in Settings.

From the Shell:

```text
AROSCapture SCREEN
AROSCapture REGION
AROSCapture SCREEN DELAY=5
```

With [Dockbar](https://github.com/tomaszstaniak/aros-dockbar) 0.6.0 or newer, open `Add to Dockbar` to add a widget with capture actions and a shortcut to your screenshots. Dockbar is optional. Other docks can launch AROS Capture as a normal application.

Captures contain one AROS screen and omit the mouse pointer. On ABIv1 systems (mainline AROS, including Raspberry Pi), translucent windows are omitted from the image.

See the [user guide](docs/usage.md) for keyboard shortcuts and Shell options. Build instructions are in the [development guide](docs/development.md).

## Licence

[MIT](LICENSE). [Tabler Icons](https://github.com/tabler/tabler-icons) and bundled libraries retain their own licences; see `NOTICES` in the download.

# IslandRadiusFix8

Caps the corner radius of the expanded Dynamic Island so it stays a
rounded rectangle instead of a capsule, on devices without a hardware
island (e.g. iPhone 8 with [VisibleIsland](https://github.com/ethxnn88/visibleisland)).

| Before | After |
| --- | --- |
| ![Before](docs/before.png) | ![After](docs/after.png) |

## Why

SpringBoard's SystemAperture sets the expanded presentation's corner
radius to half its height. On island hardware that is capped at about
44 pt, but on an iPhone 8 (iOS 16.7.11) the expanded presentation is
352x203.5 pt with a corner radius of 101.75 pt — a capsule.

The compact presentation has the opposite problem: the curtain view
behind the pill gets a corner radius of -11.33 pt (the negative of
its y origin), which renders as square corners whenever nothing is
playing.

This tweak hooks `-[CALayer setCornerRadius:]` in SpringBoard and
clamps the radius for the views that make up the aperture
presentation (the container, its content view, the backdrop/keyline
views, the gain map views and the curtain, plus plain UIViews under
the aperture window): capped at the configured maximum when
expanded, and raised to half the view height when negative.
Clamping at set time, inside the layout flow, is essential:
rewriting the radius from outside afterwards crashes SpringBoard
(verified with Frida).

## Settings

Settings → IslandRadiusFix8:

- **Enabled** — turn the tweak on or off.
- **Fix Square Compact Island** — raise the compact curtain's
  negative corner radius to half its height so the idle island stays
  a pill instead of a square. On by default.
- **Corner Radius Cap** — 0–80 pt, default 44. Changes apply the next
  time the island expands; no respring needed. Values below about 18
  also affect the compact pill.

## Install

Download the `.deb` for your jailbreak from
[Releases](https://github.com/satoshiinu2/IslandRadiusFix8/releases)
(`iphoneos-arm64` for rootless, `iphoneos-arm` for rootful) and
install it with your package manager. Requires a tweak that enables
the Dynamic Island on your device, such as VisibleIsland.

## Build

```sh
./build.sh
```

Builds rootless (`iphoneos-arm64`) and rootful (`iphoneos-arm`)
packages into `packages/`. Requires [Theos](https://theos.dev).

## Development

Developed with AI assistance (Muse). The root cause was found by
inspecting SpringBoard's view hierarchy with Frida on a real iPhone 8:
the expanded island's corner radius was set to half its height,
turning it into a capsule. Implementation and packaging were done in
collaboration with the AI, and the result was tested on-device.

## License

MIT

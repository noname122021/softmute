# SoftMute

Minimal jailbreak tweak that ignores a broken hardware mute switch and moves silent mode to Settings.

## Compatibility
- **Tested on:** iPhone 4 (`iPhone3,1`), iOS 6.1.3
- **Target:** iOS 4.3 – 7.x (`armv7`)
- **Requires:** MobileSubstrate, PreferenceLoader

## Usage
Open **Settings → SoftMute**:
- **Ignore Hardware Switch** — ignores physical mute switch events (enabled by default).
- **Silent Mode** — software ringer mute toggle (off by default).

## Build
Built with [meow](https://github.com/sqmrak/meow):
```bash
MEOW_TC=/usr/bin THEOS=/path/to/theos MEOW_SDK_ARMV7=/path/to/iPhoneOS6.1.sdk meow build
```

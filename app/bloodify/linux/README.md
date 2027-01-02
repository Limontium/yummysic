# Yummysic on Linux

Linux integration

| | |
| --- | --- |
| `app/bloodify/linux` | media keys (MPRIS), the icon in the tray, folders, the clipboard, fonts for other scripts |
| `sound/linux` | the speaker and Soloist's sound (PipeWire), WAV, FLAC and MP3 |
| `librespot/linux` | HTTPS and WebSockets (libcurl), the sign-in (Secret Service, or a file only you can read) |
| `soloist/linux` | runs Spotify's Soloist |
| `visuals/linux` | the visuals, with WebGPU on Vulkan |

## What it needs

The x86_64 release includes wgpu-native and the app fonts. Fontconfig also needs a system sans-serif font to initialize the renderer. The Arch package installs DejaVu Sans for this fallback. The portable build needs the system libraries listed in [the package recipe](../../../packaging/arch/PKGBUILD.in), a working Vulkan driver and a desktop session. The compiler and headers below are for source builds.

x86-64, Wayland or X11, a Vulkan driver, PipeWire with WirePlumber, and [wgpu-native](https://github.com/gfx-rs/wgpu-native) 29. `zenity` or `kdialog` chooses folders; `wl-clipboard`, `xclip` or `xsel` copies.

Arch:

```
sudo pacman -S --needed clang lld pkgconf curl pipewire wireplumber libsecret glib2 wayland libxkbcommon libxcb freetype2 harfbuzz fontconfig dbus vulkan-icd-loader zenity wl-clipboard
yay -S wgpu-native
```

Ubuntu 24.04:

```
sudo apt install clang-19 lld-19 pkg-config libcurl4-openssl-dev libpipewire-0.3-dev libsecret-1-dev libglib2.0-dev libwayland-dev libxkbcommon-dev libxcb1-dev libxcb-randr0-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev libdbus-1-dev mesa-vulkan-drivers zenity wl-clipboard
```

Clang has to be 19 or later, so say `export BLOOD_REAL_CC=clang-19` before you build. There wgpu-native comes from [its releases](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1): unpack `wgpu-linux-x86_64-release.zip` into `/usr/local` and run `sudo ldconfig`.

## Build

With Blood 0.0.23:

```
source env-linux.sh
blood pkg fetch
app/bloodify/build-linux.sh    # makes out/yummysic-linux
out/yummysic-linux/yummysic
```

`env-linux.sh` puts a small script before clang: Clang 23 no longer takes a kind of assembly that Blood's window toolkit uses.

For the menu of your desktop, put `yummysic` on your `PATH` and copy `yummysic.desktop` to `~/.local/share/applications` and `yummysic.png` to `~/.local/share/icons/hicolor/512x512/apps`.

## Release packaging

Run `scripts/package-linux.sh` from a committed checkout after fetching Blood packages. Set `WGPU_LIB` to the x86_64 shared object from the pinned wgpu-native v29.0.1.1 release if it is outside /usr/local/lib. On Arch run `scripts/package-linux.sh --arch` as a regular user with base-devel installed to include the pacman package. Files are written to `out/release`. The archive contains a BUILD file with the version and commit. Run `sha256sum -c SHA256SUMS` from the output directory.

## Tests

```
blood test app/bloodify app/wire
blood test librespot soloist sound vorbis    # sound needs ffmpeg
blood test visuals --timeout 300
soloist/fake/test.sh
```

## MPRIS artwork

The player publishes a local file URI in `mpris:artUrl` once the cover is cached. Embedded artwork is saved in the covers cache in its original encoded format. Changing tracks clears the previous URI immediately. A late worker result cannot replace the current track’s artwork.

Run the metadata test from the repository root. It uses temporary files and does not require a running D-Bus session.

```bash
clang -std=c17 -ffunction-sections -fdata-sections -Wl,--gc-sections \
  app/bloodify/linux/mpris_test.c $(pkg-config --cflags --libs gio-2.0 fontconfig) \
  -o /tmp/yummysic-mpris-test
/tmp/yummysic-mpris-test
```

## The tray

Where the desktop has a tray (StatusNotifierItem), closing the window puts Yummysic there and the music plays on. A click on the icon brings the window back, its menu has Quit, and Settings turns this off. Without a tray, closing the window ends Yummysic.

## Where it keeps things

The Bloodify directory names and keyring service IDs are retained for upgrades. The launcher, desktop entry and MPRIS name are now `yummysic`. Quit the old player before opening the new one.

- Settings and the library's last state: `$XDG_DATA_HOME/bloodify`, usually `~/.local/share/bloodify`
- Covers and heard songs: `$XDG_CACHE_HOME/bloodify`, usually `~/.cache/bloodify`

## Credential storage

Choose storage when signing in to Spotify or adding a Soloist key. The system keyring uses Secret Service. If it is unavailable, choose session-only storage or explicitly allow a local unencrypted file with mode 0600. The setting is remembered. Session-only credentials stay in memory and disappear when Yummysic exits. While Soloist runs in session-only mode, its helper data lives in a private directory on `/dev/shm`. Yummysic removes that directory on normal exit.

Existing fallback files can migrate to the keyring when Secret Service becomes available. The file is removed after the keyring confirms the write. Sign out clears the credential stores and Soloist pairing. Yummysic reports when it cannot confirm removal, for example when it cannot reach the keyring.

## What is missing

- AAC, ALAC and AIFF files don't play, and are left out of the list.
- Media keys show no cover.
- Soloist for Linux is downloaded over HTTPS without a separate publisher signature.

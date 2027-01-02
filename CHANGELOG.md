# Yummysic 0.3.4

- Added a shell installer for x86_64 Arch, Omarchy, Ubuntu 24.04 or newer, and Fedora. The same script installs or updates the latest stable build and verifies its SHA256 checksum.
- The Ubuntu and Fedora installer uses the prebuilt portable archive and adds a desktop entry. The app is installed under your home directory.

## Install or upgrade

Quit Yummysic before upgrading. [Download the installer](https://raw.githubusercontent.com/Limontium/yummysic/v0.3.4/scripts/install.sh), then run:

```sh
sh install.sh
```

For manual installation, verify the release assets with `sha256sum --ignore-missing -c SHA256SUMS`. On Arch or Omarchy, run `sudo pacman -U ./yummysic-omarchy-0.3.4-1-x86_64.pkg.tar.zst`. For the portable build, extract `yummysic-0.3.4-x86_64.tar.gz` and run `./yummysic/start`.

# Yummysic 0.3.3

- Choose where to keep Spotify credentials and the Soloist key: the system keyring, this session only, or an explicitly selected local file. Sign-out clears saved credentials and reports when the keyring cannot confirm removal.
- The Omarchy package installs DejaVu Sans so the renderer can start on a system without a sans-serif font.
- Removed the unused desktop shader worker. Album Art and the web panel remain available.

## Upgrade

Quit Yummysic from the tray. Verify the downloaded package before installing.

```bash
sha256sum --ignore-missing -c SHA256SUMS
sudo pacman -U ./yummysic-omarchy-0.3.3-1-x86_64.pkg.tar.zst
```

For the portable build, extract `yummysic-0.3.3-x86_64.tar.gz` and run `./yummysic/start`.

# Yummysic 0.3.2

- On exit, Yummysic saves the latest queue, playback position and volume after pending checkpoints finish. If the final write fails, the previous playback checkpoint is kept.

## Upgrade

Quit Yummysic from the tray. Verify the downloaded package before installing.

```bash
sha256sum --ignore-missing -c SHA256SUMS
sudo pacman -U ./yummysic-omarchy-0.3.2-1-x86_64.pkg.tar.zst
```

For the portable build, extract `yummysic-0.3.2-x86_64.tar.gz` and run `./yummysic/start`.

# Yummysic 0.3.1

- MPRIS now publishes artwork from the local cache and clears the previous cover when the track changes.
- F11 toggles fullscreen. Shortcut hints use Linux key names.
- Removed unused macOS window and playback hooks and simplified Linux resize handling.

## Upgrade

Quit Yummysic from the tray. Verify the downloaded package before installing.

```bash
sha256sum --ignore-missing -c SHA256SUMS
sudo pacman -U ./yummysic-omarchy-0.3.1-1-x86_64.pkg.tar.zst
```

For the portable build, extract `yummysic-0.3.1-x86_64.tar.gz` and run `./yummysic/start`.

# Yummysic 0.3.0

- If Soloist restarts during a Spotify Connect session, Yummysic waits for Spotify to restore playback. It keeps the last known position while waiting, then refreshes the shared queue from Spotify. Resume preserves the shared playback context.
- GitHub Actions now tests the tagged commit, packages the same executable for Linux and Omarchy, verifies the files and prepares a draft release for manual publication.

## Upgrade

Quit Yummysic from the tray. Download the package and SHA256SUMS from the same release. Check that the package is listed as OK before installing.

```bash
sha256sum --ignore-missing -c SHA256SUMS
sudo pacman -U ./yummysic-omarchy-0.3.0-1-x86_64.pkg.tar.zst
```

For the portable build, extract `yummysic-0.3.0-x86_64.tar.gz` and run `./yummysic/start`.

# Yummysic 0.2.6

- Graphite brings a nearly black library and silver controls. Album Art retains its cover colors.
- Synchronized lyrics highlight the whole current line when the source provides line timestamps. Word and syllable markers enable the progressive highlight.
- Spotify Connect follows the active queue across Yummysic and the phone. Starting a Spotify playlist sends its playback context. Shuffle on a shared queue is handled by Spotify.
- If Spotify cannot confirm a requested queue, Yummysic reports it and retains the available playback fallback.

Quit Yummysic before upgrading. The Arch/Omarchy package is `yummysic-omarchy-0.2.6-5-x86_64.pkg.tar.zst`. Verify it with `SHA256SUMS` before installing with `pacman -U`. The portable Linux archive starts with `./yummysic/start`.
# Yummysic 0.2.5

First Linux release of Yummysic, an independent fork of Bloodify.

- A new bitten-disc icon, midnight palette and blue-to-pink playback progress.
- Press **V** for Album Art, **L** for lyrics and **O** for track timing in Album Art. Current and adjacent lines stay sharp. Upcoming lines blur progressively.
- Detailed timing from Better Lyrics and QQ, with Spotify fallback. The last successful source and timing adjustment are remembered per track. Local files support embedded Enhanced LRC and millisecond ID3 SYLT fragments.
- An x86_64 Arch/Omarchy package and Linux archive built from the same commit, with fonts, licenses, a launcher and wgpu-native 29.

## Upgrade

Quit Bloodify from the tray first. Download the package and SHA256SUMS from the same release. Run these commands in the download directory.

```bash
sha256sum --ignore-missing -c SHA256SUMS
sudo pacman -U ./yummysic-omarchy-0.2.5-1-x86_64.pkg.tar.zst
yummysic
```

Accept replacement of bloodify-omarchy when prompted. Existing Bloodify data directories and keyring entries are reused. Change any custom launch shortcuts to yummysic and playerctl selectors to yummysic.

For the archive, extract yummysic-0.2.5-x86_64.tar.gz and run ./yummysic/start. Both builds require a compatible Linux x86_64 runtime, Vulkan, PipeWire and WirePlumber. See the [Linux guide](https://github.com/Limontium/yummysic/blob/v0.2.5/app/bloodify/linux/README.md).

## Privacy and limitations

Automatic lyrics are enabled by default. Opening synchronized lyrics for Spotify tracks sends the title, artist, album and duration to Better Lyrics, including its QQ endpoint. Click **Auto on** to disable future automatic requests. Lyrics may be unavailable or belong to another version. Local files never use external lyrics lookup.

Spotify playback requires Premium and may be restricted for some accounts. Yummysic is independent of Spotify. Hardware performance and installation on a fresh Omarchy system still need broader testing.

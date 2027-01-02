#!/bin/sh
# Install or update the latest stable Yummysic release for x86_64 Linux.
set -eu

fail() {
    printf 'Yummysic: %s\n' "$*" >&2
    exit 1
}

as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    else
        command -v sudo >/dev/null 2>&1 || fail 'sudo is required to install system packages.'
        sudo "$@"
    fi
}

fetch() {
    curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 \
        --proto '=https' --proto-redir '=https' "$@"
}

find_asset() {
    manifest_entry=$(awk -v prefix="$1" -v format="$2" '
        index($2, prefix) == 1 {
            suffix = substr($2, length(prefix) + 1)
            if ((format == "arch" && suffix ~ /^[0-9]+([.][0-9]+)?-x86_64[.]pkg[.]tar[.]zst$/) ||
                (format == "portable" && suffix == "-x86_64.tar.gz")) {
                if (length($1) != 64 || $1 ~ /[^0-9a-fA-F]/) exit 1
                entry = $1 "  " $2
                count++
            }
        }
        END { if (count != 1) exit 1; print entry }
    ' "$work/SHA256SUMS") || fail 'The release does not list exactly one valid checksum for this package.'
    asset=${manifest_entry##* }
}

download_verified() {
    fetch --output "$work/$asset" "$downloads/$asset"
    (cd "$work" && printf '%s\n' "$manifest_entry" | sha256sum --strict -c -)
}

install_arch() {
    find_asset "yummysic-omarchy-$version-" arch
    package_version=${asset#yummysic-omarchy-}
    package_version=${package_version%-x86_64.pkg.tar.zst}
    if installed=$(pacman -Q yummysic-omarchy 2>/dev/null); then
        if [ "$(vercmp "${installed#* }" "$package_version")" -ge 0 ]; then
            printf '%s is already up to date.\n' "$installed"
            return
        fi
    fi
    download_verified
    as_root pacman -U "$work/$asset"
}

install_dependencies() {
    case $platform in
        ubuntu)
            set -- fontconfig libglib2.0-0t64 libwayland-client0 libxkbcommon0 libxcb1 \
                libxcb-randr0 libharfbuzz0b libfreetype6 libpipewire-0.3-0t64 libcurl4t64 \
                libsecret-1-0 libvulkan1 mesa-vulkan-drivers fonts-dejavu-core pipewire wireplumber xdg-utils
            for dependency do
                if [ "$(dpkg-query -W -f='${db:Status-Status}' "$dependency" 2>/dev/null || true)" != installed ]; then
                    as_root apt-get update
                    as_root apt-get install --no-install-recommends "$@"
                    return
                fi
            done
            ;;
        fedora)
            set -- fontconfig glib2 'libwayland-client.so.0()(64bit)' libxkbcommon libxcb \
                harfbuzz freetype pipewire-libs 'libcurl.so.4()(64bit)' libsecret vulkan-loader \
                mesa-vulkan-drivers dejavu-sans-fonts pipewire wireplumber xdg-utils
            for dependency do
                if ! rpm -q --whatprovides "$dependency" >/dev/null 2>&1; then
                    as_root dnf --setopt=install_weak_deps=False install "$@"
                    return
                fi
            done
            ;;
    esac
}

install_portable() {
    [ "$(id -u)" -ne 0 ] || fail 'Run this script as your desktop user. It requests sudo for dependencies.'
    data_home=${XDG_DATA_HOME:-$HOME/.local/share}
    install_dir="$data_home/yummysic-install"
    bin="$HOME/.local/bin/yummysic"
    desktop="$data_home/applications/yummysic.desktop"
    [ ! -e "$bin" ] && [ ! -L "$bin" ] ||
        [ "$(readlink "$bin" || true)" = "$install_dir/current/start" ] ||
        fail "Move the existing launcher at $bin before installing."
    if [ -e "$desktop" ] || [ -L "$desktop" ]; then
        [ ! -L "$desktop" ] && grep -qx 'X-Yummysic-Installer=true' "$desktop" ||
            fail "Move the existing desktop entry at $desktop before installing."
    fi
    if [ -r "$install_dir/current/BUILD" ]; then
        IFS= read -r installed < "$install_dir/current/BUILD"
        if [ "$installed" = "$version" ] ||
            [ "$(printf '%s\n' "$installed" "$version" | sort -V | tail -n 1)" = "$installed" ]; then
            printf 'Yummysic %s is already up to date.\n' "$installed"
            return
        fi
    fi

    find_asset "yummysic-$version" portable
    download_verified
    install_dependencies
    mkdir -p "$install_dir" "$HOME/.local/bin" "$data_home/applications"
    portable_stage=$(mktemp -d "$install_dir/.stage.XXXXXX")
    tar -xzf "$work/$asset" --no-same-owner -C "$portable_stage"
    bundle="$portable_stage/yummysic"
    [ -x "$bundle/start" ] && [ -x "$bundle/yummysic" ] && [ -r "$bundle/yummysic.desktop" ] ||
        fail 'The release archive is missing the application or its launchers.'
    IFS= read -r built < "$bundle/BUILD"
    [ "$built" = "$version" ] || fail 'The archive BUILD version does not match the release.'
    dependencies=$(LC_ALL=C LD_LIBRARY_PATH="$bundle" ldd "$bundle/yummysic" 2>&1) ||
        fail "The release executable is incompatible with this system: $dependencies"
    if printf '%s\n' "$dependencies" | grep -q 'not found'; then
        fail "The release executable has missing dependencies: $dependencies"
    fi

    launcher=$(printf '%s' "$bin" | sed 's/[%]/%%/g; s/[\\`"$]/\\\\&/g')
    YUMMYSIC_DESKTOP_EXEC=$launcher YUMMYSIC_DESKTOP_ICON="$install_dir/current/yummysic.png" awk '
        /^Exec=/ { print "Exec=\"" ENVIRON["YUMMYSIC_DESKTOP_EXEC"] "\""; next }
        /^Icon=/ { print "Icon=" ENVIRON["YUMMYSIC_DESKTOP_ICON"]; next }
        { print }
        END { print "X-Yummysic-Installer=true" }
    ' "$bundle/yummysic.desktop" > "$portable_stage/yummysic.desktop"
    if [ -e "$install_dir/$version" ] || [ -L "$install_dir/$version" ]; then
        [ ! -L "$install_dir/$version" ] && cmp -s "$bundle/BUILD" "$install_dir/$version/BUILD" &&
            cmp -s "$bundle/yummysic" "$install_dir/$version/yummysic" ||
            fail "The existing release at $install_dir/$version differs from the verified download."
    else
        mv "$bundle" "$install_dir/$version"
    fi
    if [ ! -L "$bin" ]; then ln -s "$install_dir/current/start" "$bin"; fi
    install -m 644 "$portable_stage/yummysic.desktop" "$desktop"
    ln -s "$version" "$portable_stage/current"
    mv -Tf "$portable_stage/current" "$install_dir/current"
    printf 'Installed Yummysic %s. Open Yummysic from your application menu.\n' "$version"
}

[ "$#" -eq 0 ] || fail 'Usage: sh install.sh'
[ "$(uname -m)" = x86_64 ] || fail 'Published packages require x86_64 Linux.'
[ -r /etc/os-release ] || fail 'Cannot identify this Linux distribution.'
. /etc/os-release
case "${ID:-}" in
    arch|omarchy) platform=arch ;;
    ubuntu)
        [ "$(printf '%s\n' 24.04 "${VERSION_ID:-0}" | sort -V | head -n 1)" = 24.04 ] ||
            fail 'The portable build requires Ubuntu 24.04 or newer.'
        platform=ubuntu
        ;;
    fedora) platform=fedora ;;
    *) fail 'This installer supports Arch, Omarchy, Ubuntu and Fedora.' ;;
esac
for tool in curl sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || fail "Install $tool before running this script."
done
if [ "$platform" = arch ]; then
    command -v pacman >/dev/null 2>&1 || fail 'pacman is required on Arch and Omarchy.'
fi

repo=https://github.com/Limontium/yummysic
release=$(fetch --output /dev/null --write-out '%{url_effective}' "$repo/releases/latest")
case "$release" in
    "$repo/releases/tag/v"*) version=${release#"$repo/releases/tag/v"} ;;
    *) fail 'GitHub did not return a stable release tag.' ;;
esac
case "$version" in
    *[!0-9.]*|'') fail 'The stable release tag has an unexpected format.' ;;
esac
printf '%s\n' "$version" | grep -Eq '^[0-9]+[.][0-9]+[.][0-9]+$' ||
    fail 'The stable release tag has an unexpected format.'
downloads="$repo/releases/download/v$version"
work=$(mktemp -d)
portable_stage=
trap 'rm -rf -- "$work"; if [ -n "$portable_stage" ]; then rm -rf -- "$portable_stage"; fi' 0
trap 'exit 1' HUP INT TERM
fetch --output "$work/SHA256SUMS" "$downloads/SHA256SUMS"
if [ "$platform" = arch ]; then install_arch; else install_portable; fi

#!/bin/sh
# Installs Quark on this computer: the latest release's package for this system (.deb with apt,
# .rpm with dnf), its digest checked against the release's SHA256SUMS, then Quark's runtime
# started for you, as it will start from every login. It asks for your password through sudo to
# install the package, and sends nothing about you or this computer.
#
#     curl -fsSL https://quarkloop.com/install | sh
#
# QUARK_RELEASES names another place to download from, laid out as the releases are
# (<place>/latest/download/<file>).
set -eu

releases=${QUARK_RELEASES:-https://github.com/quarkloop/quark/releases}

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

[ "$(uname -s)" = Linux ] || fail "Quark runs on Linux: run this on a Linux computer."
case $(uname -m) in
x86_64 | amd64) ;;
*) fail "Quark runs on 64-bit Intel and AMD processors (x86-64): run this on such a computer." ;;
esac

if command -v apt-get >/dev/null 2>&1; then
    format=deb
    ending=_amd64.deb
elif command -v dnf >/dev/null 2>&1; then
    format=rpm
    ending=.x86_64.rpm
else
    fail "This computer installs software with neither apt nor dnf: Quark installs on Ubuntu 22.04 and later, Debian 12 and later, Fedora 41 and later or Red Hat Enterprise Linux 9 and later."
fi

glibc=$(getconf GNU_LIBC_VERSION 2>/dev/null | sed 's/^glibc //')
if [ -z "$glibc" ] || [ "$(printf '%s\n%s\n' "$glibc" 2.34 | sort -V | head -n 1)" != 2.34 ]; then
    fail "This system is older than Quark needs: Quark installs on Ubuntu 22.04 and later, Debian 12 and later, Fedora 41 and later or Red Hat Enterprise Linux 9 and later."
fi

for tool in curl sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || fail "Installing Quark needs $tool: install it, then run this again."
done

if [ "$(id -u)" -eq 0 ]; then
    sudo=
else
    command -v sudo >/dev/null 2>&1 || fail "Installing Quark needs sudo: run this as a user who may use sudo."
    sudo=sudo
fi

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
trap 'exit 1' INT TERM
# apt reads the package as its own user.
chmod 755 "$dir"

curl -fsSL "$releases/latest/download/SHA256SUMS" -o "$dir/SHA256SUMS" ||
    fail "Quark's releases cannot be reached: check this computer's connection to the internet, then run this again."
package=$(sed -n "s/^[0-9a-f]\{64\}  \(quark[-_][0-9A-Za-z.~+-]*$ending\)\$/\1/p" "$dir/SHA256SUMS" | head -n 1)
[ -n "$package" ] || fail "Quark's latest release has no package for this system: run this again later."

echo "Downloading $package"
curl -fL --progress-bar "$releases/latest/download/$package" -o "$dir/$package" ||
    fail "Quark's package could not be downloaded: check this computer's connection to the internet, then run this again."
(cd "$dir" && grep "  $package\$" SHA256SUMS | sha256sum -c --status) ||
    fail "The package downloaded is not the one Quark's release lists: run this again."
chmod 644 "$dir/$package"

case $format in
deb)
    # The system's lists of packages, so that Quark's dependencies are found as they are now.
    $sudo apt-get update -qq || :
    $sudo apt-get install -y "$dir/$package"
    ;;
rpm)
    $sudo dnf install -y "$dir/$package"
    ;;
esac || fail "Quark's package could not be installed: the lines above say why."

# Quark's runtime runs as your own service, from your login; started now, or started again when
# it ran a version before this one. Installed as root, it starts the first time Quark opens.
if [ "$(id -u)" -ne 0 ] && systemctl --user enable quark-runtime.service >/dev/null 2>&1; then
    systemctl --user restart quark-runtime.service >/dev/null 2>&1 || :
fi

echo "Open Quark from your applications."

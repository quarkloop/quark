<p align="center">
  <img src=".github/quark.svg" width="96" alt="Quark logo">
</p>

# Quark

**Your agents, always on it.**

Chat with AI agents in your own folders, with your own API key. They keep working while you're
away, and improve from their mistakes.

[Website](https://quarkloop.com) · [Docs](https://quarkloop.com/docs) · [Releases](https://github.com/quarkloop/quark/releases)

## Install

Quark runs on Linux (x86-64): Ubuntu 22.04+, Debian 12+, Fedora 41+ and RHEL 9+.

```sh
curl -fsSL https://quarkloop.com/install | sh
```

Then open Quark from your applications menu.

You can also download the package for your system from the
[latest release](https://github.com/quarkloop/quark/releases/latest) and install it:

```sh
sudo apt install ./quark_*_amd64.deb      # Ubuntu, Debian
sudo dnf install ./quark-*.x86_64.rpm     # Fedora, RHEL
```

## Update

Quark tells you when a new version is available. To update, run the install command again.

## Uninstall

```sh
sudo apt remove quark      # Ubuntu, Debian
sudo dnf remove quark      # Fedora, RHEL
```

Uninstalling Quark keeps your data in `~/.local/share/quark`, `~/.config/quark` and
`~/.cache/quark`, and your API keys in your desktop's keychain.

## Help

- [Documentation](https://quarkloop.com/docs)
- [Troubleshooting](https://quarkloop.com/docs/troubleshooting)
- [Report a bug](https://github.com/quarkloop/quark/issues)
- [Report a security vulnerability](SECURITY.md)

## Terms and privacy

Use of Quark is subject to the [Terms of Use](https://quarkloop.com/terms) and the
[Privacy Policy](https://quarkloop.com/privacy).

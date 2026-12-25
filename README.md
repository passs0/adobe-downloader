<p align="center">
  <img src="assets/icon_mac.png" width="160" height="160" alt="Adobe Downloader Icon" />
</p>

<h1 align="center">Adobe Downloader</h1>

<p align="center">
  Native macOS app to download, install, and manage official Adobe Creative Cloud applications.
</p>

<p align="center">
  <a href="https://github.com/passs0/adobe-downloader/releases/latest"><img src="https://img.shields.io/github/v/release/passs0/adobe-downloader?label=Latest%20Release&color=007AFF" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/macOS-13.0%2B%20%7C%20Universal-black?logo=apple" alt="macOS 13.0+ | Universal" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-green" alt="GPL-3.0 License" /></a>
</p>

<p align="center">
  <img src="assets/preview.png" width="680" alt="Adobe Downloader" />
</p>

---

## What it does

- **Official Adobe catalog:** Browse and download official Adobe Creative Cloud apps, versions, and language packs across catalog feeds v4, v5, and v6 for Apple Silicon and Intel Macs.
- **Concurrent downloads and resume:** Download multiple products in parallel with pause, resume, hash verification, filtering, and persistent task history.
- **Direct installation and rollback:** Install, update, and uninstall Adobe packages directly without Creative Cloud Desktop, with automatic rollback and cleanup of leftover rollback files.
- **Session-scoped administrator fallback:** Run privileged installs and cleanups with a single administrator prompt on ad-hoc builds, or via the background helper when signed.
- **Cleanup tools and native updates:** Remove leftover Adobe apps, services, caches, and preferences in Settings (`⌘,`), and check for app updates directly from GitHub Releases.

## Install

Download **`adobe-downloader-v3.3.2.dmg`** from [Releases](https://github.com/passs0/adobe-downloader/releases/latest) and drag `Adobe Downloader.app` to `/Applications`.

Or build from source:
```zsh
git clone https://github.com/passs0/adobe-downloader.git && cd adobe-downloader
xcodebuild -project "Adobe Downloader.xcodeproj" -scheme "Adobe Downloader" -configuration Release \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO DEVELOPMENT_TEAM="" build
```

## Credits

Upstream project by [X1a0He/Adobe-Downloader](https://github.com/X1a0He/Adobe-Downloader).

Built with [Google Antigravity](https://antigravity.google) — English interface, installer rollback and stale-state fixes, macOS HIG refresh, administrator fallback, GitHub Releases updater, and GitHub Actions packaging on top of upstream Adobe-Downloader, steered and tested by hand.

## License

[GPL-3.0](LICENSE)

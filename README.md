# LibreOffice Calc — Smooth Cursor

Pre-built **Windows (`.msi`)** and **Linux (`.AppImage`, `.deb`, `.rpm`)** builds of **100% upstream LibreOffice**, with one tiny, auditable patch that adds Excel-style smooth cell-cursor animation to LibreOffice Calc.

![LibreOffice Calc Smooth Cursor Demo](assets/smooth-cursor-demo.gif)

## Why This Exists

Users have long asked for Excel's smooth rectangular selection animation in LibreOffice Calc so your eyes can naturally track where the cursor jumps when clicking across a sheet or navigating with the keyboard.

Instead of maintaining a heavy custom fork of LibreOffice's codebase, this repository stays completely transparent:
- **100% standard upstream LibreOffice**, pulled directly from official upstream release tags (`libreoffice-X.Y.Z.W`).
- **One small vibecoded patch** created with **Gemini Neon** (~625 net lines of code), stored in plain sight at [`patches/smooth-cursor.patch`](patches/smooth-cursor.patch) so anyone can read and audit every single changed line.
- **Automated monthly sync** via GitHub Actions that checks for new upstream LibreOffice releases, applies the patch cleanly, builds Windows & Linux packages, and publishes them to [Releases](../../releases).

## What the Patch Does

- **Smooth active cell cursor**: Animates the cell focus border when moving by arrow keys, `Tab`/`Enter`, clicking anywhere on the sheet, or jumping across cells (e.g. `A1` → `T44`).
- **Smooth AutoFill handle**: Moves the bottom-right fill handle smoothly alongside the cursor while keeping hit-testing responsive immediately at the destination cell.
- **Smooth range selection (`Shift+Arrow`)**: Animates single-block rectangular selections as you expand or shrink them, seeding smoothly from the current cell cursor.
- **Distance-adaptive ease-out motion**: Cubic ease-out curve tuned from ~115 ms for adjacent cells up to ~190 ms for long cross-sheet jumps, with mid-flight retargeting when holding arrow keys.
- **Built-in toggle**: Adds **Smooth cursor** (enabled by default) under **Tools → Options → LibreOffice Calc → View → Window**. Automatically respects OS **Reduced Motion** settings and disables itself in headless / LibreOfficeKit modes.

## Included Languages

Builds include **12 UI languages** out of the box (`en-US`, `es`, `de`, `fr`, `pt-BR`, `pt`, `it`, `nl`, `pl`, `ru`, `ja`, `zh-CN`). You can switch UI language anytime under **Tools → Options → Languages and Locales**.

## Download & Install

Go to the [**Releases**](../../releases) page for the latest builds and `SHA256SUMS.txt`.

### Windows (x64)
1. Download `LibreOffice-X.Y.Z.W-SmoothCursor.1-Win_x86-64.msi` (one multilingual installer containing all 12 languages).
2. Run the `.msi` installer.
   - **Note on Windows SmartScreen:** Because these community builds are unsigned, Windows Defender SmartScreen may show *"Windows protected your PC"*. You can inspect all public GitHub Actions logs and the open patch file, then choose **More info → Run anyway** (or build locally using the fallback script below).

### Linux (x64)
- **AppImage (universal — recommended, all 12 languages built-in):**
  ```bash
  chmod +x LibreOffice-*-Linux_x86-64.AppImage
  ./LibreOffice-*-Linux_x86-64.AppImage
  ```
- **Debian / Ubuntu (`.deb`):**
  Extract `*_deb.tar.gz` and install `DEBS/*.deb` with `sudo apt install ./DEBS/*.deb` (and optionally install any language folder from `*_deb_langpacks.tar.gz`, e.g., `sudo apt install ./es/*.deb` for Spanish).
- **Fedora / RHEL / openSUSE (`.rpm`):**
  Extract `*_rpm.tar.gz` and install `RPMS/*.rpm` with `sudo dnf install ./RPMS/*.rpm` (plus any desired language folder from `*_rpm_langpacks.tar.gz`).

Once installed, check **Help → About LibreOffice** — the Build ID will include `SmoothCursor` and the vendor will list `schweini (SmoothCursor)`.

## Repository Layout

| Path | Purpose |
|---|---|
| [`patches/smooth-cursor.patch`](patches/smooth-cursor.patch) | The entire smooth cursor patch (~625 net LOC across 10 files) |
| [`patches/smooth-cursor-test.patch`](patches/smooth-cursor-test.patch) | CppUnit test (`testSmoothCursorAnim`) for interpolation, retargeting & duration scaling |
| [`PATCH_VERSION`](PATCH_VERSION) | Patch revision suffix appended to release tags (`v<upstream>-smoothcursor.<PATCH_VERSION>`) |
| [`.github/workflows/release.yml`](.github/workflows/release.yml) | Monthly upstream tag check, Windows + Linux builds, and GitHub Release upload |
| [`.github/workflows/keep-cache.yml`](.github/workflows/keep-cache.yml) | 5-day keep-alive job to prevent GitHub from evicting build caches between monthly runs |
| [`scripts/build-local-release.ps1`](scripts/build-local-release.ps1) | Local Windows fallback script to build & publish an `.msi` release via `gh` |

## Building Locally (Windows Fallback)

If a cold cloud build ever hits GitHub-hosted runner time/disk limits—or if you prefer building on your own machine—run:

```powershell
.\scripts\build-local-release.ps1 -UpstreamTag libreoffice-26.8.3.1 -Publish
```

Or build from any LibreOffice checkout manually with:

```bash
git apply /path/to/patches/smooth-cursor.patch
```

## License

This repository, its build scripts, and the smooth cursor patches ([`patches/smooth-cursor.patch`](patches/smooth-cursor.patch) and [`patches/smooth-cursor-test.patch`](patches/smooth-cursor-test.patch)) are licensed under the **Mozilla Public License Version 2.0 (`MPL-2.0`)** — see [LICENSE](LICENSE), matching upstream LibreOffice.

# LibreOffice Calc — Smooth Cursor

Pre-built Windows (`.msi`) builds of **100% upstream LibreOffice**, with one tiny, auditable patch that adds Excel-style smooth cell-cursor animation to LibreOffice Calc.

## Why This Exists

Users have long asked for Excel's smooth rectangular selection animation in LibreOffice Calc so your eyes can naturally track where the cursor jumps when clicking across a sheet or navigating with the keyboard.

Instead of maintaining a heavy custom fork of LibreOffice's codebase, this repository stays completely transparent:
- **100% standard upstream LibreOffice**, pulled directly from official upstream release tags (`libreoffice-X.Y.Z.W`).
- **One small vibecoded patch** created with **Gemini Neon** (~625 net lines of code), stored in plain sight at [`patches/smooth-cursor.patch`](patches/smooth-cursor.patch) so anyone can read and audit every single changed line.
- **Automated monthly sync** via GitHub Actions that checks for new upstream LibreOffice releases, applies the patch cleanly, builds a Windows `.msi` installer, and publishes it to [Releases](../../releases).

## What the Patch Does

- **Smooth active cell cursor**: Animates the cell focus border when moving by arrow keys, `Tab`/`Enter`, clicking anywhere on the sheet, or jumping across cells (e.g. `A1` → `T44`).
- **Smooth AutoFill handle**: Moves the bottom-right fill handle smoothly alongside the cursor while keeping hit-testing responsive immediately at the destination cell.
- **Smooth range selection (`Shift+Arrow`)**: Animates single-block rectangular selections as you expand or shrink them, seeding smoothly from the current cell cursor.
- **Distance-adaptive ease-out motion**: Cubic ease-out curve tuned from ~115 ms for adjacent cells up to ~190 ms for long cross-sheet jumps, with mid-flight retargeting when holding arrow keys.
- **Built-in toggle**: Adds **Smooth cursor** (enabled by default) under **Tools → Options → LibreOffice Calc → View → Window**. Automatically respects OS **Reduced Motion** settings and disables itself in headless / LibreOfficeKit modes.

## Download & Install (Windows)

1. Go to the [**Releases**](../../releases) page and download the latest `.msi` installer (e.g., `LibreOffice-X.Y.Z.W-SmoothCursor.1-Win_x86-64.msi`).
2. *(Optional)* Verify its SHA-256 checksum against `SHA256SUMS.txt` attached to the release.
3. Run the `.msi` installer.
   - **Note on Windows SmartScreen:** Because these community builds are not signed with an expensive commercial EV code-signing certificate, Windows Defender SmartScreen may show *"Windows protected your PC"*. Because the build comes directly from public GitHub Actions logs and an open patch file, you can inspect the build and choose **More info → Run anyway** (or build locally using the script below).
4. Once installed, check **Help → About LibreOffice** — the Build ID will include `SmoothCursor` and the vendor will list `schweini (SmoothCursor)`.

## Repository Layout

| Path | Purpose |
|---|---|
| [`patches/smooth-cursor.patch`](patches/smooth-cursor.patch) | The entire smooth cursor patch (~625 net LOC across 10 files) |
| [`patches/smooth-cursor-test.patch`](patches/smooth-cursor-test.patch) | CppUnit test (`testSmoothCursorAnim`) for interpolation, retargeting & duration scaling |
| [`PATCH_VERSION`](PATCH_VERSION) | Patch revision suffix appended to release tags (`v<upstream>-smoothcursor.<PATCH_VERSION>`) |
| [`.github/workflows/release.yml`](.github/workflows/release.yml) | Monthly upstream tag check, Windows build, `.msi` packaging, and GitHub Release upload |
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

Licensed under the **Mozilla Public License Version 2.0** ([LICENSE](LICENSE)), matching upstream LibreOffice.

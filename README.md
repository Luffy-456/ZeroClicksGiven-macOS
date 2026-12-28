# macOS Downloads Organizer

![Platform](https://img.shields.io/badge/platform-macOS-lightgrey?logo=apple)
![Shell](https://img.shields.io/badge/shell-Bash-4EAA25?logo=gnubash&logoColor=white)
![Automation](https://img.shields.io/badge/automation-Automator-blue)
![Dependencies](https://img.shields.io/badge/dependencies-native%20macOS-blue)

A lightweight automatic Downloads folder organizer built with Bash and native macOS Automator Folder Actions. It sorts files by extension, creates folders only when needed, and requires no Homebrew, Python, or custom background daemon.

The current design replaces the earlier custom LaunchAgent with an Automator workflow to avoid granting Full Disk Access to the general-purpose Bash executable. Folder-specific permissions may still be required; compatibility depends on macOS privacy behavior.

## Features

- Event-driven organization when items are added to Downloads.
- Hundreds of supported extensions, including development, Android, media and data science formats.
- On-demand category and nested folder creation.
- Best-effort incomplete download and open-file detection.
- Case-insensitive extension matching and filenames containing spaces.
- Numeric prefixes to avoid overwriting existing files.
- Activity and error logs.
- No administrator privileges or Full Disk Access intended for normal operation.

## Example

Before:

```text
Downloads/
├── report.pdf
├── wallpaper.PNG
├── project.zip
├── Main.java
├── application.apk
└── installer.dmg
```

After:

```text
Downloads/
├── Documents/
│   └── PDF/
│       └── report.pdf
├── Images/
│   └── wallpaper.PNG
├── Archives/
│   └── project.zip
├── Code/
│   └── Java-Kotlin/
│       └── Main.java
├── Android/
│   └── Applications/
│       └── application.apk
└── Applications/
    └── macOS/
        └── installer.dmg
```

No unrelated category folders are created.

## How it works

```mermaid
flowchart TD
    A[Item added to Downloads] --> B[Automator Folder Action]
    B --> C[Wait 35 seconds]
    C --> D[Run Bash organizer]
    D --> E{Eligible top-level file?}
    E -->|Yes| F[Classify extension]
    F --> G[Create destination if needed]
    G --> H[Resolve duplicate filename and move]
    E -->|No| I[Skip file]
    H --> J[Finish scan]
    I --> J
    J --> K[Wait 30 seconds and scan again]
```

The workflow scans all eligible top-level files, not just the newly added item. The first scan starts after 35 seconds; a second scan follows 30 seconds after the first finishes. The script skips files modified within the last 30 seconds, common temporary extensions, and files detected as open. There is no periodic fallback or guaranteed completion detection.

## Supported file types

The following table lists representative extensions; the Bash script contains the complete mapping.

| Destination (relative to Downloads) | Example extensions |
| --- | --- |
| Images | jpg, jpeg, png, gif, webp, heic, svg, avif |
| Images/RAW | cr2, cr3, nef, arw, dng, raw |
| Videos | mp4, mkv, mov, avi, webm |
| Audio | mp3, flac, wav, m4a, opus |
| Documents/PDF | pdf |
| Documents | docx, txt, md, pages, tex |
| Ebooks | epub, mobi, azw3, djvu |
| Research | bib, ris, enw, nbib |
| Spreadsheets | xlsx, csv, ods, numbers |
| Presentations | ppt, pptx, odp, key (best effort) |
| Archives | zip, rar, 7z, tar, gz, xz, zst |
| Applications/macOS | dmg, pkg, mpkg |
| Applications/Windows | exe, msi, msix, appx |
| Applications/Linux | deb, rpm, appimage, snap |
| Applications/iOS | ipa |
| Android/Applications | apk, apks, xapk, aab |
| Android/Development | dex, odex, vdex, smali |
| Code/CPP | c, cpp, h, hpp |
| Code/Java-Kotlin | java, jar, class, kt |
| Code/Python | py, ipynb, whl |
| Code/Web | html, css, js, ts, tsx, vue |
| Code/Other | go, rs, zig, swift, cs, dart |
| Code/Scripts | sh, bash, zsh, ps1 |
| Code/Configuration | json, xml, yaml, toml, plist |
| Code/Patches | patch, diff |
| Databases | sql, db, sqlite, duckdb |
| Data Science | parquet, onnx, gguf, safetensors, npy |
| Fonts | ttf, otf, woff, woff2 |
| Disk Images | img, iso, bin, dtb, dtbo |
| Virtual Machines | vmdk, vdi, qcow2, ova |
| Development/Libraries | ko, so, dylib, dll |
| Certificates | pem, crt, cer, p12, jks |
| Design | psd, ai, fig, sketch |
| 3D Models | blend, obj, fbx, stl, glb |
| Subtitles | srt, ass, vtt |
| Torrents | torrent |
| Emails | eml, msg, mbox |
| Personal | ics, vcf |
| Browser Extensions | crx, xpi |
| Shortcuts | url, webloc, lnk |
| Backups | bak, backup, old |
| Others | Unrecognized extensions or extensionless files |

## Requirements

- macOS with Automator and Folder Actions enabled in a logged-in user session.
- Native `/bin/bash`, `stat`, `lsof`, `file` and standard macOS utilities.
- Read/write access to Downloads and the script/log directory.

## Installation

> Back up important files first. The organizer moves eligible existing files as well as new downloads. It does not provide undo.

### 1. Install the script

Clone or download this repository using GitHub's Code menu. Open Terminal in the repository directory:

```bash
mkdir -p "$HOME/Scripts"
cp ./download-organizer.sh "$HOME/Scripts/download-organizer.sh"
chmod +x "$HOME/Scripts/download-organizer.sh"
/bin/bash -n "$HOME/Scripts/download-organizer.sh"
```

No output from the syntax check means the syntax is valid. Review the script before running it.

### 2. Create the Folder Action

```bash
open -a Automator
```

1. Choose New Document, then **Folder Action**.
2. Set “Folder Action receives files and folders added to” to Downloads (`~/Downloads`).
3. Search for **Run Shell Script** and drag it into the workflow.
4. Set Shell to `/bin/bash` and Pass input to `as arguments`.
5. Replace the default code with the following wrapper. It intentionally ignores the supplied arguments because the existing script scans Downloads itself.

```bash
#!/bin/bash
LOG="$HOME/Scripts/organizer.log"
ERROR_LOG="$HOME/Scripts/organizer-error.log"

sleep 35
/bin/bash "$HOME/Scripts/download-organizer.sh" \
    >> "$LOG" 2>> "$ERROR_LOG"

sleep 30
/bin/bash "$HOME/Scripts/download-organizer.sh" \
    >> "$LOG" 2>> "$ERROR_LOG"
```

6. Save with Command+S as **Download Organizer**.

### 3. Enable and verify the workflow

```bash
open -a "Folder Actions Setup"
```

Ensure Enable Folder Actions is checked, Downloads is enabled, and Download Organizer is attached and checked. If the app cannot be opened by name, use Finder's Downloads folder context menu and look for Folder Actions Setup (possibly under Services).

### 4. Permissions

If prompted, allow access to Downloads for the responsible workflow process. Review **System Settings > Privacy & Security > Files and Folders**. The responsible process can vary across macOS versions. Do not grant `/bin/bash` Full Disk Access as a routine installation step. Automator is not a filesystem sandbox.

### 5. Test

```bash
testfile=$(mktemp "$HOME/Downloads/organizer-test.XXXXXXXX")
mv "$testfile" "$testfile.txt"
```

Wait roughly 35–75 seconds (longer if execution is delayed), then check `~/Downloads/Documents`. Also test an actual browser download. The empty test file tests extension classification only.

## Installed paths

| Purpose | Path |
| --- | --- |
| Watched directory | `~/Downloads/` |
| Script directory | `~/Scripts/` |
| Organizer | `~/Scripts/download-organizer.sh` |
| Activity log | `~/Scripts/organizer.log` |
| Error log | `~/Scripts/organizer-error.log` |
| Workflow (usual location) | `~/Library/Workflows/Applications/Folder Actions/Download Organizer.workflow` |

## Management

```bash
# Open Folder Actions Setup to pause/resume the attached workflow
open -a "Folder Actions Setup"

# Edit the workflow
open -a Automator "$HOME/Library/Workflows/Applications/Folder Actions/Download Organizer.workflow"

# Edit and validate the organizer
nano "$HOME/Scripts/download-organizer.sh"
/bin/bash -n "$HOME/Scripts/download-organizer.sh"

# Run manually (moves real files)
/bin/bash "$HOME/Scripts/download-organizer.sh"

# Inspect logs
tail -f "$HOME/Scripts/organizer.log"
cat "$HOME/Scripts/organizer-error.log"
```

Pause the attached workflow and allow any running scans to finish before manual execution or editing. Resume by checking the workflow in Folder Actions Setup. Changes to the script take effect on subsequent invocations.

## Customization

Add extension mappings before the default `*)` branch of `case "$ext" in`, for example:

```bash
kml|kmz|geojson)
    folder="Geospatial" ;;
```

Bash uses the first matching branch. Keep destination creation inside the per-file loop, after eligibility checks and classification, so unused folders are never created in advance. Validate with `bash -n` after editing.

## Troubleshooting

- **Nothing happens:** Verify the workflow is attached to Downloads and enabled. Check both logs and Downloads permissions. Test an actual browser download as well as a test file.
- **Operation not permitted:** Check Files and Folders permissions for the responsible workflow process. Terminal access does not prove background access. Avoid broad Full Disk Access workarounds.
- **A file remains unsorted:** It may be too recent, open, incomplete, or added during a download that outlasted both scans. Run a manual scan after it finishes.
- **No log entries:** The script logs successful moves, not every scan. Temporarily add a timestamp and `ls -ld "$HOME/Downloads"; ls -la "$HOME/Downloads"` to the wrapper with output redirected to the logs to diagnose access. Remove diagnostic logging afterward.

```bash
/usr/sbin/lsof "$HOME/Downloads/example.zip"
/bin/bash -x "$HOME/Scripts/download-organizer.sh"
tail -n 30 "$HOME/Scripts/organizer-error.log"
```

Replace `example.zip` with the actual filename. Debug execution moves files and can expose private filenames; sanitize output before posting issues.

## Migrating from the old LaunchAgent (existing users only)

Fresh installations do not need this section. Stop and remove only the old organizer service, if present:

```bash
launchctl bootout "gui/$(id -u)/com.user.downloadorganizer"
launchctl disable "gui/$(id -u)/com.user.downloadorganizer"
rm -f "$HOME/Library/LaunchAgents/com.user.downloadorganizer.plist"
launchctl list | grep downloadorganizer
```

A service-not-found message is expected if already unloaded. The disabled override may remain, but no custom organizer agent should be loaded. In System Settings > Privacy & Security > Full Disk Access, remove the Bash permission previously granted for this project. Keep the script and logs. Remove temporary `set -x` and debug output from the script if present. Do not remove unrelated services.

## Uninstallation

In Folder Actions Setup, disable and detach only Download Organizer from Downloads. Allow any active workflow to finish. Then remove the saved workflow using Finder and, if no longer needed, the script:

```bash
rm -i "$HOME/Scripts/download-organizer.sh"
```

Logs and organized files remain intact. Uninstalling does not reverse moves. Do not disable global Folder Actions if other workflows depend on them.

## Limitations and security

- Only top-level regular, non-hidden files are processed; directories, symlinks and `.app` bundles are skipped.
- Long downloads may outlast both scans; there is no periodic fallback. Folder creation can itself trigger another action.
- Concurrent workflow/manual scans are not explicitly synchronized in the reference implementation.
- `.ts` and `.key` classification uses heuristics; extension matching does not validate file contents.
- No built-in undo, log rotation, or automatic removal of empty folders.
- Folder Actions depend on a logged-in macOS session and system scheduling; they do not run while powered off.
- Avoiding Full Disk Access reduces broad permissions but does not make the script sandboxed. Review the code and grant only necessary access.
- The Automator migration has not been independently tested across macOS versions.

## Contributing

Suggestions for new extensions, safer download completion detection, concurrency protection and macOS compatibility are welcome. Include your macOS version and sanitized diagnostic output in bug reports.

## License

No license has been selected yet. Check the repository for licensing terms before redistributing the code.

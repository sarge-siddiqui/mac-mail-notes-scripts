# mac-mail-notes-scripts

AppleScript and JavaScript for Automation (JXA) scripts for tidying Apple Mail (iCloud) and Apple Notes on macOS.

Personal details have been replaced with placeholders: customer and employer folder names (Customer A, Employer), family folder names, note IDs, Notes store IDs and the example email lists in the Restore scripts. Edit those values for your own Mail and Notes before running anything.

## Folders

- `mail-sort/` sorts iCloud mail into topic folders, files invoices and tax mail into `Tax/FYyyyy-yy` by Australian financial year, bins notification mail and exact duplicates, and restores mail binned by mistake. `icloud_sort.js` holds the sorting rules.
- `notes-cleanup/` exports notes, finds duplicates, moves notes into a new folder structure and deletes empty old folders.
- `photos-duplicates/` finds duplicate photos and videos in an Apple Photos library and puts them into two review albums. Deletes nothing.
- `video-clips/` turns phone videos into captioned vertical shorts, or landscape segments for a longer film, with ffmpeg.
- `mac-setup/` macOS Dock, Finder and window settings with backup and `--revert`, plus a Brewfile.
- `misc/` small helpers.

Where a script has several versions, use the latest:

| Job | Use |
| --- | --- |
| File tax mail | `mail-sort/File Tax Mail - Fast2.applescript` |
| Find duplicate mail | `mail-sort/iCloud Mail Cleanup.applescript` |
| Clean iCloud mail | `mail-sort/Clean iCloud v2.applescript` |
| Restore binned mail | `mail-sort/Restore Wrongly Binned v4.applescript` |
| Organise notes | `notes-cleanup/Organise Notes v2.applescript` |
| Delete empty folders | `notes-cleanup/Delete Empty Old Folders v4.applescript` |
| Apply a notes plan | `notes-cleanup/notes_fix/Apply Notes Fix 4.applescript` |

For a tidied, general version of the notes workflow, see [apple-notes-cleanup](https://github.com/sarge-siddiqui/apple-notes-cleanup).

### Notes on the photo and video scripts

- `photos-duplicates/` runs in the order `export.py`, `hash.py`, `group.py`, `make_albums.applescript`. `export.py` reads a copy of `Photos.sqlite` in `~/db/`. `group.py` also needs an `albums.csv` (asset key, number of albums) and writes `groups.json`; the small steps that made `albums.csv` and turned `groups.json` into `keep_ids.txt` and `remove_ids.txt` were run by hand and aren't included. `sheet.py` makes contact sheets for checking matches.
- `video-clips/` expects the source videos, a `manifest.tsv` (clip name, caption) and the output folders to exist already. The font path is for Linux.

## Before you run them

Most scripts move or delete items. Read each script, run the read-only ones (List, Export, Inspect, Check) first, and back up Mail and Notes. Deleted notes go to Recently Deleted for 30 days and binned mail goes to the Bin, but nothing here is tested beyond the one Mac it was written for.

Run AppleScript from Script Editor, or `osascript "script name.applescript"`. Run JXA with `osascript -l JavaScript icloud_sort.js`.

## Licence

MIT

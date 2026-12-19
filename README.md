# mac-mail-notes-scripts

AppleScript and JavaScript for Automation (JXA) scripts for tidying Apple Mail (iCloud) and Apple Notes on macOS.

Personal details have been replaced with placeholders: customer and employer folder names (Customer A, Employer), family folder names, note IDs, Notes store IDs and the example email lists in the Restore scripts. Edit those values for your own Mail and Notes before running anything.

## Folders

- `mail-sort/` sorts iCloud mail into topic folders, files invoices and tax mail into `Tax/FYyyyy-yy` by Australian financial year, bins notification mail and exact duplicates, and restores mail binned by mistake. `icloud_sort.js` holds the sorting rules.
- `notes-cleanup/` exports notes, finds duplicates, moves notes into a new folder structure and deletes empty old folders.
- `misc/` small helpers.

## Before you run them

Most scripts move or delete items. Read each script, run the read-only ones (List, Export, Inspect, Check) first, and back up Mail and Notes. Deleted notes go to Recently Deleted for 30 days and binned mail goes to the Bin, but nothing here is tested beyond the one Mac it was written for.

Run AppleScript from Script Editor, or `osascript "script name.applescript"`. Run JXA with `osascript -l JavaScript icloud_sort.js`.

## Licence

MIT

-- Read-only: lists every iCloud Notes folder with its full path, note count and subfolder count.
on walk(f, prefix, rows)
	tell application "Notes"
		set nm to name of f
		set pth to prefix & nm
		set end of rows to pth & tab & (count of notes of f) & tab & (count of folders of f) & tab & (id of f)
		repeat with sf in (folders of f)
			my walk(sf, pth & "/", rows)
		end repeat
	end tell
	return rows
end walk
set rows to {}
tell application "Notes"
	set acc to account "iCloud"
	repeat with f in (folders of acc)
		if class of (container of f) is account then my walk(f, "", rows)
	end repeat
end tell
set AppleScript's text item delimiters to linefeed
set out to rows as text
set AppleScript's text item delimiters to ""
set outPath to (POSIX path of (path to home folder)) & "Claude/notes_folders.txt"
set fh to open for access (POSIX file outPath) with write permission
set eof of fh to 0
write out to fh as Çclass utf8È
close access fh
return "Listed " & (count of rows) & " folders"

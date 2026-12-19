-- Read-only: saves the first 600 characters of every iCloud note (with folder and length) to "notes_text_scan.txt" in your Claude folder.
-- Nothing in Notes is changed.
on cleanText(t)
	set AppleScript's text item delimiters to {tab, return, linefeed, character id 8232, character id 8233}
	set parts to text items of t
	set AppleScript's text item delimiters to " "
	set t to parts as text
	set AppleScript's text item delimiters to ""
	return t
end cleanText

on scanFolder(f, pathPrefix, rows)
	tell application "Notes"
		set fName to name of f
		set fPath to pathPrefix & fName
		if fName is not "Recently Deleted" then
			set ids to id of notes of f
			set pts to plaintext of notes of f
			repeat with i from 1 to count of ids
				set p to item i of pts
				set L to length of p
				if L > 600 then set p to text 1 thru 600 of p
				set end of rows to (item i of ids) & tab & fPath & tab & L & tab & my cleanText(p)
			end repeat
			repeat with sf in (folders of f)
				my scanFolder(sf, fPath & "/", rows)
			end repeat
		end if
	end tell
	return rows
end scanFolder

set rows to {}
tell application "Notes"
	set acc to account "iCloud"
	repeat with f in (folders of acc)
		if class of (container of f) is account then
			my scanFolder(f, "", rows)
		end if
	end repeat
end tell
set AppleScript's text item delimiters to linefeed
set out to rows as text
set AppleScript's text item delimiters to ""
set outPath to (POSIX path of (path to home folder)) & "Claude/notes_text_scan.txt"
set fh to open for access (POSIX file outPath) with write permission
set eof of fh to 0
write out to fh as Çclass utf8È
close access fh
return "Saved " & (count of rows) & " notes"

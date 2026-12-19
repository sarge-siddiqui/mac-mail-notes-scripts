-- Read-only: exports the full content (HTML) of every note in Tech > Scripts & Tools
-- to "notes_export.txt" in your Claude folder. Nothing in Notes is changed.
set out to {}
tell application "Notes"
	set f to folder "Scripts & Tools" of folder "Tech" of account "iCloud"
	repeat with n in (notes of f)
		set end of out to "@@@NOTE@@@" & (id of n) & "@@F@@" & (name of n) & "@@F@@" & (count of attachments of n) & "@@F@@" & (body of n)
	end repeat
end tell
set AppleScript's text item delimiters to linefeed
set txt to out as text
set AppleScript's text item delimiters to ""
set outPath to (POSIX path of (path to home folder)) & "Claude/notes_export.txt"
set fh to open for access (POSIX file outPath) with write permission
set eof of fh to 0
write txt to fh as Çclass utf8È
close access fh
return "Exported " & (count of out) & " notes"

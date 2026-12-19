-- Moves 21 extra copies of notes in Tech > Scripts & Tools into "Duplicates to Check". Deletes nothing.
-- Only copies that are 90%+ identical to another note are moved. The copy with the most attachments
-- (then the longest text) stays in Scripts & Tools.
set nums to "101,102,103"
set prefix to "x-coredata://00000000-0000-0000-0000-000000000000/ICNote/p"
set movedCount to 0
set failed to {}
set AppleScript's text item delimiters to ","
set numList to text items of nums
set AppleScript's text item delimiters to ""
tell application "Notes"
	set acc to account "iCloud"
	if not (exists folder "Duplicates to Check" of acc) then make new folder at acc with properties {name:"Duplicates to Check"}
	set dupFolder to folder "Duplicates to Check" of acc
	repeat with n in numList
		try
			move note id (prefix & (n as text)) to dupFolder
			set movedCount to movedCount + 1
		on error
			set end of failed to (n as text)
		end try
	end repeat
end tell
set AppleScript's text item delimiters to ", "
set r to "Moved " & movedCount & " of 21. Failed: " & (failed as text)
set AppleScript's text item delimiters to ""
return r

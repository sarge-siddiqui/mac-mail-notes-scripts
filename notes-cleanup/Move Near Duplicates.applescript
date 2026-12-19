-- Moves imported copies (near-duplicates of older notes) into "Duplicates to Check". Deletes nothing.
set nums to "101,102,103"
set prefix to "x-coredata://00000000-0000-0000-0000-000000000000/ICNote/p"
set movedCount to 0
set failCount to 0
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
			set failCount to failCount + 1
		end try
	end repeat
end tell
return "Moved " & movedCount & ", failed " & failCount

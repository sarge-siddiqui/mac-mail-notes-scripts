-- Finish Notes cleanup. Deletes no notes.
-- Part 1: moves the 4 look-alike copies (same content plus leftover "Evernote Data" text) to "Duplicates to Check".
-- Part 2: deletes the 13 empty old folders by exact ID, each re-checked as empty first.
set nums to "101,102,103"
set prefix to "x-coredata://00000000-0000-0000-0000-000000000000/ICNote/p"
set movedCount to 0
set failed to {}
set AppleScript's text item delimiters to ","
set numList to text items of nums
set AppleScript's text item delimiters to ""
tell application "Notes"
	set dupFolder to folder "Duplicates to Check" of account "iCloud"
	repeat with n in numList
		try
			move note id (prefix & (n as text)) to dupFolder
			set movedCount to movedCount + 1
		on error
			set end of failed to (n as text)
		end try
	end repeat
end tell
set targets to {}
set end of targets to {"Archived/Customer D", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p147"}
set end of targets to {"Archived/Customer E", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p133"}
set end of targets to {"Archived/Customer F", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p143"}
set end of targets to {"Archived/Customer G", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p132"}
set end of targets to {"Archived/Customer H", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p130"}
set end of targets to {"Archived/Customer J", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p127"}
set end of targets to {"Archived", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p141"}
set end of targets to {"Employer (Internal)/Community", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p14419"}
set end of targets to {"Employer (Internal)", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p83"}
set end of targets to {"Hobby/Sub", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p14481"}
set end of targets to {"Hobby", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p181"}
set end of targets to {"Family", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p279"}
set end of targets to {"Customer B", "x-coredata://00000000-0000-0000-0000-000000000000/ICFolder/p16"}
set deleted to {}
set skipped to {}
tell application "Notes"
	repeat with t in targets
		set nm to item 1 of t
		try
			set f to folder id (item 2 of t)
			if (count of notes of f) = 0 and (count of folders of f) = 0 then
				delete f
				set end of deleted to nm
			else
				set end of skipped to nm & " (not empty)"
			end if
		on error errMsg
			set end of skipped to nm & " (" & errMsg & ")"
		end try
	end repeat
end tell
set AppleScript's text item delimiters to ", "
set r to "Moved " & movedCount & " of 4 (failed: " & (failed as text) & "). Deleted " & (count of deleted) & " of 13 folders. Skipped: " & (skipped as text)
set AppleScript's text item delimiters to ""
return r

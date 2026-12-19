-- Deletes 13 empty old folders, targeted by their exact internal ID (children first).
-- Each folder is re-checked: it is only deleted if it has no notes and no subfolders.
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
set r to "Deleted " & (count of deleted) & ". Skipped: " & (skipped as text)
set AppleScript's text item delimiters to ""
return r

-- Deletes the 13 empty old folders. Finds them by scanning every folder in iCloud and matching the ID
-- (Notes would not look them up directly by ID). Each one is re-checked as empty before deletion.
-- Folders not found at all have probably already been deleted.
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
set notFound to {}
tell application "Notes"
	repeat with t in targets
		set nm to item 1 of t
		set fid to item 2 of t
		set f to missing value
		repeat with cf in (folders of account "iCloud")
			if (id of cf) is fid then
				set f to contents of cf
				exit repeat
			end if
		end repeat
		if f is missing value then
			set end of notFound to nm
		else
			try
				if (count of notes of f) = 0 and (count of folders of f) = 0 then
					delete f
					set end of deleted to nm
				else
					set end of skipped to nm & " (not empty)"
				end if
			on error errMsg
				set end of skipped to nm & " (" & errMsg & ")"
			end try
		end if
	end repeat
	set remaining to {}
	repeat with cf in (folders of account "iCloud")
		if class of (container of cf) is account then set end of remaining to (name of cf as text)
	end repeat
end tell
set AppleScript's text item delimiters to ", "
set r to "Deleted " & (count of deleted) & ": " & (deleted as text) & return & "Not found: " & (notFound as text) & return & "Skipped: " & (skipped as text) & return & "Top-level folders now: " & (remaining as text)
set AppleScript's text item delimiters to ""
return r

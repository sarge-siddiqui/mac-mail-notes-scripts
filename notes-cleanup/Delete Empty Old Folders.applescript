-- Deletes the OLD folders, but ONLY if they contain no notes and no subfolders.
-- Any folder that still has something in it is skipped and listed in the result.
-- "Notes" (built-in) and "Personal" (now part of the new structure) are not touched.
set oldFolders to {}
set end of oldFolders to "Archived/Customer D"
set end of oldFolders to "Archived/Customer E"
set end of oldFolders to "Archived/Customer F"
set end of oldFolders to "Archived/Customer G"
set end of oldFolders to "Archived/Customer H"
set end of oldFolders to "Archived/Customer J"
set end of oldFolders to "Employer (Internal)/Community"
set end of oldFolders to "AI"
set end of oldFolders to "Child"
set end of oldFolders to "Customer C"
set end of oldFolders to "Archived"
set end of oldFolders to "Employer (External)"
set end of oldFolders to "Employer (Internal)"
set end of oldFolders to "Events"
set end of oldFolders to "Hobby"
set end of oldFolders to "Family"
set end of oldFolders to "Finance"
set end of oldFolders to "Imported Notes"
set end of oldFolders to "Country"
set end of oldFolders to "Jobs"
set end of oldFolders to "Customer A"
set end of oldFolders to "Customer B"
set end of oldFolders to "Rental"
set end of oldFolders to "Schools"
set end of oldFolders to "Shopping"
set end of oldFolders to "Training"
set end of oldFolders to "My notebook"
set deleted to {}
set skipped to {}
repeat with fp in oldFolders
	set AppleScript's text item delimiters to "/"
	set parts to text items of (fp as text)
	set AppleScript's text item delimiters to ""
	tell application "Notes"
		try
			set f to account "iCloud"
			repeat with p in parts
				set f to folder (p as text) of f
			end repeat
			if (count of notes of f) = 0 and (count of folders of f) = 0 then
				delete f
				set end of deleted to (fp as text)
			else
				set end of skipped to (fp as text) & " (not empty)"
			end if
		on error errMsg
			set end of skipped to (fp as text) & " (" & errMsg & ")"
		end try
	end tell
end repeat
set AppleScript's text item delimiters to ", "
set r to "Deleted " & (count of deleted) & ". Skipped: " & (skipped as text)
set AppleScript's text item delimiters to ""
return r

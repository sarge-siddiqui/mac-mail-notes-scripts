-- Deletes these empty OLD top-level folders and their empty subfolders:
-- Archived, Employer (Internal), Hobby, Family, Customer B  (top level only; the new Work/Personal folders are not touched)
-- Every folder is re-checked: only deleted if it has no notes and no subfolders left.
set oldNames to {"Archived", "Employer (Internal)", "Hobby", "Family", "Customer B"}
set deleted to {}
set skipped to {}
tell application "Notes"
	set acc to account "iCloud"
	set topLevel to {}
	repeat with f in (folders of acc)
		if class of (container of f) is account then
			if oldNames contains (name of f as text) then set end of topLevel to (contents of f)
		end if
	end repeat
	repeat with f in topLevel
		set fName to name of f
		-- delete empty subfolders first
		set subs to {}
		repeat with sf in (folders of f)
			set end of subs to (contents of sf)
		end repeat
		repeat with sf in subs
			set sName to fName & "/" & (name of sf)
			try
				if (count of notes of sf) = 0 and (count of folders of sf) = 0 then
					delete sf
					set end of deleted to sName
				else
					set end of skipped to sName & " (not empty)"
				end if
			on error errMsg
				set end of skipped to sName & " (" & errMsg & ")"
			end try
		end repeat
		try
			if (count of notes of f) = 0 and (count of folders of f) = 0 then
				delete f
				set end of deleted to fName
			else
				set end of skipped to fName & " (not empty)"
			end if
		on error errMsg
			set end of skipped to fName & " (" & errMsg & ")"
		end try
	end repeat
end tell
set AppleScript's text item delimiters to ", "
set r to "Deleted " & (count of deleted) & ": " & (deleted as text) & ". Skipped: " & (skipped as text)
set AppleScript's text item delimiters to ""
return r

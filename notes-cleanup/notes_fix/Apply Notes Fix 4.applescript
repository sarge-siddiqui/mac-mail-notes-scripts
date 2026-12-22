-- Applies the approved Notes clean-up listed in plan.txt (same folder as this script).
--   M = move a note to a folder, B = replace a text-only note's content with the tidied version, D = delete (goes to Recently Deleted for 30 days).
-- A note is skipped if it changed after the export, if it now has attachments, or if it can't be found.
-- Change planName to "plan_test.txt" to try it on a few notes first.
property planName : "plan.txt"
with timeout of 1800 seconds
	set base to (POSIX path of (path to home folder)) & "Claude/notes_fix/"
	set planText to read (POSIX file (base & planName)) as Çclass utf8È
	set AppleScript's text item delimiters to linefeed
	set planLines to text items of planText
	set AppleScript's text item delimiters to ""
	set prefix to "x-coredata://00000000-0000-0000-0000-000000000000/ICNote/p"
	set logLines to {}
	set nMoved to 0
	set nFixed to 0
	set nDeleted to 0
	set nSkipped to 0
	-- folder lookup by full path
	set fPaths to {}
	set fObjs to {}
	tell application "Notes"
		repeat with f in (folders of account "iCloud")
			set fObj to contents of f
			set p to name of fObj as text
			set c to container of fObj
			repeat while class of c is folder
				set p to (name of c as text) & "/" & p
				set c to container of c
			end repeat
			set end of fPaths to p
			set end of fObjs to fObj
		end repeat
	end tell
	repeat with ln in planLines
		set ln to ln as text
		if ln is not "" then
			set AppleScript's text item delimiters to tab
			set parts to text items of ln
			set AppleScript's text item delimiters to ""
			set act to item 1 of parts
			set nid to item 2 of parts
			set expMod to item 3 of parts
			try
				tell application "Notes"
					set n to note id (prefix & nid)
					set curMod to (modification date of n) as Çclass isotÈ as string
					set attCount to count of attachments of n
				end tell
				if expMod is not "-" and curMod is not expMod then
					set end of logLines to "SKIP changed " & ln
					set nSkipped to nSkipped + 1
				else if act is "M" then
					set target to item 4 of parts
					set k to 0
					repeat with i from 1 to count of fPaths
						if item i of fPaths is target then set k to i
					end repeat
					if k is 0 then
						set end of logLines to "SKIP no folder " & ln
						set nSkipped to nSkipped + 1
					else
						tell application "Notes" to move n to (item k of fObjs)
						set nMoved to nMoved + 1
					end if
				else if act is "B" then
					if attCount > 0 then
						set end of logLines to "SKIP has attachments " & ln
						set nSkipped to nSkipped + 1
					else
						set newBody to read (POSIX file (base & "bodies/" & nid & ".html")) as Çclass utf8È
						tell application "Notes" to set body of n to newBody
						set nFixed to nFixed + 1
					end if
				else if act is "D" then
					tell application "Notes" to delete n
					set nDeleted to nDeleted + 1
				end if
			on error errMsg
				set end of logLines to "SKIP error " & ln & " : " & errMsg
				set nSkipped to nSkipped + 1
			end try
		end if
	end repeat
	set AppleScript's text item delimiters to linefeed
	set logText to (logLines as text)
	set AppleScript's text item delimiters to ""
	set fh to open for access (POSIX file (base & "log.txt")) with write permission
	set eof of fh to 0
	write logText to fh as Çclass utf8È
	close access fh
	return "Moved " & nMoved & ", fixed " & nFixed & ", deleted " & nDeleted & ", skipped " & nSkipped & " (see log.txt)"
end timeout

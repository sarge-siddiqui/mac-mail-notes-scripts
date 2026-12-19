-- Deletes notes in "Duplicates to Check" ONLY when all of these are true:
--   1. the note is on the verified list (its text is 95%+ identical to a note kept elsewhere, or it was one of today's 25 moves)
--   2. its matching original still exists in another folder
--   3. the original has at least as many attachments as the duplicate
-- Anything else stays put. Deleted notes go to Recently Deleted (recoverable for 30 days).
set pairText to "101>102;103>104"
set prefix to "x-coredata://00000000-0000-0000-0000-000000000000/ICNote/p"
set AppleScript's text item delimiters to ";"
set pairList to text items of pairText
set AppleScript's text item delimiters to ""
set deletedCount to 0
set keptCount to 0
tell application "Notes"
	set dupFolder to missing value
	set allNames to {}
	repeat with cf in (folders of account "iCloud")
		set end of allNames to (name of cf as text)
		if (name of cf as text) is "Duplicates to Check" then set dupFolder to contents of cf
	end repeat
	if dupFolder is missing value then
		set rdCount to 0
		repeat with cf in (folders of account "iCloud")
			if (name of cf as text) is "Recently Deleted" then set rdCount to count of notes of cf
		end repeat
		set AppleScript's text item delimiters to ", "
		set msg to "No folder called Duplicates to Check exists any more. Recently Deleted holds " & rdCount & " notes. Folders: " & (allNames as text)
		set AppleScript's text item delimiters to ""
		return msg
	end if
	set dupIds to id of notes of dupFolder
	repeat with pr in pairList
		set AppleScript's text item delimiters to ">"
		set dId to prefix & (text item 1 of pr)
		set oId to prefix & (text item 2 of pr)
		set AppleScript's text item delimiters to ""
		if dupIds contains dId then
			try
				set dn to note id dId
				set okay to false
				try
					set onote to note id oId
					if (name of (container of onote)) is not "Duplicates to Check" and (name of (container of onote)) is not "Recently Deleted" then
						if (count of attachments of onote) >= (count of attachments of dn) then set okay to true
					end if
				end try
				if okay then
					delete dn
					set deletedCount to deletedCount + 1
				else
					set keptCount to keptCount + 1
				end if
			on error
				set keptCount to keptCount + 1
			end try
		end if
	end repeat
	set leftCount to count of notes of dupFolder
end tell
return "Deleted " & deletedCount & " verified duplicates. Kept " & keptCount & " (original missing or has fewer attachments). Notes left in Duplicates to Check: " & leftCount

-- Read-only. Nothing in Notes is changed.
-- Exports every iCloud note (except Recently Deleted) to "notes_full_export.txt" in your Claude folder:
-- note ID, full folder path, title, created, modified, attachment count, and the note's full HTML.
-- This can take several minutes for a few thousand notes. Wait until it says "Exported".
set outPath to (POSIX path of (path to home folder)) & "Claude/notes_full_export.txt"
set fh to open for access (POSIX file outPath) with write permission
set eof of fh to 0
set total to 0
tell application "Notes"
	set acc to account "iCloud"
	set fList to folders of acc
end tell
repeat with f in fList
	tell application "Notes"
		set fObj to contents of f
		set fPath to name of fObj as text
		set c to container of fObj
		repeat while class of c is folder
			set fPath to (name of c as text) & "/" & fPath
			set c to container of c
		end repeat
	end tell
	if fPath is not "Recently Deleted" then
		tell application "Notes" to set nList to notes of fObj
		repeat with n in nList
			try
				tell application "Notes"
					set rec to "@@@NOTE@@@" & (id of n) & "@@F@@" & fPath & "@@F@@" & (name of n as text) & "@@F@@" & ((creation date of n) as «class isot» as string) & "@@F@@" & ((modification date of n) as «class isot» as string) & "@@F@@" & (count of attachments of n) & "@@F@@" & (body of n) & linefeed
				end tell
				write rec to fh as «class utf8»
				set total to total + 1
			end try
		end repeat
	end if
end repeat
close access fh
return "Exported " & total & " notes"

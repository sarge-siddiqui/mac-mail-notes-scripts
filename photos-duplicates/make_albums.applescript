-- Creates two review albums in Photos from the ID lists next to this script. Deletes nothing.
set d to (POSIX path of (path to pictures folder)) & "DuplicateScan/"
set keepIDs to paragraphs of (read (POSIX file (d & "keep_ids.txt")) as «class utf8»)
set removeIDs to paragraphs of (read (POSIX file (d & "remove_ids.txt")) as «class utf8»)
with timeout of 7200 seconds
	tell application "Photos"
		if exists album "Dup Scan - Keep" then
			set kA to album "Dup Scan - Keep"
		else
			set kA to make new album named "Dup Scan - Keep"
		end if
		if exists album "Dup Scan - Remove" then
			set rA to album "Dup Scan - Remove"
		else
			set rA to make new album named "Dup Scan - Remove"
		end if
		set kItems to {}
		repeat with i in keepIDs
			if (length of i) > 0 then
				try
					set end of kItems to media item id (contents of i)
				end try
			end if
		end repeat
		set rItems to {}
		repeat with i in removeIDs
			if (length of i) > 0 then
				try
					set end of rItems to media item id (contents of i)
				end try
			end if
		end repeat
		add kItems to kA
		add rItems to rA
	end tell
end timeout
display dialog "Done: " & (count of kItems) & " keepers, " & (count of rItems) & " copies in 'Dup Scan - Remove'." buttons {"OK"} default button 1

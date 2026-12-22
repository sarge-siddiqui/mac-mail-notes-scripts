-- Creates one "<Company> Ð Summary" note at the top of each company folder, from the files in notes_fix/summaries.
-- If a summary note with the same title already exists in that folder, it is updated instead of duplicated.
set base to (POSIX path of (path to home folder)) & "Claude/notes_fix/summaries/"
set jobs to {{"Customer A", "Work/Customers/Customer A"}, {"Customer B", "Work/Customers/Past/Customer B"}}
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
set made to 0
set updated to 0
set problems to {}
repeat with j in jobs
	set cname to item 1 of j
	set target to item 2 of j
	set k to 0
	repeat with i from 1 to count of fPaths
		if item i of fPaths is target then set k to i
	end repeat
	if k is 0 then
		set end of problems to cname & " (folder not found)"
	else
		try
			set html to read (POSIX file (base & cname & ".html")) as Çclass utf8È
			set wanted to cname & " Ð Summary"
			tell application "Notes"
				set fo to item k of fObjs
				set existing to (notes of fo whose name is wanted)
				if (count of existing) > 0 then
					set body of (item 1 of existing) to html
					set updated to updated + 1
				else
					make new note at fo with properties {body:html}
					set made to made + 1
				end if
			end tell
		on error errMsg
			set end of problems to cname & " (" & errMsg & ")"
		end try
	end if
end repeat
set AppleScript's text item delimiters to ", "
set r to "Created " & made & ", updated " & updated & ". Problems: " & (problems as text)
set AppleScript's text item delimiters to ""
return r

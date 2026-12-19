-- Moves notes into the new folder structure. Creates folders as needed. Deletes nothing.
on getFolder(pathText)
	set AppleScript's text item delimiters to "/"
	set parts to text items of pathText
	set AppleScript's text item delimiters to ""
	tell application "Notes"
		set acc to account "iCloud"
		set parentRef to missing value
		repeat with p in parts
			set p to p as text
			if parentRef is missing value then
				if not (exists folder p of acc) then make new folder at acc with properties {name:p}
				set parentRef to folder p of acc
			else
				if not (exists folder p of parentRef) then make new folder at parentRef with properties {name:p}
				set parentRef to folder p of parentRef
			end if
		end repeat
		return parentRef
	end tell
end getFolder

set plan to {}
set end of plan to {"Work/Customers/Customer A", "101,102,103"}
set end of plan to {"Tech/VCF & vSphere", "101,102,103"}
set end of plan to {"Tech/Tanzu & Kubernetes", "101,102,103"}
set end of plan to {"Work/Customers/Customer B", "101,102,103"}
set end of plan to {"Personal/Health", "101,102,103"}
set end of plan to {"Personal/Family", "101,102,103"}
set end of plan to {"Tech/Cloud & AI", "101,102,103"}
set end of plan to {"Work/Customers/Customer C", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer D", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer E", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer F", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer G", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer H", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer J", "101,102,103"}
set end of plan to {"Tech/vSAN, Storage & DR", "101,102,103"}
set end of plan to {"Career/Certifications & Study", "101,102,103"}
set end of plan to {"Tech/Aria, Horizon & Ops", "101,102,103"}
set end of plan to {"Tech/Scripts & Tools", "101,102,103"}
set end of plan to {"Work/Employer", "101,102,103"}
set end of plan to {"Work/VMUG & Events", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer K", "101,102,103"}
set end of plan to {"Personal/Finance & Admin", "101,102,103"}
set end of plan to {"Work/Customers/Past/Customer I", "101,102,103"}
set end of plan to {"Work/Customers/Past/Other Customers & Partners", "101,102,103"}
set end of plan to {"Links & Clippings", "101,102,103"}
set end of plan to {"Personal/Home & Property", "101,102,103"}
set end of plan to {"Tech/NSX & Networking", "101,102,103"}
set end of plan to {"To Review", "101,102,103"}
set end of plan to {"Tech/Competitors", "101,102,103"}
set end of plan to {"Personal/Interests", "101,102,103"}
set end of plan to {"Career/Jobs & CV", "101,102,103"}
set end of plan to {"Personal/Shopping", "101,102,103"}
set end of plan to {"Personal/Faith", "101,102,103"}
set end of plan to {"Personal/Travel", "101,102,103"}
set end of plan to {"Personal/Car", "101,102,103"}
set prefix to "x-coredata://00000000-0000-0000-0000-000000000000/ICNote/p"
set movedCount to 0
set failed to {}
repeat with entry in plan
	set dest to my getFolder(item 1 of entry)
	tell application "Notes"
		set AppleScript's text item delimiters to ","
		set numList to text items of (item 2 of entry)
		set AppleScript's text item delimiters to ""
		repeat with n in numList
			set nid to prefix & (n as text)
			try
				move note id nid to dest
				set movedCount to movedCount + 1
			on error errMsg
				set end of failed to nid & " -> " & (item 1 of entry) & " : " & errMsg
			end try
		end repeat
	end tell
end repeat
set AppleScript's text item delimiters to linefeed
set the clipboard to ("Moved " & movedCount & linefeed & "Failed " & (count of failed) & linefeed & (failed as text))
set AppleScript's text item delimiters to ""
return "Moved " & movedCount & ", failed " & (count of failed)

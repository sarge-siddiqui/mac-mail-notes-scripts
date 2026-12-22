-- iCloud Mail Cleanup: duplicate email finder for Apple Mail (v2, low memory)
-- Finds true duplicate emails (same Message-ID) in the mailboxes you pick.
-- Report only: changes nothing, saves a CSV list to your Desktop.
-- Move to review: moves the EXTRA copies (the first copy always stays) into
-- "Duplicates to review" under On My Mac, so you can check before deleting.
-- Nothing is ever deleted by this script.
-- Reads Message-IDs in batches so large mailboxes don't exhaust memory.

use AppleScript version "2.4"
use framework "Foundation"
use scripting additions

property reviewName : "Duplicates to review"
property appTitle : "iCloud Mail Cleanup"
property batchSize : 2000
property currentStep : "starting"

on run
	try
		mainScript()
	on error number errNum
		-- Only the number is used: asking for the full message text can crash Script Editor
		if errNum is -128 then return
		display dialog "The script stopped." & return & return & "Step: " & currentStep & return & "Error number: " & errNum buttons {"OK"} default button "OK" with title appTitle with icon caution
	end try
end run

on mainScript()
	-- 1. List mailboxes that contain email
	set currentStep to "listing mailboxes"
	set labels to {}
	set boxes to {}
	with timeout of 600 seconds
		tell application "Mail"
			set acctList to {}
			try
				set acctList to every account
			end try
			repeat with a in acctList
				set isOn to false
				set aName to "Account"
				try
					set isOn to enabled of a
					set aName to name of a
				end try
				if isOn then
					set aBoxes to {}
					try
						set aBoxes to every mailbox of a
					end try
					repeat with m in aBoxes
						try
							set mName to name of m
							set c to count of messages of m
							if mName is not reviewName and c > 0 then
								set end of labels to aName & " › " & mName & "  (" & c & ")"
								set end of boxes to contents of m
							end if
						end try
					end repeat
				end if
			end repeat
			set localBoxes to {}
			try
				set localBoxes to every mailbox
			end try
			repeat with m in localBoxes
				try
					set mName to name of m
					set c to count of messages of m
					if mName is not reviewName and c > 0 then
						set end of labels to "On My Mac › " & mName & "  (" & c & ")"
						set end of boxes to contents of m
					end if
				end try
			end repeat
		end tell
	end timeout
	
	if (count of labels) is 0 then
		display dialog "Mail didn't return any mailboxes with email in them." buttons {"OK"} default button "OK" with title appTitle
		return
	end if
	
	set currentStep to "choosing mailboxes"
	set picked to choose from list labels with title appTitle with prompt "Choose the mailboxes to scan (hold ⌘ to pick several). Tip: start with one or two." with multiple selections allowed
	if picked is false then return
	
	-- Recovered Messages folders are scanned last, so the copy kept is the one in your normal folder
	set mainBoxes to {}
	set mainLabels to {}
	set lateBoxes to {}
	set lateLabels to {}
	repeat with i from 1 to count of labels
		set lbl to item i of labels
		if picked contains lbl then
			if lbl contains "Recovered Messages" then
				set end of lateBoxes to item i of boxes
				set end of lateLabels to lbl
			else
				set end of mainBoxes to item i of boxes
				set end of mainLabels to lbl
			end if
		end if
	end repeat
	set chosenBoxes to mainBoxes & lateBoxes
	set chosenLabels to mainLabels & lateLabels
	
	-- 2. Options
	set scopeBtn to button returned of (display dialog "How should duplicates be matched?" & return & return & "Within each mailbox: only repeats inside the same mailbox (safest)." & return & return & "Across mailboxes: the same email in two of the chosen mailboxes counts as a duplicate. Don't use this across Google folders, where one email normally appears under several labels." buttons {"Cancel", "Across mailboxes", "Within each mailbox"} default button "Within each mailbox" cancel button "Cancel" with title appTitle)
	set acrossMode to (scopeBtn is "Across mailboxes")
	
	set actBtn to button returned of (display dialog "What should happen to the duplicates?" & return & return & "Report only: nothing changes; a list is saved to your Desktop." & return & return & "Move to review: the extra copies (never the first one) go to \"" & reviewName & "\" under On My Mac so you can check them before deleting." buttons {"Cancel", "Move to review", "Report only"} default button "Report only" cancel button "Cancel" with title appTitle)
	set moveMode to (actBtn is "Move to review")
	
	-- 3. Scan Message-IDs in batches (IDs only, to keep memory low)
	script R
		property dupKeys : {} -- {box number, message id, keep first copy in this box?}
		property skipped : {}
		property reportLines : {}
	end script
	set end of R's reportLines to "Mailbox,Subject,From,Date received,Message-ID"
	set seenWhere to current application's NSMutableDictionary's dictionary()
	set doneKeys to current application's NSMutableSet's |set|()
	set scanned to 0
	
	repeat with n from 1 to count of chosenBoxes
		set mb to item n of chosenBoxes
		set mbLabel to item n of chosenLabels
		set currentStep to "scanning " & mbLabel
		if not acrossMode then set seenWhere to current application's NSMutableDictionary's dictionary()
		try
			set scanned to scanned + (my scanBox(mb, n, mbLabel, seenWhere, doneKeys, R))
		on error number errNum
			set end of R's skipped to mbLabel & " (error " & errNum & ")"
		end try
	end repeat
	
	-- 4. Look up the extra copies, report them, and move them if asked
	set currentStep to "checking duplicates"
	set dupCount to 0
	set movedCount to 0
	if moveMode and (count of R's dupKeys) > 0 then
		with timeout of 600 seconds
			tell application "Mail"
				if not (exists mailbox reviewName) then make new mailbox with properties {name:reviewName}
			end tell
		end timeout
	end if
	
	repeat with k in R's dupKeys
		set boxNum to item 1 of k
		set theID to item 2 of k
		set keepFirst to item 3 of k
		set mb to item boxNum of chosenBoxes
		set mbLabel to item boxNum of chosenLabels
		set copies to {}
		try
			with timeout of 600 seconds
				tell application "Mail" to set copies to (every message of mb whose message id is theID)
			end timeout
		on error number errNum
			set end of R's skipped to mbLabel & " (lookup error " & errNum & ")"
		end try
		if keepFirst then
			if (count of copies) > 1 then
				set extras to items 2 thru -1 of copies
			else
				set extras to {}
			end if
		else
			set extras to copies
		end if
		repeat with m in extras
			set dupCount to dupCount + 1
			set s to ""
			set f to ""
			set d to ""
			try
				tell application "Mail"
					set s to subject of m
					set f to sender of m
					set d to (date received of m) as rich text
				end tell
			end try
			set end of R's reportLines to my csvRow({mbLabel, s, f, d, theID})
			if moveMode then
				try
					with timeout of 300 seconds
						tell application "Mail" to move (contents of m) to mailbox reviewName
					end timeout
					set movedCount to movedCount + 1
				end try
			end if
		end repeat
	end repeat
	
	-- 5. Save report
	set currentStep to "saving the report"
	set stamp to do shell script "date +%Y-%m-%d_%H%M"
	set reportPath to (POSIX path of (path to desktop folder)) & "Duplicate emails " & stamp & ".csv"
	set AppleScript's text item delimiters to linefeed
	set reportText to (R's reportLines) as text
	set AppleScript's text item delimiters to ""
	set ns to current application's NSString's stringWithString:reportText
	ns's writeToFile:reportPath atomically:true encoding:(current application's NSUTF8StringEncoding) |error|:(missing value)
	
	-- 6. Summary
	set currentStep to "showing summary"
	set msg to "Scanned " & scanned & " emails in " & (count of chosenBoxes) & " mailbox(es)." & return & "Duplicate copies found: " & dupCount & "."
	if moveMode then set msg to msg & return & "Moved to \"" & reviewName & "\" (On My Mac): " & movedCount & "."
	if (count of R's skipped) > 0 then
		set AppleScript's text item delimiters to ", "
		set msg to msg & return & "Skipped: " & ((R's skipped) as text) & "."
		set AppleScript's text item delimiters to ""
	end if
	set msg to msg & return & return & "Report saved to your Desktop:" & return & "Duplicate emails " & stamp & ".csv"
	set doneBtn to button returned of (display dialog msg buttons {"Show report", "Done"} default button "Done" with title appTitle)
	if doneBtn is "Show report" then do shell script "open -R " & quoted form of reportPath
end mainScript

on scanBox(mb, boxNum, mbLabel, seenWhere, doneKeys, R)
	set total to 0
	set n to 0
	with timeout of 600 seconds
		tell application "Mail" to set n to count of messages of mb
	end timeout
	script c
		property ids : {}
	end script
	set startIdx to 1
	repeat while startIdx ≤ n
		set endIdx to startIdx + batchSize - 1
		if endIdx > n then set endIdx to n
		set currentStep to "scanning " & mbLabel & " (" & startIdx & "–" & endIdx & " of " & n & ")"
		set c's ids to {}
		try
			with timeout of 1800 seconds
				tell application "Mail" to set c's ids to message id of (messages startIdx thru endIdx of mb)
			end timeout
			if class of (c's ids) is not list then set c's ids to {}
		on error number errNum
			set end of R's skipped to mbLabel & " emails " & startIdx & "–" & endIdx & " (error " & errNum & ")"
		end try
		repeat with i from 1 to count of c's ids
			set theID to item i of c's ids
			try
				if theID is missing value then error number 1
				set theID to theID as text
			on error
				set theID to ""
			end try
			if theID is not "" then
				set firstBox to (seenWhere's objectForKey:theID)
				if firstBox is missing value then
					(seenWhere's setObject:boxNum forKey:theID)
				else
					set keyText to (boxNum as text) & "|" & theID
					if not ((doneKeys's containsObject:keyText) as boolean) then
						(doneKeys's addObject:keyText)
						set keepFirst to ((firstBox as integer) is boxNum)
						set end of R's dupKeys to {boxNum, theID, keepFirst}
					end if
				end if
			end if
		end repeat
		set total to total + (count of c's ids)
		set startIdx to endIdx + 1
	end repeat
	return total
end scanBox

on csvRow(vals)
	set out to {}
	repeat with v in vals
		set x to contents of v
		set s to ""
		if x is not missing value then
			try
				set s to x as text
			end try
		end if
		set s to my replaceText(s, "\"", "\"\"")
		set s to my replaceText(s, return, " ")
		set s to my replaceText(s, linefeed, " ")
		set end of out to "\"" & s & "\""
	end repeat
	set AppleScript's text item delimiters to ","
	set rowText to out as text
	set AppleScript's text item delimiters to ""
	return rowText
end csvRow

on replaceText(s, f, t)
	set AppleScript's text item delimiters to f
	set parts to text items of s
	set AppleScript's text item delimiters to t
	set s to parts as text
	set AppleScript's text item delimiters to ""
	return s
end replaceText

-- File Tax Mail: moves every invoice, receipt, purchase and tax email in the iCloud account (including the Bin)
-- into Tax/FYyyyy-yy by Australian financial year (1 July to 30 June). Moves only, never deletes.
-- Skips Sent, Drafts, Junk and the Tax folders themselves. Each email is re-checked by Mail's fixed id before it moves.
-- Log: ~/Claude/Mail Sort/tax-filing-log.txt

property logPath : ""
property moved : 0
property subjWords : {"invoice", "receipt", "order confirmation", "order confirmed", "your order", "your purchase", "thank you for your purchase", "payment confirmation", "payment received", "tax return", "tax statement", "notice of assessment", "payment summary", "income statement", "tax ruling"}
property senderWords : {"ato.gov.au", "my.gov.au"}

on run
	-- Fast: reads Year (and the folders after it) in blocks of 2000 by position, finds matches by
	-- subject/sender, collects Mail's fixed ids first, then moves each one (re-checked by id).
	set logPath to (POSIX path of (path to home folder)) & "Claude/Mail Sort/tax-filing-log.txt"
	set moved to 0
	my logLine("=== FAST2 START " & ((current date) as string))
	with timeout of 43200 seconds
		tell application "Mail"
			set acct to account "iCloud"
			set taxBox to mailbox "Tax" of acct
		end tell
		repeat with nm in {"Year", "Archive", "Apple Mail To Do", "Notes", "INBOX", "Deleted Messages"}
			try
				tell application "Mail"
					set mb to mailbox (contents of nm) of acct
					set n to count of messages of mb
				end tell
				my logLine("## " & nm & " (" & n & ")")
				set hits to {}
				repeat with s from 1 to n by 2000
					set e to s + 1999
					if e > n then set e to n
					tell application "Mail"
						set ids to id of messages s thru e of mb
						set subs to subject of messages s thru e of mb
						set snds to sender of messages s thru e of mb
					end tell
					repeat with k from 1 to count of ids
						set sj to item k of subs
						set sd to item k of snds
						if sj is missing value then set sj to ""
						if sd is missing value then set sd to ""
						if my isTax(sj, sd) then set end of hits to item k of ids
					end repeat
					my logLine("# scanned " & e & " of " & n & ", matches so far " & (count of hits) & " | sample: " & (item 1 of subs) & " / " & (item 1 of snds))
				end repeat
				repeat with i in hits
					my fileOne(mb, contents of i, taxBox)
				end repeat
			on error err
				my logLine("ERR " & nm & ": " & err)
			end try
		end repeat
	end timeout
	my logLine("=== DONE " & ((current date) as string) & "  moved: " & moved)
end run

on fileOne(mb, mailID, taxBox)
	tell application "Mail"
		try
			set m to (first message of mb whose id is mailID)
			set subj to subject of m
			set snd to sender of m
			if not my isTax(subj, snd) then return
			set d to date received of m
			set y to year of d
			if (month of d as integer) ³ 7 then
				set fyName to "FY" & y & "-" & rich text -2 thru -1 of ((y + 1) as string)
			else
				set fyName to "FY" & (y - 1) & "-" & rich text -2 thru -1 of (y as string)
			end if
			try
				set dest to mailbox fyName of taxBox
			on error
				set dest to make new mailbox with properties {name:"Tax/" & fyName}
			end try
			move m to dest
			set moved to moved + 1
			my logLine(fyName & tab & (d as string) & tab & snd & tab & subj)
		end try
	end tell
end fileOne

on isTax(subj, snd)
	repeat with w in subjWords
		if subj contains (contents of w) then return true
	end repeat
	repeat with w in senderWords
		if snd contains (contents of w) then return true
	end repeat
	return false
end isTax

on logLine(t)
	try
		set f to open for access POSIX file logPath with write permission
		write (t & linefeed) to f starting at eof as Çclass utf8È
		close access f
	on error
		try
			close access POSIX file logPath
		end try
	end try
end logLine

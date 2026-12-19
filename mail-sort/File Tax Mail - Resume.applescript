-- File Tax Mail: moves every invoice, receipt, purchase and tax email in the iCloud account (including the Bin)
-- into Tax/FYyyyy-yy by Australian financial year (1 July to 30 June). Moves only, never deletes.
-- Skips Sent, Drafts, Junk and the Tax folders themselves. Each email is re-checked by Mail's fixed id before it moves.
-- Log: ~/Claude/Mail Sort/tax-filing-log.txt

property logPath : ""
property moved : 0
property subjWords : {"invoice", "receipt", "order confirmation", "order confirmed", "your order", "your purchase", "thank you for your purchase", "payment confirmation", "payment received", "tax return", "tax statement", "notice of assessment", "payment summary", "income statement", "tax ruling"}
property senderWords : {"ato.gov.au", "my.gov.au"}

on run
	-- Resume: the Year folder in one-year slices (the single huge search stalled), then the folders after it.
	set logPath to (POSIX path of (path to home folder)) & "Claude/Mail Sort/tax-filing-log.txt"
	set moved to 0
	my logLine("=== RESUME START " & ((current date) as string))
	with timeout of 43200 seconds
		tell application "Mail"
			set acct to account "iCloud"
			set taxBox to mailbox "Tax" of acct
			set yrBox to mailbox "Year" of acct
		end tell
		repeat with y from 2000 to 2027
			set d1 to current date
			set year of d1 to y
			set day of d1 to 1
			set month of d1 to January
			set time of d1 to 0
			set d2 to current date
			set year of d2 to y + 1
			set day of d2 to 1
			set month of d2 to January
			set time of d2 to 0
			my logLine("## Year (" & y & ")")
			try
				tell application "Mail"
					set idList to id of (every message of yrBox whose date received ³ d1 and date received < d2 and (subject contains "invoice" or subject contains "receipt" or subject contains "order confirmation" or subject contains "order confirmed" or subject contains "your order" or subject contains "your purchase" or subject contains "payment confirmation" or subject contains "payment received" or subject contains "tax return" or subject contains "tax statement" or subject contains "notice of assessment" or subject contains "payment summary" or subject contains "income statement" or subject contains "tax ruling" or sender contains "ato.gov.au" or sender contains "my.gov.au"))
				end tell
				repeat with i in idList
					my fileOne(yrBox, contents of i, taxBox)
				end repeat
			on error e
				my logLine("ERR Year " & y & ": " & e)
			end try
		end repeat
		repeat with nm in {"Archive", "Apple Mail To Do", "Notes", "INBOX", "Deleted Messages"}
			my logLine("## " & nm)
			try
				tell application "Mail"
					set mb to mailbox (contents of nm) of acct
					set idList to id of (every message of mb whose (subject contains "invoice" or subject contains "receipt" or subject contains "order confirmation" or subject contains "order confirmed" or subject contains "your order" or subject contains "your purchase" or subject contains "payment confirmation" or subject contains "payment received" or subject contains "tax return" or subject contains "tax statement" or subject contains "notice of assessment" or subject contains "payment summary" or subject contains "income statement" or subject contains "tax ruling" or sender contains "ato.gov.au" or sender contains "my.gov.au"))
				end tell
				repeat with i in idList
					my fileOne(mb, contents of i, taxBox)
				end repeat
			on error e
				my logLine("ERR " & nm & ": " & e)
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

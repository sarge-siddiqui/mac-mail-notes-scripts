-- Read-only: shows what is in the doubled folders and which folders sit under Tax and Shopping & Orders.
on dump(mb, label, maxN)
	tell application "Mail"
		set out to "### " & label & " (" & (count of messages of mb) & ")" & linefeed
		set i to 0
		repeat with m in (messages of mb)
			set i to i + 1
			if i > maxN then exit repeat
			set out to out & (date received of m as string) & tab & (sender of m) & tab & (subject of m) & linefeed
		end repeat
	end tell
	return out
end dump
on kids(mb, label)
	tell application "Mail"
		set out to "### children of " & label & ": "
		repeat with c in (mailboxes of mb)
			set out to out & (name of c) & " | "
		end repeat
	end tell
	return out & linefeed
end kids
set out to ""
with timeout of 1800 seconds
	tell application "Mail"
		set acct to account "iCloud"
		set sa to mailbox "Travel A" of acct
		set yr to mailbox "Year" of acct
		set tx to mailbox "Tax" of acct
		set so to mailbox "Shopping & Orders" of acct
	end tell
	set out to out & kids(sa, "Travel A") & kids(yr, "Year") & kids(tx, "Tax") & kids(so, "Shopping & Orders")
	tell application "Mail"
		set topDubai to mailbox "Travel B" of acct
		set topFlights to mailbox "Flights" of acct
		set topOlder to mailbox "Older than 2017" of acct
		set saDubai to mailbox "Travel B" of sa
		set saFlights to mailbox "Flights" of sa
		set yrOlder to mailbox "Older than 2017" of yr
	end tell
	set out to out & dump(topDubai, "TOP Travel B", 50) & dump(saDubai, "Travel A/Travel B", 50)
	set out to out & dump(saFlights, "Travel A/Flights", 50) & dump(topFlights, "TOP Flights", 120)
	set out to out & dump(yrOlder, "Year/Older than 2017", 20) & dump(topOlder, "TOP Older than 2017", 15)
end timeout
set f to open for access POSIX file ((POSIX path of (path to home folder)) & "Claude/Mail Sort/doubles.txt") with write permission
set eof of f to 0
write out to f as Çclass utf8È
close access f

-- Moves (never deletes): top-level Travel B + Flights -> top-level Older than 2017; Year/Older than 2017 -> Year/2026.
on logLine(t)
	set f to open for access POSIX file ((POSIX path of (path to home folder)) & "Claude/Mail Sort/merge-log.txt") with write permission
	write (t & linefeed) to f starting at eof as Çclass utf8È
	close access f
end logLine
on moveAll(src, dest, label)
	tell application "Mail"
		set ids to id of every message of src
	end tell
	set n to 0
	repeat with i in ids
		try
			tell application "Mail"
				set m to first message of src whose id is (contents of i)
				set s to subject of m
				move m to dest
			end tell
			set n to n + 1
			my logLine(label & tab & s)
		on error e
			my logLine("ERR " & label & tab & e)
		end try
	end repeat
	return n
end moveAll
with timeout of 3600 seconds
	tell application "Mail"
		set acct to account "iCloud"
		set yr to mailbox "Year" of acct
		set older to mailbox "Older than 2017" of acct
		set topDubai to mailbox "Travel B" of acct
		set topFlights to mailbox "Flights" of acct
		set yrOlder to mailbox "Older than 2017" of yr
		set y2026 to mailbox "2026" of yr
	end tell
	my logLine("=== START " & (current date as string))
	set a to moveAll(topDubai, older, "Travel B->Older than 2017")
	set b to moveAll(topFlights, older, "Flights->Older than 2017")
	set c to moveAll(yrOlder, y2026, "Year/Older than 2017->Year/2026")
	my logLine("=== DONE moved Travel B " & a & ", Flights " & b & ", adidas " & c)
end timeout

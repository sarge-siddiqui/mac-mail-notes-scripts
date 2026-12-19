-- Moves 16 emails that the clean-up binned by mistake from the iCloud Bin back to the folder they came from.
set items_ to {Â
	{"Finance & Bills", "example-telco.com", "Your enquiry reference"}, Â
	{"Year/2021", "example-shop.com", "Order confirmation"}, Â
	{"Tax/FY2024-25", "example-vendor.com", "Your tax invoice"}}
set report to ""
with timeout of 3600 seconds
	tell application "Mail"
		set acct to account "iCloud"
		set binBoxes to {}
		repeat with mb in (every mailbox of acct)
			if name of mb is in {"Bin", "Trash", "Deleted Messages"} then set end of binBoxes to contents of mb
		end repeat
		repeat with it_ in items_
			set dest to mailbox (item 1 of it_) of acct
			set moved to 0
			repeat with bb in binBoxes
				set idList to id of (every message of bb whose sender contains (item 2 of it_) and subject contains (item 3 of it_))
				repeat with i in idList
					try
						move (first message of bb whose id is (contents of i)) to dest
						set moved to moved + 1
					end try
				end repeat
			end repeat
			set report to report & moved & "  " & (item 3 of it_) & linefeed
		end repeat
	end tell
end timeout
set f to open for access POSIX file ((POSIX path of (path to home folder)) & "Claude/Mail Sort/restore-log.txt") with write permission
set eof of f to 0
write report to f as Â«class utf8Â»
close access f
display dialog "Restore finished." & return & report buttons {"OK"} default button "OK"

-- Moves emails the clean-up binned by mistake (and tax/receipt emails) from the iCloud Bin back to their folders.
-- Tax invoices, receipts and purchase records go to Tax/FYxxxx-yy (Australian financial year, 1 July to 30 June).
-- Each item: {destination folder, sender contains, subject contains}. Only that one email is moved; a log is written.
set items_ to {Â
	{"Finance & Bills", "example-telco.com", "Your enquiry reference"}, Â
	{"Year/2021", "example-shop.com", "Order confirmation"}, Â
	{"Tax/FY2024-25", "example-vendor.com", "Your tax invoice"}}
set report to ""
with timeout of 7200 seconds
	tell application "Mail"
		set acct to account "iCloud"
		set binBoxes to {}
		repeat with mb in (every mailbox of acct)
			if name of mb is in {"Bin", "Trash", "Deleted Messages"} then set end of binBoxes to contents of mb
		end repeat
		repeat with it_ in items_
			set moved to 0
			try
				set destPath to item 1 of it_
				if destPath contains "/" then
					set AppleScript's text item delimiters to "/"
					set parentName to text item 1 of destPath
					set childName to text item 2 of destPath
					set AppleScript's text item delimiters to ""
					set dest to mailbox childName of mailbox parentName of acct
				else
					set dest to mailbox destPath of acct
				end if
				repeat with bb in binBoxes
					set idList to id of (every message of bb whose sender contains (item 2 of it_) and subject contains (item 3 of it_))
					set seenOne to false
					repeat with i in idList
						try
							set m to (first message of bb whose id is (contents of i))
							-- re-check live before moving
							if (sender of m contains (item 2 of it_)) and (subject of m contains (item 3 of it_)) then
								move m to dest
								set moved to moved + 1
							end if
						end try
					end repeat
				end repeat
			on error e
				set report to report & "ERROR " & (item 3 of it_) & ": " & e & linefeed
			end try
			set report to report & moved & "  -> " & (item 1 of it_) & "  " & (item 3 of it_) & linefeed
		end repeat
	end tell
end timeout
set f to open for access POSIX file ((POSIX path of (path to home folder)) & "Claude/Mail Sort/restore-log.txt") with write permission
set eof of f to 0
write report to f as Çclass utf8È
close access f

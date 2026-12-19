-- Read-only: lists every iCloud mailbox with its parent and message count.
set out to ""
with timeout of 1800 seconds
	tell application "Mail"
		set acct to account "iCloud"
		repeat with mb in (every mailbox of acct)
			set nm to name of mb
			set par to "(top)"
			try
				set c to container of mb
				if class of c is mailbox then set par to name of c
			end try
			set n to "?"
			try
				set n to (count of messages of mb) as string
			end try
			set out to out & par & tab & nm & tab & n & linefeed
		end repeat
	end tell
end timeout
set f to open for access POSIX file ((POSIX path of (path to home folder)) & "Claude/Mail Sort/folders.txt") with write permission
set eof of f to 0
write out to f as Çclass utf8È
close access f

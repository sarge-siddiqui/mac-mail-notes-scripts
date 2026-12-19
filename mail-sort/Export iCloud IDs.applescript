-- READ-ONLY: writes the Message-IDs of every iCloud mailbox to text files
-- in ~/Claude/Mail Sort/ids/ so they can be compared. Moves and deletes nothing.
set outDir to (POSIX path of (path to home folder)) & "Claude/Mail Sort/ids/"
do shell script "mkdir -p " & quoted form of outDir
set AppleScript's text item delimiters to linefeed
with timeout of 14400 seconds
	tell application "Mail"
		set acct to account "iCloud"
		set boxList to every mailbox of acct
		repeat with mb in boxList
			set mbName to name of mb
			set safeName to do shell script "echo " & quoted form of mbName & " | tr '/' '_'"
			try
				set ids to message id of every message of mb
				my writeList(ids, outDir & safeName & ".ids")
				if mbName is in {"Bin", "Trash", "Deleted Messages"} then
					my writeList(sender of every message of mb, outDir & safeName & ".from")
					my writeList(subject of every message of mb, outDir & safeName & ".subj")
				end if
			on error errMsg
				my writeList({errMsg}, outDir & safeName & ".error")
			end try
		end repeat
	end tell
end timeout
display dialog "Message-ID export finished." buttons {"OK"} default button "OK"

on writeList(theList, thePath)
	set AppleScript's text item delimiters to linefeed
	set theText to theList as text
	set f to open for access (POSIX file thePath) with write permission
	set eof of f to 0
	write theText to f as Çclass utf8È
	close access f
end writeList

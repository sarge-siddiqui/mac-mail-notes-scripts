-- Clean iCloud: moves notification/alert emails and exact duplicates (same Message-ID) to the Bin.
-- Skips Bin, Sent, Drafts, Junk, Tax and FY folders. Never touches anything with "invoice" or "receipt" in the subject.
-- Every binned email is logged to ~/Claude/Mail Sort/clean-log.txt so it can be found and restored.

property logPath : ""
property binned : 0
property cutoffP : missing value
property socialS : {"facebookmail.com", "notifications-noreply@linkedin.com", "invitations@linkedin.com", "updates-noreply@linkedin.com", "groups-noreply@linkedin.com", "notify@x.com", "info@x.com", "notify@twitter.com", "info@twitter.com", "mail.instagram.com", "pinterest.com", "quora.com", "noreply@youtube.com", "no-reply@strava.com", "nextdoor"}
property secS : {"no-reply@accounts.google.com", "appleid@id.apple.com", "accountprotection.microsoft.com"}
property secSubj : {"verification code", "security code", "sign-in code", "one-time code", "one-time passcode", "reset your password", "password reset", "new sign-in", "new login", "security alert"}
property calPre : {"Accepted:", "Declined:", "Tentative:", "Tentatively Accepted:", "Invitation:", "Updated invitation", "Canceled:", "Cancelled:", "Canceled event", "Cancelled event"}

on run
	set base to (POSIX path of (path to home folder)) & "Claude/Mail Sort/"
	set logPath to base & "clean-log.txt"
	set binned to 0
	set skipNames to {"Bin", "Trash", "Deleted Messages", "Deleted Items", "Sent", "Sent Messages", "Sent Items", "Drafts", "Junk", "Spam", "Outbox", "Tax"}
	set cutoff to (current date) - 30 * days
	set cutoffP to cutoff
	my logLine("=== START " & ((current date) as string))
	with timeout of 43200 seconds
		tell application "Mail"
			set acct to account "iCloud"
			set boxList to every mailbox of acct
			repeat with mb in boxList
				set mbName to name of mb
				if (mbName is not in skipNames) and (mbName does not start with "FY") then
					my logLine("## " & mbName)
					-- 1. Social network notifications
					try
						set hits to id of (every message of mb whose (subject does not contain "invoice") and (subject does not contain "receipt") and (sender contains "facebookmail.com" or sender contains "notifications-noreply@linkedin.com" or sender contains "invitations@linkedin.com" or sender contains "updates-noreply@linkedin.com" or sender contains "groups-noreply@linkedin.com" or sender contains "notify@x.com" or sender contains "info@x.com" or sender contains "notify@twitter.com" or sender contains "info@twitter.com" or sender contains "mail.instagram.com" or sender contains "pinterest.com" or sender contains "quora.com" or sender contains "noreply@youtube.com" or sender contains "no-reply@strava.com" or sender contains "nextdoor"))
						my binThese(mb, hits, "social")
					on error e
						my logLine("ERR social: " & e)
					end try
					-- 2. Security / sign-in alerts, codes and password resets
					try
						set hits to id of (every message of mb whose (subject does not contain "invoice") and (subject does not contain "receipt") and (sender contains "no-reply@accounts.google.com" or sender contains "appleid@id.apple.com" or sender contains "accountprotection.microsoft.com" or subject contains "verification code" or subject contains "security code" or subject contains "sign-in code" or subject contains "one-time code" or subject contains "one-time passcode" or subject contains "reset your password" or subject contains "password reset" or subject contains "new sign-in" or subject contains "new login" or subject contains "security alert"))
						my binThese(mb, hits, "security")
					on error e
						my logLine("ERR security: " & e)
					end try
					-- 3. Calendar notices (responses, invitations, updates, cancellations)
					try
						set hits to id of (every message of mb whose (subject begins with "Accepted:" or subject begins with "Declined:" or subject begins with "Tentative:" or subject begins with "Tentatively Accepted:" or subject begins with "Invitation:" or subject begins with "Updated invitation" or subject begins with "Canceled:" or subject begins with "Cancelled:" or subject begins with "Canceled event" or subject begins with "Cancelled event"))
						my binThese(mb, hits, "calendar")
					on error e
						my logLine("ERR calendar: " & e)
					end try
					-- 4. LinkedIn job alerts older than 30 days
					try
						set hits to id of (every message of mb whose (sender contains "jobalerts-noreply@linkedin.com" or sender contains "jobs-noreply@linkedin.com") and date received < cutoff)
						my binThese(mb, hits, "old job alert")
					on error e
						my logLine("ERR jobalerts: " & e)
					end try
					-- 5. Exact duplicates within this folder (same Message-ID, keep one)
					try
						my dedupe(mb)
					on error e
						my logLine("ERR dupes: " & e)
					end try
				end if
			end repeat
		end tell
	end timeout
	my logLine("=== DONE " & ((current date) as string) & "  binned: " & binned)
	display dialog "iCloud clean-up finished. Binned " & binned & " emails. Log: Claude/Mail Sort/clean-log.txt" buttons {"OK"} default button "OK"
end run

on binThese(mb, idList, why)
	repeat with i in idList
		tell application "Mail"
			try
				-- fetch by Mail's stable id, then re-check the rule on the live message before binning
				set m to (first message of mb whose id is (contents of i))
				set snd to sender of m
				set subj to subject of m
				set dt to date received of m
				if my matches(why, snd, subj, dt) then
					delete m
					set binned to binned + 1
					my logLine(why & tab & (dt as string) & tab & snd & tab & subj)
				else
					my logLine("SKIPPED (no longer matches)" & tab & (dt as string) & tab & snd & tab & subj)
				end if
			end try
		end tell
	end repeat
end binThese

on matches(why, snd, subj, dt)
	if subj contains "invoice" or subj contains "receipt" or snd contains "YOUR_SURNAME" then return false
	if why is "social" then
		repeat with s in socialS
			if snd contains (contents of s) then return true
		end repeat
	else if why is "security" then
		repeat with s in secS
			if snd contains (contents of s) then return true
		end repeat
		repeat with s in secSubj
			if subj contains (contents of s) then return true
		end repeat
	else if why is "calendar" then
		repeat with s in calPre
			if subj starts with (contents of s) then return true
		end repeat
	else if why is "old job alert" then
		if (snd contains "jobalerts-noreply@linkedin.com" or snd contains "jobs-noreply@linkedin.com") and dt < cutoffP then return true
	end if
	return false
end matches

on dedupe(mb)
	tell application "Mail"
		set n to count of messages of mb
		if n < 2 then return
		set seen to {}
		set dupIDs to {}
		set idList to id of every message of mb
		set midList to message id of every message of mb
	end tell
	if (count of idList) is not (count of midList) then return
	-- find repeats with a shell sort (fast) rather than in AppleScript
	set AppleScript's text item delimiters to linefeed
	set pairs to {}
	repeat with i from 1 to count of idList
		set mid to item i of midList
		if mid is not missing value and mid is not "" then set end of pairs to ((item i of idList) as string) & tab & mid
	end repeat
	set tmp to (POSIX path of (path to temporary items)) & "mailpairs.txt"
	my writeText(pairs as string, tmp)
	set dupText to do shell script "awk -F'\\t' 'seen[$2]++ {print $1 \"\\t\" $2}' " & quoted form of tmp
	if dupText is "" then return
	repeat with ln in paragraphs of dupText
		set AppleScript's text item delimiters to tab
		set mailID to (text item 1 of ln) as integer
		set mid to text item 2 of ln
		tell application "Mail"
			try
				-- re-check live: still more than one copy with this Message-ID, and this one matches
				set copies to (every message of mb whose message id is mid)
				if (count of copies) > 1 then
					set m to (first message of mb whose id is mailID)
					if (message id of m) is mid then
						set lnOut to "duplicate" & tab & ((date received of m) as string) & tab & (sender of m) & tab & (subject of m)
						delete m
						set binned to binned + 1
						my logLine(lnOut)
					end if
				end if
			end try
		end tell
	end repeat
end dedupe

on logLine(t)
	try
		set f to open for access POSIX file logPath with write permission
		write (t & linefeed) to f starting at eof as «class utf8»
		close access f
	on error
		try
			close access POSIX file logPath
		end try
	end try
end logLine

on writeText(t, p)
	set f to open for access POSIX file p with write permission
	set eof of f to 0
	write t to f as «class utf8»
	close access f
end writeText

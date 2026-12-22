-- Safety test: makes a throwaway note with one attachment, rewrites its text, and checks the attachment survives. Deletes the test note afterwards.
set f to POSIX file ((POSIX path of (path to home folder)) & "Claude/notes_fix/plan_test.txt")
tell application "Notes"
	set fo to folder "Notes" of account "iCloud"
	set n to make new note at fo with properties {body:"<h1>Claude attachment test</h1><div>keep me</div><div><b>Evernote Data:</b></div><div>{x}</div>"}
	make new attachment at end of attachments of n with data f
	delay 2
	set cBefore to count of attachments of n
	set b to body of n
	set newB to "<h1>Claude attachment test</h1><div>keep me</div>"
	set body of n to newB
	delay 2
	set cAfter to count of attachments of n
	set b2 to body of n
	delete n
end tell
return "before " & cBefore & " after " & cAfter & " | body before: " & b & " | body after: " & b2

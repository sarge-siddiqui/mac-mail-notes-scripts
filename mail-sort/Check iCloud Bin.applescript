-- Read-only: runs icloud_bin_check.js (same folder). Moves and deletes nothing.
set jsPath to (POSIX path of (path to home folder)) & "Claude/Mail Sort/icloud_bin_check.js"
set jsText to read (POSIX file jsPath) as Çclass utf8È
with timeout of 7200 seconds
	set resultText to run script jsText in "JavaScript"
end timeout
display dialog ("Bin check finished. " & resultText) buttons {"OK"} default button "OK"

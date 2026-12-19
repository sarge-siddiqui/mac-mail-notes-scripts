-- Runs icloud_sort.js (in the same folder) against Apple Mail.
set jsPath to (POSIX path of (path to home folder)) & "Claude/Mail Sort/icloud_sort.js"
set jsText to read (POSIX file jsPath) as Çclass utf8È
with timeout of 14400 seconds
	set resultText to run script jsText in "JavaScript"
end timeout
display dialog ("iCloud sort finished. " & resultText) buttons {"OK"} default button "OK"

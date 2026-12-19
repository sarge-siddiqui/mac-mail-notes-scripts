-- Step 1: bin exact duplicates (same Message-ID in the same folder, one copy always kept).
-- Step 2: finish filing invoices, receipts and tax mail into Tax/FY folders (moves only).
set base to (POSIX path of (path to home folder)) & "Claude/Mail Sort/"
run script (POSIX file (base & "Bin iCloud Duplicates.applescript"))
run script (POSIX file (base & "File Tax Mail.applescript"))

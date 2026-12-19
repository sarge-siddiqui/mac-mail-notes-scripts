// READ-ONLY check of the iCloud Bin. Moves and deletes nothing.
// For every message in the Bin, looks for another copy with the same Message-ID
// anywhere else in the iCloud account, and writes a report:
//   ~/Claude/Mail Sort/bin_check.csv   (one row per Bin message)
//   ~/Claude/Mail Sort/bin_check_summary.txt
ObjC.import('Foundation');

const ACCOUNT = 'iCloud';
const BIN_RE = /^(bin|trash|deleted messages)$/i;   // the account's Bin
const SKIP_RE = /^(junk|spam)$/i;                    // not counted as a "kept copy"

function writeFile(path, text) {
  $.NSString.alloc.initWithUTF8String(text)
    .writeToFileAtomicallyEncodingError($(path).stringByExpandingTildeInPath, true, $.NSUTF8StringEncoding, null);
}
function csv(v) { return '"' + String(v == null ? '' : v).replace(/"/g, '""') + '"'; }

function run() {
  const Mail = Application('Mail');
  const acct = Mail.accounts.byName(ACCOUNT);
  const boxes = acct.mailboxes();
  const kept = new Map();      // messageId -> mailbox name of first copy found outside the Bin
  let bins = [];
  const log = [];

  for (const mb of boxes) {
    const name = mb.name();
    if (BIN_RE.test(name)) { bins.push(mb); continue; }
    if (SKIP_RE.test(name)) continue;
    let ids = [];
    try { ids = mb.messages.messageId(); } catch (e) { log.push('Could not read ' + name + ': ' + e); continue; }
    ids.forEach(id => { if (id && !kept.has(id)) kept.set(id, name); });
    log.push(name + ': ' + ids.length);
  }

  const rows = ['"Date","From","Subject","Message-ID","Copy elsewhere","Kept in"'];
  let withCopy = 0, noCopy = 0, total = 0;
  for (const bin of bins) {
    const m = bin.messages;
    const ids = m.messageId(), from = m.sender(), subj = m.subject(), dates = m.dateReceived();
    for (let i = 0; i < ids.length; i++) {
      total++;
      const where = ids[i] ? kept.get(ids[i]) : undefined;
      if (where) withCopy++; else noCopy++;
      rows.push([dates[i] ? dates[i].toISOString().slice(0, 10) : '', from[i], subj[i], ids[i], where ? 'yes' : 'NO', where || ''].map(csv).join(','));
    }
    log.push('Bin mailbox used: ' + bin.name());
  }

  const summary = 'Bin messages checked: ' + total + '\nWith a copy elsewhere: ' + withCopy +
    '\nWith NO copy elsewhere: ' + noCopy + '\n\nMailboxes read (messages):\n' + log.join('\n');
  writeFile('~/Claude/Mail Sort/bin_check.csv', rows.join('\n'));
  writeFile('~/Claude/Mail Sort/bin_check_summary.txt', summary);
  return 'Checked ' + total + ' Bin messages: ' + withCopy + ' have a copy elsewhere, ' + noCopy + ' do not.';
}

run();

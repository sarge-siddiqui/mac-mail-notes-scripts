// iCloud (Apple Mail) sort: same folders and tax rules as the Gmail script.
// JavaScript for Automation. Run on the Mac with Apple Mail open:
//   osascript -l JavaScript ~/Downloads/icloud_sort.js
// or paste into Script Editor, set the language to JavaScript, and click Run.
// Moves only; duplicates go to Trash (Bin). Nothing is permanently erased.

const ACCOUNT = 'iCloud';   // the account name shown in Apple Mail's sidebar
// Mailboxes to sort (topic folders are left in place, only de-duplicated)
const SOURCES = ['INBOX', 'Inbox', 'Archive', 'Year', 'Later', 'Mailbox', 'Older than 2017']
  .concat(Array.from({ length: 22 }, (_, i) => String(2005 + i)));

const RULES = [
  ['Accounts & Security', /(password|sign[- ]?in|log[- ]?in code|login|verification code|verify your|security (alert|code|notice)|recovery email|2-step|two-factor|one[- ]time (code|password)|\botp\b|been pwned|data breach|new device|haveibeenpwned|accounts\.google|id\.apple\.com)/],
  ['Health', /(medibank|bupa|\bhcf\b|\bnib\b|medicare|pathology|clinic|medical|dental|dentist|hospital|healthengine|hotdoc|pharmacy|chemist|physio|radiology)/],
  ['Family & Kids', /(sentral|det\.nsw\.edu\.au|education\.nsw|tutor|childcare|kindy|preschool|school)/],
  ['Vehicles & Licence', /(transport\.nsw|rms\.nsw|service\.nsw|\bopal\b|hertz|\bavis\b|budget rent|thrifty|europcar|\bctp\b|green slip|\brego\b|registration renewal|nrma|motorcycle|scooter|driver knowledge|licen[cs]e|e-?toll|linkt)/],
  ['Flights', /(qantas|virgin australia|velocity|jetstar|singapore airlines|air india|booking\.com|expedia|agoda|airbnb|webjet|trip\.com|flight|boarding pass|itinerary|e-?ticket|check-in)/],
  ['Travel A', /(\.xx|place-a)/],
  ['Travel B', /(\.yy|place-b)/],
  ['Job Search', /(seek\.com|jobs?@|indeed|recruit|talent|careers?|referral|job application|your application|interview|\bhays\b|randstad|jora|glassdoor|workday|linkedin job)/],
  ['Training & Certs', /(examtopics|pearson|\bvue\b|credly|udemy|coursera|pluralsight|learn\.microsoft|chegg|acloudguru|certification|certified|\bexam\b|course|training)/],
  ['Community', /(user group|meetup)/],
  ['Employer', /(employer\.example)/],
  ['Home & Strata', /(strata|buildinglink|airtasker|bunnings|real ?estate|\blease\b|\brent\b|landlord|tenancy|neighbourhood watch|nhw|council)/],
  ['Finance & Bills', /(paypal|bank|commbank|netbank|westpac|\banz\b|\bnab\b|latitude|gem ?visa|telstra|optus|vodafone|\btpg\b|origin energy|afterpay|zip ?pay|amex|american express|citibank|\bing\b|ubank|macquarie|\bbill\b|statement|payment due|direct debit|overdue|invoice)/],
  ['Shopping & Orders', /(order|shipped|shipping|delivered|delivery|dispatched|parcel|tracking|receipt|purchase|refund|return|auspost|shippit|startrack|\bdhl\b|fedex|\bups\b|imile|aramex|couriers ?please|amazon|ebay|shein|jb ?hi-?fi|steam|playstation|google ?play|apple\.com|shopify|temu|aliexpress|kmart|target|big w|officeworks|harvey norman|ikea|baby bunting|adidas|nike|uber)/],
  ['Newsletters & Promos', /(newsletter|unsubscribe|% off|\bsale\b|offer|webinar|digest|deal|discount|promo|subscribe|marketing|news@|info@|hello@)/],
];
const TAX_FROM = /(ato\.gov\.au|my\.gov\.au|mygov|etax\.com\.au|hrblock|itp\.com\.au|sharesight|taxreturn)/;
const TAX_SUBJ = /(tax invoice|tax receipt|\bato\b|tax return|notice of assessment|income statement|payment summary|\bpayg\b|end of financial year|\beofy\b|annual (tax )?statement|interest statement|tax statement|donation receipt|tax[- ]deductible|\btfn\b|\babn\b|superannuation|super statement|1099|w-?8ben)/;
const CLAIMABLE_FROM = /(apple|microsoft|telstra|optus|\btpg\b|google|adobe|examtopics|pearson|udemy|linkedin|github|amazon web services|\baws\b|dropbox|zoom|coursera|pluralsight)/;
const CLAIMABLE_SUBJ = /(receipt|invoice|bill|statement|subscription|order|payment)/;

function fyLabel(d) {
  const y = d.getFullYear(), m = d.getMonth();
  const s = m >= 6 ? y : y - 1;
  return 'Tax/FY' + s + '-' + String((s + 1) % 100).padStart(2, '0');
}

function classify(from, subj, date) {
  const f = (from || '').toLowerCase(), s = (subj || '').toLowerCase(), t = f + ' ' + s;
  if (TAX_FROM.test(f) || TAX_SUBJ.test(s) || (CLAIMABLE_FROM.test(f) && CLAIMABLE_SUBJ.test(s))) return fyLabel(date);
  for (const [name, re] of RULES) if (re.test(t)) return name;
  if (date && date.getFullYear() < 2017) return 'Older than 2017';
  return null;
}

function run() {
  const Mail = Application('Mail');
  const acct = Mail.accounts.byName(ACCOUNT);
  const boxCache = {};
  const getBox = name => {
    if (boxCache[name]) return boxCache[name];
    let mb;
    try { mb = acct.mailboxes.byName(name); mb.name(); }
    catch (e) { acct.mailboxes.push(Mail.Mailbox({ name: name })); mb = acct.mailboxes.byName(name); }
    return (boxCache[name] = mb);
  };

  const seen = new Set();
  let moved = 0, dupes = 0;

  // De-duplicate across every mailbox in the account, then sort the source mailboxes
  const allBoxes = acct.mailboxes();
  for (const mb of allBoxes) {
    const name = mb.name();
    if (/^(trash|deleted|bin|junk|spam|sent|drafts|outbox)/i.test(name)) continue;
    const msgs = mb.messages;
    const n = msgs.length;
    if (!n) continue;
    const senders = msgs.sender(), subjects = msgs.subject(), dates = msgs.dateReceived(), sizes = msgs.messageSize();
    const isSource = SOURCES.includes(name);
    const plan = []; // [index, action, target]
    for (let i = 0; i < n; i++) {
      const key = senders[i] + '|' + subjects[i] + '|' + (dates[i] ? Math.floor(dates[i].getTime() / 60000) : '') + '|' + sizes[i];
      if (seen.has(key)) { plan.push([i, 'dup']); continue; }
      seen.add(key);
      if (isSource) {
        const target = classify(senders[i], subjects[i], dates[i]);
        if (target && target !== name) plan.push([i, 'move', target]);
      }
    }
    // act from the end so indexes stay valid
    for (let k = plan.length - 1; k >= 0; k--) {
      const [i, action, target] = plan[k];
      const m = msgs[i];
      try {
        if (action === 'dup') { Mail.delete(m); dupes++; }
        else { Mail.move(m, { to: getBox(target) }); moved++; }
      } catch (e) { /* skip a message that can't be moved */ }
    }
  }
  return 'Moved ' + moved + ' messages, binned ' + dupes + ' duplicates.';
}

run();

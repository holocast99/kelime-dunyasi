# -*- coding: utf-8 -*-
"""Build expansion candidates from azer/english-turkish-dictionary-db.

The source has 200k headwords and no IPA/examples. We keep the existing
curated entries and add common words from the requested dictionary, using
CMUdict for IPA and the project's Turkish reading rules.
"""
import json, os, re, collections, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_examples_final as ex

TEMP = os.environ['TEMP']
AZ = os.path.join(TEMP, 'azerjson', 'dictionary.json')
FREQ = os.path.join(TEMP, 'en20k.txt')
BASE = os.path.join(TEMP, 'base_2147.json')
CMU = os.path.join(TEMP, 'cmudict.dict')

BLOCK = set("""
sex sexual sexy kill killed killing die died dead death dying gun guns war wars
murder murderer shoot shooting shot bomb bombing drugs drug alcohol alcoholic beer wine
cigarette cigarettes smoking smoke prison jail thief thieves steal stole stolen robbery
hate hatred stupid idiot ugly fat divorce funeral grave cancer blood naked nude
rape suicide torture terrorist terror damn hell crap shit fuck bitch bastard whore
pregnant abortion cocaine heroin opium pistol rifle weapon weapons soldier army battle
bikini bra lingerie condom tampon prostitute porn penis vagina breast breasts
boyfriend girlfriend
anal anus balls bitch blowjob boob boobs cock cum dick dildo erotic fag faggot
genital horny incest jerk lesbian milf orgasm pussy queer semen slut sperm tits
virgin vibrator brothel heroin marijuana cannabis methamphetamine
pm re tv cd dvd pc faq rss url http www html css php sql xml json api gps usb
vhs mp3 mp4 pdf dna rna atm gdp ceo cfo usa uk eu un fbi cia nasa gmt utc est pst
google facebook twitter youtube amazon microsoft yahoo ebay myspace ipod iphone
ipad mac windows linux android java javascript photoshop wordpress blogger wikipedia
""".split())

TR_BAD_TOKENS = set("""
seks cinsel cinsiyet öldür ölüm silah savaş uyuşturucu alkol bira şarap sigara
hapishane cezaevi çıplak tecavüz intihar fuhuş penis vajina orospu pezevenk
siktir amcık şerefsiz piç taşak yarrak göt sik bok meme göğüs
""".split())
TR_BAD_SUBSTRINGS = (
    'sikiş', 'sikik', 'orospu', 'pezevenk', 'tecavüz', 'intihar', 'uyuşturucu',
    'pornografi', 'cipel', 'götveren',
)

POS_MAP = {
    'n.': 'noun', 'v.': 'verb', 'adj.': 'adjective', 'adv.': 'adverb',
    'prep.': 'preposition', 'conj.': 'conjunction', 'pron.': 'pronoun',
    'interj.': 'interjection', 'exclam.': 'interjection', 'num.': 'number',
}
SKIP_CATEGORIES = {
    'Slang', 'British Slang', 'American Slang', 'Vulgar', 'Offensive', 'Idioms',
    'Places', 'Irregular Verb', 'Abbreviation',
}

def load_cmu():
    cmu = set()
    for line in open(CMU, encoding='utf-8', errors='replace'):
        if line.strip() and not line.startswith(';;;'):
            p = line.split()
            if p:
                cmu.add(re.sub(r'\(\d+\)$', '', p[0]).lower())
    return cmu


def clean_tr(s):
    s = (s or '').strip()
    if not s:
        return ''
    s = re.sub(r'\s+', ' ', s)
    if any(ch in s for ch in ['�', '\ufffd', '\x00']):
        return ''
    if len(s) > 90:
        return ''
    if s.lower() in ('', 'yok', 'yok.'):
        return ''
    low = s.lower()
    tokens = set(re.findall(r"[a-zçğıöşüâîû]+", low))
    if tokens & TR_BAD_TOKENS:
        return ''
    for bad in TR_BAD_SUBSTRINGS:
        if bad in low:
            return ''
    if re.search(r'\b(erkek|kadın|kız|bayan)\s+(ismi|adı)\b', low):
        return ''
    if 'soyadı' in low or 'soyad' in low:
        return ''
    if 'peygamber' in low or 'tanrıça' in low:
        return ''
    return s.strip(' .;')


def aggregate(rows):
    def sort_key(x):
        c = x.get('category') or ''
        t = x.get('type') or ''
        priority = 0 if c == 'Common Usage' else 1 if c == 'General' else 2
        return (priority, 0 if t in POS_MAP else 1)
    rows = sorted(rows, key=sort_key)
    types = []
    meanings = []
    seen = set()
    raw_types = set()
    for x in rows:
        cat = x.get('category') or ''
        if cat in SKIP_CATEGORIES:
            continue
        raw_types.add((x.get('type') or '').strip())
        t = POS_MAP.get((x.get('type') or '').strip())
        if t and t not in types:
            types.append(t)
        tr = clean_tr(x.get('tr'))
        if not tr:
            continue
        if tr.lower() in seen:
            continue
        seen.add(tr.lower())
        meanings.append(tr)
        if len(meanings) >= 4:
            break
    if not types or not meanings:
        return None
    if raw_types <= {'abrev.', 'pref.', 'suf.', 'expr.', ''}:
        return None
    return types, meanings


def main():
    base = json.load(open(BASE, encoding='utf-8'))
    base_words = {w['english'].lower() for w in base['words']}
    freq = []
    for line in open(FREQ, encoding='utf-8', errors='replace'):
        w = line.strip().lower()
        if w and re.fullmatch(r'[a-z]+', w) and 2 <= len(w) <= 30 and w not in freq:
            freq.append(w)
    rank = {w: i + 1 for i, w in enumerate(freq)}
    cmu = load_cmu()
    data = json.load(open(AZ, encoding='utf-8'))
    by = collections.defaultdict(list)
    for x in data:
        w = (x.get('word') or '').strip().lower()
        tr = (x.get('tr') or '').strip()
        if not w or not tr or w in BLOCK or w in base_words:
            continue
        if not re.fullmatch(r'[a-z]+', w) or not (2 <= len(w) <= 30):
            continue
        by[w].append(x)

    names = set(ex.NAMES)
    two_letter_ok = {'go', 'be', 'do', 'we', 'he', 'me', 'my', 'no', 'of', 'on', 'or', 'so', 'to', 'up', 'us', 'it', 'is', 'in', 'if', 'as', 'at', 'by', 'an', 'am', 'hi', 'ok', 'oh'}
    selected = set(freq)
    # Also include curated Common Usage words outside the Google top20k.
    for w, rows in by.items():
        if w not in selected and any((x.get('category') == 'Common Usage') for x in rows):
            selected.add(w)

    out = []
    skipped = collections.Counter()
    for w in sorted(selected, key=lambda x: (rank.get(x, 30000), x)):
        if w in base_words or w in names or w in BLOCK:
            skipped['base/name/block'] += 1
            continue
        if len(w) == 2 and w not in two_letter_ok:
            skipped['short_abbrev'] += 1
            continue
        if w not in by or w not in cmu:
            skipped['no_source_or_cmu'] += 1
            continue
        agg = aggregate(by[w])
        if not agg:
            skipped['no_clean_meaning'] += 1
            continue
        types, meanings = agg
        out.append({
            'english': w,
            'pos': types[0],
            'pos_all': types,
            'meanings': meanings,
            'rank': rank.get(w, 20000 + len(out)),
            'frequency': rank.get(w, 99999),
        })
    out.sort(key=lambda x: (x['frequency'], x['english']))
    json.dump(out, open(os.path.join(TEMP, 'azer_new.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('base', len(base_words), 'new candidates', len(out), 'total', len(base_words) + len(out))
    print('skipped', skipped)
    print('types', collections.Counter(x['pos'] for x in out))
    for q in ['take','talk','table','support','available','environment','university','knowledge','airport','beautiful','sick','fear','fight','kiss','date','bar','ok','yeah','dragon','strawberry','banana','watermelon','technology','science','history','question','answer','language','dictionary']:
        vals = [x for x in out if x['english'] == q]
        print(q, vals[:1])
    print('first 15', [(x['english'], x['meanings'][:2]) for x in out[:15]])

if __name__ == '__main__':
    main()

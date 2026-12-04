# -*- coding: utf-8 -*-
"""Pick Tatoeba examples for the expansion words (fast, bounded pass)."""
import json, os, re, collections, time, io, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_examples_final as ex

TEMP = os.environ['TEMP']
EN = os.path.join(TEMP, 'opus', 'Tatoeba.en-tr.en')
TR = os.path.join(TEMP, 'opus', 'Tatoeba.en-tr.tr')
NEW = os.path.join(TEMP, 'azer_new.json')
OUT = os.path.join(TEMP, 'azer_examples.json')

SAFE_STARTS = {
    'i', 'you', 'he', 'she', 'it', 'we', 'they', 'this', 'that', 'these', 'those',
    'the', 'a', 'an', 'my', 'our', 'your', 'his', 'her', 'their', 'there', 'here',
    'some', 'many', 'most', 'all', 'one', 'two', 'three', 'please', 'if', 'in', 'on',
    'at', 'for', 'with', 'from', 'by', 'about', 'after', 'before', 'when', 'where',
    'what', 'who', 'why', 'how', 'do', 'does', 'did', 'can', 'could', 'would',
    'should', 'will', 'is', 'are', 'was', 'were', 'have', 'has', 'had', "let's",
}


def sentence_ok(en, tr):
    if not (12 <= len(en) <= 90) or not (8 <= len(tr) <= 110):
        return False
    if any(c in en for c in ['?', '!', '"', '“', '”', '…', ';', ':']):
        return False
    if re.search(r'[0-9]', en) or '@' in en or '#' in en or 'http' in en.lower():
        return False
    if re.search(r"[^A-Za-z .,'\-]", en):
        return False
    low = en.lower()
    toks = re.findall(r"[a-z']+", low)
    if not (3 <= len(toks) <= 14):
        return False
    if any(t in ex.TABOO_SENTENCE for t in toks):
        return False
    if any(t in ex.NAMES for t in toks):
        return False
    raw = re.findall(r"[A-Za-z']+", en)
    for i, tok in enumerate(raw):
        if tok[0].isupper() and tok != 'I':
            if i == 0:
                if tok.lower() not in SAFE_STARTS:
                    return False
            else:
                return False
    trt = re.findall(r"[A-Za-zÇĞİÖŞÜçğıöşü]+", tr)
    if any(t.lower() in ex.NAMES for t in trt):
        return False
    for i, tok in enumerate(trt):
        if i > 0 and tok[0].isupper():
            return False
    return True


def score(en, tr, target, exact):
    low = en.lower()
    toks = re.findall(r"[a-z']+", low)
    s = 10 if exact else 3
    if toks and toks[0] in {'i', 'you', 'we', 'they', 'he', 'she', 'it', 'this', 'that', 'my', 'our', 'your', 'the', 'a', 'an'}:
        s += 3
    if len(en) <= 48:
        s += 3
    elif len(en) <= 62:
        s += 1
    if ',' not in en:
        s += 1
    if len(toks) <= 9:
        s += 1
    if len(tr) <= 60:
        s += 1
    if any(x in low for x in [' because ', ' although ', ' however ', ' but ']):
        s -= 2
    if ' not ' in low or "n't" in low:
        s -= 1
    return s


def main():
    words = json.load(open(NEW, encoding='utf-8'))
    by_word = {w['english']: w for w in words}
    forms = {}
    for w in words:
        base = w['english']
        for f in ex.forms_for(base):
            forms.setdefault(f, set()).add(base)
    print('words', len(words), 'forms', len(forms))
    best = collections.defaultdict(list)
    t0 = time.time()
    count = 0
    with io.open(EN, encoding='utf-8', errors='replace') as fen, io.open(TR, encoding='utf-8', errors='replace') as ftr:
        for en, tr in zip(fen, ftr):
            en = ex.clean_sentence(en)
            tr = ex.clean_sentence(tr)
            if not en or not tr or not sentence_ok(en, tr):
                continue
            toks = re.findall(r"[a-z']+", en.lower())
            matched = set()
            for tok in toks:
                matched.update(forms.get(tok, ()))
            if not matched:
                continue
            for base in matched:
                info = by_word[base]
                exact = base in toks
                sc = score(en, tr, base, exact)
                arr = best[base]
                if len(arr) < 4:
                    arr.append((sc, en, tr))
                    arr.sort(key=lambda x: (-x[0], len(x[1]) + len(x[2])))
                elif sc > arr[-1][0]:
                    arr[-1] = (sc, en, tr)
                    arr.sort(key=lambda x: (-x[0], len(x[1]) + len(x[2])))
                del arr[4:]
            count += 1
            if count % 100000 == 0:
                print('sentences', count, 'covered', len(best), 'sec', round(time.time()-t0, 1))
    print('done', len(best), 'covered of', len(words), 'sec', round(time.time()-t0, 1))
    used = set()
    chosen = {}
    items = []
    for base, arr in best.items():
        for sc, en, tr in arr:
            items.append((sc, base, en, tr))
    items.sort(key=lambda x: (-x[0], len(x[2]) + len(x[3])))
    for sc, base, en, tr in items:
        if base in chosen:
            continue
        if en in used:
            continue
        chosen[base] = (sc, en, tr)
        used.add(en)
    for sc, base, en, tr in items:
        if base not in chosen:
            chosen[base] = (sc, en, tr)
    print('assigned', len(chosen), 'unique', len(used))
    payload = {base: {'score': sc, 'en': en, 'tr': tr} for base, (sc, en, tr) in chosen.items()}
    json.dump(payload, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    missing = [w['english'] for w in words if w['english'] not in chosen]
    print('missing', len(missing), missing[:30])
    with io.open(os.path.join(TEMP, 'azer_examples_sample.txt'), 'w', encoding='utf-8') as f:
        for w in words[:100]:
            if w['english'] in chosen:
                f.write(f"{w['english']} | {w['meanings'][:2]}\n  {chosen[w['english']][1]}\n  {chosen[w['english']][2]}\n")


if __name__ == '__main__':
    main()

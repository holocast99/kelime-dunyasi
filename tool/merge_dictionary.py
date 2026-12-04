# -*- coding: utf-8 -*-
"""Merge the expanded azer dictionary into the curated project dictionary.

Base entries keep their IDs (so favorites survive), IPA and examples.
Expanded entries use CMUdict IPA, the project reading rules and Tatoeba
examples where available. If no safe example exists the field stays empty and
the UI simply omits the example card.
"""
import json, os, re, collections, io, sys, sqlite3, datetime

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import build_dictionary as bd

TEMP = os.environ['TEMP']
BASE = os.path.join(TEMP, 'base_2147.json')
NEW = os.path.join(TEMP, 'azer_new.json')
EXAMPLES = os.path.join(TEMP, 'azer_examples.json')
OUT_JSON = os.path.join(ROOT, 'assets', 'data', 'dictionary.json')
OUT_DB = os.path.join(ROOT, 'assets', 'db', 'dictionary.db')
REPORT = os.path.join(ROOT, 'build', 'dictionary_report_v2.md')

READ_EXTRA = {
    'take': 'teyk', 'talk': 'tok', 'go': 'go', 'data': 'data', 'that': 'det',
    'more': 'mor', 'click': 'klik', 'download': 'daunlod', 'online': 'onlayn',
    'website': 'vebsayt', 'email': 'imeyl', 'internet': 'internet',
    'service': 'sörvis', 'services': 'sörvisiz', 'products': 'prodakts',
    'policy': 'polisi', 'copyright': 'kopirayt', 'available': 'eveylıbıl',
    'environment': 'envayrınmınt', 'technology': 'teknoloci', 'knowledge': 'nolıc',
    'university': 'yunivörsiti', 'government': 'gavırnmınt', 'important': 'important',
    'different': 'difırınt', 'possible': 'posıbıl', 'question': 'kvesçın',
    'answer': 'ensır', 'language': 'lengvic', 'dictionary': 'dikşınery',
    'history': 'histıri', 'science': 'sayıns', 'beautiful': 'byutiful',
    'large': 'larc', 'small': 'smol', 'people': 'pipıl', 'world': 'vörld',
    'country': 'kantri', 'school': 'skul', 'children': 'çildrın', 'family': 'femili',
}

# The base already has curated translations for these common words; do not
# overwrite them with noisier dictionary rows.
EXTRA_DROP = {
    'gay', 'gayler', 'porno', 'pornography', 'pornographic', 'fucked', 'fuckers',
    'masturbation', 'transsexual', 'transgender', 'homosexuality', 'homosexual',
    'homosexuals', 'bisexual', 'bisexuals', 'lesbians', 'lesbianism', 'lolita',
    'nelly', 'nazi', 'nazis', 'intercourse', 'sexuality', 'asexual',
}

CURATED_MEANINGS = {
    'click': ['tıklamak', 'tık sesi', 'tıklama'],
    'download': ['indirmek', 'indirme'],
    'online': ['çevrimiçi', 'internette'],
    'website': ['web sitesi', 'internet sitesi'],
    'email': ['e-posta', 'elektronik posta'],
    'internet': ['internet', 'genel ağ'],
    'service': ['hizmet', 'servis'],
    'policy': ['politika', 'ilke', 'yönetim'],
    'copyright': ['telif hakkı'],
}


def main():
    base_payload = json.load(open(BASE, encoding='utf-8'))
    base_words = base_payload['words']
    base_by = {w['english'].lower(): w for w in base_words}
    new_candidates = json.load(open(NEW, encoding='utf-8'))
    example_by = json.load(open(EXAMPLES, encoding='utf-8'))
    cmu = bd.load_cmudict()
    print('base', len(base_words), 'new', len(new_candidates), 'examples', len(example_by))

    next_id = max(w['id'] for w in base_words) + 1
    merged = list(base_words)
    added = 0
    no_ipa = []
    no_example = 0
    for cand in new_candidates:
        eng = cand['english']
        key = eng.lower()
        if key in base_by or key in EXTRA_DROP:
            continue
        ipa = bd.cmu_ipa(eng, cmu)
        if not ipa:
            no_ipa.append(eng)
            continue
        reading = READ_EXTRA.get(key) or bd.READ_OVERRIDES.get(key) or bd.ipa_to_reading(ipa)
        reading = re.sub(r'[^a-zçğıöşü ]', '', reading.lower()).strip()
        if not reading:
            reading = bd.ascii_fold(eng)
        meanings_list = CURATED_MEANINGS.get(key, cand['meanings'])
        pos_all = cand.get('pos_all') or [cand['pos']]
        # keep primary first and unique
        pos_all = list(dict.fromkeys([cand['pos']] + pos_all))
        meanings = [
            {'turkish': m, 'pos': cand['pos']}
            for m in meanings_list[:4]
            if m and not any(ch in m for ch in '�\ufffd')
        ]
        if not meanings:
            continue
        ex = example_by.get(key)
        if ex:
            example_en, example_tr, source = ex['en'], ex['tr'], 'Tatoeba'
        else:
            example_en, example_tr, source = '', '', ''
            no_example += 1
        merged.append({
            'id': next_id,
            'english': eng,
            'english_upper': eng.upper(),
            'ipa': ipa,
            'reading': reading,
            'alt_readings': bd.alt_readings(reading),
            'pos': cand['pos'],
            'pos_all': pos_all,
            'meanings': meanings,
            'example_en': example_en,
            'example_tr': example_tr,
            'example_source': source,
            'rank': int(cand.get('rank', 25000)),
            'level': 'expanded',
            'popular': 0,
        })
        next_id += 1
        added += 1

    # Stable order for JSON/DB loading; rank drives search ordering.
    merged.sort(key=lambda w: (w['rank'], w['english'].lower()))
    payload = {
        'version': 2,
        'generated': datetime.date.today().isoformat(),
        'count': len(merged),
        'sources': [
            'New General Service List 1.2 (CC BY-SA 4.0) — curated core word selection',
            'English Wiktionary / EnglishPractice compilation (MIT repository; data CC BY-SA 4.0)',
            'azer/english-turkish-dictionary-db (requested expansion source; 200k English-Turkish pairs; no license declared in repository)',
            'Carnegie Mellon University Pronouncing Dictionary (BSD-style) — IPA',
            'Tatoeba Project (CC BY 2.0 FR) — example sentences',
            'Curated readings, meanings and examples by this project',
        ],
        'words': merged,
    }
    os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
    with io.open(OUT_JSON, 'w', encoding='utf-8') as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    print('wrote JSON', len(merged), 'words', os.path.getsize(OUT_JSON))

    # SQLite
    if os.path.exists(OUT_DB):
        os.remove(OUT_DB)
    con = sqlite3.connect(OUT_DB)
    con.executescript("""
        PRAGMA foreign_keys = ON;
        CREATE TABLE words (
            id INTEGER PRIMARY KEY,
            english TEXT NOT NULL UNIQUE,
            english_upper TEXT NOT NULL,
            ipa TEXT NOT NULL,
            reading TEXT NOT NULL,
            alt_readings TEXT NOT NULL,
            pos TEXT NOT NULL,
            pos_all TEXT NOT NULL,
            example_en TEXT NOT NULL,
            example_tr TEXT NOT NULL,
            example_source TEXT NOT NULL,
            rank INTEGER NOT NULL,
            popular INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE meanings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word_id INTEGER NOT NULL REFERENCES words(id) ON DELETE CASCADE,
            turkish TEXT NOT NULL,
            pos TEXT NOT NULL,
            sort_order INTEGER NOT NULL
        );
        CREATE TABLE favorites (
            word_id INTEGER PRIMARY KEY REFERENCES words(id) ON DELETE CASCADE,
            created_at INTEGER NOT NULL
        );
        CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            query TEXT NOT NULL,
            query_norm TEXT NOT NULL,
            word_id INTEGER,
            created_at INTEGER NOT NULL
        );
        CREATE TABLE app_meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
        CREATE INDEX idx_words_english ON words(english);
        CREATE INDEX idx_words_rank ON words(rank);
        CREATE INDEX idx_meanings_word ON meanings(word_id);
        CREATE INDEX idx_meanings_turkish ON meanings(turkish);
        CREATE INDEX idx_history_created ON history(created_at DESC);
    """)
    con.execute("PRAGMA user_version = 2")
    for w in merged:
        con.execute(
            "INSERT INTO words (id, english, english_upper, ipa, reading, alt_readings, pos, pos_all, example_en, example_tr, example_source, rank, popular) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)",
            (
                w['id'], w['english'], w['english_upper'], w['ipa'], w['reading'],
                json.dumps(w['alt_readings'], ensure_ascii=False),
                w['pos'], json.dumps(w['pos_all'], ensure_ascii=False),
                w['example_en'], w['example_tr'], w['example_source'],
                w['rank'], w['popular'],
            ),
        )
        for i, m in enumerate(w['meanings']):
            con.execute(
                "INSERT INTO meanings (word_id, turkish, pos, sort_order) VALUES (?,?,?,?)",
                (w['id'], m['turkish'], m['pos'], i),
            )
    con.execute("INSERT INTO app_meta (key, value) VALUES ('seed_version', '2')")
    con.execute("INSERT INTO app_meta (key, value) VALUES ('word_count', ?)", (str(len(merged)),))
    con.commit()
    con.execute("VACUUM")
    con.commit()
    wc = con.execute('SELECT COUNT(*) FROM words').fetchone()[0]
    mc = con.execute('SELECT COUNT(*) FROM meanings').fetchone()[0]
    con.close()
    print('wrote DB', wc, 'words', mc, 'meanings', os.path.getsize(OUT_DB))

    # Report
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    examples = sum(1 for w in merged if w['example_en'])
    with io.open(REPORT, 'w', encoding='utf-8') as f:
        f.write('# Genişletilmiş Sözlük Veri Raporu\n\n')
        f.write(f'- Tarih: {datetime.date.today().isoformat()}\n')
        f.write(f'- Toplam kelime: **{len(merged)}**\n')
        f.write(f'- Anlam: **{mc}**\n')
        f.write(f'- Örnek cümle: **{examples}**\n')
        f.write(f'- Örneksiz genişletme kelimesi: **{no_example}**\n')
        f.write(f'- IPA üretilemeyen aday: **{len(no_ipa)}**\n')
        f.write(f'- Çekirdek özgün/curated kelime: {len(base_words)}\n')
        f.write(f'- azer veri kaynağından eklenen: {added}\n\n')
        f.write('## Kaynaklar\n\n')
        for s in payload['sources']:
            f.write(f'- {s}\n')
        f.write('\n## Not\n\n')
        f.write('Örneği olmayan genişletme kelimelerinde detay ekranı örnek cümle kartını gizler. '
                'Uydurma örnek üretilmemiştir; Tatoeba’da güvenli eşleşme bulunan kelimelerde örnek gösterilir.\n')
    print('wrote report', REPORT)
    print('added', added, 'no example', no_example, 'no ipa', len(no_ipa))
    print('sample', [(w['english'], w['reading'], w['meanings'][:2]) for w in merged[:5]])


if __name__ == '__main__':
    main()

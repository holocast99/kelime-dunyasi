import json, os, re, collections

TEMP = os.environ["TEMP"]
VOCAB = os.path.join(TEMP, "vocab")

BLOCK = set("""
sex sexual sexy kill killed killer die died dead death dying gun guns war wars
murder murderer shoot shooting shot bomb bombing drugs drug alcohol alcoholic beer wine
cigarette cigarettes smoking smoke prison jail thief thieves steal stole stolen robbery
hate hatred stupid idiot ugly fat divorce funeral grave cancer blood naked nude
rape suicide torture terrorist terror damn hell crap shit fuck bitch bastard whore
pregnant abortion cocaine heroin opium pistol rifle weapon weapons soldier army battle
bikini bra lingerie condom tampon prostitute porn penis vagina breast breasts
boyfriend girlfriend
""".split())

DROP_MISSING = set("""
cd dvd pc olympics olympic pacific interviewer businesswoman footballer penfriend
schoolchild schoolwork superlative superstar
""".split())

SUPPLEMENT = """
sleep like puppy kitten dolphin giraffe turtle spider ant laugh popcorn strawberry
pineapple cucumber cherry peach plum mango coconut pumpkin penguin zebra kangaroo
pirate laptop tablet geography mathematics gymnastics firefighter artist actress
librarian vet gardener builder mechanic postman hairdresser kindness skateboard
scooter pancake tasty yummy cocoa
""".split()

CUSTOM = [
    {"english": "dragon", "pos": ["noun"], "turkish_raw": "ejderha", "ipa_source": "/ˈdræɡən/", "level": "A2", "rank": 2600},
    {"english": "watermelon", "pos": ["noun"], "turkish_raw": "karpuz", "ipa_source": "/ˈwɔtərˌmɛlən/", "level": "A2", "rank": 2800},
    {"english": "yoghurt", "pos": ["noun"], "turkish_raw": "yoğurt", "ipa_source": "/ˈjoʊɡərt/", "level": "A2", "rank": 3000},
    {"english": "donut", "pos": ["noun"], "turkish_raw": "donut, halka tatlı", "ipa_source": "/ˈdoʊnʌt/", "level": "A2", "rank": 3100},
    {"english": "muffin", "pos": ["noun"], "turkish_raw": "muffin, küçük kek", "ipa_source": "/ˈmʌfɪn/", "level": "A2", "rank": 3150},
    {"english": "snowman", "pos": ["noun"], "turkish_raw": "kardan adam", "ipa_source": "/ˈsnoʊmæn/", "level": "A1", "rank": 2500},
    {"english": "seashell", "pos": ["noun"], "turkish_raw": "deniz kabuğu", "ipa_source": "/ˈsiːʃɛl/", "level": "A2", "rank": 3200},
    {"english": "sandcastle", "pos": ["noun"], "turkish_raw": "kumdan kale", "ipa_source": "/ˈsændkæsəl/", "level": "A2", "rank": 3300},
    {"english": "toddler", "pos": ["noun"], "turkish_raw": "yürümeye başlayan çocuk", "ipa_source": "/ˈtɑdlər/", "level": "B1", "rank": 3000},
    {"english": "veterinarian", "pos": ["noun"], "turkish_raw": "veteriner", "ipa_source": "/ˌvɛtərəˈnɛriən/", "level": "B1", "rank": 3300},
    {"english": "cleaning", "pos": ["noun"], "turkish_raw": "temizlik, temizleme", "ipa_source": "/ˈkliːnɪŋ/", "level": "A2", "rank": 2200},
    {"english": "washing", "pos": ["noun"], "turkish_raw": "yıkama, yıkanma", "ipa_source": "/ˈwɔʃɪŋ/", "level": "A2", "rank": 2400},
    {"english": "helping", "pos": ["noun"], "turkish_raw": "yardım etme, yardım", "ipa_source": "/ˈhɛlpɪŋ/", "level": "A2", "rank": 2300},
    {"english": "sharing", "pos": ["noun"], "turkish_raw": "paylaşma, paylaşım", "ipa_source": "/ˈʃɛrɪŋ/", "level": "A2", "rank": 2350},
    {"english": "children", "pos": ["noun"], "turkish_raw": "çocuklar", "ipa_source": "/ˈtʃɪldrən/", "level": "A1", "rank": 1200},
    {"english": "women", "pos": ["noun"], "turkish_raw": "kadınlar", "ipa_source": "/ˈwɪmɪn/", "level": "A2", "rank": 1300},
    {"english": "men", "pos": ["noun"], "turkish_raw": "erkekler", "ipa_source": "/mɛn/", "level": "A2", "rank": 1350},
]

def load_levels():
    out = {}
    for lvl in ["A1", "A2", "B1", "B2", "C1"]:
        data = json.load(open(os.path.join(VOCAB, lvl + ".json"), encoding="utf-8"))
        for w in data["words"]:
            key = w["w"].strip().lower()
            if key not in out:
                out[key] = (lvl, w)
    return out

def load_ranks():
    data = json.load(open(os.path.join(TEMP, "top3000.json"), encoding="utf-8"))
    return {w["w"].strip().lower(): w["rank"] for w in data["words"]}

def main():
    levels = load_levels()
    ranks = load_ranks()
    seen = set()
    out = []
    dropped = []

    # Base: A1 + A2 single alphabetic words, same criteria as before.
    for lvl in ["A1", "A2"]:
        data = json.load(open(os.path.join(VOCAB, lvl + ".json"), encoding="utf-8"))
        for raw in data["words"]:
            w = raw["w"].strip()
            key = w.lower()
            if key in seen:
                continue
            seen.add(key)
            if not re.fullmatch(r"[A-Za-z]+", w):
                dropped.append((w, "not_single_alpha"))
                continue
            if key in BLOCK or key in DROP_MISSING:
                dropped.append((w, "blocked_or_dropped"))
                continue
            tr = raw.get("tr", "").strip()
            if not tr:
                dropped.append((w, "no_turkish"))
                continue
            out.append({
                "english": w if w == "I" else w.lower(),
                "pos": raw.get("pos", []),
                "turkish_raw": tr,
                "ipa_source": raw.get("ipa", ""),
                "level": lvl,
                "rank": ranks.get(key, 3000 + len(out)),
            })

    # Kid-friendly supplement from higher levels
    for key in SUPPLEMENT:
        if key in seen:
            continue
        item = levels.get(key)
        if not item:
            print("supplement missing", key)
            continue
        lvl, raw = item
        if key in BLOCK:
            continue
        tr = raw.get("tr", "").strip()
        if not tr:
            continue
        seen.add(key)
        out.append({
            "english": raw["w"] if raw["w"] == "I" else raw["w"].lower(),
            "pos": raw.get("pos", []),
            "turkish_raw": tr,
            "ipa_source": raw.get("ipa", ""),
            "level": lvl,
            "rank": ranks.get(key, 3000 + len(out)),
            "supplement": True,
        })

    # Custom kid entries
    for raw in CUSTOM:
        key = raw["english"].lower()
        if key in seen:
            continue
        seen.add(key)
        out.append({**raw, "supplement": True})

    out.sort(key=lambda x: (x["rank"], x["english"].lower()))
    json.dump(out, open(os.path.join(TEMP, "final_candidates.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("final candidates", len(out))
    print("supplement count", sum(1 for w in out if w.get("supplement")))
    print("dropped", len(dropped), collections.Counter(r for _, r in dropped))
    print("levels", collections.Counter(w["level"] for w in out))
    print("missing ipa", sum(1 for w in out if not w["ipa_source"]))
    print("sample supplement", [(w["english"], w["level"], w["turkish_raw"]) for w in out if w.get("supplement")])

if __name__ == "__main__":
    main()

# -*- coding: utf-8 -*-
"""Build the offline dictionary assets.

Inputs (tool/):
  - final_candidates.json  (word list + Turkish gloss + IPA source)
  - final_examples.json    (automatically selected Tatoeba examples)
  - custom_examples.py     (curated examples that override Tatoeba)
  - ../cmudict.dict from $TEMP or tool/data (for missing IPA)

Outputs:
  - assets/db/dictionary.db
  - assets/data/dictionary.json
  - build/dictionary_report.md
"""

import json
import os
import re
import sqlite3
import sys
import io
import datetime
import collections

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from custom_examples import CUSTOM_EXAMPLES

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
TEMP = os.environ["TEMP"]
ASSETS_DB = os.path.join(ROOT, "assets", "db", "dictionary.db")
ASSETS_JSON = os.path.join(ROOT, "assets", "data", "dictionary.json")
REPORT = os.path.join(ROOT, "build", "dictionary_report.md")

# --------------------------------------------------------------------------
# IPA + Turkish reading
# --------------------------------------------------------------------------

FORCE_IPA = {
    "a": "/ə/",
    "the": "/ðə/",
    "be": "/biː/",
    "I": "/aɪ/",
    "to": "/tuː/",
    "of": "/ʌv/",
    "and": "/ænd/",
    "in": "/ɪn/",
    "it": "/ɪt/",
    "you": "/juː/",
    "he": "/hiː/",
    "she": "/ʃiː/",
    "we": "/wiː/",
    "they": "/ðeɪ/",
    "is": "/ɪz/",
    "are": "/ɑːr/",
    "was": "/wʌz/",
    "were": "/wɜːr/",
    "have": "/hæv/",
    "has": "/hæz/",
    "do": "/duː/",
    "does": "/dʌz/",
    "not": "/nɑːt/",
    "write": "/raɪt/",
    "cat": "/kæt/",
    "one": "/wʌn/",
    "two": "/tuː/",
    "four": "/fɔːr/",
    "eight": "/eɪt/",
    "great": "/ɡreɪt/",
    "read": "/riːd/",
    "live": "/lɪv/",
    "love": "/lʌv/",
    "done": "/dʌn/",
    "come": "/kʌm/",
    "some": "/sʌm/",
    "said": "/sɛd/",
    "says": "/sɛz/",
    "again": "/əˈɡen/",
    "water": "/ˈwɔːtər/",
    "beautiful": "/ˈbjuːtɪfəl/",
    "computer": "/kəmˈpjuːtər/",
    "apple": "/ˈæpəl/",
    "car": "/kɑːr/",
    "banana": "/bəˈnænə/",
    "orange": "/ˈɔːrɪndʒ/",
    "woman": "/ˈwʊmən/",
    "women": "/ˈwɪmɪn/",
    "people": "/ˈpiːpəl/",
    "children": "/ˈtʃɪldrən/",
    "school": "/skuːl/",
    "friend": "/frend/",
    "answer": "/ˈænsər/",
    "language": "/ˈlæŋɡwɪdʒ/",
    "vegetable": "/ˈvedʒtəbəl/",
    "interesting": "/ˈɪntrəstɪŋ/",
    "favorite": "/ˈfeɪvərɪt/",
    "favourite": "/ˈfeɪvərɪt/",
    "science": "/ˈsaɪəns/",
    "island": "/ˈaɪlənd/",
    "comfortable": "/ˈkʌmftərbəl/",
    "temperature": "/ˈtemprətʃər/",
    "restaurant": "/ˈrestərɑːnt/",
    "dictionary": "/ˈdɪkʃəneri/",
    "butterfly": "/ˈbʌtərflaɪ/",
    "question": "/ˈkwestʃən/",
    "science": "/ˈsaɪəns/",
    "comfortable": "/ˈkʌmftərbəl/",
    "favorite": "/ˈfeɪvərɪt/",
    "beauty": "/ˈbjuːti/",
    "period": "/ˈpɪriəd/",
    "special": "/ˈspeʃəl/",
    "sure": "/ʃʊr/",
    "busy": "/ˈbɪzi/",
    "women": "/ˈwɪmɪn/",
    "quiet": "/ˈkwaɪət/",
    "quite": "/kwaɪt/",
    "through": "/θruː/",
    "though": "/ðoʊ/",
    "thought": "/θɔːt/",
    "enough": "/ɪˈnʌf/",
    "laugh": "/læf/",
    "cough": "/kɔːf/",
    "walk": "/wɔːk/",
    "talk": "/tɔːk/",
    "half": "/hæf/",
    "calm": "/kɑːm/",
    "climb": "/klaɪm/",
    "comb": "/koʊm/",
    "thumb": "/θʌm/",
    "listen": "/ˈlɪsən/",
    "castle": "/ˈkæsəl/",
    "Christmas": "/ˈkrɪsməs/",
}

# Child-friendly Turkish readings for the words children will see most often.
READ_OVERRIDES = {
    "the": "dı", "be": "bi", "and": "end", "of": "ov", "to": "tu", "a": "e",
    "in": "in", "have": "hev", "it": "it", "you": "yu", "he": "hi", "for": "for",
    "they": "dey", "not": "not", "we": "vi", "on": "on", "with": "vid", "this": "dis",
    "I": "ay", "do": "du", "as": "ez", "at": "et", "but": "bat", "from": "from",
    "by": "bay", "will": "vil", "or": "or", "so": "so", "all": "ol", "if": "if",
    "one": "van", "would": "vud", "about": "ebaut", "can": "ken", "which": "viç",
    "there": "der", "know": "nov", "get": "get", "who": "hu", "when": "ven",
    "think": "tink", "time": "taym", "see": "si", "what": "vat", "up": "ap",
    "some": "sam", "other": "adır", "out": "aut", "good": "gud", "people": "pipıl",
    "year": "yir", "no": "no", "well": "vel", "because": "bikoz", "just": "cast",
    "come": "kam", "could": "kud", "work": "vörk", "use": "yuz", "than": "den",
    "now": "nau", "then": "den", "also": "olso", "into": "intu", "only": "onli",
    "look": "luk", "give": "giv", "first": "först", "new": "nyu", "way": "vey",
    "find": "faynd", "over": "ovır", "run": "ran", "friend": "frend",
    "teacher": "tiçır", "big": "big", "happy": "hepi", "beautiful": "byutiful",
    "red": "red", "dog": "dog", "water": "votır", "apple": "epıl", "car": "kar",
    "house": "haus", "computer": "kompütır", "book": "buk", "cat": "ket",
    "school": "skul", "play": "pley", "read": "rid", "eat": "it", "drink": "drink",
    "love": "lav", "listen": "lisın", "speak": "spik", "write": "rayt",
    "table": "teybıl", "chair": "çeır", "window": "vindov", "door": "dor",
    "sun": "san", "moon": "mun", "star": "star", "rain": "reyn", "snow": "snov",
    "mother": "madır", "father": "fadır", "brother": "bradır", "sister": "sistır",
    "family": "femili", "student": "styudınt", "doctor": "doktır",
    "body": "badi", "period": "piriod", "beauty": "byuti", "strong": "strong",
    "night": "nayt", "government": "gavırnmınt", "sleep": "slip", "laugh": "laf",
    "small": "smol", "blue": "blu", "green": "grin", "yellow": "yelov",
    "white": "vayt", "black": "blek", "orange": "orınç", "open": "opın",
    "close": "klouz", "walk": "vok", "jump": "camp", "swim": "svim", "sing": "sing",
    "dance": "dens", "draw": "dro", "paint": "peynt", "help": "help", "clean": "klin",
    "wash": "voş", "cook": "kuk", "buy": "bay", "take": "teyk", "make": "meyk",
    "like": "layk", "puppy": "papi", "kitten": "kitın", "dolphin": "dolfin",
    "giraffe": "ciref", "turtle": "törtıl", "spider": "spaydır", "ant": "ent",
    "popcorn": "popkorn", "strawberry": "strobıri", "pineapple": "paynepıl",
    "cucumber": "kyukambır", "cherry": "çeri", "peach": "piç", "plum": "plam",
    "mango": "mengo", "coconut": "kokonat", "pumpkin": "pampkin", "penguin": "pengvin",
    "zebra": "zibra", "kangaroo": "kengaru", "pirate": "payrıt", "laptop": "laptap",
    "tablet": "tablet", "geography": "ciyografi", "mathematics": "metimetiks",
    "gymnastics": "cimnastiks", "firefighter": "fayırfaytır", "artist": "artist",
    "actress": "aktres", "librarian": "laybreryın", "vet": "vet", "gardener": "gardınır",
    "builder": "bildır", "mechanic": "mekanik", "postman": "postmen",
    "hairdresser": "heirdresır", "kindness": "kayndnıs", "skateboard": "skeytbord",
    "scooter": "skutır", "pancake": "penkeyk", "tasty": "teysti", "yummy": "yami",
    "cocoa": "koko", "dragon": "dregın", "watermelon": "votırmelon", "yoghurt": "yogırt",
    "donut": "donat", "muffin": "mafin", "snowman": "snovmen", "seashell": "sişel",
    "sandcastle": "sendkesıl", "toddler": "tadlır", "veterinarian": "vetırineryın",
    "cleaning": "klinin", "washing": "voşin", "helping": "helpin", "sharing": "şerin",
    "police": "polis", "alone": "elon", "ok": "okey", "yeah": "yea", "cry": "kray",
    "afraid": "efreyd", "sad": "sed", "angry": "engri", "hey": "hey",
    "april": "eyprıl", "august": "ogıst", "broken": "brokın", "december": "disembır",
    "february": "februeri", "friday": "fraydey", "january": "cenyueri", "july": "culay",
    "lonely": "lonli", "monday": "mandey", "november": "novembır", "october": "oktobır",
    "saturday": "setırdey", "september": "septembır", "thursday": "törzdey",
    "tuesday": "tyuzdey", "wednesday": "venzdey", "aisle": "ayl", "batch": "beç",
    "sweetheart": "svithart",
    "businessman": "biznismen", "chimpanzee": "çimpenzi", "comparative": "komparativ",
    "fortunately": "forçınıtli", "grace": "greys", "granddad": "granded",
    "granny": "gremi", "grilled": "grild", "lost": "lost", "policeman": "polismen",
    "sandy": "sendi", "skateboarding": "skeytbordin", "surname": "sörneym",
    "tablespoon": "teybılspun", "unhappy": "anhapi",
    "dictionary": "dikşınery", "question": "kvesçın", "science": "sayıns",
    "comfortable": "kamftırbıl", "favorite": "feyvırit", "butterfly": "baturflay",
    "sunday": "sandey", "march": "març", "may": "mey", "june": "cun",
    "children": "çildrın", "women": "vumın", "men": "men",
    "sick": "sik", "ill": "il", "mad": "med", "fear": "fir", "lose": "luz",
    "mistake": "misteik", "error": "erır", "accident": "eksidınt", "mark": "mark",
    "maker": "meykır", "ancestor": "ensestır", "underline": "andırlayn",
    "chirp": "çırp", "stair": "steır", "rose": "rouz", "fight": "fayt",
}

DROP_WORDS = {"champagne", "armed", "affair", "clone", "max"}

MULTI = [
    ("t͡ʃ", "ç"), ("d͡ʒ", "c"), ("tʃ", "ç"), ("dʒ", "c"),
    ("aɪ", "ay"), ("eɪ", "ey"), ("ɔɪ", "oy"), ("aʊ", "av"),
    ("oʊ", "o"), ("əʊ", "o"), ("ɪə", "i"), ("eə", "e"), ("ʊə", "u"),
    ("ɑɹ", "ar"), ("ɔɹ", "or"), ("əɹ", "ır"), ("ɜɹ", "ör"), ("ɝ", "ör"), ("ɚ", "ır"),
    ("iː", "i"), ("uː", "u"), ("ɔː", "o"), ("ɑː", "a"), ("ɜː", "ö"), ("æ", "e"),
]
VOWELS = {
    "ɑ": "a", "æ": "e", "ʌ": "a", "ə": "ı", "ɚ": "ır", "ɝ": "ör", "ɛ": "e",
    "e": "e", "ɪ": "i", "i": "i", "ɔ": "o", "o": "o", "ʊ": "u", "u": "u",
    "y": "ü", "ø": "ö", "œ": "ö", "ɒ": "o", "a": "a", "ɐ": "a", "ɜ": "ö",
}
CONS = {
    "b": "b", "d": "d", "f": "f", "g": "g", "ɡ": "g", "h": "h", "k": "k",
    "l": "l", "ɫ": "l", "m": "m", "n": "n", "p": "p", "r": "r", "ɹ": "r",
    "ɾ": "r", "s": "s", "t": "t", "v": "v", "z": "z", "ç": "ç", "ş": "ş",
    "j": "y", "ʒ": "j", "θ": "t", "ð": "d", "w": "v", "ŋ": "ng", "ʔ": "",
    "q": "k", "x": "ks", "c": "k",
}
SKIP = set("ˈˌ.ːˑ̯̩̃ʰʲʷˀ/[](){}<>|‖‿")


def clean_source_ipa(raw, word):
    if word in FORCE_IPA:
        return FORCE_IPA[word]
    s = (raw or "").strip()
    if not s:
        return ""
    # Take the first /.../ or [...] group, ignoring variant notes after it.
    m = re.search(r"/([^/]+)/", s)
    if m:
        s = m.group(1)
    else:
        m = re.search(r"\[([^\]]+)\]", s)
        if m:
            s = m.group(1)
        else:
            s = s.strip("[]/ ")
    s = s.replace("ä", "æ")
    # Remove optional chunks such as (ə) and non-IPA annotations.
    s = re.sub(r"\([^)]*\)", "", s)
    s = s.replace("[", "").replace("]", "").strip()
    # Normalize ASCII g to IPA script g.
    s = s.replace("g", "ɡ")
    s = re.sub(r"\s+", "", s)
    if not s:
        return ""
    # Monosyllables do not need a stress mark.
    if len(re.findall(r"[ɑæʌəɚɝɛeɪiɔoʊuɒaɜyøœ]", s)) == 1:
        s = s.replace("ˈ", "").replace("ˌ", "")
    return "/" + s + "/"


ARPABET_IPA = {
    "AA": "ɑ", "AE": "æ", "AH": "ʌ", "AO": "ɔ", "AW": "aʊ", "AY": "aɪ",
    "B": "b", "CH": "tʃ", "D": "d", "DH": "ð", "EH": "ɛ", "ER": "ɝ",
    "EY": "eɪ", "F": "f", "G": "ɡ", "HH": "h", "IH": "ɪ", "IY": "i",
    "JH": "dʒ", "K": "k", "L": "l", "M": "m", "N": "n", "NG": "ŋ",
    "OW": "oʊ", "OY": "ɔɪ", "P": "p", "R": "ɹ", "S": "s", "SH": "ʃ",
    "T": "t", "TH": "θ", "UH": "ʊ", "UW": "u", "V": "v", "W": "w",
    "Y": "j", "Z": "z", "ZH": "ʒ",
}


def load_cmudict():
    path = os.path.join(TEMP, "cmudict.dict")
    if not os.path.exists(path):
        path = os.path.join(HERE, "data", "cmudict.dict")
    entries = {}
    if not os.path.exists(path):
        return entries
    with io.open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith(";;;"):
                continue
            parts = line.split()
            if len(parts) < 2:
                continue
            key = re.sub(r"\(\d+\)$", "", parts[0]).lower()
            if key in entries:
                continue
            entries[key] = parts[1:]
    return entries


VOWEL_BASES = {
    "AA", "AE", "AH", "AO", "AW", "AY", "EH", "ER", "EY", "IH", "IY",
    "OW", "OY", "UH", "UW",
}

ONSETS_2 = {
    ("P", "L"), ("P", "R"), ("B", "L"), ("B", "R"), ("T", "R"), ("D", "R"),
    ("K", "L"), ("K", "R"), ("G", "L"), ("G", "R"), ("F", "L"), ("F", "R"),
    ("TH", "R"), ("SH", "R"), ("S", "L"), ("S", "P"), ("S", "T"), ("S", "K"),
    ("S", "M"), ("S", "N"), ("S", "W"), ("T", "W"), ("K", "W"),
    ("P", "Y"), ("B", "Y"), ("T", "Y"), ("D", "Y"), ("K", "Y"), ("G", "Y"),
    ("F", "Y"), ("V", "Y"), ("M", "Y"), ("N", "Y"), ("HH", "Y"), ("L", "Y"),
}
ONSETS_3 = {
    ("S", "P", "L"), ("S", "P", "R"), ("S", "T", "R"), ("S", "K", "R"),
    ("S", "K", "W"), ("S", "P", "Y"), ("S", "T", "Y"), ("S", "K", "Y"),
}


def _legal_onset(seq):
    if len(seq) == 1:
        return seq[0] != "NG"
    if len(seq) == 2:
        return tuple(seq) in ONSETS_2
    if len(seq) == 3:
        return tuple(seq) in ONSETS_3
    return False


def cmu_ipa(word, cmu):
    phones = cmu.get(word.lower())
    if not phones:
        return ""
    items = []
    for p in phones:
        base = re.sub(r"\d$", "", p)
        stress = p[-1] if p and p[-1].isdigit() else ""
        sym = ARPABET_IPA.get(base)
        if sym is None:
            continue
        if base in VOWEL_BASES:
            if base == "AH" and stress == "0":
                sym = "ə"
            elif base == "ER" and stress == "0":
                sym = "ɚ"
        items.append([base, stress, sym])

    vowel_indices = [i for i, item in enumerate(items) if item[0] in VOWEL_BASES]
    if not vowel_indices:
        return ""
    for idx in vowel_indices:
        stress = items[idx][1]
        if stress not in ("1", "2"):
            continue
        prev_vowel = -1
        for j in range(idx - 1, -1, -1):
            if items[j][0] in VOWEL_BASES:
                prev_vowel = j
                break
        cluster = [items[k][0] for k in range(prev_vowel + 1, idx)]
        onset_len = 0
        for length in range(len(cluster), 0, -1):
            if _legal_onset(cluster[-length:]):
                onset_len = length
                break
        if onset_len == 0 and cluster:
            onset_len = 1
        insert_at = idx - onset_len
        mark = "ˈ" if stress == "1" else "ˌ"
        items[insert_at][2] = mark + items[insert_at][2]

    if len(vowel_indices) == 1:
        for item in items:
            item[2] = item[2].replace("ˈ", "").replace("ˌ", "")
    return "/" + "".join(item[2] for item in items) + "/"


def ipa_to_reading(ipa):
    s = ipa.strip()
    s = re.sub(r"\([^)]*\)", "", s)
    s = s.strip("/[] ")
    if not s:
        return ""
    multi = sorted(MULTI, key=lambda x: len(x[0]), reverse=True)
    out = []
    i = 0
    while i < len(s):
        matched = False
        for a, b in multi:
            if s.startswith(a, i):
                out.append(b)
                i += len(a)
                matched = True
                break
        if matched:
            continue
        ch = s[i]
        i += 1
        if ch in SKIP or ch.isspace():
            continue
        if ch in VOWELS:
            out.append(VOWELS[ch])
        elif ch in CONS:
            out.append(CONS[ch])
        else:
            low = ch.lower()
            if low in "abcdefghijklmnoprstuvyz":
                out.append(low)
    r = "".join(out)
    r = re.sub(r"([bcçdfgğhjklmnprsştvyz])\1+", r"\1", r)
    r = re.sub(r"([aeıioöuü])\1+", r"\1", r)
    return r


def ascii_fold(s):
    table = str.maketrans("çğıöşüâîû", "cgiosuaiu")
    return s.translate(table)


def phonetic_fold(s):
    s = ascii_fold(s.lower())
    s = re.sub(r"[^a-z]", "", s)
    s = s.replace("ph", "f").replace("th", "t").replace("sh", "s").replace("ch", "c")
    s = s.replace("ck", "k").replace("q", "k").replace("x", "ks").replace("w", "v")
    out = []
    for ch in s:
        if ch in "aeıioöuü":
            if ch in "eiıöü":
                out.append("e")
            elif ch in "ou":
                out.append("o")
            else:
                out.append("a")
        elif ch == "j":
            out.append("c")
        elif ch == "ğ":
            out.append("g")
        else:
            out.append(ch)
    return "".join(out)


def alt_readings(reading):
    vals = []
    for v in (reading, ascii_fold(reading), phonetic_fold(reading)):
        v = (v or "").strip().lower()
        if v and v not in vals:
            vals.append(v)
    return vals


# --------------------------------------------------------------------------
# Meanings
# --------------------------------------------------------------------------

POS_MAP = {
    "noun": "noun",
    "verb": "verb",
    "adjective": "adjective",
    "adverb": "adverb",
    "pronoun": "pronoun",
    "preposition": "preposition",
    "conjunction": "conjunction",
    "determiner": "determiner",
    "number": "number",
    "interjection": "interjection",
    "modal auxiliary": "verb",
    "be-verb": "verb",
    "do-verb": "verb",
    "have-verb": "verb",
    "infinitive-to": "preposition",
}
TR_POS_LABELS = {
    "isim": "noun",
    "fiil": "verb",
    "sıfat": "adjective",
    "zarf": "adverb",
    "zamir": "pronoun",
    "edat": "preposition",
    "bağlaç": "conjunction",
    "belirleyici": "determiner",
    "belirteç": "determiner",
    "sayı": "number",
    "ünlem": "interjection",
    "yardımcı fiil": "verb",
    "modal fiil": "verb",
    "mastar": "verb",
}


def split_top_level(text, sep):
    parts = []
    depth = 0
    cur = []
    for ch in text:
        if ch in "([":
            depth += 1
        elif ch in ")]":
            depth = max(0, depth - 1)
        if ch == sep and depth == 0:
            parts.append("".join(cur))
            cur = []
        else:
            cur.append(ch)
    parts.append("".join(cur))
    return parts


def parse_meanings(raw, pos_all):
    primary = pos_all[0] if pos_all else "noun"
    groups = []
    for group in split_top_level(raw, ";"):
        group = group.strip().strip(".")
        if not group:
            continue
        gpos = primary
        m = re.match(r"^([A-Za-zÇĞİÖŞÜçğıöşü ]{2,18})\s*:\s*(.+)$", group)
        if m and m.group(1).strip().lower() in TR_POS_LABELS:
            gpos = TR_POS_LABELS[m.group(1).strip().lower()]
            group = m.group(2).strip()
        groups.append((group, gpos))
    meanings = []
    for group, gpos in groups:
        # Pronouns, determiners, prepositions and conjunctions read better as one item.
        if gpos in ("pronoun", "determiner", "preposition", "conjunction", "number"):
            chunks = [group]
        else:
            chunks = split_top_level(group, ",")
        for chunk in chunks:
            chunk = chunk.strip(" .;")
            if not chunk:
                continue
            if len(chunk) > 160:
                chunk = chunk[:157].rstrip() + "…"
            meanings.append({"turkish": chunk, "pos": gpos})
    if not meanings:
        meanings.append({"turkish": raw.strip(), "pos": primary})
    # Deduplicate while preserving order, max 6 meanings.
    seen = set()
    deduped = []
    for m in meanings:
        key = m["turkish"]
        if key in seen:
            continue
        seen.add(key)
        deduped.append(m)
    return deduped[:6]


# --------------------------------------------------------------------------
# Build
# --------------------------------------------------------------------------

def main():
    candidates = json.load(open(os.path.join(TEMP, "final_candidates.json"), encoding="utf-8"))
    examples = json.load(open(os.path.join(TEMP, "final_examples.json"), encoding="utf-8"))
    example_by_word = {w["english"].lower(): w for w in examples}
    custom_map = {k.lower(): v for k, v in CUSTOM_EXAMPLES.items()}
    cmu = load_cmudict()
    print("cmudict entries", len(cmu))

    words = []
    skipped = []
    warnings = []
    for cand in candidates:
        english = cand["english"]
        key = english.lower()
        if key in DROP_WORDS:
            continue
        ex = example_by_word.get(key)
        custom = custom_map.get(key)
        if custom:
            example_en, example_tr = custom
            example_source = "Özgün"
        elif ex and ex.get("example_en"):
            example_en, example_tr = ex["example_en"], ex["example_tr"]
            example_source = "Tatoeba"
        else:
            skipped.append(english)
            continue

        pos_all = []
        for p in cand.get("pos", []):
            mapped = POS_MAP.get(p, p)
            if mapped not in pos_all:
                pos_all.append(mapped)
        if not pos_all:
            pos_all = ["noun"]

        meanings = parse_meanings(cand["turkish_raw"], pos_all)
        if not meanings:
            skipped.append(english)
            continue
        # The first gloss is the meaning shown on cards; use its type as the
        # headline part of speech. This fixes verbs such as "run" and "like"
        # whose source list puts a secondary noun/conjunction first.
        primary_pos = meanings[0]["pos"]
        if primary_pos in pos_all:
            pos_all = [primary_pos] + [p for p in pos_all if p != primary_pos]
        else:
            pos_all = [primary_pos] + pos_all

        ipa = clean_source_ipa(cand.get("ipa_source", ""), english)
        if not ipa:
            ipa = cmu_ipa(english, cmu)
        if not ipa:
            skipped.append(english)
            warnings.append(f"IPA bulunamadı: {english}")
            continue
        reading = READ_OVERRIDES.get(key) or ipa_to_reading(ipa)
        reading = reading.strip().lower()
        if not reading:
            reading = ascii_fold(english)
            warnings.append(f"Okunuş otomatik: {english}")
        # Keep readings strictly Turkish.
        reading = re.sub(r"[^a-zçğıöşü ]", "", reading)
        alternates = alt_readings(reading)

        if not re.search(r"\b" + re.escape(key) + r"\b", example_en.lower()):
            if key not in ("I",) and not key.endswith(("s", "es", "ed", "ing")):
                warnings.append(f"Örnekte kelime görünmüyor: {english} -> {example_en}")
        words.append({
            "english": english,
            "english_upper": english.upper(),
            "ipa": ipa,
            "reading": reading,
            "alt_readings": alternates,
            "pos": pos_all[0],
            "pos_all": pos_all,
            "meanings": meanings,
            "example_en": example_en.strip(),
            "example_tr": example_tr.strip(),
            "example_source": example_source,
            "rank": int(cand.get("rank", 9999)),
            "level": cand.get("level", ""),
            "popular": 0,
        })

    # Stable IDs: alphabetical by English. Ranking is kept separately.
    words.sort(key=lambda w: w["english"].lower())
    for i, w in enumerate(words, 1):
        w["id"] = i

    popular = {
        "apple", "car", "house", "computer", "book", "cat", "dog", "water",
        "school", "friend", "happy", "family", "sun", "moon", "star", "play",
        "read", "eat", "sleep", "love", "red", "blue", "green", "yellow",
        "big", "small", "teacher", "mother", "father", "brother", "sister",
        "table", "chair", "window", "door",
    }
    for w in words:
        w["popular"] = 1 if w["english"].lower() in popular else 0

    if len(words) < 2000:
        raise SystemExit(f"Not enough words: {len(words)}")
    print("words", len(words), "skipped", len(skipped))
    if skipped:
        print("skipped:", skipped[:40])

    # Remove internal level field from public JSON? Keep it, useful metadata.
    generated = datetime.date.today().isoformat()
    payload = {
        "version": 1,
        "generated": generated,
        "count": len(words),
        "sources": [
            "New General Service List 1.2 (CC BY-SA 4.0) — word selection",
            "English Wiktionary / Tatoeba-derived glosses via recepyagmur/EnglishPractice (MIT repository; data CC BY-SA 4.0)",
            "Carnegie Mellon University Pronouncing Dictionary (BSD-style) — IPA fallback",
            "Tatoeba Project (CC BY 2.0 FR) — example sentences",
            "Curated readings, meanings and examples by this project",
        ],
        "words": words,
    }
    os.makedirs(os.path.dirname(ASSETS_JSON), exist_ok=True)
    with io.open(ASSETS_JSON, "w", encoding="utf-8") as f:
        json.dump(payload, f, ensure_ascii=False, indent=1)
    print("wrote", ASSETS_JSON, os.path.getsize(ASSETS_JSON), "bytes")

    # SQLite
    os.makedirs(os.path.dirname(ASSETS_DB), exist_ok=True)
    if os.path.exists(ASSETS_DB):
        os.remove(ASSETS_DB)
    con = sqlite3.connect(ASSETS_DB)
    con.executescript("""
        PRAGMA journal_mode = DELETE;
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
    con.execute("PRAGMA user_version = 1")
    for w in words:
        con.execute(
            "INSERT INTO words (id, english, english_upper, ipa, reading, alt_readings, pos, pos_all, example_en, example_tr, example_source, rank, popular) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)",
            (
                w["id"], w["english"], w["english_upper"], w["ipa"], w["reading"],
                json.dumps(w["alt_readings"], ensure_ascii=False),
                w["pos"], json.dumps(w["pos_all"], ensure_ascii=False),
                w["example_en"], w["example_tr"], w["example_source"],
                w["rank"], w["popular"],
            ),
        )
        for i, m in enumerate(w["meanings"]):
            con.execute(
                "INSERT INTO meanings (word_id, turkish, pos, sort_order) VALUES (?,?,?,?)",
                (w["id"], m["turkish"], m["pos"], i),
            )
    con.execute("INSERT INTO app_meta (key, value) VALUES ('seed_version', '1')")
    con.execute("INSERT INTO app_meta (key, value) VALUES ('word_count', ?)", (str(len(words)),))
    con.commit()
    # Compact the asset.
    con.execute("VACUUM")
    con.commit()
    count = con.execute("SELECT COUNT(*) FROM words").fetchone()[0]
    meaning_count = con.execute("SELECT COUNT(*) FROM meanings").fetchone()[0]
    con.close()
    print("wrote", ASSETS_DB, os.path.getsize(ASSETS_DB), "bytes", "words", count, "meanings", meaning_count)

    # Report
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    pos_counts = collections.Counter(w["pos"] for w in words)
    source_counts = collections.Counter(w["example_source"] for w in words)
    bad_readings = [w for w in words if not re.fullmatch(r"[a-zçğıöşü ]+", w["reading"])]
    missing_ipa = [w for w in words if not w["ipa"].startswith("/")]
    with io.open(REPORT, "w", encoding="utf-8") as f:
        f.write("# Sözlük Veri Raporu\n\n")
        f.write(f"- Üretim tarihi: {generated}\n")
        f.write(f"- Kelime sayısı: **{len(words)}**\n")
        f.write(f"- Anlam sayısı: **{meaning_count}**\n")
        f.write(f"- Özgün örnek: {source_counts.get('Özgün', 0)}, Tatoeba örnek: {source_counts.get('Tatoeba', 0)}\n")
        f.write(f"- Okunuşu geçersiz: {len(bad_readings)}\n")
        f.write(f"- IPA biçimi geçersiz: {len(missing_ipa)}\n")
        f.write(f"- Uyarı sayısı: {len(warnings)}\n\n")
        f.write("## Kelime türleri\n\n")
        for p, n in pos_counts.most_common():
            f.write(f"- {p}: {n}\n")
        f.write("\n## Uyarılar\n\n")
        for w in warnings[:100]:
            f.write(f"- {w}\n")
        if len(warnings) > 100:
            f.write(f"- … ve {len(warnings)-100} uyarı daha\n")
        f.write("\n## Kaynaklar\n\n")
        for s in payload["sources"]:
            f.write(f"- {s}\n")
    print("wrote", REPORT)
    print("warnings", len(warnings))
    for w in warnings[:20]:
        print("  !", w)


if __name__ == "__main__":
    main()

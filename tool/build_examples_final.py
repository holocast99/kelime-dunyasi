import json, os, re, collections, io, time

TEMP = os.environ["TEMP"]
CAND = os.path.join(TEMP, "final_candidates.json")
EN = os.path.join(TEMP, "opus", "Tatoeba.en-tr.en")
TR = os.path.join(TEMP, "opus", "Tatoeba.en-tr.tr")

NEGATIVE = set("""
kill killed killing die died dead death dying gun guns war wars murder murderer
shoot shooting shot bomb bombing drugs drug alcohol alcoholic beer wine cigarette
cigarettes smoking smoke prison jail thief thieves steal stole stolen robbery
hate hatred stupid idiot ugly fat divorce funeral grave cancer blood naked nude
rape suicide torture terrorist terror damn hell crap shit fuck bitch bastard whore
pregnant abortion cocaine heroin opium pistol rifle weapon weapons soldier army battle
bikini bra lingerie condom tampon prostitute porn penis vagina breast breasts
sex sexual sexy boyfriend girlfriend
cry cried crying sad unhappy alone lonely lost lose loss ill sick pain hurt
afraid scared fear angry mad fight fighting broke broken crack cracked accident
police policeman policemen corpse dead body oppress oppressed embarrassed dull
robotic mistake error problem trouble wrong bad worse worst never nothing nobody
flirt menstruation menstrual period
""".split())

TABOO_SENTENCE = set("""
kill killed killing die died dead death dying gun guns war wars murder murderer
shoot shooting shot bomb bombing drugs drug alcohol alcoholic beer wine cigarette
cigarettes smoking smoke prison jail thief thieves steal stole stolen robbery
hate hatred stupid idiot ugly fat divorce funeral grave cancer blood naked nude
rape suicide torture terrorist terror damn hell crap shit fuck bitch bastard whore
pregnant abortion cocaine heroin opium pistol rifle weapon weapons soldier army battle
bikini bra lingerie condom tampon prostitute porn penis vagina breast breasts
sex sexual sexy boyfriend girlfriend
cry cried crying sad unhappy alone lonely lose lost loss ill sick pain hurt
afraid scared fear angry mad fight fighting broke broken crack cracked accident
police policeman policemen corpse body oppress oppressed embarrassed dull robotic
mistake error flÃ¶rt
""".split())

NAMES = set("""
tom mary john james robert michael william david richard joseph thomas charles
christopher daniel matthew anthony donald mark paul steven andrew kenneth george
joshua kevin brian edward ronald timothy jason jeffrey ryan jacob gary nicholas
eric stephen jonathan larry justin scott brandon benjamin samuel gregory alexander
frank patrick raymond jack dennis jerry tyler aaron jose adam henry nathan douglas
zachary peter kyle ethan walter noah jeremy christian keith roger terry gerald
harold sean austin carl arthur lawrence dylan jesse jordan bryan billy joe bruce
gabriel logan albert willie alan juan wayne elijah randy roy vincent ralph eugene
russell bobby mason philip louis
mary patricia jennifer linda elizabeth barbara susan jessica sarah karen nancy lisa
betty margaret sandra ashley kimberly emily donna michelle carol amanda dorothy
melissa deborah stephanie rebecca sharon laura cynthia kathleen amy shirley angela
helen anna brenda pamela nicole samantha katherine emma ruth christine catherine
debra rachel carolyn janet virginia maria heather diane julie joyce victoria kelly
christina joan evelyn lauren judith olivia frances martha cheryl megan andrea hannah
jacqueline ann jean alice kathryn gloria teresa doris sara janice julia marie madison
grace judy theresa beverly denise marilyn amber danielle rose brittany diana abigail
natalie jane lori alexis tiffany kayla
ankara istanbul izmir london paris
""".split())

POS_OK_STARTS = set("""
i you he she it we they the a an my your his her its our their this that these those
there here one two three four five six seven eight nine ten some many most all no not
please if in on at for with from by about after before when where what who why how
do does did can could would should will shall is are was were have has had let don't
english turkish
""".split())

IRREGULAR = {
    "be": ["am", "is", "are", "was", "were", "been", "being"],
    "have": ["has", "had", "having"],
    "do": ["does", "did", "done", "doing"],
    "go": ["goes", "went", "gone", "going"],
    "make": ["makes", "made", "making"],
    "take": ["takes", "took", "taken", "taking"],
    "see": ["sees", "saw", "seen", "seeing"],
    "come": ["comes", "came", "coming"],
    "get": ["gets", "got", "gotten", "getting"],
    "give": ["gives", "gave", "given", "giving"],
    "know": ["knows", "knew", "known", "knowing"],
    "think": ["thinks", "thought", "thinking"],
    "say": ["says", "said", "saying"],
    "tell": ["tells", "told", "telling"],
    "find": ["finds", "found", "finding"],
    "feel": ["feels", "felt", "feeling"],
    "leave": ["leaves", "left", "leaving"],
    "put": ["puts", "putting"],
    "bring": ["brings", "brought", "bringing"],
    "begin": ["begins", "began", "begun", "beginning"],
    "keep": ["keeps", "kept", "keeping"],
    "hold": ["holds", "held", "holding"],
    "write": ["writes", "wrote", "written", "writing"],
    "stand": ["stands", "stood", "standing"],
    "hear": ["hears", "heard", "hearing"],
    "let": ["lets", "letting"],
    "mean": ["means", "meant", "meaning"],
    "set": ["sets", "setting"],
    "meet": ["meets", "met", "meeting"],
    "run": ["runs", "ran", "running"],
    "pay": ["pays", "paid", "paying"],
    "sit": ["sits", "sat", "sitting"],
    "speak": ["speaks", "spoke", "spoken", "speaking"],
    "lie": ["lies", "lay", "lain", "lying"],
    "lead": ["leads", "led", "leading"],
    "read": ["reads", "reading"],
    "grow": ["grows", "grew", "grown", "growing"],
    "lose": ["loses", "lost", "losing"],
    "fall": ["falls", "fell", "fallen", "falling"],
    "send": ["sends", "sent", "sending"],
    "build": ["builds", "built", "building"],
    "understand": ["understands", "understood", "understanding"],
    "draw": ["draws", "drew", "drawn", "drawing"],
    "break": ["breaks", "broke", "broken", "breaking"],
    "spend": ["spends", "spent", "spending"],
    "cut": ["cuts", "cutting"],
    "rise": ["rises", "rose", "risen", "rising"],
    "drive": ["drives", "drove", "driven", "driving"],
    "buy": ["buys", "bought", "buying"],
    "wear": ["wears", "wore", "worn", "wearing"],
    "choose": ["chooses", "chose", "chosen", "choosing"],
    "eat": ["eats", "ate", "eaten", "eating"],
    "drink": ["drinks", "drank", "drunk", "drinking"],
    "sing": ["sings", "sang", "sung", "singing"],
    "swim": ["swims", "swam", "swum", "swimming"],
    "fly": ["flies", "flew", "flown", "flying"],
    "sleep": ["sleeps", "slept", "sleeping"],
    "wake": ["wakes", "woke", "woken", "waking"],
    "teach": ["teaches", "taught", "teaching"],
    "catch": ["catches", "caught", "catching"],
    "fight": ["fights", "fought", "fighting"],
    "win": ["wins", "won", "winning"],
    "lend": ["lends", "lent", "lending"],
    "forget": ["forgets", "forgot", "forgotten", "forgetting"],
    "forgive": ["forgives", "forgave", "forgiven", "forgiving"],
    "become": ["becomes", "became", "becoming"],
    "show": ["shows", "showed", "shown", "showing"],
    "try": ["tries", "tried", "trying"],
    "use": ["uses", "used", "using"],
    "live": ["lives", "lived", "living"],
    "love": ["loves", "loved", "loving"],
    "like": ["likes", "liked", "liking"],
    "work": ["works", "worked", "working"],
    "play": ["plays", "played", "playing"],
    "study": ["studies", "studied", "studying"],
    "watch": ["watches", "watched", "watching"],
    "wash": ["washes", "washed", "washing"],
    "dance": ["dances", "danced", "dancing"],
    "help": ["helps", "helped", "helping"],
    "call": ["calls", "called", "calling"],
    "need": ["needs", "needed", "needing"],
    "want": ["wants", "wanted", "wanting"],
    "look": ["looks", "looked", "looking"],
    "ask": ["asks", "asked", "asking"],
    "answer": ["answers", "answered", "answering"],
    "open": ["opens", "opened", "opening"],
    "close": ["closes", "closed", "closing"],
    "start": ["starts", "started", "starting"],
    "stop": ["stops", "stopped", "stopping"],
    "finish": ["finishes", "finished", "finishing"],
    "walk": ["walks", "walked", "walking"],
    "talk": ["talks", "talked", "talking"],
    "wait": ["waits", "waited", "waiting"],
    "visit": ["visits", "visited", "visiting"],
    "travel": ["travels", "traveled", "travelled", "traveling", "travelling"],
    "clean": ["cleans", "cleaned", "cleaning"],
    "cook": ["cooks", "cooked", "cooking"],
    "plant": ["plants", "planted", "planting"],
    "paint": ["paints", "painted", "painting"],
    "listen": ["listens", "listened", "listening"],
}

def forms_for(word):
    w = word.lower()
    forms = {w}
    for f in IRREGULAR.get(w, []):
        forms.add(f)
    if len(w) > 1:
        forms.add(w + "s")
        forms.add(w + "es")
        forms.add(w + "ed")
        forms.add(w + "ing")
        forms.add(w + "er")
        forms.add(w + "est")
        forms.add(w + "ly")
        if w.endswith("e"):
            forms.add(w[:-1] + "ing")
            forms.add(w + "d")
        if w.endswith("y") and len(w) > 2 and w[-2] not in "aeiou":
            forms.add(w[:-1] + "ies")
            forms.add(w[:-1] + "ied")
            forms.add(w[:-1] + "ier")
            forms.add(w[:-1] + "iest")
        if w.endswith(("s", "x", "ch", "sh")):
            forms.add(w + "es")
            forms.add(w + "ed")
        if w.endswith("ie"):
            forms.add(w[:-2] + "ying")
    return forms

def clean_sentence(s):
    return re.sub(r"\s+", " ", s.replace("\u00a0", " ")).strip()

def first_pos(pos):
    p = (pos or ["noun"])[0]
    return {"be-verb": "verb", "do-verb": "verb", "have-verb": "verb", "modal auxiliary": "verb", "infinitive-to": "verb"}.get(p, p)

def is_good_pair(en, tr, target):
    if not (14 <= len(en) <= 80) or not (8 <= len(tr) <= 100):
        return False
    if any(c in en for c in ['"', "â€œ", "â€", "â€¦"]):
        return False
    if "?" in en or "!" in en or ";" in en or ":" in en:
        return False
    if re.search(r"[0-9]", en):
        return False
    if re.search(r"[^A-Za-z .,'\-]", en):
        return False
    if "@" in en or "#" in en or "http" in en.lower():
        return False
    low = en.lower()
    toks = re.findall(r"[a-z']+", low)
    if len(toks) < 3 or len(toks) > 14:
        return False
    if any(t in TABOO_SENTENCE for t in toks):
        return False
    if any(t in NAMES for t in toks):
        return False
    raw_toks = re.findall(r"[A-Za-z']+", en)
    for i, tok in enumerate(raw_toks):
        if tok[0].isupper() and tok != "I":
            if i == 0:
                if tok.lower() not in POS_OK_STARTS:
                    return False
            else:
                return False
    tr_toks = re.findall(r"[A-Za-zÃ‡ÄÄ°Ã–ÅÃœÃ§ÄŸÄ±Ã¶ÅŸÃ¼]+", tr)
    if any(t.lower() in NAMES for t in tr_toks):
        return False
    for i, tok in enumerate(tr_toks):
        if i > 0 and tok[0].isupper():
            return False
    if target not in low:
        return False
    # reject hyphens around target
    if re.search(rf"[A-Za-z]-{re.escape(target)}\b|\b{re.escape(target)}-[A-Za-z]", en, re.I):
        return False
    return True

def common_vocab():
    path = os.path.join(TEMP, "google10k.txt")
    words = set()
    if os.path.exists(path):
        for line in open(path, encoding="utf-8", errors="replace"):
            w = line.strip().lower()
            if w:
                words.add(w)
    return words

COMMON = None

def score_pair(en, tr, target, pos, forms):
    global COMMON
    low = en.lower()
    toks = re.findall(r"[a-z']+", low)
    score = 0
    exact = target in toks
    if exact:
        score += 8
    elif any(f in toks for f in forms if f != target):
        score += 2
    if 4 <= len(toks) <= 9:
        score += 3
    elif len(toks) <= 12:
        score += 1
    if "," not in en:
        score += 1
    if len(en) <= 40:
        score += 2
    elif len(en) <= 55:
        score += 1
    if len(tr) <= 55:
        score += 1
    if any(x in low for x in [" because ", " although ", " however ", " but ", " which ", " while "]):
        score -= 2
    if not COMMON:
        COMMON = common_vocab()
    rare = 0
    for t in toks:
        if len(t) > 2 and t not in COMMON and t not in forms_for(target):
            rare += 1
    score -= min(rare, 4)

    idx = [i for i, t in enumerate(toks) if t == target]
    if not idx:
        idx = [i for i, t in enumerate(toks) if t in forms_for(target) and t != target]
    prev = toks[idx[0]-1] if idx and idx[0] > 0 else ""
    nxt = toks[idx[0]+1] if idx and idx[0]+1 < len(toks) else ""

    if pos in ("noun",):
        if prev in ("the", "a", "an", "my", "your", "his", "her", "our", "their", "this", "that", "these", "those", "some", "any", "every", "no"):
            score += 4
        if toks and toks[0] in ("the", "a", "an", "my", "this", "that", "our", "their"):
            score += 1
        if prev in ("to", "can", "will", "would", "should", "must", "may", "might"):
            score -= 3
        if nxt in ("is", "are", "was", "were"):
            score += 1
    elif pos == "verb":
        if prev in ("i", "you", "we", "they", "he", "she", "it", "to", "can", "could", "will", "would", "should", "must", "may", "might", "let's", "don't", "doesn't", "didn't", "please"):
            score += 4
        if toks and toks[0] in ("i", "you", "we", "they", "he", "she", "it"):
            score += 2
        if prev in ("has", "have", "had", "been", "was", "were", "is", "are", "am", "being"):
            score -= 4
        if not exact:
            score -= 2
    elif pos == "adjective":
        if prev in ("is", "are", "was", "were", "very", "so", "really", "too", "quite", "look", "looks", "feel", "feels"):
            score += 3
        if toks and toks[0] in ("it", "this", "that", "she", "he", "the", "my"):
            score += 1
        if nxt and nxt not in ("and", "or", "but", "is", "are", "was", "were"):
            score += 1
    elif pos == "adverb":
        if idx and idx[0] >= len(toks) - 3:
            score += 2
    if any(w in low for w in ["happy", "love", "like", "enjoy", "beautiful", "good", "great", "fun", "play", "friend", "family", "smile", "nice", "wonderful", "favorite", "delicious", "help", "thank"]):
        score += 3
    if any(w in low for w in ["never", "nothing", "nobody", "no one", "alone", "sad", "cry", "ill", "sick"]):
        score -= 6
    return score

def main():
    candidates = json.load(open(CAND, encoding="utf-8"))
    by_word = {w["english"].lower(): w for w in candidates}
    forms = {}
    for w in candidates:
        base = w["english"].lower()
        for f in forms_for(base):
            if f in by_word and f != base:
                continue
            forms.setdefault(f, set()).add(base)
    print("candidates", len(candidates), "forms", len(forms))
    t0 = time.time()
    best = collections.defaultdict(list)
    with io.open(EN, encoding="utf-8", errors="replace") as fen, io.open(TR, encoding="utf-8", errors="replace") as ftr:
        for lineno, (en, tr) in enumerate(zip(fen, ftr), 1):
            en = clean_sentence(en)
            tr = clean_sentence(tr)
            if not en or not tr:
                continue
            low = en.lower()
            toks = set(re.findall(r"[a-z']+", low))
            matched = set()
            for t in toks:
                matched.update(forms.get(t, ()))
            if not matched:
                continue
            for base in matched:
                if not is_good_pair(en, tr, base):
                    continue
                pos = first_pos(by_word[base]["pos"])
                sc = score_pair(en, tr, base, pos, forms_for(base))
                arr = best[base]
                item = (sc, en, tr)
                if len(arr) < 12:
                    arr.append(item)
                elif sc > arr[-1][0]:
                    arr.append(item)
                arr.sort(key=lambda x: (-x[0], len(x[1]) + len(x[2])))
                del arr[12:]
            if lineno % 100000 == 0:
                print("processed", lineno, "covered", len(best), "sec", round(time.time()-t0,1))
    print("done", len(best), "covered of", len(candidates), "sec", round(time.time()-t0,1))
    missing = [w["english"] for w in candidates if w["english"].lower() not in best]
    print("missing", len(missing), missing[:120])

    used = set()
    examples = {}
    items = []
    for base, arr in best.items():
        for sc, en, tr in arr:
            items.append((sc, base, en, tr))
    items.sort(key=lambda x: (-x[0], len(x[2]) + len(x[3])))
    for sc, base, en, tr in items:
        if base in examples:
            continue
        if en in used:
            continue
        examples[base] = (sc, en, tr)
        used.add(en)
    for sc, base, en, tr in items:
        if base not in examples:
            examples[base] = (sc, en, tr)
    print("assigned", len(examples), "unique", len(set(v[1] for v in examples.values())))
    out = []
    for w in candidates:
        base = w["english"].lower()
        if base in examples:
            sc, en, tr = examples[base]
            out.append({**w, "example_en": en, "example_tr": tr, "example_score": sc, "example_source": "Tatoeba"})
        else:
            out.append({**w, "example_en": "", "example_tr": "", "example_score": 0, "example_source": ""})
    json.dump(out, open(os.path.join(TEMP, "final_examples.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    sample = [w for w in out if w["english"] in ("apple", "car", "house", "computer", "beautiful", "water", "run", "happy", "dog", "cat", "school", "book", "the", "a", "and", "of", "I", "you", "big", "red", "eat", "sleep", "friend", "teacher", "table", "sun", "rain", "play", "read", "government", "period", "body", "beauty", "strong", "night", "doctor")]
    with io.open(os.path.join(TEMP, "final_sample.txt"), "w", encoding="utf-8") as bio:
        for w in sample:
            bio.write(json.dumps({k: w[k] for k in ("english", "turkish_raw", "example_en", "example_tr", "example_score")}, ensure_ascii=False) + "\n")
    print("sample written")

if __name__ == "__main__":
    main()


"""Propose CBSRMT categories (up to 3 per episode) from genres, adaptations and synopsis keywords.

Input: a CSV of the show's episodes (episode_id, episode_number, title, synopsis, genres, adapted)
exported from crv; output: cbsrmt-categories.json. Used to seed V0016.

Usage: python tools/cbsrmt_categories.py cbsrmt-episodes.csv
"""
import csv, re, sys, json, collections

ROWS = list(csv.DictReader(open(sys.argv[1] if len(sys.argv) > 1 else 'cbsrmt-episodes.csv', encoding='utf-8-sig')))

# genre -> (category, weight)
GENRE = {
    'Detective': [('crime', 3)], 'Mystery': [('crime', 2), ('suspense', 1)], 'Courtroom Drama': [('crime', 3)],
    'Suspense': [('suspense', 3)], 'Horror': [('horror', 3)], 'Historical': [('historical', 3)],
    'Fantasy': [('fantasy', 3)], 'Science Fiction': [('science-fiction', 4)], 'Westerns': [('western', 4)],
}

KW = {
    'supernatural': (3, r"ghost|ghostly|spirit|spirits|haunt\w*|phantom|spectre|specter|apparition|curse[ds]?|witch\w*|warlock|"
                       r"seance|séance|medium|psychic|clairvoyan\w*|reincarnat\w*|possess(ed|ion)|demon\w*|devil|satan\w*|"
                       r"voodoo|occult|afterlife|beyond the grave|from the dead|back from the dead|come back to life|"
                       r"returns? from the grave|premonition\w*|prophec\w*|fortune[- ]teller|tarot|poltergeist|vampire\w*|"
                       r"werewol\w*|banshee|soul|souls|immortal\w*|undead|zombie\w*|black magic|sorcer\w*|resurrect\w*|"
                       r"dead (husband|wife|man|woman|girl|boy|brother|sister|mother|father)|deathbed|from beyond|"
                       r"supernatural|other world|limbo|purgatory|angel of death|visions?|back to life|astral|out of (his|her) body|"
                       r"collector of souls|heaven|hell\b|wills? (her|him) back|everything (he|she) paints"),
    'horror':       (2, r"monster\w*|vampire\w*|werewol\w*|creature|corpse\w*|grave|graveyard|cemetery|crypt|tomb|"
                       r"buried alive|mutilat\w*|decapitat\w*|severed|blood\w*|terror|terrif\w*|horrible|horrifying|"
                       r"gruesome|macabre|zombie\w*|ghoul\w*|beast|rats|mummy|body snatch\w*|torture\w*|"
                       r"mad scientist|madman|maniac|insane killer|cannibal\w*"),
    'psychological':(3, r"insan\w*|madness|mad\b|lunatic|asylum|sanitarium|mental hospital|mental institution|psychiatri\w*|"
                       r"psychiatrist|psychologist|therapist|amnesia|memory|memories|nightmare\w*|dream\w*|hallucinat\w*|"
                       r"obsess\w*|paranoi\w*|delusion\w*|split personality|personality|breakdown|neurotic|guilt|"
                       r"conscience|sanity|hypno\w*|losing (her|his) mind|lose (her|his) mind|going mad|imagin\w*|"
                       r"mind\b|identity|double|twin\w*|doppelg\w*|jealous\w*|tormen\w*|driven to"),
    'crime':        (2, r"murder\w*|kill\w*|detective\w*|police\w*|cop\b|cops|inspector|sheriff|lieutenant|sergeant|"
                       r"investigat\w*|robber\w*|rob\b|robs|thief|thieves|steal\w*|stole\w*|heist|burglar\w*|"
                       r"blackmail\w*|kidnap\w*|ransom|embezzl\w*|swindl\w*|con man|con artist|fraud\w*|"
                       r"gangster\w*|mob\b|mafia|hit ?man|criminal\w*|crime\w*|prison\w*|convict\w*|jail\w*|"
                       r"trial|lawyer|attorney|district attorney|jury|alibi|suspect\w*|poison\w*|smuggl\w*|"
                       r"spy|spies|espionage|agent|counterfeit\w*|assassin\w*|bank"),
    'suspense':     (1, r"trap\w*|danger\w*|escape\w*|threat\w*|stalk\w*|plot\w*|scheme\w*|secret\w*|mysterious|"
                       r"disappear\w*|vanish\w*|deadly|fear\w*|deceiv\w*|decept\w*|double[- ]cross\w*|revenge|"
                       r"vengeance|race against|trapped|hunted|pursu\w*|betray\w*"),
    'science-fiction': (3, r"robot\w*|android\w*|computer\w*|space ?ship\w*|spacecraft|astronaut\w*|planet\w*|alien\w*|"
                       r"martian\w*|outer space|space station|space shuttle|time machine|time travel\w*|future|"
                       r"22nd century|21st century|year 2\d\d\d|experiment\w*|scientist\w*|laborator\w*|invent\w*|"
                       r"genetic\w*|clone\w*|cloning|nuclear|atomic|radiation|ufo|flying saucer|galax\w*|"
                       r"mutant\w*|serum|formula|machine"),
    'western':      (3, r"cowboy\w*|ranch\w*|frontier|outlaw\w*|gunfight\w*|gunslinger\w*|stagecoach|saloon|"
                       r"wild west|old west|cattle|homestead\w*|marshal|posse|indian territory|wagon train|"
                       r"gold rush|prospector\w*|desperado\w*|rustler\w*|apache|comanche|sioux|cavalry|"
                       r"tombstone|dodge city|deadwood|arizona territory|texas ranger\w*"),
    'historical':   (3, r"\b1[0-8]\d\d\b|\b190\d\b|\b191\d\b|century|centuries|ancient|medieval|middle ages|renaissance|"
                       r"roman\w*|rome\b|caesar|egypt\w*|pharaoh\w*|greek|greece|viking\w*|knight\w*|king\b|queen\b|"
                       r"emperor|empress|tsar|czar|napoleon\w*|revolution\w*|civil war|world war|nazi\w*|"
                       r"gestapo|confedera\w*|union army|colonial|pilgrim\w*|elizabethan|victorian|"
                       r"french revolution|guillotine|crusade\w*|pompeii|inquisition|plague|abraham lincoln|"
                       r"lincoln|george washington|benjamin franklin|17th|18th|19th|1600s|1700s|1800s"),
    'fantasy':      (3, r"genie|djinn|wish(es)?\b|magic\w*|magician\w*|enchant\w*|fairy|fairies|elf|elves|dwarf|"
                       r"dragon\w*|unicorn\w*|leprechaun\w*|mermaid\w*|wizard\w*|spell\b|spells|talisman|amulet|"
                       r"bottle imp|faust\w*|deal with the devil|sells? (his|her) soul|bargain with|"
                       r"invisible|shrink\w*|turns into|transform\w*|immortal\w*|fountain of youth|"
                       r"time stands still|kingdom|legend\w*|myth\w*|gods?\b|goddess\w*|olympus|"
                       r"atlantis|lost city|shangri"),
}
KW = {k: (w, re.compile(r'\b(?:' + p + r')', re.I)) for k, (w, p) in KW.items()}

HOLMES = re.compile(r"hound of the baskervilles|sign of the four|study in scarlet|red-headed league|boscombe|speckled band|"
                    r"scandal in bohemia|blue carbuncle|beryl coronet|gloria scott|priory school|musgrave|naval treaty|"
                    r"reigate|\bholmes\b|\bwatson\b", re.I)

FAVORITES = {1, 1399, 44, 50, 57, 66, 85, 87, 101, 105, 107, 118, 129, 143, 183, 185, 197, 198, 201, 202, 203, 233,
             264, 269, 279, 318, 402, 408, 411, 412, 413, 414, 444, 470, 471, 472, 473, 474, 475, 476, 482, 510,
             586, 605, 609, 613, 622, 623, 628, 639, 641, 643, 657, 673, 680, 685, 688, 699, 721, 744, 778, 956,
             1013, 1015, 1035, 1045, 1046, 1047, 1048, 1049, 1238, 1245, 1275, 1276, 1277, 1278, 1279}

# Famous adaptations whose one-line synopses undersell them.
OVERRIDE = {
    57: ['horror', 'supernatural'], 66: ['horror', 'psychological'], 85: ['horror', 'supernatural'],
    107: ['horror', 'psychological'], 129: ['supernatural', 'psychological'], 197: ['horror', 'psychological'],
    198: ['crime', 'horror'], 201: ['horror', 'supernatural'], 202: ['psychological', 'horror'],
    203: ['crime', 'horror'], 233: ['horror', 'historical'], 264: ['horror', 'suspense'],
    318: ['horror', 'supernatural'], 402: ['supernatural', 'historical'],
    470: ['historical', 'supernatural'], 471: ['historical', 'crime'], 472: ['historical'],
    473: ['historical', 'psychological'], 474: ['historical', 'supernatural'], 475: ['historical', 'crime'],
    476: ['historical'], 605: ['historical', 'suspense'], 643: ['historical', 'supernatural'],
    699: ['historical', 'fantasy'], 744: ['fantasy'], 411: ['fantasy', 'historical'],
}

def classify(r):
    text = f"{r['title']}. {r['synopsis']}"
    score = collections.Counter()
    for g in filter(None, r['genres'].split('|')):
        for cat, w in GENRE.get(g, []):
            score[cat] += w
    for cat, (w, rx) in KW.items():
        hits = len(set(m.group(0).lower() for m in rx.finditer(text)))
        if hits:
            score[cat] += w * min(hits, 3)
    adapted = r['adapted']
    cats = []
    if 'Doyle' in adapted and HOLMES.search(adapted + ' ' + text):
        cats.append('sherlock-holmes')
        score['crime'] += 4
    # ghosts etc. make horror-ish keywords count toward supernatural rather than both
    top = score.most_common(1)[0][1] if score else 0
    ranked = [c for c, s in score.most_common() if s >= max(2, top * 0.4) and c not in cats and not (c == 'suspense' and s < 3)]
    for c in ranked:
        if len(cats) >= 3:
            break
        cats.append(c)
    if not cats:
        cats = [score.most_common(1)[0][0]] if score else ['suspense']
    n = int(r['episode_number'])
    if n in OVERRIDE:
        cats = list(OVERRIDE[n])
    if n in FAVORITES:
        cats = (cats[:2] if len(cats) >= 3 else cats) + ['classic-favorites']
    return cats

out = {}
for r in ROWS:
    out[int(r['episode_id'])] = (int(r['episode_number']), r['title'], classify(r))

if __name__ == '__main__':
    cnt = collections.Counter(c for _, _, cs in out.values() for c in cs)
    per = collections.Counter(len(cs) for _, _, cs in out.values())
    print(json.dumps(cnt.most_common(), indent=0)); print('per-episode', dict(per))
    json.dump({k: v[2] for k, v in out.items()}, open('cbsrmt-categories.json', 'w'))

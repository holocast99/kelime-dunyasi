import json, os, re

d = json.load(open(r'C:\X\sözlük\assets\data\dictionary.json', encoding='utf-8'))
bad_head = set('sex sexual sexy fuck shit bitch whore porn penis vagina naked nude rape suicide kill murder gun war drug alcohol beer wine cigarette prison gay lesbian homosexual intercourse orgasm masturbation condom'.split())
bad_tr = ['seks', 'cinsel', 'tecavüz', 'intihar', 'pornografi', 'orospu', 'pezevenk', 'uyuşturucu', 'sikik', 'siktir', 'amcık', 'yarrak', 'taşak', 'götveren']
hits = []
for w in d['words']:
    h = w['english'].lower()
    if h in bad_head or any(b in w['english'].lower() for b in {'fuck', 'porn', 'nazi'}):
        hits.append((w['english'], 'HEAD', [m['turkish'] for m in w['meanings']]))
        continue
    text = ' '.join(m['turkish'] for m in w['meanings']).lower()
    if any(b in text for b in bad_tr):
        hits.append((w['english'], 'TR', [m['turkish'] for m in w['meanings']]))
print('hits', len(hits))
for h in hits[:100]:
    print(h)

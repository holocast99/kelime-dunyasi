import io

repls = {
    '20.550': '20.526',
    '20.550 kelime': '20.526 kelime',
    '67.770': '67.690',
    '12.619': '12.608',
    '12.335': '12.324',
    '7.931': '7.918',
    '18.403': '18.379',
    '18.404': '18.379',
}
# Numbers changed by the safety filter: calculate exact Tatoeba total.
# base Tatoeba 1863 + expansion chosen examples (12608 - 284 original - 2147?).
# The report distinguishes 12,608 total examples, 284 original, so Tatoeba = 12,324.
for p in [
    r'C:\X\sözlük\README.md',
    r'C:\X\sözlük\TEST_RAPORU.md',
    r'C:\X\sözlük\NOTICE.md',
    r'C:\X\sözlük\dist\MAIL_METNI.txt',
    r'C:\X\sözlük\dist\KelimeDunyasi-1.1.0.eml',
]:
    s = io.open(p, encoding='utf-8').read()
    for a, b in repls.items():
        s = s.replace(a, b)
    # A couple of sentences use the old counts without separators.
    s = s.replace('20550', '20526').replace('67770', '67690')
    io.open(p, 'w', encoding='utf-8').write(s)

# docs report from the fresh build
src = io.open(r'C:\X\sözlük\build\dictionary_report_v2.md', encoding='utf-8').read()
io.open(r'C:\X\sözlük\docs\VERI_RAPORU.md', 'w', encoding='utf-8').write(src)
print('done')

"""assemble.py -- writes RESULTS.md from the two templates and the status texts in status_texts.json (agent h1).
The tables of Part 2 are generated from forced/hyp_at_best.json and forced/classes_h1.md."""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
T = json.load(open(os.path.join(HERE, 'status_texts.json'), encoding='utf-8'))
p1 = open(os.path.join(HERE, 'RESULTS_template.md'), encoding='utf-8').read()
p2 = open(os.path.join(HERE, 'RESULTS_part2_template.md'), encoding='utf-8').read()

# table of F1
hb = json.load(open(os.path.join(HERE, 'forced', 'hyp_at_best.json')))
rows = ['| configuration | pattern | (H1a) | (H1b) | (H1c) | length of the interval of s | of s\' | slack of (G) |', '|---|---|---|---|---|---|---|---|']
rows.append('| side-U control packing of class (10,12,13,19) | P2 | 0.1464 | 0.1464 | 0.5000 | 0.989 | 0.667 | 0.667 |')
for k in sorted(hb, key=lambda s: eval(s)):
    r = hb[k]
    rows.append('| forced configuration of %s | A | %.4f | %.4f | %.4f | %.3f | %.3f | %.3f |' % (
        k.replace(' ', ''), min(x['h1a'] for x in r), min(x['h1b'] for x in r), min(x['h1c'] for x in r), min(x['s_len'] for x in r), min(x['sp_len'] for x in r), min(x['g'] for x in r)))
T['P2-TABLE-HYP'] = '\n'.join(rows)
cm = os.path.join(HERE, 'forced', 'classes_h1_short.md')   # class table and piece table; classes_h1.md adds one row per certificate
T['P2-CLASS-TABLE'] = open(cm).read().strip() if os.path.exists(cm) else '(table not yet written)'
p3 = open(os.path.join(HERE, 'RESULTS_part3_template.md'), encoding='utf-8').read()
out = p1 + '\n\n' + p2 + '\n\n' + p3
for _ in range(2):                                  # two passes: a status text may contain a table placeholder
    for k in sorted(T, key=len, reverse=True):
        out = out.replace(k, T[k])
left = [w for w in ('VERSION-TIME', 'GRID-HOURS', 'TREES-PARAGRAPH', 'NEXT-STEPS', 'P2-ANSWER-STATUS', 'P2-F5', 'P2-F6', 'P2-LIMITS', 'P2-NEXT', 'P2-TABLE-HYP', 'P2-CLASS-TABLE', 'TOP-SUMMARY') if w in out]
open(os.path.join(HERE, 'RESULTS.md'), 'w', encoding='utf-8').write(out)
print('written RESULTS.md, %d characters; placeholders left: %s' % (len(out), left))

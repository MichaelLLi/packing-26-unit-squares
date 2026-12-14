"""cb_axioms.py NEW_LOG(.gz) OLD_LOG(.gz) OUT.json -- compare the output of the final file of this run with the
earlier log (lean/verification/final_s26.log.gz): the #check lines, the axioms of s26 (as a list and as a set,
by family) and the #eval line.  The earlier log ends with a line of tools/mk_ext.sh, which this run does not
print (lean is called directly)."""
import sys, json, gzip, re, collections


def read(p):
    op = gzip.open if p.endswith('.gz') else open
    return op(p, 'rt', encoding='utf-8').read()


def parse(t):
    i = t.index("'s26' depends on axioms: [")
    j = t.index(']', i)
    ax = [x.strip() for x in t[i + len("'s26' depends on axioms: ["):j].split(',')]
    before = t[:i].rstrip('\n').split('\n')
    after = [l for l in t[j + 1:].split('\n') if l.strip()]
    return before, ax, after


def fam(a):
    if a in ('propext', 'Classical.choice', 'Quot.sound'):
        return 'standard'
    if 'sorryAx' in a:
        return 'sorryAx'
    m = re.match(r'(Classes_master|TreeClass|TreeFacts)\.', a)
    return (m.group(1) + ' native_decide') if m and a.endswith('._native.native_decide.ax_1_1') else 'other'


new, old = read(sys.argv[1]), read(sys.argv[2])
nb, na, nf = parse(new); ob, oa, of = parse(old)
res = dict(new_lines=new.count('\n'), old_lines=old.count('\n'), check_lines_equal=nb == ob, new_check_lines=nb,
           axioms_new=len(na), axioms_old=len(oa), distinct_new=len(set(na)), same_list_in_order=na == oa, same_set=set(na) == set(oa),
           only_in_new=sorted(set(na) - set(oa))[:50], only_in_old=sorted(set(oa) - set(na))[:50],
           families_new=dict(collections.Counter(fam(a) for a in na)), families_old=dict(collections.Counter(fam(a) for a in oa)),
           eval_new=nf[:1], eval_old=of[:1], lines_after_new=nf, lines_after_old_without_mk_ext_line=[l for l in of if not l.startswith('module Final/S26.lean')],
           text_equal_without_mk_ext_line=new.rstrip('\n') == '\n'.join(l for l in old.rstrip('\n').split('\n') if not l.startswith('module Final/S26.lean')))
json.dump(res, open(sys.argv[3], 'w', encoding='utf-8'), indent=1, ensure_ascii=False)
print(json.dumps({k: v for k, v in res.items() if k not in ('only_in_new', 'only_in_old')}, ensure_ascii=True, indent=1))

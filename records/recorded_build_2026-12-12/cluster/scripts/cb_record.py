"""cb_record.py OUT.json -- digests of the sources this run uses, read from the clone ($R/repo), compared with the
digests the repository records (lean/verification/build-receipt.json, the frozen-source table of
docs/LEAN_FACTS.md as first 16 digits)."""
import os, sys, json, hashlib, re, glob

R = os.environ['R']; REPO = os.path.join(R, 'repo')


def sha(p):
    return hashlib.sha256(open(p, 'rb').read()).hexdigest()


out = dict()
rc = json.load(open(os.path.join(REPO, 'lean', 'verification', 'build-receipt.json'), encoding='utf-8'))
out['receipt_sources'] = {k: dict(recorded=v, clone=sha(os.path.join(REPO, k)), equal=sha(os.path.join(REPO, k)) == v)
                          for k, v in rc['source_sha256'].items() if k != 'note'}
chk = ['lean/SqCheck.lean', 'lean/SqCli.lean', 'lean/SqClass.lean', 'lean/SqTreeCli.lean', 'lean/SqClassTree.lean'] + \
      sorted('lean/SqCheck/' + os.path.basename(p) for p in glob.glob(os.path.join(REPO, 'lean', 'SqCheck', '*.lean')))
doc = open(os.path.join(REPO, 'docs', 'LEAN_FACTS.md'), encoding='utf-8').read()
frozen = {}
for m in re.finditer(r'^\| `([^`]+)` \| `?([0-9a-f]{16})`? \|', doc, re.M):
    frozen[m.group(1)] = m.group(2)
out['checker_sources'] = {}
for k in chk:
    s = sha(os.path.join(REPO, k)); short = k[len('lean/'):]
    f = frozen.get(short) or frozen.get(os.path.basename(k))
    out['checker_sources'][k] = dict(sha256=s, frozen_table_16=f, equal_to_table=(s[:16] == f) if f else None)
tools = ['lean/tools/gen_fact.py', 'lean/tools/gen_s26.py', 'lean/tools/mk_ext.sh', 'lean/tools/split_tree.py', 'lean/tools/bundle_tree.py',
         'lean/tools/gen_class_facts.py', 'lean_facts/tools/trees_L5/gen_class_facts.py', 'lean_facts/tools/trees_L5/gen_class_facts_split.py',
         'lean_facts/tools/trees_L5/mk_desc.py', 'lean_facts/tools/trees_L5/mk_stage.py', 'lean_facts/tools/trees_L5/split_tree.py',
         'lean_facts/tools/exclusion_L3/gen_fact.py', 'scripts/rebuild_lean_facts.py', 'scripts/reproduce_exact_value.py',
         'independent_check/gen_f1.py', 'exclusion/sqlib.py', 'exclusion_L0/c5/c5lib.py',
         'exclusion/engine_v1.cpp', 'exclusion_L0/c5/engine_c5v1.cpp', 'exclusion_L0/c5/engine_c5v3.cpp', 'independent_check/e1check2.cpp',
         'endgame/engine_f1.cpp', 'endgame/run_rounds.py', 'endgame/run_hyp.py', 'endgame/certify.py', 'endgame/f1lib.py',
         'trees_f2/run_rounds.py', 'trees_f2/run_hyp.py', 'trees_f2/certify.py', 'trees_f2/f1lib.py',
         'lean_facts/records/exclusion_L3/facts_master.tsv', 'lean_facts/records/trees_L5/tree_facts.tsv', 'lean_facts/records/trees_L5/fact_records.tsv',
         'data/lean_certificates_28107_5000.csv', 'recheck/exact_value_tasks.csv', 'recheck/exact_value_tree_tasks.csv', 'recheck/trees_e1check2.csv',
         'records/h1_tree_certificates_SHA256SUMS.txt', 'lean/lakefile.toml']
out['programs_and_records'] = {k: (sha(os.path.join(REPO, k)) if os.path.exists(os.path.join(REPO, k)) else None) for k in tools}
rec = rc['compiled_fact_digests']['records_sha256']
out['records_equal_to_receipt'] = {k: out['programs_and_records'][k] == v for k, v in rec.items()}
json.dump(out, open(sys.argv[1], 'w'), indent=1)
print('receipt sources equal: %d/%d' % (sum(v['equal'] for v in out['receipt_sources'].values()), len(out['receipt_sources'])))
print('checker sources with a table entry equal: %d/%d (without entry: %d)' % (
    sum(1 for v in out['checker_sources'].values() if v['equal_to_table']), sum(1 for v in out['checker_sources'].values() if v['frozen_table_16']),
    sum(1 for v in out['checker_sources'].values() if not v['frozen_table_16'])))
print('records equal to receipt', out['records_equal_to_receipt'])
missing = [k for k, v in out['programs_and_records'].items() if v is None]
print('missing files', missing)

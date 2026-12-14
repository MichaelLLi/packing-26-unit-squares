"""cb_receipt.py COPY TALLY.json AXIOMS.json OUT.json [NOTES.json] -- the dated receipt draft of the clean build, from a copy of
the home records ($H), the tally of cb_report.py and the axiom comparison of cb_axioms.py.  No host or user name
is written: the node is given by count and hash, and the home path is replaced by <HOME>."""
import os, sys, json, re, glob, time

COPY, TALLY, AX, OUT = sys.argv[1:5]
T = json.load(open(TALLY)); A = json.load(open(AX, encoding='utf-8')) if os.path.exists(AX) else None
S = os.path.join(COPY, 'setup')


def rd(p):
    p = os.path.join(S, p)
    return open(p, encoding='utf-8', errors='replace').read() if os.path.exists(p) else ''


def anon(s):
    return re.sub(r'<HOME_ROOT>/[^/\s]+', '<HOME>', s)


clone = dict(l.split(' ', 1) for l in rd('clone.txt').strip().split('\n') if ' ' in l)
src = json.load(open(os.path.join(S, 'sources.json')))
atts = []
for f in glob.glob(os.path.join(COPY, 'records', 'att.*.jsonl')):
    atts += [json.loads(l) for l in open(f, encoding='utf-8') if l.strip()]
lake = [a for a in atts if a['task'] == 'lake:final']
lake_ok = [a for a in lake if a['status'] == 'OK']
fin = [a for a in atts if a['task'] == 'final:s26']
fin_ok = [a for a in fin if a['status'] == 'OK']
steps_txt = rd('steps.txt')
setup_start = re.search(r'STEP host (\S+)', steps_txt).group(1)
so = {}
for P in ('l3facts', 'l5tree'):
    for l in rd('plugins_fix.log').split('== %s after' % P)[-1].split('\n'):
        w = l.split()
        if len(w) == 2 and w[1].endswith('.so') and len(w[0]) == 64:
            so[P + '/' + os.path.basename(w[1])] = w[0]
bk = T['by_kind']


def g(k, f, d=0):
    return bk.get(k, {}).get(f, d)


R = {
    'receipt': 'Record of one clean build of the import closure of Final/S26.lean (draft)',
    'written': time.strftime('%Y-%m-%d'),
    'status': 'CLEAN_BUILD_RECORDED' if fin_ok else 'CLEAN_BUILD_INCOMPLETE',
    'build_kind': 'one recorded run from a fresh clone at a named tag, on one compute node of a Linux cluster (several single-thread processes at once on that node); nothing reused from the earlier build',
    'repository': clone.get('url'), 'tag': 'h1-trees-2026-12-11', 'tag_object': clone.get('tag', '').split()[-1], 'commit': clone.get('HEAD'),
    'git_status_porcelain_after_checkout': 'empty' if clone.get('porcelain_lines') == '0' else clone.get('porcelain_lines'),
    'untracked_after_setup': rd('status_porcelain_after_setup.txt').split('\n')[:5],
    'source_sha256_of_build_receipt': {k: dict(sha256=v['clone'], equal_to_receipt=v['equal']) for k, v in src['receipt_sources'].items()},
    'checker_sources_sha256': {k: v['sha256'] for k, v in src['checker_sources'].items()},
    'checker_sources_equal_to_frozen_table': '%d of %d with an entry' % (sum(1 for v in src['checker_sources'].values() if v['equal_to_table']),
                                                                       sum(1 for v in src['checker_sources'].values() if v['frozen_table_16'])),
    'toolchain': dict(lean=anon(rd('toolchain.txt')).strip().split('\n'), compiler=rd('compiler.txt').split('\n')[0],
                      engines_sha256=[l for l in rd('binaries.sha256').strip().split('\n')], plugins_sha256=so,
                      lake=(lake_ok[-1]['detail'] if lake_ok else None)),
    'times_utc': dict(setup_start=setup_start, first_attempt=T.get('first_start'), last_attempt_end=T.get('last_end'),
                      final_end=(fin_ok[-1]['end'] if fin_ok else None)),
    'nodes_used': len(T.get('hosts', [])), 'node_hashes': T.get('hosts'), 'worker_jobs': T.get('workers'),
    'modules': {
        'exclusion facts (Classes_master)': dict(tasks=g('exc', 'tasks'), compiled=g('exc', 'compiled')),
        'tree fact modules (TreeFacts)': dict(tasks=g('tmod', 'tasks'), compiled=g('tmod', 'compiled')),
        'tree class modules (TreeClass)': dict(tasks=g('tcls', 'tasks'), compiled=g('tcls', 'compiled')),
        'index chunks (L0Index.L0ex_k)': dict(tasks=g('idx', 'tasks'), compiled=g('idx', 'compiled')),
        'index (L0Index.L0ex)': dict(tasks=g('idxall', 'tasks'), compiled=g('idxall', 'compiled')),
        'final (Final.S26)': dict(tasks=g('final', 'tasks'), compiled=g('final', 'compiled'))},
    'attempts': dict(total=T['attempts'], tasks_with_more_than_one_attempt=len(T['tasks_with_more_than_one_attempt']),
                     list=T['tasks_with_more_than_one_attempt']),
    'processor_hours_all_attempts': T['cpu_h_all_attempts'],
    'processor_hours_by_kind': {k: v.get('cpu_h_all_attempts') for k, v in bk.items()},
    'digests': {
        'exclusion certificates regenerated': dict(equal=g('exc', 'cert_equal'), different=len(g('exc', 'cert_different', [])), of=g('exc', 'tasks')),
        'f1/f2 trees regenerated': dict(equal=g('treg', 'cert_equal'), different=len(g('treg', 'cert_different', [])), of=g('treg', 'tasks')),
        'tree class sources byte for byte equal to lean_facts/sources/trees_L5': dict(classes=g('tgen', 'sources_equal_classes'), of=g('tgen', 'tasks')),
        'exclusion .olean': dict(equal=g('exc', 'olean_equal'), different=g('exc', 'olean_different'), missing=g('exc', 'tasks') - g('exc', 'compiled')),
        'TreeFacts .olean': dict(equal=g('tmod', 'olean_equal'), different=g('tmod', 'olean_different'), missing=g('tmod', 'tasks') - g('tmod', 'compiled')),
        'TreeClass .olean': dict(equal=g('tcls', 'olean_equal'), different=g('tcls', 'olean_different'), missing=g('tcls', 'tasks') - g('tcls', 'compiled'))},
    'final_file': (dict(exit=fin_ok[-1]['detail'].get('lean_exit'), wall_s=fin_ok[-1]['detail'].get('lean_wall_s'), peak_rss_kb=fin_ok[-1]['detail'].get('lean_maxrss_kb'),
                        log_lines=fin_ok[-1]['detail'].get('log_lines'), log_sha256=fin_ok[-1]['detail'].get('log_sha256'),
                        olean_sha256=fin_ok[-1]['detail'].get('olean_sha256')) if fin_ok else None),
    'axioms_of_s26': (dict(total=A['axioms_new'], families=A['families_new'], same_set_as_earlier_log=A['same_set'], same_order=A['same_list_in_order'],
                           check_lines_equal=A['check_lines_equal'], eval=A['eval_new'], log_text_equal_to_earlier=A['text_equal_without_mk_ext_line']) if A else None),
}
if len(sys.argv) > 5:
    R.update(json.load(open(sys.argv[5], encoding='utf-8')))
json.dump(R, open(OUT, 'w', encoding='utf-8'), indent=1, ensure_ascii=False)
print(json.dumps(R, indent=1, ensure_ascii=True)[:3000])

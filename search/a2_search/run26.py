"""run26.py -- driver for the n = 26 search campaign.  Runs sqpack.exe jobs one after another (each job uses
THREADS threads), appends one summary line per job to runs/search_log.txt and survives a crashed job.

usage: python run26.py <stage>      stage in {plain, ils, target, seeds, seedtarget, deep}
"""
import subprocess, sys, time, os, math

U = (7 + 3 * math.sqrt(2)) / 2
WIN = 1.01 * U                      # landscape window: polish and dump everything below 1.01 U
THREADS = 10
EXE = './sqpack.exe'
LOG = 'runs/search_log.txt'
DS = [1e-2, 3e-3, 1e-3, 1e-4]


def job(name, mode, **kw):
    args = [EXE, mode, 'n=26', 'threads=%d' % THREADS, 'known=%.16f' % U, 'out=runs/%s' % name]
    args += ['%s=%s' % (k, v) for k, v in kw.items()]
    t0 = time.time()
    r = subprocess.run(args, capture_output=True, text=True)
    line = r.stdout.strip().split('\n')[-1] if r.stdout.strip() else 'NO OUTPUT'
    with open(LOG, 'a') as f:
        f.write('%s | rc=%d | %s | %s\n' % (name, r.returncode, ' '.join(args[2:]), line))
    print(name, 'rc=%d' % r.returncode, line, flush=True)


def direct(extra):
    d = dict(pb='%.10f' % WIN, dump='%.10f' % WIN)
    d.update(extra)
    return d


def tgt(dd, extra):
    d = dict(target='%.16f' % (U - dd), itT=1000, polishE=1e-12, dump='%.10f' % WIN)
    d.update(extra)
    return d


stage = sys.argv[1]
os.makedirs('runs', exist_ok=True)

if stage == 'plain':          # (a) random starts, one descent each, direct minimisation of the side
    for c in range(2):
        job('plain_%d' % c, 'rand', **direct(dict(nstarts=50000, seed=100 + c)))

elif stage == 'ils':          # (a) random starts followed by 200 shake-and-relax rounds
    for c in range(4):
        job('ils3_%d' % c, 'rand', **direct(dict(nstarts=500, ils=200, ilskind=3, seed=200 + c)))
    for c in range(1):
        job('ils1_%d' % c, 'rand', **direct(dict(nstarts=500, ils=200, ilskind=1, seed=300 + c)))

elif stage == 'deep':         # long chains
    for c in range(2):
        job('deep_%d' % c, 'rand', **direct(dict(nstarts=100, ils=1500, ilskind=3, seed=400 + c)))

elif stage == 'wide':         # chains that accept moves up to 0.02 above the current side (hop between basins)
    for c in range(2):
        job('wide_%d' % c, 'rand', **direct(dict(nstarts=200, ils=400, ilskind=3, ilstol=0.02, seed=450 + c)))

elif stage == 'target':       # (a) random starts, fixed side S = U - d
    for i, dd in enumerate(DS):
        job('tgt_rand_d%d' % i, 'rand', **tgt(dd, dict(nstarts=400, ils=200, ilskind=3, seed=500 + i)))

elif stage == 'seeds':        # (b) structured seeds, direct minimisation
    P = [('a', dict(sigxy=0.03, sigth=0.03, seedmu=300)),
         ('b', dict(sigxy=0.08, sigth=0.12, seedmu=100)),
         ('c', dict(sigxy=0.15, sigth=0.30, seedmu=30, kflip=3))]
    for fam, nper in (('nine', 600), ('seven', 600), ('strom', 300), ('cant_nat', 300), ('bidL', 100)):
        if not os.path.exists('seeds/%s.txt' % fam):
            continue
        for tag, pp in P:
            kw = direct(dict(seedfile='seeds/%s.txt' % fam, nper=nper, ils=30, ilskind=3, seed=600))
            kw.update(pp)
            job('seed_%s_%s' % (fam, tag), 'seed', **kw)
    for fam, nper in (('bidcut', 4), ('cantcut', 4), ('block', 1)):
        kw = direct(dict(seedfile='seeds/%s.txt' % fam, nper=nper, ils=30, ilskind=3, seed=700,
                         sigxy=0.03, sigth=0.03, seedmu=30))
        job('seed_%s' % fam, 'seed', **kw)

elif stage == 'land':         # seeds = the distinct non-record local optima found earlier (seeds/land.txt)
    kw = direct(dict(seedfile='seeds/land.txt', nper=100, ils=60, ilskind=3, seed=900,
                     sigxy=0.08, sigth=0.12, seedmu=100))
    job('seed_land', 'seed', **kw)

elif stage == 'seedtarget':   # (b) structured seeds, fixed side S = U - d
    for fam, nper in (('nine', 200), ('seven', 200), ('strom', 100), ('cant_nat', 100), ('bidL', 40), ('block', 1)):
        if not os.path.exists('seeds/%s.txt' % fam):
            continue
        for i, dd in enumerate(DS):
            if fam == 'block' and i not in (1, 3):
                continue
            kw = tgt(dd, dict(seedfile='seeds/%s.txt' % fam, nper=nper, ils=60, ilskind=3, seed=800 + i,
                              sigxy=0.05, sigth=0.08))
            job('seedtgt_%s_d%d' % (fam, i), 'seed', **kw)
print('STAGE_DONE', stage)

"""runjob.py -- run a command inside a Windows Job Object and record exact CPU and wall time of every process in it.

Usage: python runjob.py LOG.json CWD -- cmd arg ...
Each descendant process (engine, e1check2, checker_f1, ...) is opened as soon as it appears in the job's process
list (polled every 0.05 s) and its handle is kept, so that GetProcessTimes gives its user and kernel time after it
exits.  The job's own accounting gives the total CPU time of all processes, including any that were missed.
"""
import ctypes
import ctypes.wintypes as W
import json
import subprocess
import sys
import time

k32 = ctypes.WinDLL('kernel32', use_last_error=True)
PROCESS_QUERY_LIMITED_INFORMATION = 0x1000
SYNCHRONIZE = 0x00100000
JobObjectBasicAccountingInformation = 1
JobObjectBasicProcessIdList = 3


class BASIC_ACCOUNTING(ctypes.Structure):
    _fields_ = [('TotalUserTime', ctypes.c_int64), ('TotalKernelTime', ctypes.c_int64), ('ThisPeriodTotalUserTime', ctypes.c_int64),
                ('ThisPeriodTotalKernelTime', ctypes.c_int64), ('TotalPageFaultCount', W.DWORD), ('TotalProcesses', W.DWORD),
                ('ActiveProcesses', W.DWORD), ('TotalTerminatedProcesses', W.DWORD)]


class PIDLIST(ctypes.Structure):
    _fields_ = [('NumberOfAssignedProcesses', W.DWORD), ('NumberOfProcessIdsInList', W.DWORD), ('ProcessIdList', ctypes.c_size_t * 256)]


k32.CreateJobObjectW.restype = W.HANDLE
k32.OpenProcess.restype = W.HANDLE
k32.OpenProcess.argtypes = [W.DWORD, W.BOOL, W.DWORD]
k32.AssignProcessToJobObject.argtypes = [W.HANDLE, W.HANDLE]
k32.QueryInformationJobObject.argtypes = [W.HANDLE, ctypes.c_int, ctypes.c_void_p, W.DWORD, ctypes.c_void_p]
k32.GetProcessTimes.argtypes = [W.HANDLE] + [ctypes.POINTER(W.FILETIME)] * 4
k32.QueryFullProcessImageNameW.argtypes = [W.HANDLE, W.DWORD, W.LPWSTR, ctypes.POINTER(W.DWORD)]
k32.GetExitCodeProcess.argtypes = [W.HANDLE, ctypes.POINTER(W.DWORD)]


def ft(f):
    return ((f.dwHighDateTime << 32) | f.dwLowDateTime) / 1e7


def main():
    log, cwd = sys.argv[1], sys.argv[2]
    cmd = sys.argv[sys.argv.index('--') + 1:]
    job = k32.CreateJobObjectW(None, None)
    t0 = time.time()
    p = subprocess.Popen(cmd, cwd=cwd)
    hp = k32.OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION | SYNCHRONIZE | 0x0100 | 0x0001, False, p.pid)  # SET_QUOTA | TERMINATE for assignment
    ok = k32.AssignProcessToJobObject(job, hp)
    if not ok:
        print('AssignProcessToJobObject failed', ctypes.get_last_error(), file=sys.stderr)
    def imgname(h):
        buf = ctypes.create_unicode_buffer(1024)
        n = W.DWORD(1024)
        k32.QueryFullProcessImageNameW(h, 0, buf, ctypes.byref(n))
        return buf.value
    handles = {p.pid: hp}
    names = {p.pid: imgname(hp)}
    order = [p.pid]
    lst = PIDLIST()
    while True:
        if k32.QueryInformationJobObject(job, JobObjectBasicProcessIdList, ctypes.byref(lst), ctypes.sizeof(lst), None):
            for i in range(lst.NumberOfProcessIdsInList):
                pid = lst.ProcessIdList[i]
                if pid not in handles:
                    h = k32.OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION | SYNCHRONIZE, False, pid)
                    if h:
                        handles[pid] = h
                        names[pid] = imgname(h)
                        order.append(pid)
        if p.poll() is not None:
            break
        time.sleep(0.05)
    wall = time.time() - t0
    procs = []
    for pid in order:
        h = handles[pid]
        c, e, kt, ut = W.FILETIME(), W.FILETIME(), W.FILETIME(), W.FILETIME()
        k32.GetProcessTimes(h, ctypes.byref(c), ctypes.byref(e), ctypes.byref(kt), ctypes.byref(ut))
        code = W.DWORD()
        k32.GetExitCodeProcess(h, ctypes.byref(code))
        procs.append(dict(pid=pid, image=names[pid], user_s=round(ft(ut), 3), kernel_s=round(ft(kt), 3), cpu_s=round(ft(ut) + ft(kt), 3),
                          wall_s=round(ft(e) - ft(c), 3) if ft(e) > 0 else None, exit_code=code.value))
    acc = BASIC_ACCOUNTING()
    k32.QueryInformationJobObject(job, JobObjectBasicAccountingInformation, ctypes.byref(acc), ctypes.sizeof(acc), None)
    rec = dict(cmd=cmd, cwd=cwd, returncode=p.returncode, wall_s=round(wall, 3), job_cpu_s=round((acc.TotalUserTime + acc.TotalKernelTime) / 1e7, 3),
               job_processes=acc.TotalProcesses, processes=procs, start=time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(t0)))
    with open(log, 'w') as f:
        json.dump(rec, f, indent=1)
    print(json.dumps(dict(wall_s=rec['wall_s'], job_cpu_s=rec['job_cpu_s'], procs=[(x['image'].split('\\')[-1], x['cpu_s'], x['wall_s']) for x in procs])))
    sys.exit(p.returncode)


if __name__ == '__main__':
    main()

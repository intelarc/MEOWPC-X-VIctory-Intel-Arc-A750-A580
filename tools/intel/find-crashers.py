# Finds the pipelines whose compile crashes Intel's shader compiler (igc-default64.dll), unattended.
#
# Runs larp (tools/intel/run-larp.ps1) again and again. When a run crashes, the crash handler's line
# "the faulting thread was making: [...]" names the pipeline; one of its shaders is added to
# LARP_LEAVE_OUT and the next run starts. It stops at the first run that lasts the given time.
# Found hashes are kept in <data>/intel-crashers.txt, so a later call goes on from there.
#
# Blobs are off (LARP_PIPELINE_BLOBS=0) so every pipeline goes through the compiler, and A is
# pressed every 6 s (LARP_INPUT_SCRIPT) to go past the title screen.
#
#   python tools/intel/find-crashers.py --game C:\path\to\game --data C:\path\to\larp-data [--runs 12] [--seconds 420]
import argparse, pathlib, re, subprocess, time

ap = argparse.ArgumentParser()
ap.add_argument('--game', required=True)
ap.add_argument('--data', required=True)
ap.add_argument('--runs', type=int, default=12)
ap.add_argument('--seconds', type=int, default=420)
args = ap.parse_args()

HERE = pathlib.Path(__file__).resolve().parent
DATA = pathlib.Path(args.data)
LOGS = DATA / 'logs'
LIST = DATA / 'intel-crashers.txt'
INPUT = DATA / 'press-a.txt'
CRASH = re.compile(r'internal compiler error|host GPU failure|first-chance exception 0xc0000005 at igc')


def kill():
    subprocess.run(['powershell', '-NoProfile', '-Command',
                    'Get-Process larp,game_* -ErrorAction SilentlyContinue | Stop-Process -Force'],
                   capture_output=True)


def read(log):
    raw = log.read_bytes()
    text = raw.decode('utf-16', 'replace') if raw[:2] in (b'\xff\xfe', b'\xfe\xff') else raw.decode('utf-8', 'replace')
    return re.sub(r'\x1b\[[0-9;]*m', '', text)


def pick(stages):
    # The shader to leave out: compute, else mesh, else pixel, else the first stage's.
    parts = dict(p.strip().split(' ', 1) for p in stages.split(',') if ' ' in p.strip())
    return parts.get('compute') or parts.get('mesh') or parts.get('pixel') or next(iter(parts.values()), None)


LOGS.mkdir(parents=True, exist_ok=True)
if not INPUT.exists():
    INPUT.write_text('# presses A every 6 s (title screen, prompts)\n'
                     + ''.join(f'{s}s press A\n' for s in range(15, 1800, 6)))
found = [h for h in LIST.read_text().split() if h] if LIST.exists() else []
for run in range(1, args.runs + 1):
    kill()
    before = set(LOGS.glob('run-*.log'))
    settings = ';'.join([
        'LARP_LOG_CREATING=1',
        'LARP_PIPELINE_BLOBS=0',
        f'LARP_INPUT_SCRIPT={INPUT}',
        'LARP_LEAVE_OUT=' + ','.join(found),
    ])
    proc = subprocess.Popen(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File',
                             str(HERE / 'run-larp.ps1'), '-Game', args.game, '-Data', str(DATA), '-Set', settings],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    start, log, crashed = time.time(), None, False
    while time.time() - start < args.seconds and proc.poll() is None:
        time.sleep(5)
        new = set(LOGS.glob('run-*.log')) - before
        if new:
            log = max(new, key=lambda p: p.stat().st_mtime)
            if CRASH.search(read(log)):
                time.sleep(5)
                crashed = True
                break
    if log is None:
        new = set(LOGS.glob('run-*.log')) - before
        log = max(new, key=lambda p: p.stat().st_mtime) if new else None
    kill()
    proc.wait(timeout=30)
    text = read(log) if log else ''
    exited = proc.poll() is not None and time.time() - start < args.seconds - 10
    crashed = crashed or exited or bool(CRASH.search(text))
    draws = re.findall(r'(\d+) draws/frame', text)
    if not crashed:
        print(f'run {run}: no crash in {int(time.time() - start)} s; last draws/frame {draws[-1] if draws else "?"}; left out {found}')
        break
    making = re.findall(r'the faulting thread was making: \[([^\]]*)\]', text)
    # The last line is the crash: the handler also writes one for a first-chance exception the
    # driver may catch itself, earlier in the run.
    new_bad = [h for h in dict.fromkeys(pick(s) for s in making[-1:]) if h and h not in found]
    print(f'run {run}: crashed after {int(time.time() - start)} s; making {making[-3:]}; leaving out {new_bad}')
    if not new_bad:
        print('no pipeline named by the crash handler; stopping')
        break
    found += new_bad
    LIST.write_text('\n'.join(found) + '\n')
print('intel crashers:', ','.join(found))

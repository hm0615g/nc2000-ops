#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
export LC_ALL=C
python3 - "$@" <<'PY'
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import urlsplit

root = Path('/home/hm/nc2000-ops')
logs = root / 'logs'
reviewed = sys.argv[1:] == ['--include-reviewed-anomalies']
if sys.argv[1:] and not reviewed:
    raise SystemExit('STOP=INVALID_ARGUMENT')
env = {k:v for k,v in os.environ.items() if not k.startswith('GIT_')}
env.update(GIT_TERMINAL_PROMPT='0', GH_PROMPT_DISABLED='1')

def check(ok, code):
    if not ok:
        raise SystemExit('STOP=' + code)

def run(args, data=None):
    try:
        return subprocess.run(args, input=data, capture_output=True, env=env, timeout=120)
    except (OSError, subprocess.TimeoutExpired):
        raise SystemExit('STOP=COMMAND_FAILED_OR_TIMED_OUT:' + args[0])

def git(*args, data=None):
    return run(['git', '-C', str(logs), '-c', 'credential.helper=', '-c',
                'credential.helper=!gh auth git-credential', '-c',
                'core.hooksPath=/dev/null', *args], data)

def g(*args, data=None):
    p = git(*args, data=data)
    check(p.returncode == 0, 'GIT_' + args[0].upper() + '_FAILED')
    return p.stdout

def api(endpoint):
    p = run(['gh', 'api', '--hostname', host, endpoint])
    check(p.returncode == 0, 'GH_API_FAILED')
    return json.loads(p.stdout)

def read(d, name):
    p = d / name
    check(p.is_file() and not p.is_symlink() and
          all(not a.is_symlink() for a in p.parents), 'UNSAFE_FILE:' + name)
    return p.read_bytes()

def optional(d, name):
    p = d / name
    check(not p.is_symlink(), 'SYMLINK:' + name)
    return read(d, name) if p.exists() else None

def allowed(name):
    return name == '.gitignore' or bool(re.fullmatch(
        r'(?:castle|ps)/(?:matches\.jsonl|decisions/[A-Za-z0-9_-]+\.jsonl)|castle/anomalies\.jsonl', name))

check(g('rev-parse', '--show-toplevel').decode().strip() == str(logs), 'LOG_ROOT_MISMATCH')
check(g('symbolic-ref', '--short', 'HEAD').strip() == b'main', 'NOT_MAIN')
check(g('remote').splitlines() == [b'origin'], 'UNEXPECTED_REMOTE')
url = g('config','--local','--get','nc2000.approvedRemote').decode().strip()
u = urlsplit(url)
parts = u.path.split('/')
check(u.scheme == 'https' and u.netloc == u.hostname and not u.query and not u.fragment and len(parts) == 3 and parts[2] == 'nc2000-logs.git' and re.fullmatch(r'[A-Za-z0-9-]+',parts[1]), 'INVALID_APPROVED_REMOTE')
host = u.hostname
owner = parts[1]
endpoint = 'repos/' + owner + '/nc2000-logs'
env['GH_HOST'] = host
for opts in [('--all',), ('--push', '--all')]:
    check(g('remote', 'get-url', *opts, 'origin').decode().splitlines() == [url], 'ORIGIN_MISMATCH')
check(api('user').get('login','').lower() == owner.lower(), 'WRONG_GITHUB_ACCOUNT')
repo = api(endpoint)
check(repo.get('full_name','').lower() == (owner + '/nc2000-logs').lower() and repo.get('private') is False, 'REMOTE_NOT_PUBLIC')
head = g('rev-parse', 'HEAD').strip().decode()
remote = g('ls-remote', '--refs', 'origin').decode().splitlines()
check(len(remote) == 1 and remote[0].endswith('\trefs/heads/main'), 'UNEXPECTED_REMOTE_REFS')
remote_head = remote[0].split('\t')[0]
check(remote_head == head, 'LOCAL_REMOTE_HEAD_DIFFERS_REVIEW_REQUIRED')
check(git('diff','--cached','--quiet').returncode == 0, 'STAGED_CHANGES_PRESENT')
tracked = {os.fsdecode(x) for x in g('ls-files','-z').split(b'\0') if x}
check(all(allowed(x) for x in tracked), 'UNEXPECTED_TRACKED_PATH')
check(read(logs, '.gitignore') == g('show','HEAD:.gitignore'), 'LOG_IGNORE_CHANGED')
cfg = json.loads(read(root, 'private/pbs-bot.config.json'))
salt = re.fullmatch(rb"export NC2000_LOG_SALT='([0-9a-f]{64})'\n", read(root, 'private/env'))
check(salt is not None, 'INVALID_SALT_FILE')
secrets = [cfg.get('discordToken'), cfg.get('pbsPass'), salt.group(1).decode('ascii')]
check(all(isinstance(s,str) and s for s in secrets), 'INVALID_PRIVATE_CONFIG')
if os.environ.get('NC2000_DYNAMIC_OPEN_TOKEN'):
    secrets.append(os.environ['NC2000_DYNAMIC_OPEN_TOKEN'])
blocked_keys = {'discordtoken','pbspass','password','namesalt','nc2000logsalt','nc2000dynamicopentoken','authorization','rawhtml','discordevent'}

def inspect(value, name):
    if isinstance(value, dict):
        for k, v in value.items():
            key = re.sub(r'[^a-z0-9]', '', k.lower())
            check(key not in blocked_keys, 'SECRET_OR_RAW_FIELD:' + name)
            if key == 'foetoken':
                check(isinstance(v,str) and re.fullmatch(r'p_(?:[0-9a-f]{12}|unknown)',v), 'INVALID_FOE_TOKEN:' + name)
            inspect(v, name)
    elif isinstance(value,list):
        for v in value:
            inspect(v,name)

def rows(data, kind, name):
    for s in secrets:
        raw = s.encode('utf-8')
        esc = json.dumps(s,ensure_ascii=True)[1:-1].encode('ascii')
        check((raw not in data and esc not in data) if len(raw)>=6 else json.dumps(s,ensure_ascii=True).encode('ascii') not in data, 'SECRET_VALUE_FOUND:' + name)
    check(not data or data.endswith(b'\n'), 'PARTIAL_LINE:' + name)
    try:
        result = [json.loads(line) for line in data.splitlines() if line.strip()]
    except (ValueError,UnicodeError):
        raise SystemExit('STOP=INVALID_JSON:' + name)
    for row in result:
        check(isinstance(row,dict), 'INVALID_ROW:' + name)
        p = row.get('provenance')
        check(isinstance(p,dict) and p.get('client') == 'nc2000-bot-' + kind and
              re.fullmatch(r'[0-9a-f]{40}',str(p.get('engine_git_sha',''))) and
              re.fullmatch(r'[0-9a-f]{64}',str(p.get('binary_sha256',''))), 'INVALID_PROVENANCE:' + name)
        check(isinstance(row.get('match_id'),str) and re.fullmatch(r'[A-Za-z0-9_-]+',row['match_id']), 'INVALID_MATCH_ID:' + name)
        if row.get('type') in ('match','decision'):
            check(isinstance(row.get('foe_token'),str), 'MISSING_FOE_TOKEN:' + name)
        inspect(row,name)
    return result

snapshot = {}
for kind in ('castle','ps'):
    name = kind + '/matches.jsonl'
    data = optional(logs,name)
    if data is None:
        continue
    summary = rows(data,kind,name)
    ids = set()
    for row in summary:
        mid = row['match_id']
        check(row.get('type') == 'match' and mid not in ids, 'INVALID_MATCH_SUMMARY:' + name)
        ids.add(mid)
        n = row.get('decisions')
        check(type(n) is int and n >= 0,'INVALID_DECISION_COUNT:' + name)
        rel = 'decisions/' + mid + '.jsonl'
        if kind == 'castle':
            check(row.get('decision_log') == rel or (n == 0 and row.get('decision_log') is None), 'INVALID_DECISION_LOG_PATH:' + name)
        p = kind + '/' + rel
        b = optional(logs,p)
        if b is None:
            check(n == 0,'MISSING_DECISIONS:' + p)
            continue
        rs = rows(b,kind,p)
        check(all(x.get('type') == 'decision' and x['match_id'] == mid for x in rs), 'DECISION_ID_MISMATCH:' + p)
        if len(rs) != n:
            print('DECISION_COUNT_REVIEW=' + kind + ' ' + str(len(rs)) + '/' + str(n))
            check(kind == 'ps' and len(rs) <= n,'DECISION_COUNT_MISMATCH:' + p)
        snapshot[p] = b
    snapshot[name] = data
    print(kind.upper() + '_COMPLETED_MATCHES=' + str(len(ids)))
name = 'castle/anomalies.jsonl'
b = optional(logs,name)
old = g('show','HEAD:' + name) if name in tracked else b''
if b is None:
    check(not old, 'ANOMALY_HISTORY_MISSING')
else:
    check(b.startswith(old),'LOG_HISTORY_CHANGED:' + name)
    if b != old and not reviewed:
        print('NEW_ANOMALIES=LOCAL_ONLY_PENDING_REVIEW')
    else:
        rows(b,'castle',name)
        snapshot[name] = b
for name in tracked - {'.gitignore','castle/anomalies.jsonl'}:
    check(name in snapshot and snapshot[name].startswith(g('show','HEAD:' + name)), 'LOG_HISTORY_CHANGED:' + name)
entries = []
for name,b in sorted(snapshot.items()):
    check(allowed(name),'UNEXPECTED_SNAPSHOT_PATH')
    oid = g('hash-object','-w','--stdin',data=b).strip()
    entries.append(b'100644 ' + oid + b'\t' + name.encode('ascii') + b'\n')
if entries:
    g('update-index','--add','--index-info',data=b''.join(entries))
if git('diff','--cached','--quiet').returncode == 1:
    g('commit','-m','logs: native completed matches')
check(git('diff','--cached','--quiet').returncode == 0,'INDEX_NOT_CLEAN')
head = g('rev-parse','HEAD').strip().decode()
repo = api(endpoint)
check(repo.get('full_name','').lower() == (owner + '/nc2000-logs').lower() and repo.get('private') is False, 'REMOTE_NOT_PUBLIC')
for opts in [('--all',), ('--push', '--all')]:
    check(g('remote', 'get-url', *opts, 'origin').decode().splitlines() == [url], 'ORIGIN_MISMATCH')
g('push','--no-follow-tags','--recurse-submodules=no','origin','HEAD:refs/heads/main')
check(g('ls-remote','--refs','origin').decode().strip() == head + '\trefs/heads/main','REMOTE_SHA_MISMATCH')
print('LOG_PUSH_VERIFIED=' + head)
print('RESULT=LOG_PUSH_PASS')
PY

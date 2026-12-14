#!/usr/bin/env python3
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent

def find_luals():
    found = os.environ.get('LUA_LS') or shutil.which('lua-language-server')
    if found:
        return found
    exts = (Path.home() / '.vscode' / 'extensions').glob('sumneko.lua-*/server/bin/lua-language-server*')
    newest = max((p for p in exts if p.suffix in ('', '.exe')), key=lambda p: p.stat().st_mtime, default=None)
    return newest or sys.exit('lua-language-server nicht gefunden (VSCode-Extension "Lua" installieren oder LUA_LS setzen)')

def diagnostics():
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / 'check.json'
        run = subprocess.run([str(find_luals()), f'--check={HERE}', '--checklevel=Warning', '--locale=en-us',
                              '--check_format=json', f'--check_out_path={out}', f'--logpath={tmp}/log'],
                             capture_output=True, text=True, errors='replace')
        if not out.exists():
            sys.exit(f'LuaLS hat kein Ergebnis geliefert:\n{run.stdout}{run.stderr}')
        report = json.loads(out.read_text(encoding='utf-8'))
    found = {}
    for uri, items in report.items():
        if uri.endswith('/bot.lua'):
            for d in items:
                first = d['message'].splitlines()[0]
                found.setdefault(d['range']['start']['line'] + 1, []).append(f"{d['code']}: {first}")
    return found

def main():
    found, errors, checks = diagnostics(), [], 0
    for no, line in enumerate((HERE / 'bot.lua').read_text(encoding='utf-8').splitlines(), 1):
        want = line.split('-->')[1].strip() if '-->' in line and not line.startswith('--') else None
        got = found.get(no, [])
        checks += want is not None
        if want is None and got or want and not (got and all(want in g for g in got)):
            errors.append(f"bot.lua:{no}: {line.strip()}\n    erwartet: {want or 'keine Warnung'}\n"
                          f"    bekommen: {'; '.join(got) or 'nichts (Typ unbekannt)'}")
    print('\n'.join(errors))
    print(f'{len(errors)} Fehler, {checks} Erwartungen geprüft')
    return bool(errors)

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    sys.exit(main())

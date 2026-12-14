#!/usr/bin/env python3
import os, re, sys

def fix_types(line):
    return re.sub(r'\[\[([A-Za-z.:]+)\]\]', r'`\1`', line)

def _unused_fix_types(line):
    def rep(m):
        tok = m.group(0)
        plural = tok.endswith('Resolvables')
        if plural:
            tok = tok[:-1]
        tok = tok.replace('-ID-', 'Id').replace('-Id-', 'Id').replace('-', '')
        return tok + ('[]' if plural else '')
    line = re.sub(r'\b[A-Za-z]+(?:-[A-Za-z]+)*-Resolvables?\b', rep, line)
    line = re.sub(r'\[\[([A-Za-z.:]+)\]\]', r'`\1`', line)
    return line

PATCHES = {
    'discordia-interactions': [
        ('---@field channel Channel? ', '---@field channel GuildTextChannel|GuildVoiceChannel|PrivateChannel|nil '),
    ],
    'discordia-modals': [
        ('function Client:waitModal(id, timeout) end',
         '---Equivalent to `client:waitFor("modalSubmit", timeout)`, but only for the modal with the custom_id `id`.\n'
         '---If `id` is not provided, any modal will match. Returns `true` and the Interaction, or `false` on timeout.\n'
         '---@param id? string\n---@param timeout? number Milliseconds\n---@return boolean success\n---@return Interaction interaction\n'
         'function Client:waitModal(id, timeout) end'),
    ],
}

def patch(repo, text):
    for old, new in PATCHES.get(repo, []):
        if text.count(old) != 1:
            sys.exit(f'{repo}: Patch passt nicht mehr ({text.count(old)} Treffer): {old}')
        text = text.replace(old, new)
    return text

def clean(block, cls=None):
    out = []
    for l in block:
        s = l.strip()
        if cls:
            s = s.replace('---@type fun(', '---@overload fun(')
            if s.startswith('---@overload') and s.endswith(')'):
                s += ': ' + cls
        if s.startswith('---<!') or s.startswith('---@type') or s.startswith('---@diagnostic') \
           or s.startswith('---@cast'):
            continue
        out.append(fix_types(s))
    return out

def returns_receiver(block):
    out = [re.sub(r'^---@return \w+ self$', '---@return T self', b) for b in block]
    if out != block:
        first_tag = next(i for i, b in enumerate(out) if b.startswith('---@'))
        out[first_tag:first_tag] = ['---@generic T', '---@param self T']
    return out

CLASS_RE = re.compile(
    r'^local\s+(\w+)(?:\s*,\s*\w+)?\s*=\s*(?:'
    r'class\(\s*["\'](\w+)["\']\s*(?:,\s*([\w, ]+))?\)'
    r'|(?:discordia\.)?(?:class\.)?classes\.(\w+)'
    r'|discordia\.(\w+)\s*$'
    r')')
FUNC_RE = re.compile(r'^function\s+(\w+)([.:])(\w+)\s*\(([^)]*)\)')

def process(path, known_aliases, var_map):
    lines = open(path, encoding='utf-8').read().splitlines()
    out, block = [], []
    undeclared = set()
    for raw in lines:
        s = raw.strip()
        if s.startswith('---'):
            block.append(s)
            continue
        if not block and not CLASS_RE.match(s) and not FUNC_RE.match(s):
            continue
        cm = CLASS_RE.match(s)
        fm = FUNC_RE.match(s)
        ignore = any('<!ignore>' in b or b.startswith('---@protected') for b in block)
        aliases = [b for b in block if b.startswith('---@alias')]
        for a in aliases:
            name = fix_types(a).split()[1]
            if name not in known_aliases:
                known_aliases.add(name)
                out.append(fix_types(a))
        block = [b for b in block if not b.startswith('---@alias')]
        if cm:
            var = cm.group(1)
            name = cm.group(2) or cm.group(4) or cm.group(5)
            var_map[var] = name
            cb = clean(block, name)
            if not cm.group(2) and not any(b.startswith('---@class') for b in cb):
                undeclared.add(name)
                block = []
                continue
            if cm.group(2) and cm.group(3):
                bs = ', '.join(var_map.get(b.strip(), b.strip()) for b in cm.group(3).split(','))
                cb = [b + ': ' + bs if b.startswith('---@class') and ':' not in b else b for b in cb]
            if not any(b.startswith('---@class') for b in cb):
                bases = cm.group(3)
                if cm.group(2):
                    bases = ', '.join(var_map.get(b.strip(), b.strip()) for b in bases.split(',')) if bases else ''
                    cb.append(f'---@class {name}' + (f': {bases}' if bases else ''))
                else:
                    cb.append(f'---@class {name}')
            out.extend(cb)
            out.append(f'local {name} = {{}}\n')
        elif fm and not ignore:
            var, sep, meth, args = fm.groups()
            if var in var_map and not meth.startswith('_'):
                if var_map[var] in undeclared:
                    undeclared.remove(var_map[var])
                    out.append(f'---@class {var_map[var]}\nlocal {var_map[var]} = {{}}\n')
                fb = clean(block)
                out.extend(returns_receiver(fb) if 'abstract' in path else fb)
                out.append(f'function {var_map[var]}{sep}{meth}({args}) end\n')
        block = []
    return out

def ext_enums(path):
    src = open(path, encoding='utf-8').read()
    res = []
    for name, inner in re.findall(r'enums\.(\w+)\s*=\s*\{(.*?)\n\}', src, re.S):
        res.append((name, re.findall(r'^\s*(\w+)\s*=\s*(\w+)', inner, re.M)))
    return res

if __name__ == '__main__':
    repo, out_file, meta_dir = sys.argv[1], sys.argv[2], sys.argv[3]
    known = set()
    for root, _, fs in os.walk(meta_dir):
        for f in fs:
            if f.endswith('.lua'):
                known |= set(re.findall(r'^---@alias\s+(\S+)', open(os.path.join(root, f), encoding='utf-8').read(), re.M))
    var_map = {}
    out = ['---@meta', f'-- Automatisch generiert aus {os.path.basename(repo)}', '']
    files = []
    for root, _, fs in os.walk(os.path.join(repo, 'libs')):
        for f in fs:
            if f.endswith('.lua') and f != 'enums.lua':
                files.append(os.path.join(root, f))
    files.sort(key=lambda p: (0 if 'abstract' in p else 1, p))
    for f in files:
        out.extend(process(f, known, var_map))
    enum_path = os.path.join(repo, 'libs', 'enums.lua')
    if os.path.exists(enum_path) and ext_enums(enum_path):
        existing = set()
        for root, _, fs in os.walk(meta_dir):
            for f in fs:
                if f.endswith('.lua'):
                    existing |= set(re.findall(r'^---@class\s+discordia\.enums\.(\w+)\b', open(os.path.join(root, f), encoding='utf-8').read(), re.M))
        ens = [e for e in ext_enums(enum_path) if e[0] not in existing]
        out.append('---@class discordia.enums')
        for n, _ in ens:
            out.append(f'---@field {n} discordia.enums.{n}')
        out.append('')
        for n, fields in ens:
            out.append(f'---@class discordia.enums.{n}')
            for k, v in fields:
                out.append(f'---@field {k} number # {v}')
            out.append('')
    text = patch(os.path.basename(repo), '\n'.join(out) + '\n')
    open(out_file, 'w', encoding='utf-8', newline='\n').write(text)
    print(out_file, len(out), 'Zeilen')

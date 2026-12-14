import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

export const LIBRARY = fileURLToPath(new URL('../language-server/library/', import.meta.url))

const OPEN = '({[<'
const CLOSE = ')}]>'
const QUOTES = '\'"`'

export function split(text, separator) {
  const parts = ['']
  let depth = 0, quote = ''
  for (const char of text) {
    if (quote) quote = char === quote ? '' : quote
    else if (QUOTES.includes(char)) quote = char
    else if (OPEN.includes(char)) depth++
    else if (CLOSE.includes(char)) depth--
    if (char === separator && depth === 0 && !quote) parts.push('')
    else parts[parts.length - 1] += char
  }
  return parts.map(part => part.trim())
}

function readType(text) {
  let depth = 0, quote = '', end = text.length
  for (let i = 0; i < text.length; i++) {
    const char = text[i]
    if (quote) quote = char === quote ? '' : quote
    else if (QUOTES.includes(char)) quote = char
    else if (OPEN.includes(char)) depth++
    else if (CLOSE.includes(char)) depth--
    else if (depth === 0 && char === ',') { end = i; break }
    else if (depth === 0 && /\s/.test(char) && !/(\||:|^async)\s*$/.test(text.slice(0, i)) && !/^\s*\|/.test(text.slice(i))) { end = i; break }
  }
  return [text.slice(0, end).trim(), text.slice(end).trim().replace(/^[#@]\s*/, '')]
}

function readField(text) {
  const [, name, rest] = text.match(/^(\[[^\]]*\]|\.\.\.\??|[^\s?]+\??)\s*(.*)$/s)
  const [type, doc] = readType(rest)
  return { name: name.replace(/\?$/, ''), optional: name.endsWith('?'), type, doc }
}

function readReturns(text) {
  const returns = []
  while (text) {
    const [type] = readType(text)
    const rest = text.slice(text.indexOf(type) + type.length).trim()
    const name = rest.match(/^[A-Za-z_.][\w.]*/)?.[0] ?? ''
    const after = rest.slice(name.length).trim()
    const more = after.startsWith(',')
    returns.push({ type, name, doc: more ? '' : after.replace(/^[#@]\s*/, '') })
    text = more ? after.slice(1).trim() : ''
  }
  return returns
}

export function readFunction(type) {
  const start = type.indexOf('(') + 1
  let depth = 1, end = start
  for (; depth; end++) {
    if (end === type.length) throw new Error(`Klammer fehlt: ${type}`)
    if (type[end] === '(') depth++
    if (type[end] === ')') depth--
  }
  const params = split(type.slice(start, end - 1), ',').filter(Boolean).map(param => {
    const [name, ...rest] = split(param, ':')
    return { name: name.replace('?', ''), optional: name.endsWith('?'), type: rest.join(': ') || 'any', doc: '' }
  })
  const returns = type.slice(end).replace(/^\s*:\s*/, '')
  return { params: params.filter(param => param.name !== 'self'), returns: returns ? readReturns(returns) : [] }
}

export function parse(file) {
  const source = readFileSync(LIBRARY + file + '.lua', 'utf8').replaceAll('\r', '')
  const items = []
  const variables = {}
  const localFunctions = {}
  const main = source.match(/^return (\w+)/m)?.[1]
  let block = []
  let table = null

  function classOf(variable) {
    if (!variables[variable]) {
      variables[variable] = { kind: 'class', name: variable ?? 'Global functions', variable, bases: [], fields: [], calls: [], doc: '', unnamed: true }
      items.unshift(variables[variable])
    }
    return variables[variable]
  }

  function finish(statement) {
    const fn = { params: [], returns: [], calls: [] }
    let doc = [], cls, alias, section, type
    const take = () => { const text = doc.join('\n').trim(); doc = []; return text }

    for (const line of block) {
      const option = line.match(/^---\|[>+]?\s*(.*)$/)
      const [, tag, rest = ''] = line.match(/^---@(\w+)\s*(.*)$/) ?? []
      if (option) {
        const [value, text] = readType(option[1])
        alias.options.push({ value, doc: text })
      } else if (!tag) doc.push(line.replace(/^--- ?/, ''))
      else if (tag === 'class') {
        const [name, bases = ''] = split(rest, ':')
        cls = { kind: 'class', name: name.replace(/<.*/, ''), bases: split(bases, ',').filter(base => /^[\w.-]+$/.test(base)), fields: [], calls: [], doc: take() }
        items.push(cls)
      } else if (tag === 'field') {
        const [, visibility, field] = rest.match(/^(?:(public|private|protected) (?=\S+ \S))?(.*)$/)
        const result = readField(field)
        result.doc = [take(), result.doc].filter(Boolean).join('\n\n')
        if ((visibility ?? 'public') === 'public' && !result.name.startsWith('_')) cls.fields.push(result)
      } else if (tag === 'alias') {
        const [, name, definition] = rest.match(/^(\S+)\s*(.*)$/)
        alias = { kind: 'alias', name, type: readType(definition)[0], options: [], doc: take() }
        items.push(alias)
      } else if (tag === 'overload') (cls ?? fn).calls.push({ ...readFunction(rest), doc: take() })
      else if (tag === 'param') fn.params.push(readField(rest))
      else if (tag === 'vararg') fn.params.push(readField('... ' + rest))
      else if (tag === 'return') fn.returns.push(...readReturns(rest))
      else if (tag === 'type') type = readType(rest)[0]
      else if (tag === 'section') items.push(section = { kind: 'section', name: rest, doc: '' })
      else if (tag === 'see') doc.push('', `See \`${rest}\`.`)
      else if (tag === 'deprecated') fn.deprecated = true
      else if (tag === 'private' || tag === 'protected') fn.hidden = true
    }
    block = []
    if (section) section.doc = take()
    if (!statement) return
    const text = take()

    const declared = statement.match(/^(local )?function (?:([\w.]+)([.:]))?(\w+)\((.*?)\)/)
    if (declared) {
      const [, local, owner, separator, name, args] = declared
      const params = split(args, ',').filter(Boolean).map(arg => fn.params.find(param => param.name === arg) ?? { name: arg, type: 'any', doc: '' })
      const item = { ...fn, kind: 'function', name, separator, params: params.filter(param => param.name !== 'self'), method: params[0]?.name === 'self', doc: text }
      if (local) localFunctions[name] = item
      else if (!fn.hidden && !/^_[^_]/.test(name)) items.push({ ...item, owner: classOf(owner) })
      return
    }

    const [, local, target, value] = statement.match(/^(local )?([\w.]+) = (.+)$/) ?? []
    if (!target) return
    const dot = target.lastIndexOf('.'), owner = target.slice(0, dot), name = target.slice(dot + 1)
    if (cls) variables[target] = Object.assign(cls, { variable: target })
    else if (local) {
      if (target !== main) return value.startsWith('{') && !value.includes('}') ? 'skip' : null
      Object.assign(classOf(target), { doc: text })
    } else if (fn.hidden || name.startsWith('_') || owner === '_G') return
    else if (variables[value]) (variables[target] = variables[value]).exported = target
    else if (dot < 0) items.push({ kind: 'value', name, type: type ?? 'any', doc: text, same: /^\w+\.\w/.test(value) ? value : undefined })
    else if (/^\w+\.\w+$|^rawlen$/.test(value)) items.push({ kind: 'same', owner: classOf(owner), name, target: value })
    else classOf(owner).fields.push({ name, type: type ?? 'table', doc: text })
    return value === '{' ? classOf(target) : null
  }

  for (const line of source.split('\n')) {
    if (table) {
      const [, name, value] = line.match(/^\s+(\w+) = (.+?),?(?:\s*---.*)?$/) ?? []
      if (/^}/.test(line)) table = null
      else if (/^\s+---@type/.test(line)) block = [line.trim()]
      else if (name && table !== 'skip') {
        const type = block.length ? readType(block[0].slice(9))[0] : undefined
        const item = localFunctions[value]
        if (item) items.push({ ...item, owner: table, separator: item.method ? ':' : '.' })
        else if (/^\w+\.\w+$/.test(value) && !type) items.push({ kind: 'same', owner: table, name, target: value })
        else table.fields.push({ name, type: type ?? (/^\d/.test(value) ? 'integer' : 'any'), doc: /^\d/.test(value) && !type ? `\`${value}\`` : '' })
        block = []
      }
    } else if (/^---(?!-)/.test(line)) block.push(line)
    else if (/^[^\s-]/.test(line) && !/^(return|end)\b/.test(line)) table = finish(line)
    else if (!line) finish()
  }
  finish()

  const merged = []
  for (const item of items) {
    const first = item.kind === 'function' && merged.find(other => other.kind === 'function' && other.owner === item.owner && other.name === item.name)
    if (first) first.calls.push(item)
    else merged.push(item)
  }
  return { file, main: variables[main], items: merged }
}

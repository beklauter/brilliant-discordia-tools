import { mkdirSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { LIBRARY, parse, readFunction, split } from './parse.js'

const WIKI = 'https://github.com/SinisterRectus/Discordia/wiki'
const FROM_DISCORDIA = page => `From the [original wiki](${WIKI}/${page}) of Discordia by SinisterRectus, through [luvit-meta](https://github.com/Bilal2453/luvit-meta) (Apache-2.0).`
const FROM_LUVIT = 'From [luvit-meta](https://github.com/Bilal2453/luvit-meta) (Apache-2.0), the definitions for [Luvit](https://luvit.io).'

const MODULES = [
  { name: 'discordia-brilliant', variable: 'ui', files: ['discordia_brilliant'],
    about: 'New Discord features for Discordia: Components V2, modals, file uploads and API v10. All `options` can be left out. The [guide](/brilliant/install) explains everything with examples.' },
  { name: 'discordia-interactions', files: ['module_interactions', 'discordia_interactions'], repo: 'Bilal2453/discordia-interactions',
    about: 'Lets your bot receive and answer interactions: commands, buttons, menus and modals. Load it together with one of the other modules.' },
  { name: 'discordia-slash', variable: 'slash', files: ['discordia_slash'], repo: 'GitSparTV/discordia-slash',
    about: 'Slash commands, and commands in the right-click menu of users and messages.' },
  { name: 'discordia-components', files: ['module_components', 'discordia_components'], repo: 'Bilal2453/discordia-components',
    about: 'Buttons and select menus below normal messages. For the new layouts see [discordia-brilliant](/api/discordia-brilliant).' },
  { name: 'discordia-modals', files: ['module_modals', 'discordia_modals'], repo: 'Bilal2453/discordia-modals',
    about: 'Forms that pop up, with text fields. For menus and uploads in a form see [discordia-brilliant](/brilliant/modals).' },
  { name: 'sqlite3', variable: 'sql', files: ['sqlite3'], repo: 'SinisterRectus/lit-sqlite3',
    about: 'Stores data in an SQLite database, a single file next to your bot.' }
]

const TEXT_EVENTS = ['info', 'warning', 'error']
const EVENT_PARAMS = {
  shardId: { type: 'number', doc: 'Number of the shard. Small bots only have one, with the number 0.' },
  timestamp: { type: 'number', doc: 'When it happened, in seconds since 1970.' },
  latency: { doc: 'How long the answer took, in milliseconds.' },
  messageId: { doc: 'Id of the message.' },
  channelId: { doc: 'Id of the channel.' },
  userId: { doc: 'Id of the user.' },
  hash: { doc: 'Id of a custom emoji, or the emoji itself if it is a normal one.' },
  string: { doc: 'Exactly what Discord sent, as JSON.' }
}
const HIDDEN_ALIAS = /^discordia\.(package|aliases\.Embed|class\.classes|enums\..*|aliases\..*\.events)$/

const pages = []
const links = new Map()
const classes = new Map()
const additions = new Map()

const anchor = text => text.replace(/[^\w-]+/g, '-').replace(/^-+|-+$/g, '')
const lowerFirst = text => text[0].toLowerCase() + text.slice(1)
const short = name => name
  .replace(/(?<![\w-])(luvit|luvi|uv\.aliases|discordia\.aliases|discordia\.enums|discordia-\w+|discordia|coro-http\.(alias|class))\.(?=\w)/g, '')
  .replace(/_(key|value)\b/g, '')
const display = cls => short(cls.exported ?? cls.variable ?? cls.name)
const find = name => links.get(name) ?? links.get(name.replace('discordia.aliases.', ''))
const code = text => '`' + text.replaceAll('|', '\\|').replaceAll('\n', ' ') + '`'

function typeText(type) {
  const parts = split(type, '|').filter(Boolean).flatMap(part => /^[\w.-]+\?$/.test(part) ? [part.slice(0, -1), 'nil'] : [part])
  const texts = [...new Set(parts.map(part => {
    const name = part.replaceAll('`', ''), url = find(name.replace(/(\[\])+$/, ''))
    return url ? `[${code(short(name))}](${url})` : code(short(name))
  }))]
  return texts.length > 1 ? `${texts.slice(0, -1).join(', ')} or ${texts.at(-1)}` : texts[0] ?? ''
}

function findCode(text) {
  if (/^(discordia\.)?enums\./.test(text)) return find('discordia.' + text.replace('discordia.', ''))
  const [, owner, member] = text.match(/^([\w.-]+?)(?:[.:](\w+)(?:\(.*\))?)?$/) ?? []
  if (!owner) return
  const upper = owner[0].toUpperCase() + owner.slice(1)
  return member ? find(`${owner}.${member}`) ?? find(`${upper}.${member}`) : /^[A-Z]/.test(owner) ? find(owner) : undefined
}

function docText(text) {
  return text.split(/(^ *```[\s\S]*?^ *```)/m).map((part, i) => i % 2 ? part : part
    .replace(/^#+ (.*)$/gm, '**$1**')
    .replace(/^\[View documents\]\(command:.*$/gm, '')
    .replace(/\(command:extension\.lua\.doc\?\["en-us\/51\/manual\.html\/(.*?)"\]\)/g, '(https://www.lua.org/manual/5.3/manual.html#$1)')
    .replace(/\[([^\]\n]+)\]\[\]/g, '$1')
    .replace(/\[\[([A-Za-z][\w ]*)\]\]/g, (all, name) => `[${name}](${find(name.replace(' ', '_')) ?? find(`discordia.${name.replace(' ', '_')}`) ?? `${WIKI}/${upperFirst(name.replaceAll(' ', '-'))}`})`)
    .replace(/\]\(#(presenceUpdate|memberUpdate)\)/g, '](/api/discordia/events#$1)')
    .replace(/\]\(https:\/\/github\.com\/SinisterRectus\/Discordia\/wiki\/(\w+)\)/g, (all, name) => find(name) ? `](${find(name)})` : all)
    .split(/(`[^`\n]+`)/).map((piece, j, all) => {
      if (j % 2 === 0) return piece.replace(/<(?!br\s*\/?>|https?:)/g, '&lt;').replaceAll('{', '&#123;')
      if (piece.includes('{{')) return `<code>${piece.slice(1, -1).replaceAll('<', '&lt;').replaceAll('{', '&#123;')}</code>` // Vue würde {{ }} ausführen
      if (all[j - 1].endsWith('[')) return piece
      const name = piece.slice(1, -1)
      const url = /^ enumeration/.test(all[j + 1]) ? find('discordia.enums.' + name) : findCode(name)
      return url ? `[${piece}](${url})` : piece
    }).join('')).join('').trim()
}

const cell = text => docText(text).replace(/\s*\n\s*/g, ' ').replace(/(?<!\\)\|/g, '\\|')

function firstSentence(text) {
  const start = text.split(/\n\n|<br>/)[0].replaceAll('\n', ' ')
  return cell(start.match(/^.+?(?<!e\.g|i\.e|vs)[.!](?=\s|$)/)?.[0] ?? start)
}

function table(head, rows) {
  if (!rows.length) return []
  const width = rows.some(row => row.at(-1)) ? head.length : head.length - 1
  return [head, head.map(() => '---'), ...rows].map(row => `| ${row.slice(0, width).join(' | ')} |`).concat('')
}

function heading(page, level, title, id) {
  if (page.ids.has(id)) throw new Error(`Überschrift doppelt: ${page.url}#${id}`)
  page.ids.add(id)
  return [`${'#'.repeat(level)} ${title.replace(/[_*<]/g, '\\$&')} {#${id}}`, '']
}

const signature = (name, params) => `${name}(${params.map(param => param.name).join(', ')})`
const isTable = type => /^\{\w+\??:/.test(type)
const tableFields = type => split(type.slice(1, -1), ',').filter(Boolean).map(field => {
  const [name, ...rest] = split(field, ':')
  return { name: name.replace('?', ''), optional: name.endsWith('?'), type: rest.join(': '), doc: '' }
})

function paramRows(params) {
  return params.flatMap(({ name, type, optional, doc }) => {
    const note = [optional && 'Optional.', cell(doc)].filter(Boolean).join(' ')
    const parts = split(type, '|')
    const expand = part => isTable(part) ? tableFields(part) : name === 'options' && part.startsWith('discordia-brilliant.') ? classes.get(part)?.fields : undefined
    const fields = parts.flatMap(part => expand(part) ?? [])
    if (!fields.length) return [[code(name), typeText(type), note]]
    const others = parts.filter(part => !expand(part))
    const rows = fields.map(field => [code(`${name}.${field.name}`), typeText(field.type), cell(field.doc)])
    if (name !== 'options' || others.length) return [[code(name), typeText([...others, 'table'].join('|')), note], ...rows]
    rows[0][2] ||= cell(doc)
    return rows
  })
}

const upperFirst = text => text.replace(/^[a-z]/, char => char.toUpperCase())
const fieldRows = fields => fields.map(({ name, type, optional, doc }) => [code(name), typeText(type), [optional && 'Optional.', upperFirst(cell(doc))].filter(Boolean).join(' ')])

function returnText(returns) {
  const [first, second] = returns
  if (!first || first.type === 'nil' && !second) return []
  if (returns.length === 1 && (/^(self|T)$/.test(first.type) || first.name === 'self')) return ['**Returns** itself, so you can write the next call right behind it.', '']
  if (second && /^err/.test(second.name) && /\bnil\b|\?$/.test(first.type)) {
    const type = split(first.type.replace(/\?$/, ''), '|').filter(part => part !== 'nil').join('|')
    return [`**Returns** ${typeText(type)}, or \`nil\` and an error message if it fails.`, '']
  }
  const texts = returns.map(({ type, name, doc }) => [
    type === '...' ? 'more values' : typeText(type),
    /^\w+$/.test(name) && name !== 'self' && `(${name.replaceAll('_', '\\_')})`,
    doc && `– ${cell(doc)}`
  ].filter(Boolean).join(' '))
  return [`**Returns** ${texts.join(', then ').replace(/(?<![.!])$/, '.')}`, '']
}

const prefix = (page, fn) => {
  if (fn.separator !== '.' || fn.owner.name === 'Global functions') return ''
  return `${fn.owner === page.main && page.variable || display(fn.owner)}.`
}
const memberId = (page, cls, name) => anchor(cls === page.main ? name : `${display(cls)}-${name}`)

function renderFunction(page, level, fn) {
  const name = prefix(page, fn) + fn.name
  const params = [fn, ...fn.calls].flatMap(call => call.params)
  const unique = params.filter((param, i) => i === params.findIndex(other => other.name === param.name))
  const others = [...new Set(fn.calls.map(call => signature(name, call.params)))].filter(text => text !== signature(name, fn.params))
  return [
    ...heading(page, level, signature(name, fn.params), memberId(page, fn.owner, fn.name)),
    ...fn.deprecated ? ['**Deprecated.** It still works, but there is something newer.', ''] : [],
    docText(fn.doc), '',
    ...others.length ? ['Or:', '', '```lua', ...others, '```', ''] : [],
    ...table(['Parameter', 'Type', ''], paramRows(unique)),
    ...returnText(fn.returns)
  ]
}

const isMethod = field => /^(async )?fun\(self/.test(field.type)
const isEvent = field => isMethod(field) && /name: ["']/.test(field.type)

const eventsOf = fields => fields.filter(field => isEvent(field) && field.name === 'on' && !/name: ["']_/.test(field.type)).map(field => {
  const name = field.type.match(/name: ["'](.+?)["']/)[1]
  const [, ...rest] = readFunction(field.type).params
  const params = rest[0].type.includes('(') ? readFunction(rest[0].type).params : rest
  return {
    name,
    module: field.doc.match(/\((discordia-\w+)/)?.[1],
    doc: field.doc.replace(/\.? ?\(discordia-\w+(?:, needs (.+?\(\)))?\)\.?/, (all, needs) => needs ? `. Needs \`${needs}\`.` : '.').replace(/^\.$/, ''),
    params: params.map(param => ({ ...param, ...TEXT_EVENTS.includes(name) && { type: 'string' }, ...EVENT_PARAMS[param.name] }))
  }
})

const renderEvent = (page, variable, { name, doc, params }) => [
  ...heading(page, 3, name, anchor(name)), docText(doc), '',
  '```lua', `${variable}:on("${name}", function(${params.map(param => param.name).join(', ')})`, '    -- your code', 'end)', '```', '',
  ...table(['Parameter', 'Type', ''], paramRows(params))
]

function renderEnum(page, level, name, values) {
  return [...heading(page, level, name, anchor(name)), ...table(['Name', 'Value'], values.map(value => [code(value.name), cell(value.doc)]))]
}

function renderAlias(page, alias) {
  const name = short(alias.name)
  const start = [...heading(page, 3, name, `type-${anchor(name)}`), docText(alias.doc), '']
  if (alias.options.length) return [...start, ...table(['Value', ''], alias.options.map(option => [code(option.value), cell(option.doc)]))]
  const parts = split(alias.type, '|'), fields = parts.filter(isTable).flatMap(tableFields), others = parts.filter(part => !isTable(part))
  if (!fields.length) return [...start, typeText(alias.type), '']
  return [...start, others.length ? `${typeText(others.join('|'))}, or a table with these fields:` : 'A table with these fields:', '', ...table(['Field', 'Type', ''], fieldRows(fields))]
}

const ancestors = cls => [...new Set(cls.bases.flatMap(name => classes.has(name) ? [classes.get(name), ...ancestors(classes.get(name))] : []))]
const inherits = (cls, name) => cls.name === name || ancestors(cls).some(base => base.name === name)

function prepare(cls, functions, same) {
  const inherited = ancestors(cls).flatMap(base => base.methods)
  const known = new Set([...functions, ...inherited].map(fn => fn.name))
  const written = cls.fields.filter(field => isMethod(field) && !isEvent(field) && !known.has(field.name) && known.add(field.name))
    .map(({ name, type, doc }) => ({ name, doc, separator: ':', owner: cls, calls: [], ...readFunction(type) }))
  cls.events = eventsOf(cls.fields)
  cls.properties = cls.fields.filter(field => !isMethod(field))
  cls.methods = [...functions, ...written]
  cls.same = same
}

const byName = list => [...list].sort((a, b) => a.name.startsWith('__') - b.name.startsWith('__') || a.name.localeCompare(b.name))
const memberTable = (page, cls, list) => table(['Name', ''], list.map(item => [`[${code(item.name)}](${links.get(`${page.url}|${cls.name}.${item.name}`)})`, firstSentence(item.doc)]))

function constructorText(page, cls) {
  const create = page.constructors?.get(cls.name)
  if (!create || !cls.calls.length || /should not be constructed|abstract base/i.test(cls.doc)) return []
  const { params } = cls.calls[0]
  return ['```lua', `local ${lowerFirst(cls.name)} = ${signature(create, params)}`, '```', '', ...table(['Parameter', 'Type', ''], paramRows(params))]
}

function renderClass(page, level, cls) {
  const name = cls === page.main && page.variable || display(cls)
  return [
    ...constructorText(page, cls),
    ...table(['Property', 'Type', ''], fieldRows(cls.properties)),
    ...table(['Function', 'Same as'], cls.same.map(item => [code(`${name}.${item.name}`), find(item.target) ? `[${code(item.target)}](${find(item.target)})` : code(item.target)])),
    ...page.module ? [] : table(['Event', 'Your function gets', ''], cls.events.map(event => [code(event.name), event.params.map(param => `${code(param.name)}: ${typeText(param.type)}`).join(', ') || 'nothing', cell(event.doc)])),
    ...cls.methods.flatMap(fn => renderFunction(page, level + 1, fn))
  ]
}

function renderClassPage(page) {
  const cls = page.main, variable = lowerFirst(cls.name)
  const methods = byName(cls.methods.filter(fn => fn.separator === ':')), functions = byName(cls.methods.filter(fn => fn.separator === '.'))
  const example = methods.find(fn => !fn.name.startsWith('__'))
  const bases = cls.bases.filter(base => links.has(base)), parents = ancestors(cls)
  const seen = new Set([...cls.properties, ...cls.methods].map(item => item.name))
  return [
    `# ${cls.name} {#top}`, '', docText(cls.doc), '',
    ...bases.length ? [`Also has everything from ${bases.map(typeText).join(' and ')}, see [below](#inherited).`, ''] : [],
    ...constructorText(page, cls),
    ...cls.properties.length ? [...heading(page, 2, 'Properties', 'properties'), ...table(['Name', 'Type', ''], fieldRows(byName(cls.properties)))] : [],
    ...methods.length ? heading(page, 2, 'Methods', 'methods') : [],
    ...example ? [`Call them with a colon: \`${variable}:${signature(example.name, example.params)}\``, ''] : [],
    ...methods.flatMap(fn => renderFunction(page, 3, fn)),
    ...functions.length ? [...heading(page, 2, 'Static functions', 'static-functions'), `Call them with a dot: \`discordia.${cls.name}.${signature(functions[0].name, functions[0].params)}\``, ''] : [],
    ...functions.flatMap(fn => renderFunction(page, 3, fn)),
    ...cls.name === 'Client' ? [...heading(page, 2, 'Events', 'events'), 'All events are on [their own page](/api/discordia/events).', '']
      : cls.events.length ? [...heading(page, 2, 'Events', 'events'), ...cls.events.flatMap(event => renderEvent(page, variable, event))] : [],
    ...bases.length ? ['<a id="inherited"></a>', ''] : [],
    ...parents.flatMap(base => {
      const list = byName([...base.properties, ...base.methods].filter(item => !item.name.startsWith('__') && !seen.has(item.name) && seen.add(item.name)))
      return list.length ? [...heading(page, 2, `From ${base.name}`, `from-${base.name}`), ...memberTable(base.page, base, list)] : []
    }),
    ...[cls, ...parents].flatMap(base => additions.get(base.name) ?? []).flatMap(added => {
      const list = [...added.cls.properties, ...added.cls.methods], { title, url } = added.page
      return list.length ? [...heading(page, 2, `With ${title}`, `with-${title}-${added.cls.name}`), `Only if your bot loads [${title}](${url}).`, '', ...memberTable(added.page, added.cls, list)] : []
    }),
    ...source(FROM_DISCORDIA(cls.name))
  ]
}

const source = text => ['', '<div class="source">', '', text, '', '</div>', '']

function renderModule(page) {
  const { main, module, items } = page
  const isEnum = item => item.name.startsWith('discordia.enums')
  const list = kind => items.filter(item => item.kind === kind)
  const events = module ? classes.get('Client').moduleEvents.filter(event => event.module === module.name) : []
  const aliases = list('alias').filter(alias => links.get(alias.name)?.startsWith(page.url + '#'))
  const enums = list('class').filter(cls => isEnum(cls) && cls.name !== 'discordia.enums')
  const out = [
    `# ${page.title} {#top}`, '', ...module ? [module.about, ''] : [],
    ...page.require ? ['```lua', `local ${page.variable} = require("${page.require}")`, '```', ''] : [],
    ...main?.doc ? [docText(main.doc), ''] : [],
    ...events.length ? [...heading(page, 2, 'Events', 'events'), ...events.flatMap(event => renderEvent(page, 'client', event))] : [],
    ...list('value').length ? [...heading(page, 2, 'Globals', 'globals'), 'You can use these everywhere, without `require`.', '',
      ...table(['Name', 'Type', ''], list('value').map(item => [code(item.name), item.same ? `same as ${typeText(item.same)}` : typeText(item.type), cell(item.doc)]))] : []
  ]

  if (list('section').length) {
    for (const item of items) {
      if (item === main) out.push(...renderClass(page, 2, { ...main, methods: [] }))
      else if (item.kind === 'section' && item.name !== 'Contents') out.push(...heading(page, 2, item.name, anchor(item.name)), docText(item.doc), '')
      else if (item.kind === 'class') out.push(...heading(page, 3, display(item), anchor(display(item))), docText(item.doc), '', ...renderClass(page, 3, item))
      else if (item.kind === 'function') out.push(...renderFunction(page, 3, item))
    }
  } else {
    const content = main ? renderClass(page, 2, main) : []
    if (content.length) out.push(...heading(page, 2, 'Functions', 'functions'), ...content)
    const others = list('class').filter(cls => cls !== main && !isEnum(cls))
    for (const cls of others.sort((a, b) => (b.name === module?.name) - (a.name === module?.name))) {
      const known = classes.get(cls.name), bases = cls.bases.filter(base => links.has(base))
      out.push(...heading(page, 2, cls.name === module?.name ? 'What you get' : display(cls), anchor(display(cls))),
        known === cls ? docText(cls.doc) : `Added to [${code(known.name)}](${links.get(known.name)}) from Discordia.`, '',
        ...bases.length ? [`Also has everything from ${bases.map(typeText).join(' and ')}.`, ''] : [],
        ...renderClass(page, 2, cls))
    }
  }
  if (enums.length) {
    out.push(...heading(page, 2, 'Enums', 'enums'), `Find them in \`discordia.enums\`, after you have loaded ${module.name}.`, '')
    for (const cls of enums) {
      const keys = items.find(item => item.name === cls.name + '_key')?.options
      out.push(...renderEnum(page, 3, short(cls.name), keys ? enumValues(keys) : cls.fields))
    }
  }
  if (aliases.length) out.push(...heading(page, 2, 'Types', 'types'), ...aliases.flatMap(alias => renderAlias(page, alias)))
  return [...out, ...source(module ? module.repo ? `From [${module.repo}](https://github.com/${module.repo}).` : 'Part of Brilliant Discordia Tools.' : FROM_LUVIT)]
}

const enumValues = options => options.map(({ value, doc }) => ({ name: value.replaceAll('"', ''), doc: code(doc.replace(/ \(.*\)/, '')) }))

const addPage = (url, title, more) => {
  const page = { url, title, items: [], ids: new Set(), ...more }
  pages.push(page)
  return page
}

const link = (name, url) => links.has(name) || links.set(name, url)
const classUrl = (page, cls) => cls === page.main ? page.url : `${page.url}#${anchor(display(cls))}`

function registerTypes(page) {
  for (const item of page.items) {
    if (item.kind === 'alias' && !HIDDEN_ALIAS.test(item.name)) link(item.name, `${page.url}#type-${anchor(short(item.name))}`)
    if (item.kind !== 'class' || item.unnamed) continue
    for (const end of item.name.startsWith('discordia.enums.') ? ['', '_key', '_value'] : ['']) link(item.name + end, classUrl(page, item))
  }
}

function registerMembers(page) {
  for (const cls of page.items.filter(item => item.kind === 'class')) {
    const properties = page.single && cls.properties.length ? `${page.url}#properties` : classUrl(page, cls)
    for (const owner of [`${page.url}|${cls.name}`, cls.name, cls.variable, cls === page.main && page.variable].filter(Boolean)) {
      for (const fn of cls.methods) link(`${owner}.${fn.name}`, `${page.url}#${memberId(page, cls, fn.name)}`)
      for (const other of [...cls.properties, ...cls.same]) link(`${owner}.${other.name}`, properties)
    }
  }
}

export function generate() {
  for (const store of [links, classes, additions]) store.clear()
  pages.length = 0
  const files = folder => readdirSync(LIBRARY + folder).filter(file => file.endsWith('.lua')).map(file => file.slice(0, -4)).sort((a, b) => a.localeCompare(b))

  const D = '/api/discordia'
  const index = addPage(`${D}/`, 'Discordia')
  const events = addPage(`${D}/events`, 'Events')
  const enums = addPage(`${D}/enums`, 'Enums', { variable: 'enums' })
  const types = addPage(`${D}/types`, 'Types')
  const extensions = addPage(`${D}/extensions`, 'Extensions')
  const classTools = addPage(`${D}/class`, 'Classes', { variable: 'discordia.class' })
  const shared = { discordia: index, enums, extensions, Class: classTools }
  for (const name of files('luvit-meta/discordia')) {
    const { items } = parse(`luvit-meta/discordia/${name}`)
    const own = items.find(item => item.kind === 'class' && item.name === name)
    const page = shared[name] ?? (own ? addPage(`${D}/${name.toLowerCase()}`, name, { single: true }) : types)
    page.items.push(...items)
    if (page !== types) page.main = own ?? items.find(item => item.kind === 'class' && item.name === `discordia.${name.toLowerCase()}`)
  }
  types.items.push(...parse('extensions/discordia_missing').items)
  const single = pages.filter(page => page.single)

  for (const module of MODULES) {
    const page = addPage(`/api/${module.name}`, module.name, { module, require: module.name, variable: module.variable ?? module.name.replace('discordia-', '') })
    page.items = module.files.flatMap(file => parse(`extensions/${file}`).items)
    page.main = page.items.find(item => item.kind === 'class' && item.name === module.name && item.variable === (module.variable === 'ui' ? 'ui' : 'sqlite3'))
  }

  const luvit = addPage('/api/luvit/', 'Luvit')
  const luvitPages = files('luvit-meta').filter(name => name !== 'luv').map(name => {
    const { items, main } = parse(`luvit-meta/${name}`)
    const global = ['basic', 'string', 'table', 'package'].includes(name)
    return addPage(`/api/luvit/${name}`, name === 'basic' ? 'Globals' : name,
      { items, main, require: global ? undefined : name, variable: name.replace(/-(\w)/g, (_, char) => char.toUpperCase()) })
  })

  const everyClass = pages.flatMap(page => page.items.filter(item => item.kind === 'class').map(cls => ({ page, cls })))
  for (const { page, cls } of everyClass) {
    cls.page = page
    cls.methods = page.items.filter(item => item.kind === 'function' && item.owner === cls)
    if (!classes.has(cls.name)) classes.set(cls.name, cls)
    else if (page.module && classes.get(cls.name).page !== page) additions.set(cls.name, [...additions.get(cls.name) ?? [], { page, cls }])
  }
  for (const { page, cls } of everyClass) prepare(cls, cls.methods, page.items.filter(item => item.kind === 'same' && item.owner === cls))
  const client = classes.get('Client')
  client.moduleEvents = eventsOf(parse('extensions/events').items.find(item => item.kind === 'class').fields)
  for (const [name, page] of Object.entries({ Enumerations: enums, Events: events, Extensions: extensions, Classes: classTools })) links.set(name, page.url)
  pages.forEach(registerTypes)
  pages.forEach(registerMembers)

  for (const page of pages) {
    const table = page.single ? index.main : page.items.find(item => item.name === 'discordia')
    page.constructors = new Map(table?.fields.map(field => [field.name, `discordia.${field.name}`]))
  }

  const isObject = ({ main }) => inherits(main, 'Container'), isList = ({ main }) => inherits(main, 'Iterable')
  const groups = [
    ['Discord objects', single.filter(isObject)],
    ['Lists', single.filter(isList)],
    ['Tools', single.filter(page => page !== client.page && !isObject(page) && !isList(page))]
  ]
  const pageTable = list => table(['Page', ''], list.map(page => [`[${page.title}](${page.url})`, firstSentence(page.main?.doc ?? '')]))

  index.render = () => ['# Discordia {#top}', '', 'Every class and function of [Discordia](https://github.com/SinisterRectus/Discordia), the library your bot is built with.', '',
    '```lua', 'local discordia = require("discordia")', 'local client = discordia.Client()', '```', '',
    '## Start here', '', ...table(['Page', ''], [
      [`[Client](${client.page.url})`, 'Your bot. Everything starts here'],
      [`[Events](${events.url})`, 'What your bot can react to, like a new message'],
      [`[Enums](${enums.url})`, 'Names for the numbers that Discord uses'],
      [`[Types](${types.url})`, 'What you can pass to a function, and which fields an embed has'],
      [`[Extensions](${extensions.url})`, 'Extra functions for text, tables and numbers'],
      [`[Classes](${classTools.url})`, 'Find out what an object is, or write your own class']
    ]),
    ...groups.flatMap(([title, list]) => [`## ${title}`, '', ...pageTable(list)]),
    '## The discordia table', '', 'What `require("discordia")` gives you.', '',
    ...table(['Name', 'Type', ''], index.main.fields.map(field => [code(`discordia.${field.name}`), typeText(field.type), firstSentence(field.doc)])),
    '## Longer guides', '', 'The original wiki explains some topics step by step:', '',
    ...['Writing-Your-First-Bot', 'Writing-a-Ban-Command', 'Managing-messages', 'Containers-and-iterables', 'Errors-and-logging', 'Voice'].map(name => `- [${name.replaceAll('-', ' ')}](${WIKI}/${name})`),
    ...source(FROM_DISCORDIA('Home'))]

  const eventModules = MODULES.filter(module => client.moduleEvents.some(event => event.module === module.name))
  events.render = () => ['# Events {#top}', '', 'Your bot waits for events and runs your function when one happens. You choose the event by its name:', '',
    '```lua', 'client:on("messageCreate", function(message)', '    print(message.author.username, message.content)', 'end)', '```', '',
    'Use `client:once` instead if your function should only run the first time.', '',
    `Modules add more events: ${eventModules.map(module => `[${module.name}](/api/${module.name}#events)`).join(', ')}.`, '',
    ...heading(events, 2, 'All events', 'all-events'), ...client.events.flatMap(event => renderEvent(events, 'client', event)),
    ...source(FROM_DISCORDIA('Events'))]

  enums.render = () => ['# Enums {#top}', '', docText(enums.main.doc), '', ...enums.main.methods.flatMap(fn => renderFunction(enums, 2, fn)),
    ...enums.main.fields.flatMap(({ name }) => renderEnum(enums, 2, name, enumValues(enums.items.find(item => item.name === `discordia.enums.${name}_key`).options))),
    ...source(FROM_DISCORDIA('Enumerations'))]

  types.render = () => ['# Types {#top}', '', 'Names you find in the tables of the other pages. Many functions accept more than one thing: where you see `User-ID-Resolvable`, you can pass a user, a member or just the id.', '',
    ...heading(types, 2, 'Tables', 'tables'), ...types.items.filter(item => item.kind === 'class').flatMap(cls => [...heading(types, 3, display(cls), anchor(display(cls))), docText(cls.doc), '',
      ...table(['Field', 'Type', ''], fieldRows([cls, ...ancestors(cls)].flatMap(({ fields }) => fields)))]),
    ...heading(types, 2, 'Values', 'values'), ...types.items.filter(item => item.kind === 'alias' && !HIDDEN_ALIAS.test(item.name)).flatMap(alias => renderAlias(types, alias)),
    ...source(FROM_DISCORDIA('Input-resolution'))]

  luvit.render = () => ['# Luvit {#top}', '', '[Luvit](https://luvit.io) is the program that runs your bot. It already contains these modules, you only need `require`.', '',
    '```lua', 'local fs = require("fs")', 'local json = require("json")', '```', '',
    '## Useful for bots', '', ...table(['Module', ''], Object.entries({
      json: 'Turns tables into text and back, for example to save them', fs: 'Reads and writes files', timer: 'Waits, or runs something again and again',
      'coro-http': 'Loads something from the internet', 'pretty-print': 'The `p` function, which shows what is in a table', querystring: 'Builds and reads links'
    }).map(([name, text]) => [`[${name}](/api/luvit/${name})`, text])),
    '## All modules', '', ...pageTable(luvitPages), ...source(FROM_LUVIT)]

  for (const page of [extensions, classTools]) page.render = () => renderShared(page)

  const root = fileURLToPath(new URL('.', import.meta.url))
  rmSync(root + 'api', { recursive: true, force: true })
  for (const folder of ['api/discordia', 'api/luvit']) mkdirSync(root + folder, { recursive: true })
  for (const page of pages) {
    const body = page.render?.() ?? (page.single ? renderClassPage(page) : renderModule(page))
    const text = ['---', 'lastUpdated: false', '---', ...body].join('\n').replace(/\n{3,}/g, '\n\n')
    writeFileSync(`${root}${page.url}${page.url.endsWith('/') ? 'index' : ''}.md`, text)
  }

  const entry = page => ({ text: page.title, link: page.url })
  const modules = pages.filter(page => page.module).map(entry)
  return {
    nav: [{ items: [{ text: 'Overview', link: '/functions' }, entry(index)] }, { text: 'Modules', items: modules }, { items: [entry(luvit)] }],
    sidebar: [
      { items: [{ text: 'Overview', link: '/functions' }] },
      { text: 'Discordia', collapsed: true, items: [{ text: 'Overview', link: index.url }, ...[client.page, events, enums, types, extensions, classTools].map(entry),
        ...groups.map(([text, list]) => ({ text, collapsed: true, items: list.map(entry) }))] },
      { text: 'Modules', collapsed: false, items: modules },
      { text: 'Luvit', collapsed: true, items: [{ text: 'Overview', link: luvit.url }, ...luvitPages.map(entry)] }
    ]
  }
}

function renderShared(page) {
  return [`# ${page.title} {#top}`, '', docText(page.main.doc), '',
    ...page.items.filter(item => item.kind === 'class').flatMap(cls => [
      ...cls === page.main ? [] : heading(page, 2, display(cls), anchor(display(cls))),
      ...renderClass(page, cls === page.main ? 1 : 2, cls)
    ]),
    ...source(FROM_DISCORDIA(page.title))]
}

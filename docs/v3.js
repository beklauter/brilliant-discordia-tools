import { execFileSync } from 'node:child_process'
import { mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const REPO = fileURLToPath(new URL('../../Discordia', import.meta.url))
const BRANCH = 'v3'
const OUT = fileURLToPath(new URL('./v3/reference/', import.meta.url))
const EXAMPLES = fileURLToPath(new URL('./v3/example-code/', import.meta.url))

const git = (...args) => execFileSync('git', ['-C', REPO, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })

function sidebar(index) {
  const groups = [{ text: 'Discordia 3', items: [{ text: 'Overview', link: '/v3/' }, { text: 'Examples', link: '/v3/examples' }, { text: 'Reference', link: '/v3/reference/' }] }]
  let group = groups[0]
  for (const line of index.split('\n')) {
    const heading = line.match(/^## (.+)/)
    if (heading) groups.push(group = { text: heading[1], collapsed: true, items: [] })
    const item = line.match(/^- \[(.+?)\]\((\w+)\.md\)/)
    if (item) group.items.push({ text: item[1], link: `/v3/reference/${item[2]}` })
  }
  return groups
}

export function generateV3() {
  let files
  try {
    files = git('ls-tree', '--name-only', BRANCH, 'docs/').split('\n').filter(path => path.endsWith('.md'))
  } catch {
    throw new Error(`Discordia 3 docs not found: the wiki reads them from the branch "${BRANCH}" of the Discordia repo in ${REPO}`)
  }
  rmSync(OUT, { recursive: true, force: true })
  mkdirSync(OUT, { recursive: true })
  let index = ''
  for (const path of files) {
    const text = git('show', `${BRANCH}:${path}`)
    const name = path.slice('docs/'.length)
    if (name === 'README.md') index = text
    const title = text.match(/^# (.+)/m)[1].replaceAll('&lt;', '<').replaceAll('&gt;', '>')
    writeFileSync(OUT + (name === 'README.md' ? 'index.md' : name), `---\ntitle: ${JSON.stringify(title)}\n---\n\n${text}`)
  }
  rmSync(EXAMPLES, { recursive: true, force: true })
  mkdirSync(EXAMPLES, { recursive: true })
  for (const path of git('ls-tree', '--name-only', BRANCH, 'examples/').split('\n').filter(path => path.endsWith('.lua'))) {
    writeFileSync(EXAMPLES + path.slice('examples/'.length), git('show', `${BRANCH}:${path}`))
  }
  return sidebar(index)
}

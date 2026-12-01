#!/usr/bin/env node
// journal_check.mjs — every Journal post (wormhole/Journal/<date>-<name>/toc.snap) parsed as the land page parses it
//  (src/lib/L/journal.ts) and every ref followed: a file and its line exist, a method is defined in some .g, a Book has its
//   wormhole/Story/<Name>, a spec is under src/lib/O/spec (or its history/), a post exists, a runner id looks like one.
//  Read-only.  Exit 1 when any post has a problem, so it scripts.
//    node --experimental-strip-types scripts/journal_check.mjs [<post-key>…]
import { readFileSync, readdirSync, existsSync, statSync } from 'node:fs'
import { join } from 'node:path'

if (process.argv.includes('--help') || process.argv.includes('-h')) {
    console.log(`journal_check.mjs — validate the Journal's posts (wormhole/Journal/*/toc.snap) and follow every ref.

Usage:
  node --experimental-strip-types scripts/journal_check.mjs            # every post
  node --experimental-strip-types scripts/journal_check.mjs <key>…     # just these (a key is the post's folder name)

Writes nothing.  Exit 1 when a post has a problem.`)
    process.exit(0)
}

const ROOT = new URL('..', import.meta.url).pathname
const { journal_parse, JOURNAL_DIR } = await import(join(ROOT, 'src/lib/L/journal.ts'))

// every method a .g defines: a line at column 0 shaped `name(args):` (async or not)
function g_defs() {
    const defs = new Set()
    const walk = (d) => {
        for (const e of readdirSync(d, { withFileTypes: true })) {
            const p = join(d, e.name)
            if (e.isDirectory()) walk(p)
            else if (e.name.endsWith('.g')) for (const m of readFileSync(p, 'utf8').matchAll(/^(?:async )?([A-Za-z_]\w*)\(.*\):\s*$/gm)) defs.add(m[1])
        }
    }
    walk(join(ROOT, 'Ghost'))
    return defs
}

const dir = join(ROOT, JOURNAL_DIR)
const keys = existsSync(dir) ? readdirSync(dir).filter((k) => existsSync(join(dir, k, 'toc.snap'))).sort() : []
const want = process.argv.slice(2).filter((a) => !a.startsWith('-'))
const defs = g_defs()
let bad = 0

function check_ref(r, keys) {
    const to = r.to
    switch (r.kind) {
        case 'url': return null
        case 'runner': return /^runner:[0-9a-f]{16}$/.test(to) ? null : 'a runner id is 16 hex'
        case 'verb': return /^verb::\w/.test(to) ? null : 'a verb ref reads verb::<verb> …'
        case 'post': return keys.includes(to.slice(5)) ? null : 'no such post'
        case 'book': return existsSync(join(ROOT, 'wormhole/Story', to.slice(5), 'toc.snap')) ? null : 'no such Book'
        case 'spec': {
            const f = to.slice(5).replace(/\s*§.*$/, '')
            return existsSync(join(ROOT, 'src/lib/O/spec', f)) || existsSync(join(ROOT, 'src/lib/O/spec/history', f)) ? null : 'no such spec'
        }
        case 'method': return defs.has(to) ? null : 'no .g defines it'
        default: {
            const [path, line] = to.split(':')
            const p = join(ROOT, path)
            if (!existsSync(p) || !statSync(p).isFile()) return 'no such file'
            if (line && Number(line) > readFileSync(p, 'utf8').split('\n').length) return 'past the end of the file'
            return null
        }
    }
}

for (const key of keys) {
    if (want.length && !want.includes(key)) continue
    const post = journal_parse(key, readFileSync(join(dir, key, 'toc.snap'), 'utf8'))
    const problems = [...post.problems]
    const all = [...post.refs.map((r) => ['the post', r]), ...post.slides.flatMap((s, i) => s.refs.map((r) => [`slide ${i + 1}`, r]))]
    for (const [where, r] of all) {
        const why = check_ref(r, keys)
        if (why) problems.push(`${where}: ${r.to} — ${why}`)
    }
    const refs = all.length, ills = post.slides.reduce((n, s) => n + s.ills.length, 0)
    if (problems.length) {
        bad++
        console.log(`✗ ${key} — ${post.title}`)
        for (const p of problems) console.log(`    ${p}`)
    } else {
        console.log(`✓ ${key} — ${post.title} · ${post.slides.length} slides · ${ills} illustrations · ${refs} refs`)
    }
}
if (!keys.length) console.log(`no posts under ${JOURNAL_DIR}/`)
process.exit(bad ? 1 : 0)

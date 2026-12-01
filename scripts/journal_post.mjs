#!/usr/bin/env node
// journal_post.mjs — write Journal posts from drafts: a module whose default export is a draft (or a list of them, src/lib/L/journal.ts
//  JournalDraft) becomes wormhole/Journal/<key>/toc.snap, read back with the page's own parse to prove the round trip, then followed
//   ref by ref (scripts/journal_check.mjs).  The draft is plain JS so prose is easy to write; the toc is what is kept.
//    node --experimental-strip-types scripts/journal_post.mjs <draft.mjs> [--dry]
import { writeFileSync, mkdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { execFileSync } from 'node:child_process'

if (process.argv.includes('--help') || process.argv.includes('-h') || process.argv.length < 3) {
    console.log(`journal_post.mjs — write Journal posts from a draft module (default export: a JournalDraft or a list of them).

Usage:
  node --experimental-strip-types scripts/journal_post.mjs <draft.mjs>         # write wormhole/Journal/<key>/toc.snap, then check
  node --experimental-strip-types scripts/journal_post.mjs <draft.mjs> --dry   # print the tocs, write nothing

The shape of a draft and of a post: src/lib/L/journal.ts.`)
    process.exit(process.argv.length < 3 ? 1 : 0)
}

const ROOT = new URL('..', import.meta.url).pathname
const { journal_emit, journal_parse, JOURNAL_DIR } = await import(join(ROOT, 'src/lib/L/journal.ts'))
const dry = process.argv.includes('--dry')
const src = resolve(process.argv.slice(2).find((a) => !a.startsWith('-')))
const got = (await import(src)).default
const drafts = Array.isArray(got) ? got : [got]
const keys = []
for (const d of drafts) {
    const text = journal_emit(d)
    const back = journal_parse(d.key, text)
    // the round trip: what the page will read is what was written
    const same = back.title === d.title && back.slides.length === d.slides.length && back.slides.every((s, i) => s.title === d.slides[i].title
        && s.text.trim() === String(d.slides[i].text).trim() && s.refs.length === (d.slides[i].refs ?? []).length && s.ills.length === (d.slides[i].ills ?? []).length)
    if (!same) { console.log(`✗ ${d.key} — the toc does not read back as written`); process.exit(1) }
    if (dry) { console.log(text); continue }
    const dir = join(ROOT, JOURNAL_DIR, d.key)
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, 'toc.snap'), text)
    keys.push(d.key)
    console.log(`wrote ${JOURNAL_DIR}/${d.key}/toc.snap — ${text.split('\n').length} lines`)
}
if (!dry) {
    try {
        process.stdout.write(execFileSync(process.execPath, ['--experimental-strip-types', join(ROOT, 'scripts/journal_check.mjs'), ...keys], { encoding: 'utf8' }))
    } catch (er) {
        process.stdout.write(String(er.stdout ?? ''))
        process.exit(1)
    }
}

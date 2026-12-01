// insight.ts — what a selected bit of text IS: a pure layer of readings, asked of a selection and the line it sits in, given whatever
//  the page knows (a `Know` the caller supplies — Lagoon_seek on the land page; a stub in a test).  It decides nothing about where the
//   readings show: the owner, 2026-12-01, "code it so the central idea is a pure layer of insight, which drains into somewhere for now…
//    we want to stay flexible".  Today it drains into the journey's hover (LandJourney); tomorrow a pane's corner, a pile, a Book.
//
// Two sources, kept apart in every reading's `from`:
//   grammar — the shape of the LINE: a snap line (`  Mainkey:value,key:value`) says which part of it the selection is; a ref's prefix
//             (`Book:` `spec:` a path) says what it points at.  No knowledge needed: a toc, a snap, a journal post all read the same way.
//   census  — what the code says about the word: a def (Atlas, with its doc:line), a property (the Stemdex), how many places name it.
import { ref_kind, ref_act } from './journal.ts'

export type Reading = { from: 'grammar' | 'census', kind: string, say: string, verb?: string }
export type Insight = { sel: string, line: string, readings: Reading[] }
export type Know = (word: string) => {
    defs?: { name: string, doc: string, line?: number | string }[]
    props?: { name: string, doc: string, line?: number | string }[]
    mentions_total?: number
    // a thing the page knows by name (a Ground, one day a Book or a kind) — said as the caller words it
    names?: { say: string, verb?: string }[]
} | null

// a snap line as parts: its depth, mainkey and value, then each key:value — enough to say what a selection within it is
export type LineParts = { depth: number, mainkey: string, value: string, keys: { k: string, v: string }[] }
export function line_parts(line: string): LineParts | null {
    const m = /^( *)([A-Za-z_][\w]*)(?::([^,]*))?((?:,[^,]*)*)\s*$/.exec(line)
    if (!m || /[(){};=]/.test(line)) return null   // code, not a snap line
    const keys = (m[4] || '').split(',').filter(Boolean).map((kv) => {
        const i = kv.indexOf(':')
        return i < 0 ? { k: kv.trim(), v: '' } : { k: kv.slice(0, i).trim(), v: kv.slice(i + 1) }
    })
    return { depth: Math.floor(m[1].length / 2), mainkey: m[2], value: m[3] ?? '', keys }
}

const word_of = (sel: string) => sel.replace(/^[%:,\s]+|[%:,\s]+$/g, '')

export function insight_of(sel: string, line: string, know?: Know): Insight {
    const s = sel.trim()
    const out: Reading[] = []
    if (!s || s.includes('\n') || s.length > 160) return { sel: s, line, readings: out }
    const w = word_of(s)
    // grammar: the line
    const block = /^\s*[A-Za-z_]\w*:\s*\|\s*$/.test(line)
    const lp = block ? null : line_parts(line)
    if (lp) {
        const on = `a %${lp.mainkey} line (depth ${lp.depth})`
        if (w === lp.mainkey) out.push({ from: 'grammar', kind: 'mainkey', say: `%${w} — the mainkey: what this particle IS` })
        else if (lp.value && (w === lp.value.trim() || lp.value.includes(w))) out.push({ from: 'grammar', kind: 'value', say: `the value of ${on} — ${lp.mainkey}:${lp.value}` })
        for (const kv of lp.keys) {
            if (w === kv.k) out.push({ from: 'grammar', kind: 'key', say: `${lp.mainkey}%${kv.k} — a key on ${on}${kv.v ? ', here ' + kv.v : ', present (a flag)'}` })
            else if (kv.v && (w === kv.v.trim() || kv.v.includes(w))) out.push({ from: 'grammar', kind: 'value', say: `the value of ${lp.mainkey}%${kv.k} on ${on}` })
        }
    } else if (block) {
        out.push({ from: 'grammar', kind: 'block', say: `a block scalar key — the lines under it are its value, kept as written` })
    }
    // grammar: a ref (the journal's ref kinds; a bare method is left to the census, which knows)
    const rk = ref_kind(s)
    if (rk !== 'method' && rk !== 'url' && !/\s/.test(s) && (rk !== 'code' || s.includes('/'))) {
        const act = ref_act({ to: s, kind: rk, frame: '' } as any)
        out.push({ from: 'grammar', kind: 'ref', say: `a ${rk} reference — ${s}`, verb: act.verb })
    }
    // census: what the code knows of the word
    const k = w && /^[A-Za-z_][\w]*$/.test(w) && know ? know(w) : null
    if (k) {
        for (const n of k.names ?? []) out.push({ from: 'census', kind: 'name', say: n.say, verb: n.verb })
        // a word the line already placed (a key, a mainkey) is that; a function sharing its name is a coincidence worth one line, not three
        const placed = out.some((r) => r.kind === 'key' || r.kind === 'mainkey')
        for (const d of (k.defs ?? []).filter((d) => d.name === w).slice(0, placed ? 1 : 3)) {
            out.push({ from: 'census', kind: 'def', say: `${placed ? 'a function shares the name' : 'defined'} — ${d.name}() at ${d.doc}:${d.line ?? 1}`, verb: `:pane open ${d.doc}:${d.line ?? 1} --reuse --code` })
        }
        for (const p of (k.props ?? []).filter((p) => p.name === w).slice(0, 2)) {
            out.push({ from: 'census', kind: 'prop', say: `a property the code handles — %${p.name}, first at ${p.doc}:${p.line ?? 1}`, verb: `:pane open ${p.doc}:${p.line ?? 1} --reuse --code` })
        }
        if (k.mentions_total) out.push({ from: 'census', kind: 'mentions', say: `named in ${k.mentions_total} places`, verb: `:pane find ${w}` })
    }
    return { sel: s, line, readings: out }
}

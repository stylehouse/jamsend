// land_see — rung 2 of the hacker room, "see" (Wordland_todo §0, the ladder): what each line of a doc DOES, in words a newcomer
//  reads, and — for a .g — what the line BECOMES once compiled.  Pure: the rows are Atlas's %Map for the doc (the compiler's own
//   words, Atlas.g), the texts are the .g and its .go.  LandPage.g asks it on `:pane see`; LandPane draws the answer.
//
//  WHY THE .go LINES LINE UP: the .g compiler keeps every method body line for line — a method gains a `{` on its def line and a
//   `},` after, and the file a header, but inside a method the .go line sits at the same offset from the def as the .g line does
//    (measured 2026-11-22 on Gardener.g: 222 body lines, 0 off).  So "what this line becomes" is the .go line at that offset.

export type SeeMark = { g: string, k: string, say: string }
// a line the tap can measure: a def (every run of its method) or a call (the runs of that caller → callee)
export type SeeSite = { line: number, to: string, via?: string, def?: 1 }
export type Seen = { marks: Record<number, SeeMark[]>, compiled: Record<number, string>, count: Record<string, number>, sites: SeeSite[] }

// one glyph per kind, most telling first — the gutter shows the first a line has; the tooltip says them all
export const SEE_KINDS: { k: string, g: string, legend: string }[] = [
    { k: 'def',         g: '▶', legend: 'a method begins' },
    { k: 'proves',      g: '✓', legend: 'an oath or a description' },
    { k: 'mint',        g: '✚', legend: 'makes a particle' },
    { k: 'probe',       g: '?', legend: 'asks whether a particle is there' },
    { k: 'elvisto',     g: '↷', legend: 'leaves a call for later' },
    { k: 'o_elvis',     g: '◁', legend: 'reads news left for it' },
    { k: 'call',        g: '→', legend: 'calls a method' },
    { k: 'controlflow', g: '◇', legend: 'the program chooses here' },
]

const DEF_KIND: Record<string, string> = {
    e: 'it answers an event — news arriving runs it',
    verbs: 'it lists controls you can type as :verbs',
    req: 'a step of a requirement',
    recipe: 'a recipe that stands a world up',
    w: 'a world\'s think — it runs each time that world wakes',
    helper: 'a helper other methods call',
}

function say_of(r: any): SeeMark | null {
    if (r.def && r.method === 'IMPORT') return { g: '▶', k: 'def', say: 'the imports — what this file borrows from elsewhere, and its constants' }
    if (r.def) return { g: '▶', k: 'def', say: `${r.method} begins here${r.kind && DEF_KIND[r.kind] ? ' — ' + DEF_KIND[r.kind] : ''}` }
    if (r.proves) {
        if (r.sworn) return { g: '✓', k: 'proves', say: `swears: “${r.sentence}”` }
        if (r.desc) return { g: '✓', k: 'proves', say: `says what this step does: “${r.sentence}”` }
        return { g: '✓', k: 'proves', say: `notices: “${r.sentence}”` }
    }
    if (r.mint) return { g: '✚', k: 'mint', say: `makes a %${r.mainkey} particle${r.sugar ? ' (the i/oai sugar)' : ''}` }
    if (r.probe) return { g: '?', k: 'probe', say: `asks whether a %${r.mainkey} particle is there` }
    if (r.elvisto) return { g: '↷', k: 'elvisto', say: `leaves a call to ${r.method} for later — it runs on that ghost's next turn` }
    if (r.o_elvis) return { g: '◁', k: 'o_elvis', say: `reads the %${r.o_elvis} news left for it` }
    if (r.call) return { g: '→', k: 'call', say: `calls ${r.method}` }
    if (r.controlflow) return { g: '◇', k: 'controlflow', say: 'the program chooses here — a branch or a loop' }
    return null
}

const RANK = new Map(SEE_KINDS.map((x, ix) => [x.k, ix]))

// a .g method's def line: `name(args):` or `async name(args):` at column 0
const G_DEF = /^(?:async\s+)?([A-Za-z_$][\w$]*)\s*\(.*\):\s*$/

// gline → the .go line it becomes, where the two differ (the sugar, the def's brace); comments and blanks are left out
export function see_compiled(g: string, go: string): Record<number, string> {
    const gl = g.split('\n'), ol = go.split('\n')
    const out: Record<number, string> = {}
    // each .go def's line, by name (the first — a .go keeps one per method)
    const go_def = new Map<string, number>()
    ol.forEach((l, ix) => {
        const m = /^\s*(?:async\s+)?([A-Za-z_$][\w$]*)\s*\(.*\)\s*\{\s*$/.exec(l)
        if (m && !go_def.has(m[1])) go_def.set(m[1], ix)
    })
    let base = -1, at = -1
    gl.forEach((l, ix) => {
        const m = G_DEF.exec(l)
        if (m) {
            const j = go_def.get(m[1])
            base = j == null ? -1 : j
            at = ix
            return
        }
        // column-0 text that is not a def ends the method (a comment block, a region marker); a body is indented
        if (/^\S/.test(l)) base = -1
        if (base < 0) return
        const src = l.trim()
        if (!src || src.startsWith('//')) return
        const made = (ol[base + (ix - at)] ?? '').trim()
        if (made && made !== src) out[ix + 1] = made
    })
    return out
}

// the whole reading: marks per line off the Map rows (1-based lines), and the compiled lines when there is a .go
export function land_see(rows: any[], g_text?: string, go_text?: string): Seen {
    const marks: Record<number, SeeMark[]> = {}
    const count: Record<string, number> = {}
    const sites: SeeSite[] = []
    const seen = new Set<string>()
    for (const r of rows) {
        const ln = Number(r.line)
        if (!ln) continue
        const s = say_of(r)
        if (!s) continue
        if (r.def && r.method) sites.push({ line: ln, to: String(r.method), def: 1 })
        else if (r.call && r.method && r.via) sites.push({ line: ln, to: String(r.method), via: String(r.via) })
        const key = ln + '|' + s.say
        if (seen.has(key)) continue
        seen.add(key)
        ;(marks[ln] ??= []).push(s)
        count[s.k] = (count[s.k] ?? 0) + 1
    }
    for (const ln of Object.keys(marks)) marks[+ln].sort((p, q) => (RANK.get(p.k) ?? 99) - (RANK.get(q.k) ?? 99))
    const compiled = g_text && go_text ? see_compiled(g_text, go_text) : {}
    return { marks, compiled, count, sites }
}

// THE MEASURED HALF — how many times each line ran, off Electrode's lossless tally (Electrode.g: one row per caller → callee, n).
//  A def line counts every run of its method, whoever called it; a call line counts the runs of exactly that caller → callee.
//   A call the tap never saw stays absent (not 0): unarmed, or a path this run didn't take — the gutter shows only what ran.
export function see_heat(sites: SeeSite[], tally: Iterable<{ from?: string | null, to: string, n: number }>): Record<number, number> {
    const into = new Map<string, number>(), pair = new Map<string, number>()
    for (const r of tally) {
        into.set(r.to, (into.get(r.to) ?? 0) + r.n)
        if (r.from) pair.set(r.from + '>' + r.to, (pair.get(r.from + '>' + r.to) ?? 0) + r.n)
    }
    const heat: Record<number, number> = {}
    for (const x of sites) {
        const n = x.def ? into.get(x.to) : pair.get(x.via + '>' + x.to)
        if (n) heat[x.line] = Math.max(heat[x.line] ?? 0, n)
    }
    return heat
}

// THE CATCH, pinned to its line — "stop the program when X" for a newcomer (Electrode.g `:catch <fn> --when=<query>`): each commission's
//  def line carries how many calls it kept of how many it saw, and each kept occasion in words — who called, the row that matched.
export type SeeCatch = { fn: string, when?: string, kept: number, seen: number, ended?: boolean, occ: { n?: number, matched?: string, from?: string, chain?: string[], step?: string }[] }
export type SeeCaught = { fn: string, kept: number, seen: number, ended: boolean, say: string }
export function see_caught(sites: SeeSite[], catches: SeeCatch[]): Record<number, SeeCaught> {
    const out: Record<number, SeeCaught> = {}
    for (const k of catches) {
        const at = sites.find((x) => x.def && x.to === k.fn)
        if (!at) continue
        const lines = [`⚑ caught ${k.fn}${k.when ? ' when its C** holds ' + k.when : ''} — kept ${k.kept} of ${k.seen} call${k.seen === 1 ? '' : 's'}${k.ended ? ' (ended)' : ''}`]
        for (const o of k.occ.slice(0, 6)) {
            const via = o.chain && o.chain.length ? o.chain.join(' ← ') : (o.from || 'from outside the tap')
            lines.push(`  #${o.n ?? '?'}${o.step ? ' at step ' + o.step : ''} — called by ${via}${o.matched ? ' — matched ' + o.matched : ''}`)
        }
        out[at.line] = { fn: k.fn, kept: k.kept, seen: k.seen, ended: !!k.ended, say: lines.join('\n') }
    }
    return out
}

// MATTER → CODE — the lines that name a kind of particle (its mainkey), for `:pane kind <Kind>`: a query or a mint (`{ Ant: 1 }`, `{ Ant: name }`),
//  the sugar (`%Ant`, `oai %Queen:Ma`), or a read of the key itself (`egg.sc.Egg`).  By the text, so it finds the lines Atlas has no row for
//   (a plain `w.o({...})` is not a mint or a probe to the compiler) — a word inside a sentence is not a kind, only a key is
export function kind_lines(text: string, kinds: string[]): Record<number, string> {
    const out: Record<number, string> = {}
    if (!kinds.length || !text) return out
    const esc = (k: string) => k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
    const res = kinds.map((k) => [k, new RegExp(`(?:[{,]\\s*['"]?|%|\\.sc\\.)${esc(k)}(?![\\w$])`)] as const)
    text.split('\n').forEach((l, ix) => {
        if (/^\s*\/\//.test(l)) return
        for (const [k, re] of res) if (re.test(l)) { out[ix + 1] = k; break }
    })
    return out
}

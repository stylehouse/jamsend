// land_kinds — THE OBSERVER's reductions (HackTe_todo §0 0b, direction 1: "the observer as a ghost").  Pure: a world's rows in, facts out.
//  The owner, 2026-11-26: *"another group of datatypes that never appeared anywhere yet... some observer of the game must reduce that
//   information as it plays out"* — and at the start of it all, *"a schema|datatype collection deriving from the code while playing with it"*.
//  Three sources meet here:
//    SEEN      what the world holds, read each time it is looked at (kinds_census) — what each kind is, what it carries, what it turns up inside
//    DECLARED  what the code says it makes and asks after (kinds_declared, off Atlas's %Map mint|probe rows)
//    KEPT      everything seen so far, folded (kinds_fold) — facts only grow; only the count of each kind NOW moves
//  So a kind can be seen AND declared (the code says so and it happened), declared but never seen (a %Paused nobody pressed yet), or seen but
//   never declared (Garden's Sprout: minted as `next[kind]`, a name no line spells — the observer catches what reading the code misses).
//  The ghost half is LandPage.g THE OBSERVER (the rows); this file never touches a particle.

// the shape of anything that holds rows — a TheC, or a plain test double
export type Rowish = { sc: Record<string, any>, o: (q?: any) => Rowish[] }

// what a value IS, said in a word a kid can read: a number, a word, some words, a flag (the snapped 1-or-absent), nothing
export type Vtype = 'num' | 'word' | 'text' | 'flag' | 'empty'
export function value_type(v: any): Vtype {
    if (v === 1 || v === true) return 'flag'
    if (v == null || v === '') return 'empty'
    if (typeof v === 'number') return 'num'
    const s = String(v)
    if (/^-?\d+(\.\d+)?$/.test(s)) return 'num'
    return /\s/.test(s) ? 'text' : 'word'
}

// machinery, not matter: Atheory's own rows (Theory.g §1.4's "slight smell" — a prefix standing in for a mark) and the snap's self line
export const is_machinery = (k: string) => !k || k === 'self' || k.startsWith('TheA')

// ONE LOOK at a world: per kind, how many stand now, whether any stood at the top, what it was found inside, what each key held
export type KindNow = { n: number, top: boolean, as: Set<Vtype>, eg: string, within: Set<string>, keys: Map<string, { as: Set<Vtype>, eg: string }> }
export function kinds_census(world: Rowish, depth = 6): Map<string, KindNow> {
    const out = new Map<string, KindNow>()
    const look = (holder: Rowish, holder_kind: string, d: number) => {
        for (const r of holder.o({})) {
            const keys = Object.keys(r.sc ?? {})
            const k = keys[0]
            if (is_machinery(k)) continue
            let kn = out.get(k)
            if (!kn) out.set(k, kn = { n: 0, top: false, as: new Set(), eg: '', within: new Set(), keys: new Map() })
            kn.n++
            if (!holder_kind) kn.top = true
            else kn.within.add(holder_kind)
            const v = r.sc[k]
            kn.as.add(value_type(v))
            if (!kn.eg && value_type(v) !== 'flag' && value_type(v) !== 'empty') kn.eg = String(v)
            for (const key of keys.slice(1)) {
                let kk = kn.keys.get(key)
                if (!kk) kn.keys.set(key, kk = { as: new Set(), eg: '' })
                const t = value_type(r.sc[key])
                kk.as.add(t)
                if (!kk.eg && t !== 'flag' && t !== 'empty') kk.eg = String(r.sc[key])
            }
            if (d > 1) look(r, k, d - 1)
        }
    }
    look(world, '', depth)
    return out
}

// WHAT THE CODE SAYS: each kind's makers and askers, off a doc's %Map rows (`{mint, mainkey, via}` / `{probe, mainkey, via}`)
export type Declared = Map<string, { made: Set<string>, asked: Set<string> }>
export function kinds_declared(rows: any[]): Declared {
    const out: Declared = new Map()
    for (const r of rows) {
        const how = r.mint ? 'made' : r.probe ? 'asked' : ''
        const k = r.mainkey == null ? '' : String(r.mainkey)
        if (!how || is_machinery(k)) continue
        let d = out.get(k)
        if (!d) out.set(k, d = { made: new Set(), asked: new Set() })
        if (r.via) d[how].add(String(r.via))
    }
    return out
}

// WHAT IS KEPT: every kind ever seen or declared, folded look by look.  `since` = the look it was first seen on (absent while unseen);
//  `most` the most that ever stood at once.  Only `n` goes down.  A fold returns what it LEARNT — each new fact as a short sentence.
export type KindFacts = {
    n: number, most: number, since: number, top: boolean, as: Set<Vtype>, eg: string,
    within: Set<string>, keys: Map<string, { as: Set<Vtype>, eg: string }>, made: Set<string>, asked: Set<string>,
}
export type Facts = { looks: number, kinds: Map<string, KindFacts> }
export const facts_new = (): Facts => ({ looks: 0, kinds: new Map() })
const kind_new = (): KindFacts => ({ n: 0, most: 0, since: 0, top: false, as: new Set(), eg: '', within: new Set(), keys: new Map(), made: new Set(), asked: new Set() })

export function kinds_fold(f: Facts, now: Map<string, KindNow>, declared?: Declared): string[] {
    const learnt: string[] = []
    f.looks++
    for (const [k, d] of declared ?? []) {
        let kf = f.kinds.get(k)
        if (!kf) { f.kinds.set(k, kf = kind_new()); learnt.push(`the code speaks of ${k}`) }
        for (const m of d.made) kf.made.add(m)
        for (const m of d.asked) kf.asked.add(m)
    }
    for (const kf of f.kinds.values()) kf.n = 0
    for (const [k, kn] of now) {
        let kf = f.kinds.get(k)
        if (!kf) f.kinds.set(k, kf = kind_new())
        if (!kf.since) { kf.since = f.looks; learnt.push(`${k} seen`) }
        kf.n = kn.n
        if (kn.n > kf.most) kf.most = kn.n
        if (kn.top && !kf.top) { kf.top = true; if (kf.since !== f.looks) learnt.push(`${k} stands on its own`) }
        for (const t of kn.as) kf.as.add(t)
        if (!kf.eg && kn.eg) kf.eg = kn.eg
        for (const h of kn.within) if (!kf.within.has(h)) { kf.within.add(h); learnt.push(`${k} found inside ${h}`) }
        for (const [key, kk] of kn.keys) {
            let kept = kf.keys.get(key)
            if (!kept) { kf.keys.set(key, kept = { as: new Set(), eg: '' }); if (kf.since !== f.looks) learnt.push(`${k} carries ${key}`) }
            for (const t of kk.as) kept.as.add(t)
            if (!kept.eg && kk.eg) kept.eg = kk.eg
        }
    }
    return learnt
}

// the three groups the owner asked for, by name
export const kinds_seen = (f: Facts) => [...f.kinds.entries()].filter(([, k]) => k.since).map(([n]) => n)
export const kinds_unseen = (f: Facts) => [...f.kinds.entries()].filter(([, k]) => !k.since).map(([n]) => n)
export const kinds_undeclared = (f: Facts) => [...f.kinds.entries()].filter(([, k]) => k.since && !k.made.size && !k.asked.size).map(([n]) => n)

// a set of types said as one word: num, num|word …  (sorted, so the same facts always say the same)
export const as_said = (s: Set<Vtype>) => [...s].filter((t) => t !== 'empty' || s.size === 1).sort().join('|')

// THE DOC → WORLD MAP: which standing world a doc's code keeps.  The basename guess (Ghost/Play/Ants.g → w:Ants) is right for a creation
//  and wrong for the page itself (Ghost/L/LandPage.g keeps w:Land).  The code says which kinds it MAKES; the world that holds most of
//   them is the one it keeps.  A tie (or no makes at all) goes to the basename, then to the first in order.
export function world_for(made: Iterable<string>, worlds: { name: string, kinds: Iterable<string> }[], basename = ''): string | null {
    const want = new Set(made)
    let best: string | null = null, score = 0
    for (const w of worlds) {
        let n = 0
        for (const k of w.kinds) if (want.has(k)) n++
        if (n > score || (n === score && n > 0 && w.name === basename)) { best = w.name; score = n }
    }
    if (best) return best
    return worlds.some((w) => w.name === basename) ? basename : null
}

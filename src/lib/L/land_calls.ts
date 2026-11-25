// land_calls — a doc's CALL GRAPH, for the land page's calls pane (Cytoss.svelte; `:pane calls <Name|doc>`).  Pure: Atlas's %Map rows for
//  the doc say what is DECLARED (every def a node, every call between them an arrow, every elvisto a dashed "left for later" arrow to its
//   e_ handler); Electrode's lossless tally says what was MEASURED (caller → callee, n).  The two are laid on one graph, so the arrows that
//    never ran stay faint and the ones that run thicken — what the program could do, and what it did.
//  A call into the doc from code the tap can't see (the House's think, a dispatch) has no caller: it arrives from OUTSIDE, one node —
//   unless it is a call left for later that only one method here leaves; then it is that method's (see the end of calls_graph).

export const OUTSIDE = '⟵ outside'

export type CallNode = { id: string, kind: string, ran: number, line: number }
export type CallEdge = { id: string, from: string, to: string, n: number, declared: boolean, later: boolean }
export type CallGraph = { nodes: CallNode[], edges: CallEdge[], ran: number }

export function calls_graph(rows: any[], tally: Iterable<{ from?: string | null, to: string, n: number }>): CallGraph {
    const nodes = new Map<string, CallNode>()
    const edges = new Map<string, CallEdge>()
    for (const r of rows) {
        if (r.def && r.method && r.method !== 'IMPORT' && !nodes.has(String(r.method))) nodes.set(String(r.method), { id: String(r.method), kind: String(r.kind ?? ''), ran: 0, line: Number(r.line) || 0 })
    }
    const edge = (from: string, to: string) => {
        const id = from + '>' + to
        let e = edges.get(id)
        if (!e) { e = { id, from, to, n: 0, declared: false, later: false }; edges.set(id, e) }
        return e
    }
    for (const r of rows) {
        if (r.call && r.method && r.via && nodes.has(String(r.method)) && nodes.has(String(r.via))) edge(String(r.via), String(r.method)).declared = true
        // an elvisto names the handler by its event: i_elvisto(w, 'Ants_fed') lands in e_Ants_fed
        if (r.elvisto && r.method && r.via && nodes.has(String(r.via))) {
            const to = nodes.has('e_' + r.method) ? 'e_' + r.method : nodes.has(String(r.method)) ? String(r.method) : ''
            if (to) { const e = edge(String(r.via), to); e.declared = true; e.later = true }
        }
    }
    let ran = 0
    for (const t of tally) {
        const to = nodes.get(t.to)
        if (!to) continue
        to.ran += t.n
        ran += t.n
        const from = t.from && nodes.has(t.from) ? t.from : OUTSIDE
        if (from === OUTSIDE && !nodes.has(OUTSIDE)) nodes.set(OUTSIDE, { id: OUTSIDE, kind: 'outside', ran: 0, line: 0 })
        edge(from, t.to).n += t.n
    }
    // A CALL LEFT FOR LATER arrives from the House (its dispatch is outside the tap), so the tally says "from outside".  When exactly one
    //  method here leaves that call — one dashed arrow in, and nothing else in the doc declared to call it — those arrivals ARE its calls:
    //   the count moves onto the dashed arrow, and outside keeps only what it really started.
    for (const to of nodes.values()) {
        const out = edges.get(OUTSIDE + '>' + to.id)
        if (!out?.n) continue
        const ins = [...edges.values()].filter((e) => e.to === to.id && e.declared && e.from !== OUTSIDE)
        if (ins.length !== 1 || !ins[0].later) continue
        ins[0].n += out.n
        edges.delete(out.id)
    }
    if (nodes.has(OUTSIDE) && ![...edges.values()].some((e) => e.from === OUTSIDE)) nodes.delete(OUTSIDE)
    return { nodes: [...nodes.values()], edges: [...edges.values()], ran }
}

// STEMMED NAMES — a creation's methods all wear its name (Ants, Ants_turn, e_Ants_fed), so on the graph the stem is said once, as the
//  creation's glyph, and the node keeps only what is its own: 🐜 · turn · fed.  A stem is the doc's own name, or any first word two
//   methods share; the e_ of an event handler is dropped too (the node is a diamond already); the bare name is its think (🐜 think).
export const STEM_GLYPHS: Record<string, string> = { Ants: '🐜', Pond: '🐟', Garden: '🌱', Volcano: '🌋', Post: '📮', Land: '🗺', Lagoon: '🌊', Electrode: '⚡', Atlas: '🧭' }
export const stem_glyph = (stem: string) => STEM_GLYPHS[stem] ?? (stem ? stem[0] + '·' : '')
export type Stemmed = { stem: string, glyph: string, rest: string, event: boolean }
export function call_stems(ids: string[], doc = ''): Map<string, Stemmed> {
    const bare = (id: string) => id.replace(/^e_/, '')
    const own = (doc.split('/').pop() ?? '').replace(/\.\w+$/, '')
    const firsts = new Map<string, number>()
    for (const id of ids) { const f = bare(id).split('_')[0]; firsts.set(f, (firsts.get(f) ?? 0) + 1) }
    const out = new Map<string, Stemmed>()
    for (const id of ids) {
        const b = bare(id), f = b.split('_')[0], event = b !== id
        const stem = id === OUTSIDE ? '' : (f === own || (firsts.get(f) ?? 0) >= 2) ? f : ''
        // the creation's own method (Ants) is its world's think — every beat starts there
        const rest = stem ? (b.slice(stem.length).replace(/^_/, '') || 'think') : b
        out.set(id, { stem, glyph: stem ? stem_glyph(stem) : '', rest, event })
    }
    return out
}

// ABDOMENS — a system's methods as a body (owner 2026-11-25: "a compound node out of the Post_* etc stemming of methods... then we should
//  see systems as abdomens!").  The stem is the abdomen; within it, a next word two or more of its methods share is a SEGMENT
//   (Land_journey_mint, Land_journey_back → Land › journey), and a node keeps only its own last word (mint, back).  A method named just
//    the segment (Land_journey) sits in it as its head.  Ids are cytoscape parents: `abd:<stem>`, `seg:<stem>_<segment>`.
export type Segmented = { abdomen: string, segment: string, leaf: string }
export function call_segments(stems: Map<string, Stemmed>): Map<string, Segmented> {
    const firsts = new Map<string, number>()
    for (const s of stems.values()) {
        if (!s.stem) continue
        const f = s.rest.split('_')[0]
        const k = s.stem + '_' + f
        firsts.set(k, (firsts.get(k) ?? 0) + 1)
    }
    const out = new Map<string, Segmented>()
    for (const [id, s] of stems) {
        if (!s.stem) { out.set(id, { abdomen: '', segment: '', leaf: s.rest }); continue }
        const parts = s.rest.split('_'), k = s.stem + '_' + parts[0]
        const seg = (firsts.get(k) ?? 0) >= 2 ? parts[0] : ''
        out.set(id, { abdomen: s.stem, segment: seg, leaf: seg ? (parts.slice(1).join('_') || parts[0]) : s.rest })
    }
    return out
}

// MATTER → THE BODY — which methods make (✚ mint) or ask after (? probe) which kind of particle, off Atlas's %Map rows (each carries the
//  enclosing method as `via`): the declared bridge from the code graph to the world's current state (its kinds, counted live)
export type Touch = { from: string, to: string, how: 'mint' | 'probe' }
export function calls_touches(rows: any[], methods: Iterable<string>): Touch[] {
    const have = new Set(methods)
    const out = new Map<string, Touch>()
    for (const r of rows) {
        const how = r.mint ? 'mint' : r.probe ? 'probe' : ''
        if (!how || !r.mainkey || !r.via || !have.has(String(r.via))) continue
        const k = r.via + '>' + r.mainkey
        // a method that both makes and asks after a kind is said once, as its maker
        if (out.get(k)?.how === 'mint') continue
        out.set(k, { from: String(r.via), to: String(r.mainkey), how: how as 'mint' | 'probe' })
    }
    return [...out.values()]
}

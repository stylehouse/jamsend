// land_calls — a doc's CALL GRAPH, for the land page's calls pane (LandCalls.svelte; `:pane calls <Name|doc>`).  Pure: Atlas's %Map rows for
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

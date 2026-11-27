<script lang="ts">
    // Cytoss — the land page's cytoscape appliance (named beside Cyto, which still stands; rename later — owner 2026-11-25), first as the
    //  CALL GRAPH pane (`:pane calls <Name|doc>`): a doc's methods as nodes and its calls as arrows, live.
    //  SYSTEMS AS ABDOMENS: a stem's methods sit inside one compound node — its abdomen (🐜 Ants, 🗺 Land) — and a next word several of them
    //   share is a segment inside that (Land › journey › mint, back): land_calls call_segments.  THE BODY'S MATTER: the doc's world, counted
    //    by kind right now (%Matter), is a body of its own beside the code, each kind a node sized by how many there are; a method that
    //     makes one (✚) or asks after it (?) is wired to it (%Touch, declared off Atlas's map).  THE PAST, PULLED AWAY: behind the graph a
    //      canvas keeps its own earlier frames, each tick drawn back into itself a little larger and turned (swirl) or sheared in bands
    //       (wave) and fainter — a camera watching its own monitor — so history drifts outward around the bright graph of now.
    //  It draws ONLY its compartment's VIEW — the Stuffica points of w:Calls (%Method, %Flow), which the move rebuilds from a reading the
    //   edge tapes at the compartment's explicit frequency (%Every), and the run commits (LandPage.g "THE CALL GRAPH AS A COMPARTMENT") —
    //    redrawn per commit, nothing polled here.  A fresh cytoscape, none of Cyto's machinery; laid out top-down (dagre: caller above callee) when its shape
    //     changes; an arrow whose count moved since the last dump FLASHES.
    //  TILTED (owner 2026-11-25): a method leans +30°, a kind on the rack -30° (cytoss_patch tilted — a polygon, its border kept inside: a
    //   cytoscape 3.33 bug); the rack stands beside the code on the side facing a data pane, and its jacks are filed in cytoss_patch so the
    //    page can run a cable per kind through the wall to CytossWorld's rack.
    //  THE NAMES ARE STEMMED: the creation's name is said once, as its glyph (🐜), and a node keeps only its own word (turn, fed) — land_calls
    //   call_stems.  Each node wears an INLAY on top of it (HTML over the canvas, kept on the node at every pan|zoom|layout frame — the way
    //    Cytui seats its overlays): the word, how often it ran, a ⚑ when a catch stands on it.  Tap a node: its inlay opens its controls —
    //     ⚑ catch it · ▶ read it · ⌖ align the panes on it · 🔎 find it — each one a :verb, the same the hole runs.
    import { onMount } from "svelte"
    import { Trail, TRAILS, type TrailMode } from "./cytoss_trail"
    import { patch_seen, patch_put, patch_drop, patch_facing, patch_shape_of, reflect, type Hold, wide, kind_hue, tilted } from "./cytoss_patch"
    import { load_cytoscape } from "$lib/O/cyto_lazy"
    import { OUTSIDE, call_stems, call_segments, type CallGraph, type Stemmed, type Touch } from "$lib/L/land_calls"
    type Caught = { kept: number, seen: number, ended?: boolean, when?: string, occ?: { n?: number, from: string, matched?: string }[] }
    type Dumped = CallGraph & { touches?: Touch[], matter?: { kind: string, n: number }[], every: number, heard: number, commits: number, waiting: string, caught?: Record<string, Caught> }
    let { n, doc, graph = null, onpick, onverb, onclose }: {
        n: string, doc: string, graph?: Dumped | null, onpick?: (method: string) => void, onverb?: (q: string) => void, onclose?: () => void
    } = $props()
    let stems = $derived(call_stems((graph?.nodes ?? []).map((x) => x.id), doc))
    let segs = $derived(call_segments(stems))
    // a node's own word: its leaf inside a segment, its rest inside an abdomen (the abdomen says the stem and its glyph)
    const word_of = (id: string) => segs.get(id)?.leaf || stems.get(id)?.rest || id
    let stem_glyphs = $derived([...new Map([...stems.values()].filter((x) => x.stem).map((x) => [x.stem, x.glyph])).entries()])
    // the inlays: one per node, seated on it in screen space; `open` is the node whose controls are showing
    type Inlay = { id: string, x: number, y: number, d: number, ran: number, s: Stemmed, outside: boolean, event: boolean }
    let inlays: Inlay[] = $state([])
    let open = $state('')
    let zoom_ok = $state(true)
    let zoom = $state(1)
    let seat_pending = 0
    let ready = $state(false)
    let el: HTMLDivElement
    let cy: any = null
    let said = $state({ nodes: 0, edges: 0, ran: 0, quiet: 0 })
    const last = new Map<string, number>()

    // THE LABEL IS THE NODE (owner 2026-11-22: "labels much bigger … they're under the node … the edges are obscured by the labels"): each node is a
    //  box exactly as wide as its words at 13px, the inlay drawn INSIDE it and scaled with the zoom — so an arrow ends at the words, never
    //   under them.  How busy a node is shows in its fill (gold once it ran) and its border (thicker the more).
    const WORD = '700 20px ui-monospace, monospace', SMALL = '600 14px ui-monospace, monospace'
    // a jack's words — big: the rack sits under (or beside) the whole call graph, so the pane is zoomed well out, and at 14px a jack read
    //  at ~5px (owner 2026-11-26: "the jacks all need to be 2x the size to be legible. probably 3x")
    const JACK_PX = 30, JACK = `600 ${JACK_PX}px ui-monospace, monospace`
    let measurer: CanvasRenderingContext2D | null = null
    const text_w = (t: string, font: string) => { measurer ??= document.createElement('canvas').getContext('2d'); if (!measurer) return t.length * 9; measurer.font = font; return measurer.measureText(t).width }
    // the node's width: its word at 17px, then the count and any ⚑ at 12px, 7px apart (the inlay's gap)
    const node_w = (id: string, ran: number) => {
        const c = graph?.caught?.[id]
        const word = word_of(id)
        const rest = [ran ? short(ran) : '', c ? '⚑' + c.kept + '/' + c.seen : ''].filter(Boolean)
        return text_w(word, WORD) + rest.reduce((t, x) => t + 7 + text_w(x, SMALL), 0)
    }
    const border = (ran: number) => (ran ? 1.5 + 1.2 * Math.log10(1 + ran) : 1)
    // an arrow's thickness is its share of the busiest arrow's calls (owner: "broader variance in edge line thickness"; then "13px is tiny,
    //  32px?") — 1px to 32px.  Cytoscape grows an arrowhead with its line, so a thick line's head is scaled back to stay a head, not a roof
    const width = (x: number, most: number) => (x ? 1 + 31 * Math.sqrt(x / Math.max(1, most)) : 1.2)
    const head = (w: number) => Math.max(0.5, Math.min(1.2, 6 / w))
    const LAYOUT = { name: 'dagre', rankDir: 'TB', nodeSep: 24, rankSep: 46, edgeSep: 16, animate: true, animationDuration: 300, fit: true, padding: 20 }
    const WORLD = 'body:world'
    // the tilt (methods +, the rack's kinds -) — 0: tilted words were unreadable (owner 2026-11-25); tilted() still draws any angle
    const TILT = 0
    // the world this doc keeps (its basename: Ghost/Play/Post.g → w:Post) — the name both racks are filed under
    let world = $derived(doc.split('/').pop()?.replace(/\.\w+$/, '') ?? '')
    // say where this side's jacks are on the screen (cytoss_patch) — on every seat, and twice a second besides, so a still graph stays fresh
    function publish() {
        if (!cy || !el) return
        const r = el.getBoundingClientRect()
        patch_put(world, 'code', cy.nodes('.kind').map((k: any) => { const p = k.renderedPosition(); return { kind: k.id().slice(5), x: r.left + p.x, y: r.top + p.y } }), r)
    }
    // THE LAYOUT: dagre lays the code (abdomens, segments, calls); the world's kinds are dealt into a grid beneath it, about as wide as the
    //  code is — dagre would put every kind in one rank, a strip as long as the world is varied
    const CELL = 84
    // what the last layout was laid for: the pane's long axis and which way the data pane lies — lay again when either changes (a data
    //  pane opening below, the panes re-arranged), never on a mere count
    let laid_for = ''
    const lay_key = () => (wide(el) ? 'wide' : 'tall') + '|' + patch_facing(world, 'code', el.getBoundingClientRect())
    function relay_if_moved() { if (cy && cy.nodes().length && lay_key() !== laid_for) lay(); else if (cy) rack(true) }
    // THE RACK: the world's kinds below (or beside) the code, on the side facing the data pane.  With a data pane saying its shape
    //  (cytoss_patch patch_shape), the rack IS that shape — the same potato, shrunk to about the code's width and MIRRORED across the wall,
    //   each jack as big as its kind's body is there (owner 2026-11-25: "a potato-like cluster of them sits in the bottom of the codegraph,
    //    reflecting the blown-up and filled-in same-shape thing in the datagraph").  Kinds the data side doesn't show (×0) line up past it.
    //     Without one, a plain row|column.  Re-placed (animated) whenever the shape moves; the code itself isn't laid again
    let racked_for = ''
    const STAY = 32
    let held: Partial<Hold> = {}, held_for = ''
    // where each kind last stood in the potato, and the line's slots for kinds the data never showed — both let go with the hold
    const stood = new Map<string, { x: number, y: number }>(), slots = new Map<string, number>()
    let mirror = new Map<string, { w: number, h: number }>()
    function rack(animate: boolean) {
        const kinds = cy.nodes('.kind')
        if (!kinds.length) return
        const code = cy.elements().not('node.kind, node.world, edge.touch, edge.within')
        const bb = code.boundingBox(), face = patch_facing(world, 'code', el.getBoundingClientRect()) || (wide(el) ? 'down' : 'right')
        const across = face === 'left' || face === 'right'
        const shape = patch_shape_of(world) ?? []
        // debounced: the rack moves only when the data's shape moved by a cell (24px), not on every breath of a card
        const q = (v: number) => Math.round(v / 24)
        const seen = shape.filter((r) => cy.getElementById('kind:' + r.kind).length)
        // and what the observer has SEEN (patch_seen) — a fact learned (a kind first shown, a kind found inside another) re-racks
        const facts = patch_seen(world)
        within(facts)
        const key = face + '|' + Math.round(bb.w) + 'x' + Math.round(bb.h) + '|' + (facts?.n ?? 0) + '|' + seen.map((r) => [r.kind, q(r.x), q(r.y), q(r.w), q(r.h)].join(',')).join(';')
        if (animate && key === racked_for && !held.since) return  // …unless the held frame is waiting to let go
        racked_for = key
        const put = (k: any, q: { x: number, y: number }, exact = false) => {
            // HYSTERESIS: a jack moves only when its mirror moved by more than a jack's breadth (STAY) — the potato's own small shifts
            //  (a card growing a row over there) are not news here.  Filmed at 0.1s before this: the big jacks were mid-slide 61 frames in 66
            const pq = k.position()
            if (!exact && animate && Math.abs(pq.x - q.x) < STAY && Math.abs(pq.y - q.y) < STAY) return
            if (Math.abs(pq.x - q.x) < 0.5 && Math.abs(pq.y - q.y) < 0.5) return
            if (animate) k.animate({ position: q }, { duration: 420, easing: 'ease-in-out' }); else k.position(q)
        }
        // the frame is HELD (cytoss_patch Hold) — widened, never refitted — and let go only when the code was laid again or the wall turned
        if (held_for !== face + '|' + laid_for) { held_for = face + '|' + laid_for; held = {}; stood.clear(); slots.clear() }
                // under the code (a wide pane) the rack goes WIDE and shallow — its depth is what zooms the code out (below 0.3 the methods lose
        //  their words); beside it (a tall pane), long down the side
        const placed = across ? reflect(seen, face, bb, Math.max(700, 1.3 * bb.h), 110, Math.max(8 * JACK_PX, 0.35 * bb.w), held)
            : reflect(seen, face, bb, Math.max(900, 1.6 * bb.w), 90, Math.max(4 * JACK_PX, 0.4 * bb.h), held)
        mirror = new Map(placed.map((r) => [r.kind, { w: r.w, h: r.h }]))
        // a jack is never smaller than its words, so it can outgrow its mirror and lie over a neighbour: pushed apart, the least way, a
        //  few rounds — the constellation kept, the overlaps gone
        //   The hysteresis (STAY) is taken FIRST — a jack whose mirror moved less than STAY starts from where it stands — then the push, then
        //    the move exactly: taken after, the STAY swallowed the small pushes and the overlaps stayed
        const boxes = placed.map((r) => {
            const k = cy.getElementById('kind:' + r.kind), pq = k.position()
            size_jack(k)
            const stay = animate && Math.abs(pq.x - r.x) < STAY && Math.abs(pq.y - r.y) < STAY
            return { r, k, x: stay ? pq.x : r.x, y: stay ? pq.y : r.y, w: Number(k.data('wd')) || r.w, h: Number(k.data('ht')) || r.h }
        })
        for (let round = 0; round < 40; round++) {
            let moved = false
            for (let i = 0; i < boxes.length; i++) for (let j = i + 1; j < boxes.length; j++) {
                const a = boxes[i], b = boxes[j], dx = b.x - a.x, dy = b.y - a.y
                const ox = (a.w + b.w) / 2 + 8 - Math.abs(dx), oy = (a.h + b.h) / 2 + 8 - Math.abs(dy)
                if (ox <= 0 || oy <= 0) continue
                moved = true
                if (ox < oy) { const p = (ox / 2) * (dx < 0 ? -1 : 1); a.x -= p; b.x += p } else { const p = (oy / 2) * (dy < 0 ? -1 : 1); a.y -= p; b.y += p }
            }
            if (!moved) break
        }
        for (const b of boxes) { b.r.x = b.x; b.r.y = b.y; put(b.k, b.r, true) }
        for (const r of placed) stood.set(r.kind, { x: r.x, y: r.y })
        // the rest — kinds the data doesn't show now as a body.  One it showed before stays where it last stood (a ghost of its place, dashed
        //  by .none when the world has none) — leaving the data is not a reason to travel; it comes back to the same spot.  The others take a
        //   slot in one of two lines past the potato, their own for good (first come, first slot), so a line never re-spreads:
        //    nearer, the kinds only ever FOUND INSIDE others (%Letter in Office, Postie, DeadLetters — tied to them by "found inside" edges);
        //    further, the kinds NEVER SEEN at all yet (the code makes or asks after them; the world hasn't shown one)
        const rest = kinds.filter((k: any) => !mirror.has(k.id().slice(5)))
        const far = placed.length ? (face === 'down' ? Math.max(...placed.map((r) => r.y + r.h / 2)) + 2 * JACK_PX : face === 'up' ? Math.min(...placed.map((r) => r.y - r.h / 2)) - 2 * JACK_PX
            : face === 'right' ? Math.max(...placed.map((r) => r.x + r.w / 2)) + 5 * JACK_PX : Math.min(...placed.map((r) => r.x - r.w / 2)) - 5 * JACK_PX)
            : (face === 'down' ? bb.y2 + 110 : face === 'up' ? bb.y1 - 110 : face === 'right' ? bb.x2 + 150 : bb.x1 - 150)
        const gap = across ? JACK_PX + 40 : 9 * JACK_PX, out = face === 'down' || face === 'right' ? 1 : -1, line_gap = across ? 10 * JACK_PX : 2.4 * JACK_PX
        const c0 = across ? bb.y1 : bb.x1
        rest.forEach((k: any) => {
            const kind = k.id().slice(5)
            size_jack(k)
            const was = stood.get(kind)
            if (was) return put(k, was)
            const line = facts?.shown.has(kind) ? 'inside' : 'unseen'
            const slot = line + ':' + kind
            if (!slots.has(slot)) slots.set(slot, [...slots.keys()].filter((x) => x.startsWith(line + ':')).length)
            const i = slots.get(slot)!, at = far + (line === 'unseen' ? out * line_gap : 0)
            put(k, across ? { x: at, y: c0 + i * gap } : { x: c0 + i * gap, y: at })
        })
        // a moved rack that ran past the pane's edge: fit once it has landed
        if (animate) setTimeout(() => { if (!cy) return; const r = cy.elements().renderedBoundingBox(); if (r.x1 < 0 || r.y1 < 0 || r.x2 > el.clientWidth || r.y2 > el.clientHeight) { const z0 = cy.zoom(), p0 = { ...cy.pan() }; cy.fit(undefined, 20); if (cy.zoom() > z0) { cy.zoom(z0); cy.pan(p0) } } }, 460)
    }
    // FOUND INSIDE: an edge from a kind to each kind it has turned up inside (the observer's facts) — a fact never unlearned, so never removed
    function within(facts: ReturnType<typeof patch_seen>) {
        if (!facts) return
        for (const [k, holders] of facts.within) for (const h of holders) {
            const id = 'in:' + k + '>' + h
            if (cy.getElementById(id).length || !cy.getElementById('kind:' + k).length || !cy.getElementById('kind:' + h).length) continue
            const e = cy.add({ group: 'edges', data: { id, source: 'kind:' + k, target: 'kind:' + h }, classes: 'within' })
            e.style({ 'line-color': `hsl(${kind_hue(k)},60%,62%)`, 'target-arrow-color': `hsl(${kind_hue(k)},60%,62%)` })
        }
    }
    // a jack's box: its mirror's size when the data side shows the kind (never smaller than its words), else as long as its words and as
    //  thick as how many there are
    function size_jack(node: any) {
        const k = node.id().slice(5), lbl = node.data('lbl') ?? k, n = Number(node.data('n')) || 0
        const m = mirror.get(k)
        // its words' room only grows (Town ×3 → ×12 widens once, then holds), and a size change smaller than STAY is not taken — so a jack
        //  keeps its size while the counts and the potato breathe
        const tw = Math.max(words_w.get(k) ?? 0, Math.round(text_w(lbl, JACK) + 30))
        words_w.set(k, tw)
        const tb = m ? tilted(Math.max(tw, Math.round(m.w)), Math.max(JACK_PX + 14, Math.round(m.h)), -TILT) : tilted(tw, Math.round(JACK_PX + 14 + 30 * Math.sqrt(n / Math.max(1, most_kind))), -TILT)
        const w0 = Number(node.data('wd')) || 0, h0 = Number(node.data('ht')) || 0
        const grow = tb.bw > w0 && tw > w0  // its words no longer fit: take it at once
        if (!w0 || grow || Math.abs(tb.bw - w0) >= STAY || Math.abs(tb.bh - h0) >= STAY) { node.data({ wd: tb.bw, ht: tb.bh }); node.style('shape-polygon-points', tb.points) }
    }
    let most_kind = 1
    const words_w = new Map<string, number>()
    function lay() {
        if (!cy) return
        laid_for = lay_key()
        const code = cy.elements().not('node.kind, node.world, edge.touch, edge.within')
        // along the pane's long axis: a wide pane reads left → right (caller left of callee), a tall one top → bottom
        const l = code.layout({ ...LAYOUT, rankDir: wide(el) ? 'LR' : 'TB', fit: false, animate: false })
        l.one('layoutstop', () => {
            rack(false)
            cy.fit(undefined, 20)
        })
        l.run()
    }
    // a compound (abdomen, segment, the world's body) stood once, under its parent
    function compound(id: string, lbl: string, cls: string, parent?: string) {
        let node = cy.getElementById(id)
        if (!node.length) node = cy.add({ group: 'nodes', data: { id, lbl, ...(parent ? { parent } : {}) }, classes: cls })
        return node
    }
    const short = (x: number) => x >= 10000 ? Math.round(x / 1000) + 'k' : x >= 1000 ? (x / 1000).toFixed(1) + 'k' : '' + x

    function sync(g: Dumped) {
        let shaped = false
        const most = Math.max(1, ...g.edges.map((e) => e.n))
        cy.batch(() => {
            for (const x of g.nodes) {
                let node = cy.getElementById(x.id)
                if (!node.length) {
                    const sg = segs.get(x.id), st = stems.get(x.id)
                    let parent: string | undefined
                    if (sg?.abdomen) {
                        parent = 'abd:' + sg.abdomen
                        compound(parent, (st?.glyph ? st.glyph + ' ' : '') + sg.abdomen, 'abdomen')
                        if (sg.segment) {
                            const seg = 'seg:' + sg.abdomen + '_' + sg.segment
                            compound(seg, sg.segment, 'segment', parent)
                            parent = seg
                        }
                    }
                    node = cy.add({ group: 'nodes', data: { id: x.id, ...(parent ? { parent } : {}) }, classes: 'method' })
                    shaped = true
                }
                // a method leans +30° (the rack's kinds lean -30°): a tilted box, its corners the node's polygon
                const tb = tilted(Math.ceil(node_w(x.id, x.ran)) + 24, 38, TILT)
                node.data({ ran: x.ran, wd: tb.bw, ht: tb.bh, bw: border(x.ran) })
                node.style('shape-polygon-points', tb.points)
                node.toggleClass('caught', !!graph?.caught?.[x.id] && !graph?.caught?.[x.id]?.ended)
                node.toggleClass('outside', x.id === OUTSIDE)
                node.toggleClass('event', x.kind === 'e' || /^e_/.test(x.id))
                node.toggleClass('quiet', !x.ran && x.id !== OUTSIDE)
            }
            for (const e of g.edges) {
                let edge = cy.getElementById(e.id)
                if (!edge.length) {
                    edge = cy.add({ group: 'edges', data: { id: e.id, source: e.from, target: e.to } })
                    shaped = true
                }
                const ew = width(e.n, most)
                edge.data({ w: ew, as: head(ew), lbl: e.n ? short(e.n) : e.later ? '↷ later' : '' })
                edge.toggleClass('later', e.later)
                edge.toggleClass('unrun', !e.n)
                const was = last.get(e.id) ?? 0
                if (e.n > was && was > 0) {
                    edge.addClass('fire')
                    setTimeout(() => edge.removeClass('fire'), 450)
                }
                last.set(e.id, e.n)
            }
            // the world's body: a kind is never removed once seen (it reads ×0 when the world has none — Food eaten, Scent rained off), so
            //  the shape holds while the counts breathe
            const matter = g.matter ?? [], touches = g.touches ?? []
            if (matter.length || touches.length) compound(WORLD, '🌍 the world, now', 'world')
            const most_k = Math.max(1, ...matter.map((m) => m.n))
            const kinds = new Set([...matter.map((m) => m.kind), ...touches.map((t) => t.to)])
            for (const k of kinds) {
                const id = 'kind:' + k
                let node = cy.getElementById(id)
                if (!node.length) {
                    node = cy.add({ group: 'nodes', data: { id, parent: WORLD }, classes: 'kind' })
                    shaped = true
                }
                const n = matter.find((m) => m.kind === k)?.n ?? 0
                // a jack on the rack: a box leaning -30°, as long as its words, as thick as how many there are
                const lbl = k + (n ? ' ×' + n : '')
                most_kind = most_k
                node.data({ lbl, n })
                size_jack(node)
                node.style({ 'background-color': `hsl(${kind_hue(k)},45%,34%)`, 'border-color': `hsl(${kind_hue(k)},70%,70%)` })
                node.toggleClass('none', !n)
            }
            for (const t of touches) {
                const id = 't:' + t.from + '>' + t.to
                if (!cy.getElementById(t.from).length) continue
                let edge = cy.getElementById(id)
                if (!edge.length) {
                    edge = cy.add({ group: 'edges', data: { id, source: t.from, target: 'kind:' + t.to }, classes: 'touch' })
                    shaped = true
                }
                edge.toggleClass('mint', t.how === 'mint')
                edge.toggleClass('probe', t.how === 'probe')
            }
        })
        if (shaped) lay()
        seat()
        said = { nodes: g.nodes.filter((x) => x.id !== OUTSIDE).length, edges: g.edges.length, ran: g.ran, quiet: g.nodes.filter((x) => !x.ran && x.id !== OUTSIDE).length }
    }

    // keep every inlay on its node — coalesced to one frame, since a layout animation renders many
    function seat() {
        if (seat_pending || !cy) return
        seat_pending = requestAnimationFrame(() => {
            seat_pending = 0
            if (!cy) return
            publish()
            const z = cy.zoom()
            zoom_ok = z >= 0.3
            zoom = z
            inlays = cy.nodes('.method').map((node: any) => {
                const p = node.renderedPosition(), id = node.id()
                return { id, x: p.x, y: p.y, d: node.renderedWidth(), ran: Number(node.data('ran')) || 0, s: stems.get(id) ?? { stem: '', glyph: '', rest: id, event: false },
                    outside: id === OUTSIDE, event: node.hasClass('event') }
            })
        })
    }
    const verb = (q: string) => { onverb?.(q); open = '' }

    // THE PAST, PULLED AWAY (cytoss_trail.ts) — off here by default: the code graph barely changes, so it only costs (owner 2026-11-25)
    let trail: TrailMode = $state('off')
    let hist: HTMLCanvasElement
    let stage: HTMLDivElement
    let trailer: Trail | null = null
    $effect(() => {
        if (!hist || !stage) return
        trailer ??= new Trail(hist, stage, () => el.querySelectorAll('canvas') as any)
        if (trail === 'off') { trailer.clear(); return }
        const iv = setInterval(() => trailer?.tick(trail), 90)
        return () => clearInterval(iv)
    })
    let unobserve = () => {}
    onMount(() => {
        let dead = false
        ;(async () => {
            const cytoscape = await load_cytoscape()
            if (dead) return
            cy = cytoscape({
                container: el, minZoom: 0.05, maxZoom: 3, autounselectify: true,
                style: [
                    { selector: 'node', style: { 'label': '', 'shape': 'round-rectangle', 'height': 34, 'background-color': '#f0c674', 'border-color': '#fff0b0' } },
                    // data mappings only where the data is — a compound (abdomen, segment, the world's body) has no wd|bw, and a mapping on it
                    //  warns on every style pass (thousands a minute)
                    { selector: 'node[wd]', style: { 'width': 'data(wd)' } },
                    { selector: 'node[bw]', style: { 'border-width': 'data(bw)' } },
                    { selector: 'node.event', style: { 'background-color': '#c792ea', 'border-color': '#f0d8ff', 'shape': 'cut-rectangle' } },
                    { selector: 'node.outside', style: { 'background-color': '#3a4a44', 'border-color': '#6f8f80', 'shape': 'round-tag' } },
                    { selector: 'node.caught', style: { 'border-color': '#ff5a4a', 'border-width': 4 } },
                    { selector: 'node.open', style: { 'overlay-color': '#ffffff', 'overlay-opacity': 0.12, 'overlay-padding': 5 } },
                    { selector: 'node.quiet', style: { 'background-color': '#1e2a22', 'border-color': '#4a6a5a', 'border-style': 'dashed' } },
                    { selector: 'edge', style: { 'width': 'data(w)', 'curve-style': 'bezier', 'line-color': '#e8c060', 'target-arrow-color': '#e8c060',
                        'target-arrow-shape': 'triangle', 'arrow-scale': 'data(as)', 'label': 'data(lbl)', 'font-size': 14, 'font-family': 'ui-monospace, monospace', 'color': '#ffe08a',
                        'text-background-color': '#0b1310', 'text-background-opacity': 0.85, 'text-background-padding': 2, 'text-background-shape': 'roundrectangle', 'text-rotation': 'autorotate', 'transition-property': 'line-color, target-arrow-color, width', 'transition-duration': 200 } },
                    { selector: 'edge.unrun', style: { 'line-style': 'dotted', 'line-color': '#5a8a72', 'target-arrow-color': '#5a8a72', 'opacity': 0.85 } },
                    { selector: 'edge.later', style: { 'line-style': 'dashed', 'line-color': '#c792ea', 'target-arrow-color': '#c792ea', 'color': '#d8b0ff' } },
                    { selector: 'edge.fire', style: { 'line-color': '#fff6c0', 'target-arrow-color': '#fff6c0' } },
                    // the bodies: an abdomen per stem, its segments inside, the world beside them
                    { selector: 'node.abdomen, node.segment, node.world', style: { 'label': 'data(lbl)', 'text-valign': 'top', 'text-halign': 'center', 'font-family': 'ui-monospace, monospace',
                        'font-weight': 700, 'shape': 'round-rectangle', 'corner-radius': 28, 'padding': 16, 'text-margin-y': -4 } },
                    { selector: 'node.abdomen', style: { 'background-color': '#3a2f12', 'background-opacity': 0.45, 'border-color': '#c9a24a', 'border-width': 2, 'font-size': 24, 'color': '#f0d27a' } },
                    { selector: 'node.segment', style: { 'background-color': '#4a3c16', 'background-opacity': 0.5, 'border-color': '#a8893e', 'border-width': 1.5, 'border-style': 'dashed', 'font-size': 18, 'color': '#e8cf8a', 'padding': 10 } },
                    { selector: 'node.world', style: { 'background-color': '#12382a', 'background-opacity': 0.5, 'border-color': '#5ad1a0', 'border-width': 2, 'font-size': 20, 'color': '#9ff0c8' } },
                    { selector: 'node.method', style: { 'shape': 'polygon', 'height': 'data(ht)', 'border-position': 'inside' } },  // ⚠ cytoscape 3.33: a polygon's border outside its box looks up nodeShapes['polygon'] (undefined) — keep it inside
                    { selector: 'node.kind', style: { 'shape': 'polygon', 'border-position': 'inside', 'width': 'data(wd)', 'height': 'data(ht)', 'background-color': '#2f8f6a', 'border-color': '#9ff0c8', 'border-width': 2,
                        'label': 'data(lbl)', 'text-valign': 'center', 'font-size': JACK_PX, 'font-weight': 600, 'font-family': 'ui-monospace, monospace', 'color': '#eafff4',
                        'text-outline-color': '#0b1310', 'text-outline-width': 4 } },
                    { selector: 'node.kind.none', style: { 'background-color': '#18302a', 'border-style': 'dashed', 'opacity': 0.7 } },
                    { selector: 'edge.touch', style: { 'label': '', 'width': 1.5, 'arrow-scale': 0.8, 'curve-style': 'bezier', 'opacity': 0.75 } },
                    { selector: 'edge.touch.mint', style: { 'line-color': '#5ad1a0', 'target-arrow-color': '#5ad1a0', 'line-style': 'solid' } },
                    { selector: 'edge.within', style: { 'label': '', 'width': 1.2, 'line-style': 'dashed', 'line-dash-pattern': [4, 3], 'curve-style': 'unbundled-bezier', 'control-point-distances': [24], 'control-point-weights': [0.5],
                        'target-arrow-shape': 'circle', 'arrow-scale': 0.6, 'opacity': 0.8 } },
                    { selector: 'edge.touch.probe', style: { 'line-color': '#7fb4ff', 'target-arrow-color': '#7fb4ff', 'line-style': 'dotted', 'target-arrow-shape': 'circle' } },
                ],
            })
            cy.on('tap', 'node.method', (ev: any) => {
                const id = ev.target.id()
                if (id !== OUTSIDE) open = open === id ? '' : id
                cy.nodes().removeClass('open')
                if (open) cy.getElementById(open).addClass('open')
            })
            cy.on('tap', (ev: any) => { if (ev.target === cy) { open = ''; cy.nodes().removeClass('open') } })
            cy.on('render', seat)
            // the pane settles its size after cytoscape measured it (a grid reflowing, a pane opening beside) — measure again, and fit what was laid
            const ro = new ResizeObserver(() => { if (!cy) return; cy.resize(); cy.fit(undefined, 20); seat(); relay_if_moved() })
            ro.observe(el)
            const pub = setInterval(() => { publish(); relay_if_moved() }, 500)
            unobserve = () => { ro.disconnect(); clearInterval(pub); patch_drop(world, 'code') }
            ready = true
        })()
        return () => { dead = true; unobserve(); if (seat_pending) cancelAnimationFrame(seat_pending); cy?.destroy(); cy = null }
    })
    // a dump committed → redraw from the rows
    $effect(() => {
        const g = graph
        if (ready && cy && g) sync(g)
    })
</script>

<div class="calls" data-pane={n}>
    <div class="bar">
        <b>{n}</b> <span class="what">⇶ calls in {doc.replace(/^Ghost\//, '')}</span>
        <small title="methods · arrows · calls counted (· never reached yet)">{said.nodes} methods · {said.edges} arrows · {short(said.ran)} calls{said.quiet ? ' · ' + said.quiet + ' not reached yet' : ''}</small>
        {#if graph}<small class="dump" title="a compartment reads this tab's runner every {graph.every}ms (its %Every row; :pane calls … --every=N), tapes a reading only when the calls changed, and its view commits only when what it shows changed">⟳ read every {graph.every >= 1000 ? graph.every / 1000 + 's' : graph.every + 'ms'} · {graph.heard} readings · {graph.commits} commits</small>{/if}
        {#if graph?.waiting}<small class="wait">{graph.waiting}</small>{/if}
        <button type="button" title="≈ trails — the graph's past frames, pulled outward behind it: {TRAILS.join(' · ')} (now {trail}) — looks only, keeps nothing"
            onclick={() => trail = TRAILS[(TRAILS.indexOf(trail) + 1) % TRAILS.length]}>≈ {trail}</button>
        <button type="button" title="lay it out again" onclick={() => lay()}>⟲</button>
        {#if onclose}<button type="button" title="close the graph" onclick={onclose}>×</button>{/if}
    </div>
    <div class="legend">
        <span class="k-call">→ a call (thicker = more)</span><span class="k-later">⇢ left for later</span><span class="k-unrun">⋯ never ran yet</span>
        <span class="k-event">◆ answers an event</span><span class="k-out">⟵ from outside (the page's think)</span><span>tap a method: ⚑ catch it · ▶ read it · ⌖ align · 🔎 find</span>
        {#each stem_glyphs as [stem, g] (stem)}<span class="k-stem">{g} {stem} = its abdomen</span>{/each}
        {#if graph?.matter?.length || graph?.touches?.length}<span class="k-world">● a kind in the world (bigger = more) · <span class="k-mint">→ makes it</span> · <span class="k-probe">⋯● asks after it</span> · <span class="k-in">┄● found inside</span></span>{/if}
    </div>
    <div class="stage" bind:this={stage}>
        <canvas class="trail" bind:this={hist}></canvas>
        <div class="cy" bind:this={el}></div>
        {#if zoom_ok}
            <div class="inlays">
                {#each inlays as x (x.id)}
                    {@const c = graph?.caught?.[x.id]}
                    <div class="inlay" class:outside={x.outside} class:event={x.event} class:quiet={!x.ran && !x.outside} class:open={open === x.id}
                        style="left:{x.x}px; top:{x.y}px; transform: translate(-50%, -50%) scale({zoom})" title={x.id}>
                        <span class="face" style="transform: rotate({TILT}deg)"><span class="word">{word_of(x.id)}</span>
                        {#if x.ran}<small class="ran">{short(x.ran)}</small>{/if}
                        {#if c}<small class="flag" class:ended={c.ended} title="⚑ caught {c.kept} of {c.seen}{c.ended ? ' (ended)' : ''}">⚑{c.kept}/{c.seen}</small>{/if}</span>
                        {#if open === x.id && !x.outside}
                            <span class="tools">
                                {#if c}
                                    <span class="caught-say">⚑ {c.ended ? 'caught' : 'catching'} <b>{x.id}</b>{c.when ? ' when it holds ' + c.when : ''} — it watched {c.seen} call{c.seen === 1 ? '' : 's'} and KEPT the first {c.kept}{c.ended ? ' (ended)' : ''}{#if c.occ?.length}:{#each c.occ as o}<br>#{o.n ?? '?'} — called by {o.from}{o.matched ? ' — it held ' + o.matched : ''}{/each}{/if}<br><small>a catch doesn't stop the program — it keeps a note of each call it catches (who called, what was in reach); read them on the code's ⚑ line too</small></span>
                                {:else}
                                    <span class="caught-say"><b>{x.id}</b> — ⚑ catch: keep a note of its next 3 calls (who called it, what it held) · ▶ read it · ⌖ line the panes up on it · 🔎 find it</span>
                                {/if}
                                {#if c && !c.ended}<button type="button" title="end this catch" onclick={() => verb(`:catch off ${x.id}`)}>⚑✕</button>
                                {:else}<button type="button" title="catch the next three calls of {x.id} — who called it, and what it held" onclick={() => verb(`:catch ${x.id} --k=3`)}>⚑</button>{/if}
                                <button type="button" title="read {x.id} in the code" onclick={() => { onpick?.(x.id); open = '' }}>▶</button>
                                <button type="button" title="align every pane on {x.id}" onclick={() => verb(`:pane align ${x.id}`)}>⌖</button>
                                <button type="button" title="find {x.id} everywhere" onclick={() => verb(`:pane find ${x.id} --in=${doc}`)}>🔎</button>
                            </span>
                        {/if}
                    </div>
                {/each}
            </div>
        {/if}
    </div>
</div>

<style>
    .calls { display: flex; flex-direction: column; min-width: 0; min-height: 0; border: 1px solid #5a4a20; border-radius: 6px; overflow: hidden; background: #0b1310 }
    .bar { display: flex; gap: 8px; align-items: baseline; padding: 2px 8px; background: #241f10; font: 11px ui-monospace, monospace; border-left: 4px solid #f0c674 }
    .what { color: #f0d27a }
    .dump { color: #9fd8b8; opacity: .9 }
    .wait { color: #e0b060 }
    small { opacity: .7 }
    .bar button:first-of-type { margin-left: auto }
    .k-world { color: #9ff0c8 } .k-mint { color: #5ad1a0 } .k-probe { color: #7fb4ff } .k-in { color: #c8a8f0 }
    .trail { position: absolute; inset: 0; width: 100%; height: 100%; pointer-events: none }
    button { background: none; border: none; color: #cfe3d8; cursor: pointer; padding: 0 2px }
    .legend { display: flex; flex-wrap: wrap; gap: 2px 12px; padding: 3px 8px; font: 10px ui-monospace, monospace; color: #a9c9b8; border-bottom: 1px solid #2a2a1a }
    .k-call { color: #d8b050 } .k-later { color: #c792ea } .k-unrun { color: #6a8a7a } .k-event { color: #c792ea } .k-out { color: #9fb6a8 }
    .k-stem { color: #f0d27a }
    .stage { position: relative; flex: 1 1 auto; min-height: 0; overflow: hidden }
    .cy { position: absolute; inset: 0 }
    .inlays { position: absolute; inset: 0; pointer-events: none }
    .inlay { position: absolute; transform-origin: center; display: flex; gap: 8px; align-items: baseline; white-space: nowrap; padding: 0; line-height: 1;
        font: 600 12px ui-monospace, monospace; color: #1d1608; gap: 7px }
    .inlay .ran { font-size: 14px; opacity: .7 }
    .inlay .flag { font-size: 14px; color: #b0201a; font-weight: bold }
    .inlay .flag.ended { opacity: .55; font-weight: normal }
    .inlay.event { color: #24103a }
    .inlay.outside, .inlay.quiet { color: #b8d0c0 }
    .inlay.open { z-index: 2; pointer-events: auto }
    .inlay .face { display: inline-flex; gap: 7px; align-items: baseline; white-space: nowrap }
    .inlay .word { font: 700 20px ui-monospace, monospace }
    .inlay .ran, .inlay .flag { font-size: 14px !important }
    .caught-say { display: block; flex-basis: 100%; white-space: normal; width: 300px; font: 12px/1.35 ui-monospace, monospace; color: #e8f3ec; padding: 2px 4px 4px }
    .caught-say small { opacity: .7 }
    .tools { flex-wrap: wrap; justify-content: center; position: absolute; top: calc(100% + 9px); left: 50%; transform: translateX(-50%); display: flex; gap: 3px; padding: 3px; border-radius: 5px;
        background: #1d2a1f; outline: 1px solid #f0c674; box-shadow: 0 3px 10px #000a }
    .tools button { font: 11px ui-monospace, monospace; padding: 0 3px; border-radius: 3px; background: #2a3a2c }
    .tools button:hover { background: #3a5a3c }
</style>

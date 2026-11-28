<script lang="ts">
    // CytossWorld — Cytoss's DATA graph: a world's particles as STUFFMUSH, inlaid in the graph (owner 2026-11-25: "we need to compress that
    //  data a little more, as it's bouncing around everywhere... I think we need to inlay Stuffmush everywhere, it's not reading much like
    //   C** data yet").  The first cut drew every particle as its own dot (120 letters, 120 dots, each sprouting and gliding); this one draws
    //    what Stuffmush says about them — so 120 letters are ONE group, `Letter ×120` with its facts said once and its spreads every value.
    //
    //  THE PIPELINE, in three layers, each a subtraction of the one before:
    //   1. the WORLD — w:<name>, the creation's live particles.
    //   2. the VIEW — a Screen (screen.svelte.ts) standing a deep, open-gated Seem `mush` over the world (Ghost/A/Stuffica.g): walked
    //       through Stuffica's door only when the world STIRRED, and Stuffmush_tree groups each level as Stuffing did (one mainkey, keys
    //        differing by at most one; facts and spreads).  This layer is .g: the grouping, the opening, the pins are Stuffica's, not mine.
    //   3. the GLASS — one cytoscape node per TOP group, sized to the MushLevel card inlaid on it (the same renderer Stuffmush draws with);
    //       the bodies packed into a POTATO (cytoss_world pack: each stays while it fits, a new one settles on the rim), a gone one left a
    //        GHOST holding its place so a returner comes back there.  The graph holds boxes; the reading is the card.  The top rows open
    //         by themselves the first time they're seen (the first /* — owner 2026-11-25), a shut after that is kept.  A click in a card opens|pins exactly as in Stuffmush (an
    //         arrival on the view), the card grows, and the bodies after it slide along.
    //  The glass TAKES TURNS with its animation (cytoss_frames.ts Turns — Cyto's takeTurns courtesy): a tree that lands mid-slide waits
    //   for the slide's end, only the latest waits; a click hurries.
    //  ACROSS THE WALL (cytoss_patch patch_shape): the potato's shape, one rect per kind, filed for the code side — whose rack draws the
    //   same constellation shrunk and mirrored, so the big kinds here are the big jacks there.  The trail (≈) still draws only the
    //   graph's canvases — the cards are DOM, so it streaks the boxes, not the words.
    import { onMount, tick, untrack } from "svelte"
    import { load_cytoscape } from "$lib/O/cyto_lazy"
    import { Screen } from "$lib/O/ui/screen.svelte"
    import MushLevel, { Places, ghost_opacity, type Placed } from "$lib/O/ui/MushLevel.svelte"
    import { pack, Foam, grow_pack, keep_pack, strip_tiles, type Tile, type Rect } from "./cytoss_world"
    import { Turns } from "./cytoss_frames"
    import { Trail, TRAILS, type TrailMode } from "./cytoss_trail"
    import { patch_saw, patch_put, patch_drop, patch_shape, kind_hue, type Shape } from "./cytoss_patch"
    import { poly_centroid, poly_area } from "$lib/O/vyto_geometry"
    let { H = null, n = '', name = '', world, every = 300, onclose }: { H?: any, n?: string, name?: string, world: () => any, every?: number, onclose?: () => void } = $props()
    let el: HTMLDivElement
    let hist: HTMLCanvasElement
    let stage: HTMLDivElement
    let cy: any = null
    let ready = $state(false)
    // off until asked: the trail costs a full-pane redraw ~12×/s (owner 2026-11-25: "turn off the glow effect and I can see it at a decent fps")
    let trail: TrailMode = $state('off')
    let stood = $state(true)
    // THE LOOK — boxes (cytoscape's potato of round rects, cards inlaid) or CELLS (owner 2026-11-26: "the datagraph side of things could use
    //  a little more bending into cell-shape, voronoi has worked well before... can it be a toggle?" — then: "the cell layout needs to totally
    //   replace the current layout algorithm (unrelated cytoscape nodes with inlays?) to take up the whole space").  In CELLS cytoscape is
    //    put away: the pane IS the layout — a Voronoi treemap (cytoss_world Foam) cuts the whole pane into one cell per body, each cell's
    //     area its card's share of the room, relaxed a few steps a frame until it settles, then still.  The cards sit in their cells; a cell
    //      can be dragged by its margin.  Same bodies, same places (Places), same cards — switching either way is cheap.  Kept per viewer
    //  And STACK (owner, same day: "cells|boxes|stack, where we might learn %House is the size of all the others and they can be stacked beside
    //   it"): cytoss_world grow_pack, the growing bin packer — biggest first, the rest beside it, then below, toward the pane's shape.
    //  And TILES (owner 2026-11-26: "we might like to have an entirely new layout scheme as well"): cytoss_world strip_tiles, an ordered
    //   treemap — the pane cut into strips, each body a tile of its card's share, and the card FILLS its tile (its width the tile's, its scale
    //    what makes its height fit).  The cell is the card: nothing between what is drawn and what it holds.
    const LOOKS = ['boxes', 'cells', 'stack', 'tiles'] as const
    const LOOK_SAY = { boxes: '▢ boxes', cells: '⬡ cells', stack: '▤ stack', tiles: '▦ tiles' }
    let look: (typeof LOOKS)[number] = $state((() => { try { const l = localStorage.getItem('cytoss_look'); return (LOOKS as readonly string[]).includes(l ?? '') ? l as any : 'boxes' } catch { return 'boxes' } })())
    $effect(() => {
        const l = look
        try { localStorage.setItem('cytoss_look', l) } catch {}
        if (ready && cy) untrack(() => { cells = []; stack_key = ''; foam_key = ''; tile_key = ''; tick().then(() => { if (l === 'boxes') cy?.resize(); turns?.offer(() => frame(tree), 'hurry') }) })
    })
    type Cell = { id: string, d: string, bd: string, bg: string, ghost: boolean }
    let cells: Cell[] = $state([])

    // 2. the VIEW
    const VIEW = 'mush'
    const screen = new Screen(() => H, 'CytossWorld', [{ name: VIEW, kinds: ['*'], opts: { deep: 1, open: 1, auto: [] } }], ['Stuffica_stirred', 'Stuffmush_tree'])
    const arrive = (sc: Record<string, string>) => { hurry = true; screen.arrive(VIEW, sc) }
    // the House's own timekeeping rows (%self) are not the world's
    let tree: any[] = $derived.by(() => screen.read(() => H.Stuffmush_tree(screen.w, VIEW).filter((g: any) => g.kind !== 'self'), []))
    // the world found again each read: a re-play stands a fresh one
    function refresh() {
        const w = untrack(world)
        stood = !!w
        if (w) screen.seat(VIEW, w, true)
        // a ghost standing: a frame now and then to fade it and, past its time, close its place
        if (ready && bodies.haunted()) turns?.offer(() => frame(untrack(() => tree)))
    }

    // 3. the GLASS
    type Seat = { id: string, g: any, ghost: boolean, age: number, x: number, y: number, z: number, born: boolean, delta: number, mw?: number, fw?: number }
    let seats: Seat[] = $state([])
    const cards = new Map<string, HTMLDivElement>()
    // STICKY SIZES: a body's box grows at once but shrinks only once its card has stayed smaller for SHRINK_MS — a row coming and going
    //  inside a card must not re-pack the neighbours each time (owner 2026-11-25: "it is very spastic... lots of debouncing still to do")
    const boxes = new Map<string, { w: number, h: number, smaller: number }>()
    // in the stack a card's box is a TILE that others are fitted round, so it holds its size far longer (the cells, twice SHRINK_MS) (a Postie line with a value or
    //  three more swung its card 360↔600px wide every few seconds, and each swing re-fitted the stack) — STICK_MS
    const STICK_MS = 20000
    function sticky(id: string, w: number, h: number, now: number, hold = SHRINK_MS) {
        const b = boxes.get(id)
        if (!b || w > b.w || h > b.h) { const n = { w: Math.max(w, b?.w ?? 0), h: Math.max(h, b?.h ?? 0), smaller: 0 }; boxes.set(id, n); return n }
        if (w < b.w - 4 || h < b.h - 4) {
            b.smaller ||= now
            if (now - b.smaller > hold) { b.w = w; b.h = h; b.smaller = 0 }
        } else b.smaller = 0
        return b
    }
    // THE VIEW: readable first, and STILL (owner 2026-11-25: "it is very spastic... things start big and tween into place constantly, and
    //  isn't big enough to read anything in").  The potato packs round model (0,0); the view's middle and zoom are HELD — a body coming
    //   or going never shifts the others (the first cut re-centred on the cluster's bounds, and every arrival moved everything) — and
    //    move only past a buffer (view() below; 2026-11-26).  The viewer's own zoom|pan holds until ⤢
    let zoomed_for = 0, view_mid: { x: number, y: number } | null = null
    let held = false
    function view() {
        if (held || !cy) return
        const W = el.clientWidth, Ht = el.clientHeight
        if (!W || !Ht) return
        const bb = cy.nodes('.body').boundingBox()
        // fitted to the potato's own extent, about a HELD middle: the middle moves only when the potato at this zoom would run off the
        //  pane, or sits a sixth of the pane off it — pinned to (0,0) for good, a potato grown lopsided ran off one edge with the other
        //   side empty (filmed 2-up in a row, House cut in half)
        const mid = view_mid ?? { x: 0, y: 0 }
        const fits = (z: number, m: { x: number, y: number }) => (bb.x2 - m.x) * z < W / 2 - 16 && (m.x - bb.x1) * z < W / 2 - 16 && (bb.y2 - m.y) * z < Ht / 2 - 16 && (m.y - bb.y1) * z < Ht / 2 - 16
        const centre = { x: (bb.x1 + bb.x2) / 2, y: (bb.y1 + bb.y2) / 2 }
        const need = Math.min((W - 32) / Math.max(1, bb.w), (Ht - 32) / Math.max(1, bb.h))
        // zoomed UP to the potato, buffered as the other looks (owner 2026-11-26: "keep is zoomed right up on the pane (also bufferdly)") —
        //  out at once when it would spill, in only past 15% of room; it used to step out only, and sat at 0.6 with half the pane empty
        const z = Math.min(1.6, buffered(zoomed_for || 1, need, true))
        zoomed_for = z
        if (!view_mid || !fits(z, mid) || Math.abs(mid.x - centre.x) * z > W / 6 || Math.abs(mid.y - centre.y) * z > Ht / 6) view_mid = centre
        if (cy.zoom() !== z) cy.zoom(z)
        const pan = cy.pan(), want = { x: W / 2 - view_mid.x * z, y: Ht / 2 - view_mid.y * z }
        if (Math.abs(pan.x - want.x) > 0.5 || Math.abs(pan.y - want.y) > 0.5) cy.pan(want)
    }
    const GAP = 28, PAD = 10, SLIDE = 420, GHOST_MS = 20000, SHRINK_MS = 4000
    // the bodies' places (MushLevel's Places — the same keeper every row inside a card uses): first-seen order, a gone one a ghost
    const bodies = new Places<any>(GHOST_MS)
    let standing: Placed<any>[] = []
    const last_n = new Map<string, number>()
    const delta_at = new Map<string, { d: number, t: number }>()
    let hurry = false
    let turns: Turns | null = null

    // a group's card, bound by id — what a frame measures its body by
    function card(node: HTMLDivElement, id: string) {
        cards.set(id, node)
        return { destroy() { if (cards.get(id) === node) cards.delete(id) } }
    }

    // one frame: the bodies sized to their cards and packed into the potato (cytoss_world pack — each stays where it was while it fits,
    //  a new one settles on the rim), a gone one left as a GHOST holding its place for GHOST_MS, so a returner comes back to the same spot
    //   and a run of comings and goings reads as a procession, not a reshuffle.  The shape is filed for the code side's rack to mirror
    //    (patch_shape).  Says how long its slide runs, so the next frame can take its turn
    function frame(groups: any[]): number {
        if (!cy) return 0
        if (look === 'cells') return foam_frame(groups)
        if (look === 'stack') return stack_frame(groups)
        if (look === 'tiles') return tile_frame(groups)
        const alive = new Set(groups.map((g) => g.id))
        const now = performance.now()
        // the places: each body where it first stood; a gone one a ghost (its last card, fading) holding its place for GHOST_MS, an
        //  obstacle to the packing so a returner lands in its own spot; past its time it goes and its place closes
        standing = bodies.see(groups, (g) => g.id, now)
        const kept = new Set(standing.map((e) => e.key))
        // a place closed (a ghost's time up): this frame, and only this one, the rest close in toward the middle — between closings a
        //  body never creeps, so a returner finds its place exactly where it left it
        let closed = 0
        cy.nodes('.body').forEach((node: any) => { if (!kept.has(node.id().slice(5))) { node.remove(); boxes.delete(node.id().slice(5)); closed++ } })
        // a returner is no longer its own ghost — clear the mark BEFORE the ghosts become obstacles, or it blocks its own place
        const back = new Set<string>()
        for (const e of standing) {
            const node = cy.getElementById('body:' + e.key)
            if (e.ghost) node.addClass('ghost').ungrabify()
            else if (node.hasClass('ghost')) { node.removeClass('ghost').grabify(); back.add(e.key) }
        }
        const ghosts = cy.nodes('.body.ghost')
        const order = standing.filter((e) => !e.ghost).map((e) => ({ g: e.item }))
        const sized = order.map(({ g }) => {
            const c = cards.get(g.id)
            return { id: g.id, ...sticky(g.id, (c?.offsetWidth ?? 120) + 2 * PAD, (c?.offsetHeight ?? 30) + 2 * PAD, now) }
        })
        const was = new Map<string, { x: number, y: number }>()
        // a body that resized keeps its TOP-LEFT (its card is pinned there): its old centre moves by half the change
        const size_of = new Map(sized.map((r) => [r.id, r]))
        cy.nodes('.body').forEach((n: any) => {
            const id = n.id().slice(5), r = size_of.get(id)
            if (!alive.has(id)) return
            const q = n.position()
            was.set(id, r ? { x: q.x + (r.w - n.data('wd')) / 2, y: q.y + (r.h - n.data('ht')) / 2 } : q)
        })
        const fixed: Rect[] = ghosts.map((n: any) => ({ ...n.position(), w: n.data('wd'), h: n.data('ht') }))
        const aspect = Math.max(0.6, Math.min(3, el.clientWidth / Math.max(1, el.clientHeight)))
        const at = pack(sized, was, fixed, GAP, aspect, closed ? 0.2 : 0)
        let moved = false
        cy.batch(() => {
            for (const { g } of order) {
                const r = at.get(g.id)!, p = { x: r.x, y: r.y }
                // how many rows it gained or lost since the last frame — said on the card for a moment (✚3 ✕1)
                const rows = g.rows.length, was_n = last_n.get(g.id)
                if (was_n !== undefined && was_n !== rows) delta_at.set(g.id, { d: rows - was_n, t: now })
                last_n.set(g.id, rows)
                const id = 'body:' + g.id
                let node = cy.getElementById(id)
                if (!node.length) {
                    node = cy.add({ group: 'nodes', data: { id, kind: g.kind, lbl: g.kind, wd: r.w, ht: r.h, bd: `hsl(${kind_hue(g.kind)},55%,55%)` }, position: p, classes: 'body born' })
                    setTimeout(() => { node.removeClass('born'); seat() }, 900)
                    continue
                }
                // back from the ghosts: in its own place, lit as if new
                if (back.has(g.id)) { node.addClass('born'); setTimeout(() => { node.removeClass('born'); seat() }, 900) }
                if (node.data('wd') !== r.w || node.data('ht') !== r.h) node.data({ wd: r.w, ht: r.h })
                const q = node.position()
                if (Math.abs(q.x - p.x) > 0.5 || Math.abs(q.y - p.y) > 0.5) {
                    // kept its home, only resized: step there at once, so its top-left (and its card) never moves; a real move slides
                    const h = was.get(g.id)
                    if (h && Math.abs(h.x - p.x) < 0.5 && Math.abs(h.y - p.y) < 0.5) node.position(p)
                    else { node.animate({ position: p }, { duration: SLIDE, easing: 'ease-in-out' }); moved = true }
                }
            }
            for (const id of [...last_n.keys()]) if (!alive.has(id)) { last_n.delete(id); delta_at.delete(id) }
        })
        // the shape, for the other side of the wall: each kind as its biggest group's rect
        const shape = new Map<string, Shape[number]>()
        for (const { g } of order) {
            const r = at.get(g.id)!, had = shape.get(g.kind)
            if (!had || had.w * had.h < r.w * r.h) shape.set(g.kind, { kind: g.kind, ...r })
        }
        saw([...shape.keys()])
        patch_shape(name, [...shape.values()])
        // keep it in view — re-fit only when it ran past the edge or shrank to a corner (a fit moves everything)
        view()
        seat()
        return moved ? SLIDE : 0
    }

    // keep every card on its body, in screen space, scaled with the zoom — coalesced to one animation frame.  A card with no body yet sits
    //  off-screen, drawn so the next frame can measure it
    let seat_pending = 0
    function seat() {
        if (seat_pending || !cy) return
        seat_pending = requestAnimationFrame(() => {
            seat_pending = 0
            if (!cy) return
            if (look === 'cells') return foam_seat()
            if (look === 'stack') return stack_seat()
            if (look === 'tiles') return tile_seat()
            publish()
            const z = cy.zoom(), now = performance.now()
            // the cards: every body standing, a ghost's its last; a group not yet framed sits off-screen to be measured
            const fresh = untrack(() => tree).filter((g) => !standing.some((e) => e.key === g.id)).map((g) => ({ key: g.id, item: g, ghost: false, age: 0 }))
            seats = [...standing, ...fresh].map((e) => {
                // pinned to its body's TOP-LEFT (inside the pad), not centred on it: a card one digit wider grows to the right, its left edge
                //  and every row in it stay put — centred, it jumped half the growth leftward each time a number lengthened
                const node = cy.getElementById('body:' + e.key), c = node.length ? node.renderedPosition() : null
                const p = c ? { x: c.x - (node.data('wd') / 2 - PAD) * z, y: c.y - (node.data('ht') / 2 - PAD) * z } : { x: -9999, y: -9999 }
                const d = delta_at.get(e.key)
                return { id: e.key, g: e.item, ghost: e.ghost, age: e.age, x: p.x, y: p.y, z, born: !node.length || node.hasClass('born'), delta: d && now - d.t < 1600 ? d.d : 0 }
            })
        })
    }

    // ── CELLS: the foam ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────
    const foam = new Foam()
    let foam_items: { id: string, area: number }[] = []
    let foam_run = 0, foam_ticks = 0
    // the cards' scale in cells|stack: ZOOMED UP to fill the pane (owner 2026-11-26: "keep is zoomed right up on the pane (also bufferdly
    //  to avoid jittering constantly)") — a new zoom is taken only when it is BUFFER bigger, or when the cards would spill (at once when
    //   `hard`, else past SPILL), and then with HEADROOM, so the next few rows a card grows don't step it again
    const Z_LO = 0.4, Z_HI = 2.2, BUFFER = 1.15, SPILL = 0.9, HEADROOM = 0.94
    const buffered = (cur: number, want: number, hard = false) => {
        want = Math.max(Z_LO, Math.min(Z_HI, want))
        const take = want < cur * (hard ? 1 : SPILL) || want > cur * BUFFER
        return take ? Math.max(Z_LO, Math.round(want * HEADROOM * 50) / 50) : cur
    }
    let foam_z = 1
    // STRETCH: the foam is cut in a space squashed by the cards' typical aspect (wide cards, wide cells — unsquashed, a wide short pane cut
    //  into tall strips and every card spilled out of its cell); quantized so it seldom changes
    let ax = 1
    // where each card was last seated — it moves only when its cell's middle moved more than SETTLE px (then slides there)
    const SETTLE = 36
    //  and it is ANCHORED TOP-LEFT there (as in the boxes): centred on its cell's middle, a card growing a row shifted up by half of it
    const sat = new Map<string, { cx: number, cy: number, x: number, y: number, z: number }>()
    function foam_frame(groups: any[]): number {
        const now = performance.now()
        standing = bodies.see(groups, (g) => g.id, now)
        const W = stage.clientWidth, Ht = stage.clientHeight
        if (!W || !Ht) return 0
        let fill = 0, aw = 0, aa = 0
        for (const e of standing) { const b = boxes.get(e.key); if (b && !e.ghost) { aw += (b.w / b.h) * b.w * b.h; aa += b.w * b.h } }
        const want = Math.round(Math.max(1, Math.min(3, aa ? aw / aa : 1)) * 4) / 4
        if (Math.abs(want - ax) >= 0.25) ax = want
        foam.size(W / ax, Ht)
        foam_items = standing.map((e) => {
            const c = cards.get(e.key), b = e.ghost ? boxes.get(e.key) : sticky(e.key, (c?.offsetWidth ?? 120) + 2 * PAD, (c?.offsetHeight ?? 30) + 2 * PAD, now, 2 * SHRINK_MS)
            const a = (b?.w ?? 120) * (b?.h ?? 40)
            if (!e.ghost) fill += a
            // a ghost's room is halved once, when it goes, and closes when its time is up — two re-fits.  (It used to shrink as it faded,
            //  and every 15% step of that re-fitted the whole foam: filmed at 40ms, a cell somewhere slid every second or two)
            // rounded to ~15% steps, so a card breathing a row doesn't re-target the foam
            const q = (v: number) => Math.round(Math.pow(1.15, Math.round(Math.log(Math.max(1, v)) / Math.log(1.15))))
            return { id: e.key, area: q(e.ghost ? a * 0.5 : a) }
        })
        const key = ax + '|' + W + 'x' + Ht + '|' + foam_items.map((i) => i.id + ':' + i.area).join(';')
        // the cards cover ~60% of the pane — the rest is the cells' margins, and room for a cell's odd shape
        foam_z = buffered(foam_z, Math.sqrt((0.6 * W * Ht) / Math.max(1, fill)))
        for (const { item: g } of standing) {
            const rows = g.rows.length, was_n = last_n.get(g.id)
            if (was_n !== undefined && was_n !== rows) delta_at.set(g.id, { d: rows - was_n, t: now })
            last_n.set(g.id, rows)
        }
        // relax only when what it's fitted to changed — between changes the foam is still
        if (key !== foam_key) { foam_key = key; foam_go() } else foam_seat()
        return 0
    }
    let foam_key = ''
    // relax a few steps a frame until it settles (moved < .3px), then stop — still is the resting state
    function foam_go() {
        foam_ticks = 0
        if (foam_run) return
        const tickf = () => {
            foam_run = 0
            if (look !== 'cells' || !cy) return
            const { moved } = foam.relax(foam_items, 3, 3)
            foam_seat()
            if (moved > 0.6 && ++foam_ticks < 300) foam_run = requestAnimationFrame(tickf)
        }
        foam_run = requestAnimationFrame(tickf)
    }
    function foam_seat() {
        const now = performance.now(), z = foam_z
        const fresh = untrack(() => tree).filter((g) => !standing.some((e) => e.key === g.id)).map((g) => ({ key: g.id, item: g, ghost: false, age: 0 }))
        const ghost_of = new Map(standing.map((e) => [e.key, e]))
        cells = [...foam.polys].map(([id, p]) => {
            const e = ghost_of.get(id), h = kind_hue(e?.item?.kind ?? id)
            return { id, d: 'M' + p.map((q) => (q.x * ax).toFixed(1) + ',' + q.y.toFixed(1)).join('L') + 'Z', bd: `hsl(${h},55%,55%)`, bg: `hsl(${h},34%,13%)`, ghost: !!e?.ghost }
        })
        // a card sits in its cell: its box centred on the cell's centroid, the card at the box's top-left (it grows right and down)
        const W = stage.clientWidth, Ht = stage.clientHeight
        seats = [...standing, ...fresh].map((e) => {
            const p = foam.polys.get(e.key), b = boxes.get(e.key)
            const c0 = p ? poly_centroid(p) : null
            const c = c0 ? { x: c0.x * ax, y: c0.y } : null
            let tl: { x: number, y: number } | null = null
            if (c && b) {
                const was = sat.get(e.key)
                if (was && was.z === z && Math.hypot(was.cx - c.x, was.cy - c.y) < SETTLE) tl = was
                else { tl = { x: c.x - (b.w / 2) * z, y: c.y - (b.h / 2) * z }; sat.set(e.key, { cx: c.x, cy: c.y, ...tl, z }) }
            } else sat.delete(e.key)
            // THE CELL SHAPES ITS INNARD: the card is as wide as its cell is across its middle (so its rows wrap to the cell, not past it) —
            //  the first step of the cell's shape reaching inside; the owner's aim is the structure going on down, %House/Got as cells in a
            //   cell.  Quantized to 24px, so a cell breathing doesn't re-wrap the card
            const mw = p && c0 ? Math.max(140, Math.min(560, Math.round((chord(p, c0.y) * ax / z - 2 * PAD - 8) / 24) * 24)) : undefined
            // kept inside the pane
            const at = tl && b ? { x: Math.max(4, Math.min(W - b.w * z - 4, tl.x)) + PAD * z, y: Math.max(4, Math.min(Ht - b.h * z - 4, tl.y)) + PAD * z } : { x: -9999, y: -9999 }
            const d = delta_at.get(e.key)
            return { id: e.key, g: e.item, ghost: e.ghost, age: e.age, x: at.x, y: at.y, z, born: !c, delta: d && now - d.t < 1600 ? d.d : 0, mw }
        })
        // the shape across the wall, and the jacks for the cables: each kind's biggest cell — as the box its area would make about its
        //  middle, in its bounding box's proportions (the bounding boxes of neighbouring cells overlap, so their jacks lay over each other)
        file_shape(standing.filter((e) => foam.polys.get(e.key)).map((e) => {
            const p = foam.polys.get(e.key)!, xs = p.map((q) => q.x * ax), ys = p.map((q) => q.y), m = poly_centroid(p)
            const bw = Math.max(...xs) - Math.min(...xs), bh = Math.max(...ys) - Math.min(...ys)
            const k = Math.sqrt(Math.min(1, (Math.abs(poly_area(p)) * ax) / Math.max(1, bw * bh)))
            return { kind: e.item.kind, x: m.x * ax - (bw * k) / 2, y: m.y - (bh * k) / 2, w: bw * k, h: bh * k }
        }))
    }
    // how wide a polygon is along the line y
    function chord(p: { x: number, y: number }[], y: number) {
        let lo = Infinity, hi = -Infinity
        for (let i = 0; i < p.length; i++) {
            const a = p[i], b = p[(i + 1) % p.length]
            if ((a.y - y) * (b.y - y) > 0 || a.y === b.y) continue
            const x = a.x + ((y - a.y) / (b.y - a.y)) * (b.x - a.x)
            lo = Math.min(lo, x); hi = Math.max(hi, x)
        }
        return hi > lo ? hi - lo : 0
    }
    // file the look's shape (pane-space rects, top-left + size) for the code side's rack, and their middles as the cables' jacks
    //  — a GHOST's too, while it is drawn: its jack mirrors where its fading card is, not where its kind last stood in some older
    //   arrangement (filmed 2026-11-26: Rain's jack sat opposite its ghost card, then jumped when Rain came back)
    // KINDS ONLY FOUND INSIDE: %Letter is never a body here — it lives in Office, Postie, DeadLetters (owner 2026-11-26: "there's a %Letter
    //  in the datatypes that doesn't appear in the datagraph").  Its jack stays SEPARATE (it moves between all three — "I guess it was right
    //   making it separate"), with relations to where it can appear: what's seen is told to the observer (cytoss_patch patch_saw: kinds
    //    shown, and which turned up inside which), and the code side draws "found inside" from those facts.  Here, each such kind's biggest
    //     showing inside a card (MushLevel's .grp[data-kind], pane-space, last drawn) is where its CABLE lands — into the card
    function nested_rects(top: Set<string>) {
        const S = stage.getBoundingClientRect(), out: { kind: string, x: number, y: number, w: number, h: number }[] = []
        for (const c of cards.values()) for (const g of c.querySelectorAll<HTMLElement>('.grp[data-kind]')) {
            const kind = g.dataset.kind!
            if (top.has(kind) || g.classList.contains('ghost')) continue
            const r = g.getBoundingClientRect()
            if (r.width && r.left > -5000) out.push({ kind, x: r.left - S.left, y: r.top - S.top, w: r.width, h: r.height })
        }
        return out.sort((a, b) => b.w * b.h - a.w * a.h)
    }
    // tell the observer what this frame shows: the bodies' kinds, and each kind drawn inside another (nearest holding group)
    function saw(top: string[]) {
        const inside: [string, string][] = []
        for (const c of cards.values()) for (const g of c.querySelectorAll<HTMLElement>('.grp[data-kind]')) {
            const holder = g.parentElement?.closest<HTMLElement>('.grp[data-kind]')
            if (holder && !g.classList.contains('ghost')) inside.push([g.dataset.kind!, holder.dataset.kind!])
        }
        patch_saw(name, top, inside)
    }
    function file_shape(rects: { kind: string, x: number, y: number, w: number, h: number }[]) {
        // the observer is a ghost now (LandPage.g THE OBSERVER feeds patch_saw from the data itself); this pane only tells it when the
        //  ghost isn't watching this world (no A:Land — a data pane somewhere else)
        if (!H?.o?.({ A: 'Land' })[0]?.o?.({ A: 'Kinds_' + name })[0]) saw(rects.map((r) => r.kind))
        const W = stage.clientWidth, Ht = stage.clientHeight, shape = new Map<string, Shape[number]>()
        for (const r of rects) {
            const had = shape.get(r.kind)
            if (!had || had.w * had.h < r.w * r.h) shape.set(r.kind, { kind: r.kind, x: r.x + r.w / 2 - W / 2, y: r.y + r.h / 2 - Ht / 2, w: r.w, h: r.h })
        }
        patch_shape(name, [...shape.values()])
        if (name) {
            const R = stage.getBoundingClientRect()
            const jacks = [...rects, ...nested_rects(new Set(rects.map((r) => r.kind)))]
            patch_put(name, 'data', jacks.map((r) => ({ kind: r.kind, x: R.left + r.x + r.w / 2, y: R.top + r.y + r.h / 2 })), R)
        }
    }

    // ── STACK: the growing packer ────────────────────────────────────────────────────────────────────────────────────────────────────
    let stack_at = new Map<string, { x: number, y: number }>(), stack_wh = { w: 0, h: 0 }, stack_key = '', stack_z = 1, stack_aspect = 1.7, stack_o = { x: 0, y: 0, z: 0, W: 0, H: 0 }
    const STACK_ASPECTS = [0.6, 0.8, 1, 1.3, 1.7, 2.2, 2.8, 3.6, 4.6, 6], SWITCH = 1.1, STACK_GAP = 7  // ≈ 0.5em of the cards' 13px
    function stack_frame(groups: any[]): number {
        const now = performance.now()
        standing = bodies.see(groups, (g) => g.id, now)
        // a ghost keeps its box (its place) until its time is up
        const items = standing.map((e) => {
            const c = cards.get(e.key), b = e.ghost ? boxes.get(e.key) : sticky(e.key, (c?.offsetWidth ?? 120) + 2 * PAD, (c?.offsetHeight ?? 30) + 2 * PAD, now, STICK_MS)
            // the CARD's own size (its box less the potato's padding), up to 8px — the stack's margins are its GAP alone (owner 2026-11-26:
            //  "use the margins around the cells in stack mode a bit more... perhaps just 0.5em gaps between them")
            return { id: e.key, w: Math.ceil(((b?.w ?? 120) - 2 * PAD) / 8) * 8, h: Math.ceil(((b?.h ?? 40) - 2 * PAD) / 8) * 8 }
        })
        const W = stage.clientWidth, Ht = stage.clientHeight
        const key = W + 'x' + Ht + '|' + items.map((i) => i.id + ':' + i.w + 'x' + i.h).join(';')
        if (key !== stack_key) {
            stack_key = key
            // THE ARRANGEMENT THAT ZOOMS BIGGEST: a few bin shapes tried, the one whose pack fills the pane most wins — but the standing one
            //  holds unless another beats it by SWITCH (owner 2026-11-26: "it breaks into three stack a bit prematurely can we buffer that")
            //  The standing one is the LAST ARRANGEMENT KEPT (keep_pack: everyone where they were, a newcomer in the best free corner) while
            //   nothing collides — so a card growing a row moves nobody
            const fit = (r: { w: number, h: number }) => Math.min((W - 16) / Math.max(1, r.w), (Ht - 16) / Math.max(1, r.h))
            const kept = stack_at.size ? keep_pack(stack_at, items, (w, h) => fit({ w, h }), STACK_GAP) : null
            let best = { aspect: stack_aspect, r: kept ?? grow_pack(items, stack_aspect, STACK_GAP) }, mine = fit(best.r), top = mine
            for (const aspect of STACK_ASPECTS) {
                if (aspect === stack_aspect && !kept) continue
                const r = grow_pack(items, aspect, STACK_GAP), f = fit(r)
                if (f > top) { top = f; if (f > mine * SWITCH) best = { aspect, r } }
            }
            stack_aspect = best.aspect
            stack_at = best.r.at; stack_wh = { w: best.r.w, h: best.r.h }
            stack_z = buffered(stack_z, fit(best.r), true)
        }
        for (const { item: g } of standing) {
            const rows = g.rows.length, was_n = last_n.get(g.id)
            if (was_n !== undefined && was_n !== rows) delta_at.set(g.id, { d: rows - was_n, t: now })
            last_n.set(g.id, rows)
        }
        stack_seat()
        return 0
    }
    function stack_seat() {
        const now = performance.now(), z = stack_z, W = stage.clientWidth, Ht = stage.clientHeight
        // the bin centred in the pane — and held there: a bin a card wider doesn't re-centre everyone; only a new zoom, a pane resize,
        //  a bin running off the pane, or one sitting well off-centre does
        const cx = Math.max(8, (W - stack_wh.w * z) / 2), cy_ = Math.max(8, (Ht - stack_wh.h * z) / 2), o = stack_o
        const off = o.z !== z || o.W !== W || o.H !== Ht || o.x + stack_wh.w * z > W - 4 || o.y + stack_wh.h * z > Ht - 4
            || Math.abs(o.x - cx) > W * 0.12 || Math.abs(o.y - cy_) > Ht * 0.12
        if (off) stack_o = { x: cx, y: cy_, z, W, H: Ht }
        const ox = stack_o.x, oy = stack_o.y
        const fresh = untrack(() => tree).filter((g) => !standing.some((e) => e.key === g.id)).map((g) => ({ key: g.id, item: g, ghost: false, age: 0 }))
        cells = []
        // a WIDE pane, wide cards: a tall card (House's open rows) wraps wider and comes out shorter — the stack's height is what holds the
        //  zoom down when the pane is a letterbox (2-up column).  Of the pane's shape only, never of the zoom (no feedback), in 48px steps
        const mw = Math.max(380, Math.min(760, Math.round((380 * Math.sqrt(Math.max(1, W / Math.max(1, Ht) / 1.5))) / 48) * 48))
        seats = [...standing, ...fresh].map((e) => {
            const a = stack_at.get(e.key), d = delta_at.get(e.key)
            const at = a ? { x: ox + a.x * z, y: oy + a.y * z } : { x: -9999, y: -9999 }
            return { id: e.key, g: e.item, ghost: e.ghost, age: e.age, x: at.x, y: at.y, z, born: !a, delta: d && now - d.t < 1600 ? d.d : 0, mw: mw > 380 ? mw : undefined }
        })
        file_shape(standing.filter((e) => stack_at.get(e.key)).map((e) => {
            const a = stack_at.get(e.key)!, b = boxes.get(e.key)
            return { kind: e.item.kind, x: ox + a.x * z, y: oy + a.y * z, w: ((b?.w ?? 120) - 2 * PAD) * z, h: ((b?.h ?? 40) - 2 * PAD) * z }
        }))
    }
    // ── TILES: the ordered treemap ───────────────────────────────────────────────────────────────────────────────────────────────────
    const tile_used = new Map<string, number>(), TILE_TAKE = 1.5, TILE_REST = 3000
    let tile_cut_at = 0
    let tile_gz = 1, tile_key = '', tile_starts: string[] = [], tile_rects = new Map<string, Tile>()
    const tile_z = new Map<string, { z: number, shrunk: number, roomy: number }>()
    const TILE_GAP = 4, TILE_ASPECT = 2.2, GROW_AFTER = 6000
    function tile_frame(groups: any[]): number {
        const now = performance.now()
        standing = bodies.see(groups, (g) => g.id, now)
        const W = stage.clientWidth, Ht = stage.clientHeight
        if (!W || !Ht) return 0
        // a tile's share: its card's area (held STICK_MS, ~15% steps); a ghost's halved, closing when its time is up
        const q = (v: number) => Math.round(Math.pow(1.15, Math.round(Math.log(Math.max(1, v)) / Math.log(1.15))))
        const items = standing.map((e) => {
            // its WORDS' area — the sum of its rows' own (inline) boxes, not the card's: the card is as wide as its tile, so its box would
            //  say "the tile I was given" and a big tile kept itself big (Office, two words in a third of the pane)
            const c = cards.get(e.key), wa = c ? words_area(c) : 0
            const b = e.ghost ? boxes.get(e.key) : sticky(e.key, Math.sqrt(wa * 3) || 120, wa ? Math.sqrt(wa / 3) : 40, now, 2 * SHRINK_MS)
            const a = q(e.ghost ? (b?.w ?? 120) * (b?.h ?? 40) * 0.5 : (b?.w ?? 120) * (b?.h ?? 40))
            // a share is re-taken only when it is TILE_TAKE off the one the tiles were cut with: in a treemap every share moves every
            //  tile after it, and a card's words breathe ±15% as numbers tick (filmed: a tile slid every half-second)
            //  And the share is the area to the 3/4 — an Office holding 2 letters or 30 swings 5× in words, ~3× in room (and the small cards
            //   get a little more than their words, which is what keeps them legible)
            const used = tile_used.get(e.key)
            if (!used || a > used * TILE_TAKE || a < used / TILE_TAKE) tile_used.set(e.key, a)
            return { id: e.key, a: Math.round(Math.pow(tile_used.get(e.key)!, 0.75)), raw: tile_used.get(e.key)! }
        })
        for (const id of tile_used.keys()) if (!standing.some((e) => e.key === id)) tile_used.delete(id)
        const key = W + 'x' + Ht + '|' + items.map((i) => i.id + ':' + i.a).join(';')
        // a re-cut for sizes only waits TILE_REST since the last — arrivals and departures are taken at once
        const same_set = tile_rects.size === items.length && items.every((i) => tile_rects.has(i.id))
        if (key !== tile_key && (!same_set || now - tile_cut_at > TILE_REST)) {
            tile_key = key; tile_cut_at = now
            // ONE scale for every tile (the tiles share the pane as the words share their area, so one zoom fits them all): words ≈ 65% of
            //  their tile, buffered as the stack's.  A card that would still spill scales itself down (tile_seat), never up past this
            const S = items.reduce((t, i) => t + i.raw, 0)
            tile_gz = buffered(tile_gz, Math.sqrt((0.65 * (W - 2 * TILE_GAP) * (Ht - 2 * TILE_GAP)) / Math.max(1, S)))
            const r = strip_tiles(items, W - 2 * TILE_GAP, Ht - 2 * TILE_GAP, TILE_ASPECT, tile_starts)
            tile_starts = r.starts; tile_rects = r.rects
        }
        for (const { item: g } of standing) {
            const rows = g.rows.length, was_n = last_n.get(g.id)
            if (was_n !== undefined && was_n !== rows) delta_at.set(g.id, { d: rows - was_n, t: now })
            last_n.set(g.id, rows)
        }
        tile_seat()
        return 0
    }
    function words_area(c: HTMLElement) {
        let a = 0
        for (const r of c.querySelectorAll<HTMLElement>('.row')) a += (r.offsetWidth + 16) * (r.offsetHeight + 6)
        return a
    }
    function tile_seat() {
        const now = performance.now(), G = TILE_GAP
        const fresh = untrack(() => tree).filter((g) => !standing.some((e) => e.key === g.id)).map((g) => ({ key: g.id, item: g, ghost: false, age: 0 }))
        const ghost_of = new Map(standing.map((e) => [e.key, e]))
        cells = [...tile_rects].map(([id, r]) => {
            const e = ghost_of.get(id), h = kind_hue(e?.item?.kind ?? id)
            const x1 = r.x + G + 1, y1 = r.y + G + 1, x2 = r.x + r.w + G - 1, y2 = r.y + r.h + G - 1
            return { id, d: `M${x1.toFixed(1)},${y1.toFixed(1)}H${x2.toFixed(1)}V${y2.toFixed(1)}H${x1.toFixed(1)}Z`, bd: `hsl(${h},55%,55%)`, bg: `hsl(${h},34%,13%)`, ghost: !!e?.ghost }
        })
        seats = [...standing, ...fresh].map((e) => {
            const r = tile_rects.get(e.key), c = cards.get(e.key), d = delta_at.get(e.key)
            if (!r) return { id: e.key, g: e.item, ghost: e.ghost, age: e.age, x: -9999, y: -9999, z: 1, born: true, delta: 0 }
            // the card fills its tile: as wide as the tile, scaled so its height fits — a card too tall steps down at once, one with a
            //  quarter of its tile spare steps up 10% (a band, so it settles rather than hunts); never narrower than 140px of words
            const iw = r.w - 4 * G, ih = r.h - 4 * G
            //   …and it steps up only after a few roomy frames running and never within GROW_AFTER of stepping down (a step up narrows its
            //    words, they wrap taller, and an eager step up hunted: filmed, 197 scales in 15s)
            const t = tile_z.get(e.key) ?? { z: tile_gz, shrunk: 0, roomy: 0 }
            let z = Math.min(t.z, tile_gz)
            const h = c?.offsetHeight ?? 0
            if (h) {
                if (h * z > ih) { z = Math.max(Z_LO, (ih / h) * 0.97); t.shrunk = now; t.roomy = 0 }
                else if (z < tile_gz && h * z * 1.15 < 0.8 * ih && now - t.shrunk > GROW_AFTER) { if (++t.roomy >= 3) { z = Math.min(tile_gz, z * 1.15); t.roomy = 0 } }
                else t.roomy = 0
            }
            z = Math.round(Math.min(z, iw / 140) * 100) / 100
            t.z = z
            tile_z.set(e.key, t)
            const fw = Math.floor(iw / z)
            return { id: e.key, g: e.item, ghost: e.ghost, age: e.age, x: r.x + 3 * G, y: r.y + 3 * G, z, born: false, delta: d && now - d.t < 1600 ? d.d : 0, fw }
        })
        file_shape(standing.filter((e) => tile_rects.get(e.key)).map((e) => {
            const r = tile_rects.get(e.key)!
            return { kind: e.item.kind, x: r.x + G, y: r.y + G, w: r.w, h: r.h }
        }))
    }
    // drag a cell by its margin: its seed follows the pointer, and the foam relaxes round it when let go
    function cell_drag(ev: PointerEvent, id: string) {
        const s = foam.seeds.get(id)
        if (!s) return
        const R = stage.getBoundingClientRect()
        ;(ev.target as Element).setPointerCapture?.(ev.pointerId)
        const move = (m: PointerEvent) => { s.x = (m.clientX - R.left) / ax; s.y = m.clientY - R.top; foam.relax(foam_items, 1, 3); foam_seat() }
        const up = () => { removeEventListener('pointermove', move); removeEventListener('pointerup', up); foam_go() }
        addEventListener('pointermove', move); addEventListener('pointerup', up)
    }

    // the first /*: a top row that holds something opens the first time it's seen — after that it's the viewer's (a shut is kept)
    const opened_once = new Set<string>()
    function first_open(groups: any[]) {
        for (const g of groups) for (const r of g.rows) {
            if (!r.kids || opened_once.has(r.at)) continue
            opened_once.add(r.at)
            if (!r.open) screen.arrive(VIEW, { open: r.at })
        }
    }

    // a new tree: let its cards draw, then offer the frame — politely, unless a click asked
    $effect(() => {
        const groups = tree
        if (!ready) return
        untrack(() => {
            first_open(groups)
            seat()
            tick().then(() => requestAnimationFrame(() => requestAnimationFrame(() => {
                const how = hurry ? 'hurry' : 'polite'
                hurry = false
                turns?.offer(() => frame(groups), how)
            })))
        })
    })

    // say where this side's jacks are on the screen — each seat, so on pan|zoom too
    function publish() {
        if (!cy || !el || !name) return
        const r = el.getBoundingClientRect()
        const bodies_at = cy.nodes('.body').not('.ghost').map((j: any) => { const p = j.renderedPosition(); return { kind: j.data('kind'), x: r.left + p.x, y: r.top + p.y } })
        const S = stage.getBoundingClientRect()
        const inside = nested_rects(new Set(bodies_at.map((j: any) => j.kind))).map((q) => ({ kind: q.kind, x: S.left + q.x + q.w / 2, y: S.top + q.y + q.h / 2 }))
        patch_put(name, 'data', [...bodies_at, ...inside], r)
    }
    let trailer: Trail | null = null
    onMount(() => {
        let dead = false, iv: any = 0
        ;(async () => {
            const cytoscape = await load_cytoscape()
            if (dead) return
            cy = cytoscape({
                container: el, minZoom: 0.2, maxZoom: 2, autounselectify: true, layout: { name: 'preset' },
                style: [
                    { selector: 'node.body', style: { 'shape': 'round-rectangle', 'corner-radius': 8, 'width': 'data(wd)', 'height': 'data(ht)',
                        'background-color': '#1c1218', 'background-opacity': 0.7, 'border-width': 1.5, 'border-color': 'data(bd)' } },
                    { selector: 'node.born', style: { 'border-width': 4, 'border-color': '#ffffff' } },
                    // a ghost: where a body was — dashed and faint under its last card, holding the place for a returner
                    { selector: 'node.ghost', style: { 'background-opacity': 0.12, 'border-style': 'dashed', 'border-width': 1, 'border-opacity': 0.5 } },
                ],
            })
            turns = new Turns(() => cy?.elements().stop(true, true))
            cy.on('viewport', seat)
            el.addEventListener('wheel', () => { held = true }, { passive: true })
            cy.on('tapstart', (ev: any) => { if (ev.target === cy) held = true })
            cy.on('position', 'node', seat)
            // a body dragged: a frame where it was dropped (it keeps that home while it fits), so the shape — and the code side's rack — follow
            cy.on('dragfree', 'node.body', () => turns?.offer(() => frame(untrack(() => tree)), 'hurry'))
            ready = true
            refresh()
            iv = setInterval(refresh, every)
        })()
        const ro = new ResizeObserver(() => { if (cy) { cy.resize(); zoomed_for = 0; turns?.offer(() => frame(untrack(() => tree)), 'hurry'); seat() } })
        ro.observe(el)
        return () => { dead = true; clearInterval(iv); ro.disconnect(); turns?.stop(); cancelAnimationFrame(seat_pending); cancelAnimationFrame(foam_run); patch_drop(name, 'data'); cy?.destroy(); cy = null }
    })
    $effect(() => {
        if (!ready || !hist || !stage) return
        trailer ??= new Trail(hist, stage, () => el.querySelectorAll('canvas') as any)
        if (trail === 'off') { trailer.clear(); return }
        const iv = setInterval(() => trailer?.tick(trail), 80)
        return () => clearInterval(iv)
    })
    let rows_n = $derived(tree.reduce((a, g) => a + g.rows.length, 0))
    let by_id = $derived(new Map(tree.map((g) => [g.id, g])))
</script>

<div class="cw" data-pane={n}>
    <div class="cbar">
        {#if n}<b>{n}</b> <span class="what">≈ the {name} data</span>{/if}
        {#if !stood}<small class="dim">no {name} world stands — :pane play {name}</small>{/if}
        <small title="top rows · groups (one body each, Stuffmush's grouping)">{rows_n} rows · {tree.length} groups</small>
        <small class="dim">/* opens a row</small>
        <button type="button" title="≈ the trail — the world's past, pulled away behind it: {TRAILS.join(' · ')} (now {trail}) — looks only, keeps nothing"
            onclick={() => trail = TRAILS[(TRAILS.indexOf(trail) + 1) % TRAILS.length]}>≈ {trail}</button>
        <button type="button" title="the look: boxes (a potato on a graph) · cells (the pane cut into a cell per body, each its card's share) · stack (biggest first, the rest stacked beside it) — the same bodies and cards every way (now {look})"
            onclick={() => look = LOOKS[(LOOKS.indexOf(look) + 1) % LOOKS.length]}>{LOOK_SAY[look]}</button>
        <button type="button" title="back to the readable view (cards at their own size) — your own zoom|pan holds until you press this" onclick={() => { held = false; zoomed_for = 0; view_mid = null; foam_z = 1; stack_z = 1; stack_key = ''; tile_key = ''; tile_z.clear(); tile_gz = 1; if (cy) { if (look !== 'boxes') turns?.offer(() => frame(tree), 'hurry'); else view() } }}>⤢</button>
        {#if onclose}<button type="button" title="close the data graph" onclick={onclose}>×</button>{/if}
    </div>
    <div class="stage" bind:this={stage}>
        <canvas class="trail" bind:this={hist}></canvas>
        <div class="cy" class:away={look !== 'boxes'} bind:this={el}></div>
        {#if cells.length}
            <svg class="cells">
                {#each cells as c (c.id)}<path role="presentation" onpointerdown={(ev) => cell_drag(ev, c.id)} d={c.d} fill={c.bg} fill-opacity={c.ghost ? 0.15 : 0.75} stroke={c.bd} stroke-width={c.ghost ? 1 : 1.6} stroke-dasharray={c.ghost ? '5 4' : null} stroke-linejoin="round" />{/each}
            </svg>
        {/if}
        <div class="cards">
            {#each seats as s (s.id)}
                {@const g = s.ghost ? s.g : (by_id.get(s.id) ?? s.g)}
                {#if g}
                    <div class="card" class:slides={look !== 'boxes'} class:born={s.born && !s.ghost} class:ghost={s.ghost} use:card={s.id} style="transform: translate({s.x}px, {s.y}px) scale({s.z}){s.mw ? ';max-width:' + s.mw + 'px' : ''}{s.fw ? ';width:' + s.fw + 'px;max-width:none' : ''}{s.ghost ? ';opacity:' + ghost_opacity(s.age) : ''}">
                        <MushLevel groups={[g]} {arrive} {H} tiled={look === 'tiles'} />
                        {#if s.delta}<span class="delta" class:less={s.delta < 0}>{s.delta > 0 ? '✚' : '✕'}{Math.abs(s.delta)}</span>{/if}
                    </div>
                {/if}
            {/each}
        </div>
    </div>
</div>

<style>
    .cw { display: flex; flex-direction: column; min-width: 0; min-height: 300px; height: 100%; background: #110b10; border: 1px solid #5a2a4a; border-radius: 6px; overflow: hidden }
    .what { color: #ffc0e8 }
    .cbar b { color: #ffe0f2 }
    .cbar { display: flex; gap: 10px; align-items: baseline; padding: 2px 8px; font: 11px ui-monospace, monospace; color: #e8d3e0; border-bottom: 1px solid #2a1a24 }
    .cbar button { background: none; border: none; color: inherit; cursor: pointer; font: inherit; padding: 0 2px }
    .cbar button:first-of-type { margin-left: auto }
    .dim { opacity: .55 }
    .stage { position: relative; flex: 1 1 auto; min-height: 240px; overflow: hidden }
    .cy, .trail, .cards, .cells { position: absolute; inset: 0; width: 100%; height: 100% }
    .trail, .cards, .cells { pointer-events: none }
    .cells path { pointer-events: auto; cursor: grab }
    .cy.away { visibility: hidden }
    .card.slides { transition: transform .45s ease-in-out }
    .card { position: absolute; left: 0; top: 0; transform-origin: 0 0; width: max-content; max-width: 380px; pointer-events: auto;
        font: 13px/1.45 ui-monospace, monospace; color: #f4ecf2 }
    .card.born { animation: sprout .9s ease-out }
    .card.ghost { pointer-events: none; transition: opacity .7s linear; filter: grayscale(.6) }
    @keyframes sprout { from { opacity: 0; filter: brightness(2.2) } to { opacity: 1; filter: none } }
    .delta { position: absolute; top: -1.3em; right: 0; font-size: 12px; color: #9fe6a8 }
    .delta.less { color: #f0a0a0 }
</style>

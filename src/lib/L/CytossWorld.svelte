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
    import MushLevel from "$lib/O/ui/MushLevel.svelte"
    import { Slots, pack, type Rect } from "./cytoss_world"
    import { Turns } from "./cytoss_frames"
    import { Trail, TRAILS, type TrailMode } from "./cytoss_trail"
    import { patch_put, patch_drop, patch_shape, kind_hue, type Shape } from "./cytoss_patch"
    let { H = null, n = '', name = '', world, every = 300, onclose }: { H?: any, n?: string, name?: string, world: () => any, every?: number, onclose?: () => void } = $props()
    let el: HTMLDivElement
    let hist: HTMLCanvasElement
    let stage: HTMLDivElement
    let cy: any = null
    let ready = $state(false)
    // off until asked: the trail costs a full-pane redraw ~12×/s (owner 2026-11-25: "turn off the glow effect and I can see it at a decent fps")
    let trail: TrailMode = $state('off')
    let stood = $state(true)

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
    }

    // 3. the GLASS
    type Seat = { id: string, x: number, y: number, z: number, born: boolean, delta: number }
    let seats: Seat[] = $state([])
    const cards = new Map<string, HTMLDivElement>()
    const slots = new Slots()
    const last_n = new Map<string, number>()
    const delta_at = new Map<string, { d: number, t: number }>()
    let hurry = false
    let turns: Turns | null = null
    const GAP = 28, PAD = 10, SLIDE = 420, GHOST_MS = 30000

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
        const alive = new Set(groups.map((g) => g.id))
        const now = performance.now()
        // the ghosts: a body gone keeps its place a while; one past its time goes for good (and frees its slot)
        cy.nodes('.body').forEach((node: any) => {
            const id = node.id().slice(5)
            if (alive.has(id)) return
            if (!node.hasClass('ghost')) { node.addClass('ghost'); node.data('gone', now) }
            else if (now - node.data('gone') > GHOST_MS) node.remove()
        })
        const ghosts = cy.nodes('.body.ghost')
        slots.keep_only(new Set([...alive, ...ghosts.map((n: any) => n.id().slice(5))]))
        const order = groups.map((g) => ({ g, s: slots.take('bodies', g.id) })).sort((a, b) => a.s - b.s)
        const sized = order.map(({ g }) => {
            const c = cards.get(g.id)
            return { id: g.id, w: (c?.offsetWidth ?? 120) + 2 * PAD, h: (c?.offsetHeight ?? 30) + 2 * PAD }
        })
        const was = new Map<string, { x: number, y: number }>()
        cy.nodes('.body').forEach((n: any) => { if (alive.has(n.id().slice(5))) was.set(n.id().slice(5), n.position()) })
        const fixed: Rect[] = ghosts.map((n: any) => ({ ...n.position(), w: n.data('wd'), h: n.data('ht') }))
        const aspect = Math.max(0.6, Math.min(3, el.clientWidth / Math.max(1, el.clientHeight)))
        const at = pack(sized, was, fixed, GAP, aspect)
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
                    node = cy.add({ group: 'nodes', data: { id, kind: g.kind, lbl: g.kind, wd: r.w, ht: r.h }, position: p, classes: 'body born',
                        style: { 'border-color': `hsl(${kind_hue(g.kind)},55%,55%)` } })
                    setTimeout(() => { node.removeClass('born'); seat() }, 900)
                    continue
                }
                // back from the ghosts: in its own place, lit as if new
                if (node.hasClass('ghost')) { node.removeClass('ghost'); node.addClass('born'); setTimeout(() => { node.removeClass('born'); seat() }, 900) }
                if (node.data('wd') !== r.w || node.data('ht') !== r.h) node.data({ wd: r.w, ht: r.h })
                const q = node.position()
                if (Math.abs(q.x - p.x) > 0.5 || Math.abs(q.y - p.y) > 0.5) { node.animate({ position: p }, { duration: SLIDE, easing: 'ease-in-out' }); moved = true }
            }
            for (const id of [...last_n.keys()]) if (!alive.has(id)) { last_n.delete(id); delta_at.delete(id) }
        })
        // the shape, for the other side of the wall: each kind as its biggest group's rect
        const shape = new Map<string, Shape[number]>()
        for (const { g } of order) {
            const r = at.get(g.id)!, had = shape.get(g.kind)
            if (!had || had.w * had.h < r.w * r.h) shape.set(g.kind, { kind: g.kind, ...r })
        }
        patch_shape(name, [...shape.values()])
        // keep it in view — re-fit only when it ran past the edge or shrank to a corner (a fit moves everything)
        const bb = cy.elements().renderedBoundingBox(), W = el.clientWidth, Ht = el.clientHeight
        if (bb.x1 < 0 || bb.y1 < 0 || bb.x2 > W || bb.y2 > Ht || (bb.w < W * 0.4 && bb.h < Ht * 0.4)) cy.fit(undefined, 20)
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
            publish()
            const z = cy.zoom(), now = performance.now()
            seats = untrack(() => tree).map((g) => {
                const node = cy.getElementById('body:' + g.id), p = node.length ? node.renderedPosition() : { x: -9999, y: -9999 }
                const d = delta_at.get(g.id)
                return { id: g.id, x: p.x, y: p.y, z, born: !node.length || node.hasClass('born'), delta: d && now - d.t < 1600 ? d.d : 0 }
            })
        })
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
        patch_put(name, 'data', cy.nodes('.body').not('.ghost').map((j: any) => { const p = j.renderedPosition(); return { kind: j.data('kind'), x: r.left + p.x, y: r.top + p.y } }), r)
    }
    let trailer: Trail | null = null
    onMount(() => {
        let dead = false, iv: any = 0
        ;(async () => {
            const cytoscape = await load_cytoscape()
            if (dead) return
            cy = cytoscape({
                container: el, minZoom: 0.05, maxZoom: 3, autounselectify: true, layout: { name: 'preset' },
                style: [
                    { selector: 'node.body', style: { 'shape': 'round-rectangle', 'corner-radius': 8, 'width': 'data(wd)', 'height': 'data(ht)',
                        'background-color': '#1c1218', 'background-opacity': 0.7, 'border-width': 1.5 } },
                    { selector: 'node.born', style: { 'border-width': 4, 'border-color': '#ffffff' } },
                    // a ghost: where a body was — dashed, faint, its kind said small, holding the place for a returner
                    { selector: 'node.ghost', style: { 'background-opacity': 0.12, 'border-style': 'dashed', 'border-width': 1, 'border-opacity': 0.5, 'label': 'data(lbl)',
                        'color': '#f4ecf250', 'font-family': 'ui-monospace, monospace', 'font-size': 12, 'text-valign': 'center' } },
                ],
            })
            turns = new Turns(() => cy?.elements().stop(true, true))
            cy.on('viewport', seat)
            cy.on('position', 'node', seat)
            ready = true
            refresh()
            iv = setInterval(refresh, every)
        })()
        const ro = new ResizeObserver(() => { if (cy) { cy.resize(); turns?.offer(() => frame(untrack(() => tree)), 'hurry'); cy.fit(undefined, 20); seat() } })
        ro.observe(el)
        return () => { dead = true; clearInterval(iv); ro.disconnect(); turns?.stop(); cancelAnimationFrame(seat_pending); patch_drop(name, 'data'); cy?.destroy(); cy = null }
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
        <button type="button" title="fit it all in view" onclick={() => cy?.fit(undefined, 20)}>⤢</button>
        {#if onclose}<button type="button" title="close the data graph" onclick={onclose}>×</button>{/if}
    </div>
    <div class="stage" bind:this={stage}>
        <canvas class="trail" bind:this={hist}></canvas>
        <div class="cy" bind:this={el}></div>
        <div class="cards">
            {#each seats as s (s.id)}
                {@const g = by_id.get(s.id)}
                {#if g}
                    <div class="card" class:born={s.born} use:card={s.id} style="transform: translate({s.x}px, {s.y}px) translate(-50%, -50%) scale({s.z})">
                        <MushLevel groups={[g]} {arrive} {H} />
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
    .cy, .trail, .cards { position: absolute; inset: 0; width: 100%; height: 100% }
    .trail, .cards { pointer-events: none }
    .card { position: absolute; left: 0; top: 0; transform-origin: center; width: max-content; max-width: 380px; pointer-events: auto;
        font: 13px/1.45 ui-monospace, monospace; color: #f4ecf2 }
    .card.born { animation: sprout .9s ease-out }
    @keyframes sprout { from { opacity: 0; filter: brightness(2.2) } to { opacity: 1; filter: none } }
    .delta { position: absolute; top: -1.3em; right: 0; font-size: 12px; color: #9fe6a8 }
    .delta.less { color: #f0a0a0 }
</style>

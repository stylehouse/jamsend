<script lang="ts">
    // LandCalls — the land page's CALL GRAPH pane (`:pane calls <Name|doc>`): a doc's methods as nodes and its calls as arrows, live.
    //  It draws ONLY its compartment's VIEW — the Stuffica points of w:Calls (%Method, %Flow), which the move rebuilds from a reading the
    //   edge tapes at the compartment's explicit frequency (%Every), and the run commits (LandPage.g "THE CALL GRAPH AS A COMPARTMENT") —
    //    redrawn per commit, nothing polled here.  A fresh cytoscape, none of Cyto's machinery; laid out top-down (dagre: caller above callee) when its shape
    //     changes; an arrow whose count moved since the last dump FLASHES.
    //  THE NAMES ARE STEMMED: the creation's name is said once, as its glyph (🐜), and a node keeps only its own word (turn, fed) — land_calls
    //   call_stems.  Each node wears an INLAY on top of it (HTML over the canvas, kept on the node at every pan|zoom|layout frame — the way
    //    Cytui seats its overlays): the word, how often it ran, a ⚑ when a catch stands on it.  Tap a node: its inlay opens its controls —
    //     ⚑ catch it · ▶ read it · ⌖ align the panes on it · 🔎 find it — each one a :verb, the same the hole runs.
    import { onMount } from "svelte"
    import { load_cytoscape } from "$lib/O/cyto_lazy"
    import { OUTSIDE, call_stems, type CallGraph, type Stemmed } from "$lib/L/land_calls"
    type Caught = { kept: number, seen: number, ended?: boolean, when?: string, occ?: { n?: number, from: string, matched?: string }[] }
    type Dumped = CallGraph & { every: number, heard: number, commits: number, waiting: string, caught?: Record<string, Caught> }
    let { n, doc, graph = null, onpick, onverb, onclose }: {
        n: string, doc: string, graph?: Dumped | null, onpick?: (method: string) => void, onverb?: (q: string) => void, onclose?: () => void
    } = $props()
    let stems = $derived(call_stems((graph?.nodes ?? []).map((x) => x.id), doc))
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
    const WORD = '700 17px ui-monospace, monospace', SMALL = '600 12px ui-monospace, monospace'
    let measurer: CanvasRenderingContext2D | null = null
    const text_w = (t: string, font: string) => { measurer ??= document.createElement('canvas').getContext('2d'); if (!measurer) return t.length * 9; measurer.font = font; return measurer.measureText(t).width }
    // the node's width: its word at 17px, then the count and any ⚑ at 12px, 7px apart (the inlay's gap)
    const node_w = (id: string, ran: number) => {
        const st = stems.get(id), c = graph?.caught?.[id]
        const word = (st?.glyph ?? '') + (st ? (st.rest || (st.glyph ? '' : id)) : id)
        const rest = [ran ? short(ran) : '', c ? '⚑' + c.kept + '/' + c.seen : ''].filter(Boolean)
        return text_w(word, WORD) + rest.reduce((t, x) => t + 7 + text_w(x, SMALL), 0)
    }
    const border = (ran: number) => (ran ? 1.5 + 1.2 * Math.log10(1 + ran) : 1)
    // an arrow's thickness is its share of the busiest arrow's calls (owner: "broader variance in edge line thickness"; then "13px is tiny,
    //  32px?") — 1px to 32px.  Cytoscape grows an arrowhead with its line, so a thick line's head is scaled back to stay a head, not a roof
    const width = (x: number, most: number) => (x ? 1 + 31 * Math.sqrt(x / Math.max(1, most)) : 1.2)
    const head = (w: number) => Math.max(0.5, Math.min(1.2, 6 / w))
    const LAYOUT = { name: 'dagre', rankDir: 'TB', nodeSep: 34, rankSep: 62, edgeSep: 22, animate: true, animationDuration: 300, fit: true, padding: 20 }
    const short = (x: number) => x >= 10000 ? Math.round(x / 1000) + 'k' : x >= 1000 ? (x / 1000).toFixed(1) + 'k' : '' + x

    function sync(g: CallGraph) {
        let shaped = false
        const most = Math.max(1, ...g.edges.map((e) => e.n))
        cy.batch(() => {
            for (const x of g.nodes) {
                let node = cy.getElementById(x.id)
                if (!node.length) {
                    node = cy.add({ group: 'nodes', data: { id: x.id } })
                    shaped = true
                }
                node.data({ ran: x.ran, wd: Math.ceil(node_w(x.id, x.ran)) + 24, bw: border(x.ran) })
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
        })
        if (shaped) cy.layout(LAYOUT).run()
        seat()
        said = { nodes: g.nodes.filter((x) => x.id !== OUTSIDE).length, edges: g.edges.length, ran: g.ran, quiet: g.nodes.filter((x) => !x.ran && x.id !== OUTSIDE).length }
    }

    // keep every inlay on its node — coalesced to one frame, since a layout animation renders many
    function seat() {
        if (seat_pending || !cy) return
        seat_pending = requestAnimationFrame(() => {
            seat_pending = 0
            if (!cy) return
            const z = cy.zoom()
            zoom_ok = z >= 0.3
            zoom = z
            inlays = cy.nodes().map((node: any) => {
                const p = node.renderedPosition(), id = node.id()
                return { id, x: p.x, y: p.y, d: node.renderedWidth(), ran: Number(node.data('ran')) || 0, s: stems.get(id) ?? { stem: '', glyph: '', rest: id, event: false },
                    outside: id === OUTSIDE, event: node.hasClass('event') }
            })
        })
    }
    const verb = (q: string) => { onverb?.(q); open = '' }
    onMount(() => {
        let dead = false
        ;(async () => {
            const cytoscape = await load_cytoscape()
            if (dead) return
            cy = cytoscape({
                container: el, minZoom: 0.2, maxZoom: 3, autounselectify: true,
                style: [
                    { selector: 'node', style: { 'label': '', 'shape': 'round-rectangle', 'width': 'data(wd)', 'height': 34, 'background-color': '#f0c674',
                        'border-width': 'data(bw)', 'border-color': '#fff0b0' } },
                    { selector: 'node.event', style: { 'background-color': '#c792ea', 'border-color': '#f0d8ff', 'shape': 'cut-rectangle' } },
                    { selector: 'node.outside', style: { 'background-color': '#3a4a44', 'border-color': '#6f8f80', 'shape': 'round-tag' } },
                    { selector: 'node.caught', style: { 'border-color': '#ff5a4a', 'border-width': 4 } },
                    { selector: 'node.open', style: { 'overlay-color': '#ffffff', 'overlay-opacity': 0.12, 'overlay-padding': 5 } },
                    { selector: 'node.quiet', style: { 'background-color': '#1e2a22', 'border-color': '#4a6a5a', 'border-style': 'dashed' } },
                    { selector: 'edge', style: { 'width': 'data(w)', 'curve-style': 'bezier', 'line-color': '#e8c060', 'target-arrow-color': '#e8c060',
                        'target-arrow-shape': 'triangle', 'arrow-scale': 'data(as)', 'label': 'data(lbl)', 'font-size': 12, 'font-family': 'ui-monospace, monospace', 'color': '#ffe08a',
                        'text-background-color': '#0b1310', 'text-background-opacity': 0.85, 'text-background-padding': 2, 'text-background-shape': 'roundrectangle', 'text-rotation': 'autorotate', 'transition-property': 'line-color, target-arrow-color, width', 'transition-duration': 200 } },
                    { selector: 'edge.unrun', style: { 'line-style': 'dotted', 'line-color': '#5a8a72', 'target-arrow-color': '#5a8a72', 'opacity': 0.85 } },
                    { selector: 'edge.later', style: { 'line-style': 'dashed', 'line-color': '#c792ea', 'target-arrow-color': '#c792ea', 'color': '#d8b0ff' } },
                    { selector: 'edge.fire', style: { 'line-color': '#fff6c0', 'target-arrow-color': '#fff6c0' } },
                ],
            })
            cy.on('tap', 'node', (ev: any) => {
                const id = ev.target.id()
                if (id !== OUTSIDE) open = open === id ? '' : id
                cy.nodes().removeClass('open')
                if (open) cy.getElementById(open).addClass('open')
            })
            cy.on('tap', (ev: any) => { if (ev.target === cy) { open = ''; cy.nodes().removeClass('open') } })
            cy.on('render', seat)
            ready = true
        })()
        return () => { dead = true; if (seat_pending) cancelAnimationFrame(seat_pending); cy?.destroy(); cy = null }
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
        <button type="button" title="lay it out again" onclick={() => cy?.layout(LAYOUT).run()}>⟲</button>
        {#if onclose}<button type="button" title="close the graph" onclick={onclose}>×</button>{/if}
    </div>
    <div class="legend">
        <span class="k-call">→ a call (thicker = more)</span><span class="k-later">⇢ left for later</span><span class="k-unrun">⋯ never ran yet</span>
        <span class="k-event">◆ answers an event</span><span class="k-out">⟵ from outside (the page's think)</span><span>tap a method: ⚑ catch it · ▶ read it · ⌖ align · 🔎 find</span>
        {#each stem_glyphs as [stem, g] (stem)}<span class="k-stem">{g} = {stem}_…</span>{/each}
    </div>
    <div class="stage">
        <div class="cy" bind:this={el}></div>
        {#if zoom_ok}
            <div class="inlays">
                {#each inlays as x (x.id)}
                    {@const c = graph?.caught?.[x.id]}
                    <div class="inlay" class:outside={x.outside} class:event={x.event} class:quiet={!x.ran && !x.outside} class:open={open === x.id}
                        style="left:{x.x}px; top:{x.y}px; transform: translate(-50%, -50%) scale({zoom})" title={x.id}>
                        <span class="word">{#if x.s.glyph}<i>{x.s.glyph}</i>{/if}{x.s.rest || (x.s.glyph ? '' : x.id)}</span>
                        {#if x.ran}<small class="ran">{short(x.ran)}</small>{/if}
                        {#if c}<small class="flag" class:ended={c.ended} title="⚑ caught {c.kept} of {c.seen}{c.ended ? ' (ended)' : ''}">⚑{c.kept}/{c.seen}</small>{/if}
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
    button { background: none; border: none; color: #cfe3d8; cursor: pointer; padding: 0 2px }
    .legend { display: flex; flex-wrap: wrap; gap: 2px 12px; padding: 3px 8px; font: 10px ui-monospace, monospace; color: #a9c9b8; border-bottom: 1px solid #2a2a1a }
    .k-call { color: #d8b050 } .k-later { color: #c792ea } .k-unrun { color: #6a8a7a } .k-event { color: #c792ea } .k-out { color: #9fb6a8 }
    .k-stem { color: #f0d27a }
    .stage { position: relative; flex: 1 1 auto; min-height: 0; overflow: hidden }
    .cy { position: absolute; inset: 0 }
    .inlays { position: absolute; inset: 0; pointer-events: none }
    .inlay { position: absolute; transform-origin: center; display: flex; gap: 8px; align-items: baseline; white-space: nowrap; padding: 0; line-height: 1;
        font: 600 12px ui-monospace, monospace; color: #1d1608; gap: 7px }
    .inlay i { font-style: normal; margin-right: 1px; opacity: .85 }
    .inlay .ran { font-size: 14px; opacity: .7 }
    .inlay .flag { font-size: 14px; color: #b0201a; font-weight: bold }
    .inlay .flag.ended { opacity: .55; font-weight: normal }
    .inlay.event { color: #24103a }
    .inlay.outside, .inlay.quiet { color: #b8d0c0 }
    .inlay.open { z-index: 2; pointer-events: auto }
    .inlay .word { font: 700 17px ui-monospace, monospace }
    .inlay .ran, .inlay .flag { font-size: 12px !important }
    .caught-say { display: block; flex-basis: 100%; white-space: normal; width: 300px; font: 12px/1.35 ui-monospace, monospace; color: #e8f3ec; padding: 2px 4px 4px }
    .caught-say small { opacity: .7 }
    .tools { flex-wrap: wrap; justify-content: center; position: absolute; top: calc(100% + 9px); left: 50%; transform: translateX(-50%); display: flex; gap: 3px; padding: 3px; border-radius: 5px;
        background: #1d2a1f; outline: 1px solid #f0c674; box-shadow: 0 3px 10px #000a }
    .tools button { font: 11px ui-monospace, monospace; padding: 0 3px; border-radius: 3px; background: #2a3a2c }
    .tools button:hover { background: #3a5a3c }
</style>

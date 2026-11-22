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
    type Caught = { kept: number, seen: number, ended?: boolean }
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
    let seat_pending = 0
    let ready = $state(false)
    let el: HTMLDivElement
    let cy: any = null
    let said = $state({ nodes: 0, edges: 0, ran: 0, quiet: 0 })
    const last = new Map<string, number>()

    const size = (ran: number) => 26 + 14 * Math.log10(1 + ran)
    const width = (x: number) => (x ? 1.5 + 2.2 * Math.log10(1 + x) : 1)
    const short = (x: number) => x >= 10000 ? Math.round(x / 1000) + 'k' : x >= 1000 ? (x / 1000).toFixed(1) + 'k' : '' + x

    function sync(g: CallGraph) {
        let shaped = false
        cy.batch(() => {
            for (const x of g.nodes) {
                let node = cy.getElementById(x.id)
                if (!node.length) {
                    node = cy.add({ group: 'nodes', data: { id: x.id } })
                    shaped = true
                }
                node.data({ ran: x.ran, size: size(x.ran) })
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
                edge.data({ w: width(e.n), lbl: e.n ? short(e.n) : e.later ? '↷ later' : '' })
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
        if (shaped) cy.layout({ name: 'dagre', rankDir: 'TB', nodeSep: 46, rankSep: 52, animate: true, animationDuration: 300, fit: true, padding: 16 }).run()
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
            zoom_ok = z >= 0.35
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
                container: el, minZoom: 0.2, maxZoom: 3,
                style: [
                    { selector: 'node', style: { 'label': '', 'width': 'data(size)', 'height': 'data(size)', 'background-color': '#f0c674',
                        'color': '#e8f3ec', 'font-size': 10, 'font-family': 'ui-monospace, monospace', 'text-valign': 'bottom', 'text-margin-y': 4,
                        'text-wrap': 'wrap', 'text-outline-color': '#0b1310', 'text-outline-width': 2, 'border-width': 2, 'border-color': '#6a5a20' } },
                    { selector: 'node.event', style: { 'background-color': '#c792ea', 'border-color': '#5a3a7a', 'shape': 'diamond' } },
                    { selector: 'node.outside', style: { 'background-color': '#3a4a44', 'border-color': '#6f8f80', 'shape': 'round-tag', 'color': '#9fb6a8' } },
                    { selector: 'node.quiet', style: { 'opacity': 0.45 } },
                    { selector: 'edge', style: { 'width': 'data(w)', 'curve-style': 'bezier', 'line-color': '#d8b050', 'target-arrow-color': '#d8b050',
                        'target-arrow-shape': 'triangle', 'arrow-scale': 0.9, 'label': 'data(lbl)', 'font-size': 9, 'color': '#ffd76a',
                        'text-outline-color': '#0b1310', 'text-outline-width': 2, 'text-rotation': 'autorotate', 'transition-property': 'line-color, target-arrow-color, width', 'transition-duration': 200 } },
                    { selector: 'edge.unrun', style: { 'line-style': 'dotted', 'line-color': '#4a6a5a', 'target-arrow-color': '#4a6a5a', 'opacity': 0.7 } },
                    { selector: 'edge.later', style: { 'line-style': 'dashed', 'line-color': '#c792ea', 'target-arrow-color': '#c792ea', 'color': '#d8b0ff' } },
                    { selector: 'edge.fire', style: { 'line-color': '#fff6c0', 'target-arrow-color': '#fff6c0' } },
                ],
            })
            cy.on('tap', 'node', (ev: any) => {
                const id = ev.target.id()
                if (id !== OUTSIDE) open = open === id ? '' : id
            })
            cy.on('tap', (ev: any) => { if (ev.target === cy) open = '' })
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
        <button type="button" title="lay it out again" onclick={() => cy?.layout({ name: 'dagre', rankDir: 'TB', nodeSep: 46, rankSep: 52, animate: true, fit: true, padding: 16 }).run()}>⟲</button>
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
                        style="left:{x.x}px; top:{x.y + x.d / 2 + 3}px" title={x.id}>
                        <span class="word">{#if x.s.glyph}<i>{x.s.glyph}</i>{/if}{x.s.rest || (x.s.glyph ? '' : x.id)}</span>
                        {#if x.ran}<small class="ran">{short(x.ran)}</small>{/if}
                        {#if c}<small class="flag" class:ended={c.ended} title="⚑ caught {c.kept} of {c.seen}{c.ended ? ' (ended)' : ''}">⚑{c.kept}/{c.seen}</small>{/if}
                        {#if open === x.id && !x.outside}
                            <span class="tools">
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
    .inlay { position: absolute; transform: translateX(-50%); display: flex; gap: 4px; align-items: baseline; white-space: nowrap; padding: 0 4px; border-radius: 4px;
        font: 10px ui-monospace, monospace; color: #e8f3ec; background: #0b1310cc; text-shadow: 0 0 2px #0b1310 }
    .inlay i { font-style: normal; margin-right: 1px; opacity: .85 }
    .inlay .ran { color: #ffd76a }
    .inlay .flag { color: #ff6a5a; font-weight: bold }
    .inlay .flag.ended { opacity: .55; font-weight: normal }
    .inlay.event .word { color: #d8b0ff }
    .inlay.outside { color: #9fb6a8 }
    .inlay.quiet { opacity: .55 }
    .inlay.open { z-index: 2; opacity: 1; background: #1d2a1f; outline: 1px solid #f0c674; pointer-events: auto }
    .tools { display: flex; gap: 2px; margin-left: 4px }
    .tools button { font: 11px ui-monospace, monospace; padding: 0 3px; border-radius: 3px; background: #2a3a2c }
    .tools button:hover { background: #3a5a3c }
</style>

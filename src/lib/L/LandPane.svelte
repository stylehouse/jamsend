<script lang="ts">
    // LandPane — one CodeMirror on the land page (/Desk?G=Land): its OWN EditorView over its OWN EditorState.  Langui is one view
    //  that swaps states for a single foreground doc; a pane stands alone, so LandFace can sit any number side by side.  It reads
    //   only what its %Pane row says (doc, line, at) plus the text riding the row's .c, and scrolls `line` to its top whenever the
    //    row names a new one — that is how panes ALIGN: `:pane align <method>` sets each pane's line to where the method sits in it.
    //  Read-only: the page is role hacker.  Grammar and theme come from $lib/O/lang (one random hue per pane, as Langui's mount).
    //  SEE (rung 2 of the hacker room's ladder, Wordland_todo §0): with `see` given (LandPage's `:pane see`, land_see.ts) a gutter says
    //   what each line DOES — a glyph, and the sentences on hover — and a .g line whose compiled form differs carries it, dim, at its end.
    //    Both ride one Compartment, so 👁 turns them on and off without a new view.
    import { onMount } from "svelte"
    import { EditorView, basicSetup } from "codemirror"
    import { EditorState, Compartment, RangeSetBuilder, Prec } from "@codemirror/state"
    import { Decoration, WidgetType, GutterMarker, gutter, keymap } from "@codemirror/view"
    import { lang, lang_for_path } from "$lib/O/lang/lang"
    import { SEE_KINDS, kind_lines, type Seen, type SeeCaught } from "$lib/L/land_see"
    //  THE MEASURED HALF: `heat` (LandFace's, off Electrode's tally — land_see see_heat) says how many times each line ran; asked once a
    //   second while seeing (a face reading live .c, the Butler's honest poll), redrawn only when a count moved.  Arm the tap (:electrode arm)
    //    and the page's own code lights as it runs.
    let { n, doc, tint = '', home = false, text, line = 1, at = '', moved = '', see = null, heat = null, onclose, onfold, onsee, onfollow, onfind, play = null, world = null, onpause, onstep, onreset, kinds = [], onkind, onworld, onsel }: {
        n: string, doc: string, tint?: string, home?: boolean, text: string, line?: number, at?: string, moved?: string, see?: Seen | null,
        heat?: (() => { ran: Record<number, number>, caught: Record<number, SeeCaught> } | null) | null, onclose?: () => void, onfold?: () => void, onsee?: () => void,
        onfollow?: (method: string) => void, onfind?: (q: string) => void,
        play?: { name: string, paused: boolean } | null, world?: (() => { census: [string, number][], beat: string, house: string, code?: { dige: string, layer: string, taken: number, waiting: number } | null } | null) | null,
        onpause?: () => void, onstep?: () => void, onreset?: () => void,
        kinds?: string[], onkind?: (k: string) => void, onworld?: () => void,
        onsel?: (sel: string, line: string, doc: string) => void
    } = $props()
    // MATTER → CODE: the kinds lit (a %Kind row on this pane — :pane kind <Kind>, or a census chip tapped) mark every line naming them
    let kind_at = $derived(kind_lines(text, kinds))
    let kind_n = $derived(Object.keys(kind_at).length)
    const kind_ext = (at: Record<number, string>, st: EditorState) => {
        if (!Object.keys(at).length) return []
        const b = new RangeSetBuilder<Decoration>()
        for (let ln = 1; ln <= st.doc.lines; ln++) if (at[ln]) b.add(st.doc.line(ln).from, st.doc.line(ln).from, Decoration.line({ class: 'see-kind', attributes: { title: 'names %' + at[ln] } }))
        return [EditorView.decorations.of(b.finish())]
    }
    let ran: Record<number, number> = $state({})
    let caught: Record<number, SeeCaught> = $state({})
    $effect(() => {
        const s = see, h = heat
        if (!s || !h) { ran = {}; caught = {}; return }
        let last = ''
        const ask = () => {
            const got = h() ?? { ran: {}, caught: {} }
            const dige = Object.entries(got.ran).map((kv) => kv.join(':')).join(',') + '|' + Object.values(got.caught).map((c) => c.say).join('|')
            if (dige !== last) { last = dige; ran = got.ran; caught = got.caught }
        }
        ask()
        const iv = setInterval(ask, 1000)
        return () => clearInterval(iv)
    })
    const short = (x: number) => x >= 10000 ? Math.round(x / 1000) + 'k' : x >= 1000 ? (x / 1000).toFixed(1) + 'k' : '' + x
    let ran_lines = $derived(Object.keys(ran).length)
    let caught_n = $derived(Object.keys(caught).length)
    const seeing = new Compartment()
    // RUNNING HERE — a played creation's bar reads its world once a second: where it runs (this tab), its beat, what it holds by kind
    let live: { census: [string, number][], beat: string, house: string, code?: { dige: string, layer: string, taken: number, waiting: number } | null } | null = $state(null)
    // CODE MOVING INTO PLACE: when the creation takes in a new build its dige changes — the badge flashes for a few seconds
    let code_was = ''
    let code_new = $state(false)
    $effect(() => {
        const d = live?.code?.dige ?? ''
        if (d && code_was && d !== code_was) { code_new = true; setTimeout(() => { code_new = false }, 4000) }
        if (d) code_was = d
    })
    $effect(() => {
        const wf = world
        if (!wf) { live = null; return }
        const ask = () => { live = wf() }
        ask()
        const iv = setInterval(ask, 1000)
        return () => clearInterval(iv)
    })
    // A SELECTION IS A QUESTION: what is this?  The text and the line it sits in go up (debounced, one line only) to be read by insight.ts
    let sel_t: ReturnType<typeof setTimeout> | null = null
    const sel_watch = EditorView.updateListener.of((u) => {
        if (!u.selectionSet || !onsel) return
        if (sel_t) clearTimeout(sel_t)
        sel_t = setTimeout(() => {
            const r = u.state.selection.main
            const q = u.state.sliceDoc(r.from, r.to)
            if (!q.trim() || q.includes('\n')) return
            onsel(q, u.state.doc.lineAt(r.from).text, doc)
        }, 250)
    })
    // Ctrl+Shift+F — find: the selection, else the word under the cursor, opened as the find pane (in this doc; ⤢ there widens it)
    const find_keys = Prec.highest(keymap.of([{ key: 'Mod-Shift-f', run: (v) => {
        if (!onfind) return false
        const sel = v.state.selection.main
        let q = v.state.sliceDoc(sel.from, sel.to).trim()
        if (!q) { const wd = v.state.wordAt(sel.head); if (wd) q = v.state.sliceDoc(wd.from, wd.to) }
        if (!q || q.includes('\n')) return false
        onfind(q)
        return true
    } }]))

    class SeeGlyph extends GutterMarker {
        g: string; k: string; say: string
        constructor(g: string, k: string, say: string) { super(); this.g = g; this.k = k; this.say = say }
        eq(o: SeeGlyph) { return o.g === this.g && o.say === this.say }
        toDOM() {
            const el = document.createElement('span')
            el.className = 'see-g see-' + this.k
            el.textContent = this.g
            el.title = this.say
            return el
        }
    }
    class Ran extends GutterMarker {
        n: number; c: SeeCaught | null
        constructor(n: number, c: SeeCaught | null) { super(); this.n = n; this.c = c }
        eq(o: Ran) { return o.n === this.n && o.c?.say === this.c?.say }
        toDOM() {
            const el = document.createElement('span')
            const ran = this.n ? 'ran ' + this.n + ' time' + (this.n === 1 ? '' : 's') + ' since the tap was armed (Electrode)' : ''
            if (this.c) {
                el.className = 'see-caught' + (this.c.ended ? ' ended' : '')
                el.textContent = '⚑' + this.c.kept + '/' + short(this.c.seen)
                el.title = this.c.say + (ran ? '\n' + ran : '')
            } else {
                el.className = 'see-ran'
                el.textContent = short(this.n)
                el.title = ran
            }
            return el
        }
    }
    class Becomes extends WidgetType {
        made: string
        constructor(made: string) { super(); this.made = made }
        eq(o: Becomes) { return o.made === this.made }
        toDOM() {
            const el = document.createElement('div')
            el.className = 'see-go see-go-line'
            el.textContent = '⟶ ' + this.made
            el.title = 'what this line becomes once compiled (its .go):\n' + this.made
            return el
        }
    }
    // the gutter + the decorations for one reading, or nothing
    function see_ext(s: Seen | null, st: EditorState, hot: Record<number, number>, held: Record<number, SeeCaught>) {
        if (!s) return []
        const marks = s.marks, compiled = s.compiled
        const top = Math.max(1, ...Object.values(hot))
        // FOLLOW: a call's glyph, clicked, goes where the program goes — the callee's def (this pane if it lives here, beside if not)
        const goes: Record<number, string> = {}
        for (const x of s.sites ?? []) if (x.via && !goes[x.line]) goes[x.line] = x.to
        const b = new RangeSetBuilder<Decoration>()
        for (let ln = 1; ln <= st.doc.lines; ln++) {
            const l = st.doc.line(ln)
            const m = marks[ln]
            const h = hot[ln]
            // a line that ran glows by how often, on a log scale against the busiest — a once-run line still shows
            if (h) b.add(l.from, l.from, Decoration.line({ class: 'see-line see-hot', attributes: { style: `--heat:${(0.25 + 0.75 * Math.log(1 + h) / Math.log(1 + top)).toFixed(2)}` } }))
            else if (m && m.length) b.add(l.from, l.from, Decoration.line({ class: 'see-line see-l-' + m[0].k }))
            // under the line, its own row: a newcomer reads the sugar, then what it turns into
            if (compiled[ln]) b.add(l.to, l.to, Decoration.widget({ widget: new Becomes(compiled[ln]), side: 1, block: true }))
        }
        return [
            gutter({
                class: 'see-ran-gutter',
                lineMarker(v, block) {
                    const ln = v.state.doc.lineAt(block.from).number
                    const h = hot[ln], c = held[ln]
                    return h || c ? new Ran(h ?? 0, c ?? null) : null
                },
                lineMarkerChange: () => true,
            }),
            gutter({
                class: 'see-gutter',
                lineMarker(v, block) {
                    const m = marks[v.state.doc.lineAt(block.from).number]
                    const ln = v.state.doc.lineAt(block.from).number
                    const say = (m ?? []).map((x) => x.g + ' ' + x.say).join('\n') + (goes[ln] && onfollow ? '\n— click to follow it to ' + goes[ln] : '')
                    return m && m.length ? new SeeGlyph(m[0].g, m[0].k + (goes[ln] && onfollow ? ' see-follow' : ''), say) : null
                },
                lineMarkerChange: () => true,
                domEventHandlers: {
                    click(v, block) {
                        const to = goes[v.state.doc.lineAt(block.from).number]
                        if (!to || !onfollow) return false
                        onfollow(to)
                        return true
                    },
                },
            }),
            EditorView.decorations.of(b.finish()),
        ]
    }
    let el: HTMLDivElement
    let view: EditorView | null = $state(null)

    onMount(() => {
        let dead = false
        ;(async () => {
            const exts = await lang(lang_for_path(doc))
            if (dead) return
            view = new EditorView({
                parent: el,
                state: EditorState.create({ doc: text, extensions: [basicSetup, exts, EditorState.readOnly.of(true), seeing.of([]), find_keys, sel_watch] }),
            })
        })()
        return () => { dead = true; view?.destroy(); view = null }
    })
    // the row's line, to the top — on mount and whenever an align moves it.  ONLY when it moved: the parent rebuilds its pane objects
    //  every read (a playing creation: each second), and Svelte re-runs this on each — which threw a reader scrolling the code back to
    //   the row's line every second (found 2026-11-22, headless: scrollTop 1600 → 0 within 100ms)
    let line_had = ''
    $effect(() => {
        const v = view, want = line, key = (v ? 'v' : '') + want + '|' + at
        if (!v || key === line_had) return
        line_had = key
        const l = v.state.doc.line(Math.max(1, Math.min(want || 1, v.state.doc.lines)))
        // the editor's own scroller only — CM's scrollIntoView effect also scrolls the page to bring the editor into view
        requestAnimationFrame(() => { v.scrollDOM.scrollTop = v.lineBlockAt(l.from).top })
    })
    // a re-read that brought new text
    $effect(() => {
        const v = view, t = text
        if (v && t !== v.state.doc.toString()) v.dispatch({ changes: { from: 0, to: v.state.doc.length, insert: t } })
    })
    // the reading, on or off (after any new text, so its lines are the ones it read)
    $effect(() => {
        const v = view, s = see, t = text, hot = ran, held = caught, ka = kind_at
        if (!v || t !== v.state.doc.toString()) return
        v.dispatch({ effects: seeing.reconfigure([see_ext(s, v.state, hot, held), kind_ext(ka, v.state)]) })
    })
    // a kind newly lit takes the code to the first line naming it — the lit lines are no use off-screen
    let kinds_had: string[] = []
    $effect(() => {
        const v = view, ks = kinds, at = kind_at
        const fresh = ks.find((k) => !kinds_had.includes(k))
        kinds_had = [...ks]
        if (!v || !fresh) return
        const first = Object.keys(at).map(Number).sort((p, q) => p - q).find((ln) => at[ln] === fresh)
        if (!first) return
        const l = v.state.doc.line(Math.min(first, v.state.doc.lines))
        requestAnimationFrame(() => { v.scrollDOM.scrollTop = Math.max(0, v.lineBlockAt(l.from).top - 40) })
    })
    const legend = SEE_KINDS
</script>

<div class="pane" data-pane={n} style={tint ? `--tint:${tint}` : ''}>
    <div class="bar">
        <b>{n}</b>{#if home}<span class="home" title="in the Ground in view">⌂</span>{/if} <span class="doc" title={doc}>{doc}</span>{#if at}<span class="at">· {at}</span>{/if}{#if moved}<span class="moved" title={moved}>⚙ code moved</span>{/if}
        <small>:{line}</small>
        {#if onsee}<button type="button" class:on={!!see} title={see ? 'stop seeing — plain code again' : 'see what each line does, and what it becomes once compiled'} onclick={onsee}>👁</button>{/if}
        {#if onfold}<button type="button" title="fold back to the member" onclick={onfold}>▤</button>{/if}
        {#if onclose}<button type="button" title="close this pane" onclick={onclose}>×</button>{/if}
    </div>
    {#if play}
        <div class="play" class:paused={play.paused}>
            <span class="where" title="this creation runs IN THIS TAB — its heart beats here a few times a second, not on a runner; close the pane and it rests">{play.paused ? '⏸' : '●'} {play.name} {play.paused ? 'paused' : 'running'} here, in this tab</span>
            {#if live?.code}<span class="code" class:new={code_new} class:waiting={live.code.waiting > 0}
                title="the code it runs: {live.code.layer} @{live.code.dige.slice(0, 12) || '(not all loaded)'} — {live.code.taken ? 'taken in ' + live.code.taken + ' new build' + (live.code.taken === 1 ? '' : 's') + ' while running' : 'as it started'}{live.code.waiting ? ' · a new build is WAITING' : ''} (Theory %TheACode — a rebuilt .g is pushed to the A and taken in between its turns)">⧉{live.code.dige.slice(0, 6)}{#if live.code.taken}<sup>+{live.code.taken}</sup>{/if}{code_new ? ' new code' : ''}</span>{/if}
            {#if live?.beat}<span class="beat" title="the creation's own step count">beat {live.beat}</span>{/if}
            {#if live}<span class="census" title={'what its world holds right now, by kind: ' + live.census.map(([k, c]) => k + (c > 1 ? ' ×' + c : '')).join(' · ')}>{#each live.census as [k, c] (k)}{#if onkind}<button type="button" class="kind" class:on={kinds.includes(k)} title="light every line that names %{k}" onclick={() => onkind(k)}>{k}{c > 1 ? ' ×' + c : ''}</button>{:else}<span>{k}{c > 1 ? ' ×' + c : ''}</span>{/if}{/each}</span>{/if}
            <span class="ctl">
                {#if onworld}<button type="button" title="its world beside the code — every particle it holds, live" onclick={onworld}>🌍</button>{/if}
                {#if onpause}<button type="button" title={play.paused ? 'run it again' : 'pause it — the numbers stop winding up'} onclick={onpause}>{play.paused ? '▶' : '⏸'}</button>{/if}
                {#if onstep}<button type="button" title="one step, then pause — walk it a beat at a time" onclick={onstep}>⏭</button>{/if}
                {#if onreset}<button type="button" title="zero the gold counts (the tap keeps counting from now)" onclick={onreset}>↺ counts</button>{/if}
            </span>
        </div>
    {/if}
    {#if see}
        <div class="legend">{#each legend as x}{#if see.count[x.k]}<span class="see-{x.k}" title="{see.count[x.k]} on this doc">{x.g} {x.legend}</span>{/if}{/each}{#if Object.keys(see.compiled).length}<span class="see-go">⟶ what the line becomes</span>{/if}{#if caught_n}<span class="see-caught" title="a catch (:catch <fn> --when=<query>) — hover its ⚑ for each call it kept">⚑ {caught_n} caught</span>{/if}{#if kind_n}<span class="see-kind-k" title="lines naming {kinds.map((k) => '%' + k).join(' ')} — tap the kind again to put it out">▍{kind_n} name {kinds.join(' · ')}</span>{/if}{#if ran_lines}<span class="see-ran" title="lines that ran since the tap was armed — the count beside each">● {ran_lines} line{ran_lines === 1 ? "" : "s"} ran</span>{:else if heat}<span class="quiet" title="arm the tap (:electrode arm) and the lines that run here will light up with how often">○ nothing measured — :electrode arm</span>{/if}</div>
    {/if}
    <div class="cm" bind:this={el}></div>
</div>

<style>
    .pane { display: flex; flex-direction: column; min-width: 0; min-height: 0; border: 1px solid #23453a; border-radius: 6px; overflow: hidden;
        background: #0b1310 }
    .home { color: var(--tint, #8fd3b0) }
    .moved { color: #e0b060; margin-left: .5em }
    .bar { border-left: 4px solid var(--tint, transparent); display: flex; gap: 6px; align-items: baseline; padding: 2px 8px; background: #16281f; font: 11px ui-monospace, monospace }
    .doc { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; flex: 0 1 auto }
    .at { color: #8fd3b0 }
    small { opacity: .6 }
    button:first-of-type { margin-left: auto }
    button.on { color: #9ff0c4; text-shadow: 0 0 6px #3fbf80 }
    .legend { display: flex; flex-wrap: wrap; gap: 2px 12px; padding: 3px 8px; background: #102019; font: 11px ui-monospace, monospace; color: #a9c9b8; border-bottom: 1px solid #1d3a2e }
    /* the reading's inks — one per kind; the gutter glyph and the line wash share them */
    .cm :global(.see-gutter) { min-width: 1.4em; text-align: center; cursor: help }
    .cm :global(.see-g) { font-size: 12px }
    .cm :global(.see-follow) { cursor: pointer; text-decoration: underline dotted }
    .pane :global(.see-def) { color: #f0c674 }
    .pane :global(.see-proves) { color: #8fe08f }
    .pane :global(.see-mint) { color: #ff9e64 }
    .pane :global(.see-probe) { color: #7dcfff }
    .pane :global(.see-elvisto), .pane :global(.see-o_elvis) { color: #c792ea }
    .pane :global(.see-call) { color: #9fb6c9 }
    .pane :global(.see-controlflow) { color: #e0a0c0 }
    .cm :global(.see-l-mint) { background: #ff9e6412 }
    .cm :global(.see-l-probe) { background: #7dcfff10 }
    .cm :global(.see-l-def) { background: #f0c67414 }
    .cm :global(.see-l-proves) { background: #8fe08f10 }
    .cm :global(.see-l-elvisto), .cm :global(.see-l-o_elvis) { background: #c792ea12 }
    .cm :global(.see-ran-gutter) { min-width: 2.6em; text-align: right; padding-right: 3px }
    .pane :global(.see-ran) { color: #ffd76a; font-size: 10px }
    .cm :global(.see-hot) { background: rgba(255, 200, 80, calc(var(--heat, 0) * 0.22)); box-shadow: inset 3px 0 0 rgba(255, 210, 90, var(--heat, 0)) }
    .legend .quiet { opacity: .6 }
    /* ONE LINE, always (owner: "keeps breaking across lines and moving the editor down") — the census clips behind the buttons */
    .play { display: flex; flex-wrap: nowrap; gap: 4px 12px; align-items: baseline; padding: 4px 8px; white-space: nowrap; overflow: hidden; background: #1b2a12; border-bottom: 1px solid #36501f; font: 12px ui-monospace, monospace; color: #d8f0b0 }
    .play .where { color: #9ff07a; font-weight: bold }
    .play.paused { background: #2a2412 }
    .play.paused .where { color: #f0d27a }
    .play .beat { color: #ffd76a }
    .play .where, .play .beat, .play .code { flex: none }
    .play .code { color: #9fd8ff; font-family: ui-monospace, monospace; font-size: 11px; padding: 0 4px; border-radius: 3px; transition: background .4s }
    .play .code.new { background: #2a6aa0; color: #fff }
    .play .code.waiting { color: #ffd76a }
    .play .census { flex: 1 1 auto; min-width: 0; overflow: hidden; text-overflow: ellipsis; color: #b8d0a0 }
    .play .census > * + *::before { content: ' · '; opacity: .5 }
    .play .census .kind { background: none; border: none; padding: 0; font: inherit; color: inherit; cursor: pointer }
    .play .census .kind:hover { text-decoration: underline }
    .play .census .kind.on { color: #ff9ad8; font-weight: bold }
    .cm :global(.see-kind) { box-shadow: inset -5px 0 0 #ff9ad8; background-image: linear-gradient(90deg, #ff9ad80c, #ff9ad830) }
    .see-kind-k { color: #ff9ad8 }
    .play .ctl { flex: none; margin-left: auto; display: flex; gap: 4px; padding-left: 8px; background: inherit; box-shadow: -10px 0 10px -4px #1b2a12 }
    .play .ctl button { margin-left: 0; border: 1px solid #4a6a2a; border-radius: 4px; padding: 0 6px; font-size: 13px }
    .pane :global(.see-caught) { color: #ff7a7a; font-size: 10px; font-weight: bold; cursor: help }
    .pane :global(.see-caught.ended) { opacity: .6 }
    .pane :global(.see-go) { color: #6f8f80; font-style: italic; font-size: .9em }
    .cm :global(.see-go-line) { padding: 0 0 2px 3.2em; white-space: pre; overflow: hidden; text-overflow: ellipsis; background: #0f1d17 }
    button { background: none; border: none; color: #cfe3d8; cursor: pointer; padding: 0 2px }
    .cm { flex: 1 1 auto; min-height: 0; height: 100% }
    .cm :global(.cm-editor) { height: 100% }
    .cm :global(.cm-scroller) { overflow: auto }
    /* the copper anode handle — Langui's rule: .scrollbig (app.css) is too weak to beat CodeMirror's injected scroller styles */
    .cm :global(.cm-scroller)::-webkit-scrollbar { width: 14px; height: 14px }
    .cm :global(.cm-scroller)::-webkit-scrollbar-thumb { background: #6e4e2e url(/i/copper_anodes.jpg); border-radius: 1em; min-height: 3em }
    .cm :global(.cm-scroller)::-webkit-scrollbar-track { background: #0e0e0e; border-radius: 1em }
</style>

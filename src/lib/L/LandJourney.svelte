<script lang="ts">
    // LandJourney — the journey viewport (HackTe_todo §0): fixed at the top left of the land page, over whatever else is there, so it
    //  can sit atop or beside any pane and say what mode of looking you are in.  A straight list: w:Land's %Step rows in order (LandPage.g
    //   THE JOURNEY), the breadcrumb back to the last ◉ safe step, and the latest thing — live, off the view, not a row.  It draws and asks;
    //    every change is a verb (`:journey safe|note|back`), so the trail is C the stash keeps, never this component's state.
    //  Folded or open is a per-viewer convenience (localStorage, guarded); nothing else is remembered here.
    type Step = { k: string, verb: string, err: boolean, note: string, safe: boolean, code: string, dige: string, resumed: string, went: string, from: string, backs: number }
    // trail: WHERE YOU ARE — what holds what on the screen now (the land › the post you were reading › the doc you dipped into), each crumb
    //  going back to its place.  Shown even folded: it is the one line you always need (LandFace builds it)
    type Crumb = { glyph: string, label: string, title: string, go: () => void }
    // insight: what the text you selected IS (insight.ts readings) — drained here for now, the layer itself knows nothing of this place
    type Insight = { sel: string, doc: string, readings: { from: string, kind: string, say: string, verb?: string }[] }
    let { steps = [], now = [], busiest = '', trail = [], insight = null, oninsight, onrun, onpick }: {
        steps?: Step[], now?: string[], busiest?: string, trail?: Crumb[], insight?: Insight | null, oninsight?: () => void,
        onrun: (q: string) => void, onpick: (q: string) => void } = $props()
    const FOLD_KEY = 'land.journey.folded'
    let folded = $state((() => { try { return localStorage.getItem(FOLD_KEY) === '1' } catch { return false } })())
    const fold = () => { folded = !folded; try { localStorage.setItem(FOLD_KEY, folded ? '1' : '0') } catch { /* private mode */ } }
    let safe = $derived([...steps].reverse().find((s) => s.safe) ?? null)
    let note = $state('')
    // one glyph per kind of step, said the way the land's verbs are
    const glyph = (s: Step) => s.code ? '⧉' : s.resumed ? '↻' : s.went ? '↶' : /^:pane play\b/.test(s.verb) ? '▶' : /catch\b/.test(s.verb) ? '⚑'
        : /^:pane kind\b/.test(s.verb) ? '✦' : /^:pane (see|find|calls|world)\b/.test(s.verb) ? '👁' : '·'
    const said = (s: Step) => s.code ? `${s.code}.g → ${s.dige}  code moved into place` : s.resumed ? `the page came back — ${s.resumed} verb${s.resumed === '1' ? '' : 's'} replayed`
        : s.went ? `went back to ◉${s.went}` : s.verb
    let list: HTMLElement | null = $state(null)
    $effect(() => { void steps.length; if (list && !folded) list.scrollTop = list.scrollHeight })
</script>

<aside class="journey" class:folded aria-label="the journey">
    <button type="button" class="bar" title="the journey — every verb you applied, kept across reloads · click to {folded ? 'open' : 'fold'} it" onclick={fold}>
        <b>◉ journey</b> <span class="dim">{steps.length} step{steps.length === 1 ? '' : 's'}</span>
        {#if safe}<span class="crumb">safe ◉{safe.k}</span>{/if}<span class="dim">{folded ? '▸' : '▾'}</span>
    </button>
    {#if trail.length > 1}
        <nav class="trail" aria-label="where you are">
            {#each trail as c, i}{#if i}<span class="sep">›</span>{/if}<button type="button" class="cr" class:here={i === trail.length - 1} title={c.title} onclick={c.go}><span class="g">{c.glyph}</span>{c.label}</button>{/each}
        </nav>
    {/if}
    {#if insight}
        <section class="insight" aria-label="what the selection is">
            <div class="ihead"><b>?</b> <code>{insight.sel}</code><button type="button" class="x" title="put it away" onclick={() => oninsight?.()}>×</button></div>
            {#each insight.readings as r}
                <div class="ir" class:census={r.from === 'census'}>{#if r.verb}<button type="button" class="cr" title={r.verb} onclick={() => onrun(r.verb!)}>{r.say}</button>{:else}{r.say}{/if}</div>
            {/each}
        </section>
    {/if}
    {#if !folded}
        <ol bind:this={list}>
            {#each steps as s (s.k)}
                <li class:safe={s.safe} class:err={s.err} class:code={!!s.code} class:branch={!!s.from || !!s.went} title={s.from ? `on the branch from ◉${s.from} — you went back there and went on` : undefined}>
                    <span class="g">{s.safe ? '◉' : glyph(s)}</span>
                    {#if s.code || s.resumed || s.went}<span class="say">{said(s)}</span>
                    {:else}<button type="button" class="say verb" title="{s.verb} — click to put it back in the hole (it does not run){s.err ? ' · it answered an error' : ''}" onclick={() => onpick(s.verb)}>{s.verb}</button>{/if}
                    {#if s.safe}<button type="button" class="act" title=":journey back {s.k} — closes every pane and replays the {s.backs} verb{s.backs === 1 ? '' : 's'} that made the screen then ⚠ closes what is open now" onclick={() => onrun(`:journey back ${s.k}`)}>↶</button>{/if}
                    {#if s.note}<i class="note">✎ {s.note}</i>{/if}
                </li>
            {:else}
                <li class="dim">nothing yet — every verb you apply lands here</li>
            {/each}
        </ol>
        <div class="now" title="the latest thing — what the page shows right now, read live">
            <span class="g">◐</span> now: {now.length ? now.join(' · ') : 'nothing open'}
            {#if busiest}<div class="dim" title="this tab's runner — the busiest call the tap has counted (:electrode top for more)">runner: this tab · busiest {busiest}</div>{/if}
        </div>
        <div class="tools">
            <button type="button" title=":journey safe — marks where you are as sane to come back to (the verbs that make this screen)" onclick={() => onrun(':journey safe')}>◉ safe here</button>
            <input bind:value={note} onkeydown={(e) => { if (e.key === 'Enter' && note.trim()) { onrun(`:journey note ${note.trim()}`); note = '' } }} placeholder="✎ a note on the latest step" title=":journey note <text> — writes on the latest step; empty clears it" />
            <button type="button" title=":journey clear — forgets every step that is not ◉ safe" onclick={() => onrun(':journey clear')}>clear</button>
        </div>
    {/if}
</aside>

<style>
    .journey { position: fixed; top: 34px; left: 6px; z-index: 40; width: min(360px, calc(100vw - 32px)); max-height: calc(46vh - 28px); display: flex; flex-direction: column;
        background: rgba(14, 30, 23, .9); color: #d8f5e4; border: 1px solid #2c5547; border-radius: 8px; font: 12px ui-monospace, monospace;
        box-shadow: 0 4px 16px rgba(0, 0, 0, .35); backdrop-filter: blur(3px) }
    .journey.folded { width: auto }
    .bar { all: unset; cursor: pointer; display: flex; gap: 8px; align-items: center; padding: 4px 8px }
    .crumb { color: #8ef0b4 }
    .trail { display: flex; flex-wrap: wrap; align-items: center; gap: 2px 4px; padding: 4px 8px; border-top: 1px solid #2c5547; background: rgba(20, 44, 34, .9) }
    .cr { all: unset; cursor: pointer; padding: 1px 6px; border-radius: 10px; color: #bfe8d2; max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap }
    .cr:hover { background: #1d3a2c; text-decoration: underline }
    .cr.here { background: #1d3a2c; color: #f1f8f4; font-weight: 600 }
    .sep { opacity: .5 }
    .insight { padding: 4px 8px; border-top: 1px solid #2c5547; background: rgba(28, 38, 24, .92); font: 11px ui-monospace, monospace; color: #d8e8c8; max-width: 420px }
    .insight .ihead { display: flex; gap: 6px; align-items: baseline }
    .insight .ihead code { color: #f0e0a0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap }
    .insight .x { all: unset; cursor: pointer; margin-left: auto; opacity: .7 }
    .insight .ir { padding: 1px 0 1px 12px; white-space: normal }
    .insight .ir.census { color: #a8e0ff }
    .insight .ir .cr { white-space: normal; padding: 0 }
    .cr .g { margin-right: 4px }
    .dim { opacity: .65 }
    ol { list-style: none; margin: 0; padding: 0 6px; overflow: auto; flex: 1 1 auto; min-height: 0; border-top: 1px solid #2c5547 }
    li { display: flex; flex-wrap: wrap; gap: 4px; align-items: baseline; padding: 2px 0; border-left: 2px solid #2c5547; padding-left: 6px; margin-left: 4px }
    li.safe { border-left-color: #8ef0b4 }
    li.branch { margin-left: 18px; border-left-style: dashed }
    li.err .say { color: #ff9a8a; text-decoration: line-through dotted }
    li.code .say { color: #f5d67a }
    .g { width: 1.2em; text-align: center }
    .say { flex: 1 1 0; min-width: 0; overflow-wrap: anywhere }
    .verb { all: unset; cursor: pointer; flex: 1 1 0; min-width: 0; overflow-wrap: anywhere }
    .verb:hover { text-decoration: underline }
    .act { all: unset; cursor: pointer; padding: 0 4px; border-radius: 4px; background: #1d3a2c }
    .note { flex-basis: 100%; padding-left: 1.6em; color: #b9d8ff }
    .now { padding: 4px 8px; border-top: 1px solid #2c5547; overflow-wrap: anywhere }
    .tools { display: flex; gap: 4px; padding: 4px 6px 6px }
    .tools input { flex: 1 1 0; min-width: 0; background: #0b1812; color: inherit; border: 1px solid #2c5547; border-radius: 4px; padding: 2px 4px; font: inherit }
    .tools button { background: #1d3a2c; color: inherit; border: 1px solid #2c5547; border-radius: 4px; font: inherit; cursor: pointer }
</style>

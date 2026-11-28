<script lang="ts">
    // LandKinds — THE TOUR OF THE DATATYPES (`:pane tour [Name]`; HackTe_todo §0 0b direction 2): what the observer (LandPage.g THE OBSERVER)
    //  has learnt of a world, as cards to read and dive from.  Every kind the world has shown — how many now, the most ever, whether it
    //   stands on its own or only inside another, what each of its keys holds — then the kinds the code speaks of and the world never
    //    showed, and the kinds it showed that no line of the code spells.  A card's makers and askers are doors into the code (open the
    //     method); a kind tapped lights every line naming it in a playing creation's pane.  Reads the observer's rows (A:Land/A:Kinds_<Name>/
    //      w:Kinds) once a second, as LandWorld reads its census; the rows are written by the page's think, never here.
    let { n, name, M, onkind, onmethod, onclose }: {
        n: string, name: string, M: any, onkind?: (k: string) => void, onmethod?: (m: string) => void, onclose?: () => void
    } = $props()

    type Key = { key: string, as: string, eg: string }
    type Card = { kind: string, n: number, most: number, since: number, top: boolean, as: string, eg: string, keys: Key[], within: string[], made: string[], asked: string[] }
    type Tour = { looks: number, seen: Card[], unseen: Card[], learnt: { s: string, look: number }[] }
    let tour: Tour | null = $state(null)

    function read(): Tour | null {
        const kw = M?.o?.({ A: 'Land' })[0]?.o?.({ A: 'Kinds_' + name })[0]?.o?.({ w: 'Kinds' })[0]
        if (!kw) return null
        const of = kw.o({ Of: 1 })[0]
        const cards: Card[] = kw.o({ Kind: 1 }).map((r: any) => ({
            kind: String(r.sc.Kind), n: Number(r.sc.n || 0), most: Number(r.sc.most || 0), since: Number(r.sc.since || 0), top: !!r.sc.top,
            as: String(r.sc.as ?? ''), eg: String(r.sc.eg ?? ''),
            keys: r.o({ Key: 1 }).map((k: any) => ({ key: String(k.sc.Key), as: String(k.sc.as ?? ''), eg: String(k.sc.eg ?? '') })),
            within: r.o({ Within: 1 }).map((x: any) => String(x.sc.Within)),
            made: r.o({ Made: 1 }).map((x: any) => String(x.sc.Made)),
            asked: r.o({ Asked: 1 }).map((x: any) => String(x.sc.Asked)),
        }))
        return {
            looks: Number(of?.sc.looks || 0),
            // seen first, in the order they first appeared — the story of the world told as its kinds arrived
            seen: cards.filter((c) => c.since).sort((a, b) => a.since - b.since),
            unseen: cards.filter((c) => !c.since),
            learnt: (of?.o({ Learnt: 1 }) ?? []).slice(-6).reverse().map((x: any) => ({ s: String(x.sc.Learnt), look: Number(x.sc.look || 0) })),
        }
    }
    $effect(() => {
        void name
        tour = read()
        const t = setInterval(() => { tour = read() }, 1000)
        return () => clearInterval(t)
    })
    // a value's kind said for a kid: num → a number, word → a word, text → some words, flag → yes (or nothing)
    const AS: Record<string, string> = { num: 'a number', word: 'a word', text: 'some words', flag: 'yes', empty: 'nothing' }
    const said = (as: string) => as.split('|').map((t) => AS[t] ?? t).join(' or ')
    // DIVE: a card opened shows the rows of its kind standing NOW, each with where it sits (the holders above it, by what they are) —
    //  read straight off the live world when opened and on each refresh; up to DIVE_MAX, the count says if there are more
    const DIVE_MAX = 12
    let open: string | null = $state(null)
    type Row = { at: string, says: string }
    function rows_of(kind: string): { rows: Row[], n: number } {
        const cw = M?.o?.({ A: name })[0]?.o?.({ w: name })[0]
        const rows: Row[] = []
        let n = 0
        const name_of = (r: any) => { const k = Object.keys(r.sc ?? {})[0]; const v = r.sc[k]; return v === 1 || v === true ? k : k + ':' + v }
        const walk = (C: any, path: string[], d: number) => {
            for (const r of C?.o?.({}) ?? []) {
                const k = Object.keys(r.sc ?? {})[0]
                if (!k || k === 'self' || k.startsWith('TheA')) continue
                if (k === kind) {
                    n++
                    if (rows.length < DIVE_MAX) rows.push({ at: path.join(' › '), says: Object.entries(r.sc).slice(1).map(([a, b]) => b === 1 || b === true ? a : a + ':' + b).join(' ') })
                }
                if (d > 1) walk(r, [...path, name_of(r)], d - 1)
            }
        }
        walk(cw, [], 6)
        return { rows, n }
    }
    let dive = $state<{ rows: Row[], n: number } | null>(null)
    $effect(() => {
        const k = open
        void tour
        dive = k ? rows_of(k) : null
    })
    // how full a kind is now against the most it ever was — the bar under its name
    const full = (c: Card) => c.most ? Math.round(100 * c.n / c.most) : 0
</script>

<div class="tour" data-pane={n}>
    <div class="bar">
        <b>{n}</b> <span class="what">🗂 the kinds of {name}</span>
        {#if tour}<small>looked {tour.looks}×</small>{/if}
        <small class="how">what the world has shown of itself — kept, so it only ever grows</small>
        {#if onclose}<button type="button" title="close the tour" onclick={onclose}>×</button>{/if}
    </div>
    <div class="body scrollbig">
        {#if !tour}
            <div class="none">nothing watched yet — :pane play {name} (the observer looks at any world a pane shows)</div>
        {:else}
            {#if tour.learnt.length}
                <div class="learnt" title="the newest things the observer learnt, newest first — with the look it learnt each on">
                    {#each tour.learnt as l}<span>✦ {l.s} <small>#{l.look}</small></span>{/each}
                </div>
            {/if}
            <div class="cards">
                {#each tour.seen as c (c.kind)}
                    <div class="card" class:gone={!c.n} class:loose={!c.made.length && !c.asked.length}>
                        <div class="head">
                            <button type="button" class="kind" title="light every line in the code that names %{c.kind}" onclick={() => onkind?.(c.kind)}>{c.kind}</button>
                            <button type="button" class="count" class:open={open === c.kind} title="how many stand now — and the most that ever stood at once — open to see each one" onclick={() => open = open === c.kind ? null : c.kind}>×{c.n}<small> / {c.most}</small> {open === c.kind ? '▾' : '▸'}</button>
                        </div>
                        <div class="fill" title="{c.n} of the most ever, {c.most}"><i style="width:{full(c)}%"></i></div>
                        <div class="where">
                            {#if c.top}stands on its own{/if}{#if c.top && c.within.length} · {/if}{#if c.within.length}{c.top ? 'also ' : 'only '}inside {c.within.join(' · ')}{/if}
                            <small> · first seen on look {c.since}</small>
                        </div>
                        <div class="is">{#if c.as === 'flag'}a marker — it has no name of its own{:else}is {said(c.as)}{#if c.eg}&nbsp;— like <q>{c.eg}</q>{/if}{/if}</div>
                        {#if c.keys.length}
                            <div class="keys">
                                {#each c.keys as k (k.key)}<span title="{k.key} holds {said(k.as)}{k.eg ? ' — like ' + k.eg : ''}">{k.key}<small> {k.as}</small></span>{/each}
                            </div>
                        {/if}
                        {#if open === c.kind && dive}
                            <div class="dive">
                                {#each dive.rows as r}<div><b>{c.kind}</b> {r.says}{#if r.at}<small> — in {r.at}</small>{:else}<small> — on its own</small>{/if}</div>{/each}
                                {#if !dive.n}<div class="none">none stand right now</div>{/if}
                                {#if dive.n > dive.rows.length}<div class="none">…and {dive.n - dive.rows.length} more</div>{/if}
                            </div>
                        {/if}
                        {#if c.made.length || c.asked.length}
                            <div class="code">
                                {#each c.made as m}<button type="button" title="open {m} — it makes a {c.kind}" onclick={() => onmethod?.(m)}>✚ {m}</button>{/each}
                                {#each c.asked as m}<button type="button" title="open {m} — it asks after a {c.kind}" onclick={() => onmethod?.(m)}>? {m}</button>{/each}
                            </div>
                        {:else}
                            <div class="code loose" title="the world holds it, but no line of the code spells %{c.kind} — it is made by a name worked out while running">✦ no line of the code spells it</div>
                        {/if}
                    </div>
                {/each}
            </div>
            {#if tour.unseen.length}
                <div class="sub">the code speaks of these — the world has never shown one</div>
                <div class="cards">
                    {#each tour.unseen as c (c.kind)}
                        <div class="card never">
                            <div class="head"><button type="button" class="kind" title="light every line in the code that names %{c.kind}" onclick={() => onkind?.(c.kind)}>{c.kind}</button><span class="count">never yet</span></div>
                            <div class="code">
                                {#each c.made as m}<button type="button" title="open {m} — it would make one" onclick={() => onmethod?.(m)}>✚ {m}</button>{/each}
                                {#each c.asked as m}<button type="button" title="open {m} — it asks after one" onclick={() => onmethod?.(m)}>? {m}</button>{/each}
                            </div>
                        </div>
                    {/each}
                </div>
            {/if}
        {/if}
    </div>
</div>

<style>
    .tour { display: flex; flex-direction: column; min-width: 0; min-height: 0; border: 1px solid #2a4a5a; border-radius: 6px; overflow: hidden; background: #0b1013 }
    .bar { display: flex; gap: 8px; align-items: baseline; padding: 2px 8px; background: #12202a; font: 11px ui-monospace, monospace; border-left: 4px solid #8ad4ff }
    .what { color: #c0e8ff }
    .how { opacity: .55 }
    small { opacity: .7 }
    .bar button { margin-left: auto }
    button { background: none; border: none; color: #d3e3e8; cursor: pointer; padding: 0 2px; font: inherit }
    .body { flex: 1 1 auto; min-height: 0; overflow: auto; padding: 6px 8px; font: 12px ui-monospace, monospace }
    .none { opacity: .7 }
    .learnt { display: flex; flex-wrap: wrap; gap: 4px 10px; margin-bottom: 6px; color: #ffe08a; font-size: 11px }
    .cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 6px }
    .card { border: 1px solid #24404e; border-radius: 6px; padding: 4px 6px; background: #0f1a20; display: flex; flex-direction: column; gap: 2px; min-width: 0 }
    .card.gone { opacity: .6 }
    .card.never { border-style: dashed; opacity: .75; background: none }
    .head { display: flex; align-items: baseline; gap: 6px }
    .kind { font-weight: bold; color: #8ad4ff; font-size: 13px }
    .count { margin-left: auto; color: #e8f4ff }
    .fill { height: 3px; background: #1a2a33; border-radius: 2px; overflow: hidden }
    .fill i { display: block; height: 100%; background: #8ad4ff; transition: width .6s }
    .where, .is { opacity: .85; overflow-wrap: anywhere }
    q { color: #ffe0b0 }
    .keys { display: flex; flex-wrap: wrap; gap: 3px }
    .keys span { border: 1px solid #2f4a58; border-radius: 8px; padding: 0 5px; font-size: 11px }
    .code { display: flex; flex-wrap: wrap; gap: 2px 6px; font-size: 11px }
    .code button { color: #a8f0b8; padding: 0 }
    .code.loose { color: #ffc08a; opacity: .9 }
    .sub { margin: 10px 0 4px; opacity: .7 }
    .count.open { color: #8ad4ff }
    .dive { border-top: 1px dashed #24404e; margin-top: 2px; padding-top: 2px; font-size: 11px; display: flex; flex-direction: column; gap: 1px; max-height: 160px; overflow: auto }
    .dive b { color: #8ad4ff; font-weight: normal }
</style>

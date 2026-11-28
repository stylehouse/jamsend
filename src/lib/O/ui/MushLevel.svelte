<script lang="ts" module>
    // PLACES — one technique all the way down (owner 2026-11-25: "keep ghostly figures in the spaces where nodes were over time, such that
    //  returning nodes reappear in the same space and a scrolling series of nodes would look like it was scrolling... row level ghosts now...
    //   and node level? ideally it's one technique for a sort of Stuffmush|Cytoss hybrid, all the way down").
    //  Every item stands where it FIRST stood; a newcomer joins at the end.  A gone one stays in its place as a GHOST — its last look,
    //   fading — for `ttl`, and a returner within that time takes its place back.  When a ghost's time is up its place closes and what
    //    came after slides up: so a series that moves on (letters 1–5, then 2–6, then 3–7) reads as a procession scrolling, never a
    //     reshuffle.  Used by CytossWorld for the graph's bodies, and here for every level of a card: its groups, its open rows, each
    //      value in a spread.  Lives in this module script (not its own .ts): a new module under Stuffmush's import graph full-reloads
    //       every tab.
    export type Placed<T> = { key: string, item: T, ghost: boolean, age: number }
    export class Places<T> {
        order: string[] = []
        last = new Map<string, { item: T, gone: number }>()
        ttl: number
        constructor(ttl = 8000) { this.ttl = ttl }
        see(items: T[], key: (t: T) => string, now = performance.now()): Placed<T>[] {
            const alive = new Set<string>()
            for (const it of items) {
                const k = key(it)
                if (alive.has(k)) continue
                alive.add(k)
                if (!this.last.has(k)) this.order.push(k)
                this.last.set(k, { item: it, gone: 0 })
            }
            const out: Placed<T>[] = []
            for (const k of this.order) {
                const e = this.last.get(k)!
                if (alive.has(k)) { out.push({ key: k, item: e.item, ghost: false, age: 0 }); continue }
                e.gone ||= now
                if (now - e.gone >= this.ttl) { this.last.delete(k); continue }
                out.push({ key: k, item: e.item, ghost: true, age: (now - e.gone) / this.ttl })
            }
            this.order = this.order.filter((k) => this.last.has(k))
            return out
        }
        // is any ghost still standing — worth a tick to fade it and close it
        haunted() { for (const e of this.last.values()) if (e.gone) return true; return false }
    }
    // a ghost's opacity by its age (0 just gone → 1 about to close)
    export const ghost_opacity = (age: number) => (0.08 + 0.42 * (1 - age)).toFixed(2)
</script>

<script lang="ts">
    // MushLevel — one level of a Stuffmush tree drawn (Ghost/A/Stuffica.g Stuffmush_tree): each group its mainkey, its facts said once,
    //  its spreads every value, its rows that are open or pinned below it.  Factored out of Stuffmush so the pile can be INLAID anywhere —
    //   Stuffmush draws a whole tree with it; CytossWorld draws one top group per graph node (owner 2026-11-25: "inlay Stuffmush
    //    everywhere").  Everything a click does is an arrival (`arrive`, Screen.arrive on the view the tree came from).
    //  Every list here keeps its PLACES (above): a group, an open row, a value in a spread stays where it first stood; a group and a row
    //   leave a ghost, a spread's value doesn't (life 0) — spreads are mostly numbers that change every beat (a %House's sent:12 got:15),
    //    and ghosting each one made every card churn (owner 2026-11-25: "%House which seems to think everything replaces").
    import { cubicOut } from 'svelte/easing'
    import MushLevel from './MushLevel.svelte'
    // `tiled`: a group's open rows TILE inside it (wrap into columns as wide as its card allows) rather than stand in one tall list — the
    //  first step of the tiles look going on down (owner 2026-11-26: "ideally the structure continues in every direction down into %House/Got")
    let { groups, arrive, H = null, ttl = 8000, tiled = false }: { groups: any[], arrive: (sc: Record<string, string>) => void, H?: any, ttl?: number, tiled?: boolean } = $props()

    // one Places per list on this level, by a name for the list (this level's groups; a group's rows; a group's column)
    const lists = new Map<string, Places<any>>()
    let now = $state(performance.now())
    function placed<T>(name: string, items: T[], key: (t: T) => string, _now: number, life = ttl): Placed<T>[] {
        let p = lists.get(name)
        if (!p) { p = new Places<T>(life); lists.set(name, p) }
        return p.see(items, key, _now)
    }
    // tick while a ghost stands: fade it, then close its place
    $effect(() => {
        const iv = setInterval(() => { for (const p of lists.values()) if (p.haunted()) { now = performance.now(); return } }, 700)
        return () => clearInterval(iv)
    })
    // SLIDE — a place moving within its card (a ghost's place closed, the rest slide up).  Not svelte's flip: flip measures on the SCREEN
    //  (getBoundingClientRect) and scales by the width ratio, so whenever the card itself moved or widened — centred on its body by
    //   translate(-50%), a card one number wider shifts half that to the left — every row in it "moved", and slid back in from half the
    //    growth to the right, stretched (owner 2026-11-25, sampled at 0.1s on Post: "like they're nervous about springing into existence").
    //  Here a move is measured in the card's own layout (offsetLeft|Top, which no transform touches), taken just before each update, and
    //   played as a translate only — a row that didn't change place inside its card never moves, whatever its card does.
    //  A place is measured WITHIN ITS LIST (less its parent's offset) and only a FRESH reading counts: filmed at 40ms (owner 2026-11-26,
    //   "still some twitching"), a nested level's Got slid in from 224px below — its reading was taken before the card's rows above it
    //    opened, by a level whose own groups hadn't changed since.  Its whole list had moved, not it; and the reading was old news
    const was_at = new Map<Element, { x: number, y: number }>()
    let read_at = 0
    const at = (node: HTMLElement) => {
        const p = node.parentElement as HTMLElement | null, same = p && p.offsetParent === node.offsetParent
        return { x: node.offsetLeft - (same ? p!.offsetLeft : 0), y: node.offsetTop - (same ? p!.offsetTop : 0) }
    }
    function sited(node: HTMLElement) {
        was_at.set(node, at(node))
        return { destroy() { was_at.delete(node) } }
    }
    $effect.pre(() => {
        void groups; void now
        read_at = performance.now()
        for (const node of was_at.keys()) was_at.set(node, at(node as HTMLElement))
    })
    function slide(node: HTMLElement, _rects: any, { duration = 380 } = {}) {
        const b = performance.now() - read_at < 120 ? was_at.get(node) : null, a = at(node)
        const dx = b ? b.x - a.x : 0, dy = b ? b.y - a.y : 0
        // only a change of LINE slides: a place moving along its line is the line reflowing (a neighbour widened, a value came or went),
        //  and tweened it read as twitching — "tween-from-half-their-width-from-the-right" (owner 2026-11-26).  So a spread's values
        //   never slide at all; they're words in a line
        if (Math.abs(dy) < 2) return { duration: 0 }
        return { duration, easing: cubicOut, css: (_t: number, u: number) => `transform: translate(${u * dx}px, ${u * dy}px)` }
    }

    const toggle = (row: any) => arrive(row.open ? { shut: row.at } : { open: row.at })
    const pin = (row: any) => arrive(row.pin ? { unpin: row.at } : { pin: row.at })
    // a group's rows that hold something: open them all, or shut them all if they're all open — one burst, one take
    function toggle_all(group: any) {
        const can = group.rows.filter((r: any) => r.kids)
        const shut = can.length && can.every((r: any) => r.open)
        for (const r of can) arrive(shut ? { shut: r.at } : { open: r.at })
    }
    // a value in a spread: open the rows that say it (Stuffing's "where clause")
    function open_where(group: any, val: any) {
        for (const r of group.rows) if (val.ats.includes(r.at) && r.kids && !r.open) arrive({ open: r.at })
    }

    // a mainkey's colours: Matstyle's when it is loaded, else the same hue-from-the-name
    function ground(kind: string) {
        const g = H?.matstyle_ground?.(kind)
        if (g) return `--bg:${g.bg};--fg:${g.color};--bd:${g.border}`
        let h = 0
        for (let i = 0; i < kind.length; i++) h = (h * 31 + kind.charCodeAt(i)) % 360
        return `--bg:hsl(${h} 34% 13%);--fg:hsl(${h} 60% 78%);--bd:hsl(${h} 46% 52%)`
    }
    const say = (v: any) => (v === 1 || v === '1' ? '' : String(v))
    // in a spread, a 1 among other values is a number (age:1 beside age:7), not a flag — said as 1, not as the key (owner 2026-11-23: "sometimes
    //  there's a value in %age of 'age'")
    const say_in = (col: any, v: any) => ((v === 1 || v === '1') && col.values.some((x: any) => x.v !== 1 && x.v !== '1') ? '1' : say(v))
    const others = (group: any) => group.columns.filter((c: any) => c.k !== group.kind)
    // a value's ROOM only grows: a count going 99→100 widens it once and then it keeps that room, so whatever follows it on the row stays put
    //  while numbers tick (cards are monospace, so a width in ch is exact).  Plain Map, read during render: no reactivity wanted
    const room = new Map<string, number>()
    function roomy(key: string, text: string) {
        const n = Math.max(room.get(key) ?? 0, text.length)
        room.set(key, n)
        return `display:inline-block;min-width:${n}ch`
    }
    const ghostly = (e: Placed<any>) => (e.ghost ? `opacity:${ghost_opacity(e.age)}` : '')
</script>

{#each placed('groups', groups, (g: any) => g.id, now) as ge (ge.key)}
    {@const group = ge.item}
    {@const one = group.rows.length === 1 ? group.rows[0] : null}
    <div class="grp" class:ghost={ge.ghost} data-kind={group.kind} style="{ground(group.kind)};{ghostly(ge)}" use:sited animate:slide>
        {#if one}
            <span class="row" class:pin={one.pin}>
                <button class="kind" title="pin — keep it lit" onclick={() => pin(one)}>{group.kind}</button>{#if say(one.of)}<span class="v" style={roomy(group.id + '|of', ':' + say(one.of))}>:{say(one.of)}</span>{/if}
                {#each others(group) as col (col.k)}
                    <span class="kv"><span class="k">{col.k}</span>{#if say(col.values[0]?.v)}<span class="v" style={roomy(group.id + '|' + col.k, ':' + say(col.values[0].v))}>:{say(col.values[0].v)}</span>{/if}</span>
                {/each}
                {#if one.kids}<button class="kids" class:open={one.open} onclick={() => toggle(one)}>/{one.open ? '▾' : '*'}{one.kids}</button>{/if}
                {#if one.due}{@render fuse(one.due)}{/if}{#if one.owed}<span class="owed" title="awaited — someone owes this an answer on {one.owed}">✋</span>{/if}
            </span>
            {#if one.open && one.sub?.length}<div class="sub"><MushLevel groups={one.sub} {arrive} {H} {ttl} {tiled} /></div>{/if}
        {:else}
            <span class="row">
                <span class="kind">{group.kind}</span><span class="n">×{group.rows.length}</span>
                {#each group.columns as col (col.k)}
                    {#if col.fact}
                        {#if col.k !== group.kind}<span class="kv"><span class="k">{col.k}</span>{#if say(col.values[0].v)}<span class="v" style={roomy(group.id + '|' + col.k, ':' + say(col.values[0].v))}>:{say(col.values[0].v)}</span>{/if}</span>{/if}
                    {:else}
                        <span class="kv spread">
                            {#if col.k !== group.kind}<span class="k">{col.k}:</span>{/if}
                            {#each placed(group.id + '|' + col.k, col.values, (v: any) => String(v.v), now, 0) as ve (ve.key)}
                                <button class="val" class:ghost={ve.ghost} style={ghostly(ve)} title="open the rows that say this"
                                    onclick={() => open_where(group, ve.item)}>{say_in(col, ve.item.v) || col.k}{#if ve.item.n > 1 && !ve.ghost}<span class="n">×{ve.item.n}</span>{/if}</button>
                            {/each}
                        </span>
                    {/if}
                {/each}
                {#if group.rows.some((r: any) => r.kids)}<button class="kids" onclick={() => toggle_all(group)}>/*</button>{/if}
            </span>
            <div class="subs" class:tiled>
            {#each placed(group.id + '|rows', group.rows.filter((r: any) => r.open || r.pin), (r: any) => r.at, now) as re (re.key)}
                {@const r = re.item}
                <div class="sub" class:ghost={re.ghost} style={ghostly(re)} use:sited animate:slide>
                    <span class="row" class:pin={r.pin}>
                        <button class="kind" title="pin — keep it lit" onclick={() => pin(r)}>{r.kind}</button>{#if say(r.of)}<span class="v" style={roomy(r.at + '|of', ':' + say(r.of))}>:{say(r.of)}</span>{/if}
                        {#if r.kids}<button class="kids" class:open={r.open} onclick={() => toggle(r)}>/{r.open ? '▾' : '*'}{r.kids}</button>{/if}
                        {#if r.due}{@render fuse(r.due)}{/if}{#if r.owed}<span class="owed" title="awaited — someone owes this an answer on {r.owed}">✋</span>{/if}
                    </span>
                    {#if r.open && r.sub?.length}<MushLevel groups={r.sub} {arrive} {H} {ttl} {tiled} />{/if}
                </div>
            {/each}
            </div>
        {/if}
    </div>
{/each}

<!-- a timesup's fuse (spec/AtheoryNexus_todo.md F, the souls): a letter posted to the future, burning down toward its deadline.  Keyed
     on the deadline, so a re-armed timesup springs back full; fired, it flashes.  CSS runs the clock — nothing here ticks. -->
{#snippet fuse(due: { until: number, span: number, fired: number })}
    {@const left = Math.max(0, due.until - Date.now() / 1000)}
    {#key due.until}
        <span class="fuse" class:fired={due.fired} title={due.fired ? 'fired — its method is deciding' : `due in ${left.toFixed(1)}s of ${due.span}s`}>
            <span class="burn" style="--from:{Math.min(1, left / due.span)};--left:{left}s"></span>⏳
        </span>
    {/key}
{/snippet}

<style>
    .owed { display: inline-block; animation: owed 1.6s ease-in-out infinite; transform-origin: 50% 90%; }
    @keyframes owed { 0%, 100% { transform: rotate(-8deg); opacity: 0.75; } 50% { transform: rotate(8deg); opacity: 1; } }
    .fuse { display: inline-flex; align-items: center; gap: 3px; font-size: 0.85em; }
    .fuse .burn { display: inline-block; height: 4px; width: 3em; border-radius: 2px; background: rgba(255, 190, 80, 0.15);
        position: relative; overflow: hidden; }
    .fuse .burn::after { content: ''; position: absolute; inset: 0 auto 0 0; background: linear-gradient(90deg, #f6b73c, #ff6a3d);
        width: 0; animation: burn var(--left) linear forwards; box-shadow: 0 0 6px #ff8a3d; }
    @keyframes burn { from { width: calc(var(--from) * 100%); } to { width: 0; } }
    .fuse.fired { animation: fired 0.6s ease-out 2; }
    @keyframes fired { 0% { filter: brightness(2.5) drop-shadow(0 0 6px #ffd27a); } 100% { filter: none; } }
    .grp { background: var(--bg); color: var(--fg); border-left: 2px solid var(--bd); border-radius: 3px; margin: 2px 0;
        padding: 1px 6px; }
    .row { display: inline-flex; flex-wrap: wrap; align-items: baseline; gap: 0.2em 0.7em; }
    .row.pin { outline: 1px solid var(--bd); outline-offset: 1px; border-radius: 2px; box-shadow: 0 0 6px var(--bd); }
    button { all: unset; cursor: pointer; }
    .kind { font-weight: 600; }
    .k { opacity: 0.7; }
    .v { opacity: 0.95; }
    .n { opacity: 0.55; margin-left: 0.2em; font-size: 90%; }
    .spread { display: inline-flex; flex-wrap: wrap; gap: 0.1em 0.45em; }
    .val { border-bottom: 1px dotted var(--bd); }
    .kids { opacity: 0.7; }
    .kids.open { opacity: 1; }
    .sub { margin-left: 1.1em; }
    .subs.tiled { display: flex; flex-wrap: wrap; align-items: flex-start; column-gap: 0.6em; margin-left: 1.1em; }
    .subs.tiled > .sub { flex: 1 1 34ch; min-width: 0; margin-left: 0; }
    /* a ghost: where something was — its last look, fading, dashed, not to be pressed */
    .ghost { transition: opacity .7s linear; pointer-events: none; }
    .grp.ghost { border-left-style: dashed; background: transparent; }
    .val.ghost { border-bottom-style: dashed; text-decoration: line-through; text-decoration-thickness: 1px; }
</style>

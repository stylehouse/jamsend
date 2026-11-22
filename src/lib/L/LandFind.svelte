<script lang="ts">
    // LandFind — the find pane on the land page (Ctrl+Shift+F in a code pane, or `:pane find <words> [--in=<doc>]`).  One per page, like an
    //  editor's search panel.  In a doc it reads that doc's own text (the pane showing it) line by line; ⤢ widens it to EVERYWHERE — the
    //   reader's seek (Lagoon_seek: every def by name, every mention), so a search walks past the edge of the file it started in.
    //    A hit, tapped, opens there (the pane already on that doc moves to it).
    let { n, q, within = '', all = false, text = '', seek = null, onhit, onwiden, onclose }: {
        n: string, q: string, within?: string, all?: boolean, text?: string,
        seek?: ((q: string) => any) | null, onhit?: (doc: string, line: number, name?: string) => void, onwiden?: () => void, onclose?: () => void
    } = $props()

    // in the one doc: every line holding the words, case aside, with the words lit
    let here = $derived.by(() => {
        if (!within || !text || !q) return []
        const want = q.toLowerCase()
        const got: { line: number, pre: string, hit: string, post: string }[] = []
        const lines = text.split('\n')
        for (let ix = 0; ix < lines.length && got.length < 300; ix++) {
            const l = lines[ix], at = l.toLowerCase().indexOf(want)
            if (at < 0) continue
            const from = Math.max(0, at - 40)
            got.push({ line: ix + 1, pre: (from ? '…' : '') + l.slice(from, at).trimStart(), hit: l.slice(at, at + q.length), post: l.slice(at + q.length, at + q.length + 60) })
        }
        return got
    })
    // everywhere: the reader's answer — defs first (a method by that name), then mentions
    let there = $derived.by(() => {
        if (!all || !q || !seek) return null
        try { return seek(q) } catch (e) { return { error: String(e) } }
    })
    const short = (doc: string) => doc.replace(/^src\/lib\//, '').replace(/^Ghost\//, '')
</script>

<div class="find" data-pane={n}>
    <div class="bar">
        <b>{n}</b> <span class="q">🔎 {q}</span>
        <span class="where">{#if all}everywhere{:else}in {short(within)}{/if}</span>
        {#if onwiden && within}<button type="button" class:on={all} title={all ? 'back to just ' + within : 'look everywhere — every doc, every method by that name'} onclick={onwiden}>{all ? '⤡ just this file' : '⤢ everywhere'}</button>{/if}
        {#if onclose}<button type="button" title="close the find pane" onclick={onclose}>×</button>{/if}
    </div>
    <div class="hits scrollbig">
        {#if !all}
            {#each here as h (h.line)}
                <button type="button" class="hit" onclick={() => onhit?.(within, h.line)}><small>{h.line}</small> <span>{h.pre}<mark>{h.hit}</mark>{h.post}</span></button>
            {:else}
                <div class="none">not in this file{#if onwiden} — <button type="button" class="link" onclick={onwiden}>⤢ look everywhere</button>{/if}</div>
            {/each}
        {:else if there?.error}
            <div class="none">{there.error}</div>
        {:else if there}
            {#each there.defs ?? [] as d (d.doc + d.name + d.line)}
                <button type="button" class="hit" title="{d.doc}:{d.line}" onclick={() => onhit?.(d.doc, d.line, d.name)}>ƒ <b>{d.name}</b> <small>{short(d.doc)}:{d.line}</small></button>
            {/each}
            {#each there.mentions ?? [] as m (m.doc + m.line)}
                <button type="button" class="hit" title="{m.doc}:{m.line}" onclick={() => onhit?.(m.doc, m.line)}>¶ <small>{short(m.doc)}:{m.line}</small></button>
            {/each}
            {#if !(there.defs?.length || there.mentions?.length)}<div class="none">nowhere</div>{/if}
        {:else}
            <div class="none">the reader isn't up yet</div>
        {/if}
    </div>
</div>

<style>
    .find { display: flex; flex-direction: column; min-width: 0; min-height: 0; border: 1px solid #3a4a23; border-radius: 6px; overflow: hidden; background: #0e130b }
    .bar { display: flex; gap: 8px; align-items: baseline; padding: 2px 8px; background: #1f2814; font: 11px ui-monospace, monospace; border-left: 4px solid #c8d86a }
    .q { color: #e8f0a8 }
    .where { opacity: .7 }
    .bar button:first-of-type { margin-left: auto }
    button { background: none; border: none; color: #cfe3d8; cursor: pointer; padding: 0 2px; font: inherit }
    button.on { color: #e8f0a8 }
    .hits { flex: 1 1 auto; overflow: auto; display: flex; flex-direction: column; padding: 4px }
    .hit { text-align: left; padding: 2px 6px; border-radius: 4px; font: 12px ui-monospace, monospace; white-space: nowrap; overflow: hidden; text-overflow: ellipsis }
    .hit:hover { background: #24301a }
    .hit small { color: #8a9a70; display: inline-block; min-width: 3em }
    mark { background: #c8d86a44; color: #f4ffc0; border-radius: 2px }
    .none { padding: 6px; opacity: .7; font: 12px ui-monospace, monospace }
    .link { color: #e8f0a8; text-decoration: underline }
</style>

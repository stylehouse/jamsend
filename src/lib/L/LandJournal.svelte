<script lang="ts">
    // LandJournal — the Journal, read as slides over the land page (journal.ts has the shape of a post).  Each post is a Waft under
    //  wormhole/Journal/, fetched fresh from the server that sent the page (/__wormhole — so a post written a minute ago is here without a
    //   restart).  A ref is a door: code opens as a pane behind the journal (the journal steps aside), a runner opens its page, a verb runs.
    //  Keys: ← → (or space) turn · n the notes · Esc closes.  The address bar keeps #journal/<post>/<slide>, so a slide is a link.
    import { journal_keys, journal_parse, journal_sort, ref_act, prose_blocks, inline_html, JOURNAL_DIR, type JournalPost, type JournalRef } from "./journal"
    // onwhere: where the reader is (the face's trail keeps it — the journey's "where you are"); onfollow: a ref taken, so the trail can
    //  hold the dip beside the slide it came from
    type Where = { post: string, slide: number, title: string, slide_title: string }
    let { start = '', slide = 0, onrun, onclose, onwhere, onfollow }: { start?: string, slide?: number, onrun: (q: string) => void, onclose: () => void,
        onwhere?: (w: Where) => void, onfollow?: (r: JournalRef, verb: string) => void } = $props()

    let posts: JournalPost[] = $state([])
    let loading = $state(true)
    let failed = $state('')
    let key = $state('')
    let at = $state(0)            // 0 is the cover (title, lede, the post's refs); 1.. the slides
    let notes = $state(false)
    let shelf = $state(true)      // the list of posts, at the side

    const KIND_GLYPH: Record<string, string> = { code: '⌗', method: 'ƒ', book: '▤', spec: '§', runner: '◉', verb: ':', post: '↪', url: '↗' }

    async function load() {
        loading = true
        failed = ''
        try {
            const tree = await (await fetch('/__wormhole/tree', { cache: 'no-cache' })).json()
            const keys = journal_keys(Object.keys(tree?.files ?? {}))
            const got = await Promise.all(keys.map(async (k) => {
                const r = await fetch('/__wormhole/raw/' + JOURNAL_DIR + '/' + encodeURIComponent(k) + '/toc.snap', { cache: 'no-cache' })
                return journal_parse(k, r.ok ? await r.text() : '')
            }))
            posts = journal_sort(got)
            if (!key || !got.some((p) => p.key === key)) key = got.find((p) => p.key === start)?.key ?? got[0]?.key ?? ''
        } catch (er: any) {
            failed = 'the journal could not be read from this server — ' + String(er?.message ?? er)
        }
        loading = false
    }
    $effect(() => {
        key = start
        at = Math.max(0, Number(slide) || 0)
        void load()
    })
    let post = $derived(posts.find((p) => p.key === key) ?? null)
    let total = $derived(post ? post.slides.length + 1 : 0)
    let cur = $derived(post && at > 0 ? post.slides[at - 1] ?? null : null)
    $effect(() => { if (post) onwhere?.({ post: post.key, slide: at, title: post.title, slide_title: cur?.title ?? 'cover' }) })

    // the address keeps where you are, so a slide can be sent as a link (LandFace opens #journal/… on load)
    $effect(() => {
        if (!key || typeof history === 'undefined') return
        const h = '#journal/' + key + (at ? '/' + at : '')
        if (location.hash !== h) history.replaceState(null, '', location.pathname + location.search + h)
    })
    function turn(d: number) {
        if (!post) return
        at = Math.max(0, Math.min(total - 1, at + d))
    }
    function pick(k: string) {
        key = k
        at = 0
    }
    function close() {
        if (typeof history !== 'undefined' && location.hash.startsWith('#journal')) history.replaceState(null, '', location.pathname + location.search)
        onclose()
    }
    function follow(r: JournalRef) {
        const act = ref_act(r)
        if (act.post) { pick(act.post); return }
        if (act.href) { window.open(act.href, '_blank', 'noopener'); return }
        // code opens behind: the journal steps aside so the pane is seen (Esc on the page, or 📰, brings it back where it was)
        if (act.verb) {
            if (onfollow) onfollow(r, act.verb)
            else onrun(act.verb)
            close()
        }
    }
    function key_down(e: KeyboardEvent) {
        const t = e.target as HTMLElement | null
        if (t && /^(INPUT|TEXTAREA)$/.test(t.tagName)) return
        if (e.key === 'ArrowRight' || e.key === 'PageDown' || e.key === ' ') { turn(1); e.preventDefault() }
        else if (e.key === 'ArrowLeft' || e.key === 'PageUp') { turn(-1); e.preventDefault() }
        else if (e.key === 'Escape') close()
        else if (e.key === 'n') notes = !notes
        else if (e.key === 'Home') at = 0
        else if (e.key === 'End') at = total - 1
    }
    const blocks = (s: string) => prose_blocks(s)
    const svg_ok = (s: string) => /^\s*<svg[\s>]/.test(s) && !/<script|on\w+\s*=/i.test(s)
</script>

<svelte:window onkeydown={key_down} />

<div class="journal" role="dialog" aria-label="the journal">
    <div class="bar">
        <button type="button" class="ghost" onclick={() => (shelf = !shelf)} title="the posts">☰</button>
        <b class="mast">the journal</b> <small>— what is changing, as it changes</small>
        <span class="grow"></span>
        {#if post}<small class="pos">{at === 0 ? 'cover' : at + ' / ' + (total - 1)}</small>{/if}
        <button type="button" class="ghost" onclick={() => (notes = !notes)} class:on={notes} title="the notes (n)">notes</button>
        <button type="button" class="ghost" onclick={() => load()} title="read the posts again">↻</button>
        <button type="button" class="ghost" onclick={close} title="close (Esc)">✕</button>
    </div>
    <div class="body">
        {#if shelf}
            <nav class="shelf">
                {#each posts as p (p.key)}
                    <button type="button" class="issue" class:on={p.key === key} onclick={() => pick(p.key)}>
                        <small>{p.date}{p.series ? ' · ' + p.series + (p.n ? ' ' + p.n : '') : ''}</small>
                        <span>{p.title}</span>
                        {#if p.problems.length}<small class="warn" title={p.problems.join('\n')}>⚠ {p.problems.length}</small>{/if}
                    </button>
                {/each}
                {#if !loading && !posts.length}<p class="dim">no posts yet — write one under {JOURNAL_DIR}/</p>{/if}
            </nav>
        {/if}
        <main class="stage">
            {#if loading && !posts.length}<p class="dim">reading the journal…</p>
            {:else if failed}<p class="warn">{failed}</p>
            {:else if post}
                <article class="slide">
                    {#if at === 0}
                        <header class="cover">
                            <small class="kicker">{post.date}{post.series ? ' · ' + post.series + (post.n ? ' ' + post.n : '') : ''}{post.by ? ' · by ' + post.by : ''}</small>
                            <h1>{post.title}</h1>
                            {#if post.desc}<p class="dek">{post.desc}</p>{/if}
                        </header>
                        <div class="prose">{#each blocks(post.lede) as b}{#if 'p' in b}<p>{@html inline_html(b.p)}</p>{:else if 'ul' in b}<ul>{#each b.ul as li}<li>{@html inline_html(li)}</li>{/each}</ul>{:else}<pre>{b.pre}</pre>{/if}{/each}</div>
                        <ol class="toc">{#each post.slides as s, i}<li><button type="button" onclick={() => (at = i + 1)}>{s.title}</button></li>{/each}</ol>
                        {#if post.refs.length}{@render refs(post.refs)}{/if}
                        {#if post.problems.length}<details class="problems"><summary>⚠ {post.problems.length} things this post gets wrong</summary><ul>{#each post.problems as p}<li>{p}</li>{/each}</ul></details>{/if}
                    {:else if cur}
                        <h2>{cur.title}</h2>
                        <div class="cols" class:solo={!cur.ills.length}>
                            <div class="prose">{#each blocks(cur.text) as b}{#if 'p' in b}<p>{@html inline_html(b.p)}</p>{:else if 'ul' in b}<ul>{#each b.ul as li}<li>{@html inline_html(li)}</li>{/each}</ul>{:else}<pre>{b.pre}</pre>{/if}{/each}</div>
                            {#if cur.ills.length}
                                <div class="ills">
                                    {#each cur.ills as ill}
                                        <figure>
                                            {#if ill.svg && svg_ok(ill.svg)}<div class="svg">{@html ill.svg}</div>{:else if ill.art}<pre class="art">{ill.art}</pre>{/if}
                                            <figcaption><b>{ill.title}</b>{#if ill.caption}{' — '}{ill.caption}{/if}</figcaption>
                                        </figure>
                                    {/each}
                                </div>
                            {/if}
                        </div>
                        {#if cur.refs.length}{@render refs(cur.refs)}{/if}
                        {#if notes && cur.notes.length}<aside class="notes">{#each cur.notes as n}{#each blocks(n) as b}{#if 'p' in b}<p>{@html inline_html(b.p)}</p>{:else if 'ul' in b}<ul>{#each b.ul as li}<li>{@html inline_html(li)}</li>{/each}</ul>{:else}<pre>{b.pre}</pre>{/if}{/each}{/each}</aside>
                        {:else if cur.notes.length}<button type="button" class="ghost nb" onclick={() => (notes = true)}>✎ {cur.notes.length === 1 ? 'a note' : cur.notes.length + ' notes'} (n)</button>{/if}
                    {/if}
                </article>
                <div class="turn">
                    <button type="button" class="ghost" disabled={at === 0} onclick={() => turn(-1)}>←</button>
                    <span class="dots">{#each { length: total } as _, i}<button type="button" class="dot" class:on={i === at} onclick={() => (at = i)} aria-label="slide {i}"></button>{/each}</span>
                    <button type="button" class="ghost" disabled={at >= total - 1} onclick={() => turn(1)}>→</button>
                </div>
            {/if}
        </main>
    </div>
</div>

{#snippet refs(list: JournalRef[])}
    <ul class="refs">
        {#each list as r}
            <li><button type="button" onclick={() => follow(r)} title={ref_act(r).verb ?? ref_act(r).href ?? r.to}>
                <span class="glyph">{KIND_GLYPH[r.kind] ?? '·'}</span><code>{r.to}</code></button><span class="frame">{r.frame}</span></li>
        {/each}
    </ul>
{/snippet}

<style>
    .journal { position: fixed; inset: 0; z-index: 10000; display: flex; flex-direction: column; background: #0b1411; color: #e2eee7;
        font: 17px/1.55 system-ui, sans-serif; pointer-events: auto }
    .bar { display: flex; align-items: center; gap: 8px; padding: 8px 16px; border-bottom: 1px solid #1f3a31; background: #0e1a16 }
    .mast { font: 600 18px/1 Georgia, 'Iowan Old Style', serif; letter-spacing: .02em; color: #bfe8d2 }
    .bar small { color: #7fae97 }
    .grow { flex: 1 }
    .pos { font: 12px ui-monospace, monospace }
    .ghost { background: none; color: #a9d8bf; border: 1px solid #2a4f42; border-radius: 6px; padding: 2px 9px; cursor: pointer; font-size: 13px }
    .ghost.on { background: #1d3a2f }
    .ghost:disabled { opacity: .3; cursor: default }
    .body { flex: 1; display: flex; min-height: 0 }
    .shelf { width: 250px; flex: none; overflow: auto; border-right: 1px solid #1f3a31; padding: 10px 8px; display: flex; flex-direction: column; gap: 4px }
    .issue { text-align: left; background: none; border: 1px solid transparent; border-radius: 8px; padding: 6px 8px; color: #d6ebe0; cursor: pointer;
        display: flex; flex-direction: column; gap: 1px; font-size: 14px }
    .issue small { color: #7fae97; font-size: 11px }
    .issue.on { background: #142821; border-color: #2a4f42 }
    .issue:hover { background: #12221c }
    .stage { flex: 1; overflow: auto; display: flex; flex-direction: column; align-items: center; padding: 28px 16px 12px }
    .slide { width: min(1080px, 100%); flex: 1 }
    .cover { margin: 2vh 0 18px }
    .kicker { color: #8fd3b0; font: 12px ui-monospace, monospace; text-transform: uppercase; letter-spacing: .08em }
    h1 { font: 600 clamp(30px, 4.6vw, 52px)/1.1 Georgia, 'Iowan Old Style', serif; margin: 8px 0 10px; color: #f1f8f4 }
    .dek { font: italic 20px/1.4 Georgia, serif; color: #a9cdb9; margin: 0 }
    h2 { font: 600 clamp(24px, 3.2vw, 36px)/1.15 Georgia, 'Iowan Old Style', serif; margin: 0 0 16px; color: #f1f8f4;
        border-bottom: 1px solid #1f3a31; padding-bottom: 10px }
    .cols { display: grid; grid-template-columns: minmax(0, 1.1fr) minmax(0, 1fr); gap: 28px; align-items: start }
    .cols.solo { grid-template-columns: minmax(0, 760px) }
    @media (max-width: 900px) { .cols { grid-template-columns: minmax(0, 1fr) } .shelf { display: none } }
    .prose p { margin: 0 0 12px }
    .prose ul { margin: 0 0 12px; padding-left: 22px }
    .prose li { margin: 3px 0 }
    .prose :global(code), .notes :global(code) { font: .88em ui-monospace, monospace; background: #15281f; color: #bdf0d3; padding: 0 4px; border-radius: 4px }
    .prose :global(b) { color: #f4fbf7 }
    .prose pre, .notes pre { font: 13px/1.45 ui-monospace, monospace; background: #0f1e18; border: 1px solid #1f3a31; border-radius: 6px; padding: 8px 10px; overflow: auto }
    .ills { display: flex; flex-direction: column; gap: 14px }
    figure { margin: 0; background: #0f1e18; border: 1px solid #23453a; border-radius: 10px; padding: 12px }
    .art { font: 12.5px/1.35 ui-monospace, monospace; color: #cfe9db; margin: 0; overflow: auto; white-space: pre }
    .svg :global(svg) { width: 100%; height: auto; display: block }
    figcaption { font-size: 13px; color: #8fb8a3; margin-top: 8px }
    figcaption b { color: #bfe8d2; font-weight: 600 }
    .refs { list-style: none; padding: 0; margin: 20px 0 0; display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 8px }
    .refs li { background: #10201a; border: 1px solid #23453a; border-radius: 8px; padding: 6px 10px; display: flex; flex-direction: column; gap: 2px }
    .refs button { background: none; border: none; padding: 0; text-align: left; cursor: pointer; color: #8fe0b8; display: flex; gap: 6px; align-items: baseline; min-width: 0 }
    .refs button:hover code { text-decoration: underline }
    .refs code { font: 12px ui-monospace, monospace; overflow: hidden; text-overflow: ellipsis; white-space: nowrap }
    .glyph { width: 1.2em; text-align: center; flex: none; opacity: .8 }
    .frame { font-size: 13px; color: #a7c7b6; line-height: 1.35 }
    .notes { margin-top: 18px; border-left: 3px solid #8fd3b0; background: #0f1e18; padding: 10px 14px; border-radius: 0 8px 8px 0; font-size: 15px; color: #c9ded2 }
    .notes p { margin: 0 0 8px }
    .nb { margin-top: 16px }
    .toc { margin: 18px 0 0; padding-left: 22px; columns: 2 300px }
    .toc button { background: none; border: none; color: #8fe0b8; cursor: pointer; padding: 1px 0; font: inherit; text-align: left }
    .toc button:hover { text-decoration: underline }
    .turn { display: flex; align-items: center; gap: 12px; padding: 14px 0 4px }
    .dots { display: flex; gap: 6px; flex-wrap: wrap; justify-content: center }
    .dot { width: 9px; height: 9px; border-radius: 50%; border: 1px solid #4f8f74; background: none; padding: 0; cursor: pointer }
    .dot.on { background: #8fd3b0 }
    .warn { color: #f0c36b }
    .dim { opacity: .6 }
    .problems { margin-top: 18px; font-size: 13px; color: #f0c36b }
</style>

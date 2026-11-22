<script lang="ts">
    // LandWorld — a played creation's WORLD beside its code (`:pane world [Name]`, or 🌍 on the play bar): the rows it holds, live, drawn
    //  by Stuffmush (the Atheory rendition — a Stuffica view that walks only when the world STIRRED, so a creation changing every beat
    //   doesn't regroup the whole pile each flush the way Stuffing did — owner: "it's very bumpy to look at even when it's changing just a little").  Above it, the kinds it holds (the first key of each
    //   row is what it IS), each a chip: tapped, the code panes light every line that names that kind (`:pane kind <Kind>`) — matter → code.
    import Stuffmush from "$lib/O/ui/Stuffmush.svelte"
    let { n, name, M, census = null, kinds = [], onkind, onclose }: {
        n: string, name: string, M: any, census?: (() => { census: [string, number][], beat: string } | null) | null,
        kinds?: string[], onkind?: (k: string) => void, onclose?: () => void
    } = $props()
    // the creation's world, found again each read: a re-play stands a fresh one
    let cw = $derived(M?.o?.({ A: name })[0]?.o?.({ w: name })[0] ?? null)
    let live: { census: [string, number][], beat: string } | null = $state(null)
    $effect(() => {
        const f = census
        if (!f) return
        live = f()
        const t = setInterval(() => { live = f() }, 1000)
        return () => clearInterval(t)
    })
</script>

<div class="world" data-pane={n}>
    <div class="bar">
        <b>{n}</b> <span class="what">🌍 the {name} world</span>
        {#if live?.beat}<small>beat {live.beat}</small>{/if}
        <small class="how">its rows, live — the first word of each is what it is</small>
        {#if onclose}<button type="button" title="close the world" onclick={onclose}>×</button>{/if}
    </div>
    {#if live}
        <div class="kinds">
            {#each live.census as [k, c] (k)}
                <button type="button" class:on={kinds.includes(k)} title="light every line in the code that names %{k}" onclick={() => onkind?.(k)}>{k}{c > 1 ? ' ×' + c : ''}</button>
            {/each}
            {#if kinds.length}<button type="button" class="off" title="put every kind out" onclick={() => onkind?.('off')}>✕</button>{/if}
        </div>
    {/if}
    <div class="rows scrollbig">
        {#if cw && M}
            <Stuffmush H={M} stuff={cw} every={300} />
        {:else}
            <div class="none">no {name} world stands — :pane play {name}</div>
        {/if}
    </div>
</div>

<style>
    .world { display: flex; flex-direction: column; min-width: 0; min-height: 0; border: 1px solid #5a2a4a; border-radius: 6px; overflow: hidden; background: #110b10 }
    .bar { display: flex; gap: 8px; align-items: baseline; padding: 2px 8px; background: #26121f; font: 11px ui-monospace, monospace; border-left: 4px solid #ff9ad8 }
    .what { color: #ffc0e8 }
    .how { opacity: .55 }
    small { opacity: .75 }
    .bar button { margin-left: auto }
    button { background: none; border: none; color: #e8d3e0; cursor: pointer; padding: 0 2px; font: inherit }
    .kinds { display: flex; flex-wrap: wrap; gap: 4px; padding: 4px 8px; border-bottom: 1px solid #2a1a24 }
    .kinds button { font: 11px ui-monospace, monospace; padding: 1px 6px; border-radius: 10px; background: #2a1a24; border: 1px solid #4a2a40 }
    .kinds button.on { background: #ff9ad833; border-color: #ff9ad8; color: #ffe0f2 }
    .kinds .off { opacity: .7 }
    .rows { flex: 1 1 auto; min-height: 0; overflow: auto; padding: 4px; font-size: 12px }
    .none { padding: 6px; opacity: .7; font: 12px ui-monospace, monospace }
</style>

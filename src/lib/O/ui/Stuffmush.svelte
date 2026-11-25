<script lang="ts">
    // Stuffmush — Stuffing rebuilt on Stuffica (Ghost/A/Stuffica.g "Stuffmush"): click into any C** and explore it.
    //
    //  Stuffing regrouped a particle's children in every flush and kept its openness in $state per pill.  Here the pile is a VIEW:
    //   one deep Seem over `stuff`, walking only the levels open — H, A and w open by themselves (%TheAAuto), the rest when a click
    //    asks (%TheAOpen:<path>, Theory.g %TheADeep,open) — and drawn from Stuffmush_tree once per commit.  The three movements
    //     (Atheory_design "Stuffica, the shape"):
    //     In   — walked through the door (Stuffica_door: UItime) only when something it walked MOVED.  An old House runs no Atheory
    //             run, so nothing says who moved; the particles' own version counters do (Stuffica_stirred — reading counters, no walk,
    //              no lock), asked twice a second.  A walk that changed nothing shown commits nothing.
    //     Show — the template reads one counter (the Screen's, screen.svelte.ts) and the plain tree built after it.
    //     Out  — a click names points by path and ARRIVES (Stuffica_arrive): open, shut, pin.  Opening every row of a group is one
    //             burst, one take, one walk.  The arrivals are the screen's tape (%TheAIO:screen) — what you asked to see more of; a shut
    //              keeps what was open inside it, so opening again shows it as it was.
    //  The drawing is MushLevel's (one level, recursive) — shared with CytossWorld, which inlays one top group per graph node.
    //  Colour: each mainkey's ground from Matstyle's palette (matstyle_ground — a hue from the name), so a kind looks the same
    //   here as on the glass.
    import { untrack } from 'svelte'
    import { Screen } from '$lib/O/ui/screen.svelte'
    import MushLevel from '$lib/O/ui/MushLevel.svelte'

    let { H, stuff, every = 500 }: { H: any, stuff: any, every?: number } = $props()

    const NAME = 'mush'
    const screen = new Screen(() => H, 'Stuffmush', [{ name: NAME, kinds: ['*'], opts: { deep: 1, open: 1, auto: ['H', 'A', 'w'] } }], ['Stuffica_stirred', 'Stuffmush_tree'])

    // In: point the view at the pile and walk it, through the door — only when it stirred
    const refresh = () => screen.seat(NAME, untrack(() => stuff), true)
    $effect(() => {
        void stuff
        refresh()
        const iv = setInterval(refresh, every)
        return () => clearInterval(iv)
    })

    // Show: one counter, then the plain tree
    let tree = $derived.by(() => screen.read(() => H.Stuffmush_tree(screen.w, NAME), []))

    // Out: everything a click does is an arrival
    const arrive = (sc: Record<string, string>) => screen.arrive(NAME, sc)
</script>

<div class="mush">
    {#if tree.length}<MushLevel groups={tree} {arrive} {H} />{:else}<span class="quiet">…</span>{/if}
</div>

<style>
    .mush { font: 12px/1.5 ui-monospace, monospace; padding: 2px 4px; }
    .quiet { opacity: 0.4; }
</style>

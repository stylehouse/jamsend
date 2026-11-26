<script lang="ts">
    // ArriveSplash — the tree splash as the Ground's Face (spec/AtheoryArrive_todo.md §1.5, §5): the same Splash, told by rows.
    //  BigSoundland derives the splash's label + fraction from boot facts it names by hand (its boot_progress ladder); here every
    //   number comes from the Supervisor's fold of the page Ground's Arrive: rows (Ground.g Ground_arrive) — the label is the first
    //    row not yet met, the fraction is met (or moot) over declared, ready is the Lift arriving (Supervisor_arrived), urge is it
    //     giving up.  It judges nothing: Supervisor_lines does.  Asked twice a second; the Splash's own stall clock re-arms on a new
    //      label or a bigger fraction, so a row moving is what keeps the tree up.
    import Splash from "$lib/O/ui/Splash.svelte"
    let { H = null }: { H?: any } = $props()

    let fold = $state({ ready: false, urge: false, phase: 'starting…', frac: 0 })
    // THE TREE WAITS FOR THE TAP (owner 2026-11-25: "staying on the splash is more elegant… it really does require audio").  While
    //  OPEN SHARE is owed — the audio gesture (boot_gate mirrors ac_wanted onto .c) or a folder not declined — the splash holds and
    //   says so; BootGate's bar floats above it.  Not during a device-link ceremony: BootGate defers the audio ask for that, so a
    //    hold there would pin the tree with no button.
    let hold = $state(false)
    let hold_say = $state('')
    $effect(() => {
        const ask = () => {
            const Mc: any = (H?.top_House ? H.top_House() : H)?.c ?? {}
            const hc: any = H?.c ?? {}
            let linking = false
            try { linking = !!(H?.Swarm_link_fresh?.(null) ?? H?.Swarm_link_active?.(null)) } catch {}
            const folder = !!(Mc.disk_gated || hc.disk_gated) && !(Mc.listen_only || hc.listen_only)
            const audio = !!(Mc.ac_wanted || hc.ac_wanted) && !linking
            const h = folder || audio
            const say = !h ? '' : (Mc.fsa_expired && folder) ? `handle expired — OPEN SHARE re-opens ${Mc.fsa_expired}` : ''   // the audio tap keeps the boot's own progress line — it still moves (owner 2026-11-25)
            if (h !== hold) hold = h
            if (say !== hold_say) hold_say = say
            // the first sound lifts the tree (Playhead sets top.c.sounding — owner 2026-11-26: sight and sound together)
            if (Mc.sounding) { if (!fold.ready) fold = { ...fold, ready: true }; return }
            // the Butler holds the screen for an arriving invite (Otro mounts it on /Radio for one): the tree steps aside for the
            //  door at once, rows or not — and once faded it never returns (Splash latches)
            if (H?.c?.butler_up) { if (!fold.ready) fold = { ...fold, ready: true }; return }
            const M = H?.top_House ? H.top_House() : H
            const sw = M?.Supervisor_w?.(M)
            if (!sw || typeof M.Supervisor_lines !== 'function') return
            const rows = (M.Supervisor_lines(sw) as any[]).filter(l => l.key.startsWith('arrive.'))
            if (!rows.length) return
            const settled = (l: any) => l.done || l.tone === 'moot' || l.mark === '–'
            const next = rows.find(l => !settled(l))
            const arrived = M.Supervisor_arrived?.(sw)
            const got = {
                ready: arrived === 'arrived',
                urge: arrived === 'gaveup',
                // every row settled: the splash is about to lift — say so, not a bare 'here' (owner 2026-11-10: "what's 'here'")
                phase: next ? `${next.sentence}…` : 'in we go',
                frac: rows.filter(settled).length / rows.length,
            }
            if (got.ready !== fold.ready || got.urge !== fold.urge || got.phase !== fold.phase || got.frac !== fold.frac) fold = got
        }
        ask()
        const iv = setInterval(ask, 500)
        return () => clearInterval(iv)
    })
</script>

<Splash ready={fold.ready} urge={fold.urge} {hold} phase={hold_say || fold.phase} frac={fold.frac} />

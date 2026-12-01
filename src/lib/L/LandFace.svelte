<script lang="ts">
    // LandFace — the land as a page's face (/Desk?G=Land; Ghost/L/LandPage.g registers it).  It draws w:Land's rows — the censuses
    //  (Atlas: what the code says · Electrode: what it does · Lagoon: who asks) and each Book's measured Exercise — read UNTRACKED
    //   on one counter the think commits when a row moved (PileFace's idiom), and holds a hole for `:verb args` that runs through
    //    Land_verb → Verb_run, so a writing verb is refused here by name.  The room with docks and Langui is /BigWordland.
    import { untrack } from "svelte"
    import LandPane from "./LandPane.svelte"
    import LandFind from "./LandFind.svelte"
    import Cytoss from "./Cytoss.svelte"
    import LandWorld from "./LandWorld.svelte"
    import CytossWorld from "./CytossWorld.svelte"
    import LandKinds from "./LandKinds.svelte"
    import { patch_cables, kind_hue, type Cable } from "./cytoss_patch"
    import LandJourney from "./LandJourney.svelte"
    import LandMember from "./LandMember.svelte"
    import LandGlyph from "./LandGlyph.svelte"
    import TapesFace from "./TapesFace.svelte"
    import LandJournal from "./LandJournal.svelte"
    import { insight_of, type Insight } from "./insight"
    import { LAND_SECTIONS } from "./land_map"
    import { see_heat, see_caught, type Seen, type SeeCatch } from "./land_see"
    import { stem_glyph } from "./land_calls"
    import { GROUNDS } from "$lib/A/grounds.gen.js"
    const SECS = ['I', 'II', 'III', 'IV', '—']
    // the measuring twins, by the Ground they measure
    const HACKY: Record<string, string> = Object.fromEntries(Object.keys(GROUNDS).filter((k) => k.startsWith('Hacky/')).map((k) => [k.slice(6), k]))
    let { H = null }: { H?: any } = $props()
    class Look { v = $state(0); commit() { this.v++ } }
    const look = new Look()
    let M = $derived(H?.top_House ? H.top_House() : H)
    // window.__H — the live-state probe runner_eye --eval reads (BigWordland's, BigSoundland's production guard)
    $effect(() => { if (H && typeof window !== 'undefined' && !M?.c?.production) (window as any).__H = H })
    const land_w = () => M?.o?.({ A: 'Land' })[0]?.o?.({ w: 'Land' })[0] ?? null
    $effect(() => {
        const iv = setInterval(() => {
            const w = untrack(land_w)
            if (w && w.c.ui !== look) { w.c.ui = look; look.commit() }
        }, 300)
        return () => clearInterval(iv)
    })
    let view = $derived.by(() => {
        void look.v
        return untrack(() => {
            const w = land_w()
            const cen = (k: string) => w?.o({ Census: k })[0]?.sc ?? null
            const ex = (w?.o({ Exercise: 1 }) ?? []).map((r: any) => ({ book: String(r.sc.Exercise), flows: String(r.sc.flows) }))
            ex.sort((a: any, b: any) => a.book < b.book ? -1 : 1)
            // the panes, in order — each row's text rides its .c (never snapped); the row's line moves on an align
            // a member's body is the reader's beadchain, asked on the commit (Lagoon_beads: sync, off Atlas's map)
            const lw = M?.o?.({ A: 'Lagoon' })[0]?.o?.({ w: 'Lagoon' })[0]
            const wires = (w?.o({ Wire: 1 }) ?? []).map((r: any) => ({ ...r.sc }))
            const lit = (n: string) => new Set<string>(wires.flatMap((x: any) => [x.from_pane === n ? x.from : null, x.to_pane === n ? x.to : null]).filter(Boolean))
            // CODE MOVED, next to the Doc: A:Code's tape (LiesLies Code_heard — the server's control:gen push) names builds; a pane whose
            //  doc built one is badged.  The page does NOT swap — it stays on the build it loaded (the owner, 2026-11-18); this only says
            //   that the code it shows has a newer build out there (a runner has it at its next seam)
            const tape = M?.o?.({ A: 'Codes' })[0]?.o?.({ A: 'Code' })[0]?.o?.({ w: 'Code' })[0]?.o?.({ TheAIO: 'moved' })[0]
            const built: Record<string, string> = {}
            for (const h of (tape?.o({ TheAHeard: 1 }) ?? []) as any[]) {
                const m = /^gen(?:-([a-z]+))?\/(.+)\.go$/.exec(String(h.sc.gen ?? ''))
                if (!m) continue
                built[`Ghost/${m[2]}.g`] = `${h.sc.dige ? 'built @' + String(h.sc.dige).slice(0, 8) : 'build gone'}${m[1] ? ' (' + m[1] + ' flavour)' : ''} — heard #${h.sc.TheAHeard}; this page stays on its own build`
            }
            const panes = (w?.o({ Pane: 1 }) ?? []).map((r: any) => {
                const n = String(r.sc.Pane)
                const b0 = !r.sc.code && r.sc.find == null && !r.sc.calls && !r.sc.world && !r.sc.data && !r.sc.tour && lw && typeof H?.Lagoon_beads === 'function' ? H.Lagoon_beads(lw, String(r.sc.doc)) : null
                // a doc the census doesn't keep (a script, a .md, a toc) has no members to list: show it as text rather than an error
                const code = !!r.sc.code || (!!b0?.error && /no such Doc/.test(b0.error) && r.c.text != null)
                const b = code ? null : b0
                return { n, doc: String(r.sc.doc), code, moved: built[String(r.sc.doc)] ?? '', line: Number(r.sc.line) || 1, at: r.sc.at ? String(r.sc.at) : '',
                    text: String(r.c.text ?? ''), see: r.sc.see ? (r.c.see ?? null) : null,
                    find: r.sc.find != null ? String(r.sc.find) : null, calls: r.sc.calls ? String(r.sc.calls) : null,
                    graph: r.sc.calls ? graph_rows(r) : null, world: r.sc.world ? String(r.sc.world) : '', data: r.sc.data ? String(r.sc.data) : '', tour: r.sc.tour ? String(r.sc.tour) : '', kinds: r.o({ Kind: 1 }).map((x: any) => String(x.sc.Kind)), within: r.sc.in ? String(r.sc.in) : '', all: !!r.sc.all,
                    play: r.o({ Play: 1 })[0] ? { name: String(r.o({ Play: 1 })[0].sc.Play), paused: !!r.o({ Play: 1 })[0].sc.paused } : null, focus: new Set<string>(r.o({ Focus: 1 }).map((x: any) => String(x.sc.Focus))), chain: b?.chain ?? [], error: b?.error ?? (!code && !lw ? 'no A:Lagoon standing yet' : ''), lit: lit(n) }
            })
            const layout = String(w?.o({ Layout: 1 })[0]?.sc.Layout ?? 'grid')
            const weave = w?.o({ Weave: 1 })[0]?.sc ?? null
            // the slices of looking, in order: reason (its acts) and matter (its docs); auto = cut by a quiet, a suggestion
            const slices = (w?.o({ Slice: 1 }) ?? []).map((x: any) => ({ k: String(x.sc.Slice), auto: !!x.sc.auto, from: x.sc.from ? String(x.sc.from) : '',
                acts: x.o({ Act: 1 }).map((t: any) => ({ say: String(t.sc.Act), glance: !!t.sc.glance })), docs: x.o({ Doc: 1 }).map((d: any) => String(d.sc.Doc)), fresh: x.o({ Doc: 1 }).filter((d: any) => d.sc.fresh).length }))
            // the map: Everything's areas (rows minted by e_Land_mapped), and which area each cited doc belongs to (its tint)
            const areas = (w?.o({ Area: 1 }) ?? []).map((x: any) => ({ title: String(x.sc.Area), ground: x.sc.ground ? String(x.sc.ground) : '',
                sec: x.sc.sec ? String(x.sc.sec) : '', hue: Number(x.sc.hue) || 0, main: x.sc.main ? String(x.sc.main) : '', desc: String(x.sc.desc ?? ''),
                stands: x.sc.stands ? String(x.sc.stands).replace(/\|/g, ' ') : '', waft: String(x.sc.waft ?? ''),
                topics: x.o({ Topic: 1 }).map((t: any) => ({ title: String(t.sc.Topic), doc: String(t.sc.doc), n: String(t.sc.n) })),
                defs: x.o({ Def: 1 }).map((d: any) => ({ method: String(d.sc.Def), doc: String(d.sc.doc ?? ''), desc: String(d.sc.desc ?? '') })),
                cites: x.o({ Cites: 1 }).map((c: any) => String(c.sc.Cites)), tests: x.o({ Tests: 1 }).map((t: any) => String(t.sc.Tests)) }))
            const aim_name = String(w?.o({ Aim: 1 })[0]?.sc.Aim ?? 'Land')
            const starting = w ? (w.o({ Starting: 1 })[0]?.sc.doing ?? '') : 'waking the page'
            // the journey (LandPage.g THE JOURNEY): its %Step rows in order, as plain values
            const steps = (w?.o({ Step: 1 }) ?? []).map((x: any) => ({ k: String(x.sc.Step), verb: String(x.sc.verb ?? ''), err: !!x.sc.err, note: String(x.sc.note ?? ''),
                safe: !!x.sc.safe, code: String(x.sc.code ?? ''), dige: String(x.sc.dige ?? ''), resumed: String(x.sc.resumed ?? ''), went: String(x.sc.went ?? ''), from: String(x.sc.from ?? ''), backs: x.o({ Back: 1 }).length }))
            return { starting: String(starting), steps, areas, aim_name, slices, atlas: cen('Atlas'), electrode: cen('Electrode'), lagoon: cen('Lagoon'), code: cen('Code'), exercise: ex, panes, layout, wires, weave }
        })
    })

    // the hole
    let line = $state(':lagoon oath')
    let busy = $state(false)
    let answer: { q: string, ok: boolean, text: string, tapes?: any } | null = $state(null)
    // an answer holding a tab's compartments (the `tapes` verb, here or asked of another tab) is drawn as the cursor, not as JSON
    const tapes_in = (x: any, depth = 0): any => {
        if (!x || typeof x !== 'object' || depth > 4) return null
        if (Array.isArray(x.compartments)) return x
        for (const v of Object.values(x)) { const t = tapes_in(v, depth + 1); if (t) return t }
        return null
    }
    const SHOW_MAX = 6000
    // THE JOURNAL (journal.ts, LandJournal.svelte): open over the page — by 📰, by a #journal/<post>/<slide> link, or by :journal
    let journal: { start: string, slide: number } | null = $state(null)
    $effect(() => {
        const m = typeof location !== 'undefined' ? /^#journal(?:\/([^/]+))?(?:\/(\d+))?/.exec(location.hash) : null
        if (m) journal = { start: m[1] ? decodeURIComponent(m[1]) : '', slide: Number(m[2] || 0) }
    })
    // WHERE YOU ARE (owner 2026-12-01: the journey "must be a representation of the dominance hierarchy we are currently in, ie, where we
    //  are and what's happening on the screen, and can always be there for navigating back to the Journal from a dip into this .md
    //   reference").  The trail is what holds what: the land › the post and slide you were reading › the doc a ref dipped into.  Each crumb
    //    goes back to its place.  Runtime only (what the screen is now) — the journey's %Step rows stay the durable record of verbs.
    let reading: { post: string, slide: number, title: string, slide_title: string } | null = $state(null)
    let dip: { label: string, glyph: string, pane: string } | null = $state(null)
    const to_slot = (n: string) => setTimeout(() => (panes_el?.querySelector(`[data-pane="${CSS.escape(n)}"]`) as HTMLElement | null)?.scrollIntoView({ block: 'start', behavior: 'smooth' }), 250)
    async function follow_ref(r: { to: string, kind: string }, verb: string) {
        line = verb
        const got = await run(verb)
        const opened = String(got?.result?.opened?.[0] ?? '').split(' ')[0]
        const glyph = r.kind === 'spec' ? '§' : r.kind === 'book' ? '▤' : r.kind === 'method' ? 'ƒ' : '⌗'
        dip = opened ? { label: r.to.replace(/^(spec|Book):/, ''), glyph, pane: opened } : null
        if (opened) to_slot(opened)
    }
    // INSIGHT (insight.ts): a selection in a pane, read for what it is.  The layer is pure; this is only where it drains for now — the
    //  journey's hover, under the trail.  What the census knows comes from Lagoon_seek (Atlas defs, Stemdex props, mentions)
    let insight: (Insight & { doc: string }) | null = $state(null)
    function on_sel(sel: string, ln: string, doc: string) {
        const lw = M?.o?.({ A: 'Lagoon' })[0]?.o?.({ w: 'Lagoon' })[0]
        const know = (w: string) => {
            let k: any = null
            try { k = lw && typeof H?.Lagoon_seek === 'function' ? H.Lagoon_seek(lw, w, 20) : null } catch { k = null }
            const g = (GROUNDS as Record<string, { stands: string[], load: string[] }>)[w]
            if (!g) return k
            const names = [{ say: `a Ground — loads ${g.load.length} ghost${g.load.length === 1 ? '' : 's'}${g.stands.length ? ', stands on ' + g.stands.join(' ') : ''}`, verb: `:pane open wormhole/Ground/${w}/toc.snap --reuse --code` }]
            return { ...(k ?? {}), names }
        }
        const got = insight_of(sel, ln, know)
        insight = got.readings.length ? { ...got, doc } : null
    }
    let trail = $derived.by(() => {
        const out: { glyph: string, label: string, title: string, go: () => void }[] = []
        out.push({ glyph: '⌂', label: 'the land', title: 'the top of the page', go: () => { journal = null; window.scrollTo({ top: 0, behavior: 'smooth' }) } })
        if (reading) {
            const rd = reading
            out.push({ glyph: '📰', label: rd.title + ' · ' + rd.slide_title, title: 'back to the journal — this post, this slide',
                go: () => { journal = { start: rd.post, slide: rd.slide } } })
        }
        if (dip && !journal && view.panes.some((p) => p.n === dip!.pane)) {
            const d = dip
            out.push({ glyph: d.glyph, label: d.label, title: 'pane ' + d.pane + ' — the reference you followed', go: () => to_slot(d.pane) })
        }
        return out
    })
    async function run(q = line) {
        const w = land_w()
        if (!w || typeof H?.Land_verb !== 'function' || busy) return
        busy = true
        try {
            const r = await H.Land_verb(w, q)
            const jr = r?.result?.journal ?? r?.journal
            if (jr) journal = { start: String(jr.post ?? ''), slide: Number(jr.slide ?? 0) }
            busy = false
            return r
            const text = JSON.stringify(r?.result ?? r, null, 1) ?? ''
            answer = { q, ok: !!r?.ok, text: text.length > SHOW_MAX ? text.slice(0, SHOW_MAX) + `\n… ${text.length - SHOW_MAX} more chars` : text, tapes: tapes_in(r) }
        } catch (e: any) {
            answer = { q, ok: false, text: String(e?.message ?? e) }
        }
        busy = false
        return null
    }
    // THROUGH THE WALL (cytoss_patch): a calls pane's rack and a data pane's rack on the same world, joined by one cable per kind — read
    //  from where each side last said its jacks are, ~15 times a second; nothing to draw, nothing redrawn
    //  ⚠ OFF (owner 2026-11-25: "the cross pane edges are way too cpu-intense, we gotta turn them off") — the racks still file their jacks
    //   (cheap, and how each rack knows which way the other pane lies); flip CABLES to draw them again
    const CABLES = false
    let cables: Cable[] = $state([])
    $effect(() => {
        if (!CABLES) return
        let raf = 0, last = 0
        const loop = (t: number) => {
            raf = requestAnimationFrame(loop)
            if (t - last < 66) return
            last = t
            const c = patch_cables()
            if (c.length || cables.length) cables = c
        }
        raf = requestAnimationFrame(loop)
        return () => cancelAnimationFrame(raf)
    })
    // the journey's latest thing, live: what each pane holds now, the kinds lit — and the tap's busiest call on this tab
    let journey_now = $derived(view.panes.map((p) => p.play ? `▶ ${p.play.name}${p.play.paused ? ' ⏸' : ''}${p.kinds.length ? ' ✦' + p.kinds.join(' ✦') : ''}`
        : p.calls ? `calls ${p.calls}` : p.world ? `🌍 ${p.world}` : p.data ? `≈ ${p.data}` : p.tour ? `🗂 ${p.tour}` : p.find != null ? `🔎 ${p.find}` : `${p.doc.replace(/^.*\//, '')}:${p.line}${p.see ? ' 👁' : ''}`))
    let journey_busiest = $derived.by(() => {
        void look.v
        const T = untrack(() => (H as any)?.top_House?.()?.c?.electrode)
        // a playing creation's own calls first (Ants_turn, e_Ants_fed) — the page's own machinery (Atlas_db…) only when nothing plays
        const playing = view.panes.filter((p) => p.play).map((p) => p.play!.name)
        const own = (to: string) => playing.some((n) => to === n || to.startsWith(n + '_') || to.startsWith('e_' + n + '_'))
        let top: any = null, any: any = null
        for (const r of (T?.tally?.values?.() ?? []) as Iterable<any>) {
            if (!any || r.n > any.n) any = r
            if (own(String(r.to)) && (!top || r.n > top.n)) top = r
        }
        top = playing.length ? top : any
        return top ? `${top.to} ×${top.n}` : ''
    })
    // the map's derived bits: the open area, the Ground in view (its closure and .g — Land_aim), a doc's area (its tint)
    let opened = $state('')
    let open_area = $derived(view.areas.find((a) => a.title === opened) ?? null)
    let aim = $derived.by(() => {
        void look.v
        const r = typeof H?.Land_aim === 'function' ? untrack(() => H.Land_aim(view.aim_name)) : null
        return { name: view.aim_name, chain: (r?.chain ?? []) as string[], loads: (r?.loads ?? []) as string[] }
    })
    const area_of_ground = (g: string) => view.areas.find((a) => a.ground === g)
    let area_of_doc = $derived.by(() => {
        const m = new Map<string, any>()
        for (const a of view.areas) for (const c of a.cites) if (!m.has(c)) m.set(c, a)
        return m
    })
    // the glyph's frame: each CODE file at home in the first area citing it, in that Waft's order
    let glyph_areas = $derived.by(() => {
        const seen = new Set<string>()
        return view.areas.map((a) => ({ title: a.title, hue: a.hue, sec: a.sec, docs: a.cites.filter((c) => /\.(g|svelte|ts)$/.test(c) && !seen.has(c) && (seen.add(c), true)) }))
    })
    // a seeing pane's measured half: how many times each line ran, off this tab's Electrode tally (lossless, on the top House's .c), and
    //  each catch commissioned here pinned to its def — the live commission (kept/seen) with the occasions landed on w:Electrode's %Catch rows.
    //   null while the tap has counted and caught nothing, so the pane says how to arm it
    function see_heat_of(see: Seen) {
        const top = (H as any)?.top_House?.()
        const T = top?.c?.electrode
        const ran = T?.tally?.size ? see_heat(see.sites ?? [], T.tally.values()) : {}
        const catches = catches_now()
        const caught = see_caught(see.sites ?? [], catches)
        if (!Object.keys(ran).length && !Object.keys(caught).length) return null
        return { ran, caught }
    }
    // the catches commissioned here: the live commission (kept/seen) with the occasions landed on w:Electrode's %Catch rows
    function catches_now(): SeeCatch[] {
        const top = (H as any)?.top_House?.()
        const T = top?.c?.electrode
        const ew = top?.o?.({ A: 'Electrode' })[0]?.o?.({ w: 'Electrode' })[0]
        const catches: SeeCatch[] = []
        for (const row of (ew?.o?.({ Catch: 1 }) ?? []) as any[]) {
            const fn = String(row.sc.Catch), live = T?.catches?.get?.(fn)
            catches.push({ fn, when: live?.when ?? row.sc.when, kept: Number(live?.kept ?? row.sc.kept) || 0, seen: Number(live?.seen ?? row.sc.seen) || 0,
                ended: !live, occ: (row.o({ Caught: 1 }) as any[]).map((c) => ({ n: Number(c.sc.Caught), step: c.sc.step, from: c.sc.from, ...(c.c.occ ?? {}) })) })
        }
        for (const [fn, live] of (T?.catches ?? new Map()) as Map<string, any>) {
            if (!catches.some((x) => x.fn === fn)) catches.push({ fn, when: live.when, kept: live.kept, seen: live.seen, occ: [] })
        }
        return catches
    }
    // a played creation's world, read live for its pane's bar: what it holds by kind (the first key of each row is what it IS), its beat
    //  if a row keeps one (%Colony's), and where it runs — THIS tab, never a runner (the heart is LandPage.g Land_play_heart)
    function world_of(name: string) {
        const cw = M?.o?.({ A: name })[0]?.o?.({ w: name })[0]
        if (!cw) return null
        const by = new Map<string, number>()
        let beat = ''
        for (const r of cw.o({}) as any[]) {
            const k = Object.keys(r.sc)[0]
            if (!k || k === 'self') continue           // the House's own timekeeping row, not the creation's
            by.set(k, (by.get(k) ?? 0) + 1)
            if (!beat && r.sc.beat) beat = String(r.sc.beat)
        }
        // the code it runs (Theory's %TheACode on its A): the chain dige, how many new builds it has taken in, one waiting
        const cA = M?.o?.({ A: name })[0], code = cA?.o?.({ TheACode: 1 })[0]
        const runs = code ? { dige: String(code.sc.dige ?? ''), layer: String(code.o({ TheALayer: 1 })[0]?.sc.TheALayer ?? ''),
            taken: Number(cA.o({ TheACodeTaken: 1 })[0]?.sc.count ?? 0), waiting: cA.o({ TheACodePush: 1 }).length } : null
        return { census: [...by.entries()], beat, house: String(M?.name ?? 'this tab'), code: runs }
    }
    // a calls pane's graph, read ONLY off its compartment's VIEW — the Stuffica points of w:Calls's `graph` Seem (LandPage.g "THE CALL GRAPH
    //  AS A COMPARTMENT"): walked after a run that moved it, committed when what it shows changed, read here at that commit (untracked —
    //   Stuffica_points reads the view's handle and nothing else).  Its frequency, readings and commits come off the same compartment's rows
    function graph_rows(r: any) {
        const cw = M?.o?.({ A: 'Land' })[0]?.o?.({ A: String(r.sc.compartment ?? '') })[0]?.o?.({ w: 'Calls' })[0]
        const nodes: any[] = [], edges: any[] = [], touches: any[] = [], matter: any[] = []
        let ran = 0
        const pts = cw && typeof H?.Stuffica_points === 'function' ? H.Stuffica_points(cw, 'graph') as any[] : []
        // the reading carried a name's spaces as no-break spaces (⟵ outside); the screen says them plain
        const nm = (x: any) => String(x).replace(/\u00a0/g, ' ')
        for (const pt of pts) {
            if (pt.sc.TheATrace === 'Method') {
                const n = Number(pt.sc.ran) || 0
                nodes.push({ id: nm(pt.sc.of), kind: String(pt.sc.kind ?? ''), ran: n, line: 0 })
                ran += n
            } else if (pt.sc.TheATrace === 'Flow') {
                edges.push({ id: nm(pt.sc.of) + '>' + nm(pt.sc.to), from: nm(pt.sc.of), to: nm(pt.sc.to), n: Number(pt.sc.n) || 0, declared: !!pt.sc.declared, later: !!pt.sc.later })
            } else if (pt.sc.TheATrace === 'Touch') {
                touches.push({ from: nm(pt.sc.of), to: String(pt.sc.to), how: String(pt.sc.how) })
            } else if (pt.sc.TheATrace === 'Matter') {
                matter.push({ kind: String(pt.sc.of), n: Number(pt.sc.n) || 0 })
            }
        }
        const caught: Record<string, any> = {}
        for (const k of catches_now()) caught[k.fn] = { kept: k.kept, seen: k.seen, ended: k.ended, when: k.when,
            occ: k.occ.slice(0, 4).map((o) => ({ n: o.n, from: o.chain?.length ? o.chain.join(' ← ') : (o.from || 'outside the tap'), matched: o.matched })) }
        return { nodes, edges, ran, caught, touches, matter, every: Number(cw?.o?.({ Every: 1 })[0]?.sc.ms) || 0, heard: Number(cw?.o?.({ TheAIO: 'tally' })[0]?.sc.heard) || 0,
            commits: Number(cw?.o?.({ TheAView: 'graph' })[0]?.sc.commits) || 0, waiting: r.sc.waiting ? String(r.sc.waiting) : '' }
    }
    // the reader's seek, for a find pane widened to everywhere
    function seek_of(q: string) {
        const lw = M?.o?.({ A: 'Lagoon' })[0]?.o?.({ w: 'Lagoon' })[0]
        if (!lw || typeof H?.Lagoon_seek !== 'function') return null
        return H.Lagoon_seek(lw, q, 80)
    }
    // the open panes, placed — a pane's number tags it; its aim is its one method
    let pane_things = $derived(new Map(view.panes.map((p) => [p.doc, { tag: '#' + p.n, groups: p.at ? [{ mark: '', methods: [p.at] }] : [] }])))
    function to_pane(doc: string, m?: string) {
        if (m) { run(`:pane open ${doc} --reuse --at=${m}`); return }
        const p = view.panes.find((x) => x.doc === doc)
        if (p) (panes_el?.querySelector(`[data-pane="${p.n}"]`) as HTMLElement | null)?.scrollIntoView({ block: 'nearest', inline: 'center', behavior: 'smooth' })
    }
    const tint = (doc: string) => { const a = area_of_doc.get(doc); return a ? `hsl(${a.hue} 55% 55%)` : '' }
    const home = (doc: string) => aim.loads.includes(doc)

    // the seek — the reader's one answer (Lagoon_seek, over Atlas and the Stemdex), asked on a keystroke and never polled; a hit
    //  opens as a pane, moving the pane already on that doc (--reuse).  This replaces Lagui on this page (Lagui stays in the Book rooms)
    let q = $state('')
    let seek: any = $state(null)
    let seek_t: any = null
    function ask_seek() {
        // an empty seek says nothing — asked at mount it used to say "no A:Lagoon" forever, before the reader had even stood
        if (!q.trim()) { seek = null; return }
        const lw = M?.o?.({ A: 'Lagoon' })[0]?.o?.({ w: 'Lagoon' })[0]
        if (!lw || typeof H?.Lagoon_seek !== 'function') { seek = { error: 'no A:Lagoon standing yet' }; return }
        seek = H.Lagoon_seek(lw, q.trim(), 60)
    }
    $effect(() => {
        void q
        clearTimeout(seek_t)
        seek_t = setTimeout(() => untrack(ask_seek), 200)
        return () => clearTimeout(seek_t)
    })
    // ── the wires: one curve per %Wire, from the caller's chip in its member to the callee's in another — found by data-pane /
    //  data-mid each frame the layout may have moved (a commit, a scroll, a resize).  A chip scrolled out of its member pins to the
    //   member's edge; a code pane (no chips) takes the wire at its bar.
    let panes_el: HTMLElement | null = $state(null)
    let curves: { d: string, state: string, tip: string, sw: number }[] = $state([])
    let svg_wh = $state({ w: 0, h: 0 })
    function wire_end(pane: string, m: string, box: DOMRect, root: HTMLElement) {
        const p = root.querySelector(`[data-pane="${CSS.escape(pane)}"]`) as HTMLElement | null
        if (!p) return null
        const pr = p.getBoundingClientRect()
        const body = (p.querySelector('.body') ?? p) as HTMLElement
        const br = body.getBoundingClientRect()
        const chip = p.querySelector(`[data-mid="${CSS.escape(m)}"]`) as HTMLElement | null
        const r = chip?.getBoundingClientRect()
        let l = pr.left + pr.width / 2, rr = l, y = pr.top + 9
        if (r && r.height) { l = r.left; rr = r.right; y = Math.max(br.top + 2, Math.min(br.bottom - 2, r.top + r.height / 2)) }
        const sx = root.scrollLeft - box.left
        return { l: l + sx, r: rr + sx, y: y - box.top + root.scrollTop, cx: pr.left + pr.width / 2 + sx }
    }
    function draw() {
        const root = panes_el
        if (!root) { curves = []; return }
        const box = root.getBoundingClientRect()
        svg_wh = { w: root.scrollWidth, h: root.scrollHeight }
        const out: { d: string, state: string, tip: string, sw: number }[] = []
        for (const x of view.wires) {
            const a = wire_end(x.from_pane, x.from, box, root), b = wire_end(x.to_pane, x.to, box, root)
            if (!a || !b) continue
            // leave by the chip's side that faces the other member, arrive on the near side of the far chip
            const fwd = b.cx >= a.cx
            const ax = fwd ? a.r : a.l, bx = fwd ? b.l : b.r
            const dx = Math.max(40, Math.abs(bx - ax) / 2) * (fwd ? 1 : -1)
            out.push({ d: `M ${ax} ${a.y} C ${ax + dx} ${a.y}, ${bx - dx} ${b.y}, ${bx} ${b.y}`, state: x.state ?? '',
                tip: `${x.from} → ${x.to}${x.state ? ' · ' + x.state : ''} · ${x.n ?? 1} call site(s)`,
                sw: 1.2 + Math.log2(Number(x.n) || 1) * 1.1 })
        }
        curves = out
    }
    $effect(() => {
        void look.v; void view
        const raf = requestAnimationFrame(draw)
        return () => cancelAnimationFrame(raf)
    })
    $effect(() => {
        const root = panes_el
        if (!root) return
        const again = () => requestAnimationFrame(draw)
        root.addEventListener('scroll', again, true)
        window.addEventListener('resize', again)
        const iv = setInterval(again, 1500)
        return () => { root.removeEventListener('scroll', again, true); window.removeEventListener('resize', again); clearInterval(iv) }
    })
    const WIRE_INK: Record<string, string> = { declared: '#6f9fd8', ran: '#6fe39a', never: '#e0a050', undeclared: '#e05a8a' }
    let tally = $derived(view.wires.reduce((t: any, x: any) => { t[x.state || 'declared'] = (t[x.state || 'declared'] ?? 0) + 1; return t }, {}))

    const hit = (doc: string, line: any, at?: string) => run(`:pane open ${doc}:${Number(line) || 1} --reuse${at ? ` --at=${at}` : ''}`)
    // THE CELLS — the quick verbs grouped by what they are FOR (owner 2026-11-22: "put them in cells of grouping for a topic… some are more
    //  under the hood detaily things, some are more looking").  ▶ play lists every creation under Ghost/Play (off Atlas's census); each
    //   creation on screen adds its own cell, its "things to try" lifted from its header comments (any `:verb …` written there).
    type Cell = { k: string, title: string, tip: string, qs: { q: string, tip?: string }[], hood?: boolean }
    const CELLS: Cell[] = [
        { k: 'look', title: '👁 look', tip: 'how the panes show the code', qs: [
            { q: ':pane see all', tip: 'every code pane says what each line does' }, { q: ':pane see all off', tip: 'plain code again' },
            { q: ':pane calls', tip: 'a creation’s calls as a graph — arrows thicken as they run' },
            { q: ':pane world', tip: 'a creation’s world beside its code — tap a kind and the code lights every line naming it' }, { q: ':pane data', tip: 'the data graph — every particle of a world a node, sprouting and vanishing, its past streaming away behind' }, { q: ':pane arrange grid' }, { q: ':pane arrange row' }, { q: ':pane arrange column' }, { q: ':pane close all' }] },
        { k: 'catch', title: '⚑ catch & count', tip: 'watch the code run: count every call, catch the ones you care about', qs: [
            { q: ':electrode arm', tip: 'start counting — the lines that run glow gold' }, { q: ':electrode top', tip: 'the busiest calls so far' },
            { q: ':electrode reset', tip: 'zero the counts' }, { q: ':electrode disarm', tip: 'stop counting' },
            { q: ':catch', tip: 'the catches standing, and what they kept' }, { q: ':catch --off', tip: 'end every catch' }] },
        { k: 'land', title: '🧭 the land', tip: 'the code as a place — where things live, what they promise', qs: [
            { q: ':pane open Lagoon_join Atlas_nav Land_tell', tip: 'three of the land’s own methods, side by side' },
            { q: ':lagoon oath', tip: 'the sentences the tests swear, and where' }, { q: ':verbs', tip: 'every verb this page knows' },
            { q: ':tapes', tip: 'what each compartment heard' }] },
        { k: 'hood', title: '⚙ under the hood', tip: 'the detail a builder reaches for', hood: true, qs: [
            { q: ':ask tapes', tip: 'a runner’s tapes, over this page’s wire' }, { q: ':ask ping', tip: 'is a runner there?' },
            { q: ':electrode hangs', tip: 'calls that went in and never came out' }, { q: ':electrode film', tip: 'the last calls, in order' },
            { q: ':lagoon rot', tip: 'links in the docs that point nowhere' }] },
    ]
    // every creation under Ghost/Play, to play here
    let plays = $derived.by(() => {
        void look.v
        const aw = M?.o?.({ A: 'Atlas' })[0]?.o?.({ w: 'Atlas' })[0]
        const got = ((aw?.o?.({ Doc: 1 }) ?? []) as any[]).map((d) => String(d.sc.Doc)).filter((d) => /^Ghost\/Play\/[A-Z]\w*\.g$/.test(d))
        return [...new Set(got)].sort().map((d) => d.replace(/^Ghost\/Play\//, '').replace(/\.g$/, ''))
    })
    // a creation's own things to try: every `:verb …` its header comments write (single-spaced words; two spaces end it)
    function tries_of(text: string) {
        const out: string[] = []
        for (const l of text.split('\n')) {
            if (!/^\s*\/\//.test(l)) { if (out.length || l.trim()) break; continue }
            const m = /(?:^|\s)(:[a-z][a-z_]*(?: (?! )[^\s)]+)*)/.exec(l.replace(/^\s*\/\/\s*/, ' '))
            // the cave's :watch is this page's :pane play
            if (m) out.push(m[1].replace(/[.,;]+$/, '').replace(/^:watch /, ':pane play '))
        }
        return [...new Set(out)]
    }
    let own = $derived(view.panes.filter((p) => /^Ghost\/Play\//.test(p.doc) && p.text).map((p) => { const name = p.doc.replace(/^.*\//, '').replace(/\.g$/, ''); return { name, qs: tries_of(p.text).filter((q) => q !== ':pane play ' + name) } })
        .filter((x) => x.qs.length))
</script>

<div class="land">
    <!-- THE JOURNEY — fixed at the top left, over whatever else is here: the steps applied, the breadcrumb back to ◉ safe, the latest thing -->
    {#if cables.length}
        <svg class="patch" aria-hidden="true">
            {#each cables as c (c.world + ':' + c.kind)}
                {@const dx = Math.max(60, Math.abs(c.b.x - c.a.x) / 2) * (c.b.x >= c.a.x ? 1 : -1)}
                {@const sag = 30 + Math.abs(c.b.x - c.a.x) / 12}
                <path class="cable" d="M{c.a.x},{c.a.y} C{c.a.x + dx},{c.a.y + sag} {c.b.x - dx},{c.b.y + sag} {c.b.x},{c.b.y}" stroke="hsl({kind_hue(c.kind)},70%,62%)" />
                <circle cx={c.a.x} cy={c.a.y} r="3.5" fill="hsl({kind_hue(c.kind)},80%,75%)" /><circle cx={c.b.x} cy={c.b.y} r="3.5" fill="hsl({kind_hue(c.kind)},80%,75%)" />
            {/each}
        </svg>
    {/if}
    <LandJourney steps={view.steps} now={journey_now} busiest={journey_busiest} {trail} {insight} oninsight={() => { insight = null }} onrun={(q) => run(q)} onpick={(q) => { line = q }} />
    {#if view.starting}<div class="starting" title="the page is still standing up — this goes when it is ready"><span class="spin">◐</span> {view.starting}…</div>{/if}
    <header>
        <b>the land</b> — the bet turned on the code itself
        <a href="/BigWordland" title="the room — docks, Langui, the cave (the Hackarium Book)">the room ↗</a>
        <button type="button" class="jbtn" onclick={() => (journal = { start: '', slide: 0 })} title="the journal — dated posts on what is changing, read as slides (:journal)">📰 journal</button>
    </header>
    {#if journal}<LandJournal start={journal.start} slide={journal.slide} onrun={(q) => { line = q; run(q) }} onclose={() => (journal = null)}
        onwhere={(w) => { reading = w }} onfollow={(r, verb) => follow_ref(r, verb)} />{/if}
    <!-- THE MAP — the system top down: Waft:Everything's areas, placed in DocIndex's four sections (land_map.ts), each in its own hue;
         an area opens OVER the page (nothing below moves).  Under it, the Ground in view — what this page builds and measures for. -->
    <div class="top">
        <div class="map">
            {#each SECS as sec}
                {@const list = view.areas.filter((a) => (a.sec || '—') === sec)}
                {#if list.length}
                    <span class="sec" title={LAND_SECTIONS[sec] ?? 'not placed by DocIndex'}>{sec}<small>{LAND_SECTIONS[sec] ?? ''}</small></span>
                    {#each list as a (a.title)}
                        <button type="button" class="area" class:on={opened === a.title} class:aimed={!!a.ground && aim.chain.includes(a.ground)}
                            style="--h:{a.hue}" title="{a.desc} — press: its docs open as members, its main functions in focus"
                            onclick={() => { if (opened === a.title) { opened = '' } else { opened = a.title; run(`:pane area ${a.title}`) } }}>
                            {a.title}{#if a.ground}<small> ⌂{a.ground}</small>{/if}
                        </button>
                    {/each}
                {/if}
            {:else}<span class="none">the map is loading…</span>{/each}
        </div>
        <div class="groundline">
            <b>Ground</b>
            {#each [...aim.chain].reverse() as g, i}{#if i}<span class="dim"> ← </span>{/if}<button type="button" class="gname" class:mine={g === aim.name}
                style="--h:{area_of_ground(g)?.hue ?? 150}" title="open its area" onclick={() => { const a = area_of_ground(g); if (a) opened = a.title }}>{g}</button>{/each}
            <span class="dim">· {aim.loads.length} .g</span>
            <span title="the measuring build of this Ground's .g (scripts/flavour_electrode.mjs; a Book stands on it via Ground/Hacky/<Name>)">· build
                <b>{view.electrode?.flavour ? 'electrode' : 'plain'}</b>{#if HACKY[aim.name]}<span class="dim"> (twin Hacky/{aim.name})</span>{:else}<span class="dim"> (no twin)</span>{/if}</span>
            <span title="Electrode's call tap on this tab">· tap <b>{view.electrode ? (view.electrode.armed ? '⚡ armed' : 'unarmed') : 'not standing'}</b></span>
            <span title="Atlas — what the code says">· census <b>{view.atlas ? (view.atlas.waiting ?? `${view.atlas.mapped}/${view.atlas.docs}`) : 'not standing'}</b></span>
            <span class="dim" title="Lagoon — the reader the seek asks">· reader {view.lagoon ? 'on' : 'off'}</span>
            {#if view.code}<span title="builds the server pushed (control:gen) since this page loaded — it stays on its own build">· code moved <b>{view.code.heard}</b>{#if view.code.last}<span class="dim">&nbsp;last {view.code.last}</span>{/if}</span>{/if}
        </div>
        {#if open_area}
            {@const a = open_area}
            <div class="drawer scrollbig" style="--h:{a.hue}">
                <div class="dh"><b>{a.title}</b> <span class="dim">— {a.desc}</span>
                    <button type="button" class="x" onclick={() => opened = ''}>×</button></div>
                <div class="drow">
                    {#if a.ground}
                        <button type="button" onclick={() => run(`:pane aim ${a.ground}`)} title="the Ground in view — what the page builds and measures for">⌂ aim at {a.ground}</button>
                        <button type="button" onclick={() => { opened = ''; run(`:pane ghosts ${a.ground}`) }} title="open the .g this Ground loads, as members">open its ghosts</button>
                    {/if}
                    {#if a.main}<a href="/Desk?G={a.main}" title="this area as a page">/Desk?G={a.main} ↗</a>{/if}
                    <span class="dim">Waft:{a.waft}{a.stands ? ` · stands on ${a.stands}` : ''}</span>
                </div>
                {#if a.topics.length}<div class="drow"><b>read</b>
                    {#each a.topics as t}<button type="button" class="chip" title="DocIndex §{t.n} — open {t.doc} as a member (its headings)"
                        onclick={() => { opened = ''; run(`:pane open src/lib/O/spec/${t.doc}`) }}>{t.n} {t.title}</button>{/each}</div>{/if}
                <div class="drow"><b>main functions</b>
                    {#each a.defs as d}<button type="button" class="chip" title="{d.doc}{d.desc ? ' — ' + d.desc : ''}" onclick={() => { opened = ''; run(`:pane open ${d.method}`) }}>{d.method}</button>{/each}</div>
                {#if a.tests.length}<div class="drow"><b>Books</b>
                    {#each a.tests as b}{@const kept = view.exercise.some((x) => x.book === b)}<button type="button" class="chip" class:kept
                        title={kept ? 'weave the panes by this run' : 'no Exercise kept for it (runner_sweep --exercise)'} disabled={!kept}
                        onclick={() => run(`:pane weave ${b}`)}>{kept ? '⇄ ' : ''}{b}</button>{/each}</div>{/if}
            </div>
        {/if}
    </div>
    <section>
        <b>Exercise</b> <small>— what each Book's run called, measured (runner_sweep --exercise) — press one for declared vs measured</small>
        {#if view.exercise.length}
            <ul class="ex">
                {#each view.exercise as x (x.book)}<li><button type="button" class="wv" class:on={view.weave?.Weave === x.book} title="colour the wires between the panes by what this Book's run called"
                    onclick={() => run(view.weave?.Weave === x.book ? ':pane weave off' : `:pane weave ${x.book}`)}>⇄</button> <a href="#join" title="what this Book's run called, against what the code declares (lagoon join --book)"
                    onclick={(e) => { e.preventDefault(); const q = `:lagoon join --book=${x.book}`; line = q; run(q) }}>{x.book}</a> <small>{x.flows} flows</small></li>{/each}
            </ul>
        {:else}<div class="none">no Book measured yet</div>{/if}
    </section>
    <section>
        <form onsubmit={(e) => { e.preventDefault(); run() }}>
            <input bind:value={line} spellcheck="false" placeholder=":verb args" />
            <button disabled={busy}>{busy ? '…' : 'run'}</button>
        </form>
        <div class="cells">
            {#each own as c (c.name)}
                <div class="cell own" title="things to try — written in {c.name}.g's own header"><b>{stem_glyph(c.name)} {c.name} — things to try</b>
                    {#each c.qs as q}<button type="button" class="q" disabled={busy} onclick={() => { line = q; run(q) }}>{q}</button>{/each}</div>
            {/each}
            {#if plays.length}
                <div class="cell play" title="creations under Ghost/Play — each runs HERE, in this tab, while a pane shows it"><b>▶ play</b>
                    {#each plays as n}<button type="button" class="q" disabled={busy} title="play {n} here — it opens seeing, the tap armed" onclick={() => { line = ':pane play ' + n; run(line) }}>{n}</button>{/each}</div>
            {/if}
            {#each CELLS.map((c) => c.k !== 'look' ? c : { ...c, qs: c.qs.map((x) => x.q === ':pane calls' || x.q === ':pane world' || x.q === ':pane data' ? { ...x, q: x.q + ' ' + (own[0]?.name ?? 'Ants') } : x) }) as c (c.k)}
                {#if c.hood}
                    <details class="cell hood"><summary title={c.tip}><b>{c.title}</b></summary>
                        {#each c.qs as x}<button type="button" class="q" disabled={busy} title={x.tip ?? ''} onclick={() => { line = x.q; run(x.q) }}>{x.q}</button>{/each}</details>
                {:else}
                    <div class="cell" title={c.tip}><b>{c.title}</b>
                        {#each c.qs as x}<button type="button" class="q" disabled={busy} title={x.tip ?? ''} onclick={() => { line = x.q; run(x.q) }}>{x.q}</button>{/each}</div>
                {/if}
            {/each}
        </div>
        {#if answer?.tapes}<div class="scrollbig"><small>{answer.q}</small><TapesFace tapes={answer.tapes} /></div>
        {:else if answer}<pre class="scrollbig" class:bad={!answer.ok}>{answer.q}
{answer.text}</pre>{/if}
    </section>
    <section>
        <input class="seek" bind:value={q} spellcheck="false" placeholder="seek — a method, a phrase, or doc:Heist for a file's shape" />
        {#if seek?.error}<div class="none">{seek.error}</div>
        {:else if seek}
            <div class="hits scrollbig">
                {#each seek.defs ?? [] as d (d.doc + d.name + d.line)}
                    <button type="button" class="hit" title="{d.doc}:{d.line}" onclick={() => hit(d.doc, d.line, d.name)}>ƒ <b>{d.name}</b>{#if d.bead} <small>◆ {d.bead}</small>{/if} <small>{d.doc}:{d.line}</small></button>
                {/each}
                {#each seek.mentions ?? [] as m (m.doc + m.line)}
                    <button type="button" class="hit" title="{m.doc}:{m.line}" onclick={() => hit(m.doc, m.line)}>¶ <small>{m.doc}:{m.line}</small></button>
                {/each}
                {#if !(seek.defs?.length || seek.mentions?.length)}<div class="none">nothing</div>{/if}
                {#if seek.defs_total > (seek.defs?.length ?? 0)}<div class="none">…{seek.defs_total - seek.defs.length} more — narrow it</div>{/if}
            </div>
        {/if}
    </section>
    {#if view.panes.length}
        <div class="slices">
            <b>slices</b>
            {#each view.slices as sl, i (sl.k)}
                <span class="slice" class:auto={sl.auto} title={sl.acts.map((t, j) => `${j}. ${t.say}${t.glance ? ' (glance)' : ''}`).join('\n') + '\n— ' + sl.docs.join('\n— ')}>
                    {#if i > 0}<button type="button" class="sx" title={sl.auto ? 'a quiet cut this — merge it back into the slice before' : 'merge into the slice before'} onclick={() => run(`:slice merge ${sl.k}`)}>⊕</button>{/if}
                    <button type="button" class="sgo" title="go back to this slice's docs — acting there branches" onclick={() => run(`:slice go ${sl.k}`)}>
                        {sl.k}{#if sl.from}<small>⑂{sl.from}</small>{/if} · {sl.acts[0]?.say ?? ''}{sl.acts.length > 1 ? ` +${sl.acts.length - 1}` : ''} <small>{sl.docs.length} doc(s){sl.fresh && sl.fresh < sl.docs.length ? ` · ${sl.fresh} new` : ''}</small>
                    </button>
                    {#if sl.acts.length > 1}<select class="sx" title="split this slice before an act" onchange={(e) => { const v = (e.target as HTMLSelectElement).value; if (v) run(`:slice split ${sl.k} ${v}`) }}>
                        <option value="">✂</option>{#each sl.acts.slice(1) as t, j}<option value={j + 1}>before {t.say}</option>{/each}</select>{/if}
                </span>
            {/each}
            <button type="button" class="sx" title="the next act begins a new slice" onclick={() => run(':slice cut')}>✂ cut</button>
        </div>
        <div class="where" title="where the open panes sit in Everything — the common frame of reference">
            <LandGlyph areas={glyph_areas} things={pane_things} onpick={to_pane} small />
        </div>
        <div class="weavebar">
            {#if view.weave}woven by <b>{view.weave.Weave}</b> ({view.weave.flows} flows){:else}no Book woven — press ⇄ by one{/if}
            · {view.wires.length} wire(s){#each Object.entries(tally) as [k, v]} · <span class="k-{k}">{v} {k}</span>{/each}
        </div>
        <section class="panes scrollbig {view.layout}" bind:this={panes_el}>
            {#each view.panes as p (p.n)}
                {#if p.calls}
                    <Cytoss n={p.n} doc={p.calls} graph={p.graph} onpick={(m) => run(`:pane open ${m} --reuse --code`)} onverb={(q) => { line = q; run(q) }} onclose={() => run(`:pane close ${p.n}`)} />
                {:else if p.data}
                    <CytossWorld H={M} n={p.n} name={p.data} world={() => M?.o?.({ A: p.data })[0]?.o?.({ w: p.data })[0] ?? null} onclose={() => run(`:pane close ${p.n}`)} />
                {:else if p.tour}
                    <LandKinds n={p.n} name={p.tour} {M} ontune={(knob, to) => run(`:tune ${knob} ${to}`)} onpoke={(who, door) => run(`:poke ${who} ${door}`)} onkind={(k) => run(`:pane kind ${k}`)} onmethod={(m) => run(`:pane open ${m} --reuse --code`)} onclose={() => run(`:pane close ${p.n}`)} />
                {:else if p.world}
                    <LandWorld n={p.n} name={p.world} {M} census={() => world_of(p.world)} kinds={view.panes.find((x) => x.play?.name === p.world)?.kinds ?? []}
                        onkind={(k) => run(`:pane kind ${k}`)} onclose={() => run(`:pane close ${p.n}`)} />
                {:else if p.find != null}
                    <LandFind n={p.n} q={p.find} within={p.within} all={p.all} text={view.panes.find((x) => x.doc === p.within && x.text)?.text ?? ''}
                        seek={seek_of} onhit={(doc, ln, m) => run(`:pane open ${doc}:${ln} --reuse --code${m ? ' --at=' + m : ''}`)}
                        onwiden={() => run(':pane widen')} onclose={() => run(`:pane close ${p.n}`)} />
                {:else if p.code}
                    <LandPane n={p.n} doc={p.doc} text={p.text} line={p.line} at={p.at} moved={p.moved} tint={tint(p.doc)} home={home(p.doc)} onclose={() => run(`:pane close ${p.n}`)}
                        onfold={() => run(`:pane fold ${p.n}`)} see={p.see} heat={p.see ? () => see_heat_of(p.see) : null} onfollow={(m) => run(`:pane open ${m} --reuse --code`)}
                        onfind={(q) => run(`:pane find ${q} --in=${p.doc}`)} onsel={on_sel}
                        play={p.play} world={p.play ? () => world_of(p.play.name) : null} kinds={p.kinds} onkind={p.play ? (k) => run(`:pane kind ${k}`) : undefined}
                        onworld={p.play ? () => run(`:pane world ${p.play.name}`) : undefined}
                        onpause={() => run(`:pane pause ${p.n}`)} onstep={() => run(`:pane step ${p.n}`)} onreset={() => run(':electrode reset')} onsee={() => run(`:pane see ${p.n}${p.see ? ' off' : ''}`)} />
                {:else}
                    <LandMember n={p.n} doc={p.doc} chain={p.chain} at={p.at} moved={p.moved} tint={tint(p.doc)} home={home(p.doc)} lit={p.lit} error={p.error}
                        focus={p.focus} glyph={glyph_areas} onreach={(m) => (typeof H?.Land_reach === 'function' ? H.Land_reach(m, p.doc) : null)}
                        onopen={(doc, m) => run(`:pane open ${doc} --reuse --at=${m}`)}
                        oncode={(m) => run(`:pane code ${p.n}${m ? ' ' + m : ''}`)} onclose={() => run(`:pane close ${p.n}`)}
                        onerupt={() => run(`:pane erupt ${p.n}`)} />
                {/if}
            {/each}
            <svg class="wires" width={svg_wh.w} height={svg_wh.h}>
                <!-- the arrow says direction: caller → callee; one marker per state, coloured as its wire -->
                <defs>{#each Object.entries(WIRE_INK) as [k, ink]}<marker id="land-arrow-{k}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="9" markerHeight="9"
                    markerUnits="userSpaceOnUse" orient="auto"><path d="M0,0 L10,5 L0,10 z" fill={ink} /></marker>{/each}</defs>
                {#each curves as c}<path d={c.d} class="w-{c.state || 'declared'}" stroke-width={c.sw} marker-end="url(#land-arrow-{c.state || 'declared'})"><title>{c.tip}</title></path>{/each}
            </svg>
        </section>
    {/if}
</div>

<style>
    .land { pointer-events: auto; font: 13px/1.4 system-ui, sans-serif; padding: 10px 14px; max-width: min(1600px, 100%); color: #cfe3d8;
        background: #0f1a16; border: 1px solid #23453a; border-radius: 8px; margin: 8px 0 }
    header { margin-bottom: 8px }
    header a { margin-left: 12px; font-size: 12px; color: #8fd3b0 }
    .jbtn { margin-left: 12px; font-size: 12px; background: #15281f; color: #bfe8d2; border: 1px solid #2a4f42; border-radius: 10px; padding: 1px 10px; cursor: pointer }
    .top { position: relative; margin-bottom: 8px }
    .map { display: flex; flex-wrap: wrap; gap: 4px 6px; align-items: center }
    .sec { font: 600 11px ui-monospace, monospace; color: #8fd3b0; margin-left: 6px }
    .sec small { font-weight: 400; opacity: .6; margin-left: 4px }
    .area { background: hsl(var(--h) 30% 14%); color: hsl(var(--h) 60% 80%); border: 1px solid hsl(var(--h) 40% 30%); border-radius: 12px;
        padding: 1px 9px; cursor: pointer; font-size: 12px }
    .area.on { background: hsl(var(--h) 40% 24%) }
    .area.aimed { box-shadow: 0 0 0 1px hsl(var(--h) 70% 60%) }
    .area small { opacity: .7 }
    .groundline { font-size: 12px; margin-top: 5px; display: flex; flex-wrap: wrap; gap: 4px; align-items: baseline }
    .gname { background: none; border: none; cursor: pointer; padding: 0 2px; color: hsl(var(--h) 60% 75%); font-size: 12px }
    .gname.mine { font-weight: 700; text-decoration: underline }
    .dim { opacity: .6 }
    .drawer { position: absolute; left: 0; right: 0; top: 100%; z-index: 20; margin-top: 4px; max-height: 55vh; overflow: auto;
        background: #0e1814; border: 1px solid hsl(var(--h) 40% 35%); border-left: 4px solid hsl(var(--h) 55% 55%); border-radius: 8px;
        padding: 8px 12px; box-shadow: 0 8px 30px #000a }
    .dh { margin-bottom: 4px } .dh .x { float: right }
    .drow { display: flex; flex-wrap: wrap; gap: 4px; align-items: baseline; margin: 4px 0; font-size: 12px }
    .drow > b { color: hsl(var(--h) 60% 75%); margin-right: 4px }
    .chip { font: 11px ui-monospace, monospace; padding: 0 6px }
    .chip.kept { color: #6fe39a }
    .drawer a { color: #8fd3b0 }
    small { opacity: .65 }
    section { margin: 8px 0 }
    .patch { position: fixed; inset: 0; width: 100vw; height: 100vh; pointer-events: none; z-index: 30 }
    .cable { fill: none; stroke-width: 2.5; opacity: .8 }
    .starting { position: sticky; top: 0; z-index: 5; margin: -2px 0 6px; padding: 4px 10px; border-radius: 6px; background: #1d3a2c; color: #d8f5e4; font: 13px ui-monospace, monospace;
        box-shadow: 0 2px 8px #0008 }
    .spin { display: inline-block; animation: spin 0.9s linear infinite }
    @keyframes spin { to { transform: rotate(360deg) } }
    .ex { columns: 3 200px; margin: 4px 0; padding-left: 18px }
    .ex a { color: #8fd3b0; text-decoration: none }
    .ex a:hover { text-decoration: underline }
    .none { opacity: .6; padding: 4px 0 }
    form { display: flex; flex-wrap: wrap; gap: 6px; align-items: center }
    input { flex: 1 1 260px; font: 12px ui-monospace, monospace; padding: 3px 6px; background: #0b1310; color: #cfe3d8; border: 1px solid #2c5547; border-radius: 4px }
    button { background: #1d3a2f; color: #cfe3d8; border: 1px solid #2c5547; border-radius: 4px; padding: 2px 8px; cursor: pointer }
    .q { font: 11px ui-monospace, monospace; opacity: .8 }
    .cells { display: flex; flex-wrap: wrap; gap: 6px; margin: 6px 0 }
    .cell { display: flex; flex-wrap: wrap; align-items: baseline; gap: 3px 4px; padding: 4px 6px; border: 1px solid #23453a; border-radius: 6px;
        background: #0f1a15; max-width: 100% }
    .cell > b, .cell summary b { font: 11px ui-monospace, monospace; color: #9fd8b8; margin-right: 4px; white-space: nowrap }
    .cell.own { border-color: #6a5a20; background: #1a170c }
    .cell.own > b { color: #f0d27a }
    .cell.play { border-color: #3f6a24; background: #121c0c }
    .cell.play > b { color: #9ff07a }
    .cell.hood { opacity: .85 }
    .cell.hood summary { cursor: pointer; list-style: none }
    .cell.hood[open] { display: flex; flex-wrap: wrap; gap: 3px 4px }
    pre { max-height: 50vh; overflow: auto; font: 11px/1.35 ui-monospace, monospace; background: #0b1310;
        padding: 6px 8px; border-radius: 6px; white-space: pre-wrap; word-break: break-word }
    pre.bad { background: #2a1414 }
    .seek { width: 100%; box-sizing: border-box; font: 12px ui-monospace, monospace; padding: 3px 6px; background: #0b1310; color: #cfe3d8;
        border: 1px solid #2c5547; border-radius: 4px }
    .hits { max-height: 30vh; overflow: auto; display: flex; flex-direction: column; margin-top: 4px }
    .hit { text-align: left; background: none; border: none; border-radius: 3px; padding: 1px 6px; font: 12px ui-monospace, monospace }
    .hit:hover { background: #1d3a2f }
    .panes { position: relative }
    .wires { position: absolute; left: 0; top: 0; pointer-events: none; overflow: visible }
    .wires > path { fill: none; opacity: .85; pointer-events: stroke }
    .w-declared { stroke: #6f9fd8; opacity: .45 !important }
    .w-ran { stroke: #6fe39a }
    .w-never { stroke: #e0a050; stroke-dasharray: 5 4 }
    .w-undeclared { stroke: #e05a8a }
    .k-ran { color: #6fe39a } .k-never { color: #e0a050 } .k-undeclared { color: #e05a8a } .k-declared { color: #6f9fd8 }
    .slices { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; font-size: 12px; margin: 6px 0 2px }
    .slice { display: inline-flex; align-items: center; gap: 2px; border: 1px solid #2c5547; border-radius: 12px; padding: 0 4px; background: #16281f }
    .slice.auto { border-style: dashed; opacity: .85 }
    .sgo { background: none; border: none; color: #cfe3d8; cursor: pointer; padding: 1px 4px; font: 11px ui-monospace, monospace }
    .sx { background: none; border: none; color: #8fd3b0; cursor: pointer; padding: 0 2px; font-size: 11px }
    select.sx { background: #16281f; border: none; color: #8fd3b0; width: 2.2em }
    .where { margin: 4px 0; padding: 4px; border: 1px solid #1d3a2f; border-radius: 6px; background: #0b1310 }
    .weavebar { font-size: 12px; opacity: .85; margin: 6px 0 4px }
    .wv { background: none; border: none; color: #8fd3b0; cursor: pointer; padding: 0 2px }
    .wv.on { color: #6fe39a; text-shadow: 0 0 6px #6fe39a }
    .panes { display: grid; gap: 8px; grid-template-columns: repeat(auto-fill, minmax(min(640px, 100%), 1fr)); grid-auto-rows: 64vh }
    .panes.row { grid-auto-flow: column; grid-template-columns: none; grid-auto-columns: minmax(min(600px, 90vw), 1fr); overflow-x: auto }
    .panes.column { grid-template-columns: 1fr; grid-auto-rows: 40vh }
</style>

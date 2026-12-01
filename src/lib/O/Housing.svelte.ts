// Housing.svelte.ts
import { keyser, objectify, REACTAP, TheC, type TheUniversal } from "$lib/Stuff.svelte";
import { Selection, type TheD, type Travel } from "$lib/Selection.svelte";
import { DirectoryListing, FileSystemHandler } from "$lib/O/Filesystem.svelte";
import { now_in_seconds_with_ms } from "$lib/Common";
import { grap, grep, tex, throttle } from "$lib/Common"
import { mount_opfs_github_nav, mount_lazy_github_nav, mount_opfs_pool_nav, mount_opfs_scratch_nav, JAMSEND_SOURCE } from "./WormholeOpfs.svelte.ts";
import { mount_origin_nav } from "./OriginNav.svelte.ts";
import { MountNav, AppTreeNav, app_tree_decision } from "./MountNav.svelte.ts";
import { APP_DATA_DIR } from "$lib/app_data_dir";
import { Dexie, liveQuery, type EntityTable } from '$lib/dexie_safe';   // dexie, or a Map when IndexedDB is dead (a private window)

// concat_chunks — join a file's reader chunks into ONE ArrayBuffer in a single linear pass.
//  Sum the sizes, allocate once, copy each chunk in at a running offset — O(total bytes).  The prior
//   chunks.reduce((a,b)=>new Uint8Array(a+b)…) re-grew AND re-copied the whole accumulated buffer PER
//    chunk, i.e. O(N²): a multi-MB track arriving in small reader chunks recopied tens of GB, burning
//     ~12s of o.set() (seen in a live profile) and OOM-fatalling the renderer mid-playback (→ SIGILL).
function concat_chunks(chunks: ArrayBuffer[]): ArrayBuffer {
    let total = 0
    for (const c of chunks) total += c.byteLength
    const out = new Uint8Array(total)
    let off = 0
    for (const c of chunks) { out.set(new Uint8Array(c), off); off += c.byteLength }
    return out.buffer
}

const V: Record<string, any> = {}
V.organise =  0  // set >0 to enable answer_calls/beliefs/organise logs
V.beliefs = 0
V.req_legs = 0   // >0 lays req** as the walk's transient level (more-legs) in organise().  PARKED
                 //  at 0: the legs were only ever read back by the migration assertion, and laying
                 //   them taxes every beat — so keep the hooks (get_scheme_level / get_next_levels /
                 //    each_fn / req_T_legs, all V.req_legs-gated, now inert) but stop paying for them
                 //     until a real consumer moves off the %req-children scan onto the walk.  Flip to
                 //      1 (and re-add a walk-vs-climb check) to resume that migration dimension.

export const ANSWER_CALLS_TICK_MS = 50
// ELECTRODE (2026-08-07) — only report a drain lag past this, so a healthy 4-50ms drain stays silent
//  and the ring is not flooded.  Set to 0 to see every item.
export const DRAIN_LAG_MS = 300
export const AMBIENT_MAIN_TICK_MS = 200
// see also reset_interval() 3600ms

// ── Beliefs-mutex wedge → the Error channel (spec/Error_channel_todo.md) ─────────────────────
//  A belief cycle that THROWS is already captured (_really_answer_calls' catch → Story_error).
//   A belief cycle that HANGS was not: it only stamped `.c.drain_why`, which nothing but the todo
//    popover reads — so the machine's WORST failure mode ("no House can drain until it settles")
//     wore its WEAKEST reporting.  Seen live 2026-08-05: `beliefs mutex held 120s by H:MusuBounce
//      think`, which silently ate a whole Book sweep — the runner looked alive the entire time,
//       exactly the "tab still looks alive" the mutex() comment warns about.
//  Past this age the holder is reported ONCE per lock episode through the same door as every other
//   error, so it particles into %Errlog, reddens the run, and shows in the run bar instead of
//    living in a popover.  Generous: a legitimate belief cycle is milliseconds, and a heavy Book
//     step is seconds — 30s is already pathological, so this never fires on a healthy run.
export const MUTEX_WEDGE_MS = 30000
// the Atime hold ring's size — enough for ~a minute of a busy room's holds
export const ATIME_RING = 512
const ATIME_WHERE_MS = 20
// atime_where — the first stack frame outside this file: "fn@File.svelte" (transformed line numbers are useless, so dropped)
function atime_where(e: Error): string {
    const frames = (e.stack ?? '').split('\n').slice(1)
        .map(line => line.match(/at (?:async )?(?:([^\s(]+) \()?.*\/([^/?:]+)(?:\?[^:]*)?:\d+/))
        .filter(m => m && !/\.(clear|UItime)$/.test(m[1] ?? '')) as RegExpMatchArray[]
    const m = frames.find(m => !m[2].startsWith('Housing.svelte')) ?? frames[0]
    return m ? `${m[1] ?? 'λ'}@${m[2]}` : '@?'
}

// ── Wormhole op retry (Wormhole_park) ────────────────────────────────────────────────────────
//  How long ONE disk/proxy op may run before we stop waiting on it and try again.  Comfortably
//   above a healthy local FSA op (microseconds) and above a relay round-trip, so a timeout means
//    something is genuinely wrong rather than merely slow.
export const WH_OP_TIMEOUT_MS = 5000
export const WH_OP_TRIES      = 4      // attempts before the caller is told it failed
export const WH_OP_RETRY_MS   = 250    // linear backoff: attempt N waits N×this
export const WH_OP_PARALLEL   = 8      // concurrent ops per queue (reads fan out; a write excludes only ITS OWN path)
export const WH_WRITE_YIELD_MS = 4000       // a write yields to waiting|running reads for up to this long, then goes anyway
export const WH_OP_WRITE_TIMEOUT_MS = 30000   // a write's overrun window.  MEASURED 2026-09-16 on the owner's box: FSA
                                              //  writes take 3–11s each (a 524KB socklog rewrite 10.8s; a 700B Aside toc
                                              //   3–5s).  Under the 5s read window a slow-but-live write was abandoned
                                              //    and RE-LAUNCHED on top of itself — two writables on one file — which
                                              //     made the next one slower still.  A write is abandoned only when hung.

// ── Technique A — the gallop: ONE axis, default ON ───────────────────────────────────────────
//  WHICH Houses gallop is the only real question, and it is answered by ONE presence-keyed opt-OUT
//   mark, c.no_gallop — Story sets it on a Run whose Book carries The/Opt/{no_gallop:1} (the
//    cadence-sensitive warming-observers, HohoTiles + HohoWaftMap).  Everything else gallops.
//     That is the end-state Perf_todo names: "under the intended universal-on end-state, no_gallop
//      is the permanent opt-out for warming-observer Books."
//  GALLOP_DISARM below is an ESCAPE HATCH, not a second axis: it kills the technique dead for a
//   perf A/B arm (scripts/perf_ab.mjs — edit + HMR between arms) or to bisect a regression.  It is
//    never how you configure which Houses gallop.
//
//  WHY THIS IS SPELT OUT.  Until 2026-08-04 the gate was `V.gallop && this.c.gallop` — TWO
//   enable-gates ANDed, of two entirely different kinds: a per-House opt-in (real policy) and an
//    experiment switch that lived in `V`, the debug-VERBOSITY namespace where every member is
//     0-means-quiet by convention (V.organise, V.beliefs, V.req_legs).  A behaviour feature parked
//      in the debug drawer inherited the drawer's default.  So Technique A shipped to main on
//       2026-07-08 — measured -13/-14%, fleet-verified 46/65 green armed, its two caused-reds
//        resolved via The/Opt, declared "pull-ready" — and was INERT for a month, because
//         `V.gallop = 0` is indistinguishable from the resting state of a debug log level.
//   Two lessons, both cheap: an enable-gate that defaults OFF makes "shipped" and "doing nothing"
//    look identical, so a kill switch defaults ARMED and says so; and a feature flag never lives in
//     a namespace whose convention is that everything in it is off.
//   The tell we HAD and didn't read: a standing todo of 8-11 on the editor — above GALLOP_DEPTH,
//    i.e. past the engage-NOW fast path — with the gallop trace never once firing.
export const GALLOP_DISARM = false

// Technique A — gallop-tighten (Story_future_directions.md §3; Perf_todo.md re-rank #A).
//  When H.todo is OCCUPIED at gate after gate the machine is visibly mid-settle, and the
//   50 ms drain gate between items is pure imposed latency (~49% of a measured HohoFlush
//    step — Perf_todo status 2026-07-07pm).  MEASURED queue shape (HohoFlush step 1): a
//     settle is a serial DRIP — each hop posts the next at UItime, so depth stays ~1 and
//      a standing-depth trigger never fires; the §3 "20-40 deep" sketch is the occupancy
//       integrated over time, not a standing pile.  So the trigger is sustained OCCUPANCY
//        (an item waiting at GALLOP_SUSTAIN consecutive drain gates), with standing depth
//         ≥ GALLOP_DEPTH as an engage-now fast path.  Any House not marked c.no_gallop
//          (universal-on; Story marks a Run only when its Book carries
//           The/Opt/{no_gallop:1}) drains such a settle at GALLOP_TICK_MS instead,
//            relaxing back the moment the todo runs dry.  Each item still runs in its own
//             macrotask under the beliefs mutex, so i_elvisto's UItime targeting lands
//              between items and paint gets its opportunities — correctness rides the
//               mutex and the one-pass-later deferral, never the gate length (§3 "the two
//                things in the drain, kept apart").  The step-snap is unaffected:
//                 quiescence is a trailing-edge timeout (poll_step), so the snap moves
//                  earlier, not different.
export const GALLOP_TICK_MS = 4        // near-greedy; ≈ the browser's nested-timer clamp floor
export const GALLOP_DEPTH = 6          // standing depth at/above here = engage NOW (fast path)
export const GALLOP_SUSTAIN = 4        // consecutive occupied gates (~200 ms at the 50 ms gate) to engage
                                       //  (2 was A/B'd 2026-07-07: no win — HohoFlush noise-identical,
                                       //   MusuGlide worse/bimodal.  4 is measured-best AND more cautious.)
export const GALLOP_BUDGET_MS = 400    // max tightened burst; then one full-gate breather (clip)

type CMatrix = Array<{ C: TheC, version: number }>
interface StuffingEntry {
    path: string
    C: TheC
    handler: () => void
    last_matrix: CMatrix  // empty [] on registration forces first check to fire
}

//#region Dexie

interface HouseRow {
    name: string
    json: string
}

export const db = new Dexie('housing') as Dexie & {
    House: EntityTable<HouseRow, 'name'>
}

db.version(2).stores({
    House:  'name, json',
    Street: null,
    Handle: 'name',         
})

//#endregion

//#region organise_scheme

// The base scheme drives Selection.process() depth by depth:
//   depth 0: House itself  (is_inst — House is its own instance)
//   depth 1: A particles   -> find {A:1}
//   depth 2: w particles   -> find {w:1}  scheme_haver: may host %scheme/%lematch
//   depth 3: req particles -> find {req:1}  (the transient level; self-recursive)
// Beyond depth 2, w/%scheme/%lematch particles extend the walk.
// Any other node that wants to host sub-schemes can stamp scheme_haver:1 on its
//   returned level descriptor (or carry it in a %lematch's sc).
//
// No class-based instance spawning here — Housing instances are created by the
//   ghost code that needs them (typically via H.post_do(...) or inline when
//   already inside the beliefs mutex). %scheme/%lematch still serves to extend
//   the walker into deeper particle layouts (Peering, Pier, …) so they appear
//   in the snap and are visible to organise(); see Selection.process and
//   get_next_levels for the trickle-down mechanic.
const organise_scheme = [
    { ark: 'H', is_inst: true },
    { ark: 'A', sc_has: { A: 1 } },
    { ark: 'w', sc_has: { w: 1 }, scheme_haver: 1 },
    // the loose fourth level is req — the transient level under a w (was 'r',
    //  always a placeholder for req; named req now for identifiability).
    { ark: 'req', sc_has: { req: 1 } },
]

// A in A — an A wearing %TheABelieves brings the As standing in it into the beliefs walk (owner, 2026-10-30): below it an A is an
//  A-level and its w a w-level, by their MARKS, at any depth — so H:Desk/A:Desk/A:Story/w:Story is thought like H/A/w.  Unmarked,
//   nothing changes: an A in an A stays out of the walk as before, and the A** ponds stay TheA_run's alone (their tanks must never
//    be thought ambiently).  Ledger: Atheory_design.md §2.
const A_LEVEL = organise_scheme[1]
const W_LEVEL = organise_scheme[2]
// ATTENTION BY MARK (AtheoryNexus_todo §3.2, 2026-11-02): a holder says which loop the As standing in it attend.
//  %TheAAttend:think — %TheABelieves is its first spelling, still read — gives them all four legs: thought (the walk), pumped
//   (reqdo_sweep), findable (_A_near), watched (enroll_watched).  %TheAAttend:run gives them only findable and watched: they move
//    by pulse (Theory TheA_attend_runs), never thought or pumped.
const attends = (n: any): 'think' | 'run' | null =>
    n?.o?.({ TheAAttend: 'run' })?.length ? 'run'
        : (n?.o?.({ TheAAttend: 'think' })?.length || n?.o?.({ TheABelieves: 1 })?.length) ? 'think' : null
const believes = (n: any): boolean => attends(n) === 'think'

//#endregion

//#region Housing

abstract class Housing extends TheC {
    // the %w:name or %A:name
    name: string

    // event stream — host $effect watches this
    // items are raw elvis TheC particles (not %elvis:do wrappers)
    todo: TheC[] = $state([])
    todo_version: number = $state(1)

    // Housing may involve startup methods and stuff
    started = $state(false)

    // upward link: Work -> Agency -> House
    up?: Housing
    
    // true while the beliefs mutex is held — gates UI reactivity
    // < GOING, real UItime/Atime separation is via watched
    believing = $state(false)

    stopped = false
    _hangup_cbs: Array<() => void> = []
    on_hangup(cb: () => void) { this._hangup_cbs.push(cb) }
    stop() {
        this.stopped = true
        this.#cleanup()
        for (const cb of this._hangup_cbs) {
            try { cb() } catch(e) { console.error('on_hangup cb threw:', e) }
        }
    }


    #cleanup: () => void
    destroy() { this.#cleanup() }
    constructor(opt: TheUniversal) {
        super({ sc: {} })
        Object.assign(this, opt)
        if (this.name == null) throw `!name`
        this.#cleanup = $effect.root(() => {
            this.start()
        })
    }

    declare start: Function

    // -------------------------------------------------------------------------
    // start_checks: return array of boolean|null readiness opinions.
    // null = this layer has no opinion (ignored).
    // Override in subclasses: return [...super.start_checks(), your_check]
    // -------------------------------------------------------------------------
    start_checks(): (boolean | null)[] {
        return []
    }

    _all_checks_pass(): boolean {
        const checks = this.start_checks().filter(c => c !== null) as boolean[]
        return checks.length > 0 && checks.every(Boolean)
    }

    // `who` names the holder for the wedge readout — free-form, e.g. "H:Editron think Lies/Lies".
    //  EVERY House drains under the TOP House's single beliefs mutex, and all_clear() awaits it, so
    //   one `fn` that never settles freezes the whole machine: no House drains, no UItime lands, and
    //    the tab still looks alive because the socket stamps ride off-think (Lies_deliver_soon).  That
    //     state used to be entirely UNOBSERVABLE — no holder, no age, no alarm, and `trace('wait')`
    //      only records when trace_log happens to be enabled.  So stamp WHO and SINCE WHEN, always.
    //  Pure `.c` (never encoded, never snapped) and two assignments per lock — safe on this hot path.
    //  THE HOLD RING (Atheory_design open item 3, 2026-10-29): every `beliefs` hold also lands one row
    //   {who, wait, held, at} in a fixed ring on this House's .c — off-snap, two clock reads + one slot write per
    //    hold.  `wait` spans first arrival to lock (re-waits included), so a queued UItime shows its queue.
    //     Read it with atime_holds() / the `atime` verb (LiesFunk verbs_Lies).
    //  `where` (an unthrown Error from an unnamed UItime) is only read for a hold over ATIME_WHERE_MS — V8 formats lazily.
    async mutex(label: string, fn: () => Promise<void>, who = '', where?: Error, _came?: number): Promise<void> {
        const key = `_mutex_${label}`
        const came = _came ?? (label === 'beliefs' ? performance.now() : 0)
        if (this.c[key]) {
            this.trace('wait', label)
            await this.c[key]
            return this.mutex(label, fn, who, where, came)
        }
        let release: () => void
        this.c[key] = new Promise(r => release = r)
        this.c[`${key}_at`]  = Date.now()
        this.c[`${key}_who`] = who
        if (label === 'beliefs') this.believing = true
        this.trace('lock', label)
        const locked = came ? performance.now() : 0
        if (came) this.c.atime_parts = null
        try {
            await fn()
        } finally {
            delete this.c[key]
            delete this.c[`${key}_at`]
            delete this.c[`${key}_who`]
            if (came) {
                const held = performance.now() - locked
                this.atime_note(where && held > ATIME_WHERE_MS ? `${who} ${atime_where(where)}` : who, locked - came, held, this.c.atime_parts)
            }
            release!()
            if (label === 'beliefs') this.believing = false
            this.trace('unlock', label)
        }
    }
    // atime_note — one hold into the ring.  Slots are reused objects, so a steady machine allocates nothing here.
    //  `parts` splits a think's hold by the w it visited (atime_part, from attend), so the board can say which w woke.
    atime_note(who: string, wait: number, held: number, parts?: Record<string, number> | null) {
        let r = this.c.atime_ring as { n: number, rows: { who: string, wait: number, held: number, at: number, parts?: Record<string, number> | null }[] } | undefined
        if (!r) r = this.c.atime_ring = { n: 0, rows: [] }
        const i = r.n++ % ATIME_RING
        const row = r.rows[i] ?? (r.rows[i] = { who: '', wait: 0, held: 0, at: 0 })
        row.who = who; row.wait = wait; row.held = held; row.at = Date.now(); row.parts = parts
        this.c.atime_parts = null
    }
    // atime_part — charge `ms` of the current beliefs hold to `of` (e.g. "A:Lies/w:Lies"); kept on the TOP House.
    atime_part(of: string, ms: number) {
        const top = this.top_House() as any
        const parts = top.c.atime_parts ?? (top.c.atime_parts = {})
        parts[of] = (parts[of] ?? 0) + ms
    }
    // atime_holds — the ring's rows, oldest first, optionally only the last `since_ms`.  Ask the TOP House.
    atime_holds(since_ms = 0): { who: string, wait: number, held: number, at: number }[] {
        const r = this.c.atime_ring as { n: number, rows: any[] } | undefined
        if (!r) return []
        const len = Math.min(r.n, ATIME_RING), start = r.n - len, cut = since_ms ? Date.now() - since_ms : 0
        const out = []
        for (let k = start; k < r.n; k++) { const row = r.rows[k % ATIME_RING]; if (row.at >= cut) out.push({ ...row }) }
        return out
    }
    // atime_reduce — the hold ring reduced to shares: what woke up and how much.  The `atime` verb (LiesFunk) and
    //  TodoSpool's Atime strip both read this; ask the TOP House.
    //   `span` is wall time across the rows, so `busy` = held/span is how much of it Atime was taken.
    atime_reduce(since_ms = 0, k = 12): any {
        const rows = this.atime_holds(since_ms) as { who: string, wait: number, held: number, at: number }[]
        if (!rows.length) return { n: 0, note: 'no holds in the ring yet' }
        const span = Math.max(1, rows[rows.length - 1].at - rows[0].at + rows[0].held)
        const fold = (key: (r: any) => string) => {
            const m = new Map<string, any>()
            for (const r of rows) {
                const g = m.get(key(r)) ?? { of: key(r), n: 0, held: 0, held_max: 0, wait: 0, wait_max: 0 }
                g.n++; g.held += r.held; g.wait += r.wait
                if (r.held > g.held_max) g.held_max = r.held
                if (r.wait > g.wait_max) g.wait_max = r.wait
                m.set(g.of, g)
            }
            return [...m.values()].sort((x, y) => y.held - x.held).slice(0, k).map(g => ({ ...g,
                held: Math.round(g.held), held_max: Math.round(g.held_max), wait: Math.round(g.wait), wait_max: Math.round(g.wait_max),
                share: Math.round(1000 * g.held / span) / 10 }))
        }
        const held = rows.reduce((t, r) => t + r.held, 0)
        // the parts: each hold split by the w it visited or the watched-C handler it ran (atime_part)
        const wm = new Map<string, any>()
        for (const r of rows as any[]) for (const [of, ms] of Object.entries(r.parts ?? {}) as [string, number][]) {
            const g = wm.get(of) ?? { of, n: 0, held: 0, held_max: 0 }
            g.n++; g.held += ms; if (ms > g.held_max) g.held_max = ms
            wm.set(of, g)
        }
        const parts = [...wm.values()].sort((x, y) => y.held - x.held).slice(0, k)
            .map(g => ({ ...g, held: Math.round(g.held), held_max: Math.round(g.held_max), share: Math.round(1000 * g.held / span) / 10 }))
        return {
            n: rows.length, span_ms: Math.round(span), busy_pct: Math.round(1000 * held / span) / 10,
            houses:  fold(r => (r.who || '?').split(' ').slice(0, r.who?.startsWith('UItime') ? 2 : 1).join(' ')),
            holders: fold(r => r.who || '?'),
            parts,   // a w (House/A/w) or a watched-C handler (House/watch:k:v)
            longest: [...rows].sort((x, y) => y.held - x.held).slice(0, k).map((r: any) => ({ who: r.who, held: Math.round(r.held), wait: Math.round(r.wait), ago_ms: Date.now() - r.at,
                ...(r.parts ? { top_w: Object.entries(r.parts).sort((x: any, y: any) => y[1] - x[1]).slice(0, 3).map(([of, ms]: any) => `${of} ${Math.round(ms)}`) } : {}) })),
        }
    }
    // mutex_held — {who, ms} while the named mutex is held, else null.  The readout behind the todo
    //  popover's wedge line; ask the TOP House, that's where the beliefs mutex lives.
    mutex_held(label = 'beliefs'): { who: string, ms: number } | null {
        const at = this.c[`_mutex_${label}_at`] as number | undefined
        if (!this.c[`_mutex_${label}`] || !at) return null
        return { who: (this.c[`_mutex_${label}_who`] as string) || '?', ms: Date.now() - at }
    }

    // -------------------------------------------------------------------------
    // top_House: the mutex-holding House, so anyone can .replace() anywhere
    // -------------------------------------------------------------------------
    top_House(): House {
        let h: Housing = this
        while (h.up) h = h.up
        return h as House
    }

    // -------------------------------------------------------------------------
    // Aip_claim: the id of one standing thing (an H, an A, a w), a Dip path like 1.1.4.6 —
    //  the holder's id, then the slot it claimed there.  Kept on n.c.Aip, never snapped.
    //   The holder keeps its slot counter on its .c and never reuses a slot, so a dropped
    //    thing's id can't turn up on a stranger.  Claimed in walk order (attend, TheA_tree),
    //     so a reload that re-stands the same tree comes out with the same ids.
    //  holder: what n stands in — an A or a House for an A, the A for a w, .up for an H.
    // -------------------------------------------------------------------------
    static Aip_roots = 0
    Aip_claim(n: TheC, holder?: TheC | null): string {
        if (n.c.Aip) return n.c.Aip
        if (holder === undefined) holder = (n instanceof Housing ? n.up : n.c.up) ?? null
        if (!holder) return n.c.Aip = String(++Housing.Aip_roots)
        const base = this.Aip_claim(holder)
        holder.c.Aip_slots = (holder.c.Aip_slots ?? 0) + 1
        return n.c.Aip = `${base}.${holder.c.Aip_slots}`
    }

    // -------------------------------------------------------------------------
    // every_House: return all Houses reachable from this Housing.
    // Default: walk .up to the root House, return [that].
    // Override in eg PeeringSharing to include all peer/feature Houses.
    // -------------------------------------------------------------------------
    every_House(): House[] {
        throw "GONE?"
        let h: Housing = this
        while (h.up) h = h.up
        return [h as House]
    }

    // -------------------------------------------------------------------------
    // _house_of: the shared, NON-THROWING resolver — the House owning `target`, or null if none
    //  is stood up here.  This is the GUTS of _find_house, factored out so the optional existence
    //   check (_target_present) can reuse the exact same walk WITHOUT a throw.
    //    Housing instance → walk .up to the root House.  String → search every House up the tree
    //     for one owning A:Aname.
    // -------------------------------------------------------------------------
    _house_of(target: string | TheC | Housing): House | null {
        if (target instanceof TheC) {
            let h: any = target                       // walk w.c.up -> A.c.up -> H
            while (h.c?.up) h = h.c.up
            return (h instanceof House) ? h : null
        }
        if (target instanceof Housing) {
            let h: Housing = target
            while (h.up && !(h instanceof House)) h = h.up
            return (h instanceof House) ? h : null
        }
        return this._A_near(this, (target as string).split('/')[0])?.h ?? null
    }

    // _A_near — THE resolver for a name (spec/Atheory_design.md §1.15 "Addressing"): the A called Aname NEAREST the asker (a
    //  House, an A or a w), counted in steps through the tree — out through the As holding it, up through Houses, down into
    //   every sub-House and every A that believes the As in it.  Not the first match up the House chain: a Story's Desk asking
    //    for 'Story' gets the Story in the Desk, not the page's.  Two at the same distance is a real ambiguity — warned once per
    //     name and the first taken, as before.  Returns the A and the House that thinks it.
    //  opts (Theory's scheduler, TheA_nearest — one walk, two scopes): house keeps the walk inside that one House (no sub-Houses,
    //   none above); every walks into the As of every A, believing or not; up(A) says an A's holder (a tree read once) in place of
    //    c.up
    _A_near(from: TheC | Housing, Aname: string, opts: { house?: House, every?: boolean, up?: (A: TheC) => any } = {}): { h: House, A: TheC } | null {
        const house_above = (x: any): House | null => {
            while (x && !(x instanceof House)) x = x.up
            return x ?? null
        }
        let start: any = from
        if (!(start instanceof Housing) && start?.sc?.w != null) start = start.c.up
        const h0 = opts.house ?? (start instanceof Housing ? house_above(start) : start ? this._house_of(start) : null) ?? house_above(this)
        if (!(start instanceof Housing) && start?.sc?.A == null) start = h0
        if (!start || !h0) return null
        const seen = new Set<any>([start])
        let ring: { n: any, h: House }[] = [{ n: start, h: h0 }]
        while (ring.length) {
            const hits = ring.filter(q => !(q.n instanceof Housing) && q.n.sc.A === Aname)
            if (hits.length) {
                if (hits.length > 1) this._A_near_ambiguous(Aname, hits.length)
                return { h: hits[0].h, A: hits[0].n }
            }
            const next: { n: any, h: House }[] = []
            const go = (n: any, h: House | null) => {
                if (n && h && !seen.has(n)) {
                    seen.add(n)
                    next.push({ n, h })
                }
            }
            for (const { n, h } of ring) {
                if (n instanceof House) {
                    for (const A of n.o({ A: 1 }) as TheC[]) go(A, n)
                    if (opts.house) continue
                    for (const sub of (n.subHouses?.ob({}) ?? []) as House[]) go(sub, sub)
                    const up = house_above(n.up)
                    go(up, up)
                }
                else {
                    if (opts.every || attends(n)) for (const B of n.o({ A: 1 }) as TheC[]) go(B, h)
                    // its holder: an A it stands in, or its House (attend keeps A.c.up the holder; unset, the House it was met in)
                    const up = opts.up ? opts.up(n) : n.c.up
                    go(up && !(up instanceof Housing) && up.sc?.A != null ? up : h, h)
                }
            }
            ring = next
        }
        return null
    }
    _A_near_ambiguous(Aname: string, n: number) {
        const top: any = this.top_House()
        top.c.A_near_warned ||= {}
        if (top.c.A_near_warned[Aname]) return
        top.c.A_near_warned[Aname] = 1
        console.warn(`⨳ ${n} A:${Aname} stand equally near — taking the first; address it by ref`)
    }

    // _find_house: the FATAL form — guaranteed non-null.  An INSISTING caller (i_elvisto's deferred
    //  targeting) relies on that; a mis-target is a real error worth surfacing.  The OPTIONAL path never
    //   reaches here — vaguely_ponder gates on _target_present() first — so this throw only fires when
    //    someone genuinely insisted on a target that isn't there.
    _find_house(target: string | TheC | Housing): House {
        const h = this._house_of(target)
        if (!h) {
            const Aname = (typeof target === 'string') ? (target as string).split('/')[0] : target
            throw `i_elvisto: no House has A:${Aname} (target=${target})`
        }
        return h
    }

    // _target_present: NON-THROWING check — is the full A/w target actually stood up here?  Some House
    //  up the tree must own A:Aname AND (for a named A/w string) its w must be commissioned under that A.
    //   A QUESTION, not an error: returns a boolean and throws nothing (caught-ly or otherwise), so a
    //    missing target never trips devtools "pause on exceptions" nor reads as a failure in the console.
    _target_present(target: string | TheC | Housing): boolean {
        if (typeof target === 'string') {
            const [Aname, w0] = target.split('/')
            const A = this._A_near(this, Aname)?.A
            return !!A && !!A.o({ w: w0 || Aname })[0]
        }
        return !!this._house_of(target)
    }

    // ── Awo: climb the A/w path by name ─────────────────────────────────
    // Awo('Story')         → finds {A:'Story'}/{w:'Story'}, returns w
    // Awo('Story','Cyto')  → finds {A:'Story'}/{w:'Cyto'}, returns w
    // Blows up if multiple rows come out anywhere.
    Awo(Aname: string, wname?: string): TheC {
        wname ??= Aname
        const As = this.o({ A: Aname }) as TheC[]
        if (!As.length) throw `Awo: !A:${Aname}`
        if (As.length > 1) throw `Awo: ${As.length}x A:${Aname}`
        const A = As[0]
        const ws = A.o({ w: wname }) as TheC[]
        if (!ws.length) throw `Awo: !w:${wname} in A:${Aname}`
        if (ws.length > 1) throw `Awo: ${ws.length}x w:${wname} in A:${Aname}`
        return ws[0]
    }




    // misfits:

    // -------------------------------------------------------------------------
    // unwrap_lematch: strip the %lematch envelope from pat.sc.
    //   pat.sc = { lematch:1, sc_has:{match pattern}, ...rest }
    //   pat.o({lematch:1}) = child %lematch particles for the next depth
    //   Returns { sc_has, next_lematches, ...rest }.
    //   next_lematches trickles down T** so deeper nodes never re-query the tree.
    // -------------------------------------------------------------------------
    unwrap_lematch(pat: TheC): Record<string, any> {
        const { lematch: _, ...desc } = pat.sc as any
        desc.next_lematches = pat.o({ lematch: 1 }) as TheC[]
        return desc
    }

    // Match cur_n against an array of %lematch particles.
    //  Returns the first unwrapped level whose .sc_has matches, or null.
    //  Throws if any particle still uses the deprecated 'sc' key —
    //   that collides with TheC's constructor signature via _C().
    find_lematch(cur_n: TheC, lm_particles: TheC[]): Record<string, any> | null {
        for (const pat of lm_particles) {
            const lv = this.unwrap_lematch(pat)
            if ('sc' in lv) throw `%lematch particle uses deprecated key 'sc' — rename to 'sc_has'`
            if (lv.sc_has && cur_n.matches(lv.sc_has)) return lv
        }
        return null
    }

//#endregion







}





//#region StorableHousing

abstract class StorableHousing extends Housing {
    stashed: Record<string, any> = $state(undefined!)

    // burrowing accessor into stashed — mirrors Modus.imem() / Modusmem
    imem(key: string) { return new Housemem(this, [key]) }

    declare _table: EntityTable<HouseRow, 'name'>

    _last_written: string | undefined
    _saving = false

    // stash_key: the stash's Dexie row is keyed by the House's PLACE — its names from the top, '/'-joined (Mundo, Mundo/Desk,
    //  Mundo/<Book>/Desk) — not its bare name: two Desks are two places, and keyed by name they shared every stashed setting
    //   (owner 2026-11-04, the C** toggle).  The top keeps its bare name, so Mundo's stash is where it always was.  Read in
    //    the effects, after subHouse() has set .up.
    stash_key(): string {
        const names: string[] = []
        for (let h: any = this; h; h = h.up) names.unshift(h.name)
        return names.join('/')
    }

    // stashed is ready once it has loaded from Dexie (even if empty object)
    override start_checks(): (boolean | null)[] {
        return [...super.start_checks(), this.stashed != null]
    }

    override start() {
        const save = throttle(async () => {
            if (!this.stashed) return
            if (!Object.keys(this.stashed).length) return
            if (this._saving) return
            const json = JSON.stringify(this.stashed)
            // THE DURABILITY ACK (Persistence_todo §5.3, 2026-08-21): `stash_durable_at` is the
            //  moment the stash content was last KNOWN to be on disk — stamped after a landed put,
            //   and on the dedup path too (content identical to the last write IS durable; saying
            //    otherwise would leave the ack lying "settling…" after an idempotent settle).
            //  Runtime `.c` only — the ack describes THIS process's knowledge and dies with it.
            if (json === this._last_written) { (this.c as any).stash_durable_at = Date.now(); return }
            this._saving = true
            ;(this.c as any).stash_saving = 1
            this._last_written = json
            try {
                await this._table.put({ name: this.stash_key(), json })
                ;(this.c as any).stash_durable_at = Date.now()
            } finally {
                this._saving = false
                delete (this.c as any).stash_saving
            }
        }, AMBIENT_MAIN_TICK_MS)

        $effect(() => {
            if (!this.stashed || !Object.keys(this.stashed).length) return
            // Deep-read the whole thing so this effect re-runs on ANY nested change — not only a key
            //  add/remove.  Object.keys alone missed a value OVERWRITE (re-granting the same key, e.g.
            //   stashed.wormhole_grant = <fresh atom>), so an updated grant never re-persisted.  save()
            //    still dedups on _last_written, so the extra stringify is cheap and idempotent.
            void JSON.stringify(this.stashed)
            save()
        })

        $effect(() => {
            const key = this.stash_key()
            const sub = liveQuery(
                () => this._table.get(key)
            ).subscribe({
                next: async (row) => {
                    if (!row) {
                        // a place with no row yet: adopt what the old name-keyed row held, once (it is copied, and the next save
                        //  writes it under the place)
                        const old = !this.stashed && key !== this.name ? await this._table.get(this.name).catch(() => null) : null
                        if (!this.stashed) { this.stashed = old?.json ? JSON.parse(old.json) : {} }
                        return
                    }
                    const incoming = row.json
                    if (incoming === this._last_written) {
                        if (!this.stashed) { this.stashed = JSON.parse(incoming) }
                        return
                    }
                    const parsed = JSON.parse(incoming)
                    if (!this.stashed) {
                        this.stashed = parsed
                    } else {
                        this._last_written = incoming
                        this.stashed = parsed
                    }
                },
                error: (err) => {
                    console.error(`liveQuery ${this.constructor.name}:${key}`, err)
                    if (!this.stashed) { this.stashed = {} }
                }
            })
            return () => sub.unsubscribe()
        })
    }
}

// Path-burrowing accessor into House.stashed — mirrors Modus.imem() / Modusmem.
// imem('foo').further('bar').get('x')  reads  H.stashed.foo.bar.x
// imem('foo').set('x', v)             writes H.stashed.foo.x = v
export class Housemem {
    H: StorableHousing
    keys: string[]
    constructor(H: StorableHousing, keys: string[]) { this.H = H; this.keys = keys }
    further(key: string) { return new Housemem(this.H, [...this.keys, key]) }
    get path(): string { return this.keys.join('/') }
    get(key: string) {
        let here: any = this.H.stashed
        if (!here) return undefined
        for (const k of this.keys) {
            if (!Object.hasOwn(here, k)) return null
            here = here[k]
        }
        return here?.[key]
    }
    set(key: string, value: any) {
        let here: any = this.H.stashed
        if (!here) return
        for (const k of this.keys) {
            here[k] ??= {}
            here = here[k]
        }
        here[key] = value
        this.H.stashed.version = ((this.H.stashed.version as number) ?? 0) + 1
    }
}

//#endregion
//#region House

export interface TraceEvent {
    t: number      // performance.now()
    kind: string   // see call sites below
    tag?: string
}
export class House extends StorableHousing {
    _table = db.House

    // Se is stable across beliefs() cycles — holds D** identity continuity
    Se = new Selection()

    // possibly storable determinism for prandle()
    prng?: number[]

    // prandle: deterministic prng — picks whole numbers 0..(n||1).  The stream
    //  lives on this.prng, so each House is its own determinism context.
    prandle(n: number): number {
        let [a, b, c, d] = this.prng = this.prng || [1, 2, 3, 4]
        const t = b << 9
        c ^= a; d ^= b; b ^= c; a ^= d; c ^= t
        d = (d << 11) | (d >>> 21)
        this.prng = [a, b, c, d]
        const r = (Math.imul(b, 5) >>> 0) / 4294967296  // the ** part
        return Math.floor(r * n)
    }

    // null until Ghost.svelte shim calls eatfunc — gates _really_answer_calls
    ghosts: Record<string, Function> | null = $state(null)
    // which file each eaten method came from: method name → that file's Ghostmeta_* name.  Every eatfunc hash
    //  is one compiled .g and carries exactly one Ghostmeta_*, so ghostsHaunt can say where each method came
    //   from; H.ghosts alone is flat and can't.  Atheory reads it to stand an A's code as layers
    //    (Ghost/A/Theory.g, spec/Atheory_todo.md §0.2).  Kept on the top House only; plain, not $state.
    ghost_origin: Record<string, string> = {}
    // each file's CURRENT method list: Ghostmeta_* name → the methods its latest hash carried.  Replaced whole on every
    //  re-haunt, so a method deleted from a file leaves it, and a method two files define shows up in both lists — a
    //   clobber is current state (Theory.g reads it as %TheAClobber), not a log that only grows.
    ghost_files: Record<string, string[]> = {}
    // each file's arrived versions: Ghostmeta_* name → dige → the whole hash that dige came as (the newest 8).
    //  Lets an A run the version its %TheALayer names while a newer one is merged flat (Theory.g TheA_as).
    ghost_versions: Record<string, Record<string, Record<string, Function>>> = {}
    // files loaded kept aside (ghost_aside): Ghostmeta_* name → the dige last kept.  Never merged onto a House.
    ghost_aside_dige: Record<string, string> = {}

    // ghosts must have arrived before we are truly started
    override start_checks(): (boolean | null)[] {
        return [...super.start_checks(), this.ghosts !== null]
    }

    constructor(opt: TheUniversal) {
        super(opt)
        this.sc.H = this.name
        this.c.ip ??= '1'
        this.c.ip_i = 0
    }

    // StorableHousing.start() wires the Dexie $effects; we call super to keep that.
    // The readiness $effect lives in the constructor so Svelte owns it correctly.
    override start() {
        super.start()
        // $effect.root from Housing
        $effect(() => {
            if (this.todo_version) this.answer_calls()
        })
        $effect(() => {
            if (!this.started && this._all_checks_pass()) this.started = true
        })
        this.start_watched_C_effect()
        // 3s heartbeat: scan Stuffings even when no think() fired recently.
        // catches the startup case and any missed-bump edge cases.
        const stuffing_heartbeat = setInterval(() => { this.check_stuffings() }, 3000)
        this.on_hangup(() => clearInterval(stuffing_heartbeat))
    }
    override stop() {
        super.stop()
        // propagate hangup down the tree
        for (const sub of this.subHouses.ob({}) as House[]) sub.stop()
    }

    trace_log: TraceEvent[] | null = null   // null = noop

    // trace: push a TraceEvent and return a setter for late-binding the tag.
    //   The returned fn mutates ev.tag in place — valid until trace_drain(),
    //   since the log array holds object refs.  Caller discards the setter
    //   when the whole tag is known up-front; use it when async work resolves:
    //     const t = H.trace('De', `req:register — hasOpen:${x}`)
    //     if (x) { drq.finish(req); t('→ finished') }
    trace(kind: string, tag?: string): (extra: string) => void {
        if (!this.trace_log) return () => {}
        const ev: TraceEvent = { t: performance.now(), kind, tag }
        this.trace_log.push(ev)
        return (extra: string) => { ev.tag = ev.tag ? ev.tag + ' ' + extra : extra }
    }
    trace_drain(): TraceEvent[] {
        const log = this.trace_log ?? []
        this.trace_log = []
        return log
    }
    trace_enable() { this.trace_log ??= [] }

    // tlog: timestamped console.log for the run/compile/channel pipeline.  Prefixes the
    //   seconds-within-the-current-minute to 3dp (ms) — e.g. "23.456 ▶ rungo…" — so a slow
    //   "flonk" to runtime is legible in the console at a glance: read down the column and
    //   the gaps are where the time went.  Performance lines only; not general logging.
    tlog(msg: string) {
        console.log(`${((Date.now() % 60000) / 1000).toFixed(3).padStart(6, '0')} ${msg}`)
    }

    // all H** from here down
    get all_House(): House[] {
        let more = (H) => {
            let N = []
            for (let oH of H.subHouses.ob({}) as House[]) {
                N.push(...more(oH))
            }
            return [H,...N]
        }
        return more(this)
    }

    // every house anywhere (H^^**)
    override every_House(): House[] {
        let h: Housing = this
        while (h.up) h = h.up
        return (h as House).all_House
    }

    async eatfunc(hash) {
        // merge and push to all known Houses
        this.ghostsHaunt(hash)

        // on_code_change — an OPTIONAL per-ghost HMR seam: any ghost may define it to react to
        //  fresh code landing (none do today).  The guaranteed reactions live in ghostsHaunt;
        //   this is the open hook for whatever else wants to know.  No-op while undefined.
        await this.on_code_change?.()
    }

    // merge new code into every H.*, from a ghost doing onMount|HMR
    ghostsHaunt(hash: Record<string, Function>) {
        // merge into H.ghosts
        this.ghosts = { ...(this.ghosts ?? {}), ...hash }
        // note which file these came from (a hash without a Ghostmeta_* is a hand-written ghost: no origin)
        const meta = this.ghost_keep(hash)
        if (meta) {
            const top = this.top_House() as House
            const methods = Object.keys(hash).filter(k => k !== meta)
            top.ghost_files[meta] = methods
            for (const k of methods) top.ghost_origin[k] = meta
        }
        // merge that into everything
        // every House's table too, not just its methods: subHouse copies its parent's `ghosts`, so a House born later under one
        //  that predates this load would miss it (a Book's Grounds land after its Run House exists — H:Desk was born without Theory)
        for (const h of this.all_House) {
            h.ghosts = this.ghosts
            Object.assign(h, this.ghosts)
        }
        // CodePush: tell Atheory which file just arrived, so the As that hold it hear (Ghost/A/Theory.g TheA_code_push;
        //  spec/Atheory_design.md §2).  No-op until Theory.g is loaded, and for a hand-written ghost (no Ghostmeta_*).
        if (meta) (this as any).TheA_code_push?.(meta)
        // this.tlog(`Got ghostsHaunt`)
        // Every haunt is an HMR (or initial mount): fresh code + its Ghostmeta dige is now live.
        //  Run the guaranteed reaction here, in the core path, rather than behind the optional
        //   on_code_change hook — a parked %req:run_intent must re-check the moment its version
        //    lands.  Deposited by LiesLies; ?.() guards the pre-deposit boot window.  Its work
        //     goes through feebly_ponder (Runtime-gated), so the initial mount-wave never storms.
        ;(this as any).Ghost_version_checkin?.()
    }

    // ghost_keep — keep a compiled file's methods as a VERSION, by its dige, so an A can go on running the version it holds
    //  after a newer one lands flat (Theory.g TheA_as).  The newest few per file; plain, not $state.  Returns the file's
    //   Ghostmeta_* name, or undefined for a hand-written ghost (no Ghostmeta_*: nothing to key it by).
    ghost_keep(hash: Record<string, Function>): string | undefined {
        const meta = Object.keys(hash).find(k => k.startsWith('Ghostmeta_'))
        if (!meta) return undefined
        const top = this.top_House() as House
        const dige = String(hash[meta]?.() ?? '')
        const vs = top.ghost_versions[meta] ??= {}
        delete vs[dige]
        vs[dige] = hash
        const keys = Object.keys(vs)
        for (const k of keys.slice(0, Math.max(0, keys.length - 8))) delete vs[k]
        return meta
    }

    // ghost_aside — a compiled file loaded KEPT ASIDE (spec/AtheoryStory_todo.md §1 "One tab"): its methods are kept as a
    //  version and Theory hears it arrived, but nothing is merged onto any House — the code is reachable only through an A
    //   that holds it (TheA_as).  So a second Story can stand in a tab whose House runs the first.  ghost_aside_dige says
    //    what was last kept aside per file (TheA_loaded reads it when the House has no flat copy).
    ghost_aside(hash: Record<string, Function>) {
        const meta = this.ghost_keep(hash)
        if (!meta) return
        const top = this.top_House() as House
        top.ghost_aside_dige[meta] = String(hash[meta]?.() ?? '')
        ;(this as any).TheA_code_push?.(meta)
    }

    // -------------------------------------------------------------------------
    // subHouse: spawn a named child House, register it (as itself, no inst wrapper),
    // share ghosts immediately.
    // -------------------------------------------------------------------------
    subHouse(name: string): House {
        if (!this.ghosts) throw `subHouse(${name}): H.ghosts not ready yet`
        const existing = this.o({ H: name })[0] as House | undefined
        if (existing) return existing
        const sub = new House({ name })
        sub.up = this
        sub.c.ip = `${this.c.ip}_${++this.c.ip_i}`
        sub.ghosts = this.ghosts
        Object.assign(sub, this.ghosts)
        this.i(sub)
        const wa = this.oai_enroll(this, { watched: 'subHouses' })
        wa.i(sub)
        return sub
    }

//#endregion
//#region elvis

    // i_elvistwo: post an elvis to whichever House owns the target A.
    //  with the first arg being the w|A|H we are coming from
    i_elvistwo(source:TheC|Housing, target: string | TheC | Housing, method: string, extra: Partial<TheUniversal> = {}) {
        // this should be able to become target later
        extra.sourceHousing = source
        return this.i_elvisto(target,method,extra)
    }
    // -------------------------------------------------------------------------
    // i_elvisto: post an elvis to whichever House owns the target A.
    // target: string 'AgencyName/workName' | 'AgencyName', or a Housing instance
    //   — if a Housing instance, walks .up to find the root House and injects there.
    // method: the method name to call on the target instance
    // extra:  any extra sc to attach to the elvis particle
    // Returns e immediately; targeting resolves async.
    i_elvisto(target: string | TheC | Housing, method: string, extra: Partial<TheUniversal> = {}): TheC {
        const Aw = typeof target === 'string' ? (
                target.includes('/') ? target : target + '/' + target
            )
            : target instanceof TheC ? (
                `${(target.c.up as TheC)?.sc.A ?? ''}/${target.sc.w ?? target.sc.A ?? ''}`.replace(/^\//, '')
            )
            : (target as Housing).name

        // e is real now — callers can attach to e.c.* immediately,
        // but e is not yet in any todo queue.
        const e = new TheC({ c: {}, sc: { elvis: method, Aw, ...extra } })

        // ref targeting (e%target): a req is reached by its object handle below w,
        //  not by the Aw string.  Only reqs get this — w/A targets stay Aw-routed,
        //  so existing elvis is unchanged.  attend delivers a targeted e straight
        //  to the ref (see _deliver_targeted).
        if (target instanceof TheC && (target as TheC).sc.req != null) e.c.target = target

        // targeting: deferred to UItime so it never races a beliefs cycle.
        // The promise is stored on e.c so callers who need sequencing can await it.
        //  The A is resolved ONCE, here, to a ref (e%to_A, and e%to_w for a w sent to by its handle): a name by nearness from
        //   this House (_A_near), a w or A by its holder chain — and the walk then matches that A by identity, never by name
        //    again (spec/Atheory_design.md §1.15 "Addressing")
        e.c.targeting = this.clear(async () => {
            const to = this._A_to(target)
            const h = to?.h ?? this._find_house(target)
            if (to) {
                e.c.to_A = to.A
                if (to.w) e.c.to_w = to.w
            }
            h._expand_Aw(e)
            h._push_todo(e)
        })

        // If the deferred targeting can't resolve — the target ghost/world isn't stood up in this context —
        //  do NOT rethrow.  A fire-and-forget rethrow becomes an UNHANDLED REJECTION, and with devtools
        //   "pause on exceptions" it PAUSES the tab and halts the editor's compile loop (the "no House has
        //    A:Cyto froze everything" wedge).  Log loudly (named) instead.  An OPTIONAL poke must check its
        //     target UPFRONT via vaguely_ponder so it never spawns a doomed elvis here in the first place;
        //      a caller that MUST sequence can `await e.c.targeting` and take the throw at its own seam.
        ;(e.c.targeting as Promise<void>).catch(err => {
            console.error(`⨳ i_elvisto could not target ${Aw}·${method} — ${err}`)
            // also ring it (Story_error) — a mis-target that only console.errors is invisible over the
            //  CLI, and a swallowed resetStory IS the begun-wedge (2026-07-30): make it readable remotely.
            ;(this as any).Story_error?.('error', 'elvisto', `${Aw}·${method} — ${err}`)
        })

        return e
    }

    // _A_to — where an elvis goes, as refs: { h, A, w? }.  A w or an A by its handle (its holder chain up to the House — attend
    //  keeps it); a name by nearness (_A_near).  Null for a req (e%target) or a House, and for a handle not yet in a tree
    _A_to(target: string | TheC | Housing): { h: House, A: TheC, w?: TheC } | null {
        if (target instanceof Housing) return null
        if (typeof target === 'string') return this._A_near(this, target.split('/')[0])
        if (target.sc.req != null) return null
        const w = target.sc.w != null ? target : undefined
        const A = w ? w.c.up as TheC | undefined : target
        if (!A || A.sc?.A == null) return null
        const h = this._house_of(A)
        return h ? { h, A, w } : null
    }

    // vaguely_ponder: a best-effort cross-ghost poke that fires ONLY if the target A/w is actually stood
    //   up here — else it GIVES UP cleanly, spawning NO elvis at all.  We're pinning together a distributed
    //   mind: keep the other side in sync, but we've no idea whether it even exists in this context (a
    //   runner with no editor, a sibling glass instead of Cyto, a view torn down since — Lies telling Lang
    //   the cursor moved, Storui seeking a glass that isn't commissioned).  Gate on _target_present() — a
    //   plain boolean question — so nothing throws (caught-ly or otherwise) and no doomed elvis is ever
    //   spawned.  Returns the elvis if it fired, else null.  (Was feebly_i_elvisto — renamed 2026-07-29.)
    vaguely_ponder(target: string | TheC | Housing, method: string, extra: Partial<TheUniversal> = {}): TheC | null {
        if (!this._target_present(target)) return null   // not stood up here → give up, spawn no elvis
        return this.i_elvisto(target, method, extra)
    }

    // -------------------------------------------------------------------------
    // i_elvis / _i_elvis: derive target from w's own A/w address, call i_elvisto().
    // -------------------------------------------------------------------------
    i_elvis(w: TheC, type: string, extra: Partial<TheUniversal> = {}) {
        return this._i_elvis(w, type, extra)
    }

    _i_elvis(w: TheC, type: string, extra: Partial<TheUniversal> = {}) {
        const target = (extra.Aw as string) ?? `${w.sc.A ?? ''}/${w.sc.w ?? ''}`.replace(/^\//, '')
        const { Aw: _drop, ...rest } = extra
        this.i_elvistwo(w, target, type, { ...rest })
    }

    // -------------------------------------------------------------------------
    // o_elvis / _o_elvis: declare and consume a typed elvis inside a worker method.
    // Usage inside any w:Foo method:
    //   async Foo(A: TheC, w: TheC, e?: TheC) {
    //       for (const ev of this.o_elvis(w, 'doThing')) {
    //           await this.handle_thing(w, ev.sc.payload)
    //       }
    //       // … ambient work …
    //   }
    // Two effects:
    //   1. Stamps w/{o_elvis:'doThing'} so _Aw_think knows this method handles
    //      that elvis type directly — rather than dispatching to H.doThing
    //   2. Returns [e] if the current tick's e.sc.elvis === type; else [].
    //      Maybe many at once in the future.
    // -------------------------------------------------------------------------
    o_elvis(w: TheC, type: string): TheC[] {
        return this._o_elvis(w, type)
    }

    _o_elvis(w: TheC, type: string): TheC[] {
        w.oai({ o_elvis: type })
        const e = w.c.e as TheC | undefined
        if (!e || e.sc.elvis !== type) return []
        return [e]
    }

    // a higher level, client call returns true when req%reply

    i_elvis_req(source:TheC|Housing, target: string | TheC | Housing, type: string, extra: Partial<TheUniversal> = {}) {
        const req = extra.req as TheC
        if (!req) throw `i_elvis_req: no req`
        if (req.sc.finished) return true
        if (!req.oa({ req_sent: 1 })) {
            req.i({ req_sent: 1 })
            const { req: _drop, ...rest } = extra
            this.i_elvistwo(source, target, type, { ...rest, req })
        }
        return false
    }
    o_elvis_req(w: TheC, type: string): Array<{ e: TheC; req: TheC; finish: (reply: any) => void }> {
        return this.o_elvis(w, type).map(e => {
            const req = e.sc.req as TheC
            const finish = (reply: any) => {
                req.sc.reply = reply
                req.sc.finished = 1
                this.i_elvistwo(w, e.sc.sourceHousing, 'think', { reqturn:1 })
            }
            return { e, req, finish }
        })
    }
    

//#endregion
//#region i todo

    // -------------------------------------------------------------------------
    // _push_todo: push an elvis particle onto this Housing's own root House.
    // When called via i_elvisto(), `this` is already the correct target House.
    // When called from Agency/Work internals (post_do, main),
    // `this` is a House too — so the .up walk is just a safety net.
    // -------------------------------------------------------------------------
    _push_todo(e: TheC) {
        const H = this
        // THE DOOR (AtheoryNexus_todo §3.4, slice 2, 2026-11-03): a THINK for a House whose door is shut (a Story's Run House
        //  between steps, c.runtime false) is kept as a row, not queued — main(true), ponder_now, feebly_ponder, knock and an
        //   i_elvisto(X,'think') all land here, so nothing thinks between a snap and the next step.  door_open() hands the rows
        //    to the step, whose own think delivers them.  A letter (a named method elvis) and a post_do fn still pass.
        if (H.c.runtime === false && e.sc.elvis === 'think') { H._door_keep(`${e.sc.Aw ? 'think/' + e.sc.Aw : 'think'}`, String(e.sc.Aw ?? '')); return }
        V.organise && console.log(`_push_todo e%${keyser(e.sc)} onto H:${H.name} (todo was ${H.todo.length})`)
        const tag = e.sc.fn
            ? `fn:${e.sc.see ?? '?'}`
            : `${e.sc.elvis ?? '?'}${e.sc.Aw ? '/' + e.sc.Aw : ''}`
        // +N = queue depth after this push — the gallop detector's raw signal, measurable
        H.trace('todo', `${tag} +${H.todo.length + 1}`)
        // ELECTRODE (2026-08-07) — DRAIN LAG.  A Sounditron step spends 7.2s of 7.8s between a
        //  post_do and the posted fn starting, while the whole run's belief-mutex time is 77ms
        //   (The/TimeSpool: beliefs avg=0.077, step avg=0.011).  So the time is not work, and
        //    `to_step` 3801ms ±3 across two tabs and every step says it is a TIMER — the 3.6s
        //     ambient reset_interval + the 200ms main() throttle.  That means the wakeup this
        //      push depends on (todo_version $effect → answer_calls) is being lost.  WHERE it is
        //       lost has four candidate answers with the same face, so stamp the push and
        //        snapshot the three drain counters; the deltas at shift-time fork them cleanly.
        //  `.c` only — never rides a snap, safe to leave in while we read it.
        e.c.push_t     = Date.now()
        e.c.push_calls = H._ac_calls        // answer_calls() entries — did the $effect fire at all?
        e.c.push_gated = H._ac_gated        //   …of which bounced off the answer_calls_waiting throttle
        e.c.push_tries = H._ac_tries        // _really_answer_calls() entries — did anything LOOK at the queue?
        e.c.push_tag   = tag
        // push log — record for the diagnostic UI; plain append, no reactivity needed
        H._push_log.push({ tag, t: e.c.push_t, depth: H.todo.length + 1, Aw: String(e.sc.Aw ?? ''), reqturn: !!e.sc.reqturn })
        if (H._push_log.length > 60) H._push_log.shift()
        H.todo.push(e)
        H.todo_version++
        // the drain dog (2026-11-03) was here — a 2s timer per House that drove a todo that stopped draining.  RETIRED 2026-11-04
        //  (spec/AtheoryArrive_todo.md §3): it rescued 0× over ~20 Book starts once the push drove its own drain (below), and a Desk
        //   that stops moving is now NAMED by its Arrive row's 20s stall clock (Ground.g Ground_arrive_probe) instead of guessed at
        // SELF-DRIVING (2026-11-03): a push drives the drain itself — through a microtask, never re-entering the caller's stack.
        //  It used to rest on the todo_version $effect, a signal that can be lost (the begun-wedge); a row waiting is enough now.
        //   A gate already open (answer_calls_waiting) comes back for it on its own timer, which looks at the rows (answer_calls)
        if (!H.answer_calls_waiting && H.started && !H.stopped) queueMicrotask(() => { try { H.answer_calls() } catch (er) {} })
    }
    // ELECTRODE (2026-08-07) — see _push_todo.  Plain fields, no reactivity, monotonic.
    _ac_calls = 0     // answer_calls() called (the $effect fired, or a retry/watchdog drove it)
    _ac_gated = 0     // …and returned immediately because a drain was already in its gate window
    _ac_tries = 0     // _really_answer_calls() actually ran and looked at the queue

    // push log — ring buffer of recent _push_todo calls.  Not reactive; read by the diagnostic
    //  UI (Otro's todo-pop) every 500ms.  Answers "who is generating all those think|rw_op items?"
    //  when the queue is unexpectedly busy on an idle tab.  Cap at 60 so it never grows unbounded.
    _push_log: Array<{ tag: string, t: number, depth: number, Aw: string, reqturn: boolean }> = []

    // -------------------------------------------------------------------------
    // post_do: push a fn-carrying elvis onto H.todo.
    // Does NOT call beliefs()
    // -------------------------------------------------------------------------
    // `urgent` — A HUMAN PRESS IS NOT AMBIENT WORK (the owner 2026-08-09: *"can we get the big X to
    //  fire faster... it sits there for 10s? and then when I click the cell it suddenly vanishes"*).
    //  That is the `calls≈0` fork the DRAIN LAG electrode below already names: post_do only PUSHES,
    //   and the drain depends on the `todo_version` $effect firing.  When the glass is quiet nothing
    //    pokes it, so the work sits — and the next unrelated interaction (clicking a cell) drains it,
    //     which is exactly what "then it suddenly vanishes" is.  The electrode's own prescription is
    //      "make post_do self-driving (answer_calls() after the push)".
    //  OPT-IN rather than always, deliberately: post_do is the app's general work queue and making
    //   every push drive the loop changes drain timing everywhere, including under Books.  A button a
    //    human is looking at is the one case where waiting for ambient is indefensible, so that is the
    //     only case that opts in.
    //  Through a microtask, not a direct call: post_do is itself called from inside drains and from
    //   Svelte update stacks, and a synchronous drain re-entered from either is a much worse bug than
    //    the latency it would fix.  answer_calls is already re-entry-guarded (answer_calls_waiting →
    //     pending), so the worst case here is a coalesce, and a microtask still lands before paint.
    post_do(fn: () => Promise<void>, extra: Partial<TheUniversal> = {}, urgent = false) {
        const e = new TheC({ c: {}, sc: { fn, ...extra } })
        this._push_todo(e)
        if (urgent) queueMicrotask(() => { try { this.answer_calls() } catch (er) {} })
    }

    // diag — TEMPORARY checkpoint trace for the begun-wedge hunt (2026-07-30).  Lives entirely on
    //  .c (never .sc), so it NEVER rides a snap or touches any Book's fixture — safe to sprinkle
    //  anywhere, unlike Story_error (which a Book's own drain can mint into its got_snap).  Read via
    //  the `world` CLI op.  Remove once the wedge is found.
    diag(label: string) {
        const M = this.top_House() as any
        const arr = (M.c.diag_trace ??= []) as string[]
        arr.push(`${label} @${Date.now() % 100000}`)
        if (arr.length > 60) arr.splice(0, arr.length - 60)
    }

    // -------------------------------------------------------------------------
    // main: throttled push of an ambient think elvis onto H.todo.
    //  if your intention to think wants to ignore H.c.no_ambient
    //   use H.main(true), or H.i_elvisto(w, 'think', {})
    // Multiple rapid calls collapse into one think pass.
    // -------------------------------------------------------------------------
    main_throttle?: Function
    main(ambient_anyway = false) {
        if (this.c.no_ambient && !ambient_anyway) return
        this.main_throttle ||= throttle(() => {
            if (this.stopped) return
            const e = new TheC({ c: {}, sc: { elvis: 'think', Aw: '' } })
            this._push_todo(e)
        }, AMBIENT_MAIN_TICK_MS)
        this.main_throttle()
    }

    // feebly_ponder: bypasses no_ambient but respects Runtime.
    //   background timers (heartbeat, per-req recheck) use this — they want a think
    //   but must not interleave with Story snapping or advancing between steps.
    //   A House with a door (a Run House) keeps it while shut (_push_todo); a doorless one (c.runtime never set) drops it, as ever.
    feebly_ponder() {
        if (this.c.runtime === undefined) return
        this.main(true)
    }

    // the door (AtheoryNexus_todo §3.4, first slice): knock() = "something arrived for you, think when you may".  A House
    //  whose door is SHUT — a Story's Run House between steps, c.runtime false — keeps the knock instead of dropping it
    //   (feebly_ponder's old silence, which the next step's blanket think covered by luck); door_open() counts the kept
    //    knocks in, and the step's own think delivers them.  A House that never had a door (c.runtime undefined — a page's,
    //     a Desk's) is woken outright.
    //  Slice 2 (2026-11-03): every think goes through the door (_push_todo), and what was kept is ROWS in the arrival shape
    //   {what, from, at} — c.door_rows, runtime only, never snapped.  door_open() returns them; the Run traces a summary.
    //   `now`: a real event someone is waiting on (an inner Story saying where it stands) skips the 200ms ambient throttle
    knock(what = 'knock', from = '', now = false) {
        if (this.c.runtime === false) { this._door_keep(what, from); return }
        if (now) this.ponder_now()
        else this.main(true)
    }
    _door_keep(what: string, from: string) {
        const rows = (this.c.door_rows ??= []) as Array<{ what: string, from: string, at: number }>
        if (rows.length < 200) rows.push({ what, from, at: Date.now() })
        else this.c.door_spilt = Number(this.c.door_spilt ?? 0) + 1
    }
    door_open(): Array<{ what: string, from: string, at: number }> {
        this.c.runtime = true
        const rows = (this.c.door_rows ?? []) as Array<{ what: string, from: string, at: number }>
        this.c.door_rows = []
        this.c.door_spilt = 0
        return rows
    }
    door_shut() { this.c.runtime = false }
    // door_says: one line for a trace — "think×3 knock×1"
    door_says(rows: Array<{ what: string }>): string {
        const n: Record<string, number> = {}
        for (const r of rows) n[r.what] = (n[r.what] ?? 0) + 1
        return Object.entries(n).map(([k, v]) => `${k}×${v}`).join(' ')
    }

    // ponder_now: an UNTHROTTLED think push, for a real event that must not wait out the ambient
    //  throttle.  main()/feebly_ponder()/ponder() all funnel through main_throttle at
    //   AMBIENT_MAIN_TICK_MS (200 ms) — deliberately, because ambient chatter SHOULD collapse.
    //    But "the disk answered" is not chatter, and paying 200 ms per settle caps a parked
    //     Wormhole queue at 5 ops/sec — WORSE than the ~20/sec of the inline path it replaces,
    //      which is almost certainly why local navs were left awaiting under the mutex instead.
    //   Safe against storming: the serial slot means at most one op settles per queue at a time,
    //    and _really_answer_calls collapses adjacent %think at the head of the todo anyway.
    //  Use ONLY on a genuine settle — never on a poll, or the throttle exists for nothing.
    //  Bypasses no_ambient, exactly as the main(true) it replaces did: a Story run sets no_ambient
    //   to keep ambient chatter out of its cadence, but a settled disk reply is the very thing the
    //    run is waiting for — gating it there would hang every Book that reads a file.
    ponder_now() {
        if (this.stopped) { this.diag(`ponder_now refused — H:${this.name} is stopped`); return }
        this._push_todo(new TheC({ c: {}, sc: { elvis: 'think', Aw: '' } }))
    }

    // ponder: bypasses no_ambient AND asserts Runtime.
    //   use for event-driven callbacks that must only fire during a step.
    //   throws outside Runtime — that is always a bug (like a nested replace()).
    ponder() {
        if (!this.c.runtime) throw `ponder() outside Runtime — spurious event during snap or between steps`
        this.main(true)
    }

    // each_keys: a guard for keyed {#each}.  Svelte's each_key_duplicate names the
    //   key and two indexes but not the rows behind them, leaving a human to count —
    //   this throws with both colliding rows attached, so the clash is a glance.
    //   ids with keyser, never JSON.stringify — a C can hold src:%dock and friends,
    //   which JSON either chokes on or splays out; keyser bounds it the way a snap does.
    //   No keyer given ids each item by keyser, so H.each_keys(someCs) just works;
    //   else wrap the source: {#each H.each_keys(rows, r => r.key) as r (r.key)}
    //   Returns the list untouched when every key is one-to-one.
    each_keys<T>(list: T[], key?: (item: T, i: number) => unknown, label = 'each'): T[] {
        const id    = (x: any) => x == null || typeof x !== 'object' ? String(x) : keyser(x)
        const keyer = key ?? ((item: any) => item instanceof TheC ? keyser(item) : item)
        const seen  = new Map<unknown, { i: number, item: T }>()
        list.forEach((item, i) => {
            const k   = keyer(item, i)
            const had = seen.get(k)
            if (had) throw `${label}: duplicate key ${id(k)} at ${had.i} and ${i}\n`
                + `  a: ${id(had.item)}\n  b: ${id(item)}`
            seen.set(k, { i, item })
        })
        return list
    }

    // -------------------------------------------------------------------------
    // _expand_Aw: convert e.sc.Aw string into e/%Aw_path segments.
    // -------------------------------------------------------------------------
    _expand_Aw(e: TheC) {
        if (!e.sc.Aw) return
        if (e.oa({ Aw_path: 1 })) return
        const parts = (e.sc.Aw as string).split('/').filter(Boolean)
        parts.forEach((part, seq) => {
            e.i({ Aw_path: part, seq })
        })
    }

    // -------------------------------------------------------------------------
    // _e_targets_T: does this elvis aim at this T node?
    // Returns 0 (no), 1 (on the path toward target), 2 (exact match).
    // Empty Aw = ambience, targets everything.
    // -------------------------------------------------------------------------
    //   A ref-targeted e (e%target, a req) never reaches here — attend delivers
    //   it straight to the ref (_deliver_targeted), since below w the ref is the
    //   handle.  This is only the Aw string-path, for the named top levels.
    _e_targets_T(e: TheC, T: Travel): 0 | 1 | 2 {
        if (!e.sc.Aw) return 2

        const depth = T.c.path.length - 1
        if (depth === 0) return 1

        // resolved to a ref: the A itself, and its w by handle or by the path's name — nothing else, however it is named
        const to_A = e.c.to_A as TheC | undefined
        if (to_A) {
            const ark = (T.sc.level as any)?.ark ?? organise_scheme[depth]?.ark
            const n = T.sc.n as TheC
            if (ark === 'A') return n === to_A ? 1 : 0
            if (ark === 'w') {
                if ((T.sc.up as Travel | undefined)?.sc.n !== to_A) return 0
                const to_w = e.c.to_w as TheC | undefined
                const wname = (e.sc.Aw as string).split('/').filter(Boolean)[1] ?? to_A.sc.A
                return (to_w ? n === to_w : n.sc.w === wname) ? 2 : 0
            }
            return 1
        }

        // an A or w-level reads its own level (A in A sits deeper than depth 1|2); Aw paths stay "A/w" relative to its A
        const own = T.sc.level as Record<string, any> | undefined
        const level = (own?.ark === 'A' || own?.ark === 'w') ? own : organise_scheme[depth]
        if (!level || level.is_inst) return 1

        const n = T.sc.n as TheC
        const name = n.sc[level.ark] as string

        const seq = level.ark === 'A' ? 0 : level.ark === 'w' ? 1 : depth - 1
        const path_parts = e.o({ Aw_path: 1 })
        const here = path_parts.find(p => p.sc.seq === seq)
        if (!here) return 0
        if (here.sc.Aw_path !== name) return 0

        const max_seq = Math.max(...path_parts.map(p => p.sc.seq as number))
        if (max_seq === seq) return 2

        return 1
    }


//#endregion
//#region o todo

    // -------------------------------------------------------------------------
    // answer_calls: drain H.todo one item at a time.
    // If e.sc.fn — it's a post_do block, run it directly.
    // Otherwise — pass the elvis particle straight to beliefs().
    // Throttled so rapid-fire todo pushes don't pile up.
    // -------------------------------------------------------------------------
    answer_calls_waiting = false;
    answer_calls_pending = false;

    answer_calls() {
        this._ac_calls++                      // ELECTRODE — see _push_todo
        if (this.answer_calls_waiting) {
            this._ac_gated++                  // ELECTRODE
            this.answer_calls_pending = true;
            return;
        }
        this.answer_calls_waiting = true;
        this._really_answer_calls();
        setTimeout(() => {
            this.answer_calls_waiting = false;
            // come back if a ROW waits (2026-11-03), not only when a call bounced (answer_calls_pending): the trailing
            //  todo_version bump this used to rely on could be lost inside the $effect's own stack — the begun-wedge
            const pending = this.answer_calls_pending
            this.answer_calls_pending = false;
            if ((pending || this.todo.length) && this.started && !this.stopped) this.answer_calls()
        }, this._gallop_gate_ms());
    }

    // Technique A state — see the GALLOP_* constants up top.  Plain fields, no reactivity.
    _gallop_streak = 0     // consecutive drain gates that found an item waiting
    _gallop_on = false     // currently draining tightened
    _gallop_burst_at = 0   // performance.now() this tightened burst began (for the budget clip)

    // _gallop_sample: occupancy sample + engage/disengage, called from _really_answer_calls
    //  at the shift boundary with the PRE-shift depth.  Only real drain attempts sample —
    //   a gate that lands mid-cycle (beliefs mutex held) must NOT read the momentary empty
    //    between hop N finishing and hop N+1's UItime targeting, or a serial chain would
    //     flap the gallop off every item.
    _gallop_sample(depth: number) {
        // ONE opt-OUT mark + the escape hatch.  Presence-keyed (`c.no_gallop` set or absent), never
        //  a 0/1 value — a snapped `gallop:0` reads back as the truthy string "0", the footgun the
        //   Book-facing The/Opt vocabulary already avoids.
        if (GALLOP_DISARM || this.c.no_gallop) {
            this._gallop_streak = 0
            this._gallop_on = false
            return
        }
        this._gallop_streak = depth ? this._gallop_streak + 1 : 0
        if (depth >= GALLOP_DEPTH) this._gallop_streak = Math.max(this._gallop_streak, GALLOP_SUSTAIN)
        const engaged = this._gallop_streak >= GALLOP_SUSTAIN
        if (engaged && !this._gallop_on) {
            this._gallop_burst_at = performance.now()
            this.trace('gallop', `on todo:${depth}`)
        }
        if (!engaged && this._gallop_on) this.trace('gallop', `off todo:${depth}`)
        this._gallop_on = engaged
    }

    // _gallop_gate_ms: choose a drain-gate's length off the current gallop state.
    //  A House that opted out (c.no_gallop) or a disarmed build = the stock 50 ms gate.
    _gallop_gate_ms(): number {
        if (!this._gallop_on) return ANSWER_CALLS_TICK_MS
        // budget: a burst never monopolises the thread past GALLOP_BUDGET_MS — one
        //  full-gate breather (paint, timers), then the burst clock restarts
        if (performance.now() - this._gallop_burst_at > GALLOP_BUDGET_MS) {
            this._gallop_burst_at = performance.now()
            this.trace('gallop', `clip todo:${this.todo.length}`)
            return ANSWER_CALLS_TICK_MS
        }
        return GALLOP_TICK_MS
    }


    async _really_answer_calls() {
        this._ac_tries++                      // ELECTRODE — see _push_todo
        // WHY each bail stamps a reason: a standing todo that never shifts is the machine's worst
        //  failure mode (the whole tab processes nothing while looking alive), and every exit below
        //   used to be silent.  `.c` only — the popover reads it, nothing snaps it.
        this.c.drain_tried_at = Date.now()
        if (!this.started) { this.c.drain_why = 'House not started'; return }
        let H = this.top_House()
        if (H.c._mutex_beliefs) {
            V.organise && console.log(`answer_calls: H:${this.name} beliefs mutex locked (by H:${H.name}), yielding`)
            const held = H.mutex_held('beliefs')
            this.c.drain_why = held ? `beliefs mutex held ${Math.round(held.ms / 1000)}s by ${held.who}` : 'beliefs mutex held'
            // THE WEDGE GOES DOWN THE ERROR CHANNEL TOO (2026-08-05).  Reported from HERE rather than
            //  from a watchdog timer in mutex(): this branch already detects the wedge and already has
            //   the holder + age, so it costs nothing on the hot path — mutex() stays at its documented
            //    two assignments per lock, and no timer is armed per belief cycle.
            //  ONCE PER LOCK EPISODE, keyed on the lock's own start stamp: every gated House re-enters
            //   this branch every few ms while wedged, so an unkeyed report would be a flood, and a
            //    plain boolean would stay latched and miss the NEXT wedge.
            if (held && held.ms > MUTEX_WEDGE_MS && H.c._mutex_wedge_told !== H.c._mutex_beliefs_at) {
                H.c._mutex_wedge_told = H.c._mutex_beliefs_at
                // …AND SAY IT IN THE CONSOLE (2026-08-31, the eed 609s jam).  Story_error particles into
                //  %Errlog / the run bar — right for a Book, INVISIBLE on a live music tab, where the only
                //   console tell was Swarm's ⏳ skip-line spamming "QUEUED Ns behind the beliefs mutex"
                //    every few seconds WITHOUT naming the holder.  One console.error per lock episode
                //     (the same key as the report above), naming who: the single fact a paste needs.
                console.error(`🧱 beliefs mutex held ${Math.round(held.ms / 1000)}s by ${held.who} — no House can drain until it settles (this line fires once per episode; the holder is an await inside that fn that never resolved)`)
                ;(H as any).Story_error?.('error', 'mutex',
                    `beliefs mutex held ${Math.round(held.ms / 1000)}s by ${held.who} — no House can drain until it settles`)
            }
            // mid-gallop an item's work outlasts the 4 ms gate, so this retry is the
            //  common re-drive — retry tight or the gallop pays 50 ms per item anyway
            setTimeout(() => this.answer_calls(), this._gallop_on ? GALLOP_TICK_MS : ANSWER_CALLS_TICK_MS)
            return
        }
        this._gallop_sample(this.todo.length)   // pre-shift occupancy, mutex known free
        let e = this.todo.shift()
        if (!e) { delete this.c.drain_why; return }
        // an item actually moved — the ONE fact that says this House is alive.  A standing queue
        //  with a stale drain_at is the wedge; a standing queue with a fresh one is just a backlog.
        this.c.drain_at = Date.now()
        this.c.drain_tag = e.c.push_tag      // what that drain took (the 📭 hand-on guard names it)
        // ELECTRODE (2026-08-07) — DRAIN LAG readout.  Read `why` BEFORE the delete below: it holds the
        //  reason the LAST look bailed, which is the whole question when an item waited seconds.
        //  HOW TO READ THE FORK (runner_ask world → `drain-lag` marks):
        //    calls≈0                → the todo_version $effect never fired.  The wakeup is lost at the
        //                              Svelte layer.  Fix: make post_do self-driving (answer_calls()
        //                               after the push — the mutex branch already re-arms its own retry).
        //    calls>0, tries≈0       → the $effect fired but every call bounced off answer_calls_waiting
        //                              and the trailing re-bump never landed.  Fix is that throttle.
        //    tries>0, why names the → gated by a mutex holder, and `why` names it.  Not a lost wakeup;
        //     beliefs mutex             chase the holder instead.
        //    tries>0, why empty,    → an ordinary backlog: the queue was busy with other items and each
        //     depth>0                   item's own work is the cost.  Then it IS CPU, contra TimeSpool.
        {
            const push_t = e.c.push_t as number | undefined
            const waited = push_t ? Date.now() - push_t : 0
            if (waited > DRAIN_LAG_MS) {
                try {
                    const M = this.top_House() as any
                    M.Radio_trace?.(null, {
                        ev: 'drain-lag', H: this.name, tag: e.c.push_tag ?? '?', waited,
                        calls: this._ac_calls - ((e.c.push_calls as number) ?? 0),
                        gated: this._ac_gated - ((e.c.push_gated as number) ?? 0),
                        tries: this._ac_tries - ((e.c.push_tries as number) ?? 0),
                        depth: this.todo.length, why: (this.c.drain_why as string) ?? '',
                    })
                } catch (er) {}
            }
        }
        delete this.c.drain_why
        // we should come back to the rest of them
        this.todo_version++
        if (e.sc.elvis == 'think') {
            // merge duplicate e:think at the start of the todo
            //  so we don't remove any think from between non-think.
            //  ONLY WHAT e COVERS (2026-11-03): a plain think (no Aw, no ref) walks every w, so it covers any think; an AIMED
            //   think (i_elvisto(X,'think')) runs only X, so it covers only the same aim.  It used to swallow a plain think
            //    queued behind it — a disk reply's ponder_now — and the Wormhole never got the pass that hands the reply on:
            //     read_toc settled in 5ms, handed on 48.9s later (AthePondTendril NEVER STARTED; the 📭 guard's "thinks since 1")
            const aimed = (t: TheC) => !!(t.sc.Aw || t.c.target || t.c.to_A)
            //  The same aim = the same Aw AND the same refs, by identity — a named i_elvisto always carries e%to_A, so requiring none
            //   (the first cut) merged no aimed think at all: a w that re-thinks itself piled 1480 deep (HohoWaftMap, 2026-11-03)
            const covers = (t: TheC) => !aimed(e) || (t.sc.Aw === e.sc.Aw && t.c.target === e.c.target && t.c.to_A === e.c.to_A && t.c.to_w === e.c.to_w)
            while (this.todo[0]?.sc.elvis == 'think' && covers(this.todo[0])) this.todo.shift()
            if (0) {
                // skip to the final thought! everything more specific will be done first
                let finalthought = grep(e=>e.sc.elvis == 'think', this.todo).pop()
                grap(e=>e.sc.elvis == 'think' && !e == finalthought, this.todo)
            }
        }
        V.organise && console.log(`answer_calls: e%${keyser(e.sc)}\t\ttodo:${this.todo.length}`)

        if (this.c.began_run && !this.c.finished_run) {
            throw "double answer_calls()"
        }

        this.c.began_run = now_in_seconds_with_ms()
        this.c.finished_run = null
        this.trace('beliefs', `begin ${e.sc.elvis??(e.sc.fn&&'fn()')??'—'} ${e.sc.Aw??''}`)
        
        V.beliefs && console.log(`H:${this.name}  -> ${H.name}`)
        let beliefs_threw = false
        try {
            await H.mutex('beliefs', async () => {
                // come back ambiently
                if (!this.c.no_interval) await this.reset_interval?.()

                if (e.sc.fn) {
                    // post_do block (fn-carrying e) — run directly, never enters beliefs()
                    // $effect re-fires for any remaining todo after fn resolves
                    await e.sc.fn(e)
                } else {
                    // plain elvis — beliefs() acquires mutex; $effect handles remaining todo
                    await this.beliefs(e)
                }
            }, `H:${this.name} ${e.sc.elvis ?? (e.sc.fn ? `fn:${e.sc.see ?? '?'}` : '—')}${e.sc.Aw ? ' ' + e.sc.Aw : ''}`)
        } catch (err) {
            beliefs_threw = true
            console.error(`_really_answer_calls: uncaught error in beliefs:`, err)
            this.trace('beliefs', `Exception ❌ ${err}`)
            // ERROR CHANNEL (spec/Error_channel_todo.md): the single biggest silent swallow — a throw ANYWHERE
            //  in a belief cycle (do_step / snap_step / req pumps / mutex-driven Peeroleum drains) was console-
            //   only, with no step attribution, and the drive would silently stall.  Record it so the snap
            //    particles it and the run gates red.  Optional-chained: a House without the Story ghost no-ops.
            this.Story_error?.('error', 'beliefs', err)
        } finally {
            if (!beliefs_threw) this.trace('beliefs', 'done')
            this.c.finished_run = now_in_seconds_with_ms()
        }
        // beliefs mutex released — safe to enter UItime now.
        // drive any Stuffing that was watching a %C mutated during that cycle.
        if (this.stuffing_registry.size) this.schedule_stuffing_check()
        // COME BACK FOR THE REST — OUT OF BAND (2026-08-08).  The `this.todo_version++` above says
        //  "we should come back to the rest of them", and measured on a resident Sounditron boot it
        //   does not: that bump is a write to the $effect's OWN dependency from inside that effect's
        //    synchronous call stack ($effect → answer_calls → _really_answer_calls, not awaited, and
        //     the bump precedes the first await), so nothing gets rescheduled.  The `drain-lag`
        //      electrode caught it clean, every step, with no contention to confuse it:
        //        H=Story fn:story_snap waited=3600 calls=2 gated=0 tries=2 depth=1 why=
        //      gated=0 acquits the answer_calls throttle; empty `why` acquits the mutex — NOTHING was
        //       holding it.  Two looks in 3600ms against a 50ms gate that allows ~72.  With depth=1:
        //        look #1 drained the item ahead and left this one standing, look #2 was the 3.6s
        //         ambient heartbeat.  So the queue advanced ONE ITEM PER EXTERNAL WAKEUP, and a
        //          Story step needs two (do_step, snap_step) ⇒ 7.2s of a 7.8s step, ~93% of boot.
        //  Books never showed it because a Book run is a constant rain of external wakeups (elvises,
        //   ponder_now off every disk settle) that keep poking the queue; a quiet resident boot has
        //    nothing but the heartbeat.
        //  THE SHAPE IS ALREADY PROVEN NEXT DOOR: the mutex-held branch re-drives with exactly this
        //   setTimeout, and that path spins fine (contended marks show `tries` in the thousands).
        //    Trust a timer, not a reactive self-bump, to come back for your own queue.
        //  Terminates: only armed when items remain, each pass shifts one, and answer_calls is
        //   throttle-safe against repeats.  The todo_version++ above stays — it is still the right
        //    wakeup for a push that arrives from OUTSIDE an effect.
        if (this.todo.length) setTimeout(() => this.answer_calls(), this._gallop_gate_ms())
    }
    
    // waits for the next moment outside Atime (aka UItime)
    // < prefer using H.clear()
    async all_clear() {
        const top = this.top_House()
        if (top.c._mutex_beliefs) await top.c._mutex_beliefs
    }
    // UItime(fn): does a UItime transaction|isolation
    //   waits for all_clear(), then runs fn()
    //  use it in an $effect() block
    //   after reading the reactive state,
    //   put the reactive state read AGAIN in one of these
    //    to make sure all state is read without any other Atime changing things
    //  and it completes before the next beliefs cycle (Atime) can begin.
    // show: hospital staff call it to isolate the patient for an electric shock
    //  `who` names the hold in the Atime ring; leave it off and a long hold is named by its caller's stack frame.
    async UItime(fn: () => void | Promise<void>, who?: string): Promise<void> {
        await this.clear(fn, who)
    }
    async clear(fn: () => void | Promise<void>, who?: string): Promise<void> {
        const where = who ? undefined : new Error()
        await this.all_clear()
        let H = this.top_House()
        await H.mutex('beliefs', async () => {
            await fn()
        }, `UItime H:${this.name}${who ? ' ' + who : ''}`, where)
    }


//#endregion
//#region beliefs

    // -------------------------------------------------------------------------
    // beliefs: was channel_beliefs() / agency_think().
    //
    // Phase 1 — organise(): Se.process() walks H/A/w/r, sets scheme levels.
    // Phase 2 — attend(): walk T** and dispatch to Work instances.
    // -------------------------------------------------------------------------
    async beliefs(e?: TheC) {
        if (REACTAP.on) REACTAP.thinks++   // census: bumps-per-think needs the denominator
        if (!e || e.sc.elvis === 'think') this.c.thinks_n = Number(this.c.thinks_n ?? 0) + 1   // the 📭 hand-on guard counts these
        if (e) this._expand_Aw(e)
        V.organise && console.log(`beliefs() e%${e ? keyser(e.sc) : 'none'}`)

        await this.organise(e)
        await this.attend(e)
        // THE RUN LOOP (Theory.g TheA_attend_runs): As under an A marked %TheAAttend:run move by pulse, in rounds — one sync
        //  call, so a run is one Atime task.  Absent Theory, or any such A, it costs one walk of the believed As
        if (!e || e.sc.elvis === 'think') {
            const runs = (this as any).TheA_attend_runs
            if (runs) {
                const t0 = performance.now()
                runs.call(this)
                this.atime_part(`${this.name}/runs`, performance.now() - t0)
            }
        }
        // supervise the pump on a think beat — tug along this beat's reqs for any
        //  host that has migrated off reqy (no antiquated reqs).  A targeted
        //  re-entry (reqyoncile) pumps its own host, so it skips the sweep.
        if (!e || e.sc.elvis === 'think') await this.reqdo_sweep()
    }

    // -------------------------------------------------------------------------
    // reqdo: the supervisory pump for a host's reqs — the maz-priority do(), run
    //   after attend so a req minted this beat is tugged along the same beat.
    //   Phased per host: only takes over once the host has no antiquated (old
    //   reqy) reqs left; while any remain, the old reqy().do() pumps them inline,
    //   so the two never double-pump.  (think() may still pre-empt with its own
    //   inline do() — nested do_fns pump their children that way.)
    // -------------------------------------------------------------------------
    async reqdo(w: TheC): Promise<void> {
        const reqs = w.o({ req: 1 }) as TheC[]
        if (!reqs.length) return
        if (reqs.some(r => r.c.antiquated)) return   // Phase A: leave to inline reqy().do()
        await w.do()                                  // Phase B: supervise the pump
    }

    // sweep every w, supervising the pump where the host has migrated off reqy.
    async reqdo_sweep(): Promise<void> {
        const sweep = async (A: TheC) => {
            for (const w of A.o({ w: 1 }) as TheC[]) {
                const t0 = performance.now()
                await this.reqdo(w)
                this.atime_part(`${this.name}/${A.sc.A}/${w.sc.w}`, performance.now() - t0)
            }
            if (believes(A)) for (const B of A.o({ A: 1 }) as TheC[]) await sweep(B)   // A in A (%TheABelieves)
        }
        for (const A of this.o({ A: 1 }) as TheC[]) await sweep(A)
    }

    // -------------------------------------------------------------------------
    // organise: Phase 1 — Se.process() walk.
    // Sets T.sc.level / T.sc.path_bit_ark / T.sc.inst (for is_inst levels)
    // and trickles next_lematches so deeper particles get walked.
    // -------------------------------------------------------------------------
    private async organise(e?: TheC): Promise<void> {
        V.organise && console.log(`organise() e%${e ? keyser(e.sc) : 'none'} todo:${this.todo.length}`)

        this.Se.sc.topD = await this.Se.r({Se:1,sphere:'D'})
        await this.Se.process({
            n: this,
            process_D: this.Se.sc.topD,
            match_sc: {},
            trace_sc: { housed: 1 },

            each_fn: async (D: TheD, n: TheC, T: Travel) => {
                this.apply_scheme(T)
                if (!T.sc.level) { T.sc.not = 1; return }
                const nextles = this.get_next_levels(T)
                T.sc.more = nextles.flatMap(lv => {
                    if (!lv.sc_has) return []
                    let kids = n.o(lv.sc_has) as TheC[]
                    // req** are the transient level, opt-in for now; when on,
                    //  skip reqs that are not live work: %finished, AND an eternal that
                    //   exhaled %ok on its last pass (ok = "nothing left for me"; it stands
                    //    until the next do() entry clears it, so it is readable here).
                    //     `!finished` alone kept every standing eternal in the walk forever —
                    //      the same misreading as needs_work without its second half.
                    if (lv.ark === 'req') {
                        if (!V.req_legs) return []
                        kids = kids.filter(r => !r.sc.finished && !r.sc.ok)
                    }
                    return kids
                })
                V.organise && console.log(`  organise each depth:${T.c.path.length-1} n%${keyser(n.sc)} level:${T.sc.level?.ark} more:${T.sc.more?.length} inst:${!!T.sc.inst}`)
            },

            trace_fn: async (uD: TheD, n: TheC, T: Travel) => {
                return uD.i(tex({ housed: 3 }, n.sc))
            },

            resolved_fn: async (T: Travel, N: Travel[], goners: TheD[], neus: TheD[]) => {
                V.organise && console.log(`  organise resolved depth:${T.c.path.length-1} N:${N.length} goners:${goners.length} neus:${neus.length}`)
                for (let oT of N) {
                    this.apply_scheme(oT)
                    if (!oT.sc.level) { oT.sc.not = 1 }
                }
            },

            done_fn: async (_D: TheD, _n: TheC, _T: Travel) => {},
        })

        V.organise && console.log(`organise: walk complete`)
    }


//#endregion
//#region attend

    // -------------------------------------------------------------------------
    // attend: Phase 2 — walk T** and dispatch to Work instances.
    // Collects AT/wT Travel nodes, unwraps to plain {A,w} for agency_officing()
    // so it receives the same signature as the original Modus version.
    // -------------------------------------------------------------------------
    private async attend(e?: TheC) {
        // a ref-targeted e (e%target, a req) is delivered straight to its handle,
        //  not by walking T down to it — the ref is the truth below w.
        if (e?.c.target) return this._deliver_targeted(e)

        // collect A-level T nodes
        let ATN: Travel[] = []
        await this.Se.c.T.forward(T => {
            if ((T.sc.level as any)?.ark === 'A' && T.c.path.length > 1) ATN.push(T)   // depth 1, or an A some A believes
        })

        let targetedATN = e ? ATN.filter(T => this._e_targets_T(e, T) > 0) : ATN
        ATN = targetedATN.length ? targetedATN : ATN
        V.organise && console.log(`attend() e%${e ? keyser(e.sc) : 'none'} ATN:${ATN.length} targeted:${targetedATN.length}`)
        // < attend trace only on non-think to avoid noise
        if (e?.sc.elvis && e.sc.elvis !== 'think') {
            const aNames = ATN.map(T => (T.sc.n as TheC)?.sc.A ?? '?').join(',')
            // this.trace('attend', `e:${e.sc.elvis} AT:[${aNames}] targeted:${targetedATN.length}/${ATN.length}`)
        }
        // parallel arrays: Travel-level for internal use, n-level for officing
        let AwN: { AT: Travel; wT: Travel; A: TheC; w: TheC }[] = []
        for (let AT of ATN) {
            const A = AT.sc.n as TheC
            // its holder: the A it stands in (one that believes it), else this House — so a nested A's chain climbs by c.up
            const holder = (AT.sc.up as Travel | undefined)?.sc.n as TheC | undefined
            A.c.up = holder && !(holder instanceof Housing) && holder.sc.A != null ? holder : this as House
            this.Aip_claim(A, A.c.up)

            await this.self_timekeeping(A)

            let wTN: Travel[] = []
            await this.Se.c.T.forward(T => {
                if (T.sc.up === AT && (T.sc.level as any)?.ark === 'w') wTN.push(T)
            })

            if (!wTN.length) {
                // procure_ways: give A a default w named after A, re-drive next cycle
                // < having this complicated feature: in-cycle procure via T.sc.more injection
                // this.trace('attend', `procure_ways: A:${A.sc.A} had no wT — seeding default w`)
                A.oai({ w: A.sc.A })
                this.main()
                continue
            }

            let targetedwTN = e ? wTN.filter(T => this._e_targets_T(e, T) > 0) : wTN
            wTN = targetedwTN.length ? targetedwTN : wTN

            if (e?.sc.elvis && e.sc.elvis !== 'think') {
                const wNames = wTN.map(T => (T.sc.n as TheC)?.sc.w ?? '?').join(',')
                // this.trace('attend', `A:${A.sc.A} wT:[${wNames}] targeted:${targetedwTN.length}/${wTN.length}`)
            }

            for (let wT of wTN) {
                // < make this object Work, perhaps in .i() because sc?
                const w = wT.sc.n as TheC
                w.c.up = A
                this.Aip_claim(w, A)

                await this.self_timekeeping(w)
                const t0 = performance.now()
                await this._Aw_think(AT, wT, e)
                this.atime_part(`${this.name}/${A.sc.A}/${w.sc.w}`, performance.now() - t0)
                AwN.push({ AT, wT, A, w })
            }
        }

        // unwrap to plain {A,w} for agency_officing — same shape as old Modus version
        const AN = ATN.map(AT => AT.sc.n as TheC)
        await this.agency_officing(AwN.map(({ A, w }) => ({ A, w })), AN)
    }

    // -------------------------------------------------------------------------
    // _deliver_targeted: run a ref-targeted e (e%target) at its target directly.
    //   The handler is e_<elvis> (so reqyoncile is just elvis:'reqyonciliation').
    //   Audible when the ref landed nowhere — a since-reminted req is dropped from
    //   the tree, so we warn rather than fail in silence.
    // -------------------------------------------------------------------------
    private async _deliver_targeted(e: TheC) {
        const tgt   = e.c.target as TheC
        const elvis = e.sc.elvis as string
        if (tgt.c.drop) {
            // name the target, so the next one of these says WHOSE req went away
            const tk = Object.keys(tgt.sc || {})[0]
            console.warn(`targeted e:${elvis} landed nowhere — target ${tk}:${tgt.sc?.[tk]} reminted|dropped`)
            return
        }
        const handler = (this as any)['e_' + elvis]
        if (typeof handler !== 'function') {
            console.warn(`targeted e:${elvis} — no handler e_${elvis}`)
            return
        }
        try {
            await handler.call(this, undefined, undefined, e)
        } catch (err) {
            console.warn(`targeted e:${elvis} errored:`, err)
            this.Story_error?.('error', 'reqyonciliation', err)
        }
    }


//#endregion
//#region think

    // -------------------------------------------------------------------------
    // do_fn_for — the one place a node's handler is resolved.  Both legs of the
    //   walk call here: the w-walk (_Aw_think) and the req pump (do_one, via
    //   H.do_fn_for).  Returns the bound handler and the method|name it picked,
    //   for the trace and the no-handler warn.
    //
    //   ark picks the leg, 'w' (default, read off T.sc.level) or 'req'.  The two
    //   legs still differ in body; they converge once req targeting moves onto
    //   refs and the last_resort recursion moves onto H:
    //    - 'w'  : targeting → method (o_elvis | e_ prefix | w.sc.method), then
    //             a w-instance method before an H.* one.
    //    - 'req': %mutated→mutated_fn, then do_fn, then the H.req_$name naming
    //             convention, then the caller's last_resort (req/*req recursion).
    // -------------------------------------------------------------------------
    do_fn_for(n: TheC, opt: {
        ark?: string
        T?: Travel
        e?: TheC
        inst?: any
        A?: TheC
        last_resort?: (n: TheC) => Function | null | undefined
    } = {}): { handler?: Function, method?: string } {
        const con = n.c.on as TheC | undefined
        // a node is a req by carrying %req itself, not by any container —
        //  reqcon is going away; resolution is then req_$name or doai's n.c.do_fn.
        const is_req = n.sc.req != null
        const ark = opt.ark ?? (is_req ? 'req' : 'w')

        if (ark === 'req') {
            // the handler NAME: a string req value IS the kind → req_<kind> (req_handshake).
            //  a serial req (req:N, auto-numbered per container) can't name a method — so a
            //   TYPED serial-req, whose mainkey is a real type (e.g. %Pier,pub:…,req:N),
            //    dispatches by that MAINKEY (req_Pier): the type leads and the serial merely
            //     plugs it into req reality.  A classic %req:N (mainkey IS 'req') keeps
            //      name:undefined and runs off its inline do_fn (resolved just below).
            const mk = Object.keys(n.sc)[0]
            const name = typeof n.sc.req === 'string' ? n.sc.req
                       : mk !== 'req' ? mk
                       : undefined
            const handler: Function | undefined =
                   n.sc.mutated && (n.c.mutated_fn || con?.c.mutated_fn)  // con?.c: deprecated reqcon path
                || n.c.do_fn || con?.c.do_fn                              // doai sets n.c.do_fn
                // the %req-only rungs: name convention (H.req_$name) and the
                //  req/*req last_resort — gated on n%req so a non-req never hits them.
                // the name convention looks on the req's A first when the House must reach it through the A (code kept
                //  aside — Theory TheA_dispatches), as the w leg below does
                || (is_req && name && this._req_named(name, opt.A))
                || (is_req && opt.last_resort?.(n))
                || undefined
            return { handler, method: name }
        }

        // ark === 'w' (and any non-req level): the old _Aw_think resolution.
        const w = n
        const e = opt.e
        const w_inst = opt.inst
        const targeting = e && opt.T ? this._e_targets_T(e, opt.T) : 0

        let method: string
        if (targeting === 2) {
            const elvis_type = e!.sc.elvis as string
            let handled_by_w_method =
                elvis_type == 'think' // asking for the main method
                    // e type is one it opens inside the main method
                    || w.oa({ o_elvis: elvis_type })
            method =
                handled_by_w_method ? w.sc.w
                    : 'e_'+elvis_type
        } else {
            method = w.sc.w as string
        }
        // < unused, potentially gets you a test method
        //    while appearing as some famous target eg w:Lang
        //   targeting is just primitive.
        if (method == w.sc.w && w.sc.method) method = w.sc.method

        // resolve handler: inst first, then H.* (ghost-injected methods) — or, when the w's A runs code kept aside
        //  (Theory.g TheA_dispatches), the A's own code first: TheA_as(A) is the House with method names resolved on the
        //   versions the A holds, so a nested StoryFu's w runs StoryFu while the House runs Story (AtheoryStory_todo §1)
        const self: any = opt.A && (this as any).TheA_dispatches?.(opt.A) ? (this as any).TheA_as(opt.A) : this
        const handler: Function | undefined =
            (w_inst && typeof (w_inst as any)[method] === 'function')
                ? (w_inst as any)[method].bind(w_inst)
                : typeof self[method] === 'function'
                    ? self[method].bind(self)
                    : undefined

        return { handler, method }
    }

    // _req_named — req_$name, on the A's code when the House can only reach it through the A, else on the House
    _req_named(name: string, A?: TheC): Function | undefined {
        const self: any = A && (this as any).TheA_dispatches?.(A) ? (this as any).TheA_as(A) : this
        return self['req_' + name]?.bind(self)
    }

    // -------------------------------------------------------------------------
    // _Aw_think: dispatch to the w's resolved handler (do_fn_for, ark:'w').
    //   Resolution moved to do_fn_for; this keeps the per-think wrapping —
    //   w.c.e, w_forgets_problems, the trace label, try|catch|finally.
    // -------------------------------------------------------------------------
    private async _Aw_think(AT: Travel, wT: Travel, e?: TheC) {
        const A = AT.sc.n as TheC
        const w = wT.sc.n as TheC
        const w_inst = wT.sc.inst as Work | undefined

        const targeting = e ? this._e_targets_T(e, wT) : 0

        const { handler, method } = this.do_fn_for(w, { ark: 'w', T: wT, e, inst: w_inst, A })

        if (handler) {
            w.c.e = e
            
            await this.w_forgets_problems(w)
            // show incoming elvis when it differs from method (e.g. e:reqysciliation → e_reqysciliation)
            const e_kind = e?.sc.elvis as string | undefined
            const method_label = (e_kind && e_kind !== 'think' && 'e_'+e_kind !== method)
                ? `${A.sc.A}/${w.sc.w}→${method}  [e:${e_kind}]`
                : `${A.sc.A}/${w.sc.w}→${method}`
            this.trace('think', method_label)

            try {
                V.beliefs && console.log(`💭 A:${A.sc.A} / w:${w.sc.w}, method:${method}${w_inst ? '' : ' (H.*)'}  e%${e ? keyser(e.sc) : 'none'}`)
                await handler(A, w, e, AT, wT)
            } catch (err) {
                w.i({ error: String(err) })
                V.beliefs && console.error(`💭 ${A.sc.A}/${w.sc.w}:`, err)
                // ERROR CHANNEL: also capture into the Story channel (capped / deduped / snap-gated / UI'd) —
                //  the bare w.i({error}) above is the uncapped, un-UI'd proto-channel this supersedes.
                this.Story_error?.('error', `${A.sc.A}/${w.sc.w}`, err)
            } finally {
                delete w.c.e
            }
        } else {
            // a directed/ambient think reached a w with no resolvable handler.  TWO causes, one
            //  benign, one real: an INERT report world (w:Voronoiology has no drive method by
            //   design — expected every crush beat) vs a genuinely MISSING method (a stale/partial
            //    gen — e.g. the regroup that left VoroScape out of VoroTesting.go).  This warn can't
            //     tell them apart, so gate it like its two siblings above (V.beliefs) — the flood was
            //      drowning the console; a real miss still shows as broken behaviour + render telemetry.
            if (targeting === 2) {
                V.beliefs && console.warn(`💭 ${A.sc.A}/${w.sc.w} !method: ${method}`)
            }
        }
    }
    // this is an elvis method that does nothing,
    //  but counts towards "busy", so Story will wait for a stream of these...
    //   a primitive way to lock in experiment running time
    //    away from the quick-as-possible nature of most steps
    e_nichtstun(A,w,e) {
        // < become e:noop, which currently actually does think(), but allows a w targeted
    }

    // -------------------------------------------------------------------------
    // self_timekeeping, agency_officing, Aw_satisfied, i_unemits_o_Aw
    // are NOT defined here — provided by Agency ghost via eatfunc/Object.assign.
    // Defining them on Housing would clobber whichever version already exists.
    // -------------------------------------------------------------------------

//#endregion

// < could move to Hovercraft


//#region scheme

    // -------------------------------------------------------------------------
    // apply_scheme: set T.sc.level, T.sc.path_bit_ark.
    //
    // For is_inst levels (House at depth 0) sets T.sc.inst = n. Otherwise inst
    // stays undefined and _Aw_think falls back to H.* (ghost-injected) methods.
    //
    // Particles that need a JS-class peer (Peering, Pier, …) are constructed
    // by the ghost code that needs them — typically via H.post_do(...) from an
    // external entry, or inline when already inside the beliefs mutex — and
    // stamp n.c.inst themselves. The walker still descends into them via
    // scheme/lematch sc_has patterns so they appear in organise() output.
    // -------------------------------------------------------------------------
    apply_scheme(T: Travel) {
        const n = T.sc.n as TheC
        const level = T.sc.level = T.sc.level || this.get_scheme_level(T)
        if (!level) return

        // col: the D.sc column name for global-scheme levels (A/w/r).
        // Undefined for lematch levels — they are not column-indexed.
        T.sc.path_bit_ark = level.ark

        if (level.is_inst) {
            T.sc.inst = n
        }
    }

    // -------------------------------------------------------------------------
    // get_scheme_level: level descriptor for the CURRENT node T.sc.n.
    //   1. parent_level.next_lematches  — trickled from prior depth's match
    //   2. parent_level.scheme_haver    — one-time read of w/%scheme/%lematch
    //   3. global scheme[depth]
    // -------------------------------------------------------------------------
    get_scheme_level(T: Travel): Record<string, any> {
        const depth = T.c.path.length - 1
        const parent_T  = T.c.path[depth - 1] as any
        const parent_lv = parent_T?.sc?.level as Record<string, any> | undefined
        const cur_n     = T.sc.n as TheC | undefined
        // a %req node is the transient level wherever it sits — identified by the
        //  %req mark itself, so it classifies as req at any depth (req/*req).
        if (V.req_legs && cur_n?.sc.req != null) return { ark: 'req', sc_has: { req: 1 } }
        let pan = parent_T?.sc?.n
        if (cur_n && parent_lv) {
            if (parent_lv.next_lematches?.length) {
                const lv = this.find_lematch(cur_n, parent_lv.next_lematches)
                if (lv) return lv
            } else if (parent_lv.scheme_haver) {
                const parent_n = parent_T.sc.n as TheC | undefined
                const sps = (parent_n?.o({ scheme: 1 }) ?? []) as TheC[]
                const all_lm = sps.flatMap(sp => sp.o({ lematch: 1 }) as TheC[])
                if (all_lm.length) {
                    const lv = this.find_lematch(cur_n, all_lm)
                    if (lv) return lv
                }
            }
        }
        // under an A: an A that believes its As makes them A-levels; a w under any A-level is a w-level (at depth 2 that was so already)
        if (cur_n && parent_lv?.ark === 'A') {
            if (cur_n.sc.A != null && believes(pan)) return A_LEVEL
            if (cur_n.sc.w != null) return W_LEVEL
        }
        return organise_scheme[depth]
    }

    // -------------------------------------------------------------------------
    // get_next_levels: level descriptors for the CHILDREN of T.sc.n.
    //   1. level.next_lematches  — trickle continues
    //   2. level.scheme_haver    — one-time read of w/%scheme/%lematch
    //   3. [global scheme[next_depth]]
    // -------------------------------------------------------------------------
    get_next_levels(T: Travel): Array<Record<string, any>> {
        const level = T.sc.level as Record<string, any> | undefined
        const cur_n = T.sc.n as TheC | undefined
        const out: Array<Record<string, any>> = []
        if (level) {
            if (level.next_lematches?.length) {
                out.push(...(level.next_lematches as TheC[]).map(p => this.unwrap_lematch(p)))
            } else if (level.scheme_haver && cur_n) {
                const sps = cur_n.o({ scheme: 1 }) as TheC[]
                const all_lm = sps.flatMap(sp => sp.o({ lematch: 1 }) as TheC[])
                if (all_lm.length) out.push(...all_lm.map(p => this.unwrap_lematch(p)))
            }
            // req** hang under a w and nest under each other, so inject the req
            //  level alongside the scheme children (additive — a w can have both)
            //  and again at every req so the walk recurses req/*req.  each_fn
            //  drops %finished from the legs.
            if (V.req_legs && (level.ark === 'w' || level.ark === 'req')) {
                out.push({ ark: 'req', sc_has: { req: 1 } })
            }
        }
        if (out.length) return out
        // an A-level's children are its ws — and, when it believes them, its As (A in A, %TheABelieves)
        if (level?.ark === 'A') return believes(cur_n) ? [W_LEVEL, A_LEVEL] : [W_LEVEL]
        const next = organise_scheme[T.c.path.length]
        return next ? [next] : []
    }

    // req_T_legs — every req the walk reached this beat: T** filtered to the transient
    //  level.  The read-back HOOK for the req**-as-legs dimension: where a consumer that
    //   moved off the %req-children scan onto the walk would read the walk's reqs.  Kept but
    //    inert while V.req_legs is 0 (no legs are laid, so it returns []).  The per-beat
    //     walk-vs-climb migration assertion that used to call it was dropped — it re-walked
    //      the whole T** and reqy_recurse'd every w each beat purely to confirm equivalence.
    async req_T_legs(): Promise<TheC[]> {
        const reqs: TheC[] = []
        await this.Se.c.T?.forward((T: Travel) => {
            if (T.sc.level?.ark === 'req') reqs.push(T.sc.n as TheC)
        })
        return reqs
    }

    // -------------------------------------------------------------------------
    // Awr_to_inst: given a particle n (A or w or r), find its Housing instance.
    // -------------------------------------------------------------------------
    Awr_to_inst(n: TheC): Housing | undefined {
        let found: Housing | undefined
        this.Se.c.T?.sc.N?.forEach((T: Travel) => {
            if (T.sc.n === n && T.sc.inst) found = T.sc.inst
        })
        return found
    }



//#endregion



//#region watched
    // data replicated from Atime to UItime, by the %watched:*
    // eg H/%watched:UIs/%any,C,is,watchable
    //   via the watched system seeing its TheC.version $state change
    //   then you grasp the UI side reactively thus: H.ave.ob({any:1,C:1})
    //    which listens to H.ave.version, which bumps for UItime, which is outside Atime.

    // < are all pointlessly $state()? it works via C.version=$state()
    // reactive pile-up of any H/H, so Otro can hoist H**
    subHouses: TheC = $state(new TheC({ sc: { watched: 'subHouses' } }))
    // UI components registered by ghosts via H/%watched:UIs
    UIs:       TheC = $state(new TheC({ sc: { watched: 'UIs'       } }))
    // general for-any-UI conveyor
    ave:       TheC = $state(new TheC({ sc: { watched: 'ave'       } }))
    // for the button rack
    actions:   TheC = $state(new TheC({ sc: { watched: 'actions'   } }))
    // cytoscape
    graph:     TheC = $state(new TheC({ sc: { watched: 'graph'     } }))

    // %watched pattern: ghost creates a %watched:key particle on H, calls
    // enroll_watched().  Default handler sets H[key] = C.o({}); custom fn
    // overrides that (eg story_analysis uses one to fire notify).
    // The debounced flush means handlers always read a fully committed X —
    // they fire ~half a tick after the version bump, well after mutex release.

    // Each entry is one (C, owner) watch: an owner may watch a C at most once, but MANY owners may
    //  watch the SAME C — the old single-slot dedup (by C alone) silently dropped a second watcher, so
    //   a resident integration and a Vyto grapple could not both ride one bump.  `v` is the entry's own
    //    last-seen version (was the parallel watched_v[] — moved onto the entry so a per-owner teardown
    //     is a clean filter, no index bookkeeping); `dead` is the era guard set at teardown.
    watched:   Array<{ C: TheC, handler: () => void | Promise<void>, owner?: unknown, v: number, dead?: boolean }> = $state([])

    // high level: create|return eg H/%watched:ave to .i(C_to_give_UI)
    watch(channel_name:'UIs'|'ave'|'actions'|'graph') {
        return this.oai_enroll(this, { watched: channel_name })
    }
    // low level: your handler reacts to ~C.  Optional `owner` tags the watch so it can be torn down
    //  later (unwatch_owner) and so a second owner can watch the same C.  Dedup is per (C, owner): an
    //   OWNERLESS caller (owner undefined — every current caller) dedups by C among ownerless callers
    //    exactly as before, and coexists with any owned watch on that C.
    watch_c(C: TheC, handler: () => void | Promise<void>, owner?: unknown) {
        if (this.watched.some(w => w.C === C && w.owner === owner)) return
        this.watched.push({ C, handler, owner, v: C.version })
    }

    // unwatch_owner — tear down every handler this owner placed (the owed teardown-on-decommission;
    //  until now only House death cleared watches).  ERA-GUARDED: mark the entries dead FIRST so a
    //   flush already in flight (mid-await on an earlier handler) can never fire a torn-down one, then
    //    drop them from the list.
    unwatch_owner(owner: unknown) {
        for (const w of this.watched) { if (w.owner === owner) w.dead = true }
        this.watched = this.watched.filter(w => w.owner !== owner)
    }

    start_watched_C_effect() {
        let pending = false
        // flush: fires watched handlers after beliefs has fully settled.
        // await all_clear() is the Atime→UItime gate — dest TheC fields
        // (H.ave, H.UIs, …) are only ever mutated here, after mutex releases.
        // pending stays true during the wait so rapid bumps share one flush.
        const flush = () => this.clear(async () => {
            pending = false
            // iterate a STABLE snapshot: a handler (or a concurrent decommission) may mutate
            //  this.watched across an await, and each entry carries its own last-seen version + dead
            //   flag, so a torn-down owner never mis-fires and a shifting list never skips a handler.
            for (const w of this.watched.slice()) {
                if (w.dead) continue
                const v = w.C.version
                if (v !== w.v) {
                    w.v = v
                    if (w.dead) continue   // torn down while an earlier handler awaited
                    // charged in two: the handler's own sync run, then its await tail — where Svelte's microtask flush
                    //  (every $effect and mount the handler's writes woke) lands, still inside this hold
                    const t0 = performance.now()
                    const ret = w.handler()
                    const t1 = performance.now()
                    await ret
                    const k0 = Object.keys(w.C.sc)[0], of = `${this.name}/watch:${k0}:${w.C.sc[k0]}`
                    this.atime_part(of, t1 - t0)
                    this.atime_part(`${of} ~tail`, performance.now() - t1)
                }
            }
        }, 'watch_c')
        $effect(() => {
            for (const w of this.watched) void w.C.version
            if (!pending) { pending = true; setTimeout(flush, ANSWER_CALLS_TICK_MS / 2) }
        })
    }

    enroll_watched() {
        const targets: TheC[] = [this]
        const collect = (A: TheC) => {
            for (const w of A.o({ w: 1 }) as TheC[]) targets.push(w)
            if (attends(A)) for (const B of A.o({ A: 1 }) as TheC[]) collect(B)   // A in A: think or run, both are watched
        }
        for (const A of this.o({ A: 1 }) as TheC[]) collect(A)
        for (const H of targets) {
            for (const C of H.o({ watched: 1 }) as TheC[]) {
                if (this.watched.some(w => w.C === C && w.owner === undefined)) continue
                const key = C.sc.watched as string
                const fn: Function = C.sc.fn ?? (() => {
                    // Replicate source C's watchables into the dest TheC on H.
                    // dest.version bumps (via i()) so ob() in UItime $effects re-runs.
                    const dest = (this as any)[key] as TheC | undefined
                    if (!dest) return
                    dest.empty()
                    for (const n of C.o({}) as TheC[]) dest.i(n)
                    // belt-and-suspenders bump in case C was empty (i() didn't fire)
                    dest.bump_version()
                })
                this.watch_c(C, fn)
            }
        }
    }

    oai_enroll(target: TheC, sc: Record<string,any>): TheC {
        // Find-or-create a {watched:X} container on target, enrolling it exactly once.
        // o(sc)[0] retrieves any existing particle; on first creation enroll_watched()
        // traverses H/A*/w* to pick up any {watched:X} particles wherever they now live.
        const existing = target.o(sc)[0]
        if (existing) return existing
        const c = target.i(sc)
        this.enroll_watched()
        return c
    }

    // i_actions_to_c: declare a toggle action that controls w.c[key].
    //
    //   opts.default  (false) — value considered "off"; deleted from stashed
    //                           rather than stored when toggled back to it,
    //                           keeping stashed lean.
    //   opts.stashed  (false) — if true, reads initial value from H.stashed[key]
    //                           and writes back on every toggle.
    //   opts.label    (key)   — display label for the action button.
    //
    //   w.c[key] is initialised exactly once on first call (== null guard);
    //   subsequent calls from story_ui update the action's cls in place without
    //   re-reading stashed.
    //
    //   wa.oai() finds-or-creates the action and merges cls/icon in place,
    //   bumping the particle's version only on a real drift — same ref every
    //   tick, so the snap row doesn't churn (a replace minted a fresh ref each
    //   pass, showing up as a paired +/- in the diff).  Actions.svelte reads
    //   a.vers, so the in-place bump re-renders the toggle.
    //
    //   Pattern: delete key from H.stashed when value equals the default so that
    //   stashed omits uninteresting defaults and stays easy to inspect.
    async i_actions_to_c(w: TheC, key: string, opts: { default?: boolean, stashed?: boolean, label?: string, on_change?: (next: boolean) => void } = {}) {
        const H        = this as House
        const def_v    = opts.default  ?? false
        const do_stash = opts.stashed  ?? false
        const label    = opts.label    ?? key
        const wa       = H.o({ watched: 'actions' })[0]
        if (!wa) return

        // init w.c[key] once — reads from H.stashed if opted in
        if (w.c[key] == null) {
            w.c[key] = (do_stash ? H.stashed?.[key] : null) ?? def_v
        }

        const current = !!w.c[key]
        wa.oai({ action: 1, role: key }, {
            label,
            icon:  current ? `${label} ✓` : label,
            cls:   current ? 'toggle-on' : 'toggle-off',
            fn: () => {
                const next = !w.c[key]
                w.c[key] = next
                opts.on_change?.(next)
                // delete-on-default, as the header promises (it never did — every toggle-off WROTE
                //  `false`, so a stashed toggle could never return to "unset" and a lean stash was a lie)
                if (do_stash) { if (w.c[key] === def_v) delete H.stashed[key]; else H.stashed[key] = w.c[key] }
                H.main()
            },
        })
    }
    // i_actions_to_C: persist a toggle directly in The/Opt — no w.c mirror.
    // Particle {<key>:1} present = on, absent = off.
    // Changes fire story_save() via watch_c already wired on The_Opt in Story_plan.
    // < does it only do toggles?
    async i_actions_to_C(C: TheC, key: string, opts: { label?: string, on_change?: (next: boolean) => void } = {}) {
        const H     = this as House
        const label = opts.label ?? key
        const wa    = H.o({ watched: 'actions' })[0]
        if (!wa) return

        const current = !!C.oa({ [key]: 1 })

        wa.oai({ action: 1, role: key }, {
            label,
            icon: current ? `${label} ✓` : label,
            cls:  current ? 'toggle-on'  : 'toggle-off',
            fn: () => {
                const next = !C.oa({ [key]: 1 })
                if (next) {
                    C.oai({ [key]: 1 })
                } else {
                    C.r({ [key]: 1 },{})
                }
                opts.on_change?.(next)
                H.main()
            },
        })
    }




//#endregion
//#region Stuffing

    // top-level C + immediate C/* — one layer of version tracking.
    // catches: child sc changes (child.replace(), child.i()) that don't bubble to parent.
    stuff_matrix(C: TheC): CMatrix {
        const kids: TheC[] = C.X?.z?.filter((k: TheC) => !k.c?.drop) ?? []
        return [
            { C, version: C.version },
            ...kids.map((k: TheC) => ({ C: k, version: k.version }))
        ]
    }

    // any C ref change OR any version divergence at any position triggers an update.
    // length change catches insertions/deletions even before version comparison.
    matrix_changed(prev: CMatrix, curr: CMatrix): boolean {
        if (prev.length !== curr.length) return true
        return prev.some((p, i) => p.C !== curr[i].C || p.version !== curr[i].version)
    }

    // open Stuffing components registered for unreactive version-based updates.
    // each entry: %C watched, handler to call, last-seen C.version.
    // checked inside H.clear() after each beliefs cycle and on the 3s heartbeat.
    stuffing_registry: Map<string, StuffingEntry> = new Map()
    _stuffing_pending = false
    register_stuffing(path: string, C: TheC, handler: () => void): () => void {
        // the registry is a Map — a path COLLISION (two mounted Stuffings deliberately sharing
        //  one Modusmem stash, eg same-key sibling chunks in Cyto) would overwrite the earlier
        //   entry and its handler never fires again: a permanently EMPTY Stuffing.  The stash
        //    may be shared; the registration may not — individuate the key.
        while (this.stuffing_registry.has(path)) path += "'"
        const entry: StuffingEntry = { path, C, handler, last_matrix: [] }
        this.stuffing_registry.set(path, entry)
        if (!this._stuffing_pending) {
            this._stuffing_pending = true
            queueMicrotask(() => { this._stuffing_pending = false; this.check_stuffings() })
        }
        return () => {
            if (this.stuffing_registry.get(path) === entry) this.stuffing_registry.delete(path)
        }
    }


    _check_stuffings_throttled?: Function
    schedule_stuffing_check() {
        this._check_stuffings_throttled ||= throttle(() => this.check_stuffings(), 200)
        this._check_stuffings_throttled()
    }
    async check_stuffings() {
        const changed: StuffingEntry[] = []
        for (const e of this.stuffing_registry.values()) {
            const curr = this.stuff_matrix(e.C)
            if (this.matrix_changed(e.last_matrix, curr)) {
                changed.push(e)
            }
        }
        if (!changed.length) return
        await this.clear(async () => {
            for (const e of changed) {
                // snapshot matrix at commit time — catches any further bumps mid-clear
                e.last_matrix = this.stuff_matrix(e.C)
                e.handler()
            }
        }, 'stuffing')
    }


//#endregion
//#region w:*
    // after H.started, so storage etc is there...
    //  in an $effect in Otro
    // < we may need to do this subHouse() biz lazily, on demand in an e:do
    may_begin() {
        let H = this
        // < H.stashed.* could be used to track current something
        H.i({A:'Blank'})
        // the local git repo for test data access
        let lds = H.i({A:'Wormhole'})
        lds.i({w:'DirectoryOpener'})
        lds.i({w:'Wormhole'})
        // The top-level world.  Default Auto (the Library manager; starts H:Story when a
        //  book is activated).  ?A=<World> (parsed in Otro onto H.c.toplevel) swaps it
        //  — e.g. Editron stands up the Lies/Lang IDE and Auto never happens.  The chosen
        //  world's own handler stands up whatever it needs.
        const toplevel = (H.c.toplevel as string) || 'Auto'
        H.i({ A: toplevel }).i({ w: toplevel })

        // let S = H.subHouse('Story')
        // // S.i({ A: 'Story' }).i({ w: 'Story', Book: 'LeafFarm' })
        // S.i({ A: 'Story' }).i({ w: 'Story', Book: 'LeafJuggle' })
        // // S.i({ A: 'Story' }).i({ w: 'Story', Book: 'StuffFlipping' })
        // S.i({ A: 'Cyto'  }).i({ w: 'Cyto' })
        // S.i_elvisto(S, 'think')
    }

    async Blank(A: TheC, w: TheC) {
        w.oai({ imperfection: 1 })
    }



//#endregion
//#region w:Wormhole
    async DirectoryOpener(A, w, e, AT, wT) {
        const key = `${(this as House).name}`
        const H = this as House

        // init FileSystemHandler on A
        if (!A.c.fsh) {
            const fsh = new FileSystemHandler({
                share: { name: key },
                storeDirectoryHandle: async (handle) => {
                    await db.Handle.put({ name: key, handle })
                },
                restoreDirectoryHandle: async () => {
                    const row = await db.Handle.get(key)
                    if (!row) return null
                    try {
                        const perm = await row.handle.queryPermission({ mode: 'readwrite' })
                        if (perm === 'granted') return row.handle
                        // 'prompt' — the handle is REMEMBERED but needs re-asking, and requestPermission
                        //  outside a user gesture THROWS.  This used to run unconditionally at boot, land
                        //   in the catch, and DELETE the stored handle — so every browser restart cost the
                        //    listener their remembered share and the tap could only re-open the full
                        //     picker.  Only re-ask inside a real gesture (open_dir re-runs start() in one);
                        //      at boot, a 'prompt' handle is simply "not yet", never "gone".
                        if (perm === 'prompt' && (navigator as any).userActivation?.isActive) {
                            const got = await row.handle.requestPermission({ mode: 'readwrite' })
                            if (got === 'granted') return row.handle
                        }
                        // EXPIRED, SAID (owner 2026-11-25: "we stay on the splash when the FSA needs reopening, and it says
                        //  Handle expired…").  The folder's name rides .c so the splash and the gate can name it; dropped
                        //   the moment a real share opens (below).
                        if (perm === 'prompt') H.top_House().c.fsa_expired = String(row.handle?.name || 'your folder')
                    } catch { await db.Handle.delete(key) }   // queryPermission threw: the handle itself is dead
                    return null
                },
            })
            A.c.fsh = fsh
            const t0 = performance.now()
            await fsh.start()    // tries restore; silent if nothing stored yet
            H.atime_part('> fsh.start', performance.now() - t0)
            A.oai({ FileSystemHandler: 1, name: key })
        }

        // ── the CREDENTIALS share: a second, optional directory that holds only the keyed material ──
        //  The owner, 2026-08-11: *".jamsend defaults to in the music share, but we could put it in a
        //   credentials store location… it's not inside the root of the music share, which is often
        //    shared via other systems, so we should have a way to keep credentials and other crap out."*
        //  The leak is real and cleartext: `Swarm_account_save` (Swarm.g:2889) writes the whole account
        //   — keypair embedded — to `.jamsend/account/<prepub>/toc.snap`, and a music folder is exactly
        //    the thing people sync to a NAS, a phone, a Dropbox, or hand to a friend on a drive.
        //  Note what is and is NOT relocated.  Only `.jamsend/account` and `.jamsend/identities` carry
        //   keys (Swarm.g:2875, 2877).  `.jamsend/radiostock` is multi-GB decoded audio cache and
        //    `.jamsend/berth` is landed downloads — those BELONG beside the music and would be absurd in
        //     a credentials folder, so they stay on the base share.  Longest-prefix mounting is what
        //      lets those two verdicts coexist under one `.jamsend/`.
        //  A SECOND handle, not a second app: the same Dexie handle table, a different key.  Restore is
        //   silent and picker-free at boot; only the action below can ever open a picker, because
        //    showDirectoryPicker needs a real user gesture.
        if (!A.c.fsh_creds) {
            const ckey = `${key}:creds`
            A.c.fsh_creds = new FileSystemHandler({
                share: { name: ckey },
                storeDirectoryHandle: async (handle) => { await db.Handle.put({ name: ckey, handle }) },
                restoreDirectoryHandle: async () => {
                    const row = await db.Handle.get(ckey)
                    if (!row) return null
                    try {
                        // same 'prompt' ≠ 'gone' care as the main share above: a browser restart must
                        //  not cost someone the folder their identity lives in.
                        const perm = await row.handle.queryPermission({ mode: 'readwrite' })
                        if (perm === 'granted') return row.handle
                        if (perm === 'prompt' && (navigator as any).userActivation?.isActive) {
                            const got = await row.handle.requestPermission({ mode: 'readwrite' })
                            if (got === 'granted') return row.handle
                        }
                    } catch { await db.Handle.delete(ckey) }
                    return null
                },
            })
            const t0 = performance.now()
            await A.c.fsh_creds.start()
            H.atime_part('> fsh_creds.start', performance.now() - t0)
        }

        const fsh = A.c.fsh as FileSystemHandler

        // ── THE WAY BACK IN IS ENROLLED FIRST, ALWAYS (2026-08-13) ─────────────────────────────────
        //  This block used to sit BELOW the early return, on the "no local share" path — so the ONLY
        //   enroller of `open_dir` never ran on a tab whose share restored at boot.  Such a tab took the
        //    early return on its very first tick and spent the rest of its life with no way to open a
        //     directory at all: no button, and `boot_gate.svelte.ts` (which calls this same action's
        //      `fn`) with nothing to call.
        //  That is only cosmetic until `fsh.started` is WRONG, and `started` is a ONE-WAY LATCH:
        //   FileSystemHandler.start() sets it from the handle merely EXISTING, and the permission is
        //    queried exactly once, inside restoreDirectoryHandle, at boot.  Revoke or reset the grant on
        //     a LIVE tab — the browser lets you, from site settings — and nothing re-queries: the tab
        //      keeps `started === true`, keeps taking the early return, and can never be told otherwise.
        //       The owner, 2026-08-13: *"I reset|forgot the FSA handler on this tab and it seems not to
        //        be acquiring another."*  There was nothing left to acquire WITH.
        //  Enrolling first costs one idempotent particle on a path that already ran every tick, and the
        //   button is worth having anyway: switching folders is a thing people do, and this is the door.
        const wa = H.oai({ watched: 'actions' })
        if (!(wa.o({ action: 1, role: 'open_dir' }) as TheC[]).length) {
            H.enroll_watched()
            wa.oai({ action: 1, role: 'open_dir' }, {
                label: 'Open directory', icon: '📂', cls: 'big',
                fn: async () => {
                    // ⚠ A STALE `started` IS THE CASE THIS BUTTON NOW HAS TO SURVIVE.  With the latch
                    //  wrongly true both guards below are skipped and the tap is a silent no-op — the
                    //   button exists and does nothing, which is worse than no button.  A click IS a
                    //    user gesture, so this is the one place allowed to ask the browser the question
                    //     nobody else asks: is this handle still ours?  If not, forget it locally and
                    //      fall through to the ordinary re-acquire below.
                    const before = fsh.handle
                    let recovered = false
                    if (fsh.started && fsh.handle) {
                        let held = false
                        try {
                            held = (await (fsh.handle as any).queryPermission({ mode: 'readwrite' })) === 'granted'
                            if (!held) held = (await (fsh.handle as any).requestPermission({ mode: 'readwrite' })) === 'granted'
                        } catch { held = false }   // a dead handle throws — that is an answer, not an error
                        if (!held) {
                            // stop() clears handle, list, file_handles and the `started` latch — but it
                            //  does NOT delete the stored Dexie row, deliberately: start() below re-tries
                            //   the remembered handle under this same gesture, and only a handle that is
                            //    genuinely gone falls through to the picker.
                            await fsh.stop()
                            A.c.DL = null; A.c.nav = null
                        }
                    }
                    // inside the tap's gesture, a REMEMBERED handle can be re-granted without the
                    //  picker: start() retries restore, and restoreDirectoryHandle's requestPermission
                    //   is allowed to run now (userActivation).  Only a listener with no stored share
                    //    — or a dead handle — sees the picker.
                    if (!fsh.started) await fsh.start()
                    if (fsh.started && before && fsh.handle === before) recovered = true
                    // ── AND ON A HEALTHY SHARE IT IS THE SWITCH-FOLDERS DOOR ────────────────────────
                    //  Both guards above are skipped when the share is fine, so this tap used to be a
                    //   silent no-op that still nulled `nav` and `meander_stood` on the way out — a
                    //    button that does nothing but wobble, which is worse than no button, and it made
                    //     this action's own "switching folders is a thing people do" comment false.
                    //  `recovered` is the one case that must NOT re-ask: a dead grant we just healed
                    //   silently should end there, not walk the person into a picker they did not want.
                    //  A CANCELLED PICKER IS A NO-OP, NOT AN ERROR. `requestDirectoryAccess` throws on
                    //   dismiss; letting that escape would abort before the resets and, worse, leave a
                    //    half-torn share on the recovery path. Swallow it and fall to the no-change exit.
                    if (fsh.started && !recovered) {
                        try { await fsh.requestDirectoryAccess() } catch { /* dismissed */ }
                    }
                    if (!fsh.started) {
                        try { await fsh.requestDirectoryAccess() } catch { /* dismissed */ }
                    }
                    // NOTHING CHANGED ⇒ CHANGE NOTHING.  Tapping and dismissing, or re-granting the same
                    //  folder, must not restart the wander or tear the nav down: those resets exist for a
                    //   DIFFERENT tree, and firing them on an unchanged one costs a full re-walk and a
                    //    re-decided app-tree verdict for no reason.
                    if (fsh.handle === before && fsh.started) return
                    // A GRANT RESTARTS THE WALK COUNT.  `meander_stood` is per-SESSION and the wander
                    //  is about to begin again over a DIFFERENT tree — left alone, the count carries
                    //   the previous nav's hundreds into the new share's first probe read, the shelf
                    //    watch can never reach its honest "no music in your share" branch (that needs
                    //     walked==0), and its 15s patience grades the NEW share against the OLD
                    //      share's stalled progress (the empty-share fail-noise, Supervisor_todo §0).
                    H.top_House().c.meander_stood = 0
                    A.c.nav = null                 // a granted local dir overrides the cloud
                    // …and the app-tree verdict was about the OLD share.  Someone who grants the repo
                    //  and then grants their music folder must be re-decided, or they keep a 'share'
                    //   verdict earned by a tree they no longer have and silently get no Books.
                    A.c.app_tree_checked = null; A.c.app_tree = null
                    await w.r({ wants_directory: 1 }, {})
                    H.i_elvisto(H, 'think')
                    // the answer, for a caller that must know whether a folder now stands (the Door's "open a
                    //  folder", boot_gate.open_folder_again) — a dismissed picker resolves too.  open_share ignores it.
                    return fsh.started ? 'granted' : ''
                },
            })
        }

        // "give us a directory to put credentials in — create it just for this app" (the owner).  An
        //  ACTION rather than a face because that is what this seam already speaks, and because the FSA
        //   picker must be inside a real gesture; a tap is the only place that is true.
        //  Offered always, and harmless until used: with no credentials folder granted, `.jamsend` stays
        //   in the share exactly as it does today.  Re-tapping it re-points the mount (MountNav.mount
        //    replaces a point rather than stacking), which is how someone MOVES their credentials.
        //  ⚠ STILL OWED, and deliberately not done unattended: granting a new folder does not remove the
        //   account snap already sitting in the music share.  Sweeping the old copy is deleting key
        //    material — it needs the person's explicit yes, and a face to ask it in.
        if (!(wa.o({ action: 1, role: 'creds_dir' }) as TheC[]).length) {
            wa.oai({ action: 1, role: 'creds_dir' }, {
                label: 'Credentials folder', icon: '🔑', cls: '',
                fn: async () => {
                    await A.c.fsh_creds.requestDirectoryAccess()
                    A.c.creds_mounted = null          // re-mount on the next Wormhole() tick
                    H.i_elvisto(H, 'think')
                },
            })
        }

        // ── if directory is open: expose DL, ensure it's expanded ────────
        //  ⚠ THE RETURN MOVED DOWN HERE (2026-08-13), below BOTH action enrollments — it used to sit
        //   above them, and this whole function's remaining body is the no-share fallback.  `creds_dir`
        //    had the same defect as `open_dir` and a sharper version of it: its entire purpose is to move
        //     keys OUT of a music share, so the only tab that ever wants it is one that HAS a share —
        //      exactly the tab that returned before reaching it.  A control unreachable from the state
        //       that needs it is not a control.
        if (fsh.started && fsh.list) {
            // this is a DL:
            A.c.DL = fsh.list
            if (!fsh.list.expanded) {
                const t0 = performance.now()
                await fsh.list.expand()
                H.atime_part('> fsh.list.expand', performance.now() - t0)
                this.main()
            }
            // …UNLESS ITS GRANT LAPSED UNDER US (2026-11-25): the account mirror's write was refused (Auto sets fsa_lapsed).  Ask the
            //  handle; while it is not granted, hold the OPEN SHARE bar up (open_dir's tap re-grants a stale handle in its gesture).
            //   Still granted means the refusal was something else: say so once and stand down.
            if (H.top_House().c.fsa_lapsed) {
                let perm = 'granted'
                try { perm = await (fsh.handle as any).queryPermission({ mode: 'readwrite' }) } catch { perm = 'gone' }
                if (perm !== 'granted') {
                    if (!H.top_House().c.disk_gated) console.warn(`📁 the grant to ${fsh.list.name} lapsed (${perm}) — asking to re-open it`)
                    H.top_House().c.disk_gated = true
                    H.top_House().c.fsa_expired = String(fsh.list.name || 'your folder')
                    return
                }
                if (!H.top_House().c.disk_gated) console.warn(`📁 a write to ${fsh.list.name} was refused, yet its grant still reads granted — not asking`)
                delete H.top_House().c.fsa_lapsed
            }
            H.top_House().c.disk_gated = false   // a real share is open — drop any FaceSucker gate
            delete H.top_House().c.fsa_expired
            // a folder has been opened in this browser (boot_gate's FSA_EVER): later asks are a re-open, worded shorter
            try { localStorage.setItem('fsaEver', '1') } catch {}
            w.i({ see: `📁 ${fsh.list.name} (${fsh.list.files.length} files)` })
            return
        }

        // ── no local share → fall back to the cloud (OPFS seeded from github),
        //     which is what lets Story run out on the web with no directory picker.

        // ── under a boot_role the OPFS-from-github cloud is illegal.  That cloud is a
        //   github-seeded shadow disk — honest for a param-less Auto demo out in the world, but a
        //    lie under a dev boot, which must read|write the REAL project tree.  So we never mount
        //     it here: we raise %disk_gated, the Butler/BootGate tap ("open share") is what
        //      dismisses it, and the open_dir action above is the only way in.
        //  ⚠ boot_role is NO LONGER only ?E=/?B=: BigQualand stamps one on EVERY Big*land page
        //   (sound→runner, word→editor), so this branch is also the END-USER FSA ask — a listener
        //    with no share lands here and must be offered the tap (which is correct: their share
        //     is their music).  What a listener does NOT get this way is the app's own wormhole
        //      (Story/Sounditron toc.snaps live in the repo, not in anyone's music folder) — that
        //       needs the cloud COMPOSED UNDER their grant, not replaced by it.  The virtualiser
        //        design lives in Supervisor_todo §0; until it lands, a non-dev listener runs with
        //         ghosts from the bundle and no Books, which the Supervisor should say out loud.
        if (H.top_House().c.boot_role) {
            // PERSIST THE LISTEN-ONLY CHOICE ACROSS RELOAD (Onboarding §3, owner confirmed: "reload after refusing
            //  asks again").  A human who chose "listen without a folder" must not be re-nagged every visit —
            //   restore that choice from the stash (Dexie-backed, written by boot_gate.listen_only) into the
            //    runtime `listen_choice` flag, so the branch below stands the gate down without asking again.
            //  ⚠ NO `!c.book` GUARD: BigQualand stamps `book='Sounditron'` on EVERY end-user page, so a `!book`
            //   guard silently skipped the restore on every real tab (the "asks again" bug — the same `book`
            //    footgun as the refuse tailspin).  It stays Book-inert anyway: a dev/CredRunner boot never wrote
            //     the 'thin' stash key, so `get('mode')` returns null and nothing restores.  Only fires when the
            //      choice isn't already live; a folder user never reaches here (the local-share path above returns
            //       first), so a stale 'thin' can't trap a folder life — and "open a folder" clears the key.
            if (!H.top_House().c.listen_choice) {
                try { if (H.top_House().imem('share').get('mode') === 'thin') H.top_House().c.listen_choice = 1 } catch (e) {}
            }
            // &remoteWormhole=1 runner: NO FaceSucker — the real tree arrives over the channel from a trusted
            //  editor (method:remoteWormhole).  w:Lies drives the beg→grant→install (Lies_remote_wormhole_step
            //   off Lies_aim); here we only REFLECT A.c.nav.  Until it installs, A.c.nav stays unset, every
            //    rw-op returns "nav not ready", and Lies waits on its Wafts — the intended gum-up.
            if (H.top_House().c.remote_wormhole && H.top_House().c.boot_role === 'runner') {
                const installed = (A.c.nav as any)?.is_remote
                return w.i({ see: installed ? '🛰️ remote Wormhole (editor-proxied)' : '🛰️ begging editor for Wormhole access…' })
            }
            // 🎧 LISTENING-ONLY (2026-08-15, MobilenoFSA_todo).  A plain Big*land visitor whose
            //  browser HAS no directory picker — every phone, Brave-by-default, Firefox, Safari —
            //   can NEVER dismiss this gate: until 83244ad6 (2026-08-11) they fell through to the
            //    OPFS cloud and listened fine; after it they were locked out entirely, first field
            //     day's finding.  Standing the gate DOWN keeps that commit's actual guard (it is
            //      against mounting the github-seeded OPFS shadow disk as user data — we return
            //       WITHOUT mounting anything): identity rides Dexie (Swarm_boot_seed's first
            //        look), audio needs only the AC half of the tap, and rw-ops stay "nav not
            //         ready" exactly as the gated path leaves them.  A dev/book boot (?E=/?B=,
            //          the daemon, CredRunner) carries c.book and KEEPS the gate — it needs the
            //           real tree, and its jsdom also lacks the picker, which is why capability
            //            alone is not the test.  disk_gated is cleared, not just left unset: this
            //             runs every Wormhole tick and an earlier pass may have raised it.
            // …OR by CHOICE (owner 2026-08-31: "can I just decline the FSA request to get it to store
            //  only with OPFS?").  A capable browser whose human declined the picker and chose "listen
            //   without a folder" (boot_gate.listen_only → the runtime `listen_choice` flag) gets the
            //    SAME listen-only life as a no-picker browser: identity in Dexie, pool/ in OPFS, no
            //     folder ever asked again this session.  The flag rides `.c` (never snapped) and a
            //      reload forgets it — a fresh boot asks fresh, which is the honest default.
            // AN EXPLICIT REFUSE OVERRIDES THE `book` GATE (owner 2026-08-31: "the refuse button isn't
            //  getting us out of a keep-asking tailspin").  The `!book` guard was written when `book`
            //   meant a dev ?E=/?B= boot that must load the real tree — but BigQualand now DEFAULT-stamps
            //    `book='Sounditron'` on EVERY /BigSoundland end-user page (BigQualand.svelte.ts:57,
            //     BigSoundland `boot_param('B') || 'Sounditron'`), so `!book` was false for every real
            //      listener and the listen_choice branch could never fire — refuse set the flag, the next
            //       Wormhole tick skipped this branch and re-raised disk_gated=true, the tailspin.  A human
            //        clicking "listen without a folder" is an unambiguous choice that must WIN even on a
            //         page with a resident Book; no headless boot (CredRunner/daemon/jsdom) ever sets
            //          listen_choice, so the no-picker AUTO path below still keeps its `!book` guard — a
            //           book boot in jsdom (no picker, book set, no click) still holds the gate for the tree.
            // THE `!book` GUARD LOCKED OUT EVERY PHONE (2026-10-22, the owner on Brave/Android off-LAN: "an open share button
            //  that wouldn't go away (or operate)").  The paragraph above already says why: BigQualand stamps book='Sounditron'
            //   on EVERY end-user page, so `!book` was false for every real listener and the no-picker AUTO path never fired —
            //    a phone sat on the gate with Brave's advice beneath a button that can never succeed.  What the guard is FOR is
            //     the headless boots (the daemon, CredRunner, Story CLI) that also lack a picker but must keep the tree; those all
            //      run under jsdom, and a dispatch tab says so with ?B=.  So that is the test now: a real browser with no picker
            //       and no ?B= is a listener, whatever default Book its page carries.
            const headless = typeof navigator !== 'undefined' && /jsdom/i.test(String(navigator.userAgent || ''))
            const dispatch = typeof location !== 'undefined' && new URLSearchParams(location.search || '').has('B')
            const listener = !H.top_House().c.book || (!headless && !dispatch)
            if (typeof window !== 'undefined'
                && (H.top_House().c.listen_choice
                    || (listener && typeof (window as any).showDirectoryPicker !== 'function'))) {
                H.top_House().c.disk_gated = false
                H.top_House().c.listen_only = true
                // MORTALITY MITIGATION (MobilenoFSA_todo §0 #2): a shareless listener's identity
                //  lives only in this browser's Dexie — "clear browsing data" is key death until
                //   Linked Devices (§3) can travel it.  Ask the browser to pin our storage: best-
                //    effort in a plain tab, AUTO-granted once installed as a PWA.  Guarded on a
                //     runtime .c flag (never snapped) so the idempotent call fires once per session,
                //      not on every Wormhole tick this branch runs.
                if (!H.top_House().c.persist_asked && typeof navigator !== 'undefined') {
                    H.top_House().c.persist_asked = true
                    try { (navigator as any).storage?.persist?.() } catch {}
                }
                // THE POOL WRAP (Portability_todo §0 "the one gap"): a shareless phone never got a
                //  MountNav, so Wormhole_mount_pool — gated on mn.is_mounted — never fired and the
                //   SoundPool stayed dark even in a secure context.  Stand a MINIMAL MountNav over an
                //    empty base (a nav that owns nothing: every non-pool path is honestly null/no-op,
                //     exactly right for a listener with no library) so the OPFS `pool/` mount has a
                //      MountNav to attach to.  Guarded on a runtime .c flag so it stands once per
                //       session, and only when OPFS actually exists (a secure context: https or
                //        localhost — over plain http on a LAN ip navigator.storage is absent, so the
                //         pool mount answers 'unavailable' and this stays a harmless empty MountNav).
                //  Wormhole_mount_pool runs every Wormhole tick (below), but this branch returns early,
                //   so we call it here to light the pool this same tick.
                if (!A.c.nav && typeof navigator !== 'undefined' && (navigator as any).storage?.getDirectory) {
                    A.c.nav = new MountNav({ label: 'listen-only' }, 'listen-only')
                    this.Wormhole_mount_pool(A)
                }
                return w.i({ see: H.top_House().c.listen_choice ? '🎧 listening only — no folder by choice (music pools in browser storage)' : '🎧 listening only — this browser cannot open a folder' })
            }
            H.top_House().c.disk_gated = true
            return w.i({ see: `📁 open a share — OPFS disabled under ?${H.top_House().c.boot_role === 'editor' ? 'E' : 'B'}=` })
        }

        // already on the cloud backend: report and stop.  A.c.nav set directly
        //  pre-empts the WormholeNav(DL) the Wormhole worker would build, so
        //   production never learns which backend it reads through.
        if ((A.c.nav as any)?.is_opfs_github || (A.c.nav as any)?.is_origin) return w.i({ see: `☁️ ${(A.c.nav as any).label}` })

        // Mount the cloud nav fire-and-forget, OFF the tick mutex: a fresh seed is
        //  hundreds of github fetches and awaiting it here would freeze ticks (and a
        //   marker-skipped remount on a return visit is near-instant).  Progress and
        //    outcome ride A.c.* — runtime refs, never snapped, so mutating them from
        //     the promise outside the mutex is safe; we only re-enter via H.main().
        if (!A.c.nav && !A.c.cloud_mounting && !A.c.cloud_error) {
            A.c.cloud_mounting = true
            // ONE SOURCE FIRST (wormhole_serve.ts, 2026-12-01): the server that sent this page serves its tree too — read a file at a
            //  time, fresh by stamp, no seed of the whole repo from github — and writes land in the same OPFS scratch the github
            //   overlay used.  So a folderless page (the land page) reads its Books from the code it is running, and a Story can stand
            //    in it (Journal: "Story here — or there").  A server with no tree (a static host) falls back to the github seed as before
            mount_opfs_scratch_nav(JAMSEND_SOURCE).catch(() => null)
                .then(scratch => mount_origin_nav({ scratch }))
                .catch(e => {
                    console.warn(`☁️ no origin tree (${e}) — seeding the github mirror`)
                    return mount_opfs_github_nav(JAMSEND_SOURCE, {
                        onProgress: (done, total) => { A.c.cloud_progress = `${done}/${total}`; H.main(true) },
                    })
                })
                .then(nav => { A.c.nav = nav; A.c.cloud_mounting = false; H.main(true) })
                .catch(err => { A.c.cloud_mounting = false; A.c.cloud_error = String(err); H.main(true) })
        }
        if (A.c.cloud_mounting) return w.i({ see: `☁️ seeding ${A.c.cloud_progress ?? '…'}` })

        // cloud fell over (offline / private repo / no OPFS): say so and offer a retry;
        //  the Open-directory action above remains the way in meanwhile.
        if (A.c.cloud_error) {
            if (!(wa.o({ action: 1, role: 'retry_cloud' }) as TheC[]).length) {
                wa.oai({ action: 1, role: 'retry_cloud' }, {
                    label: 'Retry cloud', icon: '☁️', cls: 'big',
                    fn: async () => { A.c.cloud_error = null; A.c.cloud_progress = null; H.i_elvisto(H, 'think') },
                })
            }
            return w.i({ see: `📭 cloud failed (or Open directory): ${A.c.cloud_error}` })
        }
    }
    // ── Wormhole ─────────────────────────────────────────────────────────────────
    // Generic file-backed toc store.  Any House/work that wires up a directory
    // handle (A.c.DL) gets transparent filesystem access through this actor.
    //
    // The toc format is the snap line codec: steps partition the tree, notes hang
    // below them — that structure is general enough for any project, not just Story.
    //
    // op: 'read_toc'   → reads toc.snap.
    //                    reply: { toc_snap: string } | { not_found:true, toc_snap:'' }
    //
    // op: 'write_toc'  → writes wh_data (string) to toc.snap
    //                    reply: { ok: true }
    //
    // op: 'read_snap'  → reads NNN.snap by wh_step number
    //                    reply: { snap: string } | { not_found: true }
    //
    // op: 'write_snap' → writes wh_data to NNN.snap
    //                    reply: { ok: true }
    
    // Wormhole_park — run one queue op OFF Atime.  Launch once — one op in flight per queue,
    //  preserving do()'s serial order — stash the settled reply on the wrapper's .c (off-snap;
    //   mutating .c from a promise outside the mutex is the A.c.cloud_* pattern), wake a pass, and
    //    hand the reply to done() on that later pass, back inside Atime.
    //
    //  WHICH BACKENDS NEED THIS: **all of them**.  This header used to say "for an Atime-async
    //   backend (nav.atime_async: method:remoteWormhole)", which reads as though the remote proxy is
    //    the hazard and a local nav is safe.  It is not, and the usual nav here is the LOCAL FSA one.
    //     The two failure modes differ only in how they look:
    //      • remote (atime_async) — a GUARANTEED SELF-DEADLOCK.  Its promise settles off an inbound
    //         frame that itself needs Atime to deliver, so an inline await starves its own reply and
    //          every op sits its full timeout.  Deterministic, so it got noticed and got this fix.
    //      • LOCAL FSA — an UNBOUNDED STALL.  read_file/getFile/createWritable are permission-gated
    //         user-space browser calls with no timeout; they are not memory.  Usually microseconds,
    //          which is exactly why inline looked safe — and then one hung handle holds the global
    //           beliefs mutex forever, no House drains, all_clear() never returns, and the tab keeps
    //            LOOKING alive because socket_heard is stamped off-think (2026-08-04: a wedge held by
    //             `H:Mundo rw_op` beside a "read STUCK 278s — no reply landed at all"; same event).
    //  So do not read the atime_async branch below as "remote is the dangerous one".  Read it as:
    //   remote CANNOT work inline, local MERELY USUALLY DOES.  Rare-but-fatal is still fatal.
    //
    //  RETRY (2026-08-04) — "so writes can assume they worked".  An op that overruns
    //   WH_OP_TIMEOUT_MS is ABANDONED and tried again, up to WH_OP_TRIES, with a linear backoff;
    //    only then does the caller get an error.  Three holes this closes, all of which used to
    //     end in a permanent silent stall:
    //      • an op that never settles held `queue.c.inflight` FOREVER — one hung FSA handle and
    //         that whole Wormhole queue was dead for the life of the tab, with nothing to see.
    //      • a stale slot is now freed by WHICHEVER op the pump reaches first, not only by the
    //         stuck op itself — otherwise the queue stays hostage until the pump comes back round.
    //      • an abandoned attempt that settles LATE can no longer clobber a newer one: each launch
    //         carries a generation, and a settle from a superseded generation is dropped.
    //   Retry is for TRANSIENT failure only.  `not_found` is a valid answer, not an error, and a
    //    reply marked `fatal` (a .jamsend refusal, an unknown op) is a decision — neither is retried.
    Wormhole_park(queue: TheC, wrap: TheC, run_op: () => Promise<any>, done: (reply: any) => void, label = '', exclusive = false, key = label, local = false) {
        if (wrap.c.reply) {
            // ⏱ one line per op, three spans (2026-09-16, the "code-opening production line" hunt):
            //  queue→launch = pump latency (how long the req sat before a drain launched it),
            //  launch→settle = the backend's own time (FSA / remote round-trip),
            //  settle→done = the WAKE gap (the promise settled, ponder_now fired — how long until a
            //   pass actually handed the reply on).  All on .c + console; nothing snaps.  A span that
            //    is ≫ the others names the hop; do not tune anything until it has.
            const t_done = Date.now()
            const enq = Number(wrap.c.enq_at ?? 0), lau = Number(wrap.c.started_at ?? 0), set = Number(wrap.c.settled_at ?? 0)
            if (enq && lau && set && t_done - enq > 300)
                console.log(`⏱ wormhole ${(wrap.c.label as string) || '?'} total ${t_done - enq}ms — queue→launch ${lau - enq} · launch→settle ${set - lau} · settle→done ${t_done - set}${Number(wrap.c.tries ?? 1) > 1 ? ` · tries ${wrap.c.tries}` : ''}`)
            wrap.c.handed = 1
            done(wrap.c.reply); return
        }
        const H = this as House
        const now = Date.now()
        wrap.c.enq_at ??= now
        wrap.c.exclusive = exclusive ? 1 : undefined   // stamped at ENQUEUE (not launch) so a waiting write is visible to the yield rule below
        wrap.c.key = key
        wrap.c.local = local ? 1 : undefined
        // WHICH op — a retry line that doesn't name its subject is no better than silence (the first
        //  cut of this printed a bare "wormhole op overran 5000ms" and left you guessing).  Stamped on
        //   the wrap too, so it reads off the queue in a snap as well as in the console.
        if (label && !wrap.c.label) wrap.c.label = label
        const what = (wrap.c.label as string) || '?'

        // The in-flight set is RECOMPUTED from the queue each pass, never carried in a counter or a
        //  single `queue.c.inflight` slot: a counter drifts the moment one abandon path is missed, and
        //   drift here means a permanently-throttled Wormhole with nothing to see.  Reaping a stale
        //    peer HERE also means a hung op is cleared by whichever wrapper the pump reaches first,
        //     rather than only by itself.
        const peers = (queue.o({ req: 1 }) as TheC[]).filter(r => r !== wrap && r.c.inflight)
        for (const p of peers) {
            if (now - Number(p.c.started_at ?? now) > ((p.c.exclusive || p.c.local) ? WH_OP_WRITE_TIMEOUT_MS : WH_OP_TIMEOUT_MS)) {
                p.c.gen = Number(p.c.gen ?? 0) + 1
                p.c.inflight = undefined
            }
        }
        const live = peers.filter(p => p.c.inflight)

        // LOCAL disk never loses a promise — it only takes long (host fsync under load: a 700B write+fsync
        //  measured 0.35–1.3s from the container, 2026-09-16, loadavg 12).  Abandoning a slow local READ
        //   at 5s and re-launching it just ADDED an FSA op on top of the one still running — measured
        //    `read Ghost/N/Tribunal.g total 24830ms · tries 3` beside a 33s toc write.  So a local op,
        //     read or write, gets the long window; only a REMOTE read (a reply can genuinely be lost —
        //      RemoteWormholeNav's reused-seq drop) keeps the short one and its re-emit.
        const window_ms = (exclusive || local) ? WH_OP_WRITE_TIMEOUT_MS : WH_OP_TIMEOUT_MS
        if (wrap.c.inflight) {
            if (now - Number(wrap.c.started_at ?? now) < window_ms) return   // still within its window
            // OVERRUN — abandon this attempt.  The underlying promise may still settle much later;
            //  the generation bump is what makes that harmless.
            wrap.c.gen = Number(wrap.c.gen ?? 0) + 1
            wrap.c.inflight = undefined
            wrap.c.timed_out = Number(wrap.c.timed_out ?? 0) + 1
            console.log(`🗂⚠ wormhole ${what} overran ${window_ms}ms — retrying (attempt ${Number(wrap.c.tries ?? 0) + 1}/${WH_OP_TRIES})`)
        }

        // CONCURRENCY — reads fan out, writes run alone.
        //  The first cut of this parked ONE op per queue, inheriting the remote proxy's serial
        //   discipline.  For local disk that was a throughput DISASTER: do() pumps every req at a
        //    level in ONE pass (`for (const req of level) await this._req_do_one(...)`), so the old
        //     inline path drained the WHOLE queue per pass — and one-at-a-time turned N reads into
        //      ~2N passes (launch on one, deliver on the next).  That was "why does it suck at reading
        //       from FSA now" (2026-08-04), and it was self-inflicted.
        //  Ordering is kept where it actually matters: an exclusive op (any write) waits for reads to
        //   drain and blocks everything while it runs, so a read can never overtake a write to the
        //    same path.  Independent reads have no such hazard and shouldn't queue behind each other.
        //  PER-PATH, not per-queue (2026-09-16).  "Writes run alone" was queue-wide, so a click that
        //   writes today's Aside toc (3–5s of FSA on the owner's box) made the doc READ the same click
        //    asked for wait behind it — measured `read Ghost/N/Tribunal.g queue→launch 5272ms ·
        //     launch→settle 62ms`: the read itself was 62ms; it sat 5.2s behind an unrelated write.
        //      That was the whole click→dock gap.  The ordering hazard a write guards against is real
        //       only for ITS path — a read must not overtake a write of the SAME file, and two writes
        //        of one file must not interleave — so the exclusion is keyed by path (`key`, the
        //         label's path by default: `<op> <path>`), and unrelated ops pass each other.
        const same = (p: TheC) => p.c.key === key
        if (live.some(p => p.c.exclusive && same(p))) return           // a write of MY path holds me
        if (exclusive && live.some(same)) return                       // my write waits for ops on my path
        if (live.length >= WH_OP_PARALLEL) return                      // fan-out ceiling (reads and writes alike)
        //  READS FIRST, WRITES WHEN QUIET (2026-09-16).  Even with per-path exclusion the browser's own
        //   FSA backend contends: a read that launched WHILE a write was in flight measured 3.3–5.9s
        //    (`read Ghost/S/Swarm.g launch→settle 5908` beside two 8.9s writes) against 62ms alone.
        //     Nobody is waiting on a save — the Aside toc, the Keep, a socklog dump — while someone IS
        //      waiting on every read (a click, a Waft load, a Book step).  So a write launches only
        //       when no read is waiting or running, bounded by WH_WRITE_YIELD_MS so a read storm can't
        //        starve it.  Reads never yield to anything.
        if (exclusive && now - Number(wrap.c.enq_at ?? now) < WH_WRITE_YIELD_MS) {
            const reads_about = (queue.o({ req: 1 }) as TheC[]).some(r => r !== wrap && !r.c.exclusive && !r.sc.finished && !r.c.reply)
            if (reads_about) return
        }
        if (wrap.c.retry_at && now < Number(wrap.c.retry_at)) return   // backing off between attempts

        const tries = Number(wrap.c.tries ?? 0)
        if (tries >= WH_OP_TRIES) {
            done({ error: `wormhole ${what} failed after ${tries} attempts (${Number(wrap.c.timed_out ?? 0)} timed out)`, fatal: 1 })
            return
        }

        const gen = Number(wrap.c.gen ?? 0)
        wrap.c.tries = tries + 1
        wrap.c.started_at = now
        wrap.c.inflight = run_op().then(r => r ?? {}, e => ({ error: String(e) })).then(reply => {
            if (Number(wrap.c.gen ?? 0) !== gen) return           // superseded — we already gave up on this attempt
            wrap.c.inflight = undefined
            // transient failure with attempts left → back off and let the pump have another go
            if (reply?.error && !reply.fatal && Number(wrap.c.tries ?? 0) < WH_OP_TRIES) {
                wrap.c.retry_at = Date.now() + WH_OP_RETRY_MS * Number(wrap.c.tries ?? 1)
                H.ponder_now()
                return
            }
            wrap.c.reply = reply
            const settled = wrap.c.settled_at = Date.now()
            const thinks_at_settle = Number(H.c.thinks_n ?? 0)
            H.ponder_now()
            // THE HAND-ON GUARD (2026-11-03): a read_toc settled in 5ms sat 48.9s before a pass handed it on (settle→done), the drain
            //  dog silent and the ambient tick starved by runner_ask's polls — a Book NEVER STARTED.  So each settled reply checks
            //   once: not handed on in 1.5s → say why, in one line, and drive the House's drain
            setTimeout(() => {
                if (wrap.c.handed || wrap.c.settled_at !== settled) return
                const now = Date.now()
                const line = `📭 wormhole ${what} answered ${now - settled}ms ago, not handed on — H:${H.name} stopped=${H.stopped ? 1 : 0} started=${H.started ? 1 : 0} todo=${H.todo.length} why=${H.c.drain_why ?? '—'} drained ${now - Number(H.c.drain_at ?? 0)}ms ago (${H.c.drain_tag ?? '?'}) · Wormhole ran ${now - Number(H.c.wormhole_ran_at ?? 0)}ms ago · thinks since ${Number(H.c.thinks_n ?? 0) - thinks_at_settle} · todo [${H.todo.map((t: TheC) => t.c.push_tag ?? '?').join(' ')}] · driving it`
                console.warn(line)
                H.diag(line)
                const M = H.top_House() as any
                M.c.drain_stuck_n = (M.c.drain_stuck_n ?? 0) + 1
                const ring = (M.c.drain_stuck ??= []) as string[]
                ring.push(`${line} @${now % 100000}`)
                if (ring.length > 20) ring.splice(0, ring.length - 20)
                if (H.stopped) return
                H.answer_calls_waiting = false
                H.ponder_now()
            }, 1500)
        })
    }

    // Wormhole_compose_app_tree — give a LISTENER's share the app's own tree.
    //
    //  The problem is stated in full at the boot_role branch above: a real person grants their MUSIC
    //   folder, which carries no `wormhole/Story/Sounditron/toc.snap`, so they get no Books, no spine
    //    and no arrival.  The app has only ever worked because the developer's share IS the repo.
    //  So: keep their share as the base — it is their music, and it must stay the thing every read of
    //   an album goes to — and MOUNT the app's own tree at `wormhole/`, served by the OPFS-from-github
    //    backend that already exists for the no-share case.  Composed UNDER the grant, not replacing it.
    //
    //  Once per grant, and never on evidence we do not have: `app_tree_decision` believes an absence
    //   only from a successfully expanded root that listed directories and had no `wormhole` among
    //    them.  On a developer's checkout that is a 'share' verdict and NOTHING here fires — which is
    //     also why installing this is safe ahead of anyone testing it on a music-only folder.
    //  The seed is fire-and-forget OFF the tick mutex for the same reason the no-share cloud mount is
    //   (hundreds of github fetches would freeze ticks); progress rides A.c.*, which are runtime refs.
    // Wormhole_is_repo — is this tab's FSA share the jamsend CHECKOUT itself (the developer's ./), not a music folder?
    //  Asked FIRST by anything that would otherwise probe the share for repo-only files (.env.cluster-*, src/, Ghost/),
    //   so a listener's share is never walked for files that cannot be there.  true|false off the expanded root's
    //    directory names (wormhole + Ghost + src), undefined until the root has been listed.  Latched per handle on A.c.
    Wormhole_is_repo(): boolean | undefined {
        const A = this.top_House().o({ A: 'Wormhole' })[0] as TheC | undefined
        const DL = A?.c.DL as DirectoryListing | undefined
        if (!A || !DL) return undefined
        if (A.c.repo_of === DL) return !!A.c.repo
        if (!DL.expanded || !DL.directories?.length) return undefined
        const names = new Set(DL.directories.map(d => d.name))
        A.c.repo = ['wormhole', 'Ghost', 'src'].every(n => names.has(n)) ? 1 : 0
        A.c.repo_of = DL
        return !!A.c.repo
    }

    Wormhole_compose_app_tree(A: TheC, DL: DirectoryListing) {
        const H = this as House
        if (A.c.app_tree_checked) return
        const mn = A.c.nav as any
        if (!mn?.is_mounted) return
        const verdict = app_tree_decision({
            expanded: !!DL.expanded,
            names: (DL.directories ?? []).map((d: any) => d.name),
            boot_role: H.top_House().c.boot_role as string | null,
        })
        A.c.app_tree = verdict
        // 'unknown' is the one verdict we do NOT latch: it means we had no evidence yet (an unexpanded
        //  or empty listing), so a later tick with a walked root gets to decide properly.
        if (verdict === 'unknown') return
        A.c.app_tree_checked = true
        if (verdict !== 'mount') return

        // STAND IT NOW, in this tick (AppTreeNav, MountNav.svelte.ts): writes go to the share's own
        //  `.jamsend/wormhole/` from this instant, and reads that miss there wait for the cloud.  The old
        //   shape mounted only when github answered, and a write in that window created
        //    `<music>/wormhole/` — which flipped every later boot to 'share' (the 940f stall).
        // LAZY, not the eager seed (the owner, 2026-08-12): *"just the Sounditron toc.snap needs
        //  downloading initially, each step may only download if it wants diffing."*  One git Trees
        //   call indexes the repo and then listing is free; a blob is fetched only when something
        //    actually reads it.
        //  `seed_only`: OPFS scratch is no longer where this app's writes live, so an older session's
        //   scratch must not shadow the Book.  The cloud is a checkout of the repo, so its books sit at
        //    `wormhole/Story/…` inside it — AppTreeNav's `lower_at` puts that prefix back.
        A.c.app_tree = 'mounting'
        // THE ORIGIN FIRST (2026-11-17, OriginNav.svelte.ts): the server that sent this code serves the tree it
        //  reads, so they cannot disagree; github `main` lags every unpushed commit.  A server without the route
        //   (a static host, an older build) rejects, and the github mirror stands as before.
        const cloud = mount_origin_nav()
            .catch(e => { console.warn(`☁️ no origin tree (${e}) — the github mirror`); return mount_lazy_github_nav(JAMSEND_SOURCE, { seed_only: true }) })
            .then(nav => {
                A.c.app_tree = 'mounted'
                H.main(true)
                return nav
            })
            .catch(err => {
                // a failed seed leaves writes where they belong and reads with no Books: nothing
                //  broken, and the person still has their music.  Say it out loud rather than retry.
                A.c.app_tree = 'failed'; A.c.app_tree_error = String(err); H.main(true)
                return null
            })
        mn.mount('wormhole', new AppTreeNav(mn.base, `${APP_DATA_DIR}/wormhole`, cloud, 'wormhole'), { label: `app tree (${APP_DATA_DIR}/wormhole + cloud)` })
    }

    // Wormhole_mount_creds — point the two keyed paths at the credentials folder, if one was granted.
    //  Idempotent and cheap: one latch check per tick.  `.jamsend/radiostock` and `.jamsend/berth` are
    //   deliberately NOT mounted — they are cache and downloads, they belong beside the music, and
    //    longest-prefix resolution keeps them on the base while their siblings move.
    //  `inner` strips the `.jamsend/` prefix, so the chosen folder holds a bare `account/` and
    //   `identities/` — a directory made just for this app, as the owner asked, not a hidden dot-dir
    //    buried inside one.
    Wormhole_mount_creds(A: TheC) {
        if (A.c.creds_mounted) return
        const mn = A.c.nav as any
        const list = A.c.fsh_creds?.list
        if (!mn?.is_mounted || !list) return
        const creds = new WormholeNav(list)
        mn.mount(`${APP_DATA_DIR}/account`, creds, { inner: 'account', label: 'credentials folder' })
        mn.mount(`${APP_DATA_DIR}/identities`, creds, { inner: 'identities', label: 'credentials folder' })
        A.c.creds_mounted = list.name || 1
        this.diag(`Wormhole credentials mounted at "${list.name}" — account + identities leave the share`)
    }

    // Wormhole_mount_pool — stand the SoundPool mount (Portability_todo §3: "the pool is simply
    //  another mount").  A %Record with `path:"pool/…"` then reads|writes through OPFS exactly as
    //   `"music/…"` resolves through the FSA share: MountNav's longest-prefix routing does the rest,
    //    zero changes at the meander/serve seams.  Feature-guarded — no OPFS (jsdom, an insecure
    //     context) mounts nothing and everything else is untouched.  Fire-and-forget OFF the tick
    //      mutex (OPFS handle acquisition is async); the latch + outcome ride A.c.*, runtime refs.
    //  One shot per session: OPFS availability is not transient, so 'unavailable' latches too —
    //   never a per-tick re-probe.
    Wormhole_mount_pool(A: TheC) {
        if (A.c.pool_checked) return
        const mn = A.c.nav as any
        if (!mn?.is_mounted) return       // no MountNav yet (or the raw cloud nav) — try next tick
        A.c.pool_checked = true
        mount_opfs_pool_nav()
            .then(nav => {
                if (!nav) { A.c.pool_mounted = 'unavailable'; return }   // honestly no pool here
                mn.mount('pool', nav, { label: 'SoundPool (OPFS)' })
                A.c.pool_mounted = 'pool'
                this.diag(`Wormhole SoundPool mounted — "pool/…" paths now resolve through OPFS`);
                (this as House).main(true)
            })
            .catch(err => { A.c.pool_mounted = 'failed'; A.c.pool_error = String(err) })
    }

    async Wormhole(A: TheC, w: TheC, e: TheC, AT: TheC, wT: TheC) {
        this.diag(`Wormhole() ticked on House=${(this as House).name} DL=${!!A.c.DL} nav=${!!A.c.nav} app_tree=${A.c.app_tree ?? '—'}`)
        if (!A.c.nav && A.c.DL) {
            const DL = A.c.DL
            if (!DL.expanded) await DL.expand()
            // wrapped in a MountNav from the start.  With no mounts installed this is a pass-through to
            //  the WormholeNav it wraps (scripts/MountNav.spec.ts asserts exactly that, and the optional
            //   streaming capabilities are narrowed to the honest intersection so Heist's path-blind
            //    `typeof nav.bin_append` probe cannot be lied to).  So on a share that already carries
            //     the app tree, this whole mechanism is inert.
            A.c.nav = new MountNav(new WormholeNav(DL), 'share')
        }
        if (A.c.DL) this.Wormhole_compose_app_tree(A, A.c.DL)
        this.Wormhole_mount_creds(A)
        this.Wormhole_mount_pool(A)
        const H  = this as House


        // v1. all operations restricted to ./wormhole/
        //   fs_op is an off-pump queue (its non-req mainkey keeps the wrappers out
        //   of w's supervised %req pool): one %req wrapper per incoming elvis req
        //   (the elvis req + its finish live in .c, not sc).  fs.do(fn) pumps them.
        const fs = w.oai({ fs_op: 1 })

        H.c.wormhole_ran_at = Date.now()   // the 📭 hand-on guard: did a pass reach the Wormhole after the reply landed?
        const wh_pending = H.o_elvis_req(w, 'wh_op')
        if (wh_pending.length) this.diag(`Wormhole() sees ${wh_pending.length} pending wh_op req(s)`)
        for (const { req, finish } of wh_pending) {
            if (!(fs.o({ req: 1 }) as TheC[]).some(fr => fr.c.for === req)) {
                const fs_req = fs.oai({ req: 1 })   // anonymous %req → always mints a fresh serial
                fs_req.c.for    = req
                fs_req.c.finish = finish
            }
        }

        await fs.do(async (fs_req: TheC) => {
            const req    = fs_req.c.for as TheC
            const finish = fs_req.c.finish as Function | undefined
            if (!finish) return

            const nav  = A.c.nav as WormholeNav | undefined
            const path = `wormhole/${req.sc.wh_path as string}`
            const op   = req.sc.wh_op   as string
            const pad  = (n: number) => String(n).padStart(3, '0')

            const done = (reply: any) => { finish(reply); fs_req.sc.finished = 1 }

            if (!nav) {
                this.diag(`Wormhole wh_op=${op} path=${path} STALLED — nav not ready (A.c.DL=${!!A.c.DL} A.c.nav=${!!A.c.nav})`)
                w.i({ see: '📭 nav not ready' }); return
            }

            const run_op = async (): Promise<any> => {
                try {
                    if (op === 'read_toc') {
                        this.diag(`read_toc CALLING nav.read_file(${path}, toc.snap)`)
                        let snap = await nav.read_file(path, 'toc.snap')
                        this.diag(`read_toc nav.read_file RETURNED len=${snap?.length ?? 'null'}`)
                        return snap ? { toc_snap: snap } : { not_found: true, toc_snap: '' }

                    } else if (op === 'write_toc') {
                        await nav.write_file(path, 'toc.snap', req.sc.wh_data as string)
                        return { ok: true }

                    } else if (op === 'read_snap') {
                        const n   = req.sc.wh_step as number
                        const raw = await nav.read_file(path, `${pad(n)}.snap`)
                        return raw ? { snap: raw } : { not_found: true }

                    } else if (op === 'write_snap') {
                        const n = req.sc.wh_step as number
                        await nav.write_file(path, `${pad(n)}.snap`, req.sc.wh_data as string)
                        return { ok: true }

                    } else {
                        return { error: `unknown op: ${op}`, fatal: 1 }   // a decision, not a transient failure — never retried
                    }
                } catch (err) {
                    return { error: String(err) }
                }
            }

            // ALWAYS park — same law as the rw_op actor below.  Never await disk under Atime.
            this.Wormhole_park(fs, fs_req, run_op, done, `${op} ${path}`, /write|mkdir|delete/i.test(op), `${path}/${op.endsWith('_toc') ? 'toc.snap' : op.endsWith('_snap') ? pad(req.sc.wh_step as number) + '.snap' : ''}`, !(nav as any).is_remote)
        })
        // drop settled wrappers so the queue doesn't accrete (do() never drops)
        ;(fs.o({ req: 1, finished: 1 }) as TheC[]).forEach(fr => fs.drop(fr))

//#endregion
//#region v2

        // off-pump queue: one %req wrapper per incoming elvis req; rw.do(fn) pumps them
        const rw = w.oai({ rw_queue: 1 })

        for (const { req, finish } of H.o_elvis_req(w, 'rw_op')) {
            if (!(rw.o({ req: 1 }) as TheC[]).some(rr => rr.c.for === req)) {
                const rw_req = rw.oai({ req: 1 })   // anonymous %req → always mints a fresh serial
                rw_req.c.for    = req
                rw_req.c.finish = finish
            }
        }

        await rw.do(async (rw_req: TheC) => {
            const req    = rw_req.c.for as TheC
            const finish = rw_req.c.finish as Function | undefined
            if (!finish) return

            const nav    = A.c.nav as WormholeNav | undefined
            const name   = (req.sc.rw_dir || req.sc.rw_name) as string
            const op     = req.sc.rw_op   as string
            const done   = (reply: any) => { finish(reply); rw_req.sc.finished = 1 }

            if (!nav) { done({ error: '📭 nav not ready' }); return }

            const run_op = async (): Promise<any> => {
                // SECURITY — the owner-local .jamsend law (Swarm_account_save's invariant 1): .jamsend
                //  holds account snaps with the identity PRIVATE KEY in the clear, and THIS handler is
                //   the only seam a remote request reaches our real disk through.  Refuse ANY op whose
                //    path touches a `.jamsend` segment, whatever grant the caller holds — a peer (or even
                //     our own runner) must never read, list, or overwrite an owner's key over the relay.
                //      Defence in depth beside Crate_nav_paths' dot-dir skip (invariant 2).
                for (const p of [req.sc.rw_dir, req.sc.rw_name]) {
                    if (p && String(p).split('/').some((seg: string) => seg === APP_DATA_DIR)) {
                        return { error: `🔒 ${APP_DATA_DIR} is owner-local — never served over the wire`, fatal: 1 }   // a refusal, never retried
                    }
                }
                try {
                    const parts    = name.split('/').filter(Boolean)
                    const filename = parts.pop()!
                    const dir_path = parts.join('/')

                    if (op === 'read') {
                        const content = await nav.read_file(dir_path, filename)
                        return content != null ? { content } : { not_found: true, content: '' }
                    } else if (op === 'bin') {
                        // binary read — bytes can't ride sc (string-only / snapped), so park the ArrayBuffer on
                        //  req.c.bin (off-snap) and reply only a small marker.  The consumer reads req.c.bin.
                        const buffer = (nav as any).bin_read ? await (nav as any).bin_read(dir_path, filename) : null
                        if (buffer != null) { req.c.bin = buffer; return { ok: true, bytes: buffer.byteLength } }
                        return { not_found: true }
                    } else if (op === 'read_range') {
                        // seekable binary read — the window's bytes park on req.c.bin (off-snap, like bin);
                        //  reply carries the byte count, the offset, and the file's total size (for seeking).
                        const offset = Number(req.sc.rw_offset ?? 0)
                        const len    = req.sc.rw_len != null ? Number(req.sc.rw_len) : undefined
                        const r = (nav as any).read_range ? await (nav as any).read_range(dir_path, filename, offset, len) : null
                        if (r) { req.c.bin = r.buffer; return { ok: true, bytes: r.buffer.byteLength, offset, size: r.size } }
                        return { not_found: true }
                    } else if (op === 'write') {
                        await nav.write_file(dir_path, filename, req.sc.rw_data as string)
                        return { ok: true }
                    } else if (op === 'bin_rm') {
                        // THE DELETING TWIN OVER THE WIRE (2026-09-09).  `Wormhole_park` below has always
                        //  classified `/write|mkdir|delete/i` as a mutating op — the intent was written
                        //   before the verb was, so a remote nav could fill a disk it could never sweep.
                        //  A backend without the capability says so as a DECISION (fatal, never retried);
                        //   `false` is reserved for "the file was not there", which is not an error.
                        //    The `.jamsend` refusal above guards this exactly as it guards a write.
                        if (typeof nav.bin_rm !== 'function') return { error: 'this nav cannot bin_rm', fatal: 1 }
                        return { ok: true, removed: await nav.bin_rm(dir_path, filename) }
                    } else if (op === 'list') {
                        // rw_dir is the full directory path — no filename to pop.
                        //   expand() re-fetches from the filesystem each time so
                        //   listings aren't stale when called after writes.
                        const rw_dir  = req.sc.rw_dir as string
                        const dparts  = rw_dir.split('/').filter(Boolean)
                        const dl      = await nav.dir(...dparts)
                        if (!dl) return { not_found: true }
                        await dl.expand()
                        const entries = [
                            ...dl.directories.map(d => ({ name: d.name, is_dir: true  })),
                            ...dl.files      .map(f => ({ name: f.name, is_dir: false })),
                        ]
                        return { entries }
                    } else {
                        return { error: `unknown rw op: ${op}`, fatal: 1 }   // a decision, not a transient failure — never retried
                    }
                } catch (err) {
                    return { error: String(err) }
                }
            }

            // ALWAYS park — never await here.  This actor runs under the global beliefs mutex, and
            //  the law is now unconditional: the Wormhole does its waiting in its OWN loop, so no
            //   disk or proxy latency can ever hold Atime.  (Was `atime_async ? park : await`, which
            //    read as "remote is the dangerous one".  It isn't the dangerous one, it's the OBVIOUS
            //     one: remote self-deadlocks deterministically, local FSA merely usually returns fast
            //      — and "usually" held the whole machine on 2026-08-04.)
            this.Wormhole_park(rw, rw_req, run_op, done, `${op} ${name}`, /write|mkdir|delete/i.test(op), name, !(nav as any).is_remote)
        })
        ;(rw.o({ req: 1, finished: 1 }) as TheC[]).forEach(rr => rw.drop(rr))

        const DL = A.c.DL
        DL ? w.i({ see: `📂 ${DL.name}` }) : w.i({ see: '📭 no directory' })
    }
    











































}

const pad = (n: number) => String(n).padStart(3, '0')

export class WormholeNav {
    root: DirectoryListing
    // cache of expanded DLs by path string
    _cache: Map<string, DirectoryListing> = new Map()

    constructor(root: DirectoryListing) { this.root = root }

    // dir_at — dir() from a single '/'-joined path string (avoids a spread-call at every discovery site).
    async dir_at(path: string): Promise<DirectoryListing | null> { return this.dir(...path.split('/').filter(Boolean)) }
    // A LISTING IS A HINT, NOT AN ANSWER (2026-11-19, the one rule — Organs_todo §3 Housing).  A DirectoryListing's `directories`
    //  and `files` are a snapshot from its last expand(), and anything written since through another handle (another op, another
    //   tab, a hand on disk) is missing from it.  So a cached walk may say yes, but never no: on a miss, dir() walks again re-listing
    //    every level (creating nothing), and _file() re-lists the directory once.  Patched one call at a time before this (bin_rm
    //     re-expanding, read_range and bin_read going by handle, read_file re-listing); they all stand on these two now.
    // walk named path segments, expanding lazily — and on a miss, once more with every level re-listed
    async dir(...parts: string[]): Promise<DirectoryListing | null> {
        const key = parts.join('/')
        if (this._cache.has(key)) return this._cache.get(key)!
        let here = this.root
        for (const part of parts) {
            if (!here.expanded) await here.expand()
            const next = here.directories.find(d => d.name === part)
            if (!next) return this.dir_fresh(...parts)
            here = next
        }
        this._cache.set(key, here)
        return here
    }
    // is this file in the directory?  The listing first; a miss re-lists once (the rule above)
    async _file(dir: DirectoryListing, filename: string): Promise<boolean> {
        if (!dir.expanded) await dir.expand()
        if (dir.files.find(f => f.name === filename)) return true
        await dir.expand()
        return !!dir.files.find(f => f.name === filename)
    }
    // make any directory in your way
    async mkdirp(...parts: string[]): Promise<DirectoryListing> {
        let here = this.root
        const built: string[] = []
        for (const part of parts) {
            if (!here.expanded) await here.expand()
            let next = here.directories.find(d => d.name === part)
            if (!next) {
                await here.makeDirectory(part)
                await here.expand()
                next = here.directories.find(d => d.name === part)!
            }
            built.push(part)
            this._cache.set(built.join('/'), next)
            here = next
        }
        return here
    }
    // mkdirp's SELF-HEAL twin: FORCE-re-expand every level instead of trusting `here.expanded`.
    //  The recovery path when a cached directory handle went stale (its backing entry removed since we
    //   cached it -> NotFoundError on the next getFileHandle -- the "wedged runner").  A plain mkdirp
    //    reuses a stale child listing and its dead handle; re-expanding re-reads the real directory and
    //     refreshes each child's handle IN PLACE (expand() reuses child objects, swapping .handle), and
    //      overwrites the _cache entries with the live objects.  Only walked after a stale hit, so the
    //       happy path never pays for it.
    async mkdirp_fresh(...parts: string[]): Promise<DirectoryListing> {
        let here = this.root
        const built: string[] = []
        for (const part of parts) {
            await here.expand()
            let next = here.directories.find(d => d.name === part)
            if (!next) {
                await here.makeDirectory(part)
                await here.expand()
                next = here.directories.find(d => d.name === part)!
            }
            built.push(part)
            this._cache.set(built.join('/'), next)
            here = next
        }
        return here
    }
    // a stale-handle fault: the FSA layer could not find a dir/file it once handed us.
    _is_stale(e: any): boolean {
        return !!(e && (e.name === 'NotFoundError' || /not be found/i.test(String(e?.message ?? e))))
    }

    // dir_fresh — dir()'s second walk: every level re-listed on the way down, creating nothing.  Only walked after a miss
    async dir_fresh(...parts: string[]): Promise<DirectoryListing | null> {
        let here = this.root
        const built: string[] = []
        for (const part of parts) {
            await here.expand()
            const next = here.directories.find(d => d.name === part)
            if (!next) return null
            built.push(part)
            this._cache.set(built.join('/'), next)
            here = next
        }
        return here
    }

    async read_file(dir_path: string, filename: string): Promise<string | null> {
        const parts = dir_path.split('/').filter(Boolean)
        // a false "no" here is DESTRUCTIVE upstream (Story reads an absent toc as a NEW Book and records over it) — hence the rule
        const dir = await this.dir(...parts)
        if (!dir || !(await this._file(dir, filename))) return null
        const reader = await dir.getReader(filename)
        const chunks: ArrayBuffer[] = []
        for await (const chunk of reader.iterate()) chunks.push(chunk)
        return new TextDecoder().decode(concat_chunks(chunks))
    }

    // bin_read — read_file's binary twin: the same chunk-concat, but returns the raw ArrayBuffer instead
    //  of TextDecoder'ing it.  For audio and other binary.  The rw_op 'bin' handler parks the result on
    //   req.c (sc is string-only — binary in a snap is a fatal encode), so bytes never reach a snap.
    async bin_read(dir_path: string, filename: string): Promise<ArrayBuffer | null> {
        const parts = dir_path.split('/').filter(Boolean)
        const dir = await this.dir(...parts)
        if (!dir || !(await this._file(dir, filename))) return null
        const reader = await dir.getReader(filename)
        const chunks: ArrayBuffer[] = []
        for await (const chunk of reader.iterate()) chunks.push(chunk)
        return concat_chunks(chunks)
    }

    // bin_rm — bin_read's DELETING twin (2026-09-03, SoundPooling): remove one file from a mounted dir.
    //  The pool's "off" must give the space back, and a steward evict must take the bytes with the card —
    //   both were catalog-only until this existed.  Same dir walk as bin_read; false when the dir or file is
    //    not there (a missing file is not an error for a sweep).  Drops the listing's stale entry so a
    //     following bin_read on the same handle does not answer from a cached name.
    async bin_rm(dir_path: string, filename: string): Promise<boolean> {
        const parts = dir_path.split('/').filter(Boolean)
        const dir = await this.dir(...parts)
        if (!dir) return false
        // remove by handle and let NotFound answer false — no listing pre-check (the rule above)
        try { await (dir as any).handle.removeEntry(filename) } catch (e: any) { if (e && e.name === 'NotFoundError') return false; throw e }
        dir.files = dir.files.filter(f => f.name !== filename)
        return true
    }

    // read_range — bin_read's SEEKABLE twin: bytes [offset, offset+len) only, never the whole file.
    //  Reaches the FSA File via the DirectoryListing handle and slices it (len omitted ⇒ to EOF),
    //   returning the window + total size so a consumer can jump into the middle of a big asset.
    async read_range(dir_path: string, filename: string, offset: number, len?: number): Promise<{ buffer: ArrayBuffer, size: number } | null> {
        const parts = dir_path.split('/').filter(Boolean)
        //  GO BY HANDLE, NOT BY LISTING (2026-11-15): the file itself is asked for, never looked up in `files` (the rule above;
        //   dir() already re-walks a directory the listing predates)
        const dir = await this.dir(...parts)
        if (!dir) return null
        let file: File | null = null
        try { file = await (await (dir as any).handle.getFileHandle(filename)).getFile() } catch (e: any) { if (e && (e.name === 'NotFoundError' || e.name === 'TypeMismatchError')) return null; throw e }
        if (!file) return null
        const end = len == null ? file.size : Math.min(file.size, offset + len)
        return { buffer: await file.slice(offset, end).arrayBuffer(), size: file.size }
    }

    async write_file(dir_path: string, filename: string, content: string): Promise<void> {
        const parts = dir_path.split('/').filter(Boolean)
        const dir = await this.mkdirp(...parts)
        const writer = await dir.getWriter(filename)
        await writer.write(new TextEncoder().encode(content))
        await writer.close()
        this._cache.delete(parts.join('/'))
        // invalidate parent so next dir() sees new file
        await dir.expand()
    }

    // bin_write — write_file's BINARY twin: getWriter + write raw bytes (no TextEncoder), for audio and
    //  other binary assets the text rw_op can't carry.  mkdirp's the path, same as write_file.  Used by the
    //   test-music generator Book to lay pure-tone WAVs into a served collection (static/testsounds).
    async bin_write(dir_path: string, filename: string, bytes: Uint8Array | ArrayBuffer): Promise<void> {
        const parts = dir_path.split('/').filter(Boolean)
        const once = async (dir: DirectoryListing) => {
            const writer = await dir.getWriter(filename)
            try {
                await writer.write(bytes as BufferSource)
                await writer.close()
            } catch (e: any) {
                // an un-aborted writable stream keeps its exclusive lock on the file — leaving it
                //  dangling here means every LATER write to this exact filename dies with
                //   NoModificationAllowedError (not just NotFoundError), until a full page reload
                //    finally releases it.  abort() is best-effort: a stream that already failed
                //     mid-write can itself refuse to abort cleanly, and that's fine — the lock still
                //      goes with it either way.
                await writer.abort().catch(() => {})
                throw e
            }
            this._cache.delete(parts.join('/'))
            await dir.expand()
        }
        try {
            await once(await this.mkdirp(...parts))
        } catch (e: any) {
            // SELF-HEAL (the wedge fix): a dir-deleting run poisons the handle cache, so every later
            //  landing dies with NotFoundError on a dead directory handle.  Re-walk FORCE-expanding each
            //   level (mkdirp_fresh refreshes handles from the live disk), then retry ONCE.  A second
            //    failure is a real fault and propagates.  This is what makes a runner leave-up-able.
            if (!this._is_stale(e)) {
                // a real disk fault (quota, permission, …), not a missing directory — nothing to
                //  re-walk.  Still evict the cache entry so the NEXT attempt re-verifies the chain
                //   fresh rather than trusting whatever state it was in when this write started;
                //    THIS attempt genuinely failed and the caller must see that.
                this._cache.delete(parts.join('/'))
                throw e
            }
            await once(await this.mkdirp_fresh(...parts))
        }
    }

    // bin_append — bin_write's STREAMING twin: extend a file at its END without holding the whole thing in
    //  memory.  The FSA WritableFileStream keeps existing data (keepExistingData) and takes a positioned
    //   write at the current size, so a heist can land a big asset chunk-at-a-time (Radio_todo §10.2 #1
    //    stream-to-disk) instead of assembling one Uint8Array(size) and writing it whole.  The current size
    //     is read off the live file handle (0 when the file does not exist yet — the FIRST append creates it,
    //      so a caller can bin_append from seq 0 without a separate create).  Same stale-handle self-heal as
    //       bin_write: a poisoned dir handle re-walks fresh and retries ONCE.
    //   CAPABILITY: this rides the native FileSystemWritableFileStream (FSA/OPFS-shaped disk).  A backend
    //    that cannot position a write does NOT define bin_append; the caller probes `typeof nav.bin_append`
    //     and falls back to a whole-buffer bin_write (the honest subset — no partial interface that pretends
    //      to stream and silently rewrites).
    async bin_append(dir_path: string, filename: string, bytes: Uint8Array | ArrayBuffer): Promise<void> {
        const parts = dir_path.split('/').filter(Boolean)
        const once = async (dir: DirectoryListing) => {
            // current size off the live handle: absent file ⇒ 0, so the first append is the create.
            let size = 0
            try { size = (await (await (dir as any).handle.getFileHandle(filename)).getFile()).size }
            catch { size = 0 }
            const writer = await dir.getWriter(filename, true)   // keepExistingData — don't truncate
            try {
                await (writer as any).write({ type: 'write', position: size, data: bytes as BufferSource })
                await writer.close()
            } catch (e: any) {
                // same dangling-lock hazard as bin_write — release it on ANY write error, not only a
                //  stale-handle one, or every later append to this file dies NoModificationAllowedError.
                await writer.abort().catch(() => {})
                throw e
            }
            this._cache.delete(parts.join('/'))
            await dir.expand()
        }
        try {
            await once(await this.mkdirp(...parts))
        } catch (e: any) {
            if (!this._is_stale(e)) {
                this._cache.delete(parts.join('/'))
                throw e
            }
            await once(await this.mkdirp_fresh(...parts))
        }
    }

    // bin_writer — bin_append's HELD twin, and the fix for the landing that ate 31s of a 32s beat.
    //  Chrome's createWritable({keepExistingData:true}) does NOT extend the file in place: it copies the
    //   whole existing file into a `.crswap` sibling, lets you write into the copy, and swaps it in on
    //    close().  So a per-chunk bin_append pays a FULL-FILE COPY every chunk — landing an N-chunk file
    //     copies N²/2 chunks of bytes.  Measured (electrode `land`, 2026-08-05): a 27MB/109-chunk track
    //      spent wr:31080ms of ms:31777, while reading that same file back WHOLE took rb:64ms.  The disk
    //       was never slow; we were rewriting the file 109 times.  ~1.5GB copied per track — which is
    //        also the "lots of server memory use" and the CPU burn on the downloader.
    //  One writer, held open for the whole landing: ONE swap file (created empty — we always stream from
    //   seq 0), N positioned writes into it, ONE close.  The listing changes exactly once (the file
    //    appears), so the cache-evict + re-expand moves to close() instead of running per chunk.
    //  Contract (the same honest-subset discipline as bin_append): a backend that cannot hold a positioned
    //   writer simply does not define bin_writer, and the caller falls back to bin_append.  `abort()` must
    //    be safe to call after close() and must release the lock — an un-aborted stream keeps its
    //     exclusive lock and every later write to that filename dies NoModificationAllowedError.
    //  `write(bytes, at?)`: `at` names the byte offset explicitly (the wire session uses it so a re-emitted
    //   chunk rewrites the same bytes rather than duplicating them); omitted, the writer appends at its own
    //    running position.  Either way the write is positioned — nothing ever depends on the file's EOF.
    async bin_writer(dir_path: string, filename: string): Promise<{ write(bytes: Uint8Array | ArrayBuffer, at?: number): Promise<void>, close(): Promise<void>, abort(): Promise<void> }> {
        const parts = dir_path.split('/').filter(Boolean)
        const dir = await this.mkdirp(...parts)
        // keepExistingData:false — the landing always streams from chunk 0, so the swap file starts EMPTY
        //  and nothing is ever copied into it.  (This is the whole win; passing true here would reinstate
        //   the copy, once, and quietly cost a full file read on open.)
        const writer = await dir.getWriter(filename, false)
        let position = 0
        let done = false
        const self = this
        return {
            async write(bytes: Uint8Array | ArrayBuffer, at?: number) {
                if (done) throw new Error('bin_writer: write after close')
                const b = bytes instanceof Uint8Array ? bytes : new Uint8Array(bytes)
                const pos = at == null ? position : at
                await (writer as any).write({ type: 'write', position: pos, data: b as BufferSource })
                position = pos + b.byteLength
            },
            async close() {
                if (done) return
                done = true
                await writer.close()
                // the listing gained a file — invalidate ONCE, here, not once per chunk.
                self._cache.delete(parts.join('/'))
                await dir.expand()
            },
            async abort() {
                if (done) return
                done = true
                await writer.abort().catch(() => {})
            },
        }
    }
}

//#endregion
//#region Street

// < stub, unused
export class Street extends Housing {
    house_names: string[] = $state([])

    start() {
        $effect(() => {
            const sub = liveQuery(
                () => db.House.toArray()
            ).subscribe({
                next: (rows) => { this.house_names = rows.map(r => r.name) },
                error: (err) => console.error('Street liveQuery', err)
            })
            return () => sub.unsubscribe()
        })
        this.started = true
    }

    async add_house(name: string) {
        await db.House.put({ name, json: '{}' })
    }
    async remove_house(name: string) {
        await db.House.delete(name)
    }
}

//#endregion

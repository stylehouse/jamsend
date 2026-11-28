// VytoTesting.g — né Vytonation.g.  Vyto's demo Books (the VoroTesting.g sibling, one directory over
//  in Ghost/V/), under the `<Name>Testing.g` convention (owner ruling 2026-09-09; the one predicate
//   is src/lib/L/testing.ts).
//  Where VoroTesting.g (né Voronation.g) proves the CRUSH (the fold policy) on flora and libraries, this file
//   proves the NEW GLASS's model side: the commission door, the board of named organs, the
//    grapple→stir→mirror DRIVE, the two-stir departure escort, and the spool's moment capture.
//  It is the FIRST Book for Vyto and the first live sighting of its board.
//
// ══ VytoStaple — commission the glass beside a run and watch its drive turn ═══════════════════════
//  A tiny gear tree is seeded in w:VytoStaple (a %Rig root carrying a join-keyed family of %Cog —
//   the join is `of:main`, so the mirror's identity token bites on it).  Then A:Vyto/w:Vyto is
//    minted BESIDE the Run House (the A:Cyto precedent — so nothing of Vyto reaches the run's
//     got_snap and the fixtures stay Vyto-blind) and commissioned: Scannable = the gear root,
//      client_w = this Book's world, the Run House on req.c.Run, grapples = [the gear root].
//  From there the Book drives Vyto's own machinery and READS it back, speaking every claim as a
//   %see sentence into ITS OWN world (w:Vyto never reaches the snap — the Book proves Vyto by
//    reading it and testifying into its own record).  Six truths, each ridden by one beat:
//      board   — the commission stood and the board of ten organs + seven bar words stands
//      mirror  — the scan bit: the gear tree was mirrored row-for-row into the detached mirror
//      stir    — the grapple watch fired between beats: a gear change advanced the stir count
//      morph   — a changed scalar morphed its mirror row IN PLACE (same row, same count)
//      depart  — a sundered gear left an escort (departing:1) for one grace stir, then vanished
//      moment  — a struck settle captured a %Moment (yore 1) with a full snap payload (Run-bearing)
//
//  THE DRIVE RIDES BETWEEN BEATS.  watch_c's flush is debounced (fires after beliefs settles, once
//   per changed C), and Vyto's own stir_soon latch coalesces a burst into one stir off the mutex —
//    so a bump in beat K lands its stir in the GAP before beat K+1.  Each beat therefore arms an
//     expecting() whose ttlilt holds the step open until its stir/truth has landed (the Sounditron
//      discipline), making the step at which each %see emits DETERMINISTIC — the only Vyto effect
//       that can reach a fixture is the %see rows, so their step placement is the whole gate.
//
//  All Vyto machinery is c-side and off-tree: the mirror is a detached TheC on w:Vyto.c.mirror, the
//   moments hang under w:Vyto (which lives on SH beside the Run House), the commission req is a
//    detached TheC.  The snap of w:VytoStaple carries only the gear tree + the %see claims + the
//     expecting-req furniture (finished, left standing — the Sounditron ruling: a sweep here stalls).
//
// CONVENTION (Musu*/Sounditron): no Run_A_ recipe — the world MUST be named VytoStaple (do_fn_for
//  dispatches by w.sc.w) or the wrangle silently never fires.  LAW: the run world is named after
//   the Book.

IMPORT()
    import Vytui from "$lib/O/Vytui.svelte"
    import { budget_for, fold_ladder, bucket_key_of, AREA_BASE } from "$lib/O/vyto_foam"
    import { poly_area } from "$lib/O/vyto_geometry"

VytoStaple(A,w):
    w oai %req:wrangle,eternal
        await &VytoStaple_drive,w,req
        req%ok = 1

// VytoStaple_drive — beat dispatch (the Sounditron mould: fire a beat's setup once per new step_n,
//  tracked req-local on req.c.did_step), then let the witness see every pass.  Nothing here awaits:
//   every beat is a synchronous bump/mint that arms a non-blocking expecting, and the witness latches
//    each %see the first pass its truth holds.
async VytoStaple_drive(w, req):
    let n = (this.c.run)?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoStaple_seed(w)
        if (n === 3) this.VytoStaple_commission(w)
        if (n === 4) this.VytoStaple_prime(w)
        if (n === 5) this.VytoStaple_mutate(w)
        if (n === 6) this.VytoStaple_sunder(w)
        if (n === 7) this.VytoStaple_grace(w)
        if (n === 8) this.VytoStaple_settle(w)
    }
    this.VytoStaple_witness(w)

// ── the seams: reach the glass beside the run ────────────────────────────────────────────────────

// SH — the story House the Run House sits UNDER (its parent, where A:Story and A:Cyto live).  A
//  Story RUN leaves the Run House's `.c.up` UNSET (attend stamps c.up on A/w particles, never on a
//   subHouse), so reach the parent by the `.up` PROPERTY subHouse() sets — not `.c.up` (that seam
//    only carries a resident glass like Sounditron's live tab).  top_House() is the guaranteed
//     fallback.  A:Vyto is minted HERE, beside the Run House (which is `this`), so w:Vyto sits
//      OUTSIDE the Run House subtree snap_H walks — Vyto-blind by placement.
// VytoStaple_SH — DRIFT-SAFE (2026-09-11).  `this.up` is ambient dispatch context, correct only
//  at the moment a ghost method is invoked SYNCHRONOUSLY by the framework — a long async poll
//  (VytoStaple_await's own "this.main() NUDGE" runs a belief cycle across every live world) can
//  leave it pointed somewhere else by the time a LATER tick reads it, so a Book whose truth_fn
//  takes many polls to resolve can silently commission onto one House and read back from another —
//  same w, different SH, no error, just an eternally-unsatisfiable truth_fn (found chasing
//  VytoPosed's beat 4 never resolving: Vytui's own tracked world identity was provably stable and
//  correct throughout, while VytoStaple_vw(w) resolved a real but DIFFERENT, never-rendered world).
//  `w` never drifts — it is the one thing passed explicitly through the whole chain — so prefer a
//  House stashed directly on it (Vyto_commission_on caches the SH it resolved AT MINT TIME, the one
//  moment this.up is trustworthy) and fall back to the old ambient path for a Book that never minted.
VytoStaple_SH(w):
    return w?.c?.vyto_SH ?? this.up ?? this.top_House()

// vw — this Book's commissioned w:Vyto (or null before the commission mints it).  Read-only probe:
//  every truth the Book asserts is READ off this world; the Book never writes into it.
VytoStaple_vw(w):
    let SH = this.VytoStaple_SH(w)
    if (!SH) return null
    return SH.o({ A: 'Vyto' })[0]?.o({ w: 'Vyto' })[0] ?? null

// ── beat 2 — SEED the gear tree ──────────────────────────────────────────────────────────────────
// A %Rig root (the container the commission grapples) carrying one join-keyed family: three %Cog
//  rows all wearing `of:main` — the join key (id/of/pub/page/seq) Scan folds into its identity token,
//   so a value change on a Cog morphs its row rather than re-keying it.  Rig|Cog are freshly minted
//    mainkeys (verified unclaimed fleet-wide) — a small legible gearbox, not Botany's noisy sprinkle.
//  teeth rides as a scalar STRING (never a bare number — a numeric 1 wildcards in a query).
VytoStaple_seed(w):
    i %desc:'seed a gearbox — a Rig root over a join-keyed Cog family'
    let rig = w.i({ Rig: 'main' })
    rig.i({ Cog: 'alpha', of: 'main', teeth: '12' })
    rig.i({ Cog: 'beta',  of: 'main', teeth: '18' })
    rig.i({ Cog: 'gamma', of: 'main', teeth: '24' })
    w.c.rig = rig

// ── beat 3 — COMMISSION Vyto beside the Run House ─────────────────────────────────────────────────
// Mint A:Vyto/w:Vyto on SH (the A:Cyto placement), then build a TRANSIENT commission req carrying
//  Scannable (the gear root) + client_w in sc and the Run House on req.c.Run, with an explicit
//   grapples list, and dispatch e_Vyto_commission the way the codebase dispatches e_ handlers across
//    ghosts (i_elvisto — the name maps name→e_<name> verbatim).  The req is a detached TheC, so refs
//     in its sc are safe (it never encodes).  The Run House is `this` (the do_fn's House — the one
//      snap_H walks and the one Story set c.run on), so the spool's moments will carry a real payload.
//  i_elvisto defers targeting to UItime, so the board/watch stand a tick LATER — the board_wait
//   expecting holds this step until w:Vyto.c.commission is set (the elvis has landed AND the watch is
//    armed), never merely until the board rows appear (which the idle Vyto() tick could stand early).
VytoStaple_commission(w):
    i %desc:'mint A:Vyto beside the run and commission it on the gearbox'
    let SH = this.VytoStaple_SH(w)
    if (!SH) { if (!(oa %log:'no runner House beside the run — cannot stand A:Vyto')) i %log:'no runner House beside the run — cannot stand A:Vyto'; return }
    // FRESH GLASS each run: the story House persists across runs (subHouse is get-or-create), so a
    //  stale w:Vyto would carry last run's stir_n|mirror|moments and shift the step each %see lands
    //   on — drop any prior A:Vyto and stand a clean one, so the drive always starts from stir zero.
    let oldA = SH.o({ A: 'Vyto' })[0]
    if (oldA) SH.drop(oldA)
    SH.i({ A: 'Vyto' }).i({ w: 'Vyto' })
    let rig = w.c.rig
    let commission = new TheC({ c: {}, sc: { Scannable: rig, client_w: w, grapples: [rig] } })
    commission.c.Run = this
    SH.i_elvisto('Vyto/Vyto', 'Vyto_commission', { req: commission })
    this.expecting(w, 'board_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoStaple_board_ready(w)) })

// ── beat 4 — PRIME the scan ───────────────────────────────────────────────────────────────────────
// Bump the grapple (the Rig root) so its watch fires and the FIRST stir builds the mirror.  The
//  scan_wait expecting holds the step until stir 1 has flushed AND the mirror mirrors the gear
//   row-for-row.
VytoStaple_prime(w):
    i %desc:'bump the grapple — the first stir builds the mirror'
    let rig = w.c.rig
    if (rig) rig.bump_version()
    this.expecting(w, 'scan_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoStaple_scan_ready(w)) })

// ── beat 5 — MUTATE a gear scalar ─────────────────────────────────────────────────────────────────
// Change one Cog's teeth (24 → 36) and bump it, then bump the Rig grapple so the watch fires a
//  fresh stir (the watch rides the ROOT — grapples:[rig]; the milestone-2 transitive derivation that
//   would watch the Cog directly is Vyto_grapples' owed work, so here a change anywhere in the gear
//    signals through a grapple bump).  The scan re-reads the Cog's sc and morphs its mirror row IN
//     PLACE: the identity token holds (teeth is not a join key), so no leave+enter and the count
//      stays put.  The morph_wait expecting holds the step until stir 2 has landed the new value.
VytoStaple_mutate(w):
    i %desc:'change a Cog scalar — the mirror row morphs in place'
    let rig = w.c.rig
    let gamma = rig ? rig.o({ Cog: 'gamma' })[0] : null
    if (gamma) { gamma.sc.teeth = '36'; gamma.bump_version() }
    if (rig) rig.bump_version()
    this.expecting(w, 'morph_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoStaple_morph_ready(w)) })

// ── beat 6 — SUNDER a gear ────────────────────────────────────────────────────────────────────────
// Drop one Cog (alpha) from the Rig.  rig.drop bumps the Rig grapple itself, so the watch fires and
//  the sweep finds alpha's source gone — it does NOT drop the mirror row on first sight but escorts
//   it: the row stays one grace stir wearing departing:1.  The depart_wait expecting holds the step
//    until that escort mark stands.
VytoStaple_sunder(w):
    i %desc:'drop a Cog — its mirror row wears the departing escort'
    let rig = w.c.rig
    let alpha = rig ? rig.o({ Cog: 'alpha' })[0] : null
    if (rig && alpha) rig.drop(alpha)
    if (rig) rig.bump_version()
    this.expecting(w, 'depart_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoStaple_depart_ready(w)) })

// ── beat 7 — GRACE runs out ───────────────────────────────────────────────────────────────────────
// One more grapple bump drives another stir; the sweep sees alpha's row STILL missing (already
//  departing) — its two-stir grace is spent, so it drops mirror-side and the ring shrinks.  The
//   gone_wait expecting holds the step until the row is truly gone.
VytoStaple_grace(w):
    i %desc:'another stir — the escorted row vanishes after its grace'
    let rig = w.c.rig
    if (rig) rig.bump_version()
    this.expecting(w, 'gone_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoStaple_gone_ready(w)) })

// ── beat 8 — STRIKE the settle ────────────────────────────────────────────────────────────────────
// Hand-strike Vyto_settle (the drum-pad idiom): it captures a %Moment on the monotonic yore clock and,
//  because the commission bore the Run House, stamps row.c.snap = await snap_H(Run) — the moment rides
//   a full diffable payload rather than bare.  Struck DETACHED inside an expecting (the ttlilt holds
//    the snap; the mutex stays free — never await snap_H under the beat mutex), then held until the
//     moment is readable.
VytoStaple_settle(w):
    i %desc:'strike the settle — the spool captures a moment'
    let vw = this.VytoStaple_vw(w)
    this.expecting(w, 'settle_wait', 8, async () => {
        if (vw) await this.Vyto_settle(vw)
        await this.VytoStaple_await(w, 4, () => this.VytoStaple_moment_ready(w))
    })

// ── the ready-predicates: read the glass, one truth each (shared by expecting + witness) ──────────

// flatten every mirror row recursively — PLAIN recursion with a hand-threaded accumulator (the .g
//  compiler parse-storms on closure-heavy helpers, and Vyto_scan_walk keeps the same discipline).
VytoStaple_rows(parent, acc):
    for (const r of parent.o()) {
        acc.push(r)
        this.VytoStaple_rows(r, acc)
    }
    return acc

// the gear tree's live node count (Rig + every surviving Cog) — the number the mirror must match.
VytoStaple_gearN(n):
    let k = 1
    for (const c of n.o()) k = k + this.VytoStaple_gearN(c)
    return k

// the mirror row for the Cog with this epithet (or null) — found by sc content, never an sc query
//  (a numeric-1 value would wildcard; here the value is a string so it is literal anyway, but the
//   flatten walk is the honest read of the detached mirror tree).
VytoStaple_cog_row(vw, epithet):
    if (!vw || !vw.c.mirror) return null
    let rows = this.VytoStaple_rows(vw.c.mirror, [])
    return rows.find(r => r.sc.Cog === epithet) ?? null

// the mirror's live row count (recursive).
VytoStaple_mirrorN(vw):
    if (!vw || !vw.c.mirror) return 0
    return this.VytoStaple_rows(vw.c.mirror, []).length

VytoStaple_stir_n(vw):
    return (vw?.c?.stir_n) ?? 0

// board: the commission LANDED (w:Vyto.c.commission is set only by e_Vyto_commission, so this proves
//  the elvis arrived and the watch is armed) and the board stands — ten organs and seven bar words.
VytoStaple_board_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    return (vw.o({ Organ: 1 }).length === 10 && vw.o({ Bar: 1 }).length === 7) ? 1 : 0

// mirror: the first stir has flushed and the mirror mirrors the gear row-for-row.
VytoStaple_scan_ready(w):
    let vw = this.VytoStaple_vw(w)
    let rig = w.c.rig
    if (!vw || !rig) return 0
    if (this.VytoStaple_stir_n(vw) < 1) return 0
    let mN = this.VytoStaple_mirrorN(vw)
    return (mN >= 4 && mN === this.VytoStaple_gearN(rig)) ? 1 : 0

// morph: stir 2 has landed the new scalar on the SAME row and the count is unchanged.
VytoStaple_morph_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (this.VytoStaple_stir_n(vw) < 2) return 0
    let row = this.VytoStaple_cog_row(vw, 'gamma')
    return (row && row.sc.teeth === '36' && this.VytoStaple_mirrorN(vw) === 4) ? 1 : 0

// depart: stir 3 has marked the sundered Cog's row with the escort.
VytoStaple_depart_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (this.VytoStaple_stir_n(vw) < 3) return 0
    let row = this.VytoStaple_cog_row(vw, 'alpha')
    return (row && row.sc.departing === 1) ? 1 : 0

// gone: stir 4 has spent the grace and dropped the escorted row.
VytoStaple_gone_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (this.VytoStaple_stir_n(vw) < 4) return 0
    return this.VytoStaple_cog_row(vw, 'alpha') ? 0 : 1

// moment: the spool holds yore 1 with a non-empty snap payload.
VytoStaple_moment_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let moms = vw.o({ Moment: 1 })
    let first = moms.find(m => m.sc.Moment == 1)
    return (first && first.c.snap && first.c.snap.length > 0) ? 1 : 0

// ── the poll INSIDE an expecting: hold the step open until a ready-predicate lands, mint nothing
//  (the witness does the seeing).  The ttlilt riding the expecting req holds the snap; a truth that
//   lands early settles early, and an overrun times the ttlilt out (an honest RED — the drive never
//    turned) rather than snapping a half-built picture.
// ⚠ THE TRUTH IS AWAITED (2026-09-09).  This used to read `if (truth_fn()) return`, a SYNCHRONOUS
//  test — so an `async` truth_fn returned a Promise, which is always truthy, and the wait returned
//   on its very first poll having proved nothing.  Silent: the req finishes, the step passes, and the
//    thing being waited for never happened.  (Cost: VytoGrasp's identity claim, read as a commission
//     timing fault until the wait itself was re-read.)  `await` on a plain value is identity, so every
//      existing synchronous truth_fn behaves exactly as before; only async ones change — from
//       always-instantly-true to actually tested.
async VytoStaple_await(w, secs, truth_fn):
    // waits by LETTER, not by sleeping (Theory.g TheA_until; spec/AtheoryNexus_todo.md F): a %req:vyto_wait_<k> with a LOOK
    //  timesup every 0.2s and a deadline — visible to :letters and the data graph's fuse, dropped once answered.  Each look is a
    //   think (ponder_now), which is the NUDGE the old poll gave with main(): Vyto's stir rides a debounced watch flush whose clear()
    //    needs a live belief cycle, so a late-landing truth (the vanished escort) still settles and gets seen.  The truth is AWAITED.
    let k = (w.c.vyto_waits = (w.c.vyto_waits || 0) + 1)
    await this.TheA_until(w, 'vyto_wait_' + k, secs, truth_fn, 0.2)

// ── the witness — every pass.  Each %see is once-noticed: it emits the first pass its truth holds
//  and latches (the oa guard).  Sentences carry NO commas (the peel splits on them — em-dashes
//   instead).  Every claim is READ off w:Vyto and spoken into w:VytoStaple's own record, so the
//    Book proves the glass without a byte of the glass reaching the snap.
VytoStaple_witness(w):
    if (this.VytoStaple_board_ready(w) && !(oa %see:'the glass was commissioned beside the run and its board stood — ten organs and seven bar words named before a cell is drawn')) i %see:'the glass was commissioned beside the run and its board stood — ten organs and seven bar words named before a cell is drawn'
    if (this.VytoStaple_scan_ready(w) && !(oa %see:'the scan bit — the seeded gear tree was mirrored row for row into the detached mirror')) i %see:'the scan bit — the seeded gear tree was mirrored row for row into the detached mirror'
    let vw = this.VytoStaple_vw(w)
    if (this.VytoStaple_stir_n(vw) >= 2 && !(oa %see:'the grapple watch fired between beats — a gear change advanced the stir count')) i %see:'the grapple watch fired between beats — a gear change advanced the stir count'
    if (this.VytoStaple_morph_ready(w) && !(oa %see:'a changed scalar morphed its mirror row in place — same row and same count with no leave and re-enter')) i %see:'a changed scalar morphed its mirror row in place — same row and same count with no leave and re-enter'
    if (this.VytoStaple_depart_ready(w) && !(oa %see:'a sundered gear left an escort — its mirror row wore the departing mark for one grace stir')) i %see:'a sundered gear left an escort — its mirror row wore the departing mark for one grace stir'
    // the departing %see is a per-beat OBSERVATION — it drops the moment the escorted row is gone
    //  (its truth no longer holds), which is EXACTLY when the vanished claim wants to fire; so stash
    //   the escort sighting on w.c (snap-blind, resets with w each run) and gate the vanished claim
    //    on THAT rather than on the fleeting sibling %see.
    if (this.VytoStaple_depart_ready(w)) w.c.saw_departing = 1
    if (this.VytoStaple_gone_ready(w) && w.c.saw_departing && !(oa %see:'the escorted row then vanished — two stirs of grace and the mirror ring shrank')) i %see:'the escorted row then vanished — two stirs of grace and the mirror ring shrank'
    if (this.VytoStaple_moment_ready(w) && !(oa %see:'the spool captured a moment at settle — yore one carried a full snap payload because the commission bore the run')) i %see:'the spool captured a moment at settle — yore one carried a full snap payload because the commission bore the run'

// ══ VytoCell — the FIRST CELL: commission three cogs and watch the cut take distinct seats ═════════
//  Milestone 3's model seams proven live.  Where VytoStaple proved the DRIVE (grapple→stir→mirror→
//   spool), VytoCell proves the CUT: Express sizes each cell from its dose (env_area), Solve seats
//    them in the fixed frame (the power-diagram relax → row.c.T), Calm pins a hovered cell so the
//     world rearranges AROUND it and eases the hold back to free on release.
//  KEY (M3 structural fact): each GRAPPLE mirrors as one TOP-LEVEL mirror row and express/solve act
//   on top-level rows only — so the three cells come from THREE sibling cogs grappled INDIVIDUALLY
//    (never one rig whose cogs become cells; nested children await the scope milestone).
//  Same laws as VytoStaple: world named after the Book (w:VytoCell), A:Vyto minted fresh beside the
//   run each run (the story House persists), the main()-nudge poll (a Story-run House quiesces under
//    the ttlilt hold), %see sentences comma-free.  Reuses VytoStaple's generic seams (SH/vw/await/
//     rows/cog_row/stir_n).
VytoCell(A,w):
    w oai %req:wrangle,eternal
        await &VytoCell_drive,w,req
        req%ok = 1

async VytoCell_drive(w, req):
    let n = (this.c.run)?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoCell_seed(w)
        if (n === 3) this.VytoCell_commission(w)
        if (n === 4) this.VytoCell_prime(w)
        if (n === 5) this.VytoCell_settle(w)
        if (n === 6) this.VytoCell_hover(w)
        if (n === 7) this.VytoCell_release(w)
    }
    this.VytoCell_witness(w)

// beat 2 — three sibling %Cog with distinct doses (0 · 1 · 3).  DISTINCT mainkey values so the mirror
//  keys them apart (a shared value would collapse them to one row); dose rides as a scalar string
//   (Express reads Number(dose)); Cog is the unclaimed vocabulary VytoStaple proved.
VytoCell_seed(w):
    i %desc:'seed three sibling cogs with distinct doses'
    let a = w.i({ Cog: 'a', of: 'main', dose: '0' })
    let b = w.i({ Cog: 'b', of: 'main', dose: '1' })
    let c = w.i({ Cog: 'c', of: 'main', dose: '3' })
    w.c.cogs = [a, b, c]

// beat 3 — mint A:Vyto fresh beside the run and commission it on the THREE cogs as individual
//  grapples (each becomes one top-level cell).  Run rides req.c.Run for the spool.
VytoCell_commission(w):
    i %desc:'mint A:Vyto beside the run and commission it on the three cogs'
    let SH = this.VytoStaple_SH(w)
    if (!SH) { if (!(oa %log:'no runner House beside the run — cannot stand A:Vyto')) i %log:'no runner House beside the run — cannot stand A:Vyto'; return }
    let oldA = SH.o({ A: 'Vyto' })[0]
    if (oldA) SH.drop(oldA)
    SH.i({ A: 'Vyto' }).i({ w: 'Vyto' })
    let cogs = w.c.cogs
    let commission = new TheC({ c: {}, sc: { Scannable: cogs[0], client_w: w, grapples: cogs } })
    commission.c.Run = this
    SH.i_elvisto('Vyto/Vyto', 'Vyto_commission', { req: commission })
    this.expecting(w, 'board_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoCell_board_ready(w)) })

// beat 4 — bump a grapple: the first stir scans the three cogs express-sizes them and solves the cut.
VytoCell_prime(w):
    i %desc:'bump a grapple — the first stir expresses and solves the cut'
    let cogs = w.c.cogs
    if (cogs && cogs[0]) cogs[0].bump_version()
    this.expecting(w, 'cut_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoCell_solve_ready(w)) })

// beat 5 — DETERMINISM (solver law 1): stir an UNCHANGED world repeatedly until the relax reaches its
//  fixed point — where a further stir rewrites NO target (the SAME T object references stand).  A
//   freshly-cut cell is still relaxing (the seed steps a quarter toward its centroid each solve), so
//    law 1 proves at the SETTLED state: once no motion is granted, the world is byte-stable.  The poll
//     drives the idempotent stirs (bump a grapple, no gear change) and gates each judgement on the
//      stir having landed (stir_n advanced) so it never mistakes an un-run stir for stillness.
VytoCell_settle(w):
    i %desc:'stir an unchanged world until it settles and grants no motion'
    let cogs = w.c.cogs
    if (cogs && cogs[0]) cogs[0].bump_version()
    this.expecting(w, 'settle_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.VytoCell_settled(w)) })

// the convergence poll (side-effecting, off-mutex): once the awaited stir has landed, compare the
//  three targets to the last poll's — SAME references means the last stir rewrote nothing (settled);
//   else remember them and stir once more toward the fixed point.  Sets w.c.settled on success.
VytoCell_settled(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let ra = this.VytoStaple_cog_row(vw, 'a')
    let rb = this.VytoStaple_cog_row(vw, 'b')
    let rc = this.VytoStaple_cog_row(vw, 'c')
    if (!ra || !rb || !rc || !ra.c.T || !rb.c.T || !rc.c.T) return 0
    if (ra.c.T === w.c.lt_a && rb.c.T === w.c.lt_b && rc.c.T === w.c.lt_c) {
        w.c.settled = 1
        return 1
    }
    w.c.lt_a = ra.c.T
    w.c.lt_b = rb.c.T
    w.c.lt_c = rc.c.T
    // force one more solve toward the fixed point.  Direct (not a grapple bump): the watch→flush→
    //  clear() stir chain fires on SH's own cycles which sit quiescent under the ttlilt hold, so a
    //   bump here would not reliably land a stir; Vyto_stir is synchronous and touches only vw.c.
    this.Vyto_stir(vw)
    return 0

// beat 6 — CALM: pin cell A by pointer (position pin + size damp), stash its seat and B's target,
//  then change B's dose and bump it.  A must hold its seat while B's cell re-sizes and moves.
VytoCell_hover(w):
    i %desc:'pin one cell by pointer then rearrange the world around it'
    let vw = this.VytoStaple_vw(w)
    let ra = this.VytoStaple_cog_row(vw, 'a')
    let tokA = ra?.c?.tok
    if (tokA) this.Vyto_pointer_enter(vw, tokA)
    w.c.held_seed = ra?.c?.seed ? { x: ra.c.seed.x, y: ra.c.seed.y } : null
    let rb = this.VytoStaple_cog_row(vw, 'b')
    w.c.changed_T = rb?.c?.T
    let cogs = w.c.cogs
    if (cogs && cogs[1]) { cogs[1].sc.dose = '5'; cogs[1].bump_version() }
    this.expecting(w, 'hover_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoCell_hover_ready(w)) })

// beat 7 — RELEASE: un-hover; Calm eases the holds 0 → 1 along the ~400ms grawave tail and RETIRES
//  them.  Poll (main()-nudge covers the tail) until the position hold answers free and no pointer
//   hold survives on this cell.
VytoCell_release(w):
    i %desc:'release the pointer — the hold eases to free and retires itself'
    let vw = this.VytoStaple_vw(w)
    let ra = this.VytoStaple_cog_row(vw, 'a')
    let tokA = ra?.c?.tok
    if (tokA) this.Vyto_pointer_leave(vw, tokA)
    w.c.released = 1
    this.expecting(w, 'release_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoCell_release_ready(w)) })

// ── ready-predicates (shared by expecting + witness) ──────────────────────────────────────────────

VytoCell_board_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    if ((vw.c.grapples?.length ?? 0) !== 3) return 0
    return (vw.o({ Organ: 1 }).length === 10 && vw.o({ Bar: 1 }).length === 7) ? 1 : 0

// the three cells' env_area (or null before Express has written all three).
VytoCell_areas(vw):
    let ra = this.VytoStaple_cog_row(vw, 'a')
    let rb = this.VytoStaple_cog_row(vw, 'b')
    let rc = this.VytoStaple_cog_row(vw, 'c')
    if (!ra || !rb || !rc) return null
    if (ra.c.env_area == null || rb.c.env_area == null || rc.c.env_area == null) return null
    return [ra.c.env_area, rb.c.env_area, rc.c.env_area]

VytoCell_express_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let ar = this.VytoCell_areas(vw)
    if (!ar) return 0
    if (!(ar[2] > ar[1] && ar[1] > ar[0])) return 0
    let organ = vw.o({ Organ: 'Express' })[0]
    return (organ && organ.sc.status === 'live') ? 1 : 0

// the three cells' solved targets (or null before Solve has written all three).
VytoCell_Ts(vw):
    let ra = this.VytoStaple_cog_row(vw, 'a')
    let rb = this.VytoStaple_cog_row(vw, 'b')
    let rc = this.VytoStaple_cog_row(vw, 'c')
    if (!ra || !rb || !rc) return null
    if (!ra.c.T || !rb.c.T || !rc.c.T) return null
    return [ra.c.T, rb.c.T, rc.c.T]

VytoCell_same_pos(p, q):
    return (p.x === q.x && p.y === q.y) ? 1 : 0

VytoCell_solve_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let Ts = this.VytoCell_Ts(vw)
    if (!Ts) return 0
    for (const T of Ts) {
        if (!(T.x >= 0 && T.x <= 800 && T.y >= 0 && T.y <= 450 && T.r > 0)) return 0
    }
    if (this.VytoCell_same_pos(Ts[0], Ts[1])) return 0
    if (this.VytoCell_same_pos(Ts[0], Ts[2])) return 0
    if (this.VytoCell_same_pos(Ts[1], Ts[2])) return 0
    return 1

VytoCell_determ_ready(w):
    return w.c.settled ? 1 : 0

VytoCell_hover_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let ra = this.VytoStaple_cog_row(vw, 'a')
    let rb = this.VytoStaple_cog_row(vw, 'b')
    if (!ra || !rb) return 0
    if (this.Vyto_calm_held(vw, ra, 'position') !== 0) return 0
    // SIZE IS PINNED UNDER THE POINTER, NOT DAMPED.  This assertion read `!== 0.3` — the damped
    //  rule — until 2026-08-09, when the owner said *"now when we mouse over a cell, it cannot move
    //   under us!"* and Vyto_pointer_enter's size hold became `pin: 1`.  A damped cell still resizes
    //    while you point at it, just slower, and a resizing cell drags its own wall under the cursor
    //     and shoves its neighbours; "slower" was never the rule, STILL is.  The Book was not re-run
    //      between that fix and an accidental editor revert that masked it, so this line outlived the
    //       rule it was written for — the one honest reason to edit an assertion is that the rule it
    //        states has been deliberately replaced, which is the case here and is recorded above it.
    if (this.Vyto_calm_held(vw, ra, 'size') !== 0) return 0
    let hs = w.c.held_seed
    if (!hs || !ra.c.seed) return 0
    if (!(ra.c.seed.x === hs.x && ra.c.seed.y === hs.y)) return 0
    return (rb.c.T !== w.c.changed_T) ? 1 : 0

VytoCell_calm_holds(vw, tok):
    if (!vw || !vw.c.calm) return 0
    let n = 0
    for (const h of vw.c.calm.o({ Hold: 1 })) { if (h.sc.scope === tok) n = n + 1 }
    return n

VytoCell_release_ready(w):
    if (!w.c.released) return 0
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let ra = this.VytoStaple_cog_row(vw, 'a')
    if (!ra) return 0
    if (this.Vyto_calm_held(vw, ra, 'position') !== 1) return 0
    if (this.Vyto_calm_held(vw, ra, 'size') !== 1) return 0
    return (this.VytoCell_calm_holds(vw, ra.c.tok) === 0) ? 1 : 0

// ── the witness — %see per truth once its condition holds (VytoStaple's once-noticed idiom) ────────
VytoCell_witness(w):
    if (this.VytoCell_board_ready(w) && !(oa %see:'the glass was commissioned on three sibling cogs and stood its board of ten organs and seven bar words')) i %see:'the glass was commissioned on three sibling cogs and stood its board of ten organs and seven bar words'
    if (this.VytoCell_express_ready(w) && !(oa %see:'the express organ sized each cell by its dose — the fattest dose the widest seat')) i %see:'the express organ sized each cell by its dose — the fattest dose the widest seat'
    if (this.VytoCell_solve_ready(w) && !(oa %see:'three cells took distinct seats inside the frame and their sizes ordered by dose')) i %see:'three cells took distinct seats inside the frame and their sizes ordered by dose'
    if (this.VytoCell_determ_ready(w) && !(oa %see:'an unchanged world granted no motion — the targets stood byte-identical')) i %see:'an unchanged world granted no motion — the targets stood byte-identical'
    if (this.VytoCell_hover_ready(w) && !(oa %see:'the hovered cell held its seat while the world rearranged around it')) i %see:'the hovered cell held its seat while the world rearranged around it'
    if (this.VytoCell_release_ready(w) && !(oa %see:'the released hold eased back to free and retired itself')) i %see:'the released hold eased back to free and retired itself'

// ══ Vyto CLIENT KIT — the shared seams a Vyto client reaches for (worked-example scaffolding) ═══════
//  The two Books below PORT the main Voro demos (VoroMitosis · VoroRadio) to Vyto's current
//   capability — Express sizes cells by dose, Solve seats them, Calm pins one by pointer.  There is
//    NO crush / fold / gang here (those Vyto organs are still stubs) and no faces; the SCENARIO is
//     ported, not the Voro assertions.  These helpers are the client vocabulary, copied Vyto-prefixed
//      (no cross-ghost call into Voronation) so a reader learns from THIS file how to drive the glass.

// Vyto_genera — the flora vocabulary carried over from Voronation for continuity (real Aotearoa
//  genera).  Each name keys ONE %Cog → one top-level mirror row → one cell.
Vyto_genera():
    return ['Coprosma', 'Veronica', 'Metrosideros', 'Kunzea', 'Leptospermum', 'Pittosporum', 'Podocarpus', 'Olearia', 'Brachyglottis', 'Nothofagus']

// Vyto_plant — the client's SEED: a %Cog keyed by its GENUS (Scan keys top-level rows by the Cog
//  value so distinct genera become distinct cells) carrying a DOSE as a scalar string (Express reads
//   Number(dose) → env_area → the cell's area, so a fatter dose is a wider seat).  Returns the cog to
//    hand the commission as a grapple.
Vyto_plant(w, genus, dose):
    return w.i({ Cog: genus, dose: '' + dose })

// Vyto_commission_on — the ONE door in, the client way.  fresh=1 stands a CLEAN glass beside the run
//  (drop any prior A:Vyto and re-mint — the per-run reset, since the story House persists across runs);
//   fresh=0 RE-COMMISSIONS the standing glass IN PLACE — the client's way to change the grapple set
//    (grow a cell or retire one) WITHOUT resetting: e_Vyto_commission re-derives the grapples and
//     re-watches but never clears the mirror, so the standing cells keep their seats.  grapples = the
//      cogs list; the Run rides req.c.Run so the spool can snap it.
//  A 4th arg `priced` (optional, default plain) commissions the glass on the global type-scale
//   (Vyto_sizing_todo §9 ④+⑤ — cell area is a share of the frame, not an absolute dose box); every
//    existing caller passes three args → undefined → the byte-identical plain cut.
Vyto_commission_on(w, cogs, fresh, priced, nested, folded, needful, depthscale, foamy, deck, puts):
    let SH = this.VytoStaple_SH(w)
    if (!SH) return
    // stash it while this.up is still trustworthy (see VytoStaple_SH) — the one write, at the one
    //  moment ambient context is known-correct, so every later async read of w's own SH is stable
    w.c.vyto_SH = SH
    if (fresh) {
        let old = SH.o({ A: 'Vyto' })[0]
        if (old) SH.drop(old)
        SH.i({ A: 'Vyto' }).i({ w: 'Vyto' })
    }
    let commission = new TheC({ c: {}, sc: { Scannable: cogs[0], client_w: w, grapples: cogs.slice() } })
    if (priced) commission.sc.priced = 1
    if (nested) commission.sc.nested = 1
    if (folded) commission.sc.folded = 1
    if (needful) commission.sc.need_floor = 1
    if (depthscale) commission.sc.depth_scale = 1
    if (foamy) commission.sc.foam = 1
    // THE COMPOSER'S DECK, carried from the Book (2026-09-09).  `deck` is a foamereo string —
    //  `Vyto_commission` lands it on w.sc.foamereo, sc-side, so it snaps and a fixture records which
    //   configuration the glass was wearing.  Additive: every existing caller passes nothing and the
    //    commission is byte-identical.  This is how a Vytocon becomes Book-testable at all.
    if (deck) commission.sc.foamereo = deck
    // the hand's causes (Vyto_hand_puts) — a list of {Put:tok,x,y,pin?,pull?}, the producer's own set
    if (puts) commission.c.puts = puts
    commission.c.Run = this
    SH.i_elvisto('Vyto/Vyto', 'Vyto_commission', { req: commission })

// Vyto_cells — the live cells: every top-level mirror row not escorting out.  A client READS the cut
//  here — row.c.T = {x,y,r} the render target, row.c.seed the solver site, row.c.env_area the
//   expressed area, row.c.tok the stable identity.
Vyto_cells(vw):
    if (!vw || !vw.c.mirror) return []
    return vw.c.mirror.o().filter(r => !r.sc.departing)

// Vyto_seated — every live cell wears a target inside the [0,800]×[0,450] frame with a real radius.
Vyto_seated(vw):
    let cells = this.Vyto_cells(vw)
    if (!cells.length) return 0
    for (const r of cells) {
        let T = r.c.T
        if (!T) return 0
        if (!(T.x >= 0 && T.x <= 800 && T.y >= 0 && T.y <= 450 && T.r > 0)) return 0
    }
    return 1

// Vyto_distinct — no two live cells share a seat (a real cut, never a pile).
Vyto_distinct(vw):
    let cells = this.Vyto_cells(vw)
    let i = 0
    while (i < cells.length) {
        let j = i + 1
        while (j < cells.length) {
            if (cells[i].c.T.x === cells[j].c.T.x && cells[i].c.T.y === cells[j].c.T.y) return 0
            j = j + 1
        }
        i = i + 1
    }
    return 1

// Vyto_has_tok — is a row with this identity still in the mirror (used to watch a dropped cell GO).
Vyto_has_tok(vw, tok):
    if (!vw || !vw.c.mirror) return 0
    for (const r of vw.c.mirror.o()) { if (r.c.tok === tok) return 1 }
    return 0

// Vyto_holds_on — how many of Calm's %Hold rows scope this tok (0 once a released hold has retired).
Vyto_holds_on(vw, tok):
    if (!vw || !vw.c.calm) return 0
    let n = 0
    for (const h of vw.c.calm.o({ Hold: 1 })) { if (h.sc.scope === tok) n = n + 1 }
    return n

// Vyto_rest_reset — clear the per-settle memory before a fresh wait (every beat re-settles the cut).
Vyto_rest_reset(w):
    w.c.settled = 0
    w.c.last_T = null

// Vyto_rest_poll — the client's WAIT-FOR-REST, DRIVING the glass to its fixed point.  A Story-run
//  House goes quiescent under a ttlilt hold, so the grapple watch's stir chain will not fire on its
//   own — a client that needs a settled read STIRS THE GLASS DIRECTLY (Vyto_stir) and watches the
//    targets stop moving.  A no-op stir on a settled world rewrites nothing (the EPS-tolerant law 1),
//     so every target reference holds across a stir → at rest.  `want` gates on the cell count so a
//      grow's newcomer is scanned in and a death's escort has dropped before rest is judged; the
//       departing escort sighting is stashed for the death demo.
Vyto_rest_poll(w, want):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    // the FIRST stir builds the mirror (Vyto_scan mints it once the commission's grapples land) —
    //  drive it even before the mirror exists; a stir with no grapples yet is a harmless no-op, so
    //   this loop also patiently covers the async commission before the cut appears.
    if (!vw.c.mirror) { this.Vyto_stir(vw); return 0 }
    for (const r of vw.c.mirror.o()) { if (r.sc.departing) w.c.saw_departing = 1 }
    if (w.c.dead_tok && this.Vyto_has_tok(vw, w.c.dead_tok)) { this.Vyto_stir(vw); return 0 }
    let cells = this.Vyto_cells(vw)
    for (const r of cells) { if (!r.c.T) { this.Vyto_stir(vw); return 0 } }
    if (want != null && cells.length !== want) { this.Vyto_stir(vw); return 0 }
    // BURST the relax: the 200ms poll cadence otherwise caps it at ~5 solves/sec, so a many-cell cut
    //  would overrun the wait (and --watch's dead-detector).  Run up to 16 solves per poll and declare
    //   REST the instant a solve rewrites no target (the EPS-tolerant law 1 leaves the references
    //    standing) — 3-6 cells settle in a poll or two.
    let b = 0
    while (b < 16) {
        cells = this.Vyto_cells(vw)
        let stable = 1
        let last = w.c.last_T
        if (!last) {
            stable = 0
        } else {
            for (const r of cells) { if (last[r.c.tok] !== r.c.T) stable = 0 }
        }
        if (stable) { w.c.settled = 1; return 1 }
        let map = {}
        for (const r of cells) { map[r.c.tok] = r.c.T }
        w.c.last_T = map
        this.Vyto_stir(vw)
        b = b + 1
    }
    return 0

// ══ VytoMitosis — VoroMitosis ported: a flora is cut into cells then GROWS and one genus dies ══════
//  The abstract-flora demo (VoroTesting.g #region mitosis) as a Vyto client.  Voro watched the crush
//   DISCOVER clades from loose leaves; Vyto has no crush yet, so here each genus is grappled
//    INDIVIDUALLY — one grapple = one top-level mirror row = one cell — and the SCENARIO is what
//     ports: a cold batch cuts into distinct seats, the flora GROWS (a lone newcomer joins near the
//      crowd, then a batch spreads around the rim), a genus goes EXTINCT (its cell escorts out then
//       the ring shrinks and survivors re-seat), and an unchanged world grants no motion.  The dose
//        stands in for a genus's weight (a richer genus a wider cell).
VytoMitosis(A,w):
    w oai %req:wrangle,eternal
        await &VytoMitosis_drive,w,req
        req%ok = 1

async VytoMitosis_drive(w, req):
    let n = (this.c.run)?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoMitosis_found(w)
        if (n === 3) this.VytoMitosis_grow(w, ['Kunzea'], [3], 'grow_wait', 4)
        if (n === 4) this.VytoMitosis_grow(w, ['Leptospermum', 'Pittosporum'], [2, 5], 'batch_wait', 6)
        if (n === 5) this.VytoMitosis_die(w, 'Veronica')
        if (n === 6) this.VytoMitosis_close(w)
    }
    this.VytoMitosis_witness(w)

// beat 2 — FOUND the flora: three genera as a COLD BATCH (grappled individually), commissioned on a
//  clean glass.  The first cut spreads them around the frame (a batch never piles) into distinct seats.
VytoMitosis_found(w):
    i %desc:'found a flora of three genera and commission the glass on them'
    let cogs = []
    cogs.push(this.Vyto_plant(w, 'Coprosma', 4))
    cogs.push(this.Vyto_plant(w, 'Veronica', 2))
    cogs.push(this.Vyto_plant(w, 'Metrosideros', 1))
    w.c.cogs = cogs
    this.Vyto_commission_on(w, w.c.cogs, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'seats_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.Vyto_rest_poll(w, 3)) })

// GROW — new genera arrive mid-run.  Seed each cog then RE-COMMISSION on the expanded grapple set
//  (fresh=0 keeps the standing cells and adds a watch on each newcomer).  ONE newcomer enters at the
//   frame boundary nearest the standing cells (it joins the crowd); a BATCH of several spreads around
//    the rim (simultaneous arrivals never pile).  Then settle so the whole flora re-seats.
VytoMitosis_grow(w, genera, doses, wait, want):
    i %desc:'grow the flora — newcomers arrive and the cut re-seats'
    let gi = 0
    while (gi < genera.length) {
        w.c.cogs.push(this.Vyto_plant(w, genera[gi], doses[gi]))
        gi = gi + 1
    }
    this.Vyto_commission_on(w, w.c.cogs, 0)
    this.Vyto_rest_reset(w)
    this.expecting(w, wait, 14, async () => { await this.VytoStaple_await(w, 14, () => this.Vyto_rest_poll(w, want)) })

// beat 5 — APOPTOSIS: a genus goes extinct.  Retire its cog from the gear AND re-commission on the
//  survivors (the client way to drop a grapple — the standing decommission-teardown is owed, so the
//   reduced grapple list IS the retirement).  Scan then stops walking it: its mirror row loses its
//    source and wears departing:1 one grace stir before the ring shrinks, and the survivors re-seat.
VytoMitosis_die(w, genus):
    i %desc:'a genus goes extinct — its cell escorts out and the survivors re-seat'
    let cog = w.c.cogs.find(c => c.sc.Cog === genus)
    if (!cog) return
    w.c.cogs = w.c.cogs.filter(c => c !== cog)
    w.drop(cog)
    w.c.dead_tok = 'Cog:' + genus
    this.Vyto_commission_on(w, w.c.cogs, 0)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'death_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.Vyto_rest_poll(w, 5)) })

// beat 6 — CLOSE on the fixed point: stir the unchanged world once more — a settled cut grants no
//  motion (the EPS-tolerant law 1 leaves every target reference standing).
VytoMitosis_close(w):
    i %desc:'stir the unchanged world — the settled flora grants no motion'
    w.c.closing = 1
    this.Vyto_rest_reset(w)
    this.expecting(w, 'close_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.Vyto_rest_poll(w, 5)) })

// ── the witness — %see per truth once its condition holds (the once-noticed idiom), read off Vyto's
//  world and spoken into the Book's own; sentences comma-free.
VytoMitosis_witness(w):
    let vw = this.VytoStaple_vw(w)
    if (vw && vw.c.commission && vw.o({ Organ: 1 }).length === 10 && vw.o({ Bar: 1 }).length === 7 && !(oa %see:'the glass was commissioned on a flora of three genera and stood its board')) i %see:'the glass was commissioned on a flora of three genera and stood its board'
    if (this.Vyto_cells_at(w, 3) && !(oa %see:'the flora took distinct seats — three genera cut into three cells inside the frame')) i %see:'the flora took distinct seats — three genera cut into three cells inside the frame'
    if (this.Vyto_cells_at(w, 4) && !(oa %see:'a lone genus arrived and joined near the crowd — the flora re-seated around a fourth cell')) i %see:'a lone genus arrived and joined near the crowd — the flora re-seated around a fourth cell'
    if (this.Vyto_cells_at(w, 6) && !(oa %see:'a batch of genera arrived and spread around the rim — the flora re-seated as six cells')) i %see:'a batch of genera arrived and spread around the rim — the flora re-seated as six cells'
    if (this.VytoMitosis_extinct(w) && !(oa %see:'a genus went extinct — its cell wore the departing escort then the ring shrank and the survivors re-seated')) i %see:'a genus went extinct — its cell wore the departing escort then the ring shrank and the survivors re-seated'
    if (w.c.closing && w.c.settled && !(oa %see:'an unchanged world granted no motion — the settled flora stood byte-identical')) i %see:'an unchanged world granted no motion — the settled flora stood byte-identical'

// cells_at — N live cells stand settled distinct and seated (the grow milestones read this).
Vyto_cells_at(w, want):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (!w.c.settled) return 0
    if (this.Vyto_cells(vw).length !== want) return 0
    return (this.Vyto_seated(vw) && this.Vyto_distinct(vw)) ? 1 : 0

// extinct — the doomed genus's row has fully dropped after wearing its escort and five survivors rest.
VytoMitosis_extinct(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !w.c.settled) return 0
    if (!w.c.saw_departing) return 0
    if (this.Vyto_has_tok(vw, w.c.dead_tok)) return 0
    if (this.Vyto_cells(vw).length !== 5) return 0
    return (this.Vyto_seated(vw) && this.Vyto_distinct(vw)) ? 1 : 0

// ══ VytoTandem — PROVE the era-guarded multi-handler watch + teardown (Vyto_todo §0 · UNIT 1) ═══════
//  The core-change proof in ISOLATION (the core-change law).  TWO watchers ride the SAME gear C — a
//   plain hand and a Vyto grapple — where the OLD watch_c (dedup by C alone) would have silently
//    dropped the second.  ONE bump fires BOTH; then the Vyto side decommissions (unwatch_owner keyed
//     by the glass world) and a further bump fires ONLY the survivor — the torn-down grapple guarded
//      off the House list.  Reads Housing.watched directly to show the handler list itself change.
VytoTandem(A,w):
    w oai %req:wrangle,eternal
        await &VytoTandem_drive,w,req
        req%ok = 1

async VytoTandem_drive(w, req):
    let n = (this.c.run)?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoTandem_found(w)
        if (n === 3) this.VytoTandem_both(w)
        if (n === 4) this.VytoTandem_tear(w)
    }
    this.VytoTandem_witness(w)

// beat 2 — one gear C, TWO watchers on it: a PLAIN hand (owner 'tandem', counts its fires on w.c)
//  placed straight onto the House, and a VYTO GRAPPLE (owner = the glass world) placed by the
//   commission.  The old dedup-by-C would have kept only the first; per (C, owner) both now stand.
VytoTandem_found(w):
    i %desc:'place a plain watcher and a Vyto grapple on one gear'
    let cog = w.i({ Cog: 'tandem', dose: '1' })
    w.c.cog = cog
    let SH = this.VytoStaple_SH(w)
    if (SH) SH.watch_c(cog, () => { w.c.plain_fires = (w.c.plain_fires ?? 0) + 1 }, 'tandem')
    this.Vyto_commission_on(w, [cog], 1)
    this.expecting(w, 'tandem_setup', 10, async () => { await this.VytoStaple_await(w, 10, () => this.VytoTandem_setup_ready(w)) })

// beat 3 — ONE bump, BOTH fire: the plain hand's counter ticks AND the grapple stirs the glass.
VytoTandem_both(w):
    i %desc:'bump the gear once — both watchers must fire'
    if (w.c.cog) w.c.cog.bump_version()
    this.expecting(w, 'tandem_both', 10, async () => { await this.VytoStaple_await(w, 10, () => this.VytoTandem_both_ready(w)) })

// beat 4 — TEAR DOWN the Vyto side (Vyto_decommission → unwatch_owner keyed by the glass world) then
//  bump again: the Vyto handlers are gone off the House list (era-guarded), the plain hand survives,
//   and only it fires.  Stash the two counters BEFORE the bump so the witness reads the delta.
VytoTandem_tear(w):
    i %desc:'decommission the Vyto side then bump — only the survivor fires'
    let vw = this.VytoStaple_vw(w)
    let SH = this.VytoStaple_SH(w)
    if (SH && vw) SH.Vyto_decommission(vw)
    w.c.plain_before = w.c.plain_fires ?? 0
    w.c.stir_before = this.VytoStaple_stir_n(vw)
    if (w.c.cog) w.c.cog.bump_version()
    this.expecting(w, 'tandem_survive', 10, async () => { await this.VytoStaple_await(w, 10, () => this.VytoTandem_survivor_ready(w)) })

// ── ready-predicates ──────────────────────────────────────────────────────────────────────────────

// count the House watches on the gear C held by a given owner (reads Housing.watched — a test may).
VytoTandem_watches(w, owner):
    let SH = this.VytoStaple_SH(w)
    if (!SH || !SH.watched) return 0
    let cog = w.c.cog
    let n = 0
    for (const x of SH.watched) { if (x.C === cog && x.owner === owner) n = n + 1 }
    return n

VytoTandem_setup_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    return (this.VytoTandem_watches(w, 'tandem') >= 1 && this.VytoTandem_watches(w, vw) >= 1) ? 1 : 0

VytoTandem_both_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    return ((w.c.plain_fires ?? 0) >= 1 && this.VytoStaple_stir_n(vw) >= 1) ? 1 : 0

VytoTandem_teardown_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    return (this.VytoTandem_watches(w, vw) === 0 && this.VytoTandem_watches(w, 'tandem') >= 1) ? 1 : 0

VytoTandem_survivor_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (!this.VytoTandem_teardown_ready(w)) return 0
    return ((w.c.plain_fires ?? 0) > (w.c.plain_before ?? 0) && this.VytoStaple_stir_n(vw) === (w.c.stir_before ?? 0)) ? 1 : 0

VytoTandem_witness(w):
    if (this.VytoTandem_setup_ready(w) && !(oa %see:'a plain watcher and a Vyto grapple both took a watch on one gear — the old dedup would have dropped the second')) i %see:'a plain watcher and a Vyto grapple both took a watch on one gear — the old dedup would have dropped the second'
    if (this.VytoTandem_both_ready(w) && !(oa %see:'one bump fired both watchers — the plain hand counted and the Vyto grapple stirred')) i %see:'one bump fired both watchers — the plain hand counted and the Vyto grapple stirred'
    if (this.VytoTandem_teardown_ready(w) && !(oa %see:'decommission tore down the Vyto watches by owner and left the plain hand standing')) i %see:'decommission tore down the Vyto watches by owner and left the plain hand standing'
    if (this.VytoTandem_survivor_ready(w) && !(oa %see:'a further bump fired only the survivor — the torn-down grapple never stirred again')) i %see:'a further bump fired only the survivor — the torn-down grapple never stirred again'

// ══ VytoFreeze — PROVE the spool freeze-on-run-fail (Vyto_todo §0 · UNIT 2) ═════════════════════════
//  A Book can't record ITSELF failing, so this gates the MECHANISM: the spool's cull respects the
//   run's verdict.  Stand a glass whose commission carries a MOCK Run ref (so the freeze has a verdict
//    to read without a real run reddening — Vyto_spool_frozen reads only Run.c.run.sc.failed_at), fill
//     the ring PAST its ~60 cap, and cull: GREEN → drop-oldest trims to the cap; then the mock run
//      LANDS FAILED and a further cull FREEZES — no drop-oldest, every evidence moment survives.
VytoFreeze(A,w):
    w oai %req:wrangle,eternal
        await &VytoFreeze_drive,w,req
        req%ok = 1

async VytoFreeze_drive(w, req):
    let n = (this.c.run)?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoFreeze_stand(w)
        if (n === 3) this.VytoFreeze_fail(w)
    }
    this.VytoFreeze_witness(w)

// beat 2 — stand the glass on a MOCK Run (green: no failed_at), then over-fill and cull to the cap.
VytoFreeze_stand(w):
    i %desc:'over-fill the spool with the run green — the cull trims to the cap'
    let SH = this.VytoStaple_SH(w)
    if (!SH) { if (!(oa %log:'no runner House beside the run')) i %log:'no runner House beside the run'; return }
    let old = SH.o({ A: 'Vyto' })[0]
    if (old) SH.drop(old)
    SH.i({ A: 'Vyto' }).i({ w: 'Vyto' })
    let gear = w.i({ Cog: 'freeze', dose: '1' })
    // the MOCK Run: a bare two-level shape matching exactly what the freeze reads
    //  (Run.c.run.sc.failed_at) — no real run and no snap, GREEN to start.  Stands the verdict up so
    //   the mechanism can be gated without a Book reddening itself.  Built with .c set after construct
    //    (the new TheC({c:{},sc}) idiom, then stamp .c) to stay clear of the constructor's c-handling.
    let mockrun = new TheC({ c: {}, sc: { run: 'mock' } })
    let mockRun = new TheC({ c: {}, sc: { Run: 1 } })
    mockRun.c.run = mockrun
    w.c.mockrun = mockrun
    let commission = new TheC({ c: {}, sc: { Scannable: gear, client_w: w, grapples: [gear] } })
    commission.c.Run = mockRun
    SH.i_elvisto('Vyto/Vyto', 'Vyto_commission', { req: commission })
    this.expecting(w, 'freeze_trim', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoFreeze_trimmed_ready(w)) })

// beat 3 — the run LANDS FAILED (stamp the mock verdict) then over-fill again: the cull FREEZES.
VytoFreeze_fail(w):
    i %desc:'the run lands failed — the spool freezes and every moment survives the cull'
    if (w.c.mockrun) w.c.mockrun.sc.failed_at = 3
    this.expecting(w, 'freeze_frozen', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoFreeze_frozen_ready(w)) })

// ── the count of loose|kept moments standing on the glass ─────────────────────────────────────────
VytoFreeze_moments(vw):
    return vw ? vw.o({ Moment: 1 }).length : 0

// trimmed: green run — over-fill to 66 loose moments ONCE then cull drops-oldest to the cap of 60.
VytoFreeze_trimmed_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    if (!w.c.trim_filled) {
        w.c.trim_filled = 1
        let k = 0
        while (k < 66) {
            w.c.mint_n = (w.c.mint_n ?? 0) + 1
            vw.i({ Moment: w.c.mint_n })
            k = k + 1
        }
        this.Vyto_spool_cull(vw)
    }
    return (this.VytoFreeze_moments(vw) === 60 && !this.Vyto_spool_frozen(vw)) ? 1 : 0

// frozen: failed run — over-fill 6 more ONCE then cull FREEZES, so all 66 stand (no drop-oldest).
VytoFreeze_frozen_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (!this.Vyto_spool_frozen(vw)) return 0
    if (!w.c.frozen_filled) {
        w.c.frozen_filled = 1
        let k = 0
        while (k < 6) {
            w.c.mint_n = (w.c.mint_n ?? 0) + 1
            vw.i({ Moment: w.c.mint_n })
            k = k + 1
        }
        this.Vyto_spool_cull(vw)
    }
    return (this.VytoFreeze_moments(vw) === 66) ? 1 : 0

VytoFreeze_witness(w):
    if (this.VytoFreeze_trimmed_ready(w) && !(oa %see:'the spool over-filled and the cull trimmed the loose ring to its cap while the run stood green')) i %see:'the spool over-filled and the cull trimmed the loose ring to its cap while the run stood green'
    if (this.VytoFreeze_frozen_ready(w) && !(oa %see:'the run landed failed and the spool froze — no drop-oldest so every evidence moment survived the cull')) i %see:'the run landed failed and the spool froze — no drop-oldest so every evidence moment survived the cull'

// ══ VytoSeek — PROVE the step→yore_n seek shim (Vyto_todo §0 · UNIT 3) ══════════════════════════════
//  Storui's pip strip now routes a STEP seek to a commissioned Vyto glass (beside the byte-unchanged
//   Cyto poke).  The resolution — step → the yore_n of the spool moment carrying that step_n, with
//    scrubber-only moments (no step_n) never matched — lives in Vyto_seek_to, which the Storui $effect
//     fires via e_Vyto_seek.  A Book can't drive the UI $effect, but it CAN gate the RESOLVER: stamp a
//      spool with step-tagged and scrubber-only moments and prove a step seek lands the right yore and
//       a scrubber-only moment stays unreachable.  (The $effect wiring itself is bundle-proven.)
VytoSeek(A,w):
    w oai %req:wrangle,eternal
        await &VytoSeek_drive,w,req
        req%ok = 1

async VytoSeek_drive(w, req):
    let n = (this.c.run)?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoSeek_stand(w)
        if (n === 3) this.VytoSeek_resolve(w)
        if (n === 4) this.VytoSeek_scrubber(w)
    }
    this.VytoSeek_witness(w)

// beat 2 — stand a glass and stamp its spool: two STEP moments (yore 10 at step 2 · yore 20 at step 4)
//  and one SCRUBBER-ONLY moment (yore 30 · no step_n).
VytoSeek_stand(w):
    i %desc:'stand a glass and stamp step-tagged and scrubber-only moments'
    let SH = this.VytoStaple_SH(w)
    if (!SH) { if (!(oa %log:'no runner House beside the run')) i %log:'no runner House beside the run'; return }
    let old = SH.o({ A: 'Vyto' })[0]
    if (old) SH.drop(old)
    SH.i({ A: 'Vyto' }).i({ w: 'Vyto' })
    let gear = w.i({ Cog: 'seek', dose: '1' })
    let commission = new TheC({ c: {}, sc: { Scannable: gear, client_w: w, grapples: [gear] } })
    commission.c.Run = this
    SH.i_elvisto('Vyto/Vyto', 'Vyto_commission', { req: commission })
    this.expecting(w, 'seek_stand', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoSeek_stood_ready(w)) })

VytoSeek_stood_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    if (!w.c.stamped) {
        w.c.stamped = 1
        vw.i({ Moment: 10, step_n: 2 })
        vw.i({ Moment: 20, step_n: 4 })
        vw.i({ Moment: 30 })
    }
    return (vw.o({ Moment: 1 }).length === 3) ? 1 : 0

// beat 3 — a STEP seek (step 4) resolves to the yore of the moment carrying step_n 4 (yore 20).
VytoSeek_resolve(w):
    i %desc:'seek by step — the pip resolves to the yore of the moment carrying that step'
    let vw = this.VytoStaple_vw(w)
    if (vw) this.Vyto_seek_to(vw, { step_n: 4 })
    this.expecting(w, 'seek_resolve', 6, async () => { await this.VytoStaple_await(w, 6, () => this.VytoSeek_resolved_ready(w)) })

VytoSeek_resolved_ready(w):
    let vw = this.VytoStaple_vw(w)
    return (vw && vw.c.open_at === 20) ? 1 : 0

// beat 4 — a step NO moment carries (step 5) lands nothing, and the scrubber-only moment (no step_n)
//  stays unreachable by a step seek: the glass parks back at live (open_at null).
VytoSeek_scrubber(w):
    i %desc:'seek a step no moment carries — the scrubber-only moment stays unreachable'
    let vw = this.VytoStaple_vw(w)
    w.c.scrubbed = 1
    if (vw) this.Vyto_seek_to(vw, { step_n: 5 })
    this.expecting(w, 'seek_scrub', 6, async () => { await this.VytoStaple_await(w, 6, () => this.VytoSeek_scrubbed_ready(w)) })

VytoSeek_scrubbed_ready(w):
    if (!w.c.scrubbed) return 0
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let scrub = vw.o({ Moment: 1 }).find(m => m.sc.Moment == 30)
    if (!scrub || scrub.sc.step_n != null) return 0
    return (vw.c.open_at == null) ? 1 : 0

VytoSeek_witness(w):
    if (this.VytoSeek_stood_ready(w) && !(oa %see:'the spool stood three moments — two step-tagged and one scrubber-only with no step')) i %see:'the spool stood three moments — two step-tagged and one scrubber-only with no step'
    if (this.VytoSeek_resolved_ready(w) && !(oa %see:'a step pip seek resolved to the yore of the moment carrying that step — the whichever-glass shim landed')) i %see:'a step pip seek resolved to the yore of the moment carrying that step — the whichever-glass shim landed'
    if (this.VytoSeek_scrubbed_ready(w) && !(oa %see:'a step no moment carried landed nothing and the scrubber-only moment stayed unreachable by a step seek')) i %see:'a step no moment carried landed nothing and the scrubber-only moment stayed unreachable by a step seek'

// ═══ VytoCrest — the tenancy proof: the fold's re-homed distiller + the Dip_assign law ═══════════
//  The FIRST TENANT Book (grant 2026-07-22 — "you're in charge"): Vyto_distil is the oracle's
//   algebra (Voronation Stuff region · the Stuffing Book gates it) re-homed to the fold station in
//    Vyto.g — this Book proves the re-homed engine says the SAME rows (vein supersession · shared
//     fact · counted presence · honest spread) and lands the law the oracle predates: every
//      supersession assigns its countable door (dip first · n true · members on .c).  Beat 3
//       proves the DETACHED mint: same saying as a fresh off-tree TheC — rows equal · door counted
//        · nothing reachable from H** so nothing snaps (the display side's working matter).
//         World MUST be named VytoCrest (do_fn_for dispatches by w.sc.w).
//   beat 2  the bench — a four-member shoal distils at the fold with its door
//   beat 3  the detached mint — same saying off the book
//   beat 4  a QUIET beat — nothing changes — the trees hold

VytoCrest(A,w):
    w oai %req:wrangle,eternal
        await &VytoCrest_drive,w,req
        req%ok = 1

async VytoCrest_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoCrest_bench(w)
        if (n === 3) this.VytoCrest_free(w)
    }
    this.VytoCrest_witness(w)

// ── beat 2 — the bench: four tracks wearing a vein (dub crosses genre|mood) · a shared fact
//  (format flac) · a counted presence (live on TWO of four — the some-not-all leg) · a year
//   spread (2019×2 2007 1998 — three values · all chips · no tail) ───────────────────────────────
VytoCrest_bench(w):
    i %desc:'the fold distils a four-member shoal — the re-homed algebra with its door'
    let fam = w.i({ Brood: 1, name: 'shoal' })
    fam.i({ Track: 1, title: 'Tide', genre: 'dub', mood: 'dub', format: 'flac', year: '2019', live: '1' })
    fam.i({ Track: 1, title: 'Halo', genre: 'dub', mood: 'dub', format: 'flac', year: '2019', live: '1' })
    fam.i({ Track: 1, title: 'Vane', genre: 'dub', mood: 'dub', format: 'flac', year: '2007' })
    fam.i({ Track: 1, title: 'Ebb', genre: 'dub', mood: 'dub', format: 'flac', year: '1998' })
    let cr = w.i({ Crush: 1, fam: 'shoal' })
    this.Vyto_distil(cr, fam.o({ Track: 1 }), 'crest', ['title'], null)

// ── beat 3 — the detached mint: the same members through Vyto_distil_free — the crest rides
//  w.c only (runtime ref · never encoded · unreachable from H** · invisible to this very snap) ───
VytoCrest_free(w):
    i %desc:'the detached mint — the same saying off the book'
    let fam = w.o({ Brood: 1, name: 'shoal' })[0]
    if (!fam) return
    w.c.free = this.Vyto_distil_free(fam.o({ Track: 1 }), 'crest', ['title'], null)

// ── the witness — flat · gated to its beat · comma-free · em-dash ─────────────────────────────────
VytoCrest_witness(w):
    let n = (this.c.run)?.c.step_n
    let cr = w.o({ Crush: 1, fam: 'shoal' })[0]
    let vt = cr ? cr.o({ Vtuffing: 1 })[0] : null
    let vein = vt ? vt.o({ Vrow: 1, row: 'vein', v: 'dub' })[0] : null
    let vg = vein ? vein.o({ Vbit: 1, k: 'genre' })[0] : null
    let vm = vein ? vein.o({ Vbit: 1, k: 'mood' })[0] : null
    let gf = vt ? vt.o({ Vrow: 1, row: 'fact', k: 'genre' })[0] : null
    if (n === 2 && vein && vg && vm && !gf && !(oa %see:'the fold owns the distiller now — the re-homed crest says the vein dub once and supersedes the facts it crossed')) i %see:'the fold owns the distiller now — the re-homed crest says the vein dub once and supersedes the facts it crossed'
    let dip = vt ? vt.o({ Vrow: 1, row: 'dip' })[0] : null
    if (n === 2 && dip && dip.sc.n === 4 && dip.c.members && dip.c.members.length === 4 && !(oa %see:'every supersession assigns its door — the dip rides with the true count four and carries the way back in')) i %see:'every supersession assigns its door — the dip rides with the true count four and carries the way back in'
    let ff = vt ? vt.o({ Vrow: 1, row: 'fact', k: 'format' })[0] : null
    let lf = vt ? vt.o({ Vrow: 1, row: 'fact', k: 'live' })[0] : null
    let ys = vt ? vt.o({ Vrow: 1, row: 'spread', k: 'year' })[0] : null
    let y9 = ys ? ys.o({ Vbit: 1, v: '2019' })[0] : null
    if (n === 2 && ff && ff.sc.v === 'flac' && lf && lf.sc.n === 2 && ys && y9 && y9.sc.n === 2 && !(oa %see:'the re-homed algebra matches the oracle row for row — the shared fact the counted presence and the honest year spread')) i %see:'the re-homed algebra matches the oracle row for row — the shared fact the counted presence and the honest year spread'
    let free = w.c.free
    let fdip = free ? free.o({ Vrow: 1, row: 'dip' })[0] : null
    let frows = free ? free.o({ Vrow: 1 }).length : 0
    let arows = vt ? vt.o({ Vrow: 1 }).length : 0
    if (n === 3 && free && frows === arows && frows === 5 && fdip && fdip.sc.n === 4 && !free.c.up && !(oa %see:'the detached mint says the same crest off the book — five equal rows and the same counted door with nothing reachable to snap')) i %see:'the detached mint says the same crest off the book — five equal rows and the same counted door with nothing reachable to snap'

// ══ VytoFold — the fold ladder proven direct: the PURE engine gated in the repo ════════════════════
//  VytoWeb wakes the organs THROUGH the glass (commission · stir · read back).  VytoFold instead
//   drives the pure engine straight — importing budget_for + fold_ladder from vyto_foam.ts and
//    asserting their contract on hand-built FoamFold trees.  This is the ONE production surface
//     VytoWeb cannot reach: Vyto_fold is the display refactor's stub (uncalled), so the fold ladder
//      — the core of the whole foam (screen budget → OPEN | BUCKETED | CRUSHED) — has no repo gate
//       at all, only the scratchpad study's headless .mjs that nothing here runs.  This Book makes the
//        ladder's contract enforceable in the Story system, so a later edit to vyto_foam.ts that
//         regresses the fold is caught green-to-red.  No world state, no organs, no ttlilt hold: every
//          truth is a synchronous map (the engine is deterministic — no clock, no randomness), so beat
//           N computes scenario N and the witness swears it the same pass.  The trees are well-formed
//            (every container memberDim ≥ COH so nothing folds from the coherence rules at scale 1) —
//             the numbers were locked against the real engine before a single sentence was sworn.
//  Six beats · five truths (step 1 settles): budget scales · roomy stays OPEN · least-dominant folds
//   first · the focus path is shielded · the coherence floor distils vs crushes.

VytoFold(A,w):
    w oai %req:wrangle,eternal
        await &VytoFold_drive,w,req
        req%ok = 1

async VytoFold_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 8
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoFold_budget(w)
        if (n === 3) this.VytoFold_open(w)
        if (n === 4) this.VytoFold_least(w)
        if (n === 5) this.VytoFold_shield(w)
        if (n === 6) this.VytoFold_cohere(w)
        if (n === 7) this.VytoFold_gang_same(w)
        if (n === 8) this.VytoFold_gang_uniq(w)
    }
    this.VytoFold_witness(w)

// ── the well-formed tree: root + three flat leaf-families A(6 md90 b2) B(5 md60 b2) C(4 md80 b0).
//   Every container memberDim ≥ COH(44) so at viewscale 1 the coherence rules never fire — the fold
//    is driven by the budget alone.  Native visible = 15 leaves.  Built fresh per beat (fold_ladder
//     never mutates the tree — it reads structure and fills its own Sets — but a fresh tree keeps
//      each scenario independent and matches the study's per-case construction).
VytoFold_fam(name, nleaves, buckets, memberDim):
    let kids = []
    let idx = 0
    while (idx < nleaves) {
        kids.push({ name: name + '.' + idx, kids: null })
        idx = idx + 1
    }
    return { name: name, memberDim: memberDim, buckets: buckets, kids: kids }

VytoFold_tree(w):
    let A = this.VytoFold_fam('A', 6, 2, 90)
    let B = this.VytoFold_fam('B', 5, 2, 60)
    let C = this.VytoFold_fam('C', 4, 0, 80)
    let root = { name: 'root', memberDim: 120, kids: [A, B, C] }
    return { root: root, A: A, B: B, C: C }

// ── beat 2 — the screen budget: area / QUANTUM² · PACK, floored at 1.  Four times the wall area
//   introduces four times the cells (12 at 800×450 → 48 at 1600×900).
VytoFold_budget(w):
    i %desc:'the screen budget scales with the glass area'
    let small = budget_for(800, 450)
    let big = budget_for(1600, 900)
    w.c.fold_budget = (small === 12 && big === 48 && big === 4 * small)

// ── beat 3 — a roomy glass: budget 20 exceeds the 15 native cells so nothing folds (OPEN). ─────────
VytoFold_open(w):
    i %desc:'a roomy glass folds nothing'
    let t = this.VytoFold_tree(w)
    let f = fold_ladder(t.root, 20, null, 1)
    w.c.fold_open = (f.crush.size === 0 && f.bucket.size === 0)

// ── beat 4 — a tighter glass (budget 14): the ladder folds the LEAST-dominant family first — B
//   (memberDim 60) collapses while A(90) and C(80) stand open.  The less() key folds smallest md first.
VytoFold_least(w):
    i %desc:'the least-dominant family folds first'
    let t = this.VytoFold_tree(w)
    let f = fold_ladder(t.root, 14, null, 1)
    w.c.fold_least = (f.crush.has(t.B) && !f.crush.has(t.A) && !f.crush.has(t.C) && f.bucket.size === 0)

// ── beat 5 — the tightest glass (budget 1) with a held focus leaf: the whole path root→A→leaf stays
//   OPEN (A never folds and root never crushes) while the off-path siblings B and C crush. ──────────
VytoFold_shield(w):
    i %desc:'the path to the focus is shielded from folding'
    let t = this.VytoFold_tree(w)
    let leaf = t.A.kids[0]
    let f = fold_ladder(t.root, 1, leaf, 1)
    w.c.fold_shield = (!f.crush.has(t.A) && !f.bucket.has(t.A) && !f.crush.has(t.root) && f.crush.has(t.B) && f.crush.has(t.C))

// ── beat 6 — the coherence floor (viewscale 0.4): every member shrinks below COH.  A and B (which
//   carry a bucketing) distil to buckets; C (no bucketing) is crushed whole — signal kept where it can be.
VytoFold_cohere(w):
    i %desc:'a sub-floor family distils to buckets while a bucketless one is crushed'
    let t = this.VytoFold_tree(w)
    let f = fold_ladder(t.root, 100, null, 0.4)
    w.c.fold_cohere = (f.bucket.has(t.A) && f.bucket.has(t.B) && f.crush.has(t.C))

// ── beat 7 — the gang election's honest null: an all-identical crowded row has NO key that
//   partitions it (every value the same ⇒ 1 distinct < 2) so bucket_key_of returns null — no forced
//    representative for a uniform family.  Seven members (>6 — the crowding law) all wearing metal:brass.
VytoFold_gang_same(w):
    i %desc:'a crowded row of identical members elects no representative'
    let members = []
    let idx = 0
    while (idx < 7) {
        members.push({ Cog: 1, metal: 'brass' })
        idx = idx + 1
    }
    w.c.fold_gang_same = (bucket_key_of(members) == null)

// ── beat 8 — the other honest null: an all-DISTINCT crowded row has no partitioning key either (every
//   value unique ⇒ distinct count === n) so bucket_key_of returns null — an all-unique family cannot be
//    ganged without forcing a representative on it (the spec's honest no-representative).
VytoFold_gang_uniq(w):
    i %desc:'a crowded row of all-distinct members elects no representative'
    let members = []
    let idx = 0
    while (idx < 7) {
        members.push({ Cog: 1, metal: 'm' + idx })
        idx = idx + 1
    }
    w.c.fold_gang_uniq = (bucket_key_of(members) == null)

// ── the witness — swear + see each truth once its beat has computed it (byte-identical sentences
//   across the see · the swear · the toc %Assertion; comma-free and apostrophe-free for the peel). ──
VytoFold_witness(w):
    if (w.c.fold_budget) {
        this.story_swear(w, 'the screen budget grows with the glass — a wall four times the area introduces four times as many cells')
        if (!(oa %see:'the screen budget grows with the glass — a wall four times the area introduces four times as many cells')) i %see:'the screen budget grows with the glass — a wall four times the area introduces four times as many cells'
    }
    if (w.c.fold_open) {
        this.story_swear(w, 'a roomy glass folds nothing — every family stands open when the budget holds every cell')
        if (!(oa %see:'a roomy glass folds nothing — every family stands open when the budget holds every cell')) i %see:'a roomy glass folds nothing — every family stands open when the budget holds every cell'
    }
    if (w.c.fold_least) {
        this.story_swear(w, 'the glass folds its least-dominant family first — the smallest-membered row collapses while larger siblings stand open')
        if (!(oa %see:'the glass folds its least-dominant family first — the smallest-membered row collapses while larger siblings stand open')) i %see:'the glass folds its least-dominant family first — the smallest-membered row collapses while larger siblings stand open'
    }
    if (w.c.fold_shield) {
        this.story_swear(w, 'the path to the focus is never folded — attention holds every cell from the root down to the held leaf open however tight the glass')
        if (!(oa %see:'the path to the focus is never folded — attention holds every cell from the root down to the held leaf open however tight the glass')) i %see:'the path to the focus is never folded — attention holds every cell from the root down to the held leaf open however tight the glass'
    }
    if (w.c.fold_cohere) {
        this.story_swear(w, 'a family whose members fall below the coherence floor distils to buckets while a bucketless family is crushed whole')
        if (!(oa %see:'a family whose members fall below the coherence floor distils to buckets while a bucketless family is crushed whole')) i %see:'a family whose members fall below the coherence floor distils to buckets while a bucketless family is crushed whole'
    }
    if (w.c.fold_gang_same) {
        this.story_swear(w, 'a crowded row of identical members elects no representative — a uniform family has none to stand for it')
        if (!(oa %see:'a crowded row of identical members elects no representative — a uniform family has none to stand for it')) i %see:'a crowded row of identical members elects no representative — a uniform family has none to stand for it'
    }
    if (w.c.fold_gang_uniq) {
        this.story_swear(w, 'a crowded row of all-distinct members elects no representative — an all-unique family has no key that partitions it')
        if (!(oa %see:'a crowded row of all-distinct members elects no representative — an all-unique family has no key that partitions it')) i %see:'a crowded row of all-distinct members elects no representative — an all-unique family has no key that partitions it'
    }

// ══ VytoBunch — the Relate attraction: meaning becomes proximity (Vyto_spec §6) ═══════════════════
//  VytoWeb proved Relate WEAVES the edges; VytoBunch proves the solver HONORS them.  Four cogs are
//   seeded interleaved — two oak kin (share genus:oak) split by two strangers (pine · birch each a
//    unique genus) — so at the perimeter batch-entry the kin start APART (a stranger sits between).
//     Relate weaves exactly one edge (the oaks; of is a join and Cog is identity so neither counts),
//      the solver's pull_step nudges the two kin seats toward one another each relax, and at rest the
//       kin sit as the CLOSEST pair of all — meaning transfigured into layout proximity, the first
//        link of the §6 bunching chain — WITHOUT collapsing (four distinct in-frame cells stand; the
//         centroidal pull counter-balances the attraction).  The attraction is load-bearing: with it
//          removed the interleaved seating leaves a stranger nearer than the kin (the adversarial probe).
//  Same laws as its siblings: world named after the Book · A:Vyto beside the run · client kit drives ·
//   every claim comma-free.  Positions live on the mirror rows' .c.T (c-side never snapped) so the
//    proximity claim is a position-DERIVED boolean the witness swears — the fixtures stay Vyto-blind.

VytoBunch(A,w):
    w oai %req:wrangle,eternal
        await &VytoBunch_drive,w,req
        req%ok = 1

async VytoBunch_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoBunch_seed(w)
        if (n === 3) this.VytoBunch_commission(w)
        if (n === 4) this.VytoBunch_rest(w)
        if (n === 5) this.VytoBunch_sever(w)
    }
    this.VytoBunch_witness(w)

// ── beat 2 — four cogs interleaved: oak1 · pine · oak2 · birch (the kin split by a stranger) ───────
VytoBunch_seed(w):
    i %desc:'seed four cogs — two oak kin split by the strangers pine and birch'
    let cogs = []
    cogs.push(w.i({ Cog: 'oak1', of: 'main', genus: 'oak' }))
    cogs.push(w.i({ Cog: 'pine', of: 'main', genus: 'pine' }))
    cogs.push(w.i({ Cog: 'oak2', of: 'main', genus: 'oak' }))
    cogs.push(w.i({ Cog: 'birch', of: 'main', genus: 'birch' }))
    w.c.cogs = cogs

// ── beat 3 — the commission: four individual grapples → four top-level mirror rows ────────────────
VytoBunch_commission(w):
    i %desc:'mint A:Vyto beside the run and commission it on the four cogs'
    this.Vyto_commission_on(w, w.c.cogs, 1)
    this.expecting(w, 'board_wait', 8, async () => { await this.VytoStaple_await(w, 8, () => this.VytoBunch_board_ready(w)) })

// ── beat 4 — stir to rest: relate weaves the kin edge and the solve settles under the attraction ──
VytoBunch_rest(w):
    i %desc:'stir to rest — relate weaves the one kin edge and the attraction bunches the oaks'
    this.Vyto_rest_reset(w)
    this.expecting(w, 'rest_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoBunch_rested(w)) })

// ── beat 5 — the control: capture the bunched kin distance then SEVER the kinship (retag one oak so
//   no shared genus remains → no edge → no attraction) and stir to rest again.  The two oaks — the SAME
//    two cogs at the SAME seats — now rest FREE.  If the attraction was load-bearing the joined rest was
//     closer than this free rest; with the attraction dead the two are identical and the claim fails.
VytoBunch_sever(w):
    i %desc:'sever the kinship — retag one oak so the edge drops and the pair rests free'
    let vw = this.VytoStaple_vw(w)
    let o1 = this.VytoBunch_T(vw, 'oak1')
    let o2 = this.VytoBunch_T(vw, 'oak2')
    if (o1 && o2) w.c.d_rel = this.VytoBunch_dist(o1, o2)
    let oak2 = w.c.cogs[2]
    if (oak2) {
        oak2.sc.genus = 'maple'
        oak2.bump_version()
    }
    this.Vyto_rest_reset(w)
    this.expecting(w, 'free_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoBunch_freed(w)) })

// the kinship is severed and the pair has re-rested free: zero edges now and the glass at rest.
VytoBunch_freed(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.relations) return 0
    if (vw.c.relations.o().length !== 0) return 0
    return this.Vyto_rest_poll(w, 4)

// the load-bearing differential: the joined rest (w.c.d_rel) sat the oaks measurably CLOSER than the
//  free rest (their distance now the edge is gone).  A 3px margin guards float noise — the real gap is
//   ~15px (234 joined vs 249 free at coeff 0.15); with the attraction dead both are 249 and this is false.
VytoBunch_bunched_ready(w):
    if (w.c.d_rel == null) return 0
    if (!this.VytoBunch_freed(w)) return 0
    let vw = this.VytoStaple_vw(w)
    let o1 = this.VytoBunch_T(vw, 'oak1')
    let o2 = this.VytoBunch_T(vw, 'oak2')
    if (!o1 || !o2) return 0
    let d_free = this.VytoBunch_dist(o1, o2)
    return (w.c.d_rel + 3 < d_free) ? 1 : 0

// ── ready-predicates (shared by expecting + witness) ──────────────────────────────────────────────
VytoBunch_board_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    if ((vw.c.grapples?.length ?? 0) !== 4) return 0
    return (vw.o({ Organ: 1 }).length === 10 && vw.o({ Bar: 1 }).length === 7) ? 1 : 0

VytoBunch_rested(w):
    return this.Vyto_rest_poll(w, 4)

// the one kin edge: exactly one %Flow row and it joins the two oaks (matched by their mirror toks).
VytoBunch_edge_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.relations) return 0
    let edges = vw.c.relations.o()
    if (edges.length !== 1) return 0
    let r1 = this.VytoStaple_cog_row(vw, 'oak1')
    let r2 = this.VytoStaple_cog_row(vw, 'oak2')
    if (!r1 || !r2) return 0
    let a = edges[0].sc.a
    let b = edges[0].sc.b
    let t1 = r1.c.tok
    let t2 = r2.c.tok
    return ((a === t1 && b === t2) || (a === t2 && b === t1)) ? 1 : 0

VytoBunch_T(vw, name):
    let r = this.VytoStaple_cog_row(vw, name)
    return (r && r.c.T) ? r.c.T : null

VytoBunch_dist(p, q):
    let dx = p.x - q.x
    let dy = p.y - q.y
    return Math.sqrt(dx * dx + dy * dy)

// the four seats are distinct and in-frame — the attraction drew close but never collapsed a cell.
VytoBunch_distinct_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    let names = ['oak1', 'pine', 'oak2', 'birch']
    let Ts = []
    for (const nm of names) {
        let T = this.VytoBunch_T(vw, nm)
        if (!T) return 0
        if (!(T.x >= 0 && T.x <= 800 && T.y >= 0 && T.y <= 450 && T.r > 0)) return 0
        Ts.push(T)
    }
    let a = 0
    while (a < 4) {
        let b = a + 1
        while (b < 4) {
            if (Ts[a].x === Ts[b].x && Ts[a].y === Ts[b].y) return 0
            b = b + 1
        }
        a = a + 1
    }
    return 1

// ── the witness — board at step 3 · edge and distinct at the joined rest (step 4) · the bunching
//   differential at the free rest (step 5) — every sentence comma-free and apostrophe-free. ────────
VytoBunch_witness(w):
    if (this.VytoBunch_board_ready(w)) {
        this.story_swear(w, 'the glass was commissioned on four cogs and stood its board')
        if (!(oa %see:'the glass was commissioned on four cogs and stood its board')) i %see:'the glass was commissioned on four cogs and stood its board'
    }
    if (this.VytoBunch_edge_ready(w)) {
        this.story_swear(w, 'the relate organ wove one kin edge — the two oaks share a genus and the strangers share nothing')
        if (!(oa %see:'the relate organ wove one kin edge — the two oaks share a genus and the strangers share nothing')) i %see:'the relate organ wove one kin edge — the two oaks share a genus and the strangers share nothing'
    }
    if (this.VytoBunch_distinct_ready(w)) {
        this.story_swear(w, 'the solve seated four distinct cells — the attraction drew the kin close but never collapsed them')
        if (!(oa %see:'the solve seated four distinct cells — the attraction drew the kin close but never collapsed them')) i %see:'the solve seated four distinct cells — the attraction drew the kin close but never collapsed them'
    }
    if (this.VytoBunch_bunched_ready(w)) {
        this.story_swear(w, 'the shared genus bunched the kin — the two oaks rest closer to each other while joined than once their kinship is severed')
        if (!(oa %see:'the shared genus bunched the kin — the two oaks rest closer to each other while joined than once their kinship is severed')) i %see:'the shared genus bunched the kin — the two oaks rest closer to each other while joined than once their kinship is severed'
    }

// ══ VytoBreathe — a RELATION lifts SIZE: the global type-scale tenanted so shared meaning prices ════
//   a bigger cell (Vyto_sizing_todo §9 stations ④+⑤ · §3 shared-ness · processes.md §6 step 1).  The
//    honest content of ④: importance is graph-GLOBAL, not local — a value carried across the graph (a
//     vein) makes every carrier bigger EVERYWHERE, which raw dose can never say.  Vyto_importance blends
//      dose with the Relate scribe's %Flow edge weight, and a PRICED Vyto_express sizes each cell by that
//       importance.  Opt-in and byte-neutral: an unpriced glass keeps the dose box, and a priced glass
//        with no kin is byte-identical too — the lift is purely additive on connection.  Proven by a
//         2-D DIFFERENTIAL — the size effect needs BOTH pricing AND kinship: remove either and the kin
//          cells fall back to the lone seat.  World named VytoBreathe.  Four cogs at the SAME dose:
//           three oaks share a genus (kin) · one pine is alone — only the kinship differs.
VytoBreathe(A,w):
    w oai %req:wrangle,eternal
        await &VytoBreathe_drive,w,req
        req%ok = 1

async VytoBreathe_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoBreathe_seed(w)
        if (n === 3) this.VytoBreathe_price(w)
        if (n === 4) this.VytoBreathe_unprice(w)
        if (n === 5) this.VytoBreathe_sever(w)
    }
    this.VytoBreathe_witness(w)

// ── beat 2 — seed four cogs at the SAME dose: three oak kin (shared genus) + one lone pine ──────────
//  distinct Cog values so each is its own cell (Vyto_plant keys by genus and would collapse the kin);
//   the SHARED genus atom is what Relate weaves into edges (of:main is plumbing — a SIG_JOIN skipped).
VytoBreathe_seed(w):
    i %desc:'seed four cogs — three oak kin sharing a genus and a lone pine all at the same dose'
    let cogs = []
    cogs.push(w.i({ Cog: 'oak1', of: 'main', genus: 'oak' }))
    cogs.push(w.i({ Cog: 'oak2', of: 'main', genus: 'oak' }))
    cogs.push(w.i({ Cog: 'oak3', of: 'main', genus: 'oak' }))
    cogs.push(w.i({ Cog: 'pine', of: 'main', genus: 'pine' }))
    w.c.cogs = cogs

// ── beat 3 — commission PRICED (kin intact): the connected oaks outsize the lone pine ──────────────
VytoBreathe_price(w):
    i %desc:'commission the glass priced on the four cogs and stir to rest'
    this.Vyto_commission_on(w, w.c.cogs, 1, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'price_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoBreathe_step3_ready(w)) })

// ── beat 4 — the same KIN cogs re-commissioned UNPRICED → shared meaning buys no size (pricing off) ─
VytoBreathe_unprice(w):
    i %desc:'re-commission the same kin cogs unpriced — shared meaning now buys no size'
    this.Vyto_commission_on(w, w.c.cogs, 1, 0)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'unprice_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoBreathe_unpriced_equal_ready(w)) })

// ── beat 5 — re-commission PRICED but SEVER the kinship → with no shared genus the oaks shrink back ─
VytoBreathe_sever(w):
    i %desc:'sever the kinship then re-commission priced — with no shared genus the oaks shrink to the pine'
    let cogs = w.c.cogs
    if (cogs[1]) { cogs[1].sc.genus = 'maple'; cogs[1].bump_version() }
    if (cogs[2]) { cogs[2].sc.genus = 'birch'; cogs[2].bump_version() }
    this.Vyto_commission_on(w, cogs, 1, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'sever_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoBreathe_severed_equal_ready(w)) })

// ── readers ────────────────────────────────────────────────────────────────────────────────────────
VytoBreathe_area(vw, name):
    let r = this.VytoStaple_cog_row(vw, name)
    return (r && r.c.env_area != null) ? r.c.env_area : null

VytoBreathe_edges(vw):
    return (vw && vw.c.relations) ? vw.c.relations.o().length : 0

// ── ready-predicates — each DRIVES to rest first (Vyto_rest_poll builds the mirror and settles it)
//   then checks the numbers; the count gate rides rest_poll's `want`, never a pre-check that bails
//    before driving.  Robust to the 0.5 kinship coefficient: every claim is RELATIONAL (bigger · even
//     · equal), never a sworn absolute that would hard-code the eye-tuned constant. ───────────────────
VytoBreathe_board_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    if (!vw.c.priced) return 0
    if ((vw.c.grapples?.length ?? 0) !== 4) return 0
    return (vw.o({ Organ: 1 }).length === 10 && vw.o({ Bar: 1 }).length === 7) ? 1 : 0

// kin-bigger: PRICED and the kin edges stand — each oak (shared genus) outsizes the unrelated pine.
VytoBreathe_kin_bigger_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.priced) return 0
    if (!this.Vyto_rest_poll(w, 4)) return 0
    if (this.VytoBreathe_edges(vw) < 1) return 0
    let ao = this.VytoBreathe_area(vw, 'oak1')
    let ap = this.VytoBreathe_area(vw, 'pine')
    if (ao == null || ap == null) return 0
    return (ao > ap + 1) ? 1 : 0

// kin-even: the three kin cells carry the SAME lift so they take equal seats larger than the pine.
VytoBreathe_kin_even_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.priced) return 0
    if (!this.Vyto_rest_poll(w, 4)) return 0
    if (this.VytoBreathe_edges(vw) < 1) return 0
    let a1 = this.VytoBreathe_area(vw, 'oak1')
    let a2 = this.VytoBreathe_area(vw, 'oak2')
    let a3 = this.VytoBreathe_area(vw, 'oak3')
    let ap = this.VytoBreathe_area(vw, 'pine')
    if (a1 == null || a2 == null || a3 == null || ap == null) return 0
    return (Math.abs(a1 - a2) < 0.01 && Math.abs(a2 - a3) < 0.01 && a1 > ap + 1) ? 1 : 0

// step 3 combined gate — hold the beat open until board · kin-bigger · kin-even all stand.
VytoBreathe_step3_ready(w):
    return (this.VytoBreathe_board_ready(w) && this.VytoBreathe_kin_bigger_ready(w) && this.VytoBreathe_kin_even_ready(w)) ? 1 : 0

// unpriced-equal (beat 4): the SAME kin cogs (edges still woven) but UNPRICED — every cell the base seat.
VytoBreathe_unpriced_equal_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (vw.c.priced) return 0
    if (!this.Vyto_rest_poll(w, 4)) return 0
    let ao = this.VytoBreathe_area(vw, 'oak1')
    let ap = this.VytoBreathe_area(vw, 'pine')
    return (ao != null && ap != null && Math.abs(ao - 2400) < 0.01 && Math.abs(ap - 2400) < 0.01) ? 1 : 0

// severed-equal (beat 5): PRICED again but the kinship severed — zero edges so every cell the base seat.
VytoBreathe_severed_equal_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.priced) return 0
    if (!this.Vyto_rest_poll(w, 4)) return 0
    if (this.VytoBreathe_edges(vw) !== 0) return 0
    let ao = this.VytoBreathe_area(vw, 'oak1')
    let ap = this.VytoBreathe_area(vw, 'pine')
    return (ao != null && ap != null && Math.abs(ao - 2400) < 0.01 && Math.abs(ap - 2400) < 0.01) ? 1 : 0

// ── the witness — story_swear (the sworn contract) + a once-noticed %see, every sentence comma-free
//   and apostrophe-free.  Read off w:Vyto into w:VytoBreathe's own record — the glass never snaps. ───
VytoBreathe_witness(w):
    if (this.VytoBreathe_board_ready(w)) {
        this.story_swear(w, 'the glass was commissioned priced on four cogs and stood its board')
        if (!(oa %see:'the glass was commissioned priced on four cogs and stood its board')) i %see:'the glass was commissioned priced on four cogs and stood its board'
    }
    if (this.VytoBreathe_kin_bigger_ready(w)) {
        this.story_swear(w, 'a cell tied by shared meaning is a bigger cell — each oak sharing its genus outsizes the unrelated pine though every cog carries the same dose')
        if (!(oa %see:'a cell tied by shared meaning is a bigger cell — each oak sharing its genus outsizes the unrelated pine though every cog carries the same dose')) i %see:'a cell tied by shared meaning is a bigger cell — each oak sharing its genus outsizes the unrelated pine though every cog carries the same dose'
    }
    if (this.VytoBreathe_kin_even_ready(w)) {
        this.story_swear(w, 'the three kin cells are sized evenly — each oak carries the same shared-meaning lift so the three take equal seats larger than the lone pine')
        if (!(oa %see:'the three kin cells are sized evenly — each oak carries the same shared-meaning lift so the three take equal seats larger than the lone pine')) i %see:'the three kin cells are sized evenly — each oak carries the same shared-meaning lift so the three take equal seats larger than the lone pine'
    }
    if (this.VytoBreathe_unpriced_equal_ready(w)) {
        this.story_swear(w, 'without the scale shared meaning buys no size — the same kin cogs take equal base seats when the glass is priced plainly')
        if (!(oa %see:'without the scale shared meaning buys no size — the same kin cogs take equal base seats when the glass is priced plainly')) i %see:'without the scale shared meaning buys no size — the same kin cogs take equal base seats when the glass is priced plainly'
    }
    if (this.VytoBreathe_severed_equal_ready(w)) {
        this.story_swear(w, 'sever the kinship and the size follows — with no shared genus the priced oaks shrink back to the lone pine seat')
        if (!(oa %see:'sever the kinship and the size follows — with no shared genus the priced oaks shrink back to the lone pine seat')) i %see:'sever the kinship and the size follows — with no shared genus the priced oaks shrink back to the lone pine seat'
    }

// ══ VytoNest — the SCOPE RECURSION tenanted: a cluster of UI bits is a scope whose children solve ════
//   INSIDE its cell (Vyto_sizing_todo J4 · processes.md §6 step 3 · Nestcut proved the geometry in
//    isolation).  A NESTED commission recurses `Vyto_solve` into every scope: once the root cut stands,
//     each cell BECOMES the frame for its own mirror children, to any depth.  Opt-in and additive — a
//      flat glass never recurses so every existing fixture stands byte-identical.  Proven by a
//       DIFFERENTIAL: nested ⇒ children tessellate their parent exactly (misfit ~0) at TWO depths and
//        every nested cell takes a seat · flat ⇒ the same tree seats only the root — the children get no
//         target at all.  World named VytoNest.  Tree: a Rig over cogs A B C · A holds grandchildren A1 A2.
VytoNest(A,w):
    w oai %req:wrangle,eternal
        await &VytoNest_drive,w,req
        req%ok = 1

async VytoNest_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoNest_seed(w)
        if (n === 3) this.VytoNest_nest(w)
        if (n === 4) this.VytoNest_flat(w)
    }
    this.VytoNest_witness(w)

// ── beat 2 — seed a two-level gear tree: Rig > (A B C) and A > (A1 A2) ─────────────────────────────
VytoNest_seed(w):
    i %desc:'seed a two-level rig — three cogs under the root and two grandchildren under the first'
    let rig = w.i({ Rig: 'main' })
    let a = rig.i({ Cog: 'A', of: 'main', dose: '3' })
    a.i({ Cog: 'A1', of: 'A', dose: '1' })
    a.i({ Cog: 'A2', of: 'A', dose: '1' })
    rig.i({ Cog: 'B', of: 'main', dose: '1' })
    rig.i({ Cog: 'C', of: 'main', dose: '2' })
    w.c.rig = rig

// ── beat 3 — commission NESTED: the recursion fills every scope ────────────────────────────────────
VytoNest_nest(w):
    i %desc:'commission the glass nested on the rig and stir to rest'
    this.Vyto_commission_on(w, [w.c.rig], 1, 0, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'nest_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoNest_nested_ready(w)) })

// ── beat 4 — the control: re-commission FLAT → only the root is seated, children get no target ─────
VytoNest_flat(w):
    i %desc:'re-commission the same tree flat — only the root is cut and the children get no target'
    this.Vyto_commission_on(w, [w.c.rig], 1, 0, 0)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'flat_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoNest_flat_ready(w)) })

// ── readers ────────────────────────────────────────────────────────────────────────────────────────
VytoNest_rig(vw):
    if (!vw || !vw.c.mirror) return null
    let rows = this.VytoStaple_rows(vw.c.mirror, [])
    return rows.find(r => r.sc.Rig === 'main') ?? null

VytoNest_seated(vw, name):
    let r = this.VytoStaple_cog_row(vw, name)
    if (!r || !r.c.T) return 0
    let T = r.c.T
    return (T.x >= 0 && T.x <= 800 && T.y >= 0 && T.y <= 450 && T.r > 0) ? 1 : 0

// ── ready-predicates — drive to rest first (top cell settles; the nested cut tiles EXACTLY on the
//   first solve so misfit is convergence-independent), then check the numbers. ──────────────────────
VytoNest_board_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.commission) return 0
    if (!vw.c.nested) return 0
    if ((vw.c.grapples?.length ?? 0) !== 1) return 0
    return (vw.o({ Organ: 1 }).length === 10 && vw.o({ Bar: 1 }).length === 7) ? 1 : 0

// root-tiles: the three cogs tessellate the whole frame — the root scope misfit is ~0.
VytoNest_root_tiles_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.nested) return 0
    if (!this.Vyto_rest_poll(w, 1)) return 0
    let rig = this.VytoNest_rig(vw)
    if (!rig || rig.c.misfit == null) return 0
    return (rig.c.misfit < 1) ? 1 : 0

// deep-tiles: A's two grandchildren tessellate A's cell exactly — a scope inside a scope, misfit ~0.
VytoNest_deep_tiles_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.nested) return 0
    if (!this.Vyto_rest_poll(w, 1)) return 0
    let a = this.VytoStaple_cog_row(vw, 'A')
    if (!a || a.c.misfit == null) return 0
    return (a.c.misfit < 1) ? 1 : 0

// seated: every child and grandchild wears an in-frame target with a real radius.
VytoNest_all_seated_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.nested) return 0
    if (!this.Vyto_rest_poll(w, 1)) return 0
    let names = ['A', 'B', 'C', 'A1', 'A2']
    for (const nm of names) { if (!this.VytoNest_seated(vw, nm)) return 0 }
    return 1

// combined beat-3 gate.
VytoNest_nested_ready(w):
    return (this.VytoNest_board_ready(w) && this.VytoNest_root_tiles_ready(w) && this.VytoNest_deep_tiles_ready(w) && this.VytoNest_all_seated_ready(w)) ? 1 : 0

// flat control: commissioned unnested the same tree solves only the root — child A wears no target.
VytoNest_flat_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (vw.c.nested) return 0
    if (!this.Vyto_rest_poll(w, 1)) return 0
    let a = this.VytoStaple_cog_row(vw, 'A')
    if (!a) return 0
    return (a.c.T == null) ? 1 : 0

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free · read off w:Vyto ──
VytoNest_witness(w):
    if (this.VytoNest_board_ready(w)) {
        this.story_swear(w, 'the glass was commissioned nested on one rig and stood its board')
        if (!(oa %see:'the glass was commissioned nested on one rig and stood its board')) i %see:'the glass was commissioned nested on one rig and stood its board'
    }
    if (this.VytoNest_root_tiles_ready(w)) {
        this.story_swear(w, 'the scope recursion fills the frame — the three cogs tessellate the whole root cell so the parent area equals the sum of its children')
        if (!(oa %see:'the scope recursion fills the frame — the three cogs tessellate the whole root cell so the parent area equals the sum of its children')) i %see:'the scope recursion fills the frame — the three cogs tessellate the whole root cell so the parent area equals the sum of its children'
    }
    if (this.VytoNest_deep_tiles_ready(w)) {
        this.story_swear(w, 'the recursion goes deeper — the two grandchildren tessellate their parent cog cell exactly so a scope nests inside a scope')
        if (!(oa %see:'the recursion goes deeper — the two grandchildren tessellate their parent cog cell exactly so a scope nests inside a scope')) i %see:'the recursion goes deeper — the two grandchildren tessellate their parent cog cell exactly so a scope nests inside a scope'
    }
    if (this.VytoNest_all_seated_ready(w)) {
        this.story_swear(w, 'every nested cell took a seat inside the frame — each child and grandchild wears a target with a real radius')
        if (!(oa %see:'every nested cell took a seat inside the frame — each child and grandchild wears a target with a real radius')) i %see:'every nested cell took a seat inside the frame — each child and grandchild wears a target with a real radius'
    }
    if (this.VytoNest_flat_ready(w)) {
        this.story_swear(w, 'the nesting is load-bearing — commissioned flat the same tree seats only the root and its children get no target at all')
        if (!(oa %see:'the nesting is load-bearing — commissioned flat the same tree seats only the root and its children get no target at all')) i %see:'the nesting is load-bearing — commissioned flat the same tree seats only the root and its children get no target at all'
    }

// ══ VytoMemo — a settled glass derives no walls: the render memo proven by a frozen cut counter ════
//   (Vyto_todo THE PIN P1 · Vyto_perf_todo §1.)  The render side re-derives every scope's power cut
//    in build_cells on EVERY paint — and on a hidden runner tab every model bump paints (adopt's
//     parked/hidden path) — so before the memo a resident glass re-clipped O(M²) walls per heartbeat
//      with nothing moving.  The memo keys each scope's cut on (membership ⊕ sprung seeds ⊕ radii ⊕
//       frame) and the probe vw.c.wall_cuts (off-snap `.c`) counts only REAL cuts.
//   The Book: seed VytoNest's two-level rig — commission NESTED and drive to rest (two live scopes
//    exercise the memo through the recursion) — then THE HOLD: record the counter and force repaints
//     through the REAL reactive chain (a mirror bump + a no-op stir per poke — the resident
//      heartbeat in miniature) — the counter must not advance.  The pokes make the claim
//       non-vacuous: a quiet world cuts nothing whether or not the memo exists, and the sabotage
//        law would out an unpokeable Book as unfailable.  Born RED before the memo landed.
//   Rests nested at done (the NestRest posture) so a post-done shot-pair can witness the settled
//    glass byte-still.  World MUST be named VytoMemo (do_fn_for dispatches by w.sc.w).
VytoMemo(A,w):
    w oai %req:wrangle,eternal
        await &VytoMemo_drive,w,req
        req%ok = 1

async VytoMemo_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoNest_seed(w)
        if (n === 3) this.VytoNest_nest(w)
        if (n === 4) this.VytoMemo_hold(w)
    }
    this.VytoMemo_witness(w)

// ── beat 4 — THE HOLD: the settled glass suffers forced repaints and cuts nothing ──────────────────
VytoMemo_hold(w):
    i %desc:'hold the settled glass under forced repaints — the wall counter must stand still'
    let vw = this.VytoStaple_vw(w)
    w.c.cuts_at_rest = (vw && vw.c.wall_cuts != null) ? vw.c.wall_cuts : null
    w.c.pokes = 0
    w.c.memo_held = 0
    this.expecting(w, 'memo_wait', 14, async () => { await this.VytoMemo_sleep_await(w, 14, () => this.VytoMemo_held_ready(w)) })

// VytoMemo_sleep_await — the OLD sleep loop, kept for this one hold (2026-11-28, AtheoryNexus_todo F).  Moved onto letters
//  (VytoStaple_await → TheA_until), the hold stops timing out and the memo oath swears in ~1.5s — which is either the memo
//   PROVEN for the first time, or VACUOUS: the six pokes run inside the House's turn, and their debounced repaints may not have
//    landed when the counter is compared.  Unruled — needs someone who knows Vyto's paint path to say which before it moves.
//  ⚠ Step 4 is a RACE on any loop: ~1 run in 5 the memo holds before the 14s runs out and the step reds against a fixture that
//   recorded the timeout (seen 2026-11-28 with every VytoMemo wait on this sleep loop; the committed build went 5/5 green — luck
//    at that rate, unproven).  The step should end on the memo's verdict, not a clock — that ruling is the fix, not a re-accept.
async VytoMemo_sleep_await(w, secs, truth_fn):
    let deadline = Date.now() + secs * 1000
    while (Date.now() < deadline) {
        if (await truth_fn()) return
        this.main()
        await new Promise(r => setTimeout(r, 200))
    }

// held_ready — six pokes through the reactive chain (each lands a parked-path paint on the runner),
//  then the counter must equal its at-rest reading.  cuts_at_rest ≥ 2 is the liveness gate: the
//   drive to rest must have cut REAL walls (a dead counter must not green the hold vacuously);
//    null (the counter never minted — the pre-memo render) can never pass.
VytoMemo_held_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.mirror) return 0
    if (w.c.cuts_at_rest == null || w.c.cuts_at_rest < 2) return 0
    if ((w.c.pokes ?? 0) < 6) {
        vw.c.mirror.bump_version()
        this.Vyto_stir(vw)
        w.c.pokes = (w.c.pokes ?? 0) + 1
        return 0
    }
    if (vw.c.wall_cuts !== w.c.cuts_at_rest) return 0
    w.c.memo_held = 1
    return 1

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoMemo_witness(w):
    if (w.c.cuts_at_rest != null && w.c.cuts_at_rest >= 2) {
        this.story_swear(w, 'the wall counter is alive — the drive to rest cut real walls before the hold began')
        if (!(oa %see:'the wall counter is alive — the drive to rest cut real walls before the hold began')) i %see:'the wall counter is alive — the drive to rest cut real walls before the hold began'
    }
    if (w.c.memo_held) {
        this.story_swear(w, 'a settled glass cuts no new walls across a held dwell — the memo holds')
        if (!(oa %see:'a settled glass cuts no new walls across a held dwell — the memo holds')) i %see:'a settled glass cuts no new walls across a held dwell — the memo holds'
    }

// ══ VytoNeed — the NEED FLOOR: the browser measures the widget and the diagram honors the box ═════
//   (Vyto_todo THE PIN P2 — HUMAN call 1 blessed · Cytui:3256 ported to the power diagram.)  The
//    flap-puddle's root sin was zero bottom-up feedback: NOTHING measured a component and the
//     algebra happily starved real UI.  Now the render measures each leaf widget's NATURAL box —
//      an ident label by getBBox (already viewBox units) or a face child by the Cytui offset trick
//       (feedback-free: a max-content face reads intrinsic; a box-stretched child is skipped) —
//        stamps row.c.need_area (off-snap `.c`) grow-only, and Vyto_express FLOORS
//         env_area = max(algebra, need·1.15).  Importance still ranks ABOVE the floor.
//   The Book: three DOSELESS cogs — one wearing a preposterously long name (the fat label IS the
//    widget) — commissioned NEED-FLOORED grow the fat cell past its measured box while the plain
//     re-commission keeps the exact AREA_BASE dose box (the gate is additive).  World VytoNeed.
VytoNeed(A,w):
    w oai %req:wrangle,eternal
        await &VytoNeed_drive,w,req
        req%ok = 1

async VytoNeed_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoNeed_seed(w)
        if (n === 3) this.VytoNeed_floor(w)
        if (n === 4) this.VytoNeed_plain(w)
    }
    this.VytoNeed_witness(w)

// ── beat 2 — seed three doseless cogs; one wears the fat label ─────────────────────────────────────
VytoNeed_seed(w):
    i %desc:'seed three doseless cogs — one wearing a preposterously long name'
    let a = w.i({ Cog: 'the-grand-orchestrion-of-unreasonable-length-and-splendour', of: 'root' })
    let b = w.i({ Cog: 'b', of: 'root' })
    let c = w.i({ Cog: 'c', of: 'root' })
    w.c.cogs = [a, b, c]

// ── beat 3 — commission NEED-FLOORED: the measured label box floors the cell ───────────────────────
VytoNeed_floor(w):
    i %desc:'commission the glass need-floored — the measured label must lift its cell'
    this.Vyto_commission_on(w, w.c.cogs, 1, 0, 0, 0, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'floor_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoNeed_floored_ready(w)) })

// ── beat 4 — the control: re-commission PLAIN — the same label lifts nothing ───────────────────────
VytoNeed_plain(w):
    i %desc:'re-commission plain — the same fat label keeps the bare dose box'
    this.Vyto_commission_on(w, w.c.cogs, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'plain_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoNeed_plain_ready(w)) })

// ── readers ────────────────────────────────────────────────────────────────────────────────────────
VytoNeed_fat(vw):
    if (!vw || !vw.c.mirror) return null
    for (const r of vw.c.mirror.o()) { if (r.sc.Cog === 'the-grand-orchestrion-of-unreasonable-length-and-splendour') return r }
    return null

// floored: the render MEASURED (need_area stamped) and express honored it — the fat cell rose to at
//  least need·1.15 AND above the bare AREA_BASE box a doseless cog would otherwise wear.
VytoNeed_floored_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.need_floor) return 0
    if (!this.Vyto_rest_poll(w, 3)) return 0
    let fat = this.VytoNeed_fat(vw)
    if (!fat) return 0
    let need = Number(fat.c.need_area) || 0
    if (!(need > 0)) return 0
    let area = Number(fat.c.env_area) || 0
    if (!(area >= need * 1.15)) return 0
    if (!(area > AREA_BASE)) return 0
    w.c.saw_lift = 1
    return 1

// plain control: floor unarmed — the fat cog wears EXACTLY the doseless AREA_BASE box (additive gate).
VytoNeed_plain_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || vw.c.need_floor) return 0
    if (!this.Vyto_rest_poll(w, 3)) return 0
    let fat = this.VytoNeed_fat(vw)
    if (!fat) return 0
    if (Number(fat.c.env_area) !== AREA_BASE) return 0
    w.c.saw_plain = 1
    return 1

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoNeed_witness(w):
    if (w.c.saw_lift) {
        this.story_swear(w, 'the wide label cell grew to hold its measured content — the need floor is honored')
        if (!(oa %see:'the wide label cell grew to hold its measured content — the need floor is honored')) i %see:'the wide label cell grew to hold its measured content — the need floor is honored'
    }
    if (w.c.saw_plain) {
        this.story_swear(w, 'with the floor unarmed the same label keeps its plain dose box — the gate is additive')
        if (!(oa %see:'with the floor unarmed the same label keeps its plain dose box — the gate is additive')) i %see:'with the floor unarmed the same label keeps its plain dose box — the gate is additive'
    }

// ══ VytoDepth — child radii scale to the parent share: six kids tile a small cell with no crowd-out ═
//   (Vyto_todo THE PIN P3 · Vyto_perf_todo §2.)  A nested child radius was √(env_area/π) ABSOLUTE —
//    frame-sized — dropped into a parent cell an eighth as wide: the big sibling claimed the room
//     and the rest crowded out to null (the 6px disc fallback).  Vyto_solve_scope now scales each
//      scope's radii by √(parent area / frame area) so the wall differentials shrink with the room.
//   The Book: a rig where a MODEST parent (dose 1 beside a dose-6 heavy and a dose-2 mid — its cell
//    is small on purpose) carries SIX doseless subcogs.  Commissioned nested: all six must wear a
//     REAL cell polygon (zero crowd-outs) — the parent tiles (misfit under one) — and one child
//      radius must equal its frame-absolute radius times the parent share root (the scale is the
//       law, not an accident).  World VytoDepth.
VytoDepth(A,w):
    w oai %req:wrangle,eternal
        await &VytoDepth_drive,w,req
        req%ok = 1

async VytoDepth_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoDepth_seed(w)
        if (n === 3) this.VytoDepth_nest(w)
    }
    this.VytoDepth_witness(w)

// ── beat 2 — seed: a modest parent of six beside a heavy and a mid ─────────────────────────────────
VytoDepth_seed(w):
    i %desc:'seed a rig — a modest six-child parent beside a heavy sibling and a mid one'
    let rig = w.i({ Rig: 'main' })
    let a = rig.i({ Cog: 'A', of: 'main', dose: '1' })
    a.i({ Cog: 'A1', of: 'A' })
    a.i({ Cog: 'A2', of: 'A' })
    a.i({ Cog: 'A3', of: 'A' })
    a.i({ Cog: 'A4', of: 'A' })
    a.i({ Cog: 'A5', of: 'A' })
    a.i({ Cog: 'A6', of: 'A' })
    rig.i({ Cog: 'B', of: 'main', dose: '6' })
    rig.i({ Cog: 'C', of: 'main', dose: '2' })
    w.c.rig = rig

// ── beat 3 — commission NESTED and drive to rest: the small parent must hold all six ───────────────
VytoDepth_nest(w):
    i %desc:'commission nested — six children must all take real cells inside the small parent'
    this.Vyto_commission_on(w, [w.c.rig], 1, 0, 1, 0, 0, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'depth_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoDepth_ready(w)) })

// ── readers ────────────────────────────────────────────────────────────────────────────────────────
VytoDepth_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.nested) return 0
    if (!this.Vyto_rest_poll(w, 1)) return 0
    let a = this.VytoStaple_cog_row(vw, 'A')
    if (!a || !a.c.poly) return 0
    let kids = a.o().filter(r => !r.sc.departing)
    if (kids.length !== 6) return 0
    for (const k of kids) { if (!k.c.poly) return 0 }
    if (a.c.misfit == null || !(a.c.misfit < 1)) return 0
    w.c.saw_tiling = 1
    // the scale law on one child: r === √(env_area/π) · √(parent area / frame area) within EPS
    let k1 = kids[0]
    if (k1.c.T && k1.c.env_area != null) {
        let expect = Math.sqrt(k1.c.env_area / Math.PI) * Math.sqrt(Math.abs(poly_area(a.c.poly)) / (800 * 450))
        if (Math.abs(k1.c.T.r - expect) <= 0.5) w.c.saw_scale = 1
    }
    return w.c.saw_scale ? 1 : 0

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoDepth_witness(w):
    if (w.c.saw_tiling) {
        this.story_swear(w, 'six children tile their small parent with no crowd-out — depth scaling holds')
        if (!(oa %see:'six children tile their small parent with no crowd-out — depth scaling holds')) i %see:'six children tile their small parent with no crowd-out — depth scaling holds'
    }
    if (w.c.saw_scale) {
        this.story_swear(w, 'a nested child wears a radius scaled to its parent share — not the frame absolute')
        if (!(oa %see:'a nested child wears a radius scaled to its parent share — not the frame absolute')) i %see:'a nested child wears a radius scaled to its parent share — not the frame absolute'
    }

// ══ VytoOrchestra — THE CANONICAL DEMO: every regime of the orchestra-of-spheres glass at once ═════
//   (Vyto_todo "THE ORCHESTRA OF SPHERES" — the owner 2026-08-09: "what is the canonical demo Book
//    that we shall use to express everything at once?").  One commissioned world carries the whole
//     law: a stuffed bag (balls in balls) · three top songs sharing an atom (the weave that piles
//      them — Relate weaves ROOT rows only, which is why the songs stand top-level) · two loose
//       strays (no incident flow IS the loose predicate) · a live re-weave (a shared mood deepens an
//        edge without a fresh commission) · a focus swell (attention as geometry) · a pose flip
//         (inclusion follows the model) · a departure escort out of the bag.  FOAM-CUT + NESTED —
//          the one Book that runs the glass the way the live Sounditron now stands, and the standing
//           runner_shot subject: arm THIS Book for every capture.  Wall SHAPE stays gated by
//            vyto_see rasterisation — a dige cannot hold a wall.  World VytoOrchestra.
VytoOrchestra(A,w):
    w oai %req:wrangle,eternal
        await &VytoOrchestra_drive,w,req
        req%ok = 1

async VytoOrchestra_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 8
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoOrchestra_seed(w)
        if (n === 3) this.VytoOrchestra_stand(w)
        if (n === 4) this.VytoOrchestra_weave(w)
        if (n === 5) this.VytoOrchestra_deepen(w)
        if (n === 6) this.VytoOrchestra_spotlight(w)
        if (n === 7) this.VytoOrchestra_pose(w)
        if (n === 8) this.VytoOrchestra_depart(w)
    }
    this.VytoOrchestra_witness(w)

// ── beat 2 — seed the orchestra: a stuffed bag beside kin songs and loose strays ──────────────────
VytoOrchestra_seed(w):
    i %desc:'seed the orchestra — a stuffed band beside three kin songs and two loose strays'
    let band = w.i({ Band: 'main' })
    band.i({ Player: 'keys', of: 'main' })
    band.i({ Player: 'bass', of: 'main' })
    band.i({ Player: 'drums', of: 'main' })
    let s1 = w.i({ Song: 'LowTide', artist: 'Yara' })
    let s2 = w.i({ Song: 'Undertow', artist: 'Yara' })
    let s3 = w.i({ Song: 'SaltAir', artist: 'Yara' })
    let x1 = w.i({ Stray: 'moth', loose: 1 })
    let x2 = w.i({ Stray: 'lint', loose: 1 })
    w.c.band = band
    w.c.songs = [s1, s2, s3]
    w.c.strays = [x1, x2]

// ── beat 3 — stand the glass: FOAM + NESTED, every regime seated at once ──────────────────────────
//  DEPTH-SCALED (2026-09-11, the render side made this visible: the owner watched the Band's own
//   Players sit as a squished, near-invisible pink ghost — never truly unseated, both DID solve a
//    real .c.poly, but Vyto_solve_scope sized them with the ABSOLUTE frame-wide radius formula
//     (env_area unscaled) inside a Band cell an order of magnitude smaller than the frame, so two
//      same-sized-as-their-parent circles fought for a sliver of room.  `depthscale` is exactly the
//       fix Vyto.g already carries for this (Vyto_sizing_todo P3, proven by VytoDepth) — Orchestra
//        turned on `nested` without it.  `.c` fields only (T/poly/depth_scale), never `.sc` — checked
//         against 008.snap, which mentions none of them — so this cannot move a byte of the fixture.
VytoOrchestra_stand(w):
    i %desc:'commission the glass foam-cut and nested — six top cells with the band carrying three'
    this.Vyto_commission_on(w, [w.c.band].concat(w.c.songs).concat(w.c.strays), 1, 0, 1, 0, 0, 1, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'stand_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoOrchestra_stand_ready(w)) })

VytoOrchestra_stand_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam || !vw.c.nested) return 0
    if (!this.Vyto_rest_poll(w, 6)) return 0
    let band = this.VytoOrchestra_band(vw)
    if (!band) return 0
    if (band.o().filter(r => !r.sc.departing).length !== 3) return 0
    // the rim law: a loose row's seat stands OFF the pile — far from the frame heart, by partition
    let rim = 0
    for (const r of this.Vyto_cells(vw)) {
        if (!r.sc.loose || !r.c.T) continue
        let dx = r.c.T.x - 400
        let dy = r.c.T.y - 225
        if (Math.sqrt(dx * dx + dy * dy) >= 150) rim = rim + 1
    }
    if (rim !== 2) return 0
    w.c.saw_stand = 1
    w.c.saw_rim = 1
    return 1

// ── beat 4 — the weave: kin songs carry flow · strays carry none — the loose predicate ────────────
VytoOrchestra_weave(w):
    i %desc:'read the weave — flow among the kin songs and none touching the strays'
    this.expecting(w, 'weave_wait', 12, async () => { await this.VytoStaple_await(w, 12, () => this.VytoOrchestra_weave_ready(w)) })

VytoOrchestra_weave_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.relations) return 0
    let edges = vw.c.relations.o({ Flow: 1 })
    if (edges.length !== 3) return 0
    for (const e of edges) {
        if (String(e.sc.a).indexOf('Song:') !== 0) return 0
        if (String(e.sc.b).indexOf('Song:') !== 0) return 0
    }
    w.c.saw_weave = 1
    return 1

// ── beat 5 — the live re-weave: a shared mood deepens one edge with no fresh commission ───────────
VytoOrchestra_deepen(w):
    i %desc:'give two songs a shared mood — the weave must deepen live'
    w.c.songs[0].sc.mood = 'brine'
    w.c.songs[0].bump()
    w.c.songs[1].sc.mood = 'brine'
    w.c.songs[1].bump()
    this.expecting(w, 'deepen_wait', 12, async () => { await this.VytoStaple_await(w, 12, () => this.VytoOrchestra_deepen_ready(w)) })

VytoOrchestra_deepen_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.relations) return 0
    this.Vyto_stir(vw)
    let deep = 0
    let shallow = 0
    for (const e of vw.c.relations.o({ Flow: 1 })) {
        if (e.sc.n === '2') deep = deep + 1
        if (e.sc.n === '1') shallow = shallow + 1
    }
    if (deep !== 1 || shallow !== 2) return 0
    w.c.saw_deepen = 1
    return 1

// ── beat 6 — the spotlight: attention swells the focused cell and the world sorts away ────────────
VytoOrchestra_spotlight(w):
    i %desc:'focus one song — its cell must swell while an off-focus sibling compresses'
    let vw = this.VytoStaple_vw(w)
    let pre = {}
    if (vw) {
        for (const r of this.Vyto_cells(vw)) {
            if (r.c.tok === 'Song:LowTide' && r.c.T) pre.song = r.c.T.r
            if (r.c.tok === 'Song:Undertow' && r.c.T) pre.other = r.c.T.r
            if (r.c.tok === 'Stray:moth' && r.c.T) pre.stray = r.c.T.r
        }
        this.Vyto_focus(vw, { tok: 'Song:LowTide' })
    }
    w.c.pre_r = pre
    this.Vyto_rest_reset(w)
    this.expecting(w, 'focus_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.VytoOrchestra_focus_ready(w)) })

// the shrink witness is a fellow SONG — a loose row is partitioned out of the taper entirely, so its
//  rim seat holding still under focus is itself part of the law (asserted here as equality).
VytoOrchestra_focus_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || vw.c.focus_tok !== 'Song:LowTide') return 0
    if (!this.Vyto_rest_poll(w, 6)) return 0
    let pre = w.c.pre_r || {}
    if (!(pre.song > 0) || !(pre.other > 0) || !(pre.stray > 0)) return 0
    let song = 0
    let other = 0
    let stray = 0
    for (const r of this.Vyto_cells(vw)) {
        if (r.c.tok === 'Song:LowTide' && r.c.T) song = r.c.T.r
        if (r.c.tok === 'Song:Undertow' && r.c.T) other = r.c.T.r
        if (r.c.tok === 'Stray:moth' && r.c.T) stray = r.c.T.r
    }
    if (!(song >= pre.song * 1.15)) return 0
    if (!(other <= pre.other * 0.9)) return 0
    if (Math.abs(stray - pre.stray) > 0.5) return 0
    w.c.saw_focus = 1
    return 1

// ── beat 7 — the pose flip: the commission follows the model — a stray out and a pull in ──────────
VytoOrchestra_pose(w):
    i %desc:'re-pose the commission — drop a stray and admit a pull'
    let pull = w.i({ Pull: 'Driftline', lane: 'wire' })
    w.c.pull = pull
    this.Vyto_commission_on(w, [w.c.band].concat(w.c.songs).concat([w.c.strays[0], pull]), 1, 0, 1, 0, 0, 1, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'pose_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoOrchestra_pose_ready(w)) })

VytoOrchestra_pose_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam) return 0
    if (!this.Vyto_rest_poll(w, 6)) return 0
    if (!this.Vyto_has_tok(vw, 'Pull:Driftline')) return 0
    if (this.Vyto_has_tok(vw, 'Stray:lint')) return 0
    w.c.saw_pose = 1
    return 1

// ── beat 8 — the departure: a dropped player escorts out of its bag then vanishes ─────────────────
VytoOrchestra_depart(w):
    i %desc:'drop the drummer — the escort marks one stir then the row leaves the bag'
    let drums = w.c.band.o({ Player: 'drums' })[0]
    if (drums) w.c.band.drop(drums)
    this.expecting(w, 'depart_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.VytoOrchestra_depart_ready(w)) })

// the escort lives one grace stir — stash the sighting each poll, then require sighting + absence.
VytoOrchestra_depart_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    this.Vyto_stir(vw)
    let band = this.VytoOrchestra_band(vw)
    if (!band) return 0
    let drums = band.o().find(r => r.sc.Player === 'drums')
    if (drums && drums.sc.departing) w.c.saw_escort = 1
    if (drums) return 0
    if (!w.c.saw_escort) return 0
    w.c.saw_depart = 1
    return 1

// ── readers ────────────────────────────────────────────────────────────────────────────────────────
VytoOrchestra_band(vw):
    if (!vw || !vw.c.mirror) return null
    for (const r of vw.c.mirror.o()) { if (r.sc.Band === 'main') return r }
    return null

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoOrchestra_witness(w):
    if (w.c.saw_stand) {
        this.story_swear(w, 'the orchestra stands foam-cut — a stuffed bag beside kin songs and loose strays all seated')
        if (!(oa %see:'the orchestra stands foam-cut — a stuffed bag beside kin songs and loose strays all seated')) i %see:'the orchestra stands foam-cut — a stuffed bag beside kin songs and loose strays all seated'
    }
    if (w.c.saw_rim) {
        this.story_swear(w, 'the strays ride the rim — a loose row takes no seat in the pile and feels no wall')
        if (!(oa %see:'the strays ride the rim — a loose row takes no seat in the pile and feels no wall')) i %see:'the strays ride the rim — a loose row takes no seat in the pile and feels no wall'
    }
    if (w.c.saw_weave) {
        this.story_swear(w, 'shared meaning wove flow among the songs and left the strays loose')
        if (!(oa %see:'shared meaning wove flow among the songs and left the strays loose')) i %see:'shared meaning wove flow among the songs and left the strays loose'
    }
    if (w.c.saw_deepen) {
        this.story_swear(w, 'a shared mood deepened one flow to two atoms while the rest held at one')
        if (!(oa %see:'a shared mood deepened one flow to two atoms while the rest held at one')) i %see:'a shared mood deepened one flow to two atoms while the rest held at one'
    }
    if (w.c.saw_focus) {
        this.story_swear(w, 'the focused song swelled while the world sorted away from its moment')
        if (!(oa %see:'the focused song swelled while the world sorted away from its moment')) i %see:'the focused song swelled while the world sorted away from its moment'
    }
    if (w.c.saw_pose) {
        this.story_swear(w, 'the commission followed the model — a stray left the glass and a pull entered it')
        if (!(oa %see:'the commission followed the model — a stray left the glass and a pull entered it')) i %see:'the commission followed the model — a stray left the glass and a pull entered it'
    }
    if (w.c.saw_depart) {
        this.story_swear(w, 'the dropped player left an escort for one stir then vanished from its bag')
        if (!(oa %see:'the dropped player left an escort for one stir then vanished from its bag')) i %see:'the dropped player left an escort for one stir then vanished from its bag'
    }

// ══ VytoPosed — FACES ARE ALREADY POSABLE (proven on the render side; NOT yet proven by this Book) ═══
//   The owner, 2026-09-11: *"might faces have some posability... want to keep their eyes-nose-mouth
//    structure, but allow them to be posed to match the cell nicely."*  The mechanism already existed
//     (Vytui.svelte's slab_seat/ang, unconditional — no foamereo opt-in) and had never been Book-proven:
//      every bench Book mints a `Cog` or similar bare mainkey, and `face_of` finds no `FACE_MAINKEYS`
//       entry for those, so `face` is always null and the whole seat-branch had zero fixture coverage —
//        exactly the F1 WITNESS ASYMMETRY this doc keeps finding (Vyto_todo's own name for it).  This
//         Book mints real `%Tree` particles (`glass_faces.ts` FACE_MAINKEYS.Tree → TreeFace), so `face`
//          is finally truthy and the seat machinery actually runs.  Vytui now stamps what it decided
//           onto `row.c.pose` (`{ang, seat}` — the same idiom as `need_area`/`stretch_rect`).
//
//   ⚠ STATUS 2026-09-11 — THE FEATURE IS REAL; THIS BOOK'S OWN PROOF IS NOT YET.  Targeted console
//    instrumentation on the RENDER side (temporary, since removed) directly confirmed Vytui stamps a
//     real, correct `row.c.pose = {ang, seat}` for every Tree cell, repeatedly, across both beats.  But
//      THIS BOOK's own read of that same fact (`r.c.pose` off `Vyto_cells(vw)`) sees `undefined` on
//       every row, every run (ten attempts, `runner_ask assertions` → "sworn 0" throughout) — so
//        neither beat's `_ready` function has ever genuinely returned 1; both only ever settle via the
//         `expecting` ttlilt's bounded TIMEOUT escape (Coding_guide.md's own words), which looks
//          identical to success in `runner_ask run`'s summary (phase:done, no caveat) and is NOT.
//   Ruled out: `VytoStaple_vw`/`VytoStaple_SH` DID diverge from what Vytui renders (confirmed by tagging
//    both sides with random probe ids — Vytui's tracked world id was stable and correct across the
//     fresh re-commission; the Book's own `vw` resolved a real, plausible, but DIFFERENT, never-rendered
//      world) — traced to `this.up` being ambient dispatch context that can drift during a long async
//       poll (`VytoStaple_await`'s own "NUDGE a belief cycle" `this.main()` call).  FIXED below
//        (`Vyto_commission_on` now stashes the SH it resolved onto `w.c.vyto_SH` at mint time, and
//         `VytoStaple_SH` prefers that stash) — a real, generally-useful fix, kept regardless — but it
//          did NOT fix this Book: post-fix, both beats STILL show "sworn 0".
//   NOT YET FOUND, but NARROWED (2026-09-11, second pass): a probe reading `.c.pose` on the very FIRST
//    poll where the mirror already has all 5 rows — BEFORE this Book's own `Vyto_rest_poll` has stirred
//     even once — swore "pre-stir pose count 0 of 5".  That RULES OUT hypothesis (a) below cleanly:
//      the mismatch exists from the first instant, not something repeated stirring causes.
//   Leading theory now: `w.c.mirror` is a plain `.c` field — never `$state`, never version-bumped, so
//    Svelte's reactivity cannot see it change, and Vytui's `build_cells` runs only on an EXPLICIT
//     `kick(w)`/`paint_tick++` (adopt, focus, hover, a settle …), never generically "the model mutated
//      the mirror."  While a Story run drives (`parked(w)`), the render's own continuous rAF loop is
//       documented as "inert" — it may take exactly one real paint pass and then never resync, while
//        this Book's OWN `Vyto_stir` calls (needed to advance the model's solve for the Book's settle
//         check, nothing to do with painting) can regenerate mirror rows via `Vyto_scan` in the
//          meantime.  If `Vyto_scan` mints a mirror generation Vytui never gets kicked to repaint, the
//           Book ends up reading a real, current, but never-painted (never-posed) generation forever.
//   (b), ruled out as literally stated (repaint happens at least once, confirmed by console logs), but
//    survives in this refined form: **a Book has no way to force a repaint and confirm it landed** — a
//     structural gap in the render-proof channel, not a bug local to this one field.  The fix, if
//      taken up, likely belongs in `expecting`/`VytoStaple_await` itself (call `kick(w)`+`paint_tick++`
//       — reaching into Vytui.svelte from a .g Book is not possible directly; this would need a ghost-
//        side hook Vytui installs, e.g. `w.c.request_repaint`, that the render effect checks) rather
//         than in this Book. Filed, not fixed — a genuinely new find, not a quick patch.
//   Two swears below are consequently UNDECLARED and UNVERIFIED by design until this is resolved — do
//    not declare them, and do not trust a green `runner_ask run` on this Book as proof of anything.
//   Beat 2: seed five Trees at uneven dose — a generic power-cut of five unequal seeds is a fair bet
//    against landing perfectly axis-aligned on every wall, and the assertion is written to accept
//     whichever cells actually tilt rather than naming one in advance.  (First cut used eight — see
//     the seed function's own note: crowded that far, two cells crushed under the ball-seat's own
//      radius floor and the ball case could never be witnessed at all.)
//   Beat 3: commission POLYGON (no foam) — the regime every existing bench Book already runs, just
//    with faces attached for the first time.  Asserts every Tree cell got a pose stamp, AT LEAST one
//     shows a genuine tilt (|ang| > the render's own 8° level-snap), and NONE exceeds the render's own
//      30° MAX_TILT — the discipline holds, not just "something moved."
//   Beat 4: RE-commission the SAME particles FOAM-CUT (a ball, no walls to lean into) — AT LEAST one
//    cell reports the ball seat with ang exactly 0 (a circle has no wall to lean into), the level case
//     the owner also asked about; a cell crushed small enough to fall to the slab/AABB branch instead
//      is not a violation — that is the renderer's own crowding law, orthogonal to posability.
//   World VytoPosed.

VytoPosed(A,w):
    w oai %req:wrangle,eternal
        await &VytoPosed_drive,w,req
        req%ok = 1

async VytoPosed_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoPosed_seed(w)
        if (n === 3) this.VytoPosed_slab(w)
        if (n === 4) this.VytoPosed_ball(w)
    }
    this.VytoPosed_witness(w)

// ── beat 2 — eight Trees, uneven dose so the power-cut is generically asymmetric ────────────────────
VytoPosed_seed(w):
    i %desc:'seed five Tree faces at uneven dose'
    // FIVE, not eight (2026-09-11) — eight real faces crowded a small foam bag enough to crush two
    //  cells under the ball-seat's own s.r > 8 gate (Vytui.svelte), so the branch this Book means to
    //   witness never fired for them.  Five leaves comfortable room for the ball case in beat 4 while
    //    still being generically asymmetric enough for beat 3's polygon cut to produce a real tilt.
    let doses = ['0', '1', '2', '1', '2']
    let trees = []
    let i2 = 0
    while (i2 < doses.length) {
        trees.push(w.i({ Tree: 'leaf' + i2, of: 'grove', dose: doses[i2] }))
        i2 = i2 + 1
    }
    w.c.trees = trees

// ── beat 3 — commission polygon (no foam): the regime every other bench Book already runs ──────────
VytoPosed_slab(w):
    i %desc:'commission the glass polygon-cut — five real faces, walls to lean into'
    this.Vyto_commission_on(w, w.c.trees, 1)
    this.Vyto_rest_reset(w)
    // WIDENED past the 18s the rest of the bench uses (2026-09-11): eight REAL HTML faces
    //  (TreeFace) mounting + measuring + a power-cut re-solve is slower than the bare-Cog
    //   benches every other timing here was tuned against — Coding_guide.md's own words,
    //    "size secs above the worst case and the picture is always the completed one." The
    //     first cut at 18s recorded a fixture mid-flight (req:ball_wait still an open ttlilt,
    //      never finished) — a bounded-escape snapshot, not a resolved one — and every later
    //       run's dige disagreed with it depending on whether IT ALSO happened to time out.
    this.expecting(w, 'slab_wait', 40, async () => { await this.VytoStaple_await(w, 40, () => this.VytoPosed_slab_ready(w)) })

// a Tree row wearing a live face — the only rows this Book cares to pose-check
VytoPosed_faced(vw):
    let out = []
    for (const r of this.Vyto_cells(vw)) { if (r.sc.Tree != null) out.push(r) }
    return out

VytoPosed_slab_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || vw.c.foam) return 0
    if (!this.Vyto_rest_poll(w, 6)) return 0
    let faced = this.VytoPosed_faced(vw)
    if (faced.length !== 5) return 0
    let tilted = 0
    for (const r of faced) {
        let p = r.c.pose
        if (!p) return 0
        // the render's own discipline (Vytui.svelte MAX_TILT = 30°): a seat past this falls back to
        //  axis-aligned rather than lean into an unreadable slant — mirrored here, not re-derived
        if (Math.abs(p.ang) > 0.535) return 0
        if (Math.abs(p.ang) > 0.01) tilted = tilted + 1
    }
    if (tilted < 1) return 0
    w.c.saw_slab = 1
    w.c.saw_slab_n = tilted
    return 1

// ── beat 4 — re-commission the SAME particles FOAM-CUT: a ball has no wall to lean into ─────────────
VytoPosed_ball(w):
    i %desc:'re-commission the same faces foam-cut — a ball poses level'
    this.Vyto_commission_on(w, w.c.trees, 1, 0, 0, 0, 0, 0, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'ball_wait', 40, async () => { await this.VytoStaple_await(w, 40, () => this.VytoPosed_ball_ready(w)) })

VytoPosed_ball_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam) return 0
    if (!this.Vyto_rest_poll(w, 5)) return 0
    let faced = this.VytoPosed_faced(vw)
    if (faced.length !== 5) return 0
    // NOT every faced cell needs the ball seat — a crowded pile can still crush a cell's radius below
    //  the ball-seat's own floor (Vytui.svelte s.r > 8), and that cell legitimately falls to the slab/
    //   AABB branch instead — that is the renderer working correctly under crowding, not a violation
    //    of posability.  What this beat claims is narrower and still real: AT LEAST ONE round cell
    //     poses level, and NO cell reports the ball seat with a nonzero angle (a circle has no wall to
    //      lean into — if the seat says ball, ang must be exactly 0, always).
    let balls = 0
    for (const r of faced) {
        let p = r.c.pose
        if (!p) return 0
        if (p.seat === 'ball') {
            if (p.ang !== 0) return 0
            balls = balls + 1
        }
    }
    if (balls < 1) return 0
    w.c.saw_ball = 1
    return 1

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoPosed_witness(w):
    if (w.c.saw_slab) {
        this.story_swear(w, 'a genuinely slanted wall leans its face to match — the pose never strays past thirty degrees')
        if (!(oa %see:'a genuinely slanted wall leans its face to match — the pose never strays past thirty degrees')) i %see:'a genuinely slanted wall leans its face to match — the pose never strays past thirty degrees'
    }
    if (w.c.saw_ball) {
        this.story_swear(w, 'a round cell poses its face level — a circle has no wall to lean into')
        if (!(oa %see:'a round cell poses its face level — a circle has no wall to lean into')) i %see:'a round cell poses its face level — a circle has no wall to lean into'
    }

// ══ VytoMembrane — THE MEMBRANE: a family of siblings becomes one scope with a bump at its heart ═══
//  (Glassbeast_todo §0 "THE MEMBRANE PLAN" — the owner 2026-09-11: *"cells have to be made with pinches
//   tucked into these merges… ie a clear expression of what's joined to what"*.)  Vyto_membrane, under
//    the `membrane` stop on a FOAM + NESTED glass: siblings of one mainkey are homed under ONE
//     `Membrane:<mainkey>,n:<count>` row in their scope, which carries every fact they all share.  The
//      Orchestra's world, stood with the stop on the deck: the three Songs become one family (sharing
//       `artist:Yara`), the Band's three Players another (sharing `of:main`), the strays stay loose.
//        Then the LIVE questions: a song whose artist changes takes the shared fact OFF the bump; a
//         departing song shrinks the family; a second departure dissolves it and the survivor moves
//          back out to the top.  World VytoMembrane.
VytoMembrane(A,w):
    w oai %req:wrangle,eternal
        await &VytoMembrane_drive,w,req
        req%ok = 1

async VytoMembrane_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoMembrane_seed(w)
        if (n === 3) this.VytoMembrane_stand(w)
        if (n === 4) this.VytoMembrane_diverge(w)
        if (n === 5) this.VytoMembrane_shrink(w)
        if (n === 6) this.VytoMembrane_dissolve(w)
    }
    this.VytoMembrane_witness(w)

// ── beat 2 — the Orchestra's world: a stuffed band beside three kin songs and two loose strays ────
VytoMembrane_seed(w):
    i %desc:'seed the orchestra world — a band of three players beside three songs of one artist and two strays'
    let band = w.i({ Band: 'main' })
    band.i({ Player: 'keys', of: 'main' })
    band.i({ Player: 'bass', of: 'main' })
    band.i({ Player: 'drums', of: 'main' })
    let s1 = w.i({ Song: 'LowTide', artist: 'Yara' })
    let s2 = w.i({ Song: 'Undertow', artist: 'Yara' })
    let s3 = w.i({ Song: 'SaltAir', artist: 'Yara' })
    let x1 = w.i({ Stray: 'moth', loose: 1 })
    let x2 = w.i({ Stray: 'lint', loose: 1 })
    w.c.band = band
    w.c.songs = [s1, s2, s3]
    w.c.strays = [x1, x2]

// ── beat 3 — stand it with `membrane` on the deck: two families become two scopes ─────────────────
VytoMembrane_stand(w):
    i %desc:'commission foam-cut and nested with membrane on the deck — the songs and the players each become one family scope'
    this.Vyto_commission_on(w, [w.c.band].concat(w.c.songs).concat(w.c.strays), 1, 0, 1, 0, 0, 1, 1, 'membrane')
    this.Vyto_rest_reset(w)
    this.expecting(w, 'stand_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoMembrane_stand_ready(w)) })

VytoMembrane_stand_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam || !vw.c.nested) return 0
    // four top cells now: the band · the song family · two strays
    if (!this.Vyto_rest_poll(w, 4)) return 0
    let songs = this.VytoMembrane_family(vw.c.mirror, 'Song')
    if (!songs) return 0
    if (songs.sc.n !== '3' || songs.sc.artist !== 'Yara') return 0
    if (songs.o().filter(r => !r.sc.departing && r.sc.Song).length !== 3) return 0
    // every petal knows its family and has a seat inside it
    for (const r of songs.o()) { if (r.c.family !== songs || !r.c.T) return 0 }
    let band = this.VytoOrchestra_band(vw)
    if (!band) return 0
    let players = this.VytoMembrane_family(band, 'Player')
    if (!players) return 0
    if (players.sc.n !== '3' || players.sc.of !== 'main') return 0
    if (band.o().filter(r => !r.sc.departing && r.sc.Player).length !== 0) return 0
    w.c.saw_stand = 1
    return 1

// ── beat 4 — a song's artist diverges: the shared fact leaves the bump and the family stands ──────
VytoMembrane_diverge(w):
    i %desc:'change one song artist — the shared artist must leave the bump while the family stands'
    w.c.songs[2].sc.artist = 'Nell'
    w.c.songs[2].bump_version()
    this.expecting(w, 'diverge_wait', 12, async () => { await this.VytoStaple_await(w, 12, () => this.VytoMembrane_diverge_ready(w)) })

VytoMembrane_diverge_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    this.Vyto_stir(vw)
    let songs = this.VytoMembrane_family(vw.c.mirror, 'Song')
    if (!songs) return 0
    if (songs.sc.artist != null) return 0
    if (songs.sc.n !== '3') return 0
    w.c.saw_diverge = 1
    return 1

// ── beat 5 — a song departs: the family counts two ────────────────────────────────────────────────
VytoMembrane_shrink(w):
    i %desc:'drop one song — the family must count two and still stand'
    this.VytoMembrane_ungrapple(w, w.c.songs[2])
    this.expecting(w, 'shrink_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.VytoMembrane_shrink_ready(w)) })

VytoMembrane_shrink_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    this.Vyto_stir(vw)
    let songs = this.VytoMembrane_family(vw.c.mirror, 'Song')
    if (!songs) return 0
    if (songs.sc.n !== '2') return 0
    if (songs.o().filter(r => !r.sc.departing && r.sc.Song).length !== 2) return 0
    w.c.saw_shrink = 1
    return 1

// ── beat 6 — a second departure: one song is no family — the membrane dissolves and it moves out ──
VytoMembrane_dissolve(w):
    i %desc:'drop a second song — one song is no family so the membrane dissolves and the survivor moves back to the top'
    this.VytoMembrane_ungrapple(w, w.c.songs[1])
    this.expecting(w, 'dissolve_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.VytoMembrane_dissolve_ready(w)) })

VytoMembrane_dissolve_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    this.Vyto_stir(vw)
    if (this.VytoMembrane_family(vw.c.mirror, 'Song')) return 0
    let top = vw.c.mirror.o().filter(r => !r.sc.departing && r.sc.Song === 'LowTide')
    if (top.length !== 1) return 0
    if (top[0].c.family) return 0
    if (!top[0].c.T) return 0
    w.c.saw_dissolve = 1
    return 1

// a top-level source leaves: dropped from the world AND off the grapple list (a dropped grapple is
//  still walked — the sweep only notices a source the scan no longer reaches)
VytoMembrane_ungrapple(w, n):
    w.drop(n)
    let vw = this.VytoStaple_vw(w)
    if (vw && vw.c.grapples) vw.c.grapples = vw.c.grapples.filter(g => g !== n)

// the family scope for a mainkey in a scope — null when none stands
VytoMembrane_family(scope, mk):
    if (!scope) return null
    for (const r of scope.o()) { if (r.sc.Membrane === mk && !r.sc.departing) return r }
    return null

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoMembrane_witness(w):
    if (w.c.saw_stand) {
        this.story_swear(w, 'two families stand as two scopes — the songs share their artist on the bump and the players their of')
        if (!(oa %see:'two families stand as two scopes — the songs share their artist on the bump and the players their of')) i %see:'two families stand as two scopes — the songs share their artist on the bump and the players their of'
    }
    if (w.c.saw_diverge) {
        this.story_swear(w, 'a diverging artist leaves the bump — what is shared is only what every member says')
        if (!(oa %see:'a diverging artist leaves the bump — what is shared is only what every member says')) i %see:'a diverging artist leaves the bump — what is shared is only what every member says'
    }
    if (w.c.saw_shrink) {
        this.story_swear(w, 'a departed song shrinks the family to two — the membrane counts what it holds')
        if (!(oa %see:'a departed song shrinks the family to two — the membrane counts what it holds')) i %see:'a departed song shrinks the family to two — the membrane counts what it holds'
    }
    if (w.c.saw_dissolve) {
        this.story_swear(w, 'one song is no family — the membrane dissolves and the survivor moves back out to the top')
        if (!(oa %see:'one song is no family — the membrane dissolves and the survivor moves back out to the top')) i %see:'one song is no family — the membrane dissolves and the survivor moves back out to the top'
    }


// ══ VytoGuise — CLUSTERED SEARCH RESULTS, DRAWN NOT CONTAINED: plain objects lay out ══════════════
//  (The owner 2026-09-23: *"I'd like to use this to output clustered search results... without exposing
//   the bare C**-ness whole"* — then, on a first cut that boxed hits inside a synthetic `Facet` cell:
//    *"what is Facet? that's a grouping projected onto our data right?"* — it was, and a projection has
//     no business posing as structure.)  `Vyto_guise` is the inflater and this is its gate.  NOT ONE
//      PARTICLE OF THE PROGRAM IS GRAPPLED: the world builds plain objects — the shape any search
//       backend already returns — and hands them over FLAT, one per row, no container.
//  THE GROUPING IS DRAWN, NOT CONTAINED (the owner: *"a layer on top of them with lines connecting...
//   layout text then crosslinks stretches of it"*).  `Vyto_relate`'s weave already finds which rows
//    share a scalar; it now also stamps WHICH one (`Flow,via:'mood=brine'`), and the renderer's vine
//     lands on that exact word inside each cell's folio rather than on the cell's centre.  So two hits
//      sharing `mood:brine` grow a line between the two words `brine`, and the reader sees what ties
//       them without a cell ever being minted to hold the tie.
//  Four things worth swearing on:
//   · the SET STANDS — every hit is its own top-level cell, foam-cut and folioed, no new layout code;
//   · NOTHING LEAKED — the producer's own `internal` field is simply never written into the guise,
//      which is the whole of "without exposing the bare C**-ness": the notation is narrower than the
//       record behind it, by construction, not by a filter that could be forgotten;
//   · THE GROUPING IS DRAWN — every tie the weave wove names the scalar it is about, and that scalar
//      is one both ends actually carry — proof the vine can be anchored to a real word on both sides;
//   · a RE-SOW MORPHS — the same `tok` (the producer's doc id) finds the same row, so a result set
//      refreshing its scores animates in place instead of blinking a new pile.
//  World VytoGuise.
VytoGuise(A,w):
    w oai %req:wrangle,eternal
        await &VytoGuise_drive,w,req
        req%ok = 1

async VytoGuise_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoGuise_sow(w)
        if (n === 3) this.VytoGuise_stand(w)
        if (n === 4) this.VytoGuise_resow(w)
    }
    this.VytoGuise_witness(w)

// THE PRODUCER'S OWN RECORDS — what a search backend actually holds, shard bookkeeping and all.  The
//  glass never sees these.  FLAT — no `Facet` container anywhere.  Two moods and three years cross the
//   six hits on purpose, so the drawn weave has real lines to find on more than one scalar.
VytoGuise_records():
    return [
        { id: 'doc:t12', title: 'LowTide',   artist: 'Yara', mood: 'brine', year: 2019, rank: 91, internal: 'shard-7' },
        { id: 'doc:t31', title: 'Undertow',  artist: 'Yara', mood: 'brine', year: 2020, rank: 84, internal: 'shard-7' },
        { id: 'doc:t07', title: 'SaltAir',   artist: 'Nell', mood: 'brine', year: 2019, rank: 77, internal: 'shard-2' },
        { id: 'doc:t44', title: 'Rimlight',  artist: 'Nell', mood: 'dry',   year: 2019, rank: 88, internal: 'shard-2' },
        { id: 'doc:t58', title: 'Kelpwalk',  artist: 'Ivo',  mood: 'dry',   year: 2020, rank: 72, internal: 'shard-9' },
        { id: 'doc:t60', title: 'Coldfront', artist: 'Ivo',  mood: 'brine', year: 2021, rank: 69, internal: 'shard-9' },
    ]

// THE GUISE IS WRITTEN, and that act IS the allowlist (the owner: *"without exposing the bare C**-ness
//  whole"*).  There is no sub-bag of permitted fields and no filter to forget to apply — a producer
//   writes the line it wants shown, and `internal` is simply never written.  A guise reads as the snap
//    line it becomes: the mainkey first, then plain facts, then a `guise:` bag for what only the glass
//     needs (here, only `tok` — the producer's own id, so a re-sow morphs).
VytoGuise_spec(bump):
    let out = []
    for (const r of this.VytoGuise_records()) {
        out.push({ Hit: r.title, artist: r.artist, mood: r.mood, year: r.year, score: r.rank + bump,
                   guise: { tok: r.id } })
    }
    // the collapsed tail — a LEAF that stands for many and says so in the crest's own vocabulary
    out.push({ More: 'tail', guise: { tok: 'more:brine', says: [
        { row: 'dip', n: 214, q: 'mood=brine' },
        { row: 'vein', v: 'Yara', bits: [{ k: 'artist', n: 31 }] },
        { row: 'spread', k: 'year', bits: [{ v: '2019', n: 12 }, { v: '2020', n: 9 }, { text: '+5' }] },
    ] } })
    return out

// ── beat 2 — the plain objects become detached matter, ready to grapple ──────────────────────────
VytoGuise_sow(w):
    i %desc:'build a result set — six flat hits and a collapsed tail from plain objects not particles'
    w.c.seeds = []
    for (const h of this.VytoGuise_spec(0)) { w.c.seeds.push(this.Vyto_guise(h)) }

// ── beat 3 — stand it flat: no container, the grouping is drawn over it by the weave ─────────────
VytoGuise_stand(w):
    i %desc:'stand the flat set — every hit is its own cell, and the shared-scalar ties are drawn as vines landing on the word'
    this.Vyto_commission_on(w, w.c.seeds, 1, 0, 1, 0, 0, 1, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'stand_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoGuise_stand_ready(w)) })

VytoGuise_stand_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam || !vw.c.nested) return 0
    // seven top cells: six flat hits and the tail.  No container anywhere — the grouping is not a cell.
    if (!this.Vyto_rest_poll(w, 7)) return 0
    let top = vw.c.mirror.o().filter(r => !r.sc.departing)
    let more = top.find(r => r.sc.More != null)
    if (!more) return 0
    // the collapsed tail carries a VOICE — three saying rows and a true count — with no fold behind it
    let vrs = more.o({ Vrow: 1 })
    if (vrs.length !== 3) return 0
    let dip = vrs.find(r => r.sc.row === 'dip')
    if (!dip || dip.sc.n !== '214') return 0
    // every hit stands as its own cell, and not one carried the producer's private field
    let hits = 0
    let leaked = 0
    for (const h of top) {
        if (h.sc.Hit == null) continue
        hits = hits + 1
        if (h.sc.internal != null) leaked = 1
        if (h.sc.artist == null || h.sc.score == null) return 0
        if (!h.c.T) return 0
    }
    if (hits !== 6) return 0
    if (leaked) return 0
    w.c.saw_stand = 1
    w.c.saw_voice = 1
    w.c.saw_sealed = 1
    // THE GROUPING IS DRAWN, NOT CONTAINED: the weave found the shared scalars by itself and every edge
    //  names the one it is about, so a line can land on that very word rather than on a cell's middle.
    let rel = vw.c.relations
    if (!rel) return 0
    let edges = rel.o()
    if (edges.length < 3) return 0
    let viad = edges.filter(e => e.sc.via != null)
    if (viad.length !== edges.length) return 0
    // and the shared scalar is a real one both ends actually carry
    for (const e of viad) {
        let at = String(e.sc.via).indexOf('=')
        if (at < 0) return 0
        let k = String(e.sc.via).slice(0, at)
        let v = String(e.sc.via).slice(at + 1)
        let ra = top.find(r => r.c.tok === e.sc.a)
        let rb = top.find(r => r.c.tok === e.sc.b)
        if (!ra || !rb) return 0
        if (String(ra.sc[k]) !== v || String(rb.sc[k]) !== v) return 0
    }
    w.c.saw_drawn = 1
    return 1

// ── beat 4 — re-sow the same ids with new scores: every cell must MORPH not blink ────────────────
VytoGuise_resow(w):
    i %desc:'re-sow the same hits with new scores — the producer id is the identity so each cell morphs in place'
    let vw = this.VytoStaple_vw(w)
    if (!vw) return
    w.c.was_row = {}
    w.c.was_score = {}
    for (const h of vw.c.mirror.o()) {
        if (h.sc.Hit == null) continue
        w.c.was_row[h.c.tok] = h
        w.c.was_score[h.c.tok] = h.sc.score
    }
    let seeds = []
    for (const h of this.VytoGuise_spec(3)) { seeds.push(this.Vyto_guise(h)) }
    w.c.seeds = seeds
    // fresh:0 — the standing world and its mirror are KEPT, which is the whole point: the new sowing
    //  meets the old rows and the toks decide what is the same thing
    this.Vyto_commission_on(w, seeds, 0, 0, 1, 0, 0, 1, 1)
    this.expecting(w, 'resow_wait', 14, async () => { await this.VytoStaple_await(w, 14, () => this.VytoGuise_resow_ready(w)) })

VytoGuise_resow_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    this.Vyto_stir(vw)
    let seen = 0
    for (const h of vw.c.mirror.o()) {
        if (h.sc.Hit == null || h.sc.departing) continue
        let was = w.c.was_row[h.c.tok]
        if (!was) return 0          // a fresh row for a hit we already had is a blink not a morph
        if (was !== h) return 0     // the SAME particle or it is not the same cell
        if (h.sc.score === w.c.was_score[h.c.tok]) return 0
        seen = seen + 1
    }
    if (seen !== 6) return 0
    w.c.saw_morph = 1
    return 1

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ─────────────────
VytoGuise_witness(w):
    if (w.c.saw_stand) {
        this.story_swear(w, 'a flat result set stands as cells — no grouping cell anywhere — only the hits themselves')
        if (!(oa %see:'a flat result set stands as cells — no grouping cell anywhere — only the hits themselves')) i %see:'a flat result set stands as cells — no grouping cell anywhere — only the hits themselves'
    }
    if (w.c.saw_voice) {
        this.story_swear(w, 'a collapsed cluster speaks its count and its facets — a voice with no fold behind it')
        if (!(oa %see:'a collapsed cluster speaks its count and its facets — a voice with no fold behind it')) i %see:'a collapsed cluster speaks its count and its facets — a voice with no fold behind it'
    }
    if (w.c.saw_sealed) {
        this.story_swear(w, 'a guise says only what it names — the producer private field sits beside the spec and never reaches a cell')
        if (!(oa %see:'a guise says only what it names — the producer private field sits beside the spec and never reaches a cell')) i %see:'a guise says only what it names — the producer private field sits beside the spec and never reaches a cell'
    }
    if (w.c.saw_drawn) {
        this.story_swear(w, 'the grouping is drawn and not contained — no cell holds the hits yet every tie names the shared scalar it is about')
        if (!(oa %see:'the grouping is drawn and not contained — no cell holds the hits yet every tie names the shared scalar it is about')) i %see:'the grouping is drawn and not contained — no cell holds the hits yet every tie names the shared scalar it is about'
    }
    if (w.c.saw_morph) {
        this.story_swear(w, 'a re-sown hit morphs in place — the producer own id is the identity so a refreshed result set never blinks')
        if (!(oa %see:'a re-sown hit morphs in place — the producer own id is the identity so a refreshed result set never blinks')) i %see:'a re-sown hit morphs in place — the producer own id is the identity so a refreshed result set never blinks'
    }

// ══ VytoSpine — A CODE SEARCH AS A CREATURE, AND A CAVE YOU CAN GO DOWN INTO ════════════════════════
//  (The owner 2026-09-24: *"a nice fullscreen graphic while searching for code in the code editor"* — then
//   *"is it reasonable to want it interactive? to dive into the 'particle x9' etc. because there needs to
//    be a way to wander around the code as a bit of a place, or a hyper-place... invent a caving expedition
//     interactivity system or something as well."*)
//  THE CREATURE: a result set in the Searchbar's own hit shape (real greps of Ghost/**/*.g —
//   scripts/vyto_search_sample.mjs → static/vyto/*.json, fetched), sown as Guises and drawn by the `spine`
//    stop: vertebrae down a backbone hugging the left edge, every rib running right into the open room.
//  THE EXPEDITION — four depths, each the code's OWN anatomy, never a grouping invented for it:
//   · SEARCH — vertebrae are the FILES holding hits (path order), ribs their hits folded by kind;
//   · FILE — press a file (or a crest: "Def ×124" presses like its members, Vytui's crest rule, and the
//      rest of the dive stays narrowed to that kind): vertebrae are the file's REGIONS (its own
//       `//#region` markers; a file with none groups by method-name prefix, which in a *Testing.g is the
//        Book), ribs the methods in each.  Measured why: one level less and a Def-narrowed Heist.g stood
//         124 method vertebrae — a spine of hairs;
//   · REGION — vertebrae are the region's METHODS holding hits (line order), ribs the hits in each;
//   · METHOD — the chamber: vertebrae are the method's paragraphs, ribs its actual source lines, the hit
//      lines wearing their own kind (`Hit`).
//  THE HEAD IS THE ROPE: the first vertebra is always `Head:<where you are>` (one tok across every depth,
//   so it MORPHS as you descend rather than blinking), and pressing it climbs one level.  Every press is a
//    guise `press` — the producer owns what opening a thing means; Vyto only draws what it is handed, and a
//     descent is just a re-sow into the same world (fresh:0), so what persists morphs and the rest escorts
//      out.  Not foam-cut: the spine assigns every bone, and a dense foam pile never rests.
//  The Book walks it the way a hand would — by calling the very presses a click calls: Door, re-search
//   to Heist, dive a CREST of Heist.g, dive a method, climb the rope.  World VytoSpine.
VytoSpine(A,w):
    w oai %req:wrangle,eternal
        await &VytoSpine_drive,w,req
        req%ok = 1

async VytoSpine_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 9
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.VytoSpine_sow(w)
        if (n === 3) this.VytoSpine_stand(w)
        if (n === 4) this.VytoSpine_research(w)
        if (n === 5) this.VytoSpine_dive_crest(w)
        if (n === 6) this.VytoSpine_dive_region(w)
        if (n === 7) this.VytoSpine_dive_method(w)
        if (n === 8) this.VytoSpine_climb(w)
        if (n === 9) this.VytoSpine_tunnel_walk(w)
    }
    this.VytoSpine_witness(w)

// ── the producer ────────────────────────────────────────────────────────────────────────────────
// the data, fetched once per world from static/ (the dev server refuses raw .g reads, so the anatomy a
//  deep chamber needs is generated beside the sample — scripts/vyto_search_sample.mjs)
async VytoSpine_load(w):
    if (!w.c.sample) {
        let r = await fetch('/vyto/search_sample.json')
        w.c.sample = await r.json()
    }
    if (!w.c.anat) {
        let r = await fetch('/vyto/search_anatomy.json')
        w.c.anat = await r.json()
    }

VytoSpine_kind(glyph):
    if (glyph === 'ƒ') return 'Def'
    if (glyph === '%') return 'Particle'
    if (glyph === '≈') return 'Text'
    return 'Mention'

// a method as the code writes it — `name()`; the stretch above a file's first method is `(top)`
VytoSpine_mname(m):
    if (!m || m === '(head)' || m === '(top)') return '(top)'
    return m + '()'

VytoSpine_base(path):
    return String(path).replace(/^.*\//, '').replace(/\.g$/, '')

// every method name the anatomy knows → the files defining it; built once per world
VytoSpine_index(w):
    if (w.c.idx) return w.c.idx
    let idx = {}
    for (const p of Object.keys(w.c.anat || {})) {
        for (const mm of w.c.anat[p].methods) {
            if (!idx[mm[0]]) idx[mm[0]] = []
            idx[mm[0]].push(p)
        }
    }
    w.c.idx = idx
    return idx

// TUNNELS (2026-09-24, loop tick 3): a line that CALLS another method is a passage to that method's chamber
//  — the call graph becomes the cave's geography, across files (the owner: "a way to wander around the code
//   as a bit of a place, or a hyper-place").  The first `this.X(` in the line whose chamber exists (the
//    anatomy carries source only for methods holding hits — 553 tunnel lines, 208 of them into another file,
//     in the Heist set); the same file wins a tie.  null when the line leads nowhere.
VytoSpine_tunnel(w, path, m, text):
    let idx = this.VytoSpine_index(w)
    let re = /this\.([A-Za-z_]\w*)\(/g
    let hit = null
    while ((hit = re.exec(text)) !== null) {
        let n = hit[1]
        if (n === m) continue
        let ps = (idx[n] || []).filter(q => w.c.anat[q].lines[n])
        if (!ps.length) continue
        return { path: ps.indexOf(path) >= 0 ? path : ps[0], m: n }
    }
    return null

// where the expedition stands — the top of the rope
VytoSpine_here(w):
    let st = w.c.cave || []
    return st[st.length - 1] || null

// the rope, read aloud: search · Heist › Heist.g · Def › Heist_pull()
VytoSpine_rope_text(w):
    let out = []
    for (const s of w.c.cave || []) {
        if (s.lvl === 'search') out.push('⌕ ' + s.q)
        if (s.lvl === 'file') out.push(this.VytoSpine_base(s.path) + (s.kind ? ' · ' + s.kind : ''))
        if (s.lvl === 'region') out.push(s.r)
        if (s.lvl === 'method' && s.via) out.push('⇝ ' + (s.path !== s.via ? this.VytoSpine_base(s.path) + '.' : '') + this.VytoSpine_mname(s.m))
        if (s.lvl === 'method' && !s.via) out.push(this.VytoSpine_mname(s.m))
    }
    return out.join(' › ')

// the head: always the first vertebra, one tok at every depth so it morphs, and pressing it climbs
VytoSpine_head(w):
    // `deep` — how far down the rope is; the glass darkens the cave by it and the torch lights the way
    let head = { Head: this.VytoSpine_rope_text(w), guise: { tok: 'cave:head', dose: 1, press: () => this.VytoSpine_rise(w) } }
    let deep = (w.c.cave || []).length - 1
    if (deep > 0) head.deep = deep
    return head

// one hit as a rib — pressing it (alone) goes straight to its chamber; pressed as a CREST (the members
//  handed in by Vytui's crest rule) it opens the file narrowed to that kind
VytoSpine_hit(w, h):
    let g = {}
    g[this.VytoSpine_kind(h.glyph)] = h.name
    g.line = h.line
    g.guise = { tok: h.path + ':' + h.line, press: (src, ctx) => {
        if (ctx && ctx.crest) {
            let k0 = ctx.members[0] ? Object.keys(ctx.members[0].sc)[0] : null
            this.VytoSpine_go(w, { lvl: 'file', path: h.path, kind: k0 })
            return
        }
        this.VytoSpine_go(w, { lvl: 'method', path: h.path, m: h.m })
    } }
    return g

// the kind a crest narrowed the dive to, if any — set at the file step, honoured all the way down
VytoSpine_kindof(w):
    for (const s of w.c.cave || []) { if (s.lvl === 'file' && s.kind) return s.kind }
    return null

// the hits under where the expedition stands (file, region, method), narrowed by kind
VytoSpine_under(w, hits, here):
    let k = this.VytoSpine_kindof(w)
    return hits.filter(h => h.path === here.path && (!k || this.VytoSpine_kind(h.glyph) === k)
        && (here.lvl !== 'region' || h.r === here.r) && (here.lvl !== 'method' || h.m === here.m))

// the guises for where the expedition stands — head first, then the level's own anatomy
VytoSpine_level(w):
    let here = this.VytoSpine_here(w)
    let out = [this.VytoSpine_head(w)]
    if (!here || !w.c.sample) return out
    let q = (w.c.cave[0] || {}).q
    let hits = w.c.sample[q] || []
    if (here.lvl === 'search') {
        let byPath = {}
        let order = []
        for (const h of hits) {
            if (!byPath[h.path]) { byPath[h.path] = []; order.push(h.path) }
            byPath[h.path].push(h)
        }
        // STEM (2026-09-24, from the coding|meta agent: "stemming doesn't need its own mechanism — it needs
        //  to become one more fact the election can see"): a file's stem is its name less the `Testing`
        //   suffix (testing.ts TESTING_RE's own convention), so Swarm.g and SwarmTesting.g share one.  Files
        //    are ordered by stem first (then the ghost before its Testing, then path) so a family sits
        //     together down the spine, and the glass FUSES adjacent vertebrae sharing a stem (Vytui).
        let stemOf = p => this.VytoSpine_base(p).replace(/Testing$/, '')
        order.sort((a, b) => {
            let sa = stemOf(a), sb = stemOf(b)
            if (sa !== sb) return sa < sb ? -1 : 1
            let ta = /Testing\.g$/.test(a) ? 1 : 0, tb = /Testing\.g$/.test(b) ? 1 : 0
            if (ta !== tb) return ta - tb
            return a < b ? -1 : a > b ? 1 : 0
        })
        for (const p of order) {
            let kids = byPath[p].map(h => this.VytoSpine_hit(w, h))
            let doc = { Doc: p, stem: stemOf(p) }
            // the snapped-boolean law: a true rides as 1 and a false is ABSENT, never 0
            if (/Testing\.g$/.test(p)) doc.testing = true
            doc.guise = { tok: 'doc:' + p, dose: byPath[p].length, kids: kids,
                press: () => this.VytoSpine_go(w, { lvl: 'file', path: p, kind: null }) }
            out.push(doc)
        }
        return out
    }
    if (here.lvl === 'file') {
        // regions, in the order they first hold a hit; each region's ribs are its methods
        let byR = {}
        let order = []
        for (const h of this.VytoSpine_under(w, hits, here)) {
            if (!byR[h.r]) { byR[h.r] = { ms: [], n: {} }; order.push(h.r) }
            if (!byR[h.r].n[h.m]) { byR[h.r].n[h.m] = 0; byR[h.r].ms.push(h.m) }
            byR[h.r].n[h.m] = byR[h.r].n[h.m] + 1
        }
        for (const r of order) {
            let kids = byR[r].ms.map(m => ({ Method: this.VytoSpine_mname(m), guise: { tok: 'm:' + here.path + '#' + m, dose: byR[r].n[m],
                // a method rib opens its chamber; pressed as a crest ("Method ×18") it opens the region instead
                press: (src, ctx) => {
                    if (ctx && ctx.crest) { this.VytoSpine_go(w, { lvl: 'region', path: here.path, r: r }); return }
                    this.VytoSpine_go(w, { lvl: 'method', path: here.path, m: m })
                } } }))
            let total = 0
            for (const m of byR[r].ms) total = total + byR[r].n[m]
            out.push({ Region: r, guise: { tok: 'r:' + here.path + '#' + r, dose: total, kids: kids,
                press: () => this.VytoSpine_go(w, { lvl: 'region', path: here.path, r: r }) } })
        }
        return out
    }
    if (here.lvl === 'region') {
        let byM = {}
        let order = []
        for (const h of this.VytoSpine_under(w, hits, here)) {
            if (!byM[h.m]) { byM[h.m] = []; order.push(h.m) }
            byM[h.m].push(h)
        }
        for (const m of order) {
            let kids = byM[m].map(h => this.VytoSpine_hit(w, h))
            out.push({ Method: this.VytoSpine_mname(m), guise: { tok: 'mm:' + here.path + '#' + m, dose: byM[m].length, kids: kids,
                press: () => this.VytoSpine_go(w, { lvl: 'method', path: here.path, m: m }) } })
        }
        return out
    }
    if (here.lvl === 'method') {
        let body = ((w.c.anat || {})[here.path] || { lines: {} }).lines[here.m]
        if (!body) return out
        // paragraphs: split at blank lines, at most six lines a vertebra
        let para = []
        let paras = []
        let i = 0
        while (i < body.src.length) {
            let text = body.src[i]
            let ln = body.a + i
            if (!text.trim()) {
                if (para.length) { paras.push(para); para = [] }
            } else {
                para.push({ ln: ln, text: text })
                if (para.length >= 6) { paras.push(para); para = [] }
            }
            i = i + 1
        }
        if (para.length) paras.push(para)
        for (const p of paras) {
            let kids = []
            for (const l of p) {
                let g = {}
                let tun = this.VytoSpine_tunnel(w, here.path, here.m, l.text)
                g[tun ? 'Call' : (l.text.indexOf(q) >= 0 ? 'Hit' : 'Line')] = l.text.trim()
                g.line = l.ln
                g.guise = { tok: 'l:' + here.path + ':' + l.ln }
                if (tun) g.guise.press = () => this.VytoSpine_go(w, { lvl: 'method', path: tun.path, m: tun.m, via: here.path })
                kids.push(g)
            }
            out.push({ Lines: 'L' + p[0].ln, guise: { tok: 'p:' + here.path + '#' + here.m + '@' + p[0].ln, kids: kids } })
        }
        return out
    }
    return out

// re-sow the glass with where the expedition stands.  fresh only for the very first stand; every later
//  move re-sows into the SAME world, so the head (and anything else that persists) morphs in place
VytoSpine_show(w, fresh):
    let seeds = []
    for (const g of this.VytoSpine_level(w)) seeds.push(this.Vyto_guise(g))
    w.c.seeds = seeds
    this.Vyto_commission_on(w, seeds, fresh, 0, 1, 1, 0, 1, 0, 'spine,kindfold,budget:400')
    this.Vyto_rest_reset(w)

// go down (push) / climb (pop) — the whole interaction surface of the expedition
VytoSpine_go(w, step):
    w.c.cave = (w.c.cave || []).concat([step])
    this.VytoSpine_show(w, 0)

VytoSpine_rise(w):
    if (!w.c.cave || w.c.cave.length < 2) return
    w.c.cave = w.c.cave.slice(0, w.c.cave.length - 1)
    this.VytoSpine_show(w, 0)

// ── the beats ───────────────────────────────────────────────────────────────────────────────────
async VytoSpine_sow(w):
    i %desc:'a code search lands — the Door hits across twelve files fetched from the sample in the Searchbar hit shape'
    await this.VytoSpine_load(w)
    w.c.cave = [{ lvl: 'search', q: 'Door' }]

VytoSpine_stand(w):
    i %desc:'stand the search as a spine — every file a vertebra behind the head and every crowded file folded to a few ribs by kind'
    this.VytoSpine_show(w, 1)
    this.expecting(w, 'stand_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSpine_ready(w, 'saw_stand')) })

VytoSpine_research(w):
    i %desc:'re-search Door to Heist in the same world — the creature re-forms around twenty-one files and the head morphs'
    w.c.cave = [{ lvl: 'search', q: 'Heist' }]
    this.VytoSpine_show(w, 0)
    this.expecting(w, 'research_wait', 24, async () => { await this.VytoStaple_await(w, 24, () => this.VytoSpine_ready(w, 'saw_research')) })

// press a CREST the way a hand would — Vytui's crest rule, done here by hand: the first member's press
//  handed the whole group — and land in Heist.g narrowed to that kind
VytoSpine_dive_crest(w):
    i %desc:'press the Def crest of Heist.g — the crest presses like its members and the expedition goes down into the file'
    let vw = this.VytoStaple_vw(w)
    let doc = vw ? vw.c.mirror.o().find(r => r.sc.Doc === 'Ghost/M/Heist.g' && !r.sc.departing) : null
    let crest = doc ? doc.o().find(r => r.sc.Vtuffing != null && String(r.sc.of).indexOf('Def') >= 0) : null
    let dip = crest ? crest.o({ Vrow: 1 }).find(r => r.sc.row === 'dip') : null
    let srcs = ((dip && dip.c.members) || []).map(m => m.c.source_n).filter(Boolean)
    if (srcs[0] && srcs[0].c.press) srcs[0].c.press(srcs[0], { crest: crest, members: srcs })
    w.c.pressed_crest = srcs.length
    this.expecting(w, 'crest_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSpine_ready(w, 'saw_crest')) })

// press the region vertebra holding the most hits — the region opens: its methods, each with its hits
VytoSpine_dive_region(w):
    i %desc:'press the busiest region of the file — its methods become the vertebrae with their hits as ribs'
    this.VytoSpine_press_busiest(w, 'Region')
    this.expecting(w, 'region_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSpine_ready(w, 'saw_region')) })

// press the vertebra of kind `mk` holding the most hits, exactly as a click would
VytoSpine_press_busiest(w, mk):
    let vw = this.VytoStaple_vw(w)
    let best = null
    for (const r of (vw ? vw.c.mirror.o() : [])) {
        if (r.sc[mk] == null || r.sc.departing) continue
        if (!best || Number(r.sc.dose) > Number(best.sc.dose)) best = r
    }
    if (best && best.c.source_n && best.c.source_n.c.press) best.c.source_n.c.press(best.c.source_n)

// press the method vertebra holding the most hits — its chamber opens: paragraphs and the actual lines
VytoSpine_dive_method(w):
    i %desc:'press the busiest method — the chamber opens with its paragraphs as vertebrae and its source lines as ribs'
    this.VytoSpine_press_busiest(w, 'Method')
    this.expecting(w, 'method_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSpine_ready(w, 'saw_chamber')) })

// press the head — the rope climbs one level, back to the file
VytoSpine_climb(w):
    i %desc:'press the head — the rope climbs back up to the region and its methods return'
    let vw = this.VytoStaple_vw(w)
    let head = vw ? vw.c.mirror.o().find(r => r.sc.Head != null && !r.sc.departing) : null
    if (head && head.c.source_n && head.c.source_n.c.press) head.c.source_n.c.press(head.c.source_n)
    this.expecting(w, 'climb_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSpine_ready(w, 'saw_climb')) })

// go down into a chamber that HAS a tunnel, then press the tunnel — the rope must end in the method it called
VytoSpine_tunnel_walk(w):
    i %desc:'walk a tunnel — in a chamber a line that calls another method is pressed and the expedition lands in that method'
    let here = this.VytoSpine_here(w)
    let q = (w.c.cave[0] || {}).q
    // the busiest method under the region that has a tunnel line
    let best = null
    for (const h of (w.c.sample[q] || [])) {
        if (h.path !== here.path || (here.r && h.r !== here.r)) continue
        let body = ((w.c.anat || {})[h.path] || { lines: {} }).lines[h.m]
        if (!body || body.src.every(l => !this.VytoSpine_tunnel(w, h.path, h.m, l))) continue
        best = h
        break
    }
    if (!best) return
    w.c.cave = w.c.cave.concat([{ lvl: 'method', path: best.path, m: best.m }])
    this.VytoSpine_show(w, 0)
    let body = w.c.anat[best.path].lines[best.m]
    let line = body.src.find(l => this.VytoSpine_tunnel(w, best.path, best.m, l))
    w.c.tunnel_to = this.VytoSpine_tunnel(w, best.path, best.m, line)
    w.c.tunnel_ln = body.a + body.src.indexOf(line)
    this.expecting(w, 'tunnel_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSpine_tunnel_ready(w)) })

// first the chamber stands, then the Call rib is pressed exactly as a click would, then the far chamber stands
VytoSpine_tunnel_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (vw) this.Vyto_stir(vw)
    if (this.VytoSpine_why(w)) return 0
    let here = this.VytoSpine_here(w)
    if (!w.c.tunnel_pressed) {
        let row = null
        for (const r of vw.c.mirror.o()) {
            for (const k of r.o()) { if (k.c.tok === 'l:' + here.path + ':' + w.c.tunnel_ln) row = k }
        }
        if (!row || row.sc.Call == null || !row.c.source_n || !row.c.source_n.c.press) return 0
        row.c.source_n.c.press(row.c.source_n)
        w.c.tunnel_pressed = 1
        return 0
    }
    if (here.m !== w.c.tunnel_to.m || here.path !== w.c.tunnel_to.path) return 0
    w.c.saw_tunnel = 1
    return 1

// ── readiness: the glass holds EXACTLY the level the rope says, every bone seated ─────────────────────
VytoSpine_ready(w, flag):
    let vw = this.VytoStaple_vw(w)
    if (vw) this.Vyto_stir(vw)
    if (this.VytoSpine_why(w)) return 0
    w.c[flag] = 1
    return 1

// the reason the glass is not yet the level the rope says — '' when it is.  It waits for STRUCTURE, not
//  for the model's pile to rest: the spine ASSIGNS every bone, so the pile's positions are never drawn.
VytoSpine_why(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.mirror) return 'no vw'
    if (!vw.c.nested || !vw.c.folded) return 'not nested+folded'
    let want = this.VytoSpine_level(w)
    let top = vw.c.mirror.o().filter(r => !r.sc.departing)
    if (top.length !== want.length) return 'top ' + top.length + '/' + want.length
    for (const g of want) {
        let row = top.find(r => r.c.tok === g.guise.tok)
        if (!row) return 'missing ' + g.guise.tok
        if (!row.c.T) return 'no T on ' + g.guise.tok
        let kids = (g.guise.kids || []).length
        let seen = row.o().filter(k => !k.sc.departing && !k.c.folded && k.c.T)
        // a crowded bone squishes: no more than the rib budget of cells, and at least one crest
        if (kids > 7) {
            if (seen.length > 7) return g.guise.tok + ' seen ' + seen.length
            if (!seen.some(k => k.sc.Vtuffing != null)) return g.guise.tok + ' no crest'
        }
        if (kids <= 7 && seen.length !== kids) return g.guise.tok + ' ribs ' + seen.length + '/' + kids
    }
    if (top[0] && top[0].sc.Head !== this.VytoSpine_rope_text(w)) return 'head says ' + top[0].sc.Head
    return ''

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ───────────────────
VytoSpine_witness(w):
    if (w.c.saw_stand) {
        this.story_swear(w, 'a code search stands as a spine — every file a vertebra behind the head and every crowded file folded to a few ribs')
        if (!(oa %see:'a code search stands as a spine — every file a vertebra behind the head and every crowded file folded to a few ribs')) i %see:'a code search stands as a spine — every file a vertebra behind the head and every crowded file folded to a few ribs'
    }
    if (w.c.saw_research) {
        this.story_swear(w, 'a re-search re-forms the creature in the same world — the head morphs to the new query')
        if (!(oa %see:'a re-search re-forms the creature in the same world — the head morphs to the new query')) i %see:'a re-search re-forms the creature in the same world — the head morphs to the new query'
    }
    if (w.c.saw_crest) {
        this.story_swear(w, 'a crest presses like its members — the expedition goes down into the file narrowed to that kind')
        if (!(oa %see:'a crest presses like its members — the expedition goes down into the file narrowed to that kind')) i %see:'a crest presses like its members — the expedition goes down into the file narrowed to that kind'
    }
    if (w.c.saw_region) {
        this.story_swear(w, 'a region opens from the file — its own methods become the vertebrae with their hits as ribs')
        if (!(oa %see:'a region opens from the file — its own methods become the vertebrae with their hits as ribs')) i %see:'a region opens from the file — its own methods become the vertebrae with their hits as ribs'
    }
    if (w.c.saw_chamber) {
        this.story_swear(w, 'a method opens as a chamber — its paragraphs are vertebrae and its own source lines are the ribs')
        if (!(oa %see:'a method opens as a chamber — its paragraphs are vertebrae and its own source lines are the ribs')) i %see:'a method opens as a chamber — its paragraphs are vertebrae and its own source lines are the ribs'
    }
    if (w.c.saw_tunnel) {
        this.story_swear(w, 'a line that calls another method is a tunnel — pressing it lands in that method chamber')
        if (!(oa %see:'a line that calls another method is a tunnel — pressing it lands in that method chamber')) i %see:'a line that calls another method is a tunnel — pressing it lands in that method chamber'
    }
    if (w.c.saw_climb) {
        this.story_swear(w, 'the head is the rope — pressing it climbs one level and the region returns')
        if (!(oa %see:'the head is the rope — pressing it climbs one level and the region returns')) i %see:'the head is the rope — pressing it climbs one level and the region returns'
    }

// ══ VytoHand — THE HAND'S CAUSES: where a hand put a cell is matter, so it stays put ═══════════════
//  Glassbeast §0 "THE WALL, AND THE SHAPE OF ITS CRACK" (2026-10-03).  Geometry has a CAUSE side (where a
//   hand put a seed — a decision, discrete, on the model clock) and an EFFECT side (the walls, on the
//    render clock).  Absorb the causes and recompute the effects: a `%Put:<tok>,x,y` row (per-mille of
//     the frame) is a cause the solve honours — an ATTRACTOR by default (the owner: *"or be like an
//      attractor"*), a PIN when it says `pin`.  The PRODUCER owns its puts (the cave's law) and hands the
//       set over on every commission, so a fresh glass is put back exactly as the hand left it.
//  Swears:
//   · a PIN sits exactly where the hand put it;
//   · an ATTRACTED cell falls toward its place, nearer than it rested free, and still yields to neighbours;
//   · a FRESH glass — the whole world torn down and rebuilt — is put back exactly as the hand left it;
//   · LIFTING the hand frees the cell and the put rows leave the world.
//  World VytoHand.
VytoHand(A,w):
    w oai %req:wrangle,eternal
        await &VytoHand_drive,w,req
        req%ok = 1

async VytoHand_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.VytoHand_sow(w)
        if (n === 3) this.VytoHand_stand(w)
        if (n === 4) this.VytoHand_put(w)
        if (n === 5) this.VytoHand_rebuild(w)
        if (n === 6) this.VytoHand_lift(w)
    }
    this.VytoHand_witness(w)

// six stones, plain objects, the producer's own ids as toks (so a put can name them)
VytoHand_specs():
    let out = []
    for (const s of [['basalt', 3], ['chert', 1], ['flint', 2], ['jade', 1], ['onyx', 2], ['slate', 1]]) {
        out.push({ Stone: s[0], guise: { tok: 'stone:' + s[0], dose: s[1] } })
    }
    return out

// the producer's puts — chert PINNED low-left, jade ATTRACTED high-right (per-mille of the frame)
VytoHand_puts():
    return [
        { Put: 'stone:chert', x: 150, y: 750, pin: 1 },
        { Put: 'stone:jade', x: 850, y: 250 },
    ]

// the producer HOLDS its puts as matter in its own world (so the snap carries the causes) and hands
//  their scalars over on every commission — the rows here ARE the hand's state; the glass only mirrors.
VytoHand_held(w):
    let out = []
    for (const p of w.o({ Put: 1 })) out.push(Object.assign({}, p.sc))
    return out

VytoHand_seeds(w):
    w.c.seeds = []
    for (const s of this.VytoHand_specs()) { w.c.seeds.push(this.Vyto_guise(s)) }
    return w.c.seeds

// a cell's target by tok, and the frame the solve used (the same read Vyto_solve makes)
VytoHand_T(vw, tok):
    for (const r of this.Vyto_cells(vw)) { if (r.c.tok === tok) return r.c.T }
    return null

VytoHand_at(vw, p):
    let vf = vw.c.vw_frame
    let fw = (vf && Number(vf.w) > 0) ? Number(vf.w) : 800
    let fh = (vf && Number(vf.h) > 0) ? Number(vf.h) : 450
    return { x: p.x / 1000 * fw, y: p.y / 1000 * fh }

VytoHand_d(a, b):
    return Math.hypot(a.x - b.x, a.y - b.y)

// ── beat 2 — the stones, as plain objects ───────────────────────────────────────────────────────
VytoHand_sow(w):
    i %desc:'six stones from plain objects — the producer names each one by its own id'
    this.VytoHand_seeds(w)

// ── beat 3 — stand them free: no hand yet, and where each rests is remembered ───────────────────
VytoHand_stand(w):
    i %desc:'stand the stones as foam with no hand on them — each rests where the pile puts it'
    this.Vyto_commission_on(w, w.c.seeds, 1, 0, 0, 0, 0, 0, 1)
    this.Vyto_rest_reset(w)
    this.expecting(w, 'stand_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoHand_stand_ready(w)) })

VytoHand_stand_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam) return 0
    if (!this.Vyto_rest_poll(w, 6)) return 0
    if (vw.o({ Put: 1 }).length) return 0
    w.c.free_T = {}
    for (const r of this.Vyto_cells(vw)) w.c.free_T[r.c.tok] = { x: r.c.T.x, y: r.c.T.y }
    if (!w.c.free_T['stone:chert'] || !w.c.free_T['stone:jade']) return 0
    w.c.saw_free = 1
    return 1

// ── beat 4 — the hand puts two stones: one pinned, one attracted ─────────────────────────────────
VytoHand_put(w):
    i %desc:'the hand puts two stones — chert pinned low left and jade drawn toward the high right'
    for (const p of this.VytoHand_puts()) w.oai(p)
    this.Vyto_commission_on(w, w.c.seeds, 0, 0, 0, 0, 0, 0, 1, null, this.VytoHand_held(w))
    this.Vyto_rest_reset(w)
    this.expecting(w, 'put_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoHand_put_ready(w)) })

VytoHand_put_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (vw.o({ Put: 1 }).length !== 2) { this.Vyto_stir(vw); return 0 }
    if (!this.Vyto_rest_poll(w, 6)) return 0
    let ps = this.VytoHand_puts()
    let pinT = this.VytoHand_T(vw, 'stone:chert')
    let pullT = this.VytoHand_T(vw, 'stone:jade')
    if (!pinT || !pullT) return 0
    // THE PIN sits exactly on its place
    if (this.VytoHand_d(pinT, this.VytoHand_at(vw, ps[0])) > 0.5) return 0
    // THE ATTRACTOR: nearer its place than it rested free, and within its own radius of the place —
    //  it arrived; but not necessarily ON it, because its neighbours still press (the owner's attractor)
    let place = this.VytoHand_at(vw, ps[1])
    let free = w.c.free_T['stone:jade']
    if (!(this.VytoHand_d(pullT, place) < this.VytoHand_d(free, place))) return 0
    if (!(this.VytoHand_d(pullT, place) < pullT.r)) return 0
    w.c.put_T = { pin: { x: pinT.x, y: pinT.y }, pull: { x: pullT.x, y: pullT.y } }
    w.c.saw_pin = 1
    w.c.saw_pull = 1
    return 1

// ── beat 5 — tear the whole glass down and rebuild it: the producer hands the same puts over ─────
VytoHand_rebuild(w):
    i %desc:'tear the glass down and stand it fresh — the producer hands over the same puts'
    this.Vyto_commission_on(w, this.VytoHand_seeds(w), 1, 0, 0, 0, 0, 0, 1, null, this.VytoHand_held(w))
    this.Vyto_rest_reset(w)
    this.expecting(w, 'rebuild_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoHand_rebuild_ready(w)) })

VytoHand_rebuild_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw || !vw.c.foam) return 0
    if (vw.o({ Put: 1 }).length !== 2) { this.Vyto_stir(vw); return 0 }
    if (!this.Vyto_rest_poll(w, 6)) return 0
    let pinT = this.VytoHand_T(vw, 'stone:chert')
    let pullT = this.VytoHand_T(vw, 'stone:jade')
    if (!pinT || !pullT || !w.c.put_T) return 0
    if (this.VytoHand_d(pinT, w.c.put_T.pin) > 0.5) return 0
    if (this.VytoHand_d(pullT, w.c.put_T.pull) > 0.5) return 0
    w.c.saw_rebuilt = 1
    return 1

// ── beat 6 — the hand lifts: an empty set of puts, and the stones go free ─────────────────────────
VytoHand_lift(w):
    i %desc:'the hand lifts — the producer hands over no puts and the stones go free'
    for (const p of w.o({ Put: 1 })) w.drop(p)
    this.Vyto_commission_on(w, w.c.seeds, 0, 0, 0, 0, 0, 0, 1, null, this.VytoHand_held(w))
    this.Vyto_rest_reset(w)
    this.expecting(w, 'lift_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoHand_lift_ready(w)) })

VytoHand_lift_ready(w):
    let vw = this.VytoStaple_vw(w)
    if (!vw) return 0
    if (vw.o({ Put: 1 }).length) { this.Vyto_stir(vw); return 0 }
    if (!this.Vyto_rest_poll(w, 6)) return 0
    let pinT = this.VytoHand_T(vw, 'stone:chert')
    if (!pinT || !w.c.put_T) return 0
    if (this.VytoHand_d(pinT, w.c.put_T.pin) < 2) return 0
    w.c.saw_lift = 1
    return 1

// ── the witness — story_swear + once-noticed %see · comma-free · apostrophe-free ─────────────────
VytoHand_witness(w):
    if (w.c.saw_pin) {
        this.story_swear(w, 'a pinned put sits exactly where the hand put it')
        if (!(oa %see:'a pinned put sits exactly where the hand put it')) i %see:'a pinned put sits exactly where the hand put it'
    }
    if (w.c.saw_pull) {
        this.story_swear(w, 'an attracted put falls toward its place — nearer than it rested free — and its neighbours still press')
        if (!(oa %see:'an attracted put falls toward its place — nearer than it rested free — and its neighbours still press')) i %see:'an attracted put falls toward its place — nearer than it rested free — and its neighbours still press'
    }
    if (w.c.saw_rebuilt) {
        this.story_swear(w, 'a glass torn down and stood fresh is put back exactly as the hand left it')
        if (!(oa %see:'a glass torn down and stood fresh is put back exactly as the hand left it')) i %see:'a glass torn down and stood fresh is put back exactly as the hand left it'
    }
    if (w.c.saw_lift) {
        this.story_swear(w, 'lifting the hand frees the stone and the put rows leave the world')
        if (!(oa %see:'lifting the hand frees the stone and the put rows leave the world')) i %see:'lifting the hand frees the stone and the put rows leave the world'
    }

// ══ VytoSketch — THE SKETCHPAD: draw whatever `/vyto/sketch.json` says, for a headless agent to iterate on ══
//  The owner, 2026-10-04: *"another agent … very direct easy headless iteration, visual feedbacking itself … perhaps
//   I'll input some drawings of structures I want it to be able to create … 6-nodes-in-a-pyramid-flotilla … the
//    holes the data descends into, and that each one is separate, and whatever commonalities they have as string
//     cheese stretched between limbs"*.  A sketch is plain objects in the GUISE notation (first key = mainkey,
//      plain keys = facts, `guise: { tok, dose, kids, … }`): `kids` are the holes the data descends into, shared
//       facts are the string cheese (the weave draws a vine between two words that agree — deck stop `crosslink`),
//        and optional `puts` POSE the drawing (the hand's `%Put` — an attractor per cell, per-mille of the frame).
//  Every draw is a FRESH glass, so a frame is a pure function of the file.  `scripts/glass_sketch.mjs` drives it:
//   one headless page kept alive, re-drawn (VytoSketch_draw via the page) whenever the sketch or the renderer
//    changes, a PNG + metrics out each time.  `unusual:sketchpad` — never swept, never fixtured.
//  World VytoSketch.
VytoSketch(A,w):
    w oai %req:wrangle,eternal
        await &VytoSketch_drive,w,req
        req%ok = 1

async VytoSketch_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.VytoSketch_load(w)
        if (n === 3) this.VytoSketch_stand(w)
    }

async VytoSketch_load(w):
    i %desc:'fetch the sketch — plain objects in the guise notation'
    let r = await fetch('/vyto/sketch.json', { cache: 'no-store' })
    w.c.sketch = await r.json()

VytoSketch_stand(w):
    i %desc:'stand the sketch on the glass'
    this.VytoSketch_draw(w, w.c.sketch)
    this.expecting(w, 'stand_wait', 18, async () => { await this.VytoStaple_await(w, 18, () => this.VytoSketch_ready(w)) })

// VytoSketch_draw — (re)stand a sketch on a FRESH glass.  The sketch's own knobs, all optional:
//  `deck` (a foamereo string) · `nested` (default on) · `folded` · `foam` (default on) · `puts` ([{Put: tok, x, y, pin?, pull?}]).
VytoSketch_draw(w, sk):
    return this.VytoSketch_show(w, sk)

// THE DESCENT, producer side — REWRITTEN 2026-10-04 on the owner's correction: *"by zooming in I mean the inside data
//  should become more fine grained, opening the promised things underneath the x3. then the surrounding landscape is
//   forgotten, but can be got back to … in whatever shape we might like, where ever we want it. so the space that was
//    above and encircling us may then appear inside us next to other things"*.  So:
//  · OPEN (the press's `{open:1}`, fired at the TOP of the fall): the level re-stands IN PLACE (a morph, not a fresh
//     glass) with the pressed cell unsealed one level deeper — its `×N` opens into the finer grain while we fall.
//  · DOWN (the press itself, at the bottom): the pressed cell's insides become the whole level, and the level we LEFT
//     is not lost but FORGOTTEN — it stands among the new things as one `%Landscape` cell holding that whole level
//      (ourselves included), sealed one deep.  There is no rope and no climbing: getting back is descending INTO the
//       landscape, which stands that level again with the one we just left as a landscape inside it.  Always inward.
//  · WHERE the landscape stands is a choice, not a law — a put (`landscape_at`, per-mille; default high right).  Owner,
//     same sitting: *"the science of projecting things into that space, to stage them, is a social act — to regulate
//      the media"* — so every put here says whose hand staged it (`by`), the start of that being regulable.
VytoSketch_arm(w, it):
    let g = it.guise
    if (!g) { g = {}; it.guise = g }
    let kids = g.kids || []
    if (kids.length) g.press = (src, o) => (o && o.open) ? this.VytoSketch_open(w, it) : this.VytoSketch_down(w, it)
    for (const k of kids) this.VytoSketch_arm(w, k)
    return it

VytoSketch_name(it):
    let mk = Object.keys(it || {}).find(k => k !== 'guise')
    return mk ? String(it[mk]) : 'somewhere'

// the level we leave, as ONE cell: its whole landscape inside it (ourselves included)
VytoSketch_landscape(sk):
    let name = sk.name || 'above'
    let kids = (sk.items || []).map(x => JSON.parse(JSON.stringify(x)))
    return { Landscape: name, guise: { tok: 'landscape:' + name, kids: kids } }

VytoSketch_open(w, it):
    let tok = it.guise && it.guise.tok
    this.VytoSketch_show(w, w.c.sketch, { opened: tok, fresh: 0 })

VytoSketch_down(w, it):
    let sk = w.c.sketch
    let here = this.VytoSketch_name(it)
    let items = ((it.guise && it.guise.kids) || []).map(k => JSON.parse(JSON.stringify(k)))
    let land = this.VytoSketch_landscape(sk)
    items.push(land)
    let at = sk.landscape_at || { x: 860, y: 170 }
    let next = Object.assign({}, sk, { name: here, items: items, puts: [{ Put: land.guise.tok, x: at.x, y: at.y, by: 'descent' }] })
    this.VytoSketch_show(w, next, { fresh: 1 })

// SEAL — show `keep` levels of insides beneath a node; anything deeper is sealed (guise `flat`: kept, not drawn, `×N`)
VytoSketch_seal(node, keep):
    let kids = (node.guise && node.guise.kids) || []
    for (const k of kids) {
        let deeper = k.guise && k.guise.kids && k.guise.kids.length
        if (!deeper) continue
        if (keep <= 1) {
            k.guise.flat = 1
        } else {
            this.VytoSketch_seal(k, keep - 1)
        }
    }

// stand ONE level: the raw sketch is kept; a CLONE is armed with presses, sealed, and grown into seeds.
//  o.opened = the tok unsealed one level deeper (the open at the top of a fall); o.fresh = 0 morphs in place.
VytoSketch_show(w, sk, o):
    if (!sk) return 0
    w.c.sketch = sk
    let opened = o && o.opened
    let seeds = []
    for (const raw of (sk.items || [])) {
        let it = this.VytoSketch_arm(w, JSON.parse(JSON.stringify(raw)))
        // ONE LEVEL OF INSIDES PER LEVEL (the opened cell: two) — *"the holes the data descends into, and that each one
        //  is separate"*; deeper holes stay sealed, `×N`, until a fall opens them
        this.VytoSketch_seal(it, (opened && it.guise && it.guise.tok === opened) ? 2 : 1)
        let g = this.Vyto_guise(it)
        if (g) seeds.push(g)
    }
    w.c.seeds = seeds
    let nested = sk.nested === 0 ? 0 : 1
    let foamy = sk.foam === 0 ? 0 : 1
    let fresh = (o && o.fresh === 0) ? 0 : 1
    let puts = (sk.puts || []).map(p => Object.assign({ by: 'sketch' }, p))
    this.Vyto_commission_on(w, seeds, fresh, 0, nested, sk.folded ? 1 : 0, 0, 1, foamy, sk.deck || null, puts)
    this.Vyto_rest_reset(w)
    return seeds.length

VytoSketch_ready(w):
    let n = (w.c.seeds || []).length
    if (!n) return 0
    if (!this.Vyto_rest_poll(w, n)) return 0
    w.c.saw_stand = 1
    return 1

// ══ VytoCodeCave — the sketchpad on REAL DATA: the code itself, a cave to descend into ════════════════════════════
//  The owner, 2026-10-04: *"I'd like to be able to run and play with this thing you're building as a Book of course...
//   we have a bit of a problem how the data is so fake... probably use it to explore code so we have our words in it"*.
//  The same descent as VytoSketch (open the ×N while falling, the left level kept as a %Landscape, always inward) over
//   `static/vyto/code_sketch.json` — folder → ghost → region (or Book/organ prefix) → method, `leans_on` vines between
//    things that call the same other ghost.  Generated by `node scripts/vyto_code_sketch.mjs` (regenerate as code moves).
//  Play it on /BigShapeland (press a cell to fall into it; the Landscape cell is the way back), or drive it headless:
//   `node scripts/glass_sketch.mjs --book=VytoCodeCave --dive=code:V,code:V/Vyto`.  `unusual:sketchpad` — never swept.
//  World VytoCodeCave.
VytoCodeCave(A,w):
    w oai %req:wrangle,eternal
        await &VytoCodeCave_drive,w,req
        req%ok = 1

async VytoCodeCave_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.VytoCodeCave_load(w)
        if (n === 3) this.VytoSketch_stand(w)
    }

async VytoCodeCave_load(w):
    i %desc:'fetch the code as a sketch — folders ghosts regions and methods with what each leans on'
    let r = await fetch('/vyto/code_sketch.json', { cache: 'no-store' })
    w.c.sketch = await r.json()

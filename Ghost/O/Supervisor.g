// Supervisor.g — THE WATCHER.  One world holding a ROSTER of watches that other processes hand it.
//  It reads every watch each pass, folds ONE verdict, and stays QUIET while they all read ok.
//
// THE LAW THAT MAKES IT GENERAL — Supervisor never names what it watches.  There is no list of
//  subsystems in this file and there must never be one.  The moment it reaches for Radio|Vyto|Swarm
//   it becomes the posed heist again: a hand-written headline somebody has to remember to update,
//    which nobody does (Sounditron_heist stood there for days announcing "the one they played last
//     night" about a friend who had played nothing, on a machine where its own retirement guard
//      could never fire).  Every watch ARRIVES, from the process that owns the thing watched, via
//       Supervisor_watch.  A process that does not register is not watched — and that is the honest
//        answer, not a gap.  The roster IS the coverage, and it is legible in the snap.
//
// WHERE IT LIVES — w:Supervisor stands on the TOP House (Mundo), beside the Creduler Lies
//  (Auto.svelte's `H.i({A:'Lies'}).i({w:'Lies',creduler:1})`), NOT in the Run House.  The failure it
//   most needs to report is the one that kills the House it lives in: a supervisor inside H:Story
//    cannot say "the run died", because it died with it.  auto_teardown_story drops H:Story and
//     leaves Mundo standing — that asymmetry IS the reason, not tidiness.
//
// IT MUST WORK WITH NO GLASS.  Nothing here reaches for Vyto, and nothing here may.  A watcher that
//  needs the UI up cannot report that the UI is down — the same trap Radio_sound sits in (an
//   analyser-based silence probe needs a live AudioContext, so it can never witness a dead one).
//    The glass is a READER of this roster, introduced by whoever commissions it; the slope of
//     ownership only ever runs that way, and a Book|daemon with no glass at all still gets every
//      reading.
//
// TWO KINDS OF WATCH, because both were asked for in the same breath:
//   `milestone` — something that COMPLETES (an invite answered, a grant sealed, first bytes across).
//     Latches met:1 the first pass it holds, then goes quiet forever.  While unmet it is outstanding
//      work worth saying out loud — this is what "talk me through the invite" reads off.
//   `standing`  — a live condition (there is sound, the peer is up).  NEVER latches: read afresh
//     every pass, free to go wrong again after being right.  A latch here would be a lie, and the
//      distinction is the whole reason met: and verdict: are separate keys.
//
// A PROBE MAY NOT MUTATE.  It is a read, called on every tick of a world it does not own, from a
//  House that may be mid-anything.  (Ra_stock_standing looked like a probe and deleted files two
//   calls down; that is the standing cautionary tale.)  A probe that wants something changed
//    reports it wrong and lets the CURE be a separate, deliberate act.

IMPORT()
    // the ONLY import this file has, and the only one it should ever grow: a face.  Everything else
    //  the Supervisor touches arrives through registration — importing a subsystem here would be the
    //   first step back toward the hand-written headline this replaced.
    import SupervisorPanel from "$lib/O/ui/SupervisorPanel.svelte"

//#region the world — stands on Mundo, reads its roster, says one thing
// Supervisor — the w:Supervisor worker.  Read every watch, fold one verdict, keep the summary row
//  current.  No req stack yet, on purpose: a watch is a pure read, so there is nothing to arm and
//   nothing to wait for.  When a watch grows a CURE ("reload this tab", "re-dial the friend") that
//    cure is the req, and it hangs off the watch — a req is where that state belongs, not a status
//     string on the summary.
Supervisor(A, w):
    if (!w.c.plan_done) this.Supervisor_plan(w)
    this.Supervisor_read(w)
    this.Supervisor_read_dials(w)
    this.Supervisor_say(w)
    // THE WATCHER MUST BE THE MOST ROBUST THING HERE.  Reporting is the only part of this file that
    //  reaches outside the process, so it is the only part that can fail in ways nothing here
    //   anticipated — and a supervisor taken down by its own telemetry would remove the one thing
    //    that could have told you about it.  Sending already guards its own fetch and encode; this is
    //     the belt to that braces, and it costs one try block per tick.
    try { this.Supervisor_log_tick(w) } catch (er) { w.oai({ Logging: 1 }).sc.trouble = this.Supervisor_clean(er) }

// Supervisor_plan — stand the furniture.  ONE summary row, minted before any watch exists so the
//  vocabulary is visible in a snap from the first tick (the Vyto_board precedent).
Supervisor_plan(w):
    let row = w.oai({ Supervisor: 'watching' })
    row.c.up = w
    // REGISTER THE PANEL, the Vyto_plan idiom exactly (`uis.oai({UI:'Vyto'},{component: Vytui})`).
    //  The glass cell and this panel are different instruments, not two sizes of one: the cell must
    //   stay silent when nothing is wrong, so it can never also be the place you go to READ the
    //    roster.  Registering here means BigSoundland mounts it through the UI surface it already
    //     has, with no change over there.
    let uis = this.oai_enroll(this, { watched: 'UIs' })
    uis.oai({ UI: 'Supervisor' }, { component: SupervisorPanel })
    this.Supervisor_log_plan(w)
    this.Supervisor_zero(w)
    w.c.plan_done = 1

// Supervisor_zero — WHEN THIS PAGE STARTED, as a wall clock, so every turn on the roster can be read
//  as "+3.2s" instead of a bare timestamp (the owner 2026-08-10: *"it just needs lots of timestamped
//   tracing and analysis for efficiency enhancement"*).
//  IT IS NOT `Date.now()` AT PLAN TIME, and that distinction is the whole value of the number.  The
//   Supervisor world stands whenever the Creduler gets round to loading this ghost, which on a cold
//    tab is SECONDS in — so a zero taken here would silently subtract the slowest leg of the boot from
//     every reading and make a slow tab look fast.  `performance.now()` is milliseconds since the
//      page actually began, so `Date.now() - performance.now()` is the true origin no matter how late
//       we are to ask.
//  `.c` ONLY.  A wall clock in sc churns every downstream fixture on every run forever — the same law
//   the deadline and the notice ring already ride.
//  ONCE PER WORLD: re-zeroing would make the arc's own history move under a reader.
Supervisor_zero(w):
    if (w.c.t0) return w.c.t0
    let since = (typeof performance !== 'undefined' && performance.now) ? performance.now() : 0
    w.c.t0 = Date.now() - Math.round(since)
    return w.c.t0

// Supervisor_since — ms from page start to `at`, or 0 when either end is unknown.  Zero means "we
//  cannot say", never "it happened instantly" — a face must show nothing rather than a false 0ms.
Supervisor_since(w, at):
    if (!w || !at || !w.c.t0) return 0
    return Math.max(0, at - w.c.t0)

// Supervisor_up — stand w:Supervisor on a House (idempotent).  Called from the boot that owns that
//  House; nothing in here calls it, because the world must not decide where it lives.
Supervisor_up(H):
    let A = H.o({ A: 'Supervisor' })[0] || H.i({ A: 'Supervisor' })
    let w = A.o({ w: 'Supervisor' })[0] || A.i({ w: 'Supervisor' })
    this.Supervisor_beat_arm(H, w)
    return w

// Supervisor_beat — THE HEARTBEAT'S OWN CLOCK, and the reason it needs one is the whole argument this
//  region already makes, one level further out.  `Supervisor_tick` was called from exactly one place:
//   Auto's pass.  Auto rides the belief drive — and the drive is a thing that STOPS.  An HMR wedges it
//    (a `.svelte` save reaches every live tab gesture-free), a throw upstream in the same pass skips
//     everything below it, and a torn-down run takes its scheduling with it.
//  MEASURED, not theorised (2026-08-10, the owner's two player tabs).  Both froze at the same second —
//   `read_ago` said 686s on each — while the radio went on playing three friend tracks in 51s and the
//    transports kept moving bytes.  Every row on both rosters still read GREEN, because green is what
//     they happened to be holding when the drive stopped.  `radio.solo` said "your own music while we
//      gather" over a friend's third consecutive track; `radio.shelf` said 8 records against a live
//       stock of 16.  Nothing was lying.  Nothing was looking.
//  This file already refuses to live inside the Run House, for exactly this reason — *"the failure a
//   supervisor most needs to report is the one that kills the House it lives in"*.  A watcher that
//    rides the drive cannot report a stopped drive.  So it gets a wall clock of its own.
//  COST: one probe pass every 2s per tab, and only on tabs where nothing else is happening — while the
//   drive turns, Auto reaches Supervisor_tick far more often than that and the 1s throttle inside it
//    already collapses both callers into one read.  This adds load exactly where there was none.
Supervisor_beat_arm(H, w):
    if (!w || w.c.beat_on) return 0
    if (typeof setTimeout !== 'function') return 0
    w.c.beat_on = 1
    this.Supervisor_beat(H, w)
    return 1

// NEVER THROW INTO THE CHAIN.  A probe that faults must cost one reading, not the heartbeat — the
//  swallow here is the same never-break-your-host rule the read passes carry, and it matters more
//   here because there is nothing left to restart this loop if it dies.
Supervisor_beat(H, w):
    if (!w || !w.c.beat_on) return
    try { this.Supervisor_tick(H) } catch (er) {}
    setTimeout(() => { this.Supervisor_beat(H, w) }, 2000)

// Supervisor_tick — THE HEARTBEAT, and it had none (found 2026-08-10 with `runner_ask supervisor`).
//  `Supervisor_read` / `_read_dials` / `_say` were called from exactly ONE place in the whole repo:
//   `Sounditron_supervise`, inside a Book beat.  So the entire roster was only alive WHILE A BOOK WAS
//    RUNNING — on a listener's tab the resident Book finishes a few seconds after boot and every
//     watch and every dial freezes at its last reading, for the life of the tab.  A "standing" watch
//      that only stands during a run is a photograph of the machine, which is the exact failure this
//       whole region was built to replace, and it hid in plain sight because the readings it froze at
//        were mostly GREEN.  (It is also why the Butler works: the Book is running during the boot,
//         which is the only window the Butler is up for.  The cell and the panel had no such luck.)
//  ONE PLACE READS, MANY PLACES REGISTER — the registration slope, completed.  A registrar hands over
//   a claim and forgets it; the Supervisor is the thing that keeps asking.  Any process that wants a
//    faster answer can still call Supervisor_read itself, as the Book does at the beat it swears in.
//  THROTTLED, because Auto's tick is a hot path and a probe walks real structure (crates, piers,
//   Houses).  A wall clock on `.c` — never sc, which would churn every downstream fixture with a
//    timestamp — and one second is far finer than any of these claims can meaningfully move.
Supervisor_tick(H):
    let w = this.Supervisor_w(H)
    if (!w) return 0
    let now = Date.now()
    if (w.c.read_at && now - w.c.read_at < 1000) return 0
    w.c.read_at = now
    // ZERO THE CLOCK HERE TOO. `Supervisor_plan` normally sets it, but plan runs on the WORLD'S OWN
    //  worker and this heartbeat runs off Auto — on a tab where the worker is late (or never turns)
    //   every timing would silently read 0, which `Supervisor_since` correctly renders as "we cannot
    //    say" and a reader would correctly read as "the tracing does not work". It is idempotent and
    //     it is derived from `performance.now()`, so calling it late costs nothing and lies about
    //      nothing — that is the whole reason the zero is computed backwards from page start.
    this.Supervisor_zero(w)
    // THE GROUND'S EXPECTATIONS (AtheoryArrive_todo §1): the page's Ground registers its Arrive rows as watches — the Ground is
    //  their owner, this only gives it a tick that outlives the run.  Same shape as Screen_decide below: the method, if it is here
    if (this.Ground_arrive) { try { this.Ground_arrive(w) } catch (er) {} }
    this.Supervisor_read(w)
    this.Supervisor_read_dials(w)
    this.Supervisor_say(w)
    // THE TOPLEVEL ARRIVAL AUTHORITY, driven BOOK-INDEPENDENTLY (Arrival_todo brick 2 b1).  Screen_decide
    //  lived ONLY in the Sounditron Book's drive, so a listen-only tab — NO Book, no wormhole — never ran it:
    //   the arrival phase stayed unset, nothing lifted the splash, and refuse-FSA hung forever.  This
    //    heartbeat is the one thing that ticks with or without a Book (its whole reason to exist — a stopped
    //     drive cannot report a stopped drive), so driving the authority HERE makes the phase reliable in
    //      every life.  Humdinger-gated inside Screen_decide (a runner/Book gets no authority → fixtures
    //       inert), and idempotent/merge-in-place, so sharing the decision with Sounditron's own call is safe.
    if (this.Screen_decide) { try { this.Screen_decide(w) } catch (er) {} }
    return 1

// Supervisor_w — find the standing world from anywhere.  Returns null when no Supervisor is up, and
//  EVERY caller must tolerate that: a Book, a daemon, or a half-booted tab legitimately has none,
//   and a registration that throws there would make the watcher a new source of breakage.
Supervisor_w(H):
    let M = H.top_House ? H.top_House() : H
    return M.o({ A: 'Supervisor' })[0]?.o({ w: 'Supervisor' })[0] ?? null
//#endregion

//#region the roster — the one door in
// Supervisor_watch — REGISTER a watch.  The registering process owns the claim; Supervisor owns
//  only the reading of it.  Idempotent per key, so a caller may re-register as often as it likes
//   without minting a second row (oai merges in place) — which is what lets a process that comes and
//    goes keep its watch current without tracking whether it already registered.  Registering ONCE
//     is equally fine and is the common case: the roster lives on Mundo and OUTLIVES the run that
//      filled it, so a Book beat can hand over its claims and never think about them again.
//  `key`      — stable identity, unique per watcher (the join key; a value change morphs the row).
//  `sentence` — the CLAIM, in the %see grammar: no commas (the peel parser splits on them — use an
//                em-dash), phrased as the thing being TRUE.  One sentence, two readers: a Book
//                 asserts it, the live glass shows it.  That is the point of insisting on the shape.
//  `kind`     — 'milestone' | 'standing' (see the header).  Anything else is treated as standing,
//                because a wrong latch is worse than a missing one.
//  `fn`       — the name of the probe method on the House.  A NAME, not a function: it snaps, it
//                greps, and it survives the ghost being reloaded under a live world.
//  `subject`  — the C the probe reads, on `.c` (a ref — never sc; an object in sc is fatal at
//                encode).  May be null for a probe that reads the House itself.
//  `stage`    — WHERE IN THE ARC this sits (the owner 2026-08-10: *"the list of goals it has is badly
//                ordered — the first one comes last, could do with more structure as well"*).  A small
//                 number, declared by the REGISTRAR, because only the registering process knows what
//                  its claim depends on; the Supervisor sorts by it and never interprets it.  The
//                   named rungs are in Supervisor_stage — use them, don't invent numbers.
//                Omitted ⇒ UNPLACED, which sorts to the END rather than the middle: a watch whose
//                 owner never said where it belongs must not silently wedge itself into the middle of
//                  somebody else's arc.
//  SEVERITY ORDER AND ARC ORDER ARE DIFFERENT ORDERS, and this is the distinction the faces kept
//   getting wrong.  The CELL has room for one line, so it wants the worst thing (Supervisor_speaking).
//    A LIST is a story of how the machine comes up, so it wants the arc, done rows and all
//     (Supervisor_lines).  Sorting a list by severity is what put the finished first step at the
//      bottom of the loading screen.
Supervisor_watch(w, key, sentence, kind, fn, subject, stage):
    if (!w) return null
    let watch = w.oai({ Watch: key })
    watch.sc.sentence = sentence
    watch.sc.kind = (kind === 'milestone') ? 'milestone' : 'standing'
    watch.sc.fn = fn
    if (stage) watch.sc.stage = '' + stage
    // REGISTRATION INDEX, on `.c` — the tiebreak inside a stage, so two watches on the same rung keep
    //  the order their owners registered them in rather than shuffling with the child store.  Runtime
    //   only: it is a render detail and has no business in a snap.
    if (!watch.c.i) { w.c.wn = (w.c.wn || 0) + 1; watch.c.i = w.c.wn }
    watch.c.subject = subject ?? null
    if (watch.c.up !== w) watch.c.up = w
    return watch

// Supervisor_stage — the named rungs of the arc, so a registrar picks a WORD and the numbers stay the
//  Supervisor's business.  Gaps of ten on purpose: a process that needs to sit between two of these
//   can, without anybody renumbering.  This list is the ONE place this file comes close to naming
//    subsystems, and it does not — these are stages of any machine coming up, and a process that
//     doesn't fit picks the nearest or passes nothing.
Supervisor_stage(name):
    if (name === 'self')   return 10      // who am I — an identity exists
    if (name === 'door')   return 20      // can anyone reach me — the relay, the transport
    if (name === 'share')  return 30      // have I got anything — music on the shelf
    if (name === 'friend') return 40      // is anyone there — a pier, a grant, a live peer
    if (name === 'sound')  return 50      // is it working — noise actually coming out
    if (name === 'story')  return 60      // the machine watching itself
    return 0

// Supervisor_notice — SOMETHING HAPPENED (the owner 2026-08-10: *"Supervisor should notice any
//  interesting thing happen"*).  The third kind of thing this file holds, and it is genuinely a third
//   kind, not a watch wearing a hat:
//    a WATCH is a standing question we re-ask every tick and can answer wrongly and then rightly;
//    a NOTICE is a moment that occurred, which is true forever and answers no question at all.
//   Trying to model "a friend just arrived" as a watch is what produces the posed heist: a latched
//    claim about a past event, re-read forever by a probe that cannot see the past.
//
// IT LIVES ENTIRELY ON `.c`, and that is a decision worth defending rather than a shortcut.  A notice
//  ring is by nature the churniest thing in the tree — a new row every time anything interesting
//   happens, each one carrying a wall clock — and in `sc` it would rewrite every downstream fixture
//    on every run forever.  Notices are for a human watching a live machine, which is exactly the
//     audience `.c` serves.  If a Book ever needs to gate on an event, the answer is a `%see`
//      assertion at the moment it happens, not a snapped ring: that is what assertions ARE.
//
// CAPPED, and dropped from the front: an unbounded ring on a long-lived tab is a leak with a nice
//  name.  Twelve is what a face can show without scrolling.
Supervisor_notice(w, sentence):
    if (!w || !sentence) return
    w.c.notices = w.c.notices || []
    // ONE IN A ROW ONLY: a caller on a per-tick seam that keeps noticing the same thing would fill
    //  the ring with one sentence and push out everything that actually happened.  A repeat that is
    //   genuinely a second occurrence bumps `n` instead, which is more informative anyway.
    let last = w.c.notices[w.c.notices.length - 1]
    if (last && last.sentence === sentence) { last.n = (last.n || 1) + 1; last.at = Date.now(); return }
    w.c.notices.push({ sentence: sentence, at: Date.now(), n: 1 })
    while (w.c.notices.length > 12) w.c.notices.shift()

// Supervisor_noticed — the ring, newest LAST (the order it happened in, which is the order it reads
//  in).  A face that wants newest-first reverses a copy; the model does not hold two orders.
Supervisor_noticed(w):
    if (!w) return []
    return w.c.notices || []

//#region dials — the OVERALL STATES, as particles
// A DIAL IS NOT A WATCH, and the difference is what it is for.  A watch answers *is this ok* in three
//  words and exists to go loud.  A dial answers *what is the state* — "2 sealed · 1 sealing", "14
//   playable from 2 friends" — and exists to be READ, including when everything is fine.
//
// WHY THEY HAVE TO BE PARTICLES (the owner 2026-08-10: *"I want it to contain the overall states like
//  'we have Pier', 'have remote music' — it needs some more reliable dials to read"*).  These facts
//   already existed — and that is precisely the defect.  "We have Pier" was computed inside
//    DoorFace.svelte; "we have remote music" was scattered across a deletion in Radio_open, a `by` key
//     on some Cards, and a name lookup.  Derived inside a face, used once, thrown away at the face
//      boundary.  A number computed in a `$derived` cannot be snapped, cannot be asserted by a Book,
//       cannot bump a version for another face, and cannot be compared between two tabs.  Making it a
//        particle buys all four at once, and that is the whole change.
//
// THE FIVE RULES, each already paid for in this repo — a dial that breaks one is worse than no dial:
//  1. A DIAL MAY NOT MUTATE.  Ra_stock_standing looked like a probe and deleted files two calls down.
//      Check the call tree, not the intent.
//  2. "NO" AND "DON'T KNOW" ARE DIFFERENT READINGS.  The FSA capability guards no-opped and answered,
//      disabling six subsystems while every readout stayed calm.  A dial that cannot say `unknown`
//       reports a broken sensor as good news.  Hence `state:'unknown'` is first-class, never folded.
//  3. A COMPOSITE TRUTH SHOWS ITS PARTS, NEVER AN AND.  The half-seal cost a live evening: a whole
//      %Pier holds BOTH grants, and collapsing that to one boolean made both ends read "merely slow".
//       Say "sealing — 1 of 2".  `state:'part'` exists so a face can show partial without inventing it.
//  4. IF IT MATTERS IT RIDES sc.  `pier.c.heard_at` is `.c`: it never snaps, so no Book can witness
//      it, and it resets on reload, so any "learns over time" reading of it never does.
//  5. A MONOTONE NUMBER IS NOT COVERAGE.  A high-water cursor read as healthy progress with three
//      transfer stalls under it.  Prefer "N of M, oldest stuck 4m" to a count that only climbs.
//
// Supervisor_dial — register one.  Same door as Supervisor_watch and the same law: the process that
//  owns the fact hands the dial over, and the Supervisor never learns what a Pier is.
Supervisor_dial(w, key, label, fn, subject, stage):
    if (!w) return null
    let dial = w.oai({ Dial: key })
    dial.sc.label = label
    dial.sc.fn = fn
    if (stage) dial.sc.stage = '' + stage
    if (!dial.c.i) { w.c.dn = (w.c.dn || 0) + 1; dial.c.i = w.c.dn }
    dial.c.subject = subject ?? null
    if (dial.c.up !== w) dial.c.up = w
    return dial

// Supervisor_read_dials — one pass.  Same resolve-by-name, same tolerance of a missing probe (the
//  ghost that owns it may simply not be loaded yet), same never-throw-into-the-boot rule as the watch
//   pass.  A dial has NO latch: every reading is fresh, because a state that stuck would be the exact
//    lie rule 2 is about.
Supervisor_read_dials(w):
    for (const dial of w.o({ Dial: 1 })) {
        // THE SAME CORPSE RULE THE WATCHES GOT (Supervisor_alive).  Leaving it off here would be the
        //  worse half of an asymmetry, not a smaller version of it: a torn-down run would fall silent
        //   in the watch list and go on announcing "listening alone" and "no remote music" from the
        //    dials, which are the rows a face shows when everything is FINE.  A dial is the state of a
        //     thing, and the state of a thing that no longer exists is not `no`, it is unknown.
        if (dial.c.subject && !this.Supervisor_alive(dial.c.subject)) {
            this.Supervisor_dial_stamp(dial, 'unknown', 'the world it read is gone — that run was torn down')
            if (!dial.sc.orphan) { dial.sc.orphan = 1; dial.bump() }
            continue
        }
        if (dial.sc.orphan) { delete dial.sc.orphan; dial.bump() }
        let fn = dial.sc.fn
        let probe = (fn && this[fn]) ? this[fn] : null
        if (!probe) { this.Supervisor_dial_stamp(dial, 'unknown', 'no probe named ' + (fn || '?')); continue }
        let got = null
        try { got = probe.call(this, dial.c.subject, w) } catch (er) { got = { state: 'unknown', reading: this.Supervisor_clean(er) } }
        this.Supervisor_dial_stamp(dial, this.Supervisor_dial_state(got), this.Supervisor_dial_reading(got))
    }

// Supervisor_dial_state — normalise to the four words.  `part` is not a convenience: it is rule 3
//  made unfakeable, so a face showing a half-seal cannot round it to yes or no.
Supervisor_dial_state(got):
    let s = (got && typeof got === 'object') ? got.state : got
    if (s === 'yes' || s === 'no' || s === 'part' || s === 'unknown') return s
    return 'unknown'

Supervisor_dial_reading(got):
    if (got && typeof got === 'object' && got.reading) return String(got.reading)
    return ''

// Supervisor_dial_stamp — write it, bump only on change (the sc-is-not-reactive law), and NOTICE a
//  state that turns.  A dial changing state is the definition of an interesting thing happening —
//   "we have a Pier now" is exactly the sentence the owner wanted the Supervisor to notice.
Supervisor_dial_stamp(dial, state, reading):
    let was = dial.sc.state
    let moved = 0
    if (dial.sc.state !== state) { dial.sc.state = state; moved = 1 }
    if (reading && dial.sc.reading !== reading) { dial.sc.reading = reading; moved = 1 }
    if (!reading && dial.sc.reading !== undefined) { delete dial.sc.reading; moved = 1 }
    if (moved) dial.bump()
    if (was && was !== state && dial.c.up) {
        let mark = this.Supervisor_dial_mark(state)
        let line = mark + ' ' + dial.sc.label + ' — ' + (reading || state)
        this.Supervisor_notice(dial.c.up, line)
        this.Supervisor_supply_trace(mark, dial.sc.Dial, line)
    }

Supervisor_dial_mark(state):
    if (state === 'yes') return '✓'
    if (state === 'part') return '◐'
    if (state === 'unknown') return '?'
    return '·'

// Supervisor_dials — the readings, in arc order, for any face.  Same contract as Supervisor_lines:
//  the model decides the order and the glyph, the face renders.
Supervisor_dials(w):
    if (!w) return []
    let rows = w.o({ Dial: 1 }).map(d => ({
        key: String(d.sc.Dial || ''),
        label: String(d.sc.label || ''),
        reading: String(d.sc.reading || ''),
        state: String(d.sc.state || 'unknown'),
        orphan: d.sc.orphan ? 1 : 0,
        mark: this.Supervisor_dial_mark(String(d.sc.state || 'unknown')),
        stage: d.sc.stage ? +d.sc.stage : 999,
        i: d.c.i || 0,
        fn: String(d.sc.fn || ''),
        where: this.Supervisor_where(d.c.subject),
    }))
    return rows.sort((a, b) => (a.stage - b.stage) || (a.i - b.i))
//#endregion

// Supervisor_where — WHICH WORLD a row is actually reading, as a short stable tag.  Found 2026-08-10
//  on the owner's two player tabs: every friend row read `no friend at all` / `nobody` while the radio
//   was audibly playing that friend's track and the crate held 17 of their records.  Nothing was
//    lying — the probes were reading a DIFFERENT world from the one the listener is in, and not one
//     field on the line said so, so the roster and the dump could disagree flatly and both look right.
//  `orphan` only catches the coarse case (the world's House is gone).  A world that is merely STALE —
//   still attached, superseded by a newer one of the same name — is invisible to it, and that is the
//    case that actually happened.  Two same-named worlds are told apart by their `self,est` stamp.
//  GENERIC ON PURPOSE, like everything else in this file: House name, the subject's own mainkey, the
//   birth stamp.  No subsystem is named, and a subject that is null (a claim about the machine rather
//    than about a run) reads empty rather than inventing a home for itself.
Supervisor_where(n):
    if (!n) return ''
    let key = this.Supervisor_mainkey(n)
    let val = key ? String(n.sc[key] || '') : ''
    let est = n.o ? String(n.o({ self: 1 })[0]?.sc?.est || '') : ''
    let H = n
    for (let hops = 0; hops < 64; hops++) {
        if (!H || H.top_House) break
        H = H.c ? H.c.up : null
    }
    let hk = H ? this.Supervisor_mainkey(H) : ''
    let hn = hk ? (hk + ':' + String(H.sc[hk] || '')) : '?'
    return hn + '/' + (key || '?') + (val ? ':' + val : '') + (est ? '#' + est.slice(-6) : '')

// Supervisor_mainkey — a particle's type is the FIRST key of its sc (CLAUDE.md's rule).  Local because
//  this file may not assume which House helpers a given boot has injected, and a watcher that throws
//   on a bare House is worse than no watcher.
Supervisor_mainkey(n):
    if (!n || !n.sc) return ''
    return Object.keys(n.sc)[0] || ''

// Supervisor_unwatch — a process standing down drops its own watch.  Transient scaffolding does not
//  belong in a snap once it has served: leave behind only the watches whose state is worth SEEING.
Supervisor_unwatch(w, key):
    if (!w) return
    for (const watch of w.o({ Watch: key })) w.drop(watch)

// Supervisor_cull_orphans — DROP every watch|dial whose subject world is no longer in the live tree
//  (the owner 2026-08-27: "each Book the runner does can leave state in the Supervisor").  The
//   roster lives on Mundo and OUTLIVES a run BY DESIGN — right for a session-scoped milestone (subject
//    null: the Butler's boot arc), wrong for a RUN-scoped watch a Book registered against its own
//     world, which becomes a corpse the moment auto_teardown_story drops H:Story.  Supervisor_alive
//      already DETECTS that corpse per tick (it is why that walk exists); this ACTS on it at the one
//       instant the cull is cheap and certain — teardown — turning the passive orphan-stamp into an
//        active sweep.  Called from auto_teardown_story right after the drop.
//  THE SCOPE FALLS OUT of Supervisor_alive, not from a tag: a null subject reads ALIVE (a boot
//   milestone survives), a detached run world reads dead (its watch is culled) — so this needs no
//    per-watch run-ownership mark, which is exactly the distinction the owner's "virtualise to
//     H%Story" instinct wants, achieved without moving the world.  A fresh o() snapshot per pass so a
//      drop never corrupts the live iteration (the req-sweep idiom).
Supervisor_cull_orphans(H):
    let w = this.Supervisor_w(H)
    if (!w) return 0
    let culled = 0
    for (const watch of w.o({ Watch: 1 }).slice()) {
        if (watch.c.subject && !this.Supervisor_alive(watch.c.subject)) { w.drop(watch); culled = culled + 1 }
    }
    for (const dial of w.o({ Dial: 1 }).slice()) {
        if (dial.c.subject && !this.Supervisor_alive(dial.c.subject)) { w.drop(dial); culled = culled + 1 }
    }
    if (culled) console.log('🧹 Supervisor culled ' + culled + ' orphaned watch|dial row(s) — a torn-down run left them behind')
    return culled

// Supervisor_expect — arm an EXPECTATION: a standing watch that is allowed `secs` to come true before
//  we give up on it.  This is the primitive the doc's title is about ("knowing when to give up"), and
//   it is what turns a reading into a decision.
//  EXPECTATION IS EVENT-DRIVEN, NEVER AMBIENT (the owner 2026-08-09).  We do not sit around hoping a
//   peer might appear; we expect one *because something just happened* — an invite was minted, which
//    is a QR that means "come here".  So the arming lives at the event, and a tab with no invite in
//     flight has no expectation and behaves exactly as it always did.  This is also the flaw in
//      asking `Radio_alone_why` to decide it: that function answers "who is around", and a stored
//       %Pier from weeks ago is not an expectation that anyone is coming.
//  RE-ARMING IS THE POINT: calling this again restarts the clock (a second invite means we are
//   hoping again).  A watch that has been given up on is re-armed the same way, so nothing has to
//    reason about whether the previous hope already expired.
//  THE ARMING CALLER SHOULD ALSO STAMP `sc.because` AND `sc.advice` — why we are hoping, and what to
//   tell a listener when we stop.  Both are the registrar's sentences (see Supervisor_line), set on
//    the returned watch the same way `because` already is; neither is a parameter here because a
//     seven-argument door is how a registration becomes a puzzle.
Supervisor_expect(w, key, sentence, fn, subject, secs, stage):
    if (!w) return null
    let watch = this.Supervisor_watch(w, key, sentence, 'standing', fn, subject, stage)
    if (!watch) return null
    // `wait` is the CONFIGURED patience and snaps (legible, stable, a number that never churns).
    //  The deadline is a WALL CLOCK and rides `.c` only — a timestamp in sc makes every fixture
    //   downstream churn on every run forever (the law Sounditron keeps its `ttf` on `.c` for).
    watch.sc.wait = '' + secs
    watch.c.deadline = Date.now() + secs * 1000
    watch.sc.patience = 'waiting'
    return watch

// Supervisor_patient — arm patience on a watch that is ALREADY REGISTERED, of any kind, and stamp the
//  sentence to say when it expires.  Supervisor_expect's sibling, and the two differ in the one way
//   that matters at the call site:
//    `Supervisor_expect` RE-ARMS.  It is called AT AN EVENT ("an invite was just minted"), and calling
//     it again means hoping again, so restarting the clock is the whole point.
//    this one DOES NOT.  It is called from a registration pass that re-runs every beat, so re-arming
//     would push the deadline forward on every tick and the patience would never expire — a clock
//      that resets faster than it runs is not a clock, and it would fail silently and permanently.
//  So the deadline is set ONCE and only re-armed after it has been cleared (which Supervisor_patience
//   does the moment the claim comes true).  `wait` and `advice` are refreshed every call, because
//    those are the registrar's current words and there is no clock in them.
//  A MILESTONE IS A FINE SUBJECT and that is deliberate: "this was supposed to have happened by now"
//   is exactly a milestone's failure mode, and Supervisor_read skips a MET one before grading, so an
//    arrival that lands early never gets graded against a clock it already beat.
Supervisor_patient(w, key, secs, advice):
    if (!w) return null
    let watch = w.o({ Watch: key })[0]
    if (!watch) return null
    if (watch.sc.wait !== '' + secs) { watch.sc.wait = '' + secs; watch.bump() }
    if (advice && watch.sc.advice !== advice) { watch.sc.advice = advice; watch.bump() }
    if (!watch.c.deadline && !watch.sc.met && watch.sc.verdict !== 'ok') watch.c.deadline = Date.now() + secs * 1000
    return watch

// Supervisor_hoping — are we still within an expectation's patience?  THE DECISION READS THE
//  DEADLINE, not `sc.patience`: the grade is only refreshed on the Supervisor's own tick, so a
//   caller asking between ticks would get a stale answer and give up late.  The sc grade is for the
//    snap and the face; the clock is for the ruling.
//  Answers 0 for a watch that never existed — no expectation means nothing to wait for, which is the
//   correct default and keeps every un-armed caller on its original behaviour.
Supervisor_hoping(w, key):
    if (!w) return 0
    let watch = w.o({ Watch: key })[0]
    if (!watch || !watch.c.deadline) return 0
    if (watch.sc.verdict === 'ok') return 0
    return Date.now() < watch.c.deadline ? 1 : 0

// Supervisor_given_up — the other side of the same clock, for a caller that wants to SAY so.
Supervisor_given_up(w, key):
    if (!w) return 0
    let watch = w.o({ Watch: key })[0]
    if (!watch || !watch.c.deadline) return 0
    if (watch.sc.verdict === 'ok') return 0
    return Date.now() >= watch.c.deadline ? 1 : 0

// Supervisor_patience — regrade one watch's hope against the clock.  Called from the read pass so the
//  snap and the face stay current; the rulings above never wait for it.
//  An expectation that comes TRUE disarms itself — deadline cleared, grade gone — so the row falls
//   quiet and a later re-arm starts from nothing rather than from a stale clock.
//  MOOT DISARMS TOO, and leaving it out made patience a ONE-SHOT on any standing health watch.  `moot`
//   is "nobody asked for this" (Supervisor_verdict) — a claim nobody asked for cannot be running out of
//    time, and the loud pass already skips it (:842).  But the deadline kept counting underneath, so the
//     sequence a listener actually produces — plays (ok) → track ends (moot) → next track starts and the
//      analyser is briefly behind (wrong) — arrived at that last step with a STALE `given-up` already
//       stamped, and the row went loud on the first bad reading with no grace at all.  That is the
//        `FAIL sound is coming out` the owner kept seeing on normal runs.  Disarming here means every
//         quiet stretch resets the hope clock, so the grace is real on every re-arm and not just the first.
Supervisor_patience(watch):
    if (!watch.sc.wait) return
    if (watch.sc.verdict === 'ok' || watch.sc.verdict === 'moot') {
        watch.c.deadline = null
        if (watch.sc.patience) { delete watch.sc.patience; watch.bump() }
        return
    }
    if (!watch.c.deadline) return
    let grade = Date.now() < watch.c.deadline ? 'waiting' : 'given-up'
    if (watch.sc.patience !== grade) { watch.sc.patience = grade; watch.bump() }

// Supervisor_because — WHY we are expecting this, as the arming caller stamped it.  A give-up needs a
//  reason or the sentence it produces is a guess: "nobody answered your invite" is a lie on a tab that
//   never minted one, and that exact lie was in the radio's mouth for every boot on a machine whose
//    friend simply wasn't up (the owner killed Lefto to show me).  The Supervisor doesn't interpret
//     it — it carries it, like the sentence.
Supervisor_because(w, key):
    if (!w) return ''
    return String(w.o({ Watch: key })[0]?.sc?.because || '')

// Supervisor_waiting — every expectation still inside its patience, soonest deadline first.  A READ,
//  for whoever wants to SHOW the waiting rather than decide on it (the Butler's whole content).
//  Reads the clock, not `sc.patience`, for the same reason Supervisor_hoping does: the grade only
//   moves on our own tick and a face polls faster than that.
Supervisor_waiting(w):
    if (!w) return []
    let now = Date.now()
    let out = w.o({ Watch: 1 }).filter(x => x.c.deadline && x.sc.verdict !== 'ok' && now < x.c.deadline)
    return out.sort((a, b) => a.c.deadline - b.c.deadline)

// Supervisor_outstanding — milestones not yet met: the work still to happen, in registration order.
//  NOT the same list as Supervisor_speaking (which is worst-first and drops anything still hoping):
//   this one is the checklist, and a checklist wants its own order and its done rows kept.
Supervisor_outstanding(w):
    if (!w) return []
    return w.o({ Watch: 1 }).filter(x => x.sc.kind === 'milestone' && !x.sc.met)

// Supervisor_arrival — DECLARE that this watch is THE ARRIVAL: the one milestone whose meeting means
//  the machine has finished coming up FOR A LISTENER (the owner 2026-08-10: *"the Butler is supposed
//   to carry you all the way, letting you know what's happening, until the Vyto glass is up and
//    running AND playing the thing you want"*).
//  WHY THE FLAG AND NOT A KEY THE FACE KNOWS.  The arrival screen may not name a subsystem any more
//   than this file may — a Butler that tested for `arrive.playing` would be the hand-written headline
//    again, one layer up, and a tab that registered a different arrival would hold forever.  So the
//     REGISTRAR declares which of its own claims is the finish line, and every face asks the model.
//  MORE THAN ONE IS ALLOWED and means ALL of them: two processes that each own half of what "up"
//   means should each say so rather than one of them guessing about the other.
Supervisor_arrival(w, key):
    if (!w) return null
    let watch = w.o({ Watch: key })[0]
    if (!watch) return null
    if (!watch.sc.arrival) { watch.sc.arrival = 1; watch.bump() }
    return watch

// Supervisor_arrived — THE FOUR ANSWERS, and the two middle ones are the whole of what an arrival
//  screen needs to know.
//   'none'    — nobody declared an arrival.  NOT "no": a Book, a daemon, a half-loaded tab has no
//                finish line at all.  It is also the reading of the FIRST SECONDS OF EVERY BOOT — the
//                 registrar mints the roster itself, so before it reaches its registration beat there
//                  is no arrival on the board — and a face that treats `none` as "there will never be
//                   one" lifts mid-boot.  That is the unknown-is-first-class rule (dial rule 2)
//                    applied to the arrival, and it has been got wrong three times in this repo.
//   'coming'  — declared, not yet met, and still inside its patience.  KEEP WAITING.
//   'gaveup'  — declared, not met, and the patience its registrar armed has run out.  Nothing further
//                is going to happen on its own.  This is NOT a fault and must not be shown as one: it
//                 is the machine settling for less (no friend answered; nothing started playing), and
//                  the row's `advice` is the registrar's sentence about what to do instead.
//   'arrived' — every declared arrival is met.
//  WHY GIVE-UP IS THE MODEL'S RULING AND NOT THE FACE'S.  A face that waits on an arrival needs an
//   answer to "is this ever coming?", and the only alternatives to asking here are a clock in the
//    face (which cannot tell SLOW from STUCK — §2) or a face that names `arrive.playing` (the
//     hand-written headline again).  Both were tried.  The registrar armed the patience, so the
//      registrar's clock is the one with the standing to expire.
Supervisor_arrived(w):
    // the WATCHES LIVE ON THE SUPERVISOR WORLD, whatever world the asker holds (2026-09-13: Screen_decide is
    //  called from here with w:Supervisor and from Sounditron's commission with w:Sounditron; the second
    //   found no rows → 'none' → "arrival", and the screen flapped arrival↔glass 100+ times an hour)
    let sw = this.Supervisor_w ? this.Supervisor_w(this) : null
    if (sw && (!w || !w.o({ Watch: 1 }).length)) { w = sw }
    if (!w) return 'none'
    let rows = w.o({ Watch: 1 }).filter(x => x.sc.arrival)
    if (!rows.length) return 'none'
    if (rows.every(x => x.sc.met || x.sc.verdict === 'ok')) return 'arrived'
    // ALL of the unmet ones must have expired.  Two registrars each owning half of "up" (which
    //  Supervisor_arrival explicitly allows) means one of them still hoping is still hoping.
    let unmet = rows.filter(x => !(x.sc.met || x.sc.verdict === 'ok'))
    if (unmet.every(x => x.c.deadline && !this.Supervisor_watch_waiting(x))) return 'gaveup'
    return 'coming'

// Supervisor_gaveup_advice — WHAT THE REGISTRAR SAID TO DO ABOUT IT, for whoever needs the give-up as
//  a SENTENCE rather than as the word 'gaveup'.  Same law as `Supervisor_because` two regions up: a
//   give-up needs a reason or the sentence it produces is a guess, and this file carries the registrar's
//    reason rather than inventing one.  (Written 2026-09-05 because a caller HAD invented one — see
//     Screen_decide's `gaveup` rung, which hardcoded "the invite did not finish — ask for a fresh QR"
//      onto every give-up, invite or not.  That is the exact lie this rule exists to forbid, one layer up.)
//  The FIRST unmet arrival's advice, not a join of all of them: `Supervisor_arrival` allows two
//   registrars, but a one-line reason wants one voice, and the full set is already on `Supervisor_lines`.
Supervisor_gaveup_advice(w):
    if (!w) return ''
    let rows = w.o({ Watch: 1 }).filter(x => x.sc.arrival && !(x.sc.met || x.sc.verdict === 'ok') && x.sc.advice)
    return rows.length ? String(rows[0].sc.advice) : ''
//#endregion

//#region prefs — a listener's own small choice, and it must SURVIVE A RELOAD
// The owner 2026-08-10 asked the Butler for *"one semi-hidden persistent-state toggle, like we used
//  to have, quit_fullscreen or so"*.  Two halves, and both are load-bearing:
//   A PARTICLE, not a component `$state` — a value derived inside a face is used once and thrown away
//    at the face boundary: it cannot be snapped, asserted by a Book, bumped for another face, or
//     compared between two tabs (the whole argument the dial region makes at length).
//   AND STASHED, because the C tree on Mundo does not outlive a reload.  `H.imem(...)` is the repo's
//    standing persistence (Dexie-backed `H.stashed`) and is exactly what the old `quit_fullscreen`
//     used (Cytoscape.svelte's `uimem.get('quit_fullscreen')`).  So: the stash is the memory and the
//      particle is the legible copy of it, minted from the stash the first time it is asked for.
// OFF COSTS NO ROW.  A pref that is off mints no particle and writes no snap line — a snapped boolean
//  rides as 1 or ABSENT, and the same discipline keeps the stash free of uninteresting defaults
//   (`i_actions_to_c` deletes a key that equals its default for this reason).  It also means a Book
//    that never touches a pref sees no new furniture in its fixture.
Supervisor_pref(w, key):
    if (!w) return 0
    let pref = w.o({ Pref: key })[0]
    if (pref) return pref.sc.on ? 1 : 0
    let mem = this.Supervisor_prefmem()
    let on = mem ? mem.get(key) : null
    if (!on) return 0
    // a RESTORE, not an event (the owner 2026-08-24 "less of a pile"): the stash re-materialising
    //  the particle at boot minted "⚑ guts — on" into the notice ring every session, 0s old and
    //   forever news.  Only a real flip is history — quiet=1 here.
    this.Supervisor_pref_set(w, key, 1, 1)
    return 1

// Supervisor_pref_set — write both halves, particle and stash, in one place so they cannot drift.
//  `quiet` suppresses the notice for the boot-restore path only; every human flip stays history.
Supervisor_pref_set(w, key, on, quiet):
    if (!w) return 0
    let pref = w.oai({ Pref: key })
    if (pref.c.up !== w) pref.c.up = w
    if (on && !pref.sc.on) pref.sc.on = 1
    if (!on && pref.sc.on !== undefined) delete pref.sc.on
    pref.bump()
    let mem = this.Supervisor_prefmem()
    if (mem) mem.set(key, on ? 1 : 0)
    if (!quiet) this.Supervisor_notice(w, (on ? '⚑ ' : '⚐ ') + key + ' — ' + (on ? 'on' : 'off'))
    return on ? 1 : 0

// Supervisor_prefmem — the stash burrow, on the TOP House because that is the one House that outlives
//  every run on this tab (the same reason the roster itself stands on Mundo).  Null wherever `imem`
//   is not there — a headless boot persists nothing and must not throw about it.
Supervisor_prefmem():
    let M = this.top_House ? this.top_House() : null
    return (M && M.imem) ? M.imem('Supervisor') : null
//#endregion

//#region the reading
// Supervisor_read — one pass over the roster.  Resolve each probe BY NAME off the House and call it.
//  An unresolvable name reads `unknown`, never a throw: the ghost that owns the probe may simply not
//   be loaded yet on this tab (the Creduler loads the spine over several beats), and a watcher that
//    crashes the boot it is watching is worse than no watcher.  `unknown` is a real third answer and
//     is deliberately NOT folded in with wrong — "I could not look" and "I looked and it is broken"
//      are different sentences, and the day they get conflated is the day the roster stops meaning
//       anything.
Supervisor_read(w):
    for (const watch of w.o({ Watch: 1 })) {
        // a met milestone is DONE — never re-read.  This is the once-noticed latch, and it is also
        //  what keeps the pass cheap as the roster grows: finished work costs nothing.
        if (watch.sc.kind === 'milestone' && watch.sc.met) continue
        // …AND A WATCH WHOSE WORLD HAS BEEN DISMANTLED SAYS SO, rather than reporting the absence of
        //  that world as a fault (2026-08-10, measured on a live runner: `release` tears H:Story down
        //   and `sound.glass` flipped ✓ → "no A:Vyto in any of 1 House(s)", amiss 0 → 1).  The roster
        //    stands on MUNDO and OUTLIVES the Book that filled it — that is the whole reason it can
        //     say "the run died" — but the same property means every Book watch keeps being re-read
        //      against a corpse afterwards, and each probe dutifully reports what it cannot find.  On
        //       a listener's tab that is the diagnostic cell appearing over their music to announce
        //        that the glass is missing, because a run they never asked about finished.
        //  UNKNOWN, NOT WRONG, and skipped by Supervisor_speaking: nothing here is faulty, we have
        //   simply lost our vantage.  It is the unknown-is-first-class rule at the level of the
        //    subject rather than the reading.
        //  THIS IS NOT THE PERSISTENCE RULING.  Whether a torn-down Book's watches should be DROPPED
        //   (the `eternal` flag + a Supervisor_teardown hook) is the owner's call and is untouched;
        //    this only stops the roster stating facts about a world that is gone.
        if (watch.c.subject && !this.Supervisor_alive(watch.c.subject)) {
            this.Supervisor_stamp(watch, 'unknown', 'the world it watched is gone — that run was torn down')
            if (!watch.sc.orphan) { watch.sc.orphan = 1; watch.bump() }
            continue
        }
        if (watch.sc.orphan) { delete watch.sc.orphan; watch.bump() }
        let fn = watch.sc.fn
        let probe = (fn && this[fn]) ? this[fn] : null
        if (!probe) {
            this.Supervisor_stamp(watch, 'unknown', 'no probe named ' + (fn || '?') + ' on this House')
            continue
        }
        let got = null
        // the probe runs in the watched process's own code, on a tick it does not own — a throw
        //  there must land HERE as a reading, not as a broken House pass.
        //  The watch itself rides third, for a probe that reads its own row (Ground.g Ground_arrive_probe: one probe, many rows).
        try { got = probe.call(this, watch.c.subject, w, watch) } catch (er) { got = { verdict: 'unknown', note: this.Supervisor_clean(er) } }
        this.Supervisor_stamp(watch, this.Supervisor_verdict(got), this.Supervisor_note(got))
        this.Supervisor_patience(watch)
    }

// Supervisor_alive — is a watch's SUBJECT still part of the LIVE House tree, or is it a corpse?
//  `auto_teardown_story` ends a run with `H.drop(existing)` — the Story House leaves Mundo and every
//   world under it goes with it, while the watches that named those worlds carry on standing on Mundo
//    holding refs to them.  A ref does not know it has been detached, which is exactly why nothing
//     noticed this for as long as it has existed.
//  IT WALKS UP AND ASKS THE TREE, rather than trusting `top_House()` on the way: a dropped House can
//   still answer that question from a stale link, and the only authority on what is attached is what
//    Mundo can actually SEE.  Two levels of nesting is what the repo has (H:Story, H:LeafFarm & co.
//     sit directly under Mundo) and one spare level is cheap insurance.
//  IT FAILS SAFE, and that is the load-bearing property.  The only answer that accuses is "I climbed
//   to a House and that House is not in the live tree".  A chain that ends without reaching a House
//    at all, a missing top House, an unfamiliar topology — every one of those reads ALIVE, exactly as
//     today.  Getting this wrong in the other direction would orphan the whole roster in one tick and
//      silence every watch on the machine, which is a far worse failure than the one it fixes.
Supervisor_alive(subject):
    if (!subject) return 1
    let M = this.top_House ? this.top_House() : null
    if (!M) return 1
    let live = [M]
    for (const H1 of M.o({ H: 1 }) ?? []) {
        live.push(H1)
        for (const H2 of H1.o({ H: 1 }) ?? []) live.push(H2)
    }
    let n = subject
    for (let hops = 0; hops < 64; hops++) {
        if (!n) return 1
        for (const H of live) { if (n === H) return 1 }
        if (n.top_House) return 0
        n = n.c ? n.c.up : null
    }
    return 1

// Supervisor_verdict — normalise whatever a probe handed back to one of the three words.  A probe
//  may return the bare word, or {verdict}, or a plain truthy|falsy for the simple case; anything
//   unrecognised is `unknown` rather than a guess, so a sloppy probe degrades to "I could not look"
//    instead of quietly asserting health.
// THE FOURTH VERDICT — `moot`: the claim does not apply right now, because nobody is asking for the
//  thing it is about.  Found by the owner 2026-08-10, reading his own arc:
//      ✓ sound is actually coming out — the analyser hears it
//        nothing playing
//   which is a straight contradiction, and it is the HUD failure this file keeps naming: a row whose
//    mark disagrees with its own note teaches a person to stop believing every other row too.
//  IT EXISTS BECAUSE ok WAS DOING TWO JOBS.  `Sounditron_probe_sound` graded silence `ok` for a good
//   reason — an idle tab making no noise is not a FAULT, and grading it `wrong` would make the cell
//    shout on every quiet page.  But "not a fault" and "true" are different answers, and collapsing
//     them is dial rule 2 (`no` and `don't know` are different readings) with a third case nobody had
//      written down: NOTHING WAS ASKED FOR.  Same shape as `Sounditron_probe_glass`'s vacuous pass.
//  IT IS NOT AMISS AND IT IS NOT DONE.  It stays off `Supervisor_speaking` (nothing is wrong), never
//   latches a milestone (nothing came true), and never counts toward an arrival.  It is the quietest
//    thing on the roster, which is exactly what an unasked question deserves.
Supervisor_verdict(got):
    if (got === null || got === undefined) return 'unknown'
    let v = (typeof got === 'object') ? got.verdict : got
    if (v === 'ok' || v === 'wrong' || v === 'unknown' || v === 'moot') return v
    if (typeof got === 'object') return 'unknown'
    return v ? 'ok' : 'wrong'

// Supervisor_note — the optional detail beside the verdict ('rms 0.0001', 'no AudioContext').  Kept
//  separate from the sentence: the sentence is the stable claim a Book asserts, the note is this
//   pass's evidence and changes constantly.  Folding them would make every fixture churn.
Supervisor_note(got):
    if (got && typeof got === 'object' && got.note) return String(got.note)
    return ''

// Supervisor_stamp — write the reading onto the watch.  A snapped boolean rides as 1 or ABSENT, so
//  an empty note DROPS its key rather than writing '' — an absent key reads as "nothing to say" in
//   every snap, which is exactly true.  (Radio.g's `delete radio.sc.note` is the standing idiom for
//    this; C.replace() is an async transaction over CHILDREN, not a key-delete.)
// A WRITE TO sc IS INVISIBLE UNTIL SOMETHING BUMPS (2026-08-10, the owner: *"that sounds like
//  reactivity problems"* — it was, twice over).  `sc` is a PLAIN object on TheC; only `version`
//   (X.serial_i) is $state.  So every face reading watch.sc.verdict saw the value it had the pass the
//    row was CREATED and never moved again — a supervisor that reads the world every tick and shows
//     you a photograph of its first one.  Radio.g's `radio.sc.note = note; radio.bump()` is the
//      standing idiom and it is not decoration.
//  BUMP ONLY ON CHANGE, though: this runs per watch per tick, and an unconditional bump would put the
//   whole roster in every reactive consumer's dependency churn forever — the version line is how the
//    graph decides what is worth redrawing, and a supervisor that costs more than it watches has
//     failed differently.  Silence when nothing moved is the same discipline as Supervisor_speaking.
Supervisor_stamp(watch, verdict, note):
    let was = watch.sc.verdict
    let moved = 0
    if (watch.sc.verdict !== verdict) { watch.sc.verdict = verdict; moved = 1 }
    if (note && watch.sc.note !== note) { watch.sc.note = note; moved = 1 }
    if (!note && watch.sc.note !== undefined) { delete watch.sc.note; moved = 1 }
    // the latch: a milestone that has ONCE read ok is met forever.  Standing watches never latch —
    //  they are re-read every pass and are free to go wrong again, which is the whole distinction.
    if (verdict === 'ok' && watch.sc.kind === 'milestone' && !watch.sc.met) { watch.sc.met = 1; moved = 1 }
    if (moved) watch.bump()
    // THE WATERFALL, two clocks per watch, both `.c` and both write-once.
    //  `seen`  — the first time anybody READ this claim.  Not the same as registration: a watch whose
    //             probe is not loaded yet reads `unknown` for a while, and the gap between the two is
    //              the spine still arriving.
    //  `won`   — the first time it came TRUE.  Write-once ON PURPOSE for a standing watch too: we want
    //             "how long did this machine take to work", not "when did it last flap".  A watch that
    //              goes wrong again keeps its original win, and the ring already carries the flapping.
    //  Together they are the efficiency ledger the roster could not produce: which leg of a boot is
    //   slow, on a real tab, boot after boot.  Reading them costs nothing — they are two integers.
    if (!watch.c.seen) watch.c.seen = Date.now()
    if (!watch.c.won && (watch.sc.met || verdict === 'ok')) watch.c.won = Date.now()
    // NOTICE THE TURN, not the state.  This is where "notice any interesting thing happen" gets to be
    //  general instead of a list of call sites somebody has to remember to add to: every registered
    //   watch that CHANGES ITS MIND is interesting, by construction, and nothing has to opt in.  A
    //    watch that reads the same thing forever — the healthy majority — says nothing, ever.
    //  `was` is the verdict before this pass; an undefined `was` is the FIRST read of a fresh watch,
    //   which is a registration and not an event, so it is silent.
    if (was && was !== verdict) this.Supervisor_turned(watch, verdict)

// Supervisor_turned — phrase one change of mind.  The sentence is the watch's own claim, so the ring
//  reads as a story of the machine rather than as a log: "✓ this machine is on the relay …" then
//   "✗ there is music in your share …".  The mark carries which way it turned.
Supervisor_turned(watch, verdict):
    let w = watch.c.up
    if (!w) return
    let mark = (verdict === 'ok') ? '✓' : (verdict === 'unknown' ? '?' : '✗')
    let line = mark + ' ' + watch.sc.sentence
    this.Supervisor_notice(w, line)
    this.Supervisor_supply_trace(mark, watch.sc.Watch, line)

// Supervisor_supply_trace — ALSO land every turn on the SUPPLY PIPELINE ring (the owner 2026-08-10:
//  *"please add Supervisor state changes to the trace"*), which `runner_ask world` already renders as
//   a delta timeline — dial → open → supply-start → … → first-sound.  A watch flipping mid-gap is
//    exactly the fact that timeline is missing: today it shows the pipe run dry with no visible cause,
//     and "swarm.station went ✗" or "radio.shelf went ✓" sitting in the SAME feed at the SAME
//      millisecond is what turns a mystery gap into an attributed one.
//  Radio.g owns this ring (Radio_trace, top-House `.c.supply_trace`) and the Supervisor must stay
//   blind to what Radio is — so this is the standing cross-ghost idiom every other caller already
//    uses (Repli.g, Swarm.g): `typeof this.Radio_trace === 'function'`, silently absent on a world
//     with no Radio loaded (a bare Book, a daemon), never a throw.
Supervisor_supply_trace(mark, key, sentence):
    if (typeof this.Radio_trace !== 'function') return
    try { this.Radio_trace(null, { ev: 'supervisor', mark: mark, key: String(key || ''), say: this.Radio_clean ? this.Radio_clean(sentence) : sentence }) } catch (er) {}

// Supervisor_clean — an error down to one short scalar line.  No newlines (they break a snap line),
//  no object (fatal in sc).
Supervisor_clean(er):
    let s = (er && er.message) ? er.message : String(er)
    return s.split('\n')[0].slice(0, 120)
//#endregion

//#region what it says — quiet when healthy
// Supervisor_speaking — the watches worth a human's attention RIGHT NOW, worst first.  This is the
//  quiet-when-healthy rule made concrete, and it is a READ so any face can use it:
//    • a standing watch reading wrong        — something is broken now
//    • a milestone not yet met               — outstanding work, the thing to be talked through
//    • anything reading unknown              — a blind spot, which is its own kind of wrong
//    • a met milestone, or a standing ok     — SILENT.  It has nothing to add.
//  A rank of idle HUDs each saying nothing at full volume is the thing this replaces (the owner:
//   "I want a sanity check that speaks up when something is actually wrong").
Supervisor_speaking(w):
    if (!w) return []
    let out = []
    for (const watch of w.o({ Watch: 1 })) {
        if (watch.sc.kind === 'milestone' && watch.sc.met) continue
        if (watch.sc.verdict === 'ok') continue
        // NOTHING WAS ASKED FOR, so nothing can be wrong — see Supervisor_verdict's `moot`.
        if (watch.sc.verdict === 'moot') continue
        // AN ORPHAN IS NOT A FAULT — its world was dismantled (see Supervisor_alive).  It stays on the
        //  roster and stays legible in the panel, but it may not be LOUD: shouting about a run that
        //   finished is how the cell became permanent furniture on a tab where nothing is wrong.
        if (watch.sc.orphan) continue
        // STILL HOPING IS NOT YET A FAULT.  An armed expectation inside its patience is the normal
        //  middle of an arc someone just started — the invite QR is on screen and we are counting to
        //   five.  Speaking here would make the cell shout during the exact seconds the thing is
        //    working, which is the HUD failure wearing a new hat.  It speaks when we GIVE UP.
        if (watch.sc.patience === 'waiting') continue
        out.push(watch)
    }
    return out.sort((a, b) => this.Supervisor_rank(a) - this.Supervisor_rank(b))

// Supervisor_amiss — the watches that are actually WRONG, as against merely NOT YET.  A narrower
//  reading than Supervisor_speaking, and the distinction earns its keep the moment a surface has to
//   decide whether to EXIST (2026-08-10, the owner on the Vyto cell: *"perhaps not even there if
//    nothing is out of line"*).
//  `speaking` is everything worth SAYING, outstanding milestones included — right for a loading
//   screen, whose whole subject is work that has not happened yet.  But an unmet milestone is not a
//    fault: on a tab with no friends, `sound.grant`/`sound.shelf`/`sound.pulled` are unmet forever
//     and nothing is wrong at all, and a cell keyed on `speaking` would therefore be permanent on
//      exactly the machine it was supposed to leave alone.
//  SO: a STANDING watch reading wrong (something is broken now), or ANY watch reading unknown (a
//   blind spot, which is its own kind of wrong — "I could not look" must never read as fine).  That
//    is Supervisor_rank's 0 and 3; rank 1, a milestone not yet met, is deliberately not here.
//  The model draws this line, not a face, for the reason the whole Supervisor_lines header gives:
//   two copies of one judgement is how a face starts lying.
Supervisor_amiss(w):
    if (!w) return []
    return this.Supervisor_speaking(w).filter(x => this.Supervisor_rank(x) === 0 || this.Supervisor_rank(x) === 3)

// Supervisor_rank — the order things get said in.  A standing thing that is WRONG outranks
//  everything: it is happening now, to a user who is presumably staring at it.  Outstanding
//   milestones come next (work to do), blind spots last (nothing is known to be wrong).
Supervisor_rank(watch):
    if (watch.sc.verdict === 'moot') return 4
    if (watch.sc.verdict === 'wrong' && watch.sc.kind !== 'milestone') return 0
    if (watch.sc.verdict === 'wrong') return 1
    if (watch.sc.verdict === 'unknown') return 3
    return 2

// Supervisor_say — keep the ONE summary row current.  Its `say` is what a glance costs: either
//  everything is well, or the single loudest thing that is not.  Counts ride beside it so a face can
//   show "and 3 more" without walking the roster itself.
Supervisor_say(w):
    let row = w.o({ Supervisor: 1 })[0] || w.i({ Supervisor: 'watching' })
    let all = w.o({ Watch: 1 })
    let loud = this.Supervisor_speaking(w)
    // the ordered list rides `.c` — refs, never encoded, so the roster costs the snap nothing beyond
    //  the rows themselves.  A face reads THIS rather than re-deriving the order, so the model stays
    //   the one authority on what is worth saying and in what order.  A `.c` write is invisible to
    //    reactivity by construction, which is fine — the sc writes below are what move the version,
    //     and they move on exactly the passes this list is worth re-reading.
    row.c.speaking = loud
    row.c.lines = this.Supervisor_lines(w)
    // ALREADY FLATTENED, MARKED AND TONED, for the cell.  `speaking` above is raw %Watch particles and
    //  a face reading those has to decide the glyph and the colour itself — which SupervisorFace was
    //   doing, with its own mark()/tone() pair, while its header claimed to be dumb on purpose.  That
    //    is the second-opinion drift Supervisor_lines was written to end, sitting in the one surface
    //     whose whole job is to be trusted at a glance.
    row.c.amiss_lines = this.Supervisor_amiss(w).map(x => this.Supervisor_line(x))
    // WHAT WE ARE WAITING FOR IS WORTH SAYING (the owner 2026-08-10: *"it should be talking about a
    //  Pier coming online while we're waiting for it"*).  The quiet-when-healthy rule was reading too
    //   broadly: a watch inside its patience is not a FAULT — it stays out of `loud`, so the cell
    //    doesn't swell or redden — but it is the single most interesting thing happening on the
    //     machine at that moment, and going silent through it left the listener watching nothing
    //      happen.  So: faults first, then the wait, then all-well.
    //  NO COUNTDOWN IN `say`.  A number that changes every second is a key that churns every
    //   downstream fixture forever (the law the deadline rides `.c` for).  The sentence is stable for
    //    the whole wait; a face wanting the seconds reads `left` off Supervisor_lines and polls.
    let waits = this.Supervisor_waiting(w)
    // one clause, not two (the owner 2026-08-24 "less of a pile"): this sentence heads the panel on
    //  every idle dev tab, and "nothing is registered — nothing is watched" said its nothing twice.
    let say = 'no watches registered yet'
    if (all.length && !loud.length) say = 'all ' + all.length + ' well'
    if (waits.length && !loud.length) say = '⋯ ' + waits[0].sc.sentence
    if (loud.length) say = this.Supervisor_mark(loud[0]) + ' ' + loud[0].sc.sentence + (loud[0].sc.note ? ' — ' + loud[0].sc.note : '')
    this.Supervisor_summary(row, say, '' + all.length, loud.length, this.Supervisor_amiss(w).length)

// Supervisor_summary — the ONE writer of the summary row, so the bump is in one place and cannot be
//  forgotten by the next branch somebody adds.  Same change-only discipline as Supervisor_stamp: this
//   runs every tick, and the summary is the most-watched row in the tree.
// `amiss` rides beside `loud` rather than replacing it, because they answer different questions and
//  different surfaces need different ones: `loud` is "how much is worth saying" (the Butler's arc,
//   the cell's dose) and `amiss` is "is anything actually wrong" (whether a cell should exist at all).
//   Both snap as a count or ABSENT, never 0 — a snapped boolean rides as 1 or absent, and a count
//    behaves the same way here so a healthy row carries neither key.
Supervisor_summary(row, say, watches, loud, amiss):
    let moved = 0
    if (row.sc.say !== say) { row.sc.say = say; moved = 1 }
    if (row.sc.watches !== watches) { row.sc.watches = watches; moved = 1 }
    if (loud && row.sc.loud !== '' + loud) { row.sc.loud = '' + loud; moved = 1 }
    if (!loud && row.sc.loud !== undefined) { delete row.sc.loud; moved = 1 }
    if (amiss && row.sc.amiss !== '' + amiss) { row.sc.amiss = '' + amiss; moved = 1 }
    if (!amiss && row.sc.amiss !== undefined) { delete row.sc.amiss; moved = 1 }
    if (moved) row.bump()

// Supervisor_mark — the one glyph in front of the sentence.  ✓ it holds · ⋯ we are still hoping ·
//  ✗ it is broken · ○ it has not happened yet · ? nobody could look.
Supervisor_mark(watch):
    if (watch.sc.met || watch.sc.verdict === 'ok') return '✓'
    // MOOT BEFORE PATIENCE: an unasked question is not a wait, and drawing it as one ("⋯ sound is
    //  actually coming out") would put a spinner on a row nothing is working towards.
    if (watch.sc.verdict === 'moot') return '–'
    if (this.Supervisor_watch_waiting(watch)) return '⋯'
    if (watch.sc.verdict === 'wrong' && watch.sc.kind === 'milestone') return '○'
    if (watch.sc.verdict === 'wrong') return '✗'
    if (watch.sc.verdict === 'unknown') return '?'
    return '○'

// Supervisor_tone — the mood of a row, as a WORD, so a face styles it without re-deciding it.  Five
//  words, one per mark, and a face that wants a sixth colour is a face that has started judging.
Supervisor_tone(watch):
    if (watch.sc.met || watch.sc.verdict === 'ok') return 'good'
    if (watch.sc.verdict === 'moot') return 'moot'
    if (this.Supervisor_watch_waiting(watch)) return 'waiting'
    if (watch.sc.verdict === 'wrong' && watch.sc.kind === 'milestone') return 'todo'
    if (watch.sc.verdict === 'wrong') return 'bad'
    return 'blind'

// Supervisor_watch_waiting — is THIS watch still inside its patience?  Off the clock, not off the
//  grade, for the reason Supervisor_hoping gives: the grade only moves on our tick and a face polls
//   faster than we do.
Supervisor_watch_waiting(watch):
    if (!watch.c.deadline) return 0
    if (watch.sc.verdict === 'ok') return 0
    return Date.now() < watch.c.deadline ? 1 : 0

// Supervisor_lines — THE ONE READING EVERY FACE RENDERS, in ARC order (stage, then registration).
//
// WHY THIS EXISTS, and it is the answer to *"is all this being architected nice? I imagine it could
//  all end up light spaghetti"* (the owner, 2026-08-10) — yes, it was starting to.  Three faces had
//   each grown their OWN copy of this judgement: the panel had its own rank|mark|tone, the Butler its
//    own filters, the model its own again.  Three opinions about which row is worst and what glyph it
//     wears, drifting apart one edit at a time.  Radio.g already carries the sentence for this exact
//      disease — *"two copies of one judgement is how a face starts lying"* — and it was written after
//       a page told a listener the opposite of the truth for the same reason.
// So: the MODEL judges, the FACES render.  A face may choose what to SHOW (the cell takes one row,
//  the Butler takes the unfinished ones, the panel takes everything) and how it LOOKS.  It may not
//   decide what a row means.  Anything a face needs to know is a field here — and if it isn't, the
//    fix is a field here, not a second opinion over there.
// Everything on `.c`: this is a per-render read of live state, it holds refs, and it must cost the
//  snap nothing.
Supervisor_lines(w):
    if (!w) return []
    let rows = w.o({ Watch: 1 }).map(x => this.Supervisor_line(x))
    return rows.sort((a, b) => (a.stage - b.stage) || (a.i - b.i))

// Supervisor_line — one watch, flattened into everything any face could want from it.  `left` is the
//  live countdown and is deliberately computed HERE rather than snapped: a per-second number in sc
//   would churn every downstream fixture forever, which is the same law the deadline rides `.c` for.
//  `advice` is WHAT TO TELL A LISTENER once we have given up on this claim, and it is the registrar's
//   sentence, never ours (the owner 2026-08-10: the Butler *"should also explain clearly that no
//    friend is online and you can play local music instead"*).  It rides beside `because` and for the
//     same reason: only the process that armed the expectation knows what a listener could do
//      instead, and a Supervisor that guessed would be inventing advice about subsystems it must stay
//       blind to.  Absent is the common case and means "nothing useful to suggest" — a face shows
//        nothing rather than filling the silence.
//  `gaveup` is the ruling a face would otherwise re-derive from patience + the clock, which is the
//   second-opinion drift Supervisor_lines exists to stop.
Supervisor_line(watch):
    let waiting = this.Supervisor_watch_waiting(watch)
    let w = watch.c.up
    return {
        // THE TWO CLOCKS, in ms from page start (Supervisor_zero).  `won` is the one to read: it is
        //  how long this machine took to make this claim true, on this boot, on this tab.  0 means we
        //   cannot say — never "instant" — so a face shows nothing rather than a false zero.
        seen: this.Supervisor_since(w, watch.c.seen),
        won: this.Supervisor_since(w, watch.c.won),
        // `orphan` — the world this watch named has been torn down.  A face that shows it can say so
        //  ("that run has finished") instead of drawing a blank unknown, and the panel can grey it.
        orphan: watch.sc.orphan ? 1 : 0,
        gaveup: (!waiting && watch.sc.patience === 'given-up' && watch.sc.verdict !== 'ok') ? 1 : 0,
        advice: String(watch.sc.advice || ''),
        // `remedy` — the KIND of way out, one word, set by the registrar beside `advice` (2026-08-11).
        //  A give-up screen has to choose a CONTROL, and the only alternatives were to draw the same
        //   blunt one for every failure or to parse the advice sentence for keywords — the second
        //    opinion §10.3 forbids.  So the registrar, which already knows why it gave up, names the
        //     remedy: 'gesture' ⇒ any tap cures it, so offer a start button (pressing it IS the cure)
        //      rather than a reload, which throws the session away to achieve the same tap.
        remedy: String(watch.sc.remedy || ''),
        arrival: watch.sc.arrival ? 1 : 0,
        key: String(watch.sc.Watch || ''),
        sentence: String(watch.sc.sentence || ''),
        note: String(watch.sc.note || ''),
        mark: this.Supervisor_mark(watch),
        tone: this.Supervisor_tone(watch),
        // UNPLACED SORTS LAST (999), not middle — see Supervisor_watch's `stage` note.
        stage: watch.sc.stage ? +watch.sc.stage : 999,
        i: watch.c.i || 0,
        kind: String(watch.sc.kind || ''),
        met: watch.sc.met ? 1 : 0,
        done: (watch.sc.met || watch.sc.verdict === 'ok') ? 1 : 0,
        waiting: waiting,
        left: waiting ? Math.max(0, Math.ceil((watch.c.deadline - Date.now()) / 1000)) : 0,
        because: String(watch.sc.because || ''),
        fn: String(watch.sc.fn || ''),
        // WHICH WORLD THIS ROW READ (Supervisor_where).  Beside `orphan`, not instead of it: orphan is
        //  "the world is gone", `where` is "the world is not the one you are looking at".
        where: this.Supervisor_where(watch.c.subject),
    }

//#region the report that travels — POST to /log, and the give-up ladder for a door that says no
// WHY THIS LIVES IN THE SUPERVISOR.  Sending is an ACT, and everywhere else this file is a watcher.
//  It belongs here anyway because the hard half is not the POST, it is knowing WHEN TO STOP: a 404
//   means stop forever, a 403 means stop and say why, a 500 means back off and try again.  That is
//    exactly §6's give-up ladder, and this file is the one that owns a clock and a patience.
//
// WHAT IT MAY NOT CARRY — read this before widening the payload.  §10.3 leaves ONE question to the
//  owner: *is the ban on provenance a privacy property or an implementation convenience?*  Until that
//   is answered, a report that named a friend, a pub, a track or a path would be ANSWERING IT — a
//    privacy decision arriving disguised as a telemetry feature, which §10.3 explicitly warns
//     against.  So the payload is COUNTS AND VERDICTS ONLY.  Widening it is not a tidy-up; it is the
//      owner's ruling, and `HeistTesting.g:635` is the fixture that goes red when it is made.
//
// IDENTITY: per-BOOT only.  Enough to group one session's reports together, gone on reload — no
//  identifier follows a person across sessions, so aggregating never becomes tracking by accident.
//
// IT RIDES THE RAIL THAT ALREADY EXISTS.  `/log` is NOT part of this app: it is leproxy's
//  handle_path in front of the perl tyrant-logger (docker-compose.prod.yml), PROD ONLY, and
//   `Cred_report_wild` (Auto.svelte) has been posting Book outcomes to it for a while.  So this
//    reporter matches that contract exactly rather than inventing a second one:
//      · newline-joined JSON LINES, not a JSON object — the batch format the perl logger expects
//      · `?stream=<name>-<self8>` — its own stream, so health never muddles Book outcomes
//      · SKIPPED ON LOCALHOST, because there is no /log there and a dev tab would 404-spam
//   An earlier draft of this shipped a `+server.ts` at `/log` and a JSON-object body.  Both were
//    wrong: the route SHADOWED a real service (harmless while leproxy peels the path first, a
//     telemetry-stealing bug the day it does not), and the body was a format nothing there parses.
//      Two copies of one judgement is how a face starts lying — the same law that keeps
//       `Radio_alone_why` single.
Supervisor_log_plan(w):
    // one decision, in one place, legible in the snap.  The owner asked for a cadence and did not
    //  name one ("once some time has been decided"), so: 300s, first report 30s after boot.  Both are
    //   sc so the choice is visible and changeable without reading code.
    let cfg = w.oai({ Logging: 1 })
    cfg.c.up = w
    if (!cfg.sc.every) cfg.sc.every = '300'
    if (!cfg.sc.first) cfg.sc.first = '30'
    if (!cfg.sc.stream) cfg.sc.stream = 'Health'
    return cfg

// Supervisor_log_where — the URL, or null when there is nowhere to post.  Localhost is not a
//  failure and must not be treated as one: `Cred_report_wild` takes the same exit for the same
//   reason, and a dev tab that quietly does not report is the correct dev posture.
Supervisor_log_where(w, cfg):
    let host = (typeof location !== 'undefined') ? String(location.hostname || '') : ''
    if (!host || host === 'localhost' || host === '127.0.0.1' || host === '::1' || host === '[::1]') return null
    let M = this.top_House()
    let self8 = String(M.Clustation_self ? (M.Clustation_self()?.prepub ?? 'anon') : 'anon').slice(0, 8)
    return '/log?stream=' + String(cfg.sc.stream || 'Health') + '-' + self8

// Supervisor_log_tick — the cadence, driven off the world's ordinary pass rather than a timer.  §4
//  says a SENSOR must sit outside the belief loop; this is not a sensor, it is a scheduled errand,
//   and being late by a tick on a 300-second interval costs nothing.  The FETCH itself is what must
//    never block the loop, and it does not — it is fired detached below and settles onto `.c`.
Supervisor_log_tick(w):
    // AN ARMED MUSIC TAB SENDS ITS CONSOLE HOME (2026-11-25) — LiesLies' Lies_drop_console; it needs &socklog and throttles
    //  itself.  Ahead of the /log dormancy below: that is a different door (the health lines), and its 404 must not stop this.
    if (this.top_House().c.humdinger && this.Lies_drop_console) this.Lies_drop_console(w)
    let cfg = w.o({ Logging: 1 })[0]
    if (!cfg || cfg.sc.dormant) return
    // PLAYER TABS ONLY.  A Book or a bare runner reporting would put a network call inside a fixture
    //  run, and a diagnostic is supposed to observe this machine, not the test harness on it.
    if (!this.top_House().c.humdinger) return
    // THE HAPPY SPOOL runs on its own cadence, independent of whether a report is due — it is
    //  history, not an errand, and it must keep accumulating between sends the same way TimeSpool
    //   keeps accumulating between Story runs (the owner 2026-08-10: *"track whether Supervisor has
    //    ever been happy, and perhaps how often, with a TimeSpool like we do"*).
    this.Supervisor_happy_sample(w)
    if (w.c.log_flying) return
    let now = Date.now()
    let due = w.c.log_next || (now + Number(cfg.sc.first || 30) * 1000)
    w.c.log_next = due
    // A SECOND, EVENT-TRIGGERED REPORT (the owner: *"we might want another once they start having a
    //  good time 30s later"*) — the first-boot line answers "did it come up", this one answers "did
    //   it STAY up long enough to be worth having come up at all".  Armed the moment `loud` first
    //    empties (Supervisor_happy_sample stamps `w.c.happy_since`), fires ONCE, 30s after — long
    //     enough that a flicker back to unhappy at second 31 does not read as a lie.  Bypasses the
    //      ordinary `due` clock entirely: it is keyed to an EVENT, not the wall-clock cadence, the
    //       same distinction Supervisor_expect draws for `swarm.arrival`.
    if (w.c.happy_since && !w.c.happy_reported && (now - w.c.happy_since) >= 30000) {
        w.c.happy_reported = 1
        if (!w.c.log_flying) this.Supervisor_log_send(w, cfg, 'happy')
    }
    if (now < due) return
    w.c.log_next = now + Number(cfg.sc.every || 300) * 1000
    this.Supervisor_log_send(w, cfg, 'health')

// Supervisor_happy_sample — one 0-or-1 sample of "is everything well right now", spooled the exact
//  TimeSpool way (spool_time_sample: append, whittle to 10, recompute avg) so `avg` reads as a
//  genuine FRACTION — "happy 8 of the last 10 looks" — not a single point-in-time snapshot, which is
//   all the health line otherwise carries.  Lives on the Supervisor world itself (not a Story's
//    The/TimeSpool, which does not exist on a bare app tab) so it works everywhere this file does.
//  THROTTLED to ~30s between samples — frequent enough that 10 samples span a real session (~5min),
//   infrequent enough that it costs nothing on the hot pass and never fills its own window in
//    seconds the way sampling every tick would.
Supervisor_happy_sample(w):
    let now = Date.now()
    if (w.c.happy_next && now < w.c.happy_next) return
    w.c.happy_next = now + 30000
    let happy = this.Supervisor_speaking(w).length ? 0 : 1
    // `happy_since` marks the START of the CURRENT unbroken well streak — cleared the instant a
    //  sample reads unhappy, so a flap resets the 30s clock above rather than firing on a streak
    //   that only lasted a moment.  `happy_reported` rides alongside it for the same reason.
    if (happy && !w.c.happy_since) w.c.happy_since = now
    if (!happy) { w.c.happy_since = null; w.c.happy_reported = 0 }
    let spool = w.oai({ TimeSpool: 1 })
    let tt = spool.o({ TimeTotal: 'happy' })[0] || spool.i({ TimeTotal: 'happy', avg: 0 })
    if (this.spool_time_sample) this.spool_time_sample(tt, happy)

// Supervisor_log_send — fire and DO NOT AWAIT.  An awaited fetch inside a House pass would hold the
//  mutex for as long as a stranger's server felt like taking, which is the wedge this whole doc is
//   about.  The one-line settle callbacks are also the .g dialect's rule, and they suit: every
//    outcome lands in a named method that can be read on its own.
Supervisor_log_send(w, cfg, why):
    if (typeof fetch !== 'function') return
    let url = this.Supervisor_log_where(w, cfg)
    if (!url) return this.Supervisor_log_dormant(w, cfg, 'no /log on this host — prod only')
    w.c.log_flying = 1
    let body = ''
    // NEWLINE-JOINED JSON LINES, no content-type header — exactly what Cred_report_wild sends and
    //  what the perl logger reads.  One line per report; the batch shape is the rail's, not ours.
    try { body = this.Supervisor_log_lines(w, cfg, why).map(l => JSON.stringify(l)).join('\n') } catch (er) { body = '' }
    if (!body) { w.c.log_flying = 0; return }
    try { fetch(url, { method: 'POST', body: body }).then(r => this.Supervisor_log_landed(w, cfg, r.status)).catch(er => this.Supervisor_log_lost(w, cfg, er)) } catch (er) { this.Supervisor_log_lost(w, cfg, er) }

// Supervisor_log_landed — THE LADDER, and the whole point of the exercise: a door is allowed to say
//  no, and each no means something different.
//   2xx  — it took it.  Clear the backoff, say when.
//   404  — there is no door.  STOP FOREVER (this boot) and go quiet: an app with no /log route is
//           the DEFAULT state of this repo, and a permanent complaint about it would be noise in the
//            one cell that exists to not be noise.  Drops its own watch on the way out.
//   401|403 — there is a door and we are not allowed through.  STOP, but SAY so: unlike 404 this is
//              a misconfiguration somebody can fix, so it is worth a line.
//   429|5xx — the door is there and unhappy.  Back off and try again; this is the only retrying case.
//   other — treated as retryable, because guessing that an unknown status is fatal would silently
//            stop reporting on a server we simply do not understand yet.
Supervisor_log_landed(w, cfg, status):
    w.c.log_flying = 0
    let s = Number(status || 0)
    cfg.sc.last = '' + s
    if (s >= 200 && s < 300) {
        cfg.sc.sent = '' + (Number(cfg.sc.sent || 0) + 1)
        delete cfg.sc.trouble
        w.c.log_backoff = 0
        return this.Supervisor_log_watch(w, cfg)
    }
    if (s === 404) return this.Supervisor_log_dormant(w, cfg, 'no /log endpoint here')
    if (s === 401 || s === 403) {
        cfg.sc.trouble = 'refused ' + s
        this.Supervisor_log_watch(w, cfg)
        return this.Supervisor_log_dormant(w, cfg, 'the log endpoint refused us — ' + s)
    }
    cfg.sc.trouble = 'http ' + s
    this.Supervisor_log_backoff(w, cfg)
    this.Supervisor_log_watch(w, cfg)

// Supervisor_log_lost — no status at all: DNS, offline, CORS, a dropped socket.  Indistinguishable
//  from a 5xx as far as we can act, so it takes the same rung — back off, keep trying.
Supervisor_log_lost(w, cfg, er):
    w.c.log_flying = 0
    cfg.sc.trouble = this.Supervisor_clean(er)
    this.Supervisor_log_backoff(w, cfg)
    this.Supervisor_log_watch(w, cfg)

// Supervisor_log_backoff — double the wait each failure, capped at an hour.  The cap matters more
//  than the curve: an uncapped exponential quietly becomes "never again" and looks identical to
//   working.
Supervisor_log_backoff(w, cfg):
    let n = (w.c.log_backoff || 0) + 1
    w.c.log_backoff = n
    let wait = Math.min(3600, Number(cfg.sc.every || 300) * Math.pow(2, n - 1))
    w.c.log_next = Date.now() + wait * 1000
    cfg.sc.retry_in = '' + Math.round(wait)

// Supervisor_log_dormant — stand the reporter down for this boot.  `dormant` snaps (you can see WHY
//  nothing is being sent), and the watch is dropped so a door that does not exist stops occupying a
//   line in the sanity cell.  A reload re-arms everything — deliberately, since the endpoint may have
//    appeared in the meantime and nothing here should have a long memory about it.
Supervisor_log_dormant(w, cfg, why):
    cfg.sc.dormant = why
    delete cfg.sc.retry_in
    this.Supervisor_unwatch(w, 'report.travel')

// Supervisor_log_watch — the reporting is itself SUPERVISED, which is the tidy part: whether our own
//  telemetry is getting through is exactly the kind of quiet failure this cell exists to surface.
//   Registered only once there is something to say — a reporter that has never failed does not need
//    a row, and a dormant one has had its row dropped.
Supervisor_log_watch(w, cfg):
    if (cfg.sc.dormant) return
    this.Supervisor_watch(w, 'report.travel', 'the session report reached the log endpoint', 'standing', 'Supervisor_probe_log', cfg)

// Supervisor_probe_log — pure read of the reporter's own state.  Never sends.
Supervisor_probe_log(cfg, w):
    if (!cfg) return { verdict: 'unknown', note: 'no logging config' }
    if (cfg.sc.dormant) return { verdict: 'ok', note: String(cfg.sc.dormant) }
    if (cfg.sc.trouble) return { verdict: 'wrong', note: String(cfg.sc.trouble) + (cfg.sc.retry_in ? ' — retrying in ' + cfg.sc.retry_in + 's' : '') }
    if (Number(cfg.sc.sent || 0) > 0) return { verdict: 'ok', note: cfg.sc.sent + ' sent' }
    return { verdict: 'unknown', note: 'nothing sent yet' }

// Supervisor_log_lines — COUNTS AND VERDICTS ONLY.  Every field here is a number, a verdict word,
//  or a sentence this codebase wrote about itself.  Nothing a person typed, nothing a person is
//   called, nothing they own.  Read the region header before adding a field.
//  ONE `health` line always, plus a `watch` line PER UNHEALTHY WATCH — the Cred_report_wild shape,
//   where the summary always travels (a census needs its denominator) and the detail only rides when
//    something is wrong.  A healthy tab therefore costs one short line every five minutes.
//  `why` distinguishes the ordinary cadence report from the one-shot "stayed well 30s" report —
//   still `kind:'health'` (a consumer counting health lines must not have to know a second kind
//    exists), just carrying `why` so the two are tellable apart without inventing a schema.
//  `happy` rides here too: the TimeSpool fraction, so every report — cadence or event — carries the
//   session's whole happy history, not only this instant's verdict.
Supervisor_log_lines(w, cfg, why):
    let row = w.o({ Supervisor: 1 })[0]
    let all = w.o({ Watch: 1 })
    let loud = this.Supervisor_speaking(w)
    let tt = w.o({ TimeSpool: 1 })[0]?.o({ TimeTotal: 'happy' })[0]
    // TIMING ON THE HEALTH LINE — the boot arc, in ms from page start (Supervisor_since), so a reader
    //  can tell slow-but-arriving from stuck.  `seen_min` is the earliest anything was first read;
    //   `won_max` is the LAST claim to come true, i.e. how long the machine took to fully settle.
    //    Both are OMITTED when there is nothing to say (Supervisor_since reads 0 for unknown, which
    //     here means "no timing yet" — a false 0ms would read as "instant", the same trap the faces hit).
    let seen_min = 0
    let won_max = 0
    for (const x of all) {
        let s = this.Supervisor_since(w, x.c.seen)
        if (s > 0 && (seen_min === 0 || s < seen_min)) seen_min = s
        let n = this.Supervisor_since(w, x.c.won)
        if (n > won_max) won_max = n
    }
    let health = { kind: 'health', why: why || 'cadence', boot: this.Supervisor_boot_id(w), at: Date.now(), watches: all.length, loud: loud.length, ok: loud.length ? 0 : 1, happy_avg: tt ? Number(tt.sc.avg || 0) : null, happy_n: tt ? tt.o({ sample: 1 }).length : 0 }
    if (seen_min > 0) health.seen_min = seen_min
    if (won_max > 0) health.won_max = won_max
    // `happy_samples` — the raw recent 0/1 series behind happy_avg, oldest-first, as a compact string
    //  ("1110111110").  The samples already live as {sample} children on the happy TimeTotal (0 unhappy,
    //   1 happy — Supervisor_happy_sample), so we just read and order them; no new store, nothing snapped.
    if (tt) {
        let series = tt.o({ sample: 1 }).sort((a, b) => Number(a.sc.at || 0) - Number(b.sc.at || 0)).map(s => (Number(s.sc.sample || 0) ? '1' : '0')).join('')
        if (series) health.happy_samples = series
    }
    let lines = [health]
    for (const x of loud) {
        // the SENTENCE travels — every one is a string literal in this repo, written by us about our
        //  own machine.  The `note` does NOT: notes carry friendly names and counts of a person's
        //   shelf, which is the §10.3 line this must not cross on its own authority.
        let verdict = String(x.sc.verdict || '')
        let line = { kind: 'watch', boot: this.Supervisor_boot_id(w), key: String(x.sc.Watch), verdict: verdict, wkind: String(x.sc.kind || ''), patience: String(x.sc.patience || ''), claim: String(x.sc.sentence || '') }
        // `fn` — the probe method name (watch.sc.fn), so failures group by subsystem.  A NAME, a string
        //  literal in this repo, never a person's anything.
        if (x.sc.fn) line.fn = String(x.sc.fn)
        // `changed: 1` — this watch's verdict differs from what we last reported for it.  The biggest
        //  signal/noise win: a reader can skip the rows that are the same complaint as five minutes ago.
        //   Last-reported verdict stashed on `.c` — runtime, forgotten on reload, never snapped.
        if (x.c.last_reported_verdict !== undefined && x.c.last_reported_verdict !== verdict) line.changed = 1
        x.c.last_reported_verdict = verdict
        lines.push(line)
    }
    return lines

// Supervisor_boot_id — groups one session's reports and NOTHING more.  Held on `.c`, so a reload
//  forgets it.  NOTE the deliberate difference from Cred_report_wild, which streams under a
//   truncated prepub (`Startup-<self8>`): the STREAM name here carries that same self8 because the
//    rail is keyed that way, but nothing INSIDE a line does.  So the payload itself stays
//     unattributable, and widening it is still the owner's §10.3 call rather than a side effect.
Supervisor_boot_id(w):
    if (!w.c.boot_id) w.c.boot_id = 'b' + Math.floor(Math.random() * 1e9).toString(36)
    return w.c.boot_id
//#endregion

// Supervisor_seen — every sentence currently holding, for a Book to assert as %see.  This is the
//  join the whole design turns on: the SAME sentence gates a fixture and lights the glass, so a
//   claim that never goes red in a Book is a watch that would never have lit either.  Four sensors
//    have landed in this repo with zero readers and zero proof; a sentence with two readers is the
//     answer to that, and the Book run is the mutation test.
Supervisor_seen(w):
    if (!w) return []
    return w.o({ Watch: 1 }).filter(x => x.sc.verdict === 'ok' || x.sc.met).map(x => String(x.sc.sentence))
//#endregion

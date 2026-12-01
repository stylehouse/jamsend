// Stoker.g — PROVISIONING, on any host that plays music: the %Stoker face watches the shelf and digs when fresh runs
//  low (the tour), resting when no friend has been heard; and the listeners' cursor (%Mag:Listening, on where w.c.listening
//   is set — the daemon) that decides what to stock for whom.
//  Part of the radio family (Radio.g's header has the map; split out of Radio.g 2026-11-22 — Radio_todo §0.t).

IMPORT()
    import { APP_DATA_DIR } from "$lib/app_data_dir"

//#region stoker — the PROVISIONING organ, a face of its own: watch the shelf, dig when fresh runs low
// %Stoker (mainkey value = state idle|watching|churning|spent) wears face:'Stoker' + crew:'Radio'
//  (the tuner groups it with the radio's cell).  The loop is the radio pump's twin: a detached
//   era-guarded setTimeout chain, NOTHING under beliefs.  It runs while the radio plays and parks
//    when the radio does.  Display sc: stock (records standing) · fresh (unheard this sitting) ·
//     dug (newly stocked this sitting) · stood (resurrected) · last (latest find) — bumped only
//      when a number actually moves, so a mere glance never re-tessellates the glass.
//  STALE UNTIL 2026-08-08, and worth naming because it cost time: this said "the dig order is
//   music-first … testsounds only when nothing else yields", describing a first-base-wins ladder
//    that had ALREADY been replaced by a uniform rotation.  A comment describing a design two
//     revisions dead reads exactly like a description of the live one.  The truth now: the ladder
//      tries all three bases in rotated order and breaks only on a base that ADDED something, and
//       on a live page the STARTING base is drawn in proportion to each base's decaying yield
//        (Stoker_base_pick) — so nothing is music-first by name, it is yield-first by measurement.
// Radio_prod_seed — PROD ONLY: fresh-seed the shuffle wander's PRNG (H.prng, read by
//  Crate_nav_meander → this.prandle) at radio standup, so every real /BigSoundland boot
//   shuffles differently.  The DIAL already rolls fresh per boot (w.c.prng via Ra_rand); H.prng
//    sat at the fixed [1,2,3,4] Housing default, so prod walked the SAME wander every boot.
//  WHAT COUNTS AS PROD (fixed 2026-08-06): the old gate was `if (w.sc.w) return` — but the
//   resident /BigSoundland world IS a named Book (w:Sounditron, BigQualand stamps the default),
//    so the gate short-circuited on the ONE surface it was written for and every real boot
//     walked the same [1,2,3,4] wander (the owner noticed).  The honest fact is the PAGE, not
//      the world: an END-USER page wears Lies%humdinger (boot_qualand — never a dispatch
//       target), so it rolls fresh even though its world is named; a MACHINE tab (editor, ?B=
//        runner, grid runner) keeps the pin — a driven Book's fixtures depend on the Housing
//         default surviving (and a Musu Book re-pins via Musu_seed regardless).  One seed per
//          House per boot; H.c is runtime-only, so a reload re-rolls.
Radio_prod_seed(w):
    if (!this.top_House().c.humdinger && w.sc.w) return
    if (H.c.prng_seeded) return
    H.c.prng_seeded = 1
    H.prng = [...crypto.getRandomValues(new Uint32Array(4))]

Stoker_ensure(w):
    this.Radio_prod_seed(w)
    // NOTICE AN EMPTY SHARE (the owner 2026-08-10: *"we also need to notice when there's no music at
    //  all in their share"*).  Registered HERE for the same reason `swarm.station` registers inside
    //   Swarm_station_up: this verb is idempotent and re-entered on every dial, so the watch stands
    //    from the first dial onward without needing a home of its own, and re-registering costs a
    //     lookup.  Radio owns the shelf, so Radio hands the watch over — the Supervisor never learns
    //      what a share is.
    this.Radio_watch_shelf(w)
    this.Radio_dials(w)
    let st = w.o({ Stoker: 1 })[0]
    if (!st) {
        st = w.i({ Stoker: 'idle', face: 'Stoker', crew: 'Radio' })
        st.c.up = w
    }
    st.c.w = w
    // the RADIO WORLD beacon (runtime .c on the top House): the live share (Swarm_share_up)
    //  needs the world where the stoker actually shelves — stock served out, mirrors minted in.
    // TRACED on first stand: the share (and so the whole friend re-crate) queues behind this
    //  stamp, and a reload where it lands late reads as a jammed tab — the ring must date it.
    // A BOOK WORLD MUST NOT STEAL THE BEACON FROM THE LIVE ONE (2026-09-12, eed: "Pool is empty" while the
    //  Pooling cell said 1 — the boot-time Sounditron check-run's Stoker stamped ITS world here, so the live
    //   dial's `Pool_owner(radio.c.w)` no longer matched `top.c.radio_w`, resolved to the bare world and
    //    read an empty shelf while the heal wrote the identity's).  A world under a Story run (`w.c.Run`)
    //     stamps only when nothing live stands; the live page always wins and keeps it.
    let top0 = this.top_House()
    let driven = !!(w.c && w.c.Run)
    let stood = top0.c.radio_w
    if (driven && stood && stood !== w && !(stood.c && stood.c.Run)) { return st }
    if (stood !== w && typeof this.Radio_trace === 'function') {
        try { this.Radio_trace(null, { ev: 'radio-w-stood', w: String(w.sc.w || 'prod') }) } catch (er) {}
    }
    top0.c.radio_w = w
    // ARM THE SHARE HERE (2026-08-06) — at the moment its precondition becomes true, rather than
    //  leaving a UI component to poll for it.  The line above is the ONLY place radio_w is stamped,
    //   and until now Swarm_share_up's only caller was InvitePanel.svelte's $effect, which re-asks on
    //    H.version bumps and therefore had to HAPPEN to run after this line.  Lose that race and the
    //     tab never arms: no share loop, so it never offers its own stock AND never registers an rx
    //      for the friend's cast — it can neither send music nor receive it, while looking perfectly
    //       healthy (sealed, Music-granted, happily playing its own local shelf).  Measured live
    //        2026-08-06: Lefto sat at `advertise cw=0` and `starved homes=0 recs=0` for a whole
    //         session against a mutual seal, and Righto — same build, same code — armed fine.  A race
    //          you win most of the time is the worst kind: it reads as flakiness, not as a bug.
    //  Retried on every dial (Radio_dial calls this) and idempotent — share_up latches, so the cost
    //   after the first success is one property read.
    //  BOOK-GATED by w.sc.w, the same prod test Radio_prod_seed uses six lines up, and for a sharper
    //   reason: Swarm_share_up starts a wall-clock setTimeout pump, which SwarmTesting.g:1000 names as
    //    a thing a Book must NEVER do.  A named Book run-world wears w.sc.w; only prod arms.
    //  …AND A HUMDINGER IS PROD (2026-08-11).  An end-user room's radio world IS a named Book world
    //   (the arrival Book, w:Sounditron), so the bare !w.sc.w test read the live listener's tab as a
    //    Book and skipped the arm — leaving SwarmStandup's $effect as the only arming path, riding
    //     Mundo version bumps that the arrival run holds STILL for ~10s stretches (measured: asks
    //      n=1..16 in the first 1.6s, then nothing until the Book's completion bumped Mundo at step
    //       9 — share-up at ~13s on a good boot, ~33s when music_wait burned its 20s first, the
    //        owner's "kinda jammed" reload).  The humdinger flag is the same prod test Radio_prod_seed
    //         uses; driven Books on machine tabs stay gated exactly as before.
    if ((!w.sc.w || this.top_House().c.humdinger) && typeof this.Swarm_share_up === 'function') {
        try {
            let ident = this.Swarm_live_self ? this.Swarm_live_self() : null
            let sw = (ident && this.Swarm_station_world) ? this.Swarm_station_world() : null
            // TRACE the TRANSITION only (share_up latches, so `was` guards the flood): which
            //  Stoker_ensure call, holding which world, actually armed the share — the share-up
            //   mark alone cannot say, and the arm's lateness is the whole reload-jam question.
            if (sw && ident) {
                let was = sw.c.share_up
                this.Swarm_share_up(sw, ident)
                if (!was && sw.c.share_up && typeof this.Radio_trace === 'function') {
                    try { this.Radio_trace(null, { ev: 'share-armed-by', w: String(w.sc.w || 'prod') }) } catch (er) {}
                }
            }
        } catch (er) {}
    }
    return st

Stoker_state(st, state):
    if (st.sc.Stoker !== state) {
        st.sc.Stoker = state
        st.bump()
        this.Stoker_told(st)
    }

// Stoker_told — THE STOKER TELLS (AtheoryArrive_todo §7 rung 2): a changed state or count is news to a page whose arrival is a
//  compartment (RadioPage.g RadioPage_news — absent off /Radio, and a no-op for any world but the page's own, as in a Book)
Stoker_told(st):
    if (this.RadioPage_news && st.c.w) this.RadioPage_news(st.c.w)

// Stoker_wake — the radio came alive (or a churn was asked while parked): run the watch loop.
//  Idempotent while awake — one loop per stoker, a fresh era per wake.
Stoker_wake(st):
    if (st.c.awake) return
    st.c.awake = 1
    let era = (st.c.era || 0) + 1
    st.c.era = era
    this.Stoker_soon(st, era, 50)

// Stoker_churn — the EXHAUSTION poke (the dial found nothing unheard): dig extra fast until
//  fresh stock stands again.  A flag the next look consumes; the wake covers the parked case.
Stoker_churn(st):
    st.c.churn_asked = 1
    if (st.c.awake) {
        // already looping but resting on a long timer (spent=15s / watching=3s) — the shovel means "dig
        //  NOW", so cut the wait: a fresh era makes the pending stale timer a safe no-op (the era-guard),
        //   and a 50ms re-look starts the dig at once instead of up to 15s later ("⛏ digs now" now true).
        let era = (st.c.era || 0) + 1
        st.c.era = era
        this.Stoker_soon(st, era, 50)
    } else {
        this.Stoker_wake(st)
    }

// Stoker_preheat — PRE-EMPT the dig: one churn at glass-commission time, while the radio is
//  still off, so the crates are dug before anyone presses ▶ and the first bit plays
//   immediately.  The COMMISSIONER opts in (Sounditron_glass does) — a sealed Book that never
//    calls it sees no spontaneous digging.  Once per tab; after the pass the loop parks.
Stoker_preheat(st):
    if (st.c.preheated) return
    st.c.preheated = 1
    this.Stoker_churn(st)

Stoker_soon(st, era, ms):
    setTimeout(() => { this.Stoker_look(st, era) }, ms)

// one look: park with the radio · resurrect standing radiostock once (the bytes are already
//  cut — no decode) · count the shelf · when wanted (churn asked or fresh under the floor),
//   DIG to the goal or a dry pass.  Churning looks again in ~1.5s; watching every 3s.
async Stoker_look(st, era):
    if (st.c.era !== era) return
    if (this.stopped) return   // the old life after an in-place remount: let its loop die (Swarm_deliver)
    let w = st.c.w
    let radio = w.o({ Radio: 1 })[0]
    let rs = radio ? radio.sc.Radio : 'off'
    if (rs !== 'playing' && rs !== 'digging' && rs !== 'starved' && !st.c.churn_asked) {
        // park with the radio — unless a hand asked for a churn (the face's shovel
        //  works with the radio off: one dig pass, then the next look parks).
        st.c.awake = 0
        this.Stoker_state(st, 'idle')
        return
    }
    let pub = this.Radio_pub(w) || 'me'
    let shelf = this.Ra_home_self(w, pub)
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (nav && !st.c.resurrected) {
        st.c.resurrected = 1
        let ls = []
        try { ls = await this.Ra_stock_ls(nav, pub) } catch (er) { ls = [] }
        if (st.c.era !== era) return
        let k = 0
        let stood0 = +(st.sc.stood || 0)
        let nudged = 0
        while (k < ls.length && k < 24) {
            let stand = null
            try { stand = await this.Ra_stock_standing(nav, pub, ls[k].enid) } catch (er) { stand = null }
            if (st.c.era !== era) return
            // THE POOL IS NOT MY COLLECTION (2026-10-04, Lump hearing Inko's Hello Mo'Girl "@Grav"): the pool's
            //  preview heal (Pool_previews_heal → Ra_stock_one, base 'pool') writes into this same radiostock
            //   dir under this same pub, so a reload stood those lofi copies on Mine and the share beat offered a
            //    friend's track back out as mine.  Their headers say base:'pool' — they belong to the Pocket only.
            let pooled = stand && String(stand.info.base || '') === 'pool'
            if (stand && !pooled && +(stand.info.preview_secs || 0) === this.Ra_preview_secs()) {
                // shape-agnostic existence check — a flat shelf.oa misses a record already sitting
                //  PAGED (%Mag:shuffle > %Cloud), so it would re-stock it and over-count stood.
                if (!this.Ra_rec_find(shelf, { Record: 1, id: ls[k].enid })) {
                    this.Ra_record_from(shelf, stand.info, stand.bufs)
                    st.sc.stood = (+(st.sc.stood || 0)) + 1
                    // start sounding on record #1 — DON'T wait for all 24 whole-file reads to finish
                    //  (that post-loop-only nudge was ~seconds of dead air on a warm disk).  The rest
                    //   resurrect behind the playing track.
                    if (!nudged) {
                        nudged = 1
                        this.Radio_nudge(w)
                        // stamp the census NOW so stock>0 the instant track #1 stands — the Sounditron
                        //  boot's stock gate (Sounditron_stock_settled) settles on this, not after all
                        //   24 reads finish.  Cheap: census bumps only when a number actually moved.
                        this.Stoker_census(st, shelf, radio)
                    }
                }
            }
            k = k + 1
        }
        // backstop nudge for any later stands past the first
        if (+(st.sc.stood || 0) > stood0) this.Radio_nudge(w)
        // once a boot, behind the stands, never blocking them: other pubs' long-idle stock (Ra_stock_gc_strangers).
        //  Live only — a Book's world shares no disk worth tidying and its fixtures must not see a sweep.
        if (this.top_House().c.humdinger && this.Ra_stock_gc_strangers) { this.Ra_stock_gc_strangers(nav, pub, 30).catch(() => {}) }
    }
    // THE POCKET RESURRECTS HERE TOO (2026-09-05).  This is the one seam that runs on EVERY body with a nav
    //  — the preheat churn fires it once at boot even with the radio off — and it is already where the
    //   library rebuilds itself from radiostock.  The pool catalog has no durable home on a folderless tab
    //    and, measured on the daemon, does not even survive a restart WITH one (the account snap came back
    //     with the pool shelf empty).  The files under pool/ are the fact; rebuild the cards from them,
    //      bounded 4 a look, and keep coming back while `pool_resurrect_more` says there are more.
    let topS = this.top_House ? this.top_House() : null
    if (nav && topS && topS.c && topS.c.humdinger && typeof this.Pool_resurrect === 'function' && (!st.c.pool_resurrected || w.c.pool_resurrect_more)) {
        st.c.pool_resurrected = 1
        // 8 a look here (the boot pass — a whole-file read+hash each): the daemon's 8 pressed records came back
        //  4 at the default bound and its radio-off Stoker parks before a second look (measured 2026-09-05).
        try { await this.Pool_resurrect(w, this.Pool_owner ? this.Pool_owner(w) : null, 8) } catch (er) { console.log('🏊⚠ pool resurrect: ' + er) }
        if (st.c.era !== era) return
        if (typeof this.Pool_previews_heal === 'function') { try { await this.Pool_previews_heal(w, this.Pool_owner ? this.Pool_owner(w) : null) } catch (er) {} }
    }
    this.Stoker_census(st, shelf, radio)
    this.Stoker_cull(st, shelf, radio)
    // the standing programme grows as stock lands: every look tops the lineup up (cheap
    //  when full) so the next-up list is deep BEFORE the dial ever needs it.
    if (radio) this.Radio_lineup_fill(w, radio)
    let want = st.c.churn_asked || +(st.sc.fresh || 0) < 8
    if (!want) {
        this.Stoker_state(st, 'watching')
        this.Stoker_soon(st, era, 3000)
        return
    }
    if (!nav) {
        // consume the ask here too — an unconsumed churn with no disk would hold the loop
        //  out of its park forever (the headless boot's exact shape).
        st.c.churn_asked = 0
        // "NOT YET" IS NOT "NEVER", AND HERE IT COSTS THE BOOT (2026-08-07).  A null `nav` on the first
        //  looks after a reload is almost never "this tab has no share" — it is `Crate_nav`'s FSA handle
        //   restore, which is async and lands in about a second. Parking a flat 20s on it meant the stoker
        //    sat idle through the entire window in which the share actually arrived, so the first dig — and
        //     therefore the first music — waited out a timer rather than an event. That is a straight,
        //      unforced contribution to "boot is ~35s before any music can move".
        //  So: probe fast while the answer is plausibly still coming (6 × 1s covers the restore with room),
        //   and only then settle into the honest 20s park with the honest note. The note is deliberately
        //    ABSENT during the fast window rather than reworded — an absent key is the project's own way of
        //     saying nothing-to-report, it invents no new snapped string, and no fixture carries this note.
        let waits = +(st.c.nonav_waits || 0) + 1
        st.c.nonav_waits = waits
        if (waits > 6) st.sc.note = 'no disk share — nothing to dig'
        if (waits <= 6) delete st.sc.note
        this.Stoker_state(st, 'spent')
        this.Stoker_soon(st, era, waits > 6 ? 20000 : 1000)
        return
    }
    st.c.nonav_waits = 0
    st.c.churn_asked = 0
    this.Stoker_state(st, 'churning')
    let had = {}
    for (const r of this.Ra_recs(shelf)) had[r.sc.id] = 1
    let digs = 0
    let landed = 0
    while (digs < 8 && st.c.era === era) {
        this.Stoker_census(st, shelf, radio)
        if (+(st.sc.fresh || 0) >= 20) break
        digs = digs + 1
        let got = await this.Stoker_dig(st, w, shelf, nav)
        if (st.c.era !== era) return
        // first landing of the churn: nudge — the radio starts on it while we keep digging
        if (got > 0 && landed === 0) this.Radio_nudge(w)
        landed = landed + got
        // GENTLER AFTER THE FIRST LANDING, but ONLY WHEN ALONE (the owner 2026-08-28: "don't go too
        //  hard making Records for the self Radio… but do play them", then "don't go hard only if
        //   they're alone, so they don't get a vibe like something might happen").  A PEERED tab digs
        //    at full pace — energy is honest there, a friend's music really is coming.  An ALONE tab
        //     strolls (1.2s between digs) once something playable landed: the first record stands fast
        //      and plays (the nudge above), and the rest digest without the CPU churn that makes a
        //       settled room feel like a waiting room.  HUMDINGER-gated too, so a runner/Book keeps
        //        the recorded 250ms rhythm and every fixture stays byte-identical.
        let MH = this.top_House ? this.top_House() : null
        let alone = this.Sounditron_peerless ? this.Sounditron_peerless() : 0
        let stroll = (MH && MH.c.humdinger && landed > 0 && alone === 1) ? 1200 : 250
        await new Promise((r) => setTimeout(r, stroll))
        if (st.c.era !== era) return
    }
    this.Stoker_census(st, shelf, radio)
    if (landed > 0) this.Stoker_mag_draw(st, w, shelf, pub, had)
    // disk stays bounded: a landed churn wrote fresh files, so wear the oldest off past the cap.
    //  The shelf (Stoker_cull) bounds MEMORY; this bounds DISK — the two caps are independent, and a
    //   file dropped here is one re-dig from source, never a loss.  No sc telemetry: a gone-count is
    //    disk-history-dependent and would only be fixture noise (the whole reason radiostock leaks).
    //  ⚠ `Ra_stock_gc_cap`, NOT `Ra_stock_gc` — this line said the latter and silently reached a
    //   same-named function taking (nav, pub, enid, base, path), which shadows the cap cull in the
    //    compiled class body.  It ran with three undefined args, matched nothing, dropped nothing,
    //     and peeked every file's card line to do it.  See Ra_stock_gc_cap's header for the full tell.
    if (landed > 0 && nav) await this.Ra_stock_gc_cap(nav, pub)
    if (landed > 0) {
        delete st.sc.note
        this.Stoker_state(st, 'watching')
        this.Stoker_soon(st, era, 1500)
    } else if (+(st.sc.fresh || 0) >= 2) {
        // playable but the wander found nothing NEW — rest a real beat, never a hot
        //  churn loop (the raised floor would otherwise re-dig every 1.5s look forever)
        this.Stoker_state(st, 'watching')
        this.Stoker_soon(st, era, 15000)
    } else {
        st.sc.note = 'the wander came up dry — resting'
        this.Stoker_state(st, 'spent')
        this.Stoker_soon(st, era, 15000)
    }

// the count pass: stock = records standing; fresh = not yet heard this sitting.  One bump only
//  when a number moved — the watching glance runs every 3s and must cost the glass nothing.
Stoker_census(st, shelf, radio):
    let heard = this.Radio_heard(radio)
    let recs = this.Ra_recs(shelf)
    let fresh = 0
    for (const r of recs) {
        if (!heard[r.sc.id]) fresh = fresh + 1
    }
    let changed = 0
    if (st.sc.stock !== recs.length) { st.sc.stock = recs.length; changed = 1 }
    if (st.sc.fresh !== fresh) { st.sc.fresh = fresh; changed = 1 }
    if (changed) {
        st.bump()
        this.Stoker_told(st)
    }

// Stoker_cull — the recordWear inheritance (the old Radios.svelte ghost's death circuitry,
//  simplified): the shelf is a WORKING crate, not an archive — past the cap, HEARD records
//   wear out and drop, oldest first; never the playing one, never unheard stock.  Their bytes
//    still stand in radiostock on disk, so a worn record is one resurrection away — dropping
//     here is memory honesty (32s of opus each), not forgetting.  sc.worn counts it.
Stoker_cull(st, shelf, radio):
    let recs = this.Ra_recs(shelf)
    let over = recs.length - 44
    if (over < 1) return
    let heard = this.Radio_heard(radio)
    let playing = radio ? radio.c.rec : null
    let worn = 0
    for (const r of recs) {
        if (over < 1) break
        if (r === playing) continue
        if (!heard[r.sc.id]) continue
        // THE THIRD RETIRE SEAM, wired like the other two (2026-08-08, §3.9/§3.13).  This drop used to
        //  be bare — no retire_due, no barren-clear, no trace — so a cull past the 44-cap retired
        //   records every friend's mirror still listed, silently.  It could NOT have caused the
        //    measured storm (heron sat at stock=8, far under the cap), which is exactly why it was
        //     easy to leave latent: the seam only bites on a tab that actually fills its shelf.
        //  Same three moves as Stoker_tour's whittle: un-barren the path (the wheel must be able to
        //   find the track again), ledger the id (the share beat flushes it as op:delete to every
        //    registered caster), and mark the summary.
        if (r.sc.path) {
            let bar = this.top_House().c.dig_barren
            let want = String(r.sc.path)
            if (bar) {
                for (const k of Object.keys(bar)) {
                    if (k === want || k.endsWith('/' + want)) delete bar[k]
                }
            }
        }
        shelf.c.retire_due = shelf.c.retire_due || []
        shelf.c.retire_due.push(String(r.sc.id))
        shelf.drop(r)
        over = over - 1
        worn = worn + 1
    }
    if (worn > 0) {
        st.sc.worn = (+(st.sc.worn || 0)) + worn
        st.bump()
        if (typeof this.Radio_trace === 'function') this.Radio_trace(null, { ev: 'stoker-cull', worn: worn, stock: recs.length - worn })
    }

// Stoker_tour — THE CONVEYOR.  The owner, 2026-08-07: "Mag:shuffle seems to have an end, but it can
//  spawn more at the end constantly, and whittle off the top" — a HUNGER for more shuffle even
//   though the Mag is finite.  The Mag stops being a list that fills once and freezes, and becomes a
//    moving WINDOW over the whole collection: new tracks land at the end, the oldest fall off the
//     top, and a friend who stays connected tours the crate instead of hearing its first few rooms
//      forever.
//  WHY THE STOKER'S OWN LOOP COULD NEVER DO THIS.  Stoker_look digs only while `fresh < 8`, and
//   `fresh` counts records MY radio has not heard this sitting.  But the default radio is
//    SOURCE-EXCLUSIVE (Radio_lineup_fill — friends' collections, not my own), so my own records are
//     never heard, `fresh` never falls, and the dig gate is never open.  Measured on the pair
//      (2026-08-07): `advertise records=21` on Righto and `records=15` on Lefto, both DEAD FLAT for
//       the whole session — two stokers that had gone permanently to sleep with the collection
//        barely sampled.  The gate is right for what it guards (my own listening never runs dry);
//         it is simply the wrong organ to ask about SHARING, which is what this verb is.
//  NO CURSORS (the owner, same day: "the old cursors were terrible, careful with that.  wearing out
//   tracks, etc.").  Nothing here tracks who has heard what, or how far any listener got.  The
//    supplier rotates its own window on a plain clock and the ordinary catalog diff tells every
//     friend what came and went — no per-listener ledger, nothing to get out of step, nothing to
//      resume.  A listener that misses a track sees it again on some later turn of the wheel.
//   (2026-11-09: the owner asked for a cursor after all — a SET each listener reports into, not a position the source
//    advances: THE LISTENERS' CURSOR, by Stoker_has_audience.  What this paragraph warns against still stands.)
//  LIVE ONLY BY CONSTRUCTION, and deliberately by that alone: the only caller is the share beat, and
//   the share beat cannot run in a Book because Swarm_share_up is reached only from Stoker_ensure
//    behind `!w.sc.w` and from InvitePanel's $effect, which no Book mounts.  That is exactly the
//     argument Ra_shuffle_cull already rests on, and it carries no second gate either.  A humdinger
//      check here would be belt-and-braces with a real downside: humdinger is the END-USER-PAGE stamp,
//       so a tab booted `?B=` — which the owner's own pair answers to — would silently never tour, and
//        the failure would look exactly like the bug this verb fixes.  One gate, in one place, checkable.
//  Returns the number of records dropped, for the trace.
async Stoker_tour(w, shelf):
    let st = w.o({ Stoker: 1 })[0]
    if (!st) return 0
    // never race the churn — Stoker_look's own dig loop is on the same shelf, and a second
    //  meander mid-churn would just fight it for the nav.  The churn is already filling.
    if (st.sc.Stoker === 'churning') return 0
    // TWO GEARS (the owner 2026-08-07: "more radiostock needs to be cranked out!").  FILLING and
    //  CRUISING are different jobs and deserve different rates.  Below the window there is a real
    //   shortage — the listener has little to hear and every track is progress, so tour often and dig
    //    several rounds.  AT the window the shelf is healthy and the tour is only rotating the
    //     collection, so one gentle round on a long timer is exactly right: cranking there would
    //      transcode constantly for no gain, since every track in costs a track out.
    // 40, not 24 (2026-08-07, "more radiostock needs to be cranked out!") — the window IS how much
    //  music exists to hear at any moment, and 24 was a first guess made before anything ran.  Kept
    //   UNDER Stoker_cull's 44 memory cap deliberately: above it the two bounds would fight, with
    //    the cull dropping heard records the tour still counted as its window.
    let W = +(w.c.tour_window || 40)
    let filling = this.Ra_recs(shelf).length < W
    // THE LISTENERS' CURSOR, where it's on (the daemon): a full shelf stocks only for a listener nearly out of unheard
    //  tracks, and stocks at the filling gear while they are.  Kept to its file first, whatever the tour decides.
    try { await this.Stoker_listening_keep(w) } catch (er) {}
    // …and the disk cap: Stoker_look wears radiostock off past Ra_stock_cap after its own digs, but the TOUR is how a
    //  share stocks (the daemon's only road), and it never did — 33,997 files by 2026-11-09.  A bounded step a tour.
    if (this.Ra_stock_gc_cap && this.Crate_nav) {
        let gnav = this.Crate_nav()
        let gpub = this.Radio_pub ? this.Radio_pub(w) : ''
        let gkeep = {}
        for (const r of this.Ra_recs(shelf)) gkeep[String(r.sc.id)] = 1
        if (gnav && gpub) { try { await this.Ra_stock_gc_cap(gnav, gpub, 400, gkeep) } catch (er) {} }
    }
    let hunger = this.Stoker_hunger(w, shelf)
    let hungry = !!(hunger && hunger.hungry)
    let floor = +((filling || hungry) ? (w.c.tour_fill_ms == null ? 20000 : +w.c.tour_fill_ms) : (w.c.tour_floor_ms == null ? 90000 : +w.c.tour_floor_ms))
    if (st.c.tour_at && (Date.now() - st.c.tour_at) < floor) return 0
    // NO AUDIENCE, NO ROTATION (2026-10-07, the daemon idling at 60–80% CPU): a FULL shelf only
    //  rotates, and every rotation is a whole-file read + ffmpeg probe/measure/encode — 1,160 of them
    //   in 2.65 days with them=0 and nothing served.  Rotating for nobody is pure heat.  Filling stays
    //    ungated (a short shelf is real shortage); tour_at is NOT stamped here, so the first beat after
    //     a friend is heard again turns the wheel at once.
    if (!filling && hunger && !hungry) {
        let why = hunger.now.length ? (hunger.now.length + ' listening, the nearest out has ' + Math.min(...hunger.now.map((r) => r.left)) + ' unheard') : 'nobody listening'
        if (st.c.tour_idle !== why) console.log('🎡⏸ tour resting — shelf full (' + W + '), ' + why)
        st.c.tour_idle = why
        return 0
    }
    if (!filling && !hunger && !this.Stoker_has_audience()) {
        if (!st.c.tour_idle) console.log('🎡⏸ tour resting — shelf full (' + W + ') and no friend heard in 10 min')
        st.c.tour_idle = 1
        return 0
    }
    if (hungry && st.c.tour_hungry !== hunger.hungry.who + ':' + hunger.hungry.left) {
        st.c.tour_hungry = hunger.hungry.who + ':' + hunger.hungry.left
        console.log('🎡👂 stocking for ' + hunger.hungry.who.slice(0, 8) + ' — ' + hunger.hungry.left + ' unheard left of ' + this.Ra_recs(shelf).length)
    }
    st.c.tour_idle = 0
    st.c.tour_at = Date.now()
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (!nav) return 0
    // SPAWN AT THE END: one ordinary dig — the same meander, the same mint door, the same
    //  landing-in-the-open-shuffle-page (Ra_rec_home).  Nothing about a toured track is special.
    // TELL THE WANDER WHAT WE ALREADY HAVE.  Without this the tour is a treadmill: the meander draws
    //  uniformly over a level's whole pool, so a shelf holding that level keeps being handed its own
    //   tracks back, and the duplicate is only discovered after Ra_stock_one has read the entire file
    //    (the enid is a sha256 of the bytes).  `rec.sc.path` is base-relative, the same shape the
    //     meander returns, so the set drops straight in.  Records minted before paths were stamped
    //      simply do not appear in it — a miss costs one wasted pick, never a wrong one.
    let skip = {}
    for (const r of this.Ra_recs(shelf)) {
        if (r.sc.path) skip[String(r.sc.path)] = 1
    }
    // plus every path already LEARNED to be a duplicate of audio we hold (Stoker_dig stamps these,
    //  fully qualified).  Without them the wander re-reads the same second copies forever — the
    //   measured stall: picks=2 got=2 hit=0 dug=0, turn after turn.
    let barren = this.top_House().c.dig_barren
    if (barren) {
        for (const k of Object.keys(barren)) skip[k] = 1
    }
    // ROUNDS: keep digging while there is genuine shortage.  One dig yields at most `want` (2)
    //  tracks, so a filling shelf crawled up two at a time on a long timer — the trickle the owner
    //   noticed.  Stops on the FIRST dry round (nothing new out there right now, so hammering the
    //    disk cannot help) and the moment the window is reached.  A breath between rounds, the same
    //     250ms Stoker_look uses, so a burst of transcodes never crowds the track actually playing.
    let rounds = 0
    let MAXR = (filling || hungry) ? +(w.c.tour_rounds || 4) : 1
    let dug = 0
    // SUM THE ROUNDS, DON'T READ THE LAST ONE.  `st.c.dig_*` are per-CALL, and this loop breaks on the
    //  first dry round — so the round the trace was reading is, by construction, always the one that
    //   found nothing.  Every tour mark therefore printed `picks=0 got=0` no matter how well the tour
    //    actually did, including marks reading `dug=1` two fields earlier: an instrument contradicting
    //     itself in the same line, and it cost this session a wrong "the wander cannot reach the free
    //      tracks" theory before the contradiction was noticed.  Seventh of the week, same shape.
    let tpicks = 0
    let tgot = 0
    let thit = 0
    let tdup = 0
    let tbad = 0
    while (rounds < MAXR) {
        rounds = rounds + 1
        let got = 0
        try { got = await this.Stoker_dig(st, w, shelf, nav, skip) } catch (er) { got = 0 }
        dug = dug + got
        tpicks = tpicks + (+(st.c.dig_picks || 0))
        tgot = tgot + (+(st.c.dig_got || 0))
        thit = thit + (+(st.c.dig_hit || 0))
        tdup = tdup + (+(st.c.dig_dup || 0))
        tbad = tbad + (+(st.c.dig_bad || 0))
        if (got < 1) break
        // a HUNGRY listener digs every round past the window: the whittle below swaps their spent tracks out for these (2026-11-10:
        //  a full shelf broke after one round, two new tracks per 20s, and a skipping listener was dealt the same few again)
        if (!hungry && this.Ra_recs(shelf).length >= W) break
        // the shelf moved, so the skip set is stale — a round that re-offered what round one just
        //  stocked would waste a whole file read to land nothing (and then mark it barren, wrongly).
        for (const r of this.Ra_recs(shelf)) {
            if (r.sc.path) skip[String(r.sc.path)] = 1
        }
        await new Promise((r) => setTimeout(r, 250))
    }
    // WHITTLE OFF THE TOP: back down to the window, oldest first.  Ra_recs walks the pages in
    //  order, so recs[0] IS the oldest holding — and it returns a fresh array, so dropping as we
    //   walk it never disturbs the live children (the lesson Ra_shuffle_cull paid for).
    let recs = this.Ra_recs(shelf)
    let over = recs.length - W
    // ROLL EVEN WHEN NOT FULL (2026-08-07, the owner: "still stuck in a small pool of radiostock that
    //  wont roll over").  The first cut whittled only what was OVER the window, which quietly made the
    //   window a HIGH-WATER MARK rather than a moving one: a shelf that never reaches W never drops
    //    anything, so the same records sit there forever and the friend hears one small pool for the
    //     whole session.  Both players read exactly that — `dropped=0 held=0` on every single tour,
    //      stock flat at 23 and 36 against a window of 40.  Raising W to crank more stock is what
    //       switched the conveyor off, which is a fair warning about the whole shape: the wheel must
    //        turn on its own clock, not as a side effect of being full.
    //  Retiring a record is not a loss — Ra_rec_drop un-barrens its path just below, so the track goes
    //   straight back into the pool the wander draws from.  In a SMALL collection that is the entire
    //    point: drop the oldest, and a later turn may deal it again in a different place.  The floor
    //     keeps the shelf from rolling itself down to nothing when the wander is dry.
    //  CONDITIONED ON THE DIG HAVING PRODUCED (`dug > 0`), which is the difference between rotating a
    //   shelf and starving one.  A tour whose wander came up dry has learned there is nothing else out
    //    there to hear right now, and dropping a record in that state is pure loss: the listener's
    //     choice shrinks and the same track is simply re-dug on a later turn.  When the dig IS
    //      producing, supply exists, so retiring the oldest is real turnover — and the shelf still
    //       grows, since `dug` is 2-per-round against a roll of 1.
    //  `dug > 1`, NOT `dug > 0` — the roll must stay STRICTLY SLOWER than the dig or it cancels it.
    //   Measured live within minutes of the first cut: `dug=1 dropped=1` on every tour with stock
    //    pinned at 20 against a window of 40, so the shelf could never climb and the conveyor had
    //     quietly become a cap at wherever the shelf happened to be standing.  Requiring two in
    //      before one goes out guarantees net growth while the shelf is below the window, and the
    //       ordinary over-the-window whittle takes over once it gets there.
    //  AND THE DRY TOUR IS THE ONE THAT MOST NEEDS THE ROLL (2026-08-07).  The paragraph above has
    //   the saturated case exactly backwards, and both players sat in it: `dug=0 dropped=0 stock=34`
    //    tour after tour, against a window of 40 — never full, so no over-the-window whittle, and
    //     never digging, so no roll.  A deadlock, and it is the owner's sentence word for word: a
    //      small pool that won't roll over.
    //  The error was reading a dry wander as "there is nothing out there".  Usually it means the
    //   opposite: the wander came up dry BECAUSE the shelf holds everything within reach, and the
    //    skip set built from that shelf is what emptied the pool.  Supply is not absent, it is held.
    //     Dropping a record un-barrens its path (just below) and hands it straight back to the
    //      wander — so at saturation the whittle is not a loss of supply, it is the ONLY source of it.
    //  Self-limiting, which is why it needs no rate of its own: drop one on a dry tour, and the next
    //   tour finds exactly that one, digs 1, and `dug === 1` blocks the roll — so the shelf sits at
    //    its ceiling and rotates one record every couple of tours instead of freezing. The strictly-
    //     slower rule that the `dug > 1` guard exists to protect is untouched, because the case it
    //      was measured on (`dug=1 dropped=1` pinning a growing shelf) still takes neither branch.
    let FLOOR = +(w.c.tour_floor_stock || 16)
    if (over < 1 && recs.length > FLOOR) {
        if (dug > 1) over = +(w.c.tour_roll || 1)
        else if (dug < 1) over = +(w.c.tour_dry_roll || 1)
    }
    let radio = w.o({ Radio: 1 })[0]
    let playing = radio ? radio.c.rec : null
    // NO PIER MAY BE ON THIS RECORD WHEN WE WHITTLE IT (the owner, 2026-08-07: "no Pier can be
    //  cursoring that Record before we can whittle it.  it's messy.").  And it needs NO cursor
    //   protocol — the fact is already ours, locally, on the serve side: `rec.c.want_ts` is stamped
    //    by Repli_serve_want every time any Pier asks for a page of this record (it exists for the
    //     release-after-serve sweep, which holds a rec's bytes while a sink is still asking).  A
    //      record somebody is pulling therefore has a FRESH want_ts, and that is the whole test.
    //  This is the difference between the old machine and this one.  The old Radios.svelte kept a
    //   per-client cursor ON THE BROADCASTER, advanced by `orecord` reports over the wire, and got
    //    out of step exactly as often as the wire did.  Here nothing crosses, nothing is remembered
    //     per listener, and nothing can disagree: we observe our OWN serving and draw the obvious
    //      conclusion.  A quiet Pier simply stops holding records, which is correct.
    //  Generous window (10 min): a listener pulls a whole preview and then plays it for minutes
    //   without asking again, so a tight hold would whittle the very track they are mid-way through.
    //    If every record is held the wheel simply does not turn this time — the Mag grows a little
    //     and the next turn tries again.  That is the safe direction to fail in.
    let hold = (w.c.tour_hold_ms == null ? 600000 : +w.c.tour_hold_ms)
    let nowms = Date.now()
    let held = 0
    let dropped = 0
    // WHICH ALBUM A RECORD BELONGS TO, free and local.  `sc.album` is stamped from the file's tags
    //  but only `if (info.album)` (Ra.g:1157), so an untagged track has none — fall back to the
    //   directory the path sits in, which is what "album" means on disk anyway.  Loose tracks at a
    //    share's root all share the '' bucket, which is the right answer: they are one pile.
    const album_of = (r) => {
        if (r.sc.album) return String(r.sc.album)
        let p = String(r.sc.path || '')
        let i = p.lastIndexOf('/')
        return i > 0 ? p.slice(0, i) : ''
    }
    // DROP FROM THE FATTEST ALBUM, NOT THE GLOBAL HEAD (2026-08-07, from simulating the algorithm
    //  against the owner's report that "two of them only have one track each" in a 5-album crate).
    //  A plain oldest-first whittle is ALBUM-BLIND, and that single fact — not the meander, not the
    //   weights — is what starves small albums.  The shelf is a moving window, so its composition is
    //    an EQUILIBRIUM rather than an accumulation: album i gains at its draw probability p_i and
    //     loses at held_i/W, which settles at held_i = W·p_i.  With p_i proportional to album size,
    //      a [40,20,12,4,2] collection at W=24 settles at [12.3, 6.2, 3.7, 1.2, 0.6] — simulation
    //       measured [12.5, 6.2, 3.7, 1.05, 0.48], the owner's symptom to the decimal.
    //  This also kills the obvious fix: weighting the DRAW by each album's remaining tracks changes
    //   nothing, because at equilibrium remaining is itself proportional to total, so it reduces to
    //    the same proportional rule.  No draw weighting can fix an album-blind whittle — but making
    //     the whittle fair fixes it under EVERY weighting, and costs the big album nothing: the
    //      simulated shelf lands on [6,6,6,3,2] and the time-with-≤1-track goes 52%/75% → 0%/0%.
    //  Equalising is a max-min allocation done the cheap way: each turn, retire the oldest record of
    //   whichever album currently has the most on the shelf.  Counts come from the LIVE shelf (not
    //    the droppable subset) because representation is the thing being equalised, and the shelf is
    //     bounded at 44, so recounting per drop is trivial beside the file IO this verb already does.
    let droppable = []
    for (const r of recs) {
        if (r === playing) continue
        if (r.c.want_ts && (nowms - r.c.want_ts) < hold) {
            held = held + 1
            continue
        }
        droppable.push(r)
    }
    // what every listener heard goes first (the listeners' cursor): when any of it is droppable, the whittle takes only
    //  from it, so nobody listening loses a track they haven't started.  None of it droppable ⇒ the plain whittle.
    if (hunger && hunger.now.length) {
        let spent = {}
        for (const id of hunger.spent) spent[id] = 1
        let worn = droppable.filter((r) => spent[String(r.sc.id)])
        if (worn.length) droppable = worn
    }
    while (over > 0 && droppable.length) {
        let counts = {}
        for (const r of this.Ra_recs(shelf)) {
            let a = album_of(r)
            counts[a] = (counts[a] || 0) + 1
        }
        // strictly-greater, so among equally-fat albums the FIRST wins — and droppable is in shelf
        //  order, oldest first, so this is the oldest record of the most-represented album.
        let best = -1
        let bi = -1
        let i = 0
        while (i < droppable.length) {
            let c = +(counts[album_of(droppable[i])] || 0)
            if (c > best) { best = c; bi = i }
            i = i + 1
        }
        if (bi < 0) break
        let r = droppable.splice(bi, 1)[0]
        // UN-BARREN THE PATH WE ARE LETTING GO OF.  A path gets marked barren when stocking it added
        //  no record — and the commonest reason for that is simply that WE ALREADY HOLD IT.  That
        //   reason expires the instant we whittle the holding away.  Without this the two mechanisms
        //    quietly eat the collection: every path gets marked while its record sits on the shelf,
        //     the wheel then whittles the record, and the track can never be found again.  Fine
        //      tonight, a crate that starves itself over a week — the worst kind of bug to ship.
        //  Records carry a base-relative path and barren is keyed fully qualified, so clear the bare
        //   key and any base-prefixed form of it.  Bounded by the 4096 cap, once per 90s.
        if (r.sc.path) {
            let bar = this.top_House().c.dig_barren
            let want = String(r.sc.path)
            if (bar) {
                for (const k of Object.keys(bar)) {
                    if (k === want || k.endsWith('/' + want)) delete bar[k]
                }
            }
        }
        await this.Ra_rec_drop(shelf, String(r.sc.id))
        // TELL THE MIRRORS (2026-08-08, §3.9): this whittle is the biggest silent retirer in the
        //  live app — every ~90s a HEALTHY tab drops a record its friends' mirrors still list, and
        //   no delete ever crossed the wire (the goner-diff, Repli_sent_se, has callers only in
        //    Books).  The stale mirror then asks for the dead id forever: the `serve want … no
        //     record for id` storm, symmetric on both tabs.  Ledger the id here (runtime .c, never
        //      snapped); the share beat flushes it to every registered caster via Repli_retire —
        //       the wire's own withdrawal line, whose receive side already handles paged mirrors.
        shelf.c.retire_due = shelf.c.retire_due || []
        shelf.c.retire_due.push(String(r.sc.id))
        over = over - 1
        dropped = dropped + 1
    }
    if (dug > 0) {
        st.sc.toured = (+(st.sc.toured || 0)) + dug
        st.bump()
    }
    // MARK EVERY TURN OF THE WHEEL, INCLUDING A DRY ONE (2026-08-07, within an hour of writing it).
    //  The first cut marked only `dug > 0 || dropped > 0`, so a tour whose wander came up dry left NO
    //   TRACE AT ALL — and a conveyor that has quietly stopped then looks exactly like one that is
    //    running fine, which is the precise shape of every bug on this page.  Caught by reading the
    //     live ring: `advertise` still beating (so the share beat, and therefore this verb, was
    //      certainly running) with not one `tour` mark behind it.  Once per 90s is ~40 marks an hour
    //       against a 1200 ring — the silence was never worth the room it saved.
    //  `dug=0` is the honest and interesting reading: the meander found nothing the shelf did not
    //   already hold.  That is the signal that the tour has run out of collection to tour, and it
    //    should be visible rather than inferred from an absence.
    // HOW BIG IS THE COLLECTION, ACTUALLY.  Every stall on this page has been ambiguous in the same
    //  way: a tour reporting dug=0 looks identical whether the crate holds 23 tracks (nothing to find,
    //   working perfectly) or 2000 (the wander cannot reach them).  The meander's learn map already
    //    holds the answer for free — it records the true `audio` count of every directory it has ever
    //     stood in — so read it out beside the shelf.  `dirs` is how much of the tree has been seen at
    //      all, `known` how much music was found there, `open` how much of that is still drawable.
    //       known ≈ stock means a small collection; known >> stock with open>0 means starvation.
    let ml = this.top_House().c.meander_learn || {}
    let mdirs = 0
    let mknown = 0
    let mopen = 0
    for (const k of Object.keys(ml)) {
        mdirs = mdirs + 1
        mknown = mknown + (+(ml[k].audio || 0))
        mopen = mopen + (+(ml[k].open == null ? ml[k].audio || 0 : ml[k].open))
    }
    // NAME THE RICHEST PLACES THE WANDER HAS STOOD.  `dirs=37 known=24` says the walk is in a tree of
    //  mostly-empty directories, but not WHICH tree — and "the wander is exploring the wrong place"
    //   and "the crate really is small" are indistinguishable without the names.  Three keys is
    //    enough to recognise a music library, or to see that we are wandering a source repo.
    let top = Object.keys(ml).filter((k) => (+(ml[k].audio || 0)) > 0).sort((a, b) => (+(ml[b].audio || 0)) - (+(ml[a].audio || 0))).slice(0, 3)
    this.Radio_trace(null, { ev: 'tour', dug: dug, dropped: dropped, held: held, stock: this.Ra_recs(shelf).length,
        dirs: mdirs, known: mknown, open: mopen, top: top.map((k) => (k || '/') + ':' + ml[k].audio).join(' '),
        // `flap` answers the one question `known` ticking down asked: does a directory's file listing
        //  DISAGREE with itself between visits?  Non-zero means expand() is partial and every count
        //   here is a floor, not a total; zero over a long session means the share really is this small.
        flap: +(this.top_House().c.meander_flap || 0), flapd: +(this.top_House().c.meander_flapd || 0),
        flapat: this.top_House().c.meander_flap_at || '', died: this.top_House().c.meander_last || '',
        skip: Object.keys(skip).length, base: st.c.dig_base, picks: tpicks, got: tgot,
        // THE LADDER, AUDITABLE.  `base` says which base this tour used; it never said whether that
        //  was a reasonable place to have started.  `wgt` is the weight vector the draw actually saw
        //   (music/''/testsounds, in ladder order) and `yield` the rate:dug behind it — so a tour that
        //    keeps starting somewhere barren is visible as a WEIGHT that has not moved, rather than
        //     inferred from a run of dry marks.  The whole point of Stoker_base_pick is that these
        //      numbers drift; an instrument that cannot show them drifting cannot show it working.
        wgt: st.c.dig_wgt || '', yield: ['music', '', 'testsounds'].map((b) => { let e = (this.top_House().c.dig_base_stat || {})[b]; return (b || '/') + ':' + (e ? (Math.round(e.rate * 100) / 100) + '/' + e.dug : '-') }).join(' '),
        hit: thit, dup: tdup, bad: tbad, rounds: rounds,
        barren: Object.keys(this.top_House().c.dig_barren || {}).length, err: st.c.dig_err || '' })
    return dropped

// Stoker_has_audience — has ANY pier of the live self been heard in the last 10 minutes?  `heard_at`
//  is the hear funnel's own stamp (.c, every sealed frame), so a friend online — listening, mirroring
//   my catalog, or just pulsing — counts, and a box nobody has spoken to for ten minutes does not.
//    Generous on purpose: this only rests a rotation, it never stops a fill.
Stoker_has_audience():
    let me = this.Swarm_live_self ? this.Swarm_live_self() : null
    let pg = me && this.Swarm_peering ? this.Swarm_peering(me) : null
    if (!pg) return false
    let now = Date.now()
    for (const p of pg.o({ Pier: 1 })) {
        if (p.c && p.c.heard_at && (now - p.c.heard_at) < 600000) return true
    }
    return false

// ── THE LISTENERS' CURSOR (the owner 2026-11-09: "a cursor for what the client has listened to, stored in a Mag on our
//  side … joined to radiostock to know if they're nearly out … 90% of visits find it all ready").  The old ruling (below,
//   at the whittle: "NO CURSORS", 2026-08-07) was against a cursor the BROADCASTER advanced off wire reports and that got
//    out of step; this one is a SET, not a position, so a lost report costs one track of accuracy and nothing else.
//  The listener's tab tells the source each time one of the source's tracks STARTS (Stoker_tell_listened, off
//   Radio_open — a served page is not news: a listener warms the opening of every card on the mirror).  The source
//    keeps, per listener, which of its tracks they've started:
//      w (the radio world)
//        Mag:Listening                     ← .jamsend/listening/toc.snap
//          Listener:<their prepub>,at:<ms they last started one>
//            Heard,of:<rec id>             ← only ids still on the shelf (the join prunes the rest)
//  Joined to the shelf (Stoker_hunger), it says how many tracks each listener has left unheard.  The tour (Stoker_tour)
//   stocks a full shelf only when a listener started something in the last 10 min AND has fewer than 8 left, and its
//    whittle drops what every such listener has heard first.  A visitor who hears a few tracks costs nothing.
//  ON ONLY WHERE `w.c.listening` IS SET — the daemon sets it (scripts/daemon/main.ts, at share arm).  A tab keeps the
//   old gate (any friend heard in 10 min), and no Book grows the Mag.

// Stoker_tell_listened — the listener's half: a friend's track started here, so tell its source.  Live only (humdinger):
//  a Book's plays are fixtures.  Fire-and-forget through the station, like every swarm frame.
//  With `secs` it is the other report: that track has just ended here after `secs` of play (Radio_open, at the next one).
//  With `stay` it is the third: "still on the page" — `secs` more of it (every 20s, Radio_hide_arm) — the one a dying tab can't lose.
Stoker_tell_listened(w, rec, secs, stay):
    let M = this.top_House()
    if (!M.c.humdinger || !rec || !rec.sc.id) return 0
    let me = this.Radio_pub(w) || ''
    let pub = this.Ra_pub_of ? String(this.Ra_pub_of(rec) || '') : ''
    if (!pub || pub === me) return 0
    let played = secs != null && !stay
    if (!played && !stay) this.Radio_heard_note(rec.sc.id)
    let live = this.Swarm_live_self ? this.Swarm_live_self() : null
    let A = M.o({ A: 'Clustation' })[0]
    let sw = A ? A.o({ w: 'Swarm' })[0] : null
    if (!live || !sw || !this.Swarm_deliver) return 0
    if (pub === String(live.sc.prepub || '')) return 0
    try {
        let fr = { kind: 'listened', page: this.Swarm_page(live), id: String(rec.sc.id) }
        if (played || stay) fr.secs = Math.round(+secs || 0)
        if (stay) { fr.stay = 1; fr.id = 'here:' + Math.floor(Date.now() / 20000) }
        return this.Swarm_deliver(sw, live, pub, fr) ? 1 : 0
    } catch (er) { return 0 }

// Stoker_listened — the source's half (Swarm_listened, a sealed friend only): `who` started our track `id`
//  A report carrying `secs` is the track ENDING there (Stoker_tell_listened): it counts, and leaves the cursor alone.  So does `stay`
//   (still on the page, `secs` more; its id is a 20s slot, never a track).  An older source would read a stay as a track ending —
//    its id names no Record, so it lands only in that source's tally as 20 more `secs` (under 30s, never a `played`).
Stoker_listened(who, id, secs, stay):
    let w = this.top_House().c.radio_w
    // the per-friend count (Repli_tally) — every source, not only one keeping the listening cursor
    if (w && who && id && this.Repli_tally) this.Repli_tally(this.Radio_pub(w) || '', String(who), stay ? 'stayed' : secs != null ? 'played' : 'heard', String(id), secs)
    if (secs != null || stay) return 1
    if (!w || !w.c.listening || !who || !id) return 0
    let mag = w.oai({ Mag: 'Listening' })
    let L = mag.oai({ Listener: String(who) }, { at: Date.now() })
    if (!L.o({ Heard: 1, of: String(id) }).length) L.i({ Heard: 1, of: String(id) })
    w.c.listening_dirty = 1
    return 1

// Stoker_hunger — the join: each listener heard in the last 10 min, and how much of the shelf they haven't started.
//  Prunes Heard rows whose track has left the shelf, so a Listener never outgrows it.  Returns null when the cursor is
//   off, else { now: [{ who, left, heard }], hungry: the one with least left if under LOW, spent: ids every one of them
//    has heard }.  (A `mute` count of friends who never report — an older tab, served the old way — went 2026-11-22:
//     every client since 2026-11-10 sends `listened`.)
Stoker_hunger(w, shelf):
    if (!w || !w.c.listening) return null
    let mag = w.o({ Mag: 'Listening' })[0]
    let ids = {}
    for (const r of this.Ra_recs(shelf)) ids[String(r.sc.id)] = 1
    let n = Object.keys(ids).length
    let LOW = +(w.c.listening_low || 12)
    let RECENT = +(w.c.listening_recent_ms || 600000)
    let out = { now: [], hungry: null, spent: [] }
    let nowms = Date.now()
    if (!mag) return out
    let counts = {}
    for (const L of mag.o({ Listener: 1 })) {
        let heard = 0
        for (const h of L.o({ Heard: 1 })) {
            if (!ids[String(h.sc.of)]) { L.drop(h); w.c.listening_dirty = 1; continue }
            heard = heard + 1
        }
        if (!(nowms - (+(L.sc.at || 0)) < RECENT)) continue
        let row = { who: String(L.sc.Listener), left: n - heard, heard: heard }
        out.now.push(row)
        for (const h of L.o({ Heard: 1 })) counts[String(h.sc.of)] = (counts[String(h.sc.of)] || 0) + 1
        if (row.left < LOW && (!out.hungry || row.left < out.hungry.left)) out.hungry = row
    }
    if (out.now.length) {
        for (const id of Object.keys(counts)) {
            if (counts[id] === out.now.length) out.spent.push(id)
        }
    }
    return out

// Stoker_listening_keep — the Mag kept in its own file under the app's corner, read once and written when it changed.
//  The source of truth is what listeners said; a lost file only makes everyone look fresh again (the cool direction)
async Stoker_listening_keep(w):
    if (!w || !w.c.listening) return 0
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (!nav || !nav.read_file || !nav.write_file) return 0
    let dir = APP_DATA_DIR + '/listening'
    if (!w.c.listening_opened) {
        w.c.listening_opened = 1
        let text = null
        try { text = await nav.read_file(dir, 'toc.snap') } catch (er) { text = null }
        let C = null
        if (text) { try { C = this.decode_wh_lines(text).C } catch (er) { C = null } }
        if (C && C.sc.Mag === 'Listening') {
            let mag = w.oai({ Mag: 'Listening' })
            for (const L of C.o({ Listener: 1 })) {
                let mine = mag.oai({ Listener: String(L.sc.Listener) })
                if (!(+(mine.sc.at || 0) >= +(L.sc.at || 0))) mag.oai({ Listener: String(L.sc.Listener) }, { at: +(L.sc.at || 0) })
                for (const h of L.o({ Heard: 1 })) {
                    if (!mine.o({ Heard: 1, of: String(h.sc.of) }).length) mine.i({ Heard: 1, of: String(h.sc.of) })
                }
            }
            console.log('👂 listening cursor opened — ' + mag.o({ Listener: 1 }).length + ' listener(s)')
        }
    }
    if (!w.c.listening_dirty) return 0
    let mag = w.o({ Mag: 'Listening' })[0]
    if (!mag) return 0
    w.c.listening_dirty = 0
    let out = await this.enWaft(mag)
    if (out.errors && out.errors.length) { console.log('👂⚠ listening cursor will not encode — ' + String(out.errors.join('; ')).slice(0, 200)); return 0 }
    try { await nav.write_file(dir, 'toc.snap', out.snap) } catch (er) { w.c.listening_dirty = 1; console.log('👂⚠ listening cursor not written — ' + String(er && er.message || er)); return 0 }
    return 1

// Stoker_mag_draw — the CULTURE trace of a churn (Radio_spec §2.3): every dig round that
//  landed tracks mints one %Cloud draw of %Card referring rows on the radiostocking %Mag,
//   so the machine is constantly producing Mag — what got drawn, when, as legible culture
//    beside the stock (which pages under %Mag:shuffle now — Mag_todo §1; this trace Mag still
//     REFERS by id, never contains).  Ephemeral-shelf law: keep the last 8 draws, drop the oldest.
Stoker_mag_draw(st, w, shelf, pub, had):
    let sh = this.Ra_home_radiostocking(w, pub)
    let mag = sh.oai({ Mag: 'Musica' })
    // OWED, with Ra_mag_shuffle's twin (Mag_todo §0.1 item 2, measured but not landed 2026-08-05):
    //  `if (pub && !mag.sc.pub) mag.sc.pub = String(pub)` — the mag's wire identity.  Find on the
    //   stable key then stamp, so a pre-existing bare mag migrates instead of gaining a twin.
    let di = (st.c.draw_i || 0) + 1
    st.c.draw_i = di
    let cl = null
    for (const r of this.Ra_recs(shelf)) {
        if (had[r.sc.id]) continue
        if (!cl) {
            cl = mag.i({ Cloud: 1, randomic: 'dig' + di })
            cl.c.repli_loc = ['Cloud', 'randomic']
        }
        let card = cl.i({ Card: 1, id: r.sc.id })
        if (r.sc.title) card.sc.title = r.sc.title
        if (r.sc.artist) card.sc.artist = r.sc.artist
        if (r.sc.album) card.sc.album = r.sc.album
    }
    if (!cl) return
    let clouds = mag.o({ Cloud: 1 })
    let over = clouds.length - 8
    let k = 0
    while (k < over) {
        mag.drop(clouds[k])
        k = k + 1
    }
    mag.bump()

// one DIG: wander the bases, stock what the wander found, count what is NEW on the shelf.
//  Ra_stock_one is idempotent (a standing enid resurrects; a standing %Record just re-finds) —
//   so newness is the shelf's record count moving, never the verb's return.
//  The starting base ROTATES per dig (st.c.dig_i): a first-base-wins ladder STARVED testsounds
//   entirely — while music/ yielded, the human's new flacs there could never appear.  Music
//    still leads the cycle; a dry base falls through to the next in rotated order.
//  ON A LIVE PAGE that rotation is now WEIGHTED by each base's decaying yield (Stoker_base_pick),
//   because a uniform rotation gave a testsounds of eight files a third of every dig — see the
//    measured note there.  A driven world keeps the plain `dig_i` rotation, byte for byte.
// Stoker_barren — remember a source path that can never grow the shelf (a duplicate of audio we
//  already hold, or a file that will not read|decode).  Fully qualified, because the same relative
//   path under two bases is two different files.  On the House so it outlives a stoker rebuild,
//    bounded like meander_learn — past the cap we stop LEARNING, never stop walking.
Stoker_barren(base, p):
    let barren = this.top_House().c.dig_barren || (this.top_House().c.dig_barren = {})
    if (Object.keys(barren).length < 4096) barren[(base ? base + '/' : '') + p] = 1

// Stoker_base_stat — WEIGHT THE BASE LADDER BY WHAT EACH BASE ACTUALLY GIVES (2026-08-08, the
//  owner: "it hangs around testsounds/ far too much, all the legs confuse it").  The ladder above
//   rotated `dig_i + 1` uniformly over three bases, so a `testsounds` of EIGHT FILES took a full
//    THIRD of every dig's first attempt — the identical uniform-over-branches mistake that
//     Crate_nav_meander's learned weights were built to cure, sitting one layer higher up and
//      still uncured.  Sharper here than there, for two reasons: the bases OVERLAP ('' is the
//       share root and already contains both the others, so testsounds was reachable on two
//        starts in three), and a dig start is expensive — a dry base costs a whole 24-hop meander.
//  So each base keeps a DECAYING YIELD and the start is drawn proportional to it.  The same
//   two-quantity discipline the meander proved: `rate` is what a base is giving NOW — it decays,
//    so a spent crate falls away — while `dug` is the honest lifetime total and only ever sets the
//     FLOOR, sqrt-priced, so a base that once held hundreds stays cheaply reachable for when
//      whittling re-opens it.  Nothing is ever written off, and nothing is written off BY NAME.
//  Optimistic birth (rate 2) so an unprobed base is always tried early: writing a base off before
//   ever seeing it is the whole failure mode in a small collection.
//  MEASURED offline over four synthetic yield shapes before landing (scratchpad/ladder_sim.mjs),
//   600 digs each.  On the owner's shape (music 4000 / root 600 / testsounds 8) testsounds' share
//    of starts falls 33% -> 9% and its wasted attempts 200 -> 52, while it still lands all eight of
//     its tracks.  On the INVERTED shape — the music really is in testsounds — its share rises
//      33% -> 81%, which is the proof this follows the music instead of encoding a grudge.  With
//       nothing anywhere the draw stays uniform, because no information must mean no bias.
Stoker_base_stat(base):
    let m = this.top_House().c.dig_base_stat || (this.top_House().c.dig_base_stat = {})
    let e = m[base]
    if (!e) e = m[base] = { rate: 2, dug: 0, tries: 0 }
    return e

// one dig attempt's verdict, folded in.  A DRY MEANDER COUNTS, and it is the strongest signal
//  there is: a base whose every file is already held or learned barren returns NO PICKS AT ALL
//   (Stoker_barren has marked them), which is exactly what testsounds does once its eight are
//    shelved.  A version that learned only from bases which returned picks would leave the one
//     base we most need to demote sitting at its birth weight for ever — the instrument failing
//      to record the case it was built for, the same shape as every other bug in this file.
Stoker_base_learn(base, landed):
    let e = this.Stoker_base_stat(base)
    e.tries = e.tries + 1
    e.dug = e.dug + landed
    e.rate = e.rate * 0.7 + landed * 0.3

// Stoker_base_pick — the φ sweep over the weighted CDF: the same low-discrepancy step
//  Crate_nav_meander's slot cursor uses, for the same reason.  An iid re-roll over three buckets
//   is a coupon collector, so the ladder re-treads one base while another waits; a Kronecker step
//    of 0.618 lands each successive start ~0.618 of the CDF from the last, so three roughly-equal
//     bases are covered in three digs with no repeat and no gap, and a base worth three times
//      another still gets three times the starts.
//  `Math.round` (not ceil) on the live term deliberately: ceil would floor every positive rate at
//   1 and the sqrt regret floor below could then never be reached, since an EMA decays toward zero
//    asymptotically and never arrives.  Rounding lets a rate below 1/16 read as spent, which is
//     the only way the floor can ever take over.
Stoker_base_pick(st, bases):
    let weights = []
    let total = 0
    for (const b of bases) {
        let e = this.Stoker_base_stat(b)
        let live = Math.round(e.rate * 8)
        let floor = Math.max(1, Math.ceil(Math.sqrt(1 + e.dug)))
        let wgt = live > 0 ? live : floor
        weights.push(wgt)
        total = total + wgt
    }
    if (st.c.base_n == null) st.c.base_n = this.prandle(9973)
    st.c.base_n = st.c.base_n + 1
    let r = Math.floor(total * ((st.c.base_n * 0.6180339887498949) % 1))
    if (r >= total) r = total - 1
    let k = 0
    while (k < weights.length - 1 && r >= weights[k]) { r = r - weights[k]; k = k + 1 }
    st.c.dig_wgt = weights.join('/')
    return k

async Stoker_dig(st, w, shelf, nav, skip):
    let before = this.Ra_recs(shelf).length
    // A DIG WITHOUT A SKIP SET IS ALWAYS A MISTAKE, so build the default here rather than trusting
    //  every caller to remember.  Stoker_look's own dig loop passes none, and an unfiltered meander
    //   does two harmful things at once: it re-reads whole audio files we already hold (the enid is a
    //    sha256 of the bytes, so a duplicate is only discovered after the entire read), and — since
    //     the learn map records `open` from the FILTERED pool — it writes every branch back to
    //      "fully open", wiping the openness the tour just learned.  One sleeping caller was enough
    //       to undo the weighting whenever it woke.  Same set the tour builds: what we hold, plus
    //        what has been learned barren.
    //  Live pages only (`humdinger`), the same predicate the weighting and hop budget use: handing a
    //   driven world a skip set it never used to get would change the meander's pool and therefore
    //    every stocking Book's draw sequence.  MusuStock is exactly that Book.
    if (!skip && this.top_House().c.humdinger) {
        skip = {}
        for (const r of this.Ra_recs(shelf)) {
            if (r.sc.path) skip[String(r.sc.path)] = 1
        }
        let bar0 = this.top_House().c.dig_barren
        if (bar0) {
            for (const k0 of Object.keys(bar0)) skip[k0] = 1
        }
    }
    // RESET THE ELECTRODES HERE, NOT INSIDE THE BASE BLOCK (2026-08-07).  They used to be zeroed
    //  after `if (!picks.length) continue`, so a dig where EVERY base returned nothing never touched
    //   them and the trace kept reporting the last successful dig's numbers — for hours.  That is
    //    precisely the state a WORKING barren filter produces (everything nearby is already held or
    //     known fruitless), so the instrument reported `dup=2 picks=2 base=testsounds` frozen in
    //      amber and I read it as the filter failing.  It was not: testsounds has eight files, all
    //       eight were marked, and the wander had correctly run out of places to look.
    //  A stale reading is worse than no reading, because it is indistinguishable from a live one.
    //   Same lesson as the silent dry tour and the mirror-merge mark, for the third time tonight.
    st.c.dig_base = ''
    st.c.dig_picks = 0
    st.c.dig_got = 0
    st.c.dig_hit = 0
    st.c.dig_dup = 0
    st.c.dig_bad = 0
    st.c.dig_err = ''
    let bases = ['music', '', 'testsounds']
    // TESTSOUNDS IS A PLUMBING PROOF, NOT A COLLECTION (2026-09-06, the daemon's own log: "dig[idle] … base=
    //  testsounds picks=2 got=2" between real tours, with 40 real records on the shelf — and those eight fixture
    //   clips then rode the circulation fill into eed's pool as if they were music).  main.ts already rules it
    //    for the muse ("finding those instead of a real collection is precisely the proves-plumbing-means-nothing
    //     outcome MUSIC= exists to end"); the digger never got the memo.  LIVE ONLY, and only once a real base has
    //      yielded even once: a dev checkout with nothing else still digs its eight so the plumbing proves, and a
    //       driven world (no humdinger — MusuStock) keeps the plain three-base rotation its fixtures were cut from.
    if (this.top_House().c.humdinger) {
        let realDug = +(this.Stoker_base_stat('music').dug || 0) + +(this.Stoker_base_stat('').dug || 0)
        if (realDug > 0) { bases = ['music', ''] }
    }
    let start = (st.c.dig_i || 0) % bases.length
    st.c.dig_i = (st.c.dig_i || 0) + 1
    // LIVE PAGES ONLY (`humdinger`), the same predicate the weighting, the hop budget and the skip
    //  set already use — and for the same unmovable reason: the starting base decides which tracks
    //   a dig stocks, so a driven world must keep the plain rotation or every stocking Book needs
    //    re-recording.  MusuStock is exactly that Book, and that bill is one we cannot pay tonight.
    if (this.top_House().c.humdinger) start = this.Stoker_base_pick(st, bases)
    let bi = 0
    while (bi < bases.length) {
        let base = bases[(start + bi) % bases.length]
        bi = bi + 1
        // the shelf count across THIS BASE's attempt — `before` is the whole dig's, and the ladder
        //  tries up to three bases, so crediting the dig's total to whichever base ran last would
        //   teach the map the opposite of the truth on any dig that fell through.
        let b4 = this.Ra_recs(shelf).length
        let picks = []
        try { picks = await this.Crate_nav_meander(nav, base, 2, skip) } catch (er) { picks = [] }
        if (!picks.length) { this.Stoker_base_learn(base, 0); continue }
        // THE ELECTRODE (2026-08-07): `landed` alone cannot tell "the wander returned nothing" from
        //  "the wander returned two tracks and neither would stock" — and those want opposite fixes.
        //   The tour's mark reads these, so a dry turn says WHICH kind of dry it was.  .c-only.
        st.c.dig_base = base
        st.c.dig_picks = picks.length
        st.c.dig_got = 0
        st.c.dig_err = ''
        // SECOND ELECTRODE (2026-08-07): the first one said picks=2 got=2 dug=0 — the wander returns
        //  tracks, they stock, and the shelf does not grow.  Two very different causes fit that, and
        //   they want opposite fixes: either the meander IGNORED the skip set (a stale Crate.go on the
        //    tab, or a bug in the filter), or it honoured it and the same AUDIO is reachable under a
        //     second path (the enid is a content hash, so a duplicate file re-finds the standing
        //      record and lands nothing).  `hit` counts picks that were in the skip set: >0 means the
        //       filter is not running, 0 with dug=0 means duplicate content.  One number, two suspects
        //        separated — the discipline this file keeps having to relearn.
        st.c.dig_hit = 0
        if (skip) {
            for (const p of picks) {
                if (skip[p]) st.c.dig_hit = st.c.dig_hit + 1
            }
        }
        st.c.dig_dup = 0
        st.c.dig_bad = 0
        for (const p of picks) {
            // the shelf count ACROSS THIS ONE CALL is the exact test for "did this pick add anything",
            //  and it needs no assumption about id shapes.  The previous version compared the returned
            //   id against a pre-built map and read `dup=0` while the shelf visibly refused to grow —
            //    a measurement that disagreed with the thing it was measuring, so it went.
            let n0 = this.Ra_recs(shelf).length
            let got = null
            try { got = await this.Ra_stock_one(w, shelf, nav, base, p) } catch (er) { got = null; st.c.dig_err = String((er && er.message) || er).slice(0, 60) }
            let n1 = this.Ra_recs(shelf).length
            if (got && got.id) st.c.dig_got = (st.c.dig_got || 0) + 1
            // LEARN THE BARREN PATH.  This pick stocked fine and its id was already on the shelf — so
            //  this file is a second copy of audio we hold, and wandering onto it again can only ever
            //   cost a full read (the enid is a content hash, so the duplicate is unknowable until the
            //    whole file has been read) to land nothing.  Remember it FULLY QUALIFIED and the
            //     wander looks past it forever after.  This is what actually stalled the conveyor:
            //      `hit=0` proved the path filter was working, and the shelf still would not grow.
            //  On the House, not the stoker, so it outlives a stoker rebuild; bounded like meander_learn.
            // BARREN COVERS BOTH KINDS OF NOTHING.  A pick that stocked but added no record is a
            //  duplicate of audio we hold; a pick that returned NULL could not be read or decoded at
            //   all (Ra_stock_one's `if (!raw) return null`, or an undecodable payload).  Either way
            //    this path can never grow the shelf, and either way re-picking it costs a full file
            //     read to learn that again.  Measured on Righto: `picks=1 got=0` every single turn —
            //      one unreadable file, re-read every 90s forever, with the conveyor reporting dry.
            //       That is the same silent-infinite-retry shape as the hopeless decode above, just
            //        cheaper; the cure is the same one — remember, and stop asking.
            if (got && got.id && n1 === n0) {
                st.c.dig_dup = (st.c.dig_dup || 0) + 1
                this.Stoker_barren(base, p)
            } else if (!got || !got.id) {
                st.c.dig_bad = (st.c.dig_bad || 0) + 1
                this.Stoker_barren(base, p)
            }
            if (got && got.id) {
                let rec = this.Ra_rec_find(shelf, { Record: 1, id: got.id })
                if (rec && rec.sc.title) st.sc.last = this.Radio_clean(rec.sc.title)
            }
        }
        // A BASE THAT YIELDED NOTHING IS NOT A BASE THAT ANSWERED (2026-08-07).  This used to `break`
        //  on the first base that returned any picks at all — so once the wander settled into a crate
        //   we already hold entirely, every turn ended there and the other bases were never reached.
        //    Measured on Lefto: four turns running `base=testsounds picks=2 got=2 dug=0` against a
        //     testsounds of EIGHT files, all shelved — then the one turn that happened to use base ''
        //      dug 2 immediately (stock 17→19). The wander was fine; the ladder stopped one rung early.
        //  Break only on a base that actually ADDED something; otherwise fall through and try the next.
        //   Bounded by the same three-base loop, so a fully-stocked share still costs at most one pass.
        this.Stoker_base_learn(base, this.Ra_recs(shelf).length - b4)
        if (this.Ra_recs(shelf).length > before) break
    }
    let after = this.Ra_recs(shelf).length
    let landed = after - before
    if (landed > 0) {
        st.sc.dug = (+(st.sc.dug || 0)) + landed
        st.bump()
    }
    return landed
//#endregion

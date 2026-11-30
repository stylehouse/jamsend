// Radio.g — the RADIO: continuous listening over the Ra chunk machine.  The one wire the
//  pipeline never had: chunk particles (%Preview|%Stream,seq) DECODED and LAID ON THE REAL
//   AudioContext timeline, track after track, forever — press play once and leave it playing.
//  The shape of a listen: dial a %Record off MY stock shelf (Ra_dial_next — the entropy dial),
//   schedule its chunks ahead of the playhead through ONE persistent AudioDecoder per encode
//    (state runs the whole run; it resets only at a `head` chunk, where an encode genuinely
//     opens, dropping that encode's preskip) — and when the timeline reaches the end, the dial
//      turns itself.  %Stream chunks come into being BEHIND the preview: a supply loop runs the
//       demand-driven transcode (Ra_transcode_ensure|advance) while the 32s preview plays, so a
//        track goes from the start via %Stream without ever having existed in full before.
//  PROVISIONING is the STOKER's job (Stoker.g) — a second face particle (%Stoker) with its own detached
//   loop: resurrect standing radiostock first (cheap — the bytes are already cut), then MEANDER
//    the share (Crate_nav_meander — one random wander down, never a scan; the no-enumeration
//     law) and stock what the wander found.  The stoker watches the shelf while the radio plays
//      and digs when FRESH (unheard-this-sitting) runs low; EXHAUSTING the set (the dial finds
//       nothing unheard) makes it churn extra fast.  The radio is how the collection gets
//        walked: it stocks as it listens — and the stoking is VISIBLE, a face in the glass.
//  INSTANT-ON (2026-07-19): the dig is PRE-EMPTED wherever possible.  A commissioner may
//   Stoker_preheat at boot (one churn while the radio is still off — the first ▶ finds stock
//    STANDING); a landing NUDGES a digging radio awake mid-poll (Radio_nudge — never wait out
//     the dig poll — 800ms, Radio_pump_tick's own tail call, NOT the "3s" this said until
//      2026-08-08); and the dial turns ~2s BEFORE the frontier, so the next record's first
//      chunks are decoded and laid AT the seam — gapless, the first bit already standing.
//  THE MUTEX LAW (Sounditron's lesson, load-bearing): nothing here runs under beliefs().  Every
//   loop is a detached setTimeout chain guarded by c.era — pause|skip|replay bump the era and the
//    stale loop falls silent on its next look.  The face reads sc; the machine lives on c.
//  The %Radio particle is the FACE: mainkey value = state (off|digging|playing|paused|starved),
//   sc.face:'Radio' asks the glass to mount the RadioFace component on it (glass_kinds.ts — the
//    generalised stuff rail), sc title|artist|at|of|played|drops are the display.  Commas are
//     sanitized out of title|artist (a comma inside an sc value would cut the snap line).

//  THE RADIO FAMILY (split out of one 5,600-line Radio.g, 2026-11-22 — Radio_todo §0.t): one ghost per organ, all
//   depositing onto the same House, so a method's FILE is all that moved — every this.Radio_*|Stoker_*|Riffle_*|Dial_*
//    call is unchanged.
//    Radio.g     the face and its controls, the reactions (heart · meh · nay · keep), the lockscreen card (this file)
//    Playhead.g  the pump (the detached listen loop), the decoder, the file road — what is playing
//    Dial.g      what plays next: sources, the dial, the dial on rows (Dial_decide), the lineup
//    Stoker.g    provisioning on any host: watch the shelf, dig, the listeners' cursor
//    Riffle.g    the display deck — rifle through a collection

//#region face — the %Radio particle (find-or-create; the glass mounts RadioFace on sc.face)
Radio_ensure(w):
    let radio = w.o({ Radio: 1 })[0]
    if (!radio) {
        radio = w.i({ Radio: 'off', face: 'Radio' })
        radio.c.up = w
    }
    radio.c.w = w
    // HEARD IS DURABLE NOW (2026-09-04, Radio_circuit_todo §1b).  This used to hang a `radio.c.heard`
    //  bag here — a 100-cap runtime map of bare ids that died on every reload, so the dial cheerfully
    //   replayed the same tracks after a refresh, and Mag_todo §8's "ABSOLUTELY durable … keep OBLIQUE
    //    track of Records heard" had no home for six weeks.  The set is now `%Mag:heard,pub:<me>` under
    //     my own identity (Heard.g), read through Radio_heard below: same {id:1} shape, same skip, but
    //      it survives the reload and ages by heard_ttl instead of by a cap.
    // WAKE ON A CROSS-PIER LANDING (the missing twin of the stoker's Radio_nudge): the local dig
    //  nudges a digging radio the moment a track stands (Stoker_look), but a friend's chunk crossing
    //   the wire had NO such wake — it landed and the playhead waited out its dig poll (800ms; this
    //    said "3s" until 2026-08-08) — the "why isn't it audible in a second" gap.  Repli fires
    //     w.c.repli_on_land when an inbound chunk fills; nudge on it, so a friend's first preview
    //      starts the instant it crosses.  Cheap and idempotent (a nudge only pumps when the radio
    //       is 'digging', and only marks the lineup stale when it is 'playing' — see Radio_nudge);
    //        re-registered per ensure is harmless.
    w.c.repli_on_land = (ww) => { try { this.Radio_nudge(ww) } catch (er) {} }
    return radio

Radio_state(radio, state):
    let was = radio.sc.Radio
    radio.sc.Radio = state
    radio.bump()
    // GUARDED AT THE CALLSITE, not just inside: this is a COSMETIC proposal to the glass, and
    //  Radio_state is the state machine every transition flows through.  A throw here — a missing
    //   House, a Vyto that refuses — must never be able to stop the music.
    if (was !== state) { try { this.Radio_focus_tell(radio, state) } catch (er) {} }
    // and news to a page whose arrival is a compartment (RadioPage.g RadioPage_news: a press or a crossover reads the state)
    if (was !== state && this.RadioPage_news) { try { this.RadioPage_news(radio.c.w) } catch (er) {} }
    // and what the audio DID, taped (RadioPage.g RadioPage_heard_sound — AtheoryArrive_todo §7 rung 4, observation only)
    if (was !== state && this.RadioPage_heard_sound) { try { this.RadioPage_heard_sound(radio, state, was) } catch (er) {} }

// Radio_focus_tell — THE PANEL OVER THE GUTS (the human 2026-08-07: "the underworld situation, all the
//  machinery leading up to the radio getting on, then the radio swallows it all like a panel being placed
//   over the top of all them guts").  Vyto has had the mechanism the whole time — Vyto_focus swells the
//    focused cell by FOCUS_BOOST and compresses every sibling by FOCUS_SHRINK, ~88× in area — but nothing
//     outside its own Book ever proposed anything, so the live glass only ever showed the even cut.
//  The proposal is exactly the state machine the listener already feels.  DIGGING and OFF are the
//   underworld: no focus, so the stoker, the transfer meter, the shuffle pool and the crate all hold
//    their own ground and you can watch the machinery hunt for something to play.  PLAYING is the panel:
//     focus the %Radio and every one of those cells compresses to a margin around it.  STARVED releases
//      again on purpose — the music stopped and the guts are once more the interesting thing, which is
//       the same judgement the starve note makes in words.
//  A PROPOSAL, NOT A COMMAND (Vyto_focus's own word): the governor decides, and a world with no glass
//   commissioned simply has no Vyto to hear it (vaguely_ponder: /Radio's Cello has none, and an insisting i_elvisto
//    warned on every play).  Live page only — a driven world must keep the even cut
//    its fixtures recorded, and humdinger is the standing predicate for exactly that distinction.
Radio_focus_tell(radio, state):
    let SH = this.top_House()
    if (!SH || !SH.c.humdinger) return
    let want = (state === 'playing') ? 'Radio' : null
    if (SH.c.radio_focus === want) return
    SH.c.radio_focus = want
    try {
        if (want) SH.vaguely_ponder('Vyto/Vyto', 'Vyto_focus', { on: want })
        if (!want) SH.vaguely_ponder('Vyto/Vyto', 'Vyto_focus', { release: 1 })
    } catch (er) {}

// commas cut snap lines; long titles cut cells.  Same sanitizer stance as Sounditron_clean.
Radio_clean(s):
    return String(s == null ? '' : s).split(',').join(' ·').slice(0, 48)

// Radio_trace — the SUPPLY-PIPELINE tap (the human 2026-07-28: "chart|log the supply pipeline like
//  socklog so you can finely analyse what happens when").  A capped ring on the top House of tiny
//   {t, ev, id, ...} stage marks — dial → open → supply-start → transcode-ensure/advance → first-feed →
//    first-sound → starve/unstarve — surfaced by the runner_ask `world` op (which computes inter-event
//     deltas so the 20s shows up as the gap between two marks).  Cheap (tiny objects, capped 300) so it
//      rides always-on; wall clock via Date.now() (already used across this ghost).
Radio_trace(radio, entry):
    let M = this.top_House()
    let log = M.c.supply_trace || []
    entry.t = Date.now()
    // a source-side caller (Ra_transcode_pump has no `radio`, only the rec being served) supplies its
    //  own `id` in the entry — honour it; only stamp from the playing radio when the caller didn't.
    if (entry.id == null) entry.id = (radio && radio.c.rec) ? String(radio.c.rec.sc.id || '').slice(0, 8) : null
    log.push(entry)
    // CAP (raised 300 → 1200, 2026-08-05): at the ~1 Hz `dial` cadence 300 marks was only ~4.5 minutes of
    //  history, and every electrode added since eats into that — a heist gap you notice and THEN go looking
    //   for has usually already scrolled out.  Tiny objects, so 1200 is still nothing; `M.c.supply_trace_cap`
    //    overrides for a long unattended sit.
    let CAP = +(M.c.supply_trace_cap || 1200)
    if (log.length > CAP) log.splice(0, log.length - CAP)
    M.c.supply_trace = log
    // SPEAK THE SEAM (the owner 2026-08-22, watching for track-end→track-start continuity: *"I can't
    //  see anything convincing in the console"*).  The ring is silent by doctrine and stays so — but
    //   the track seam is exactly the moment a human sits watching a console for, so the seam marks
    //    ECHO there on END-USER pages only (humdinger: a Book's console stays byte-identical, and the
    //     per-chunk electrodes stay out of the set so this can never become the 2026-08-06 burn).
    if (M.c.humdinger) {
        let SPEAK = { 'dial': 1, 'open': 1, 'head-want': 1, 'head-want-not': 1, 'primed': 1, 'primed-open': 1, 'primed-fin': 1,
            'primed-fin-use': 1, 'prime-drop': 1, 'starve': 1, 'unstarve': 1, 'tape-out': 1,
            // …and the friend handshake, both ends (2026-11-10: a friend's music took ~60s to reach a reloaded /Radio and neither
            //  console said where the time went): the ask, the offer, the first want, the first page, the cut-in.  NOT the catalog
            //   landing (`mirror-merge`, dropped 2026-11-13): it fires per record born, ~11/min while a friend's music flows — still in the ring.
            'repli-ready': 1, 'offer-now': 1, 'want-first': 1, 'page-first': 1, 'share-armed-by': 1, 'crossover': 1, 'autopress': 1, 'ask-music': 1, 'rx-drop': 1 }
        if (SPEAK[entry.ev]) console.log('📻⟫ ' + entry.ev, JSON.stringify(entry))
    }
//#endregion

//#region controls — what the face's buttons call (sync entries; all real work detaches)
// NO DEVICE ⇒ THE PRESS NEVER TOOK, SO PRESS (2026-08-10).  Without this line the going-states all
//  route to Radio_pause, and on a tab whose AudioContext never got its gesture that means THE PLAY
//   BUTTON PAUSES — the radio is nominally going, nothing is coming out, and the one control the
//    listener can reach makes it more stopped.  `c.gat` is the honest test because it is set only
//     after `Sound_gat()` returns a live device (Radio_go:158): no gat ⇒ we never actually started,
//      whatever the state word says, and pressing play must MEAN play.  Radio_go is idempotent-ish
//       (it bumps the era and re-awaits), so a second press on a still-pending gat costs nothing and
//        — crucially — THIS press is a real user gesture, which is exactly what the pending resume
//         is waiting for.  So the button that looked broken is the one that fixes it.
Radio_toggle(radio):
    let s = radio.sc.Radio
    if (!radio.c.gat) {
        this.Radio_go(radio, null)
        return
    }
    if (s === 'playing' || s === 'digging' || s === 'starved') {
        this.Radio_pause(radio)
    } else {
        this.Radio_go(radio, null)
    }

// Radio_go — press play: stand the real device (THIS click is the user gesture the
//  AudioContext resume needs), then start the pump.  opts.mute for a Book's silent listen.
async Radio_go(radio, opts):
    let era = (radio.c.era || 0) + 1
    radio.c.era = era
    // 'digging', NOT 'playing', UNTIL THE DEVICE IS REAL (2026-08-10).  This line said 'playing'
    //  above the await, which is a PREDICTION of what the await will achieve — and `Sound_gat`
    //   awaits an AudioContext resume that needs a user gesture, so on a gestureless tab it never
    //    returns and the prediction never gets corrected.  Measured on Righto: probe
    //     `{"state":"suspended","rms":0}` under a radio reading `playing` with `title:null`.
    //  Three readers trust this word as an OBSERVATION, and all three broke together:
    //   `Radio_toggle` (:116) saw 'playing' and called Radio_pause — the play button PAUSED;
    //    `Radio_nudge`'s pump gate (`!== 'digging'`) refused to restart what it thought was going;
    //     and `Sounditron_music_why`'s gesture branch is gated on off|paused, so the one diagnosis
    //      that names this exact failure was unreachable in it.  The page was dead, unrecoverable
    //       from inside, and every instrument read calm (`loud:0 amiss:0`).
    //  'digging' is the honest word for "the press took, we are getting there" and it is already
    //   the state the whole pump path expects to be woken from, so nothing downstream needed a new
    //    case.  Radio_pump sets 'playing' when a track actually opens, which is what that word is
    //     supposed to mean.
    this.Radio_state(radio, 'digging')
    let gat = await this.Sound_gat()
    if (radio.c.era !== era) {
        // A NUDGE IS NOT A NEW PRESS (2026-11-10: autoplay at boot, OPEN SHARE tapped 2 min later, radio stuck 'digging').  The
        //  await waits on the gesture; meanwhile every landed chunk Radio_nudge's this 'digging' radio, which bumps the era to
        //   re-pump — so when the tap finally resolved it, this press bailed as superseded and the device was never adopted.
        //    A pause or stop leaves 'digging' and a newer press brings its own gat, so: still digging and still deviceless ⇒
        //     this press is the live one — adopt the device and pump at the current era.
        if (!gat || radio.sc.Radio !== 'digging' || radio.c.gat) return
        era = radio.c.era
    }
    if (!gat) {
        radio.sc.note = 'no web audio here'
        this.Radio_state(radio, 'off')
        this.Radio_media_off()
        return
    }
    radio.c.gat = gat
    if (!radio.c.aud) radio.c.aud = gat.new_audiolet()
    if (opts && opts.mute) radio.c.aud.mute()
    // opts.fade_in = seconds: come up from silence (the newcomer's first-ever play — owner 2026-10-26, "perhaps the first time
    //  ever we can fade in the audio too, we're just desperate for a bit more grace").  Ramps the voice's tapped gain from 0.
    if (opts && opts.fade_in) { try { radio.c.aud.fade_in(+opts.fade_in) } catch (er) {} }
    this.Stoker_wake(this.Stoker_ensure(radio.c.w))
    this.Radio_pump(radio, era)

// Radio_pause — silence NOW (close the voice — scheduled sources die with it) and rewind the
//  cursor to the chunk the listener actually reached, so resume continues there (the decoder
//   re-opens mid-encode: ~a packet of convergence dirt, real resume behaviour, not hidden).
Radio_pause(radio):
    let era = (radio.c.era || 0) + 1
    radio.c.era = era
    let AC = radio.c.gat ? radio.c.gat.AC : null
    if (AC && radio.c.rec && radio.c.file) {
        this.Radio_file_pause(radio, AC)
    } else if (AC && radio.c.rec) {
        let SEG = this.Ra_seg_secs() * 48000
        let left = Math.max(0, (radio.c.end || 0) - AC.currentTime)
        let heard = Math.max(0, (radio.c.sched || 0) - Math.round(left * 48000))
        let seq = Math.floor(heard / SEG)
        if (seq < radio.c.seq) radio.c.seq = seq
        radio.c.sched = seq * SEG
    }
    if (radio.c.dec) {
        this.Radio_dec_close(radio.c.dec)
        radio.c.dec = null
    }
    radio.c.pre = 0
    radio.c.drained = 0
    radio.c.end = 0
    if (radio.c.aud) {
        try { radio.c.aud.close() } catch (er) {}
    }
    radio.c.aud = null
    this.Radio_state(radio, 'paused')
    this.Radio_media_pause()

// Radio_skip — the dial turn on demand: cut the voice (what was scheduled dies), drop the
//  record, and let the pump's next look dial fresh.  w.c.play keeps the skipped id until the
//   next open, so the dial never re-picks what was just skipped.
Radio_skip(radio):
    if (!radio.c.gat) {
        this.Radio_go(radio, null)
        return
    }
    // AN EARLY SKIP IS A MEH (the owner 2026-09-15: "avoid SPing anything the user skipped early on") — a
    //  reaction on the Card the pool's draw reads; humdinger-only inside Heard_meh, so no fixture moves.
    if (radio.c.rec && radio.c.open_at && (Date.now() - radio.c.open_at) < this.Radio_meh_ms() && this.Heard_meh) {
        try { this.Heard_meh(radio.c.w, this.Radio_pub(radio.c.w) || '', radio.c.rec, radio.sc.by || '') } catch (er) {}
    }
    let era = (radio.c.era || 0) + 1
    radio.c.era = era
    if (radio.c.dec) {
        this.Radio_dec_close(radio.c.dec)
        radio.c.dec = null
    }
    this.Radio_tell_ended(radio)
    let left = radio.c.rec
    radio.c.rec = null
    radio.c.file = null
    this.Radio_file_let_go(radio, left)
    this.Radio_pool_heard(radio, left)
    radio.c.end = 0
    // HOW THIS TRACK ENDED, for the next open to read (Radio_hbase).  A turn of the dial is a TUNE-IN
    //  again — the next track drops the needle mid-song — while playing one out earns the next its
    //   beginning.  Set here rather than inferred at the open, because by then the only evidence left
    //    is that `c.rec` is null, and both routes produce exactly that.
    radio.c.went = 'skip'
    // BLEND, DON'T CUT (the owner 2026-08-07: "it should be very effective at rapidly skipping tracks.
    //  getting them to blend together a little even").  The old skip closed the voice on the spot, which
    //   severs a graph mid-sample — a click, and on a fast run of skips a burst of them.  The outgoing
    //    voice already has audio scheduled AHEAD of the playhead, so simply ramping its gain down while
    //     the incoming voice ramps up gives a real overlap: press next on a primed track and the two
    //      genuinely cross, which IS the blend.  When the next track is not primed and takes a moment to
    //       arrive, the same ramp degrades to a clean fade instead of a click — the safe direction.
    //  The old voice is closed on a timer, NOT left to the next skip, or a held-down next key would pile
    //   up fading graphs; and any voice still fading when another skip lands is closed AT ONCE, so the
    //    stack is bounded at one no matter how fast the dial is turned.  That bound is what makes rapid
    //     skipping cheap rather than a slow accumulation of dead nodes.
    //  LIVE PAGES ONLY (`humdinger`) — a timer and a gain ramp are wall-clock, and a driven world must
    //   tear its voice down synchronously or every Book that skips would be racing a setTimeout.
    let old = radio.c.aud
    if (old && this.top_House().c.humdinger) {
        let B = +(radio.sc.blend || 0.22)
        if (radio.c.fading) { try { radio.c.fading.close() } catch (er) {} }
        radio.c.fading = old
        try { old.fade(0, B) } catch (er) {}
        setTimeout(() => {
            try { old.close() } catch (er) {}
            if (radio.c.fading === old) radio.c.fading = null
        }, Math.ceil(B * 1000) + 60)
        radio.c.aud = radio.c.gat.new_audiolet()
        try { radio.c.aud.fade_in(B) } catch (er) {}
    } else {
        if (old) { try { old.close() } catch (er) {} }
        radio.c.aud = radio.c.gat.new_audiolet()
    }
    // 'digging', NOT 'playing' (2026-11-19, found by the cursor — A:Sound's tape on a live page): nothing is placed yet, so 'playing' here
    //  was a prediction, and when the next track was still decoding the pump wrote 'digging' straight back — playing → digging →
    //   playing at every turn of the dial.  Radio_go's 2026-08-10 rule: the pump says 'playing' when it actually feeds
    this.Radio_state(radio, 'digging')
    this.Radio_pump(radio, era)

// Radio_heist_now — "⏎ heists" (the owner 2026-08-07): grab what is playing RIGHT NOW, at the moment
//  you hear it and want it.  That is the whole gesture — no navigating to a face to find the track
//   you are already listening to.
//  IT TAKES THE ALBUM, not the track, and that is not a shortcut — it is this app's settled model.
//   Heist_keep_pick_all/_none/_seed were REMOVED on 2026-07-30 ("let's not support single tracks...
//    we are doing that already"): a %Heist seeds on ONE record id and Heist_keep_default_pick keeps
//     the whole folder it describes.  So seeding on the playing record IS "heist this album", and
//      fine-grained exclusion stays where it already lives (Heist_keep_pick_toggle in HeistFace).
//  PRIMED, NOT PULLING.  It mints the keep and lets the ordinary beat rummage + default-pick; the
//   human still presses ▶ (Heist_keep_start — "heist should have a start button").  A keypress that
//    silently began writing files into their collection would be the wrong amount of automation for
//     a key you can hit by accident, and `state:'primed'` is exactly the seam that already exists
//      for "chosen but not yet committed".
//  Idempotent per record: hitting ⏎ twice on the same track re-finds the keep rather than minting a
//   twin (the seed IS the identity — Heist_keep_rehydrate keys on it the same way).
//  Returns the keep, or null with a spoken reason on radio.sc.note.
Radio_heist_now(radio):
    let w = radio.c.w
    let rec = radio.c.rec
    if (!rec || !rec.sc.id) {
        radio.sc.note = 'nothing playing to heist'
        radio.bump()
        return null
    }
    let me = this.Radio_pub(w) || 'me'
    let shop = this.Ra_home_shop(w, me)
    let seed = String(rec.sc.id)
    let keep = shop.o({ Heist: 1, seed: seed })[0]
    if (!keep) {
        // `pub` is WHOSE collection this is being taken from — the source breadcrumb the radio already
        //  resolved for its "· from X" line.  Empty for my own stock, which is the honest value: a
        //   heist of my own record has nobody to ask.
        let src = rec.c.play_by || rec.sc.from || this.Ra_pub_of(rec) || ''
        keep = shop.i({ Heist: this.Radio_clean(rec.sc.album || rec.sc.title || 'heist'), seed: seed,
            pub: (src && src !== me) ? String(src) : '', state: 'primed' })
        keep.c.up = shop
    }
    this.Heist_keep_touch(keep)
    radio.sc.note = 'heisting ' + this.Radio_clean(rec.sc.album || rec.sc.title || 'this')
    radio.bump()
    this.Radio_trace(radio, { ev: 'heist-now', id: seed.slice(0, 8), album: rec.sc.album ? 1 : 0 })
    return keep

// Radio_sound — the PURE READ (Supervisor_todo §10.1): is the radio ACTUALLY making noise?  No cure, no
//  state change, no skip.  §0's ladder forbids acting before a reading has been seen to fire, and
//   Swarm_beat_health set the precedent — a watchdog that can wedge the thing it watches is worse than none.
//  SILENCE IS A SYMPTOM WITH THREE CAUSES and only one of them is skippable, so the first read is
//   AC.state, NEVER the rms:
//    'deaf'    — AC suspended: no user gesture yet.  The cure is a tap-to-unmute gate.  A skip here would
//                 burn the entire queue, because every track is silent for the same reason.
//    'starved' — the radio already KNOWS it has no bytes and owns the answer (starved_at → 6s grace →
//                 splice, in the pump).  Never fight a machine already saying the true thing.
//    'dry'     — playing, AC running, and no signal.  THIS is the one Radio_skip answers.
//  THE ANALYSER IS PER-AUDIOLET and a skip REPLACES radio.c.aud wholesale (Radio_skip → new_audiolet), so
//   tap() is called on every read rather than once at setup: it is idempotent per Audiolet (returns the
//    existing analyser) and therefore re-arms itself for free after every skip.  It is a pure sink branch
//     off gainNode — UPSTREAM of the gainNode2 that mute() zeroes — so this reads the real signal on a
//      MUTED runner, which is what makes it the first normalcy claim a Book can witness (Audio.svelte.ts
//       keeps that property true on purpose and says so).
//  INSTANTANEOUS BY DESIGN: one 2048-sample frame is ~43ms at 48k, so a single 'dry' means nothing — an
//   inter-track gap or a quiet passage reads dry and is perfectly healthy.  Accumulating N consecutive
//    'dry' reads before believing it is the CALLER's job; this verb only ever reports the instant.
Radio_sound(radio):
    let state = radio ? String(radio.sc.Radio || 'off') : 'off'
    let gat = radio ? radio.c.gat : null
    let AC = gat ? gat.AC : null
    let aud = radio ? radio.c.aud : null
    if (!AC || !aud) return { verdict: 'quiet', rms: 0, ac: 'none', state: state }
    let ac = String(AC.state || '')
    if (ac !== 'running') return { verdict: 'deaf', rms: 0, ac: ac, state: state }
    if (state === 'starved') return { verdict: 'starved', rms: 0, ac: ac, state: state }
    if (state !== 'playing') return { verdict: 'quiet', rms: 0, ac: ac, state: state }
    let buf = null
    try { buf = aud.sample() } catch (er) { buf = null }
    if (!buf || !buf.length) return { verdict: 'quiet', rms: 0, ac: ac, state: state }
    let sum = 0
    for (const v of buf) sum += v * v
    let rms = Math.sqrt(sum / buf.length)
    // ~-66 dBFS.  Digital silence is exactly 0 and a 16-bit LSB is ~3e-5, so this sits well above the
    //  noise floor of a real decode while staying far below any music anyone would call audible.
    return { verdict: rms > 0.0005 ? 'sound' : 'dry', rms: rms, ac: ac, state: state }
//#endregion

//#region media — the lockscreen now-playing card (ported from the old Radios.svelte ghost).
//  Raised by REAL playback only, feature-detected (navigator absent in the node/jsdom boot —
//   a clean no-op).  The card offers exactly the transport the radio has: next|pause|play.
//    Pause KEEPS the card (playbackState 'paused', so the lockscreen play button resumes);
//     only a real teardown (state → off) clears it.
Radio_media_now(radio, rec):
    if (typeof navigator === 'undefined' || !('mediaSession' in navigator)) return
    try {
        let meta = {}
        meta.title = String(rec.sc.title || rec.sc.id || 'jamsend')
        meta.artist = String(rec.sc.artist || '')
        meta.artwork = [{ src: '/icon.svg', sizes: 'any', type: 'image/svg+xml' }]
        navigator.mediaSession.metadata = new MediaMetadata(meta)
        navigator.mediaSession.playbackState = 'playing'
        if (!radio.c.media_wired) {
            radio.c.media_wired = 1
            navigator.mediaSession.setActionHandler('nexttrack', () => { this.Radio_skip(radio) })
            navigator.mediaSession.setActionHandler('pause', () => { this.Radio_pause(radio) })
            navigator.mediaSession.setActionHandler('play', () => { this.Radio_go(radio, null) })
        }
    } catch (er) {}

Radio_media_pause():
    if (typeof navigator === 'undefined' || !('mediaSession' in navigator)) return
    try { navigator.mediaSession.playbackState = 'paused' } catch (er) {}

Radio_media_off():
    if (typeof navigator === 'undefined' || !('mediaSession' in navigator)) return
    try {
        navigator.mediaSession.metadata = null
        navigator.mediaSession.playbackState = 'none'
    } catch (er) {}
//#endregion

//#region reactions — the heart, the meh, the nay, the keep, the pocket zine (what a press on the face says about a track)
// Radio_mag_pop — pop a record into MY pocket zine (the 'Faves' mag): the live wrapper that
//  resolves nav + identity for Musica_pop.  The mag berths beside the music
//   (.jamsend/berth/<me>/Faves — documents travel WITH the collection).
async Radio_mag_pop(w, rec):
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (!nav || !rec) return false
    let pub = this.Radio_pub(w) || 'me'
    if (typeof this.Musica_pop !== 'function') return false
    await this.Musica_pop(nav, '', String(pub), 'Faves', rec)
    return true

// Radio_keep — the HEIST gesture (the human 2026-07-28 "keep what you're hearing... keeping it grabs
//  the whole folder it came from"): capture the currently-playing FRIEND track as a durable %Heist intent
//   in MY loading zone (Ra_home_shop).  The %Heist is the SEED the chooser inflates (Heist_rummage_ask →
//    the source describes the folder it came from) and the driver condenses into a real %Caper job
//     (Heist_keep_go → Heist_beat → Heist_land).  Own tracks are already held, so the ⇊ button only shows
//      on a friend track (radio.sc.by set) — this guards on n.sc.by too.  Minting the intent is SAFE +
//       ADDITIVE (a new %Heist mainkey, no hot-path touch); the pull+land completes where the wire is live.
//        Idempotent: a second press on the same seed no-ops (a keep already stands).  n.c.kept mirrors the
//         seed for the face's ✓ (runtime .c, never snapped — the "did my click land" tell).
// Radio_like — THE HEART.  One control, and the only one this whole circuit ever asks a person to touch
//  (owner 2026-09-03: "I don't believe we have a LIKE button? it's all download or nothing").  The press
//   stamps `take` on the track's Card in my own `%Mag:heard` (Heard.g) — durable the instant it lands,
//    nothing to wait for, nothing to lose on a reload — and MINTS NOTHING ELSE.  The heist is what the
//     share beat makes of it: one live keep per holder, oldest take first (Heard_haul_beat).
//  IT USED TO MINT THE %Heist RIGHT HERE, which made ten hearts ten heists racing three Piers; and before
//   2026-09-04 the durable thing was a %Like under a %Jam ledger, which the owner called *"cursed … a big
//    cancer"*.  Both are gone.  The queueing that used to be invisible (ten cells, all "waiting its turn")
//     is now a ledger you can read, on the Haul, grouped by who is bringing it.
//  ⚑ THERE IS NO UNLOVE (owner 2026-09-15, Love_todo §0; Heard_take): a heart always loves, and a second press RE-AFFIRMS —
//   it re-stamps `hearted_at`, re-arming the gave-up clock and outdating a stale verdict.  (The 2026-09-10 toggle, "press
//    again to unlove", was overruled; this header said it until 2026-11-22.)  Calling a keep off is the Haul row's ✕, and a
//     Nay is its own reaction (Radio_nay).
//  A keep already RUNNING is still left running: calling off a half-finished download is a bigger act
//   than this button looks, and the Haul row's ✕ remains the place that says so.
//  `n.c.liked` stays as the INSTANT tell on the press itself (the durable probe is a walk; the mirror is
//   already in hand) — the face reads the Mag, and falls back to the mirror for the same-tick answer.
Radio_like(n):
    let w = n.c.w
    let rec = n.c.rec
    if (!w || !rec || !rec.sc.id) return false
    let me = this.Radio_pub(w) || 'me'
    let by = String(n.sc.by || me)
    // ⚠ `by` must be the pub the take was WRITTEN under — `n.sc.by || me` — because a pool item, or
    //   anything of one's own, has no `by` and lives on the ledger under ME.  Reading it under a
    //    different pub than the write is the bug that made pool hearts go hollow on reload.
    //  2026-09-15: a POOL COPY now takes its ORIGINAL with NO holder (Heard_take_id/_pub, Love_todo §0) —
    //   the one seam both the write here and the read in RadioFace go through, so they cannot disagree.
    let tid = this.Heard_take_id ? this.Heard_take_id(rec) : String(rec.sc.id)
    if (this.Heard_take_pub) { by = this.Heard_take_pub(rec, by) }
    let got = this.Heard_take(w, me, rec, by)   // always loves — there is no unlove (Love_todo §0)
    if (!got) return false
    n.c.liked = n.c.liked || {}
    if (got > 0) { n.c.liked[String(rec.sc.id)] = 1 } else { delete n.c.liked[String(rec.sc.id)] }
    let mine = !n.sc.by && !rec.sc.of && !(this.Ra_rec_pooled && this.Ra_rec_pooled(rec))
    if (!mine && got > 0) { this.feebly_ponder() }
    n.bump()
    if (got < 0) {
        console.log('♡ took it back — ' + String(rec.sc.title || rec.sc.id).slice(0, 32))
    } else {
        let from = String(n.sc.by || rec.sc.came_from || '')
        console.log('♥ took ' + String(rec.sc.title || rec.sc.id).slice(0, 32) + (mine ? '' : (this.Crate_nav && this.Crate_nav() ? ' — queued to haul from ' + (from ? this.Radio_friendly(w, from) : 'whoever has it') : ' — no share here; the crew or the pool lives it out')))
    }
    return true

Radio_meh_ms():
    return 20000

// Radio_nay — the other reaction (Love_todo §0 rulings): bars the track from the pool and evicts its copy
//  on the next steward pass; a heisted file is never touched. Same seam as the heart.
Radio_nay(n):
    let w = n.c.w
    let rec = n.c.rec
    if (!w || !rec || !rec.sc.id || !this.Heard_nay) return false
    let me = this.Radio_pub(w) || 'me'
    let got = this.Heard_nay(w, me, rec, n.sc.by || me)
    if (!got) return false
    n.c.liked = n.c.liked || {}
    delete n.c.liked[String(rec.sc.id)]
    n.bump()
    console.log('👎 nay — ' + String(rec.sc.title || rec.sc.id).slice(0, 32))
    return true

async Radio_keep(n):
    let w = n.c.w
    let rec = n.c.rec
    if (!w || !rec) return false
    let me = this.Radio_pub(w) || 'me'
    let friend = n.sc.by
    let seed = String(rec.sc.id)
    // a POOL COPY names its original and whoever holds it now (Love_todo §0) — the same seam as the heart
    if (!friend && (rec.sc.of || (this.Ra_rec_pooled && this.Ra_rec_pooled(rec))) && this.Heard_holder_of) { seed = String(rec.sc.of || rec.sc.id); friend = this.Heard_holder_of(w, me, seed) || String(rec.sc.came_from || '') }
    if (!friend) return false            // your own record — nothing to heist, you already hold it
    let shop = this.Ra_home_shop(w, me)
    n.c.kept = n.c.kept || {}
    n.c.kept[seed] = 1
    if (shop.o({ Heist: 1, seed: seed })[0]) { n.bump(); this.Radio_pop_glass(); this.feebly_ponder(); return true }
    let keep = shop.i({ Heist: this.Radio_clean(rec.sc.title || 'this'), seed: seed, pub: String(friend), state: 'primed' })
    keep.c.up = shop
    // FOCUS (the human 2026-07-30 — "how do the Heists fold down if we seem disinterested... they should
    //  group... one big list"): last_touch marks which keep is the one you're actually engaging with right
    //   now. Heist_keep_step reads it against every sibling %Heist — only the most-recently-touched one gets
    //    the space-favouring dose; every other primed keep folds to a compact row, so racking up several
    //     albums while tearing through a friend's collection reads as one list, not N cells fighting for room.
    keep.c.last_touch = Date.now()
    if (this.Heist_keep_born) { this.Heist_keep_born(keep, this.Swarm_now ? this.Swarm_now(w) : 0) }
    keep.sc.from_name = this.Radio_friendly(w, friend)
    if (rec.sc.artist) keep.sc.artist = this.Radio_clean(rec.sc.artist)
    // THE REMEMBERED SETUP, and it is `lofi` ONLY now (the human 2026-08-07: "LOFI should stay ticked, as
    //  a permanent how-to-Heist-things option. the section is not definite like that though").
    //  The CATEGORY used to be seeded here from the same store.  It is not any more: a section belongs to
    //   the music (each folder has its own, and the source already said which — Heist_keep_default_section
    //    reads it straight off the path), while lofi belongs to the LISTENER — their phone, their disk —
    //     and is the same answer every time until they say otherwise.  Seeding the category was actively
    //      harmful: one typed word became the silent default for every unrelated folder after it, and it
    //       outranked the source's own sections, which are per-folder and right by construction.
    let dflt = this.Heist_defaults_get ? this.Heist_defaults_get() : {}
    if (dflt && dflt.lofi) keep.sc.lofi = 1
    keep.bump()
    n.bump()
    // POP THE CELL NOW (the human 2026-07-29 "the heist UI cell isn't popping up anymore ... the tick still
    //  appears"): the glass ONLY re-commissions on the Sounditron trickle (a 2.5s loop, and AFTER an awaited
    //   friend-refresh) — so a fresh %Heist's HeistFace cell turned up sluggishly, or not at all under load.  A
    //    keep is minted on THIS gesture, so re-commission the glass on THIS gesture too (below), not the next
    //     trickle.
    this.Radio_pop_glass()
    // WAKE the loop now (the human 2026-07-29 "downdown click doesn't always turn into tick immediately"): the ✓
    //  stamp + the %Heist are minted synchronously, but a quiesced belief loop won't flush them to UItime — nor
    //   pump Heist_keep_beat to carry the Keep into Vyto — until something nudges it.  feebly_ponder is Runtime-
    //    gated (no-op off-think) so it is safe + cheap; it turns "sometime" into "next cycle".
    this.feebly_ponder()
    return true

// Radio_pop_glass — re-commission the Sounditron glass NOW so a just-minted %Heist's cell mounts on the gesture
//  (bug: the cell "isn't popping up anymore").  Reaches the resident RUN House by the handle Sounditron_trickle
//   stashes on the top House (c.sounditron_run), and calls its Sounditron_commission with the radio world — the
//    CORRECT `this` binding (the run's `.up` is where A:Vyto sits) that a cross-ghost `this.` call couldn't get.
//     Re-commission is idempotent (Vyto watch_c dedups), so this is safe to fire beside the trickle's own pass.
//      Guarded + try-wrapped: a headless/Book context with no resident run just falls back to the trickle.
Radio_pop_glass():
    let M = this.top_House ? this.top_House() : null
    if (!M) return
    let run = M.c.sounditron_run
    let sw = M.c.radio_w
    if (run && sw && typeof run.Sounditron_commission === 'function') {
        try { run.Sounditron_commission(sw) } catch (er) {}
    }
//#endregion

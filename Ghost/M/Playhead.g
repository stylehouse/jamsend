// Playhead.g — WHAT IS PLAYING: the pump (the detached, era-guarded listen loop that lays chunks on the AudioContext
//  timeline and turns the dial at the end), the one-AudioDecoder-per-encode decoder, and the file road.  Which road a track takes
//   is written once, above Radio_can_play.  THE MUTEX LAW holds here most of all: nothing runs under beliefs().
//  Part of the radio family (Radio.g's header has the map; split out of Radio.g 2026-11-22 — Radio_todo §0.t).

//#region pump — the detached listen loop (never under beliefs; era-guarded)
Radio_pump_soon(radio, era, ms):
    // ONE TIMER (2026-09-12, eed: nineteen "gave up" lines in five milliseconds — every caller that ever
    //  asked for a soon-tick started its own chain, and each null tick re-armed its own).  The latest ask
    //   replaces the pending one; a tick in flight (below) swallows the extra.
    if (radio.c.pump_timer) { clearTimeout(radio.c.pump_timer) }
    radio.c.pump_timer = setTimeout(() => { radio.c.pump_timer = null; this.Radio_pump(radio, era) }, ms)

// Radio_pump — the self-perpetuating loop's entry point: run one look, catch anything it throws.  The
//  chain lives ONLY in Radio_pump_tick's own tail call to Radio_pump_soon — a throw ANYWHERE in a look
//  (a malformed packet reaching Radio_dec_feed's AudioDecoder, a disk read in Radio_dial, …) used to mean
//  that tail call never runs, so "the radio that never stops" would silently, permanently stop.  Reschedule
//  on catch instead of dying; the next look gets a fresh look at whatever state caused the throw.
async Radio_pump(radio, era):
    // a tick of THIS era is mid-await (the dial's heal, a decode) and re-arms itself; a new era (start/skip/
    //  stop bump it) must never be swallowed by the old era's tick, so the guard is per era.
    if (radio.c.pump_busy === era) { return }
    radio.c.pump_busy = era
    try {
        await this.Radio_pump_tick(radio, era)
        radio.c.pump_busy = 0
    } catch (er) {
        radio.c.pump_busy = 0
        console.log(`📻⚠ Radio_pump threw — rescheduling instead of stopping silently:`, er)
        if (this.Story_error) this.Story_error('error', 'Radio_pump', er)
        if (radio.c.era === era) this.Radio_pump_soon(radio, era, 400)
    }

// one look of the loop: dial if empty-handed, feed the decoder up to the ahead-window, spill
//  what decoded onto the timeline, splice past a starved hole, advance at the end.
async Radio_pump_tick(radio, era):
    if (radio.c.era !== era) return
    let s0 = radio.sc.Radio
    if (s0 !== 'playing' && s0 !== 'digging' && s0 !== 'starved') return
    let w = radio.c.w
    let gat = radio.c.gat
    let AC = gat ? gat.AC : null
    if (!w || !AC || !radio.c.aud) return
    let rec = radio.c.rec
    if (!rec) {
        // a tuned pick (the riffle's audition) outranks the dial — consumed exactly once
        let pick = radio.c.tune_rec || null
        radio.c.tune_rec = null
        // THE STEWARD OCCASION (SoundPooling_todo §3.1): a track advance is a natural session
        //  seam — sit the Quartermaster down.  Fire-and-forget (knob- and humdinger-gated inside,
        //   busy-latched), so the dial is never delayed by a press round.  (Radio_pool_steward, NOT
        //    Radio_autopress — the latter is the unrelated auto-PLAY verb below.)
        this.Radio_pool_steward(w, radio)
        // THE DIAL MARK SPEAKS ON CHANGE, NOT ON A TIMER (2026-09-03 live walk: a Cave with an empty
        //  shelf printed `📻⟫ dial …,"id":null` at 1.25 Hz for ten minutes and evicted every other
        //   electrode from the ~1200-mark ring).  Radio_head_note's doctrine, applied here: steady
        //    state is silence, a CHANGE is the whole signal.  A dial that finds something still marks
        //     (dry resets to 0 below), so the birth story advertise→…→dial→open stays unbroken.
        let dry0 = +(radio.c.dial_dry || 0)
        if (!dry0) { this.Radio_trace(radio, { ev: 'dial' }) }
        rec = pick || await this.Radio_dial(radio)
        if (radio.c.era !== era) return
        if (!rec) {
            // NOTHING TO PLAY YET — AND THE WAITING MUST COST LESS THE LONGER IT LASTS (2026-09-03).
            //  This was a flat 800ms re-arm with no attempt counter and no ceiling, and because the
            //   branch sets 'digging' — which the gate at the head of this verb admits — it re-armed
            //    its own precondition forever.  Worse, each pass ran the steward AND Stoker_churn,
            //     whose 50ms re-look reset the stoker's own graded cadence, so the stoker's 15s rest
            //      could never be reached while the pump span.  A device with no music (a fresh Cave)
            //       is the NORMAL case, not an error, so the idle has to be genuinely cheap.
            //  Graded: 800ms · 1.6× per dry pass · capped at 15s — the same patience Stoker_look
            //   already keeps.  ANY landing stock resets it (Radio_dial_wake), so the first track to
            //    arrive still starts the music on the next beat, not fifteen seconds later.
            //  THE WAIT BREAKS THE MOMENT THE WORLD CHANGES.  Ra_dial_next records the size of the
            //   candidate domain it just failed to pick from (Ra.g `w.c.ra_dial_cands`); a stock
            //    landing MOVES that number.  So a changed mark means "something arrived while I was
            //     asleep" and the patience starts over at 800ms — the first track to reach a bare
            //      Cave still plays on the next beat, however long the device had been quiet.
            let mark = String(w.c.ra_dial_cands ?? '') + ':' + String(radio.sc.source || '')
            let dry = (radio.c.dial_mark !== mark) ? 1 : dry0 + 1
            radio.c.dial_mark = mark
            radio.c.dial_dry = dry
            let wait = Math.min(15000, Math.round(800 * Math.pow(1.6, dry - 1)))
            this.Radio_state(radio, 'digging')
            this.Radio_pump_soon(radio, era, wait)
            return
        }
        radio.c.dial_dry = 0
        // WHERE THIS TRACK CAME FROM, one line per open (the owner 2026-10-03, debugging Next + the source chip):
        //  the holder as @name+prepub4, the pool/tuned mark, and the aim it was dialled under.
        try {
            let tag = (this.Radio_rec_pooled && this.Radio_rec_pooled(radio, rec) ? ' [pool]' : '') + (pick ? ' [tuned]' : '')
            let aim = radio.sc.own ? ' · source: own' : (radio.sc.source === 'pool' ? ' · source: pool' : (radio.sc.aim ? ' · aimed ' + this.Radio_who(w, radio.sc.aim) : ''))
            console.log('📻▶ ' + (rec.sc.artist ? String(rec.sc.artist) + ' — ' : '') + String(rec.sc.title || rec.sc.id || '?') + '  ← ' + this.Radio_who(w, this.Ra_pub_of(rec)) + tag + aim)
        } catch (er) {}
        this.Radio_open(radio, rec)
        // LAY THE PRIMED PCM DOWN IMMEDIATELY (Radio_prime).  Before the map, before the feed loop,
        //  before the 30ms harvest wait — this is the whole point of priming: the first sound is
        //   already decoded, so it reaches the audiolet on this very tick.  The fresh audiolet exists
        //    by now (Radio_skip made it), which is exactly why the prime holds raw Float32 rather
        //     than anything scheduled.
        if (radio.c.primed_use) {
            let pu = radio.c.primed_use
            radio.c.primed_use = null
            radio.c.pre = +(pu.pre || 0)
            this.Radio_place(radio, pu.got)
            radio.c.first_feed = 1
            radio.c.ever_played = 1
            this.Radio_trace(radio, { ev: 'primed-open', id: pu.id.slice(0, 8), seq: pu.seq })
        }
        if (!radio.c.file) this.Radio_supply_go(radio, era, rec)
        if (radio.sc.Radio !== 'playing') this.Radio_state(radio, 'playing')
    }
    // THE FILE ROAD takes the look (Radio_file_tick) — the chunk map below is not consulted
    if (radio.c.file && radio.c.file.id === String(rec.sc.id)) {
        await this.Radio_file_tick(radio, era, rec)
        return
    }
    // the played timeline is head-then-offer, so both the map and its length carry the head chunks.
    //  `cap` stays an OFFER count (Radio_supply sets it from total/preview) and is shifted to match.
    let hbase = +(radio.c.hbase || 0)
    let m = this.Radio_map(rec, hbase)
    let total = hbase + (+(rec.sc.total || 0))
    if (radio.c.cap && (hbase + radio.c.cap) < total) total = hbase + radio.c.cap
    // MAKE THE NEXT TRACK'S HEAD HERE, not in Radio_prime.  Prime looked like the natural seam — it
    //  is already "the next record, while there is slack" — but it sits at the BOTTOM of this pump,
    //   past the starve and advance branches that `return`, and on short tracks the pump takes one
    //    of those nearly every pass: measured on the live tab, `prime-look` never fired once while
    //     tracks advanced normally.  This line runs every pass, before any of them.
    //  Cheap when there is nothing to do: Ra_head_ensure is two reads once the head is whole, and
    //   single-flights on rec.c.head_making while it is not.  Detached, so an encode never blocks a
    //    feed — the head is wanted at the NEXT open, not this one.
    if (radio.c.tuned && this.Ra_head_ensure) this.Radio_head_ahead(radio)
    let now = AC.currentTime
    // THE NEXT TRACK'S OPENING, ASKED FOR NEAR THE END OF THIS ONE (owner 2026-12-01: "only supposed to happen when you're drawing
    //  towards the end of one track … it asks for another track from the start, since it then is just playing whole tracks").
    //   What is left of this track = the chunks not yet fed + what is queued on the clock.
    let left = (total - radio.c.seq) * (+(rec.sc.seg_secs || 2)) + Math.max(0, (radio.c.end || now) - now)
    if (radio.c.tuned && left < 45) this.Radio_head_want(radio)
    let fed = 0
    while (((radio.c.end || now) - now) < 8 && fed < 4 && radio.c.seq < total && m.bytes[radio.c.seq] != null) {
        let s = radio.c.seq
        // A decoder the UA closed under us is WORSE than no decoder: the branches below only open
        //  one when c.dec is falsy, so a corpse sits there and poisons every look.  Drop it here and
        //   let them re-open dirty — the same convergence the mid-encode resume path already accepts.
        if (this.Radio_dec_dead(radio.c.dec)) {
            let why = '' + ((radio.c.dec.bad && radio.c.dec.bad.message) || 'closed codec')
            this.Radio_dec_close(radio.c.dec)
            radio.c.dec = null
            radio.sc.drops = (+(radio.sc.drops || 0)) + 1
            radio.bump()
            if (radio.c.dec_bad_at === s) {
                // POISON: this same chunk has now killed a SECOND fresh decoder, so the packet is bad,
                //  not the codec.  Splice past it (the starved-hole doctrine — an honest drop, the show
                //   goes on) instead of re-opening on it forever, which would be the very
                //    never-progresses shape we are here to fix, only with more objects churned.
                this.Radio_trace(radio, { ev: 'dec-poison', seq: s, why: why })
                radio.c.dec_bad_at = -1
                radio.c.seq = s + 1
                continue
            }
            this.Radio_trace(radio, { ev: 'dec-dead', seq: s, why: why })
            radio.c.dec_bad_at = s
        }
        if (m.heads[s] != null) {
            // an encode opens here (%Preview→%Stream seam): drain the old decoder's tail
            //  onto the timeline first, then a fresh decoder with this encode's preskip.
            if (radio.c.dec) {
                let tail = await this.Radio_dec_drain(radio.c.dec)
                if (radio.c.era !== era) return
                this.Radio_place(radio, tail)
                this.Radio_dec_close(radio.c.dec)
            }
            radio.c.dec = this.Radio_dec_open(radio.c.nch)
            radio.c.pre = +(m.heads[s] || 0)
        } else if (!radio.c.dec) {
            // mid-encode entry (resume | post-splice): convergence-dirty for ~a packet — honest
            radio.c.dec = this.Radio_dec_open(radio.c.nch)
            radio.c.pre = 0
        }
        if (!radio.c.dec) {
            radio.sc.note = 'no AudioDecoder here'
            this.Radio_state(radio, 'off')
            this.Radio_media_off()
            return
        }
        this.Radio_dec_feed(radio.c.dec, this.Ra_chunk_packets(m.bytes[s]))
        radio.c.seq = s + 1
        fed = fed + 1
        if (!radio.c.first_feed) {
            radio.c.first_feed = 1
            this.Radio_trace(radio, { ev: 'first-feed', seq: s })
        }
        // ONE-SUCCESS LATCH (the human 2026-07-29 "start-playing-on-startup should be disabled after one
        //  success"): a real chunk has now fed the decoder — playback genuinely happened.  Sounditron_listen
        //   reads this to STOP re-pressing play after a deliberate pause.  .c so a reload re-arms the auto-start.
        radio.c.ever_played = 1
    }
    if (fed > 0) await new Promise((r) => setTimeout(r, 30))
    if (radio.c.era !== era) return
    this.Radio_spill(radio)
    now = AC.currentTime
    // a starved hole never stalls the radio for long: past the grace, SPLICE over it (an honest
    //  drop — the show goes on; the decoder re-opens dirty on the far side, real dropout sound)
    if (radio.c.seq < total && m.bytes[radio.c.seq] == null) {
        // RAN OUT OF TAPE vs A HOLE (the owner 2026-08-21: *"at the very end of each track we seem to
        //  say 'ran out of tape' ... this particular case we know is coming already"*).  A mid-track
        //   hole has standing chunks BEYOND it — bytes arrived out of order, the splice reaches them
        //    and the show goes on, and the 6s grace is real patience for a want in flight.  But when
        //     NOTHING stands between here and the end of the track, the missing run IS the end: the
        //      tail was never made (a demand transcode that stopped short, a preview-capped offer) and
        //       sitting the full grace, then splicing chunk-by-chunk through the void, was the many
        //        seconds of dead air between every pair of tracks.  So the endgame gets a SHORT grace
        //         and then jumps to the frontier — the end branch below drains and advances on this
        //          same look, and the primed next track (Radio_prime) opens right at the seam.
        //  ONLY when nothing later stands: a scan, not a guess — one late tail chunk landing makes
        //   `later` true and restores the full 6s patience for it.
        //  LIVE PAGES ONLY (humdinger): this moves WHEN the advance happens off a wall-clock grace,
        //   and a Book must keep the recorded splice cadence exactly.
        let later = 0
        let s2 = radio.c.seq + 1
        while (s2 < total) {
            if (m.bytes[s2] != null) { later = 1; break }
            s2 = s2 + 1
        }
        let tape_out = !later && this.top_House().c.humdinger ? 1 : 0
        if ((radio.c.end || 0) < now + 1) {
            // STALLING (silent): the chunk we need is missing AND the decoded timeline has run out.  Mark
            //  the radio 'starved' the instant the grace starts (#2) — the pump keeps running (its guard
            //   accepts 'starved') but the face stops LYING 'playing' through a dead-silent dropout.
            if (!radio.c.starved_at) {
                radio.c.starved_at = now
                // SUBDUE THE EXPECTED OFF-TAPE (the owner 2026-08-24: "subdue the expected 'off the
                //  tape' at the end of the song").  tape_out is the KNOWN end-of-track shape — the
                //   endgame below turns the dial in ~1.5s and the next track is primed at the seam —
                //    so flashing the face 'starved' (the '!tape' note) at every ordinary track end
                //     teaches the eye to ignore the one confession that matters.  Only a HOLE (chunks
                //      standing beyond) flips the face; a late tail chunk turning tape_out off re-arms
                //       the flip below on the next pass.  Books unaffected: tape_out is already 0
                //        without humdinger, so a fixture's face flips exactly as recorded.
                if (!tape_out && radio.sc.Radio === 'playing') this.Radio_state(radio, 'starved')
                this.Radio_trace(radio, { ev: 'starve', seq: radio.c.seq, tape: tape_out, wire: radio.c.rec && radio.c.rec.c.from ? 1 : 0 })
            } else if (!tape_out && radio.sc.Radio === 'playing') {
                // the suppressed flip re-arms: a tail chunk landed after all, so this was a real
                //  mid-track hole wearing the endgame's clothes for a pass — confess it now.
                this.Radio_state(radio, 'starved')
            }
            if (tape_out && now - radio.c.starved_at > 1.5) {
                this.Radio_trace(radio, { ev: 'tape-out', seq: radio.c.seq, left: total - radio.c.seq })
                radio.c.seq = total
                radio.bump()
            } else if (now - radio.c.starved_at > 6) {
                radio.c.seq = radio.c.seq + 1
                radio.sc.drops = (+(radio.sc.drops || 0)) + 1
                if (radio.c.dec) {
                    this.Radio_dec_close(radio.c.dec)
                    radio.c.dec = null
                }
                // #3: DON'T reset starved_at on the splice — a RUN of consecutive holes (still silent, still
                //  seq++'ing) shares ONE 6s grace and bursts through, instead of paying a fresh 6s PER hole
                //   (the "quite a bit of gappage" a multi-chunk gap used to cause).  A continuous gap keeps
                //    end < now+1, so the else below never fires until real recovery — the clock persists
                //     only as long as the silence actually does.
                radio.bump()
            }
        } else {
            // chunk still missing but the buffer is HEALTHY again (an earlier chunk decoded ahead) —
            //  playback recovered, so CLEAR the stall clock and un-starve.  This reset (kept, not removed)
            //   is what makes a LATER independent stall earn its own fresh 6s grace rather than inherit a
            //    stale starved_at and splice with zero grace (the adversarial-review catch).
            if (radio.c.starved_at) {
                radio.c.starved_at = 0
                if (radio.sc.Radio === 'starved') this.Radio_state(radio, 'playing')
                this.Radio_trace(radio, { ev: 'unstarve', seq: radio.c.seq })
            }
        }
    } else if (radio.c.starved_at) {
        // the awaited chunk is now present (or seq reached the track end) — recovery: clear + un-starve.
        radio.c.starved_at = 0
        if (radio.sc.Radio === 'starved') this.Radio_state(radio, 'playing')
        this.Radio_trace(radio, { ev: 'unstarve', seq: radio.c.seq })
    }
    // the end: drain the decoder's last frames once, and when the timeline reaches the
    //  frontier the dial turns — rec drops, the next look picks fresh, the chain is seamless.
    if (radio.c.seq >= total) {
        if (radio.c.dec && !radio.c.drained) {
            radio.c.drained = 1
            let tail = await this.Radio_dec_drain(radio.c.dec)
            if (radio.c.era !== era) return
            this.Radio_place(radio, tail)
            this.Radio_dec_close(radio.c.dec)
            radio.c.dec = null
        }
        // advance EARLY: turn the dial ~2s before the frontier, so the next look dials+opens
        //  while this track still plays out — the next record's first chunks decode and land
        //   AT the seam (Radio_open never resets c.end; Radio_place chains at max(end, now)).
        //    Gapless, and the first bit is standing before it is due — never a 400ms hole.
        if (now >= (radio.c.end || 0) - 2.0) this.Radio_played_out(radio)
    }
    this.Radio_face_tick(radio, AC)
    this.Radio_render_note(radio, gat)
    // KEEP ONE READY.  Only while the timeline is comfortable (>4s decoded ahead), so priming never
    //  competes for CPU with the track actually playing — the next track's readiness must never be
    //   the reason this one stutters.  Cheap when already primed: two property reads.
    if (((radio.c.end || 0) - now) > 4) {
        await this.Radio_prime(radio, era)
        if (radio.c.era !== era) return
        // …and FULFIL the standing order behind the same comfort gate: one head-kick or transcode
        //  step per pass toward the ordered record standing whole (detached — the pump never waits).
        this.Radio_stream_ahead(radio, era).then((r) => 0).catch((er) => 0)
    }
    if (radio.c.era !== era) return
    this.Radio_pump_soon(radio, era, 400)

// Radio_played_out — the track played to its end: count it, earn the next its beginning, drop it so the next look dials.
//  The chunk road and the file road (Radio_file_tick) both end here.
Radio_played_out(radio):
    let w = radio.c.w
    radio.sc.played = (+(radio.sc.played || 0)) + 1
    // PLAYED ALL THE WAY THROUGH — the one transition that earns the next track its beginning
    //  (Radio_hbase).  Its twin is `went = 'skip'` in Radio_skip; between them every route that
    //   drops `c.rec` says which it was, and an open that arrives with neither said gets the
    //    conservative answer (mid-song).
    radio.c.went = 'finish'
    // PLAYED THROUGH WITH A PERSON IN THE ROOM ⇒ mire +1 on the heard Card (Heard_through,
    //  humdinger-gated inside).  Here and not in Radio_skip: people skip songs they love, so a
    //   skip is worth exactly nothing, while sitting through a track is the one ambient signal
    //    the app can honestly read.  No bump — a play-through must never cost a disk write.
    if (radio.c.rec) { this.Heard_through(w, this.Radio_pub(w) || '', radio.c.rec) }
    this.Radio_tell_ended(radio)
    let left = radio.c.rec
    radio.c.rec = null
    this.Radio_file_let_go(radio, left)
    this.Radio_pool_heard(radio, left)
    radio.c.drained = 0
    w.c.play = null
    radio.bump()

// stand the playhead on a fresh record.  Ra_term_stream_open keeps the w.c.play bookkeeping
//  (the dial's never-the-playing-one exclusion reads it); the radio's own cursor is c.seq.
//   c.end is NOT reset — the next track chains at the frontier, seamless like a real radio.
// Radio_start_seq — TUNE IN PART-WAY THROUGH (the owner 2026-08-07: "tracks should start in the
//  middle somewhere").  A radio you switch on is already mid-song; every track opening at 0:00 is the
//   tell of a playlist, not a broadcast.
//  Only ever inside chunks WE ALREADY HOLD, and only in the first part of them: a start that had to
//   ask for its own first chunk would trade the feel for a stall, which is the exact opposite of the
//    point.  So this costs the wire NOTHING and always leaves runway ahead of the playhead.
//  The pump already supports a non-zero entry — `else if (!radio.c.dec)` is the mid-encode resume
//   path, convergence-dirty for about a packet and documented there as honest.
//  ONCE A SITTING — the switch-on, and nothing after it (the owner 2026-08-11: "finishing one track
//   causes the next to start from the start").  The rationale above is precisely a rationale about
//    SWITCHING ON: the radio was already playing before you walked in.  It says nothing about the
//     track after that, and a listener who has sat through one whole track being dropped into the
//      middle of the next reads as a fault, not a broadcast.  So `c.tuned` latches at the first
//       Radio_open and every later needle lands at 0.
//  THIS FUNCTION IS NOT WHERE "FROM THE START" LIVES, and the distinction is easy to lose because
//   both answers are the number 0.  Here 0 means the first chunk OF THE OFFER, and the offer was cut
//    30–70% into the song (Ra_preview_offset) — so a skipped-to track landing at 0 is landing in the
//     middle, which is the radio feel, not a departure from it.  Opening at the song's actual
//      beginning is a different mechanism entirely: a head run concatenated in FRONT of the offer,
//       decided by Radio_hbase off how the last track ended.  Keep the two apart when editing.
//  .c, so a reload re-arms the tune-in feel — it is an ARRIVAL, not a policy (same shape as
//   `c.crossed`).  A pause|resume keeps its record (Radio_pause rewinds c.seq, it does not drop
//    c.rec), so resuming is not a re-tune-in and does not re-arm.
//  THE LATCH IS ALSO WHAT KEEPS `Radio_prime` SPENDABLE.  Priming fixes the start seq while the
//   PREVIOUS track is still playing, before anyone can know whether the coming transition will be a
//    finish or a skip — so anything RANDOM here would make prime a coin-flip it could not win.  It
//     is not random after the first open, and that is the whole reason prime can bet on the skip
//      shape and be exactly right whenever the bet comes in (see Radio_prime).
//  HUMDINGER-GATED: an end-user page tunes in, a Book keeps the 0 it recorded, so no fixture moves.
//   Ra_rand (not prandle) so a Book that DID want this could still pin it.
// Radio_peek_next — WHICH RECORD THE DIAL WILL PICK, without picking it.  Radio_dial consumes the
//  lineup head (dropping cards as it walks), so priming cannot just call it — that would eat the
//   programme.  This is the same walk, read-only: the first standing card whose record has not been
//    heard this sitting.
//  …AND THEN THE DIAL'S OWN LADDER, because the lineup alone was a dead letter (2026-08-21): on a
//   live tab `Mag:Lineup` has ZERO Card children (measured `lu=1 cards=0`, see Radio_head_ahead's
//    scars) — so peek always answered none, Radio_prime never primed, and every track seam paid the
//     cold-decode lag prime was built to remove.  So when the lineup is silent, peek walks the same
//      pool the dial's fallback ladder walks (friend crates, or the own shelf behind sc.own) and
//       places the pick as an ORDER on `%Mag:'Streams'` (the owner 2026-08-21: *"order the
//        whole-Record on a special streams Mag"*) — a referring %Card,id beside the Lineup's own
//         idiom, so the coming track is LEGIBLE in the glass and the snap, not a runtime pointer.
//        The dial then CONSUMES that order (its first fallback rung), so the random draw happens
//         once, at peek time — peek and dial cannot disagree, which is the whole point of fixing
//          the start seq at prime time all over again, one level up.
//  The Mag is only ever minted here, and peek is only called by Radio_prime, which is
//   humdinger-gated — so a Book never grows a Streams Mag and the dial's rung is inert there.
//  A standing order re-answers as long as it is still honest (unheard, playable, same source
//   policy); a stale one is dropped and re-drawn.
Radio_peek_next(radio):
    let w = radio.c.w
    let heard = this.Radio_heard(radio)
    // ON THE POOL THE LINEUP IS NOT ASKED (2026-11-12, eed: every prime was for 8675bb05, an unheard Lineup card — the same
    //  disease the 2026-09-12 pool branch below was written for, still caught by this rung above it).  Radio_dial's pool rung
    //   never takes a Lineup card, so peeking one only primes a track that never plays, and every Next decoded cold.
    let pool = radio.sc.source === 'pool'
    let lu = pool ? null : w.o({ Mag: 'Lineup' })[0]
    if (lu) {
        for (const card of lu.o({ Card: 1 })) {
            let rec = card.c.rec
            if (!rec) continue
            if (heard[String(rec.sc.id)]) continue
            return rec
        }
    }
    let own = radio.sc.own ? 1 : 0
    let st = w.o({ Mag: 'Streams' })[0]
    if (st) {
        for (const oc of st.o({ Card: 1 })) {
            let orec = oc.c.rec
            if (orec && (oc.sc.own ? 1 : 0) === own && !heard[String(orec.sc.id)] && (!pool || this.Radio_rec_pooled(radio, orec)) && this.Radio_can_play(radio, orec)) return orec
            st.drop(oc)
            st.bump()
        }
    }
    let rec = null
    if (radio.sc.source === 'pool') {
        // THE POOL SOURCE PEEKS THE POOL (2026-09-12, eed's log: every prime was for one Lineup card, 89e8759b,
        //  that the pool dial never picks — so on the pool every Next decoded cold).  Peek where the dial will
        //   dial, and leave the standing order there; the pool rung of Radio_dial consumes it first.
        rec = this.Radio_dial_pool_local(w, radio)
        if (!rec) return null
        this.Radio_stream_order(radio, rec, 0)
        return rec
    }
    if (own) {
        // the own shelf, PROBED not minted (Ra_home_self is an oai — the Radio_head_ahead scar):
        //  Ra_dial_next is a pure read and the same picker the dial's own rung uses.
        let pub = (this.Radio_pub ? this.Radio_pub(w) : '') || ''
        if (!pub) return null
        let home = w.o({ Mine: 1, pub: pub })[0]
        let shelf = home ? home.o({ stock: 1, pub: pub })[0] : null
        if (!shelf) return null
        rec = this.Ra_dial_next(w, shelf, { skip_ids: heard })
    } else {
        // peek=1: the same draw the dial would make, minus the aim lock — aiming is "who we are
        //  listening WITH" and belongs to the moment the pick is actually consumed (Radio_dial).
        rec = this.Radio_dial_pool(w, radio, 0, 1)
        // …AND WHEN EVERYTHING IS HEARD, THE REPLAY the dial will make (2026-12-01, eed aimed at Vingas: a small catalog played
        //  through, so the peek said none — no prime, no head asked — while the dial went on replaying).  On a music page the replay
        //   pick is the longest-unheard record (Radio_dial_pool, all + humdinger), the same one Radio_dial's replay rung draws.
        if (!rec) rec = this.Radio_dial_pool(w, radio, 1, 1)
    }
    if (!rec) return null
    this.Radio_stream_order(radio, rec, own)
    return rec

// Radio_stream_order — the STANDING ORDER: mint `%Mag:'Streams' › %Card,id` naming the record the
//  dial will play next, so the machinery ahead of the seam (Radio_stream_ahead, Radio_prime) and
//   any human looking at the glass all read the same coming attraction.  One order at a time: peek
//    re-answers from the standing card and only draws fresh when it went stale, so the Mag never
//     deepens past a card or two.  `sc.own` rides 1-or-absent (the snapped-boolean rule) and says
//      which side of the source-exclusive dial drew it; `sc.by` carries the friend pub the same way
//       a Lineup card does, so Radio_open can still name whose music it is after the card drops.
Radio_stream_order(radio, rec, own):
    let w = radio.c.w
    let st = w.o({ Mag: 'Streams' })[0]
    if (!st) {
        st = w.i({ Mag: 'Streams', crew: 'Radio' })
        st.c.up = w
    }
    st.c.w = w
    let card = st.o({ Card: 1, id: String(rec.sc.id) })[0]
    if (!card) card = st.i({ Card: 1, id: String(rec.sc.id) })
    card.c.up = st
    card.c.rec = rec
    if (own) card.sc.own = 1
    let by = String(rec.c.from_pub || rec.c.play_by || '')
    if (!own && by) card.sc.by = by
    st.bump()

// Radio_stream_ahead — FULFIL the standing order: bring the ordered record WHOLE to standing while
//  the current track still plays, so the seam pays no dig.  Runs beside Radio_prime, behind the same
//   >4s-of-comfort gate — the next track's readiness must never be why this one stutters — and
//    stands down entirely while piers are pulling (the head_ahead discipline).
//  What "whole" costs depends on the side:
//   · LOCAL — the head encode (Ra_head_ensure) plus the tail transcode
//      (Ra_transcode_ensure|advance), exactly the producers Radio_supply_go drives for the PLAYING
//       record; one ensure+advance step per call, so the pump's cadence is the throttle.
//   · WIRE — the head already rides the restock beat's opus_head ask; the tail-ahead-of-play want
//      driver does not exist yet (see Radio_todo — the priced §"%Stream ORDER" piece), so a friend
//       record's order fulfils its head and leaves the tail to the playhead's own want window.
//  Single-flighted (c.streaming_fly) and era-guarded: a skip mid-fulfilment abandons cleanly.
//  A Book never has a Streams Mag (peek is prime-gated), so this is inert in a driven world.
async Radio_stream_ahead(radio, era):
    let w = radio.c.w
    if (!w || radio.c.streaming_fly) return
    let st = w.o({ Mag: 'Streams' })[0]
    let card = st ? st.o({ Card: 1 })[0] : null
    let rec = card ? card.c.rec : null
    if (!rec) return
    if (typeof this.Ra_piers_pulling === 'function' && this.Ra_piers_pulling(w)) return
    if (!rec.c.from && +(rec.sc.pv_off || 0) > 0 && this.Ra_head_ensure && !this.Ra_head_whole(rec)) {
        this.Ra_head_ensure(w, rec).then((r) => 0).catch((er) => 0)
    }
    if (rec.c.from) return
    let total = +(rec.sc.total || 0)
    let P = +(rec.sc.preview || 0)
    if (!(total > P)) return
    let m = this.Radio_map(rec)
    let missing = 0
    let s = P
    while (s < total) {
        if (m.bytes[s] == null) {
            missing = 1
            break
        }
        s = s + 1
    }
    if (!missing) return
    radio.c.streaming_fly = 1
    let ra = null
    try { ra = await this.Ra_transcode_ensure(w, rec) } catch (er) { ra = null }
    if (ra && radio.c.era === era) {
        try { await this.Ra_transcode_advance(w, rec) } catch (er) { 0 }
    }
    radio.c.streaming_fly = 0

// Radio_prime — KEEP THE NEXT TRACK READY TO GO (the owner 2026-08-07: "try to always have one very
//  ready to go — there's a lag between click and sound coming out").
//  The lag is real and it is DECODE.  Pressing skip tears down the audiolet, dials, opens, maps, feeds
//   the first packets to a brand-new AudioDecoder and only then waits a tick for frames to arrive —
//    all of it after the keypress.  So do the expensive half EARLY: while the current track is playing
//     comfortably, decode the next one's opening chunks into plain planar Float32 and hold them.
//  RAW PCM, NOT SCHEDULED AUDIO — that is the whole trick.  A skip replaces radio.c.aud with a fresh
//   audiolet, so anything already scheduled would die with the old one.  Float32 belongs to nobody, so
//    it survives the teardown and Radio_place drops it onto the NEW audiolet the instant it exists.
//  It also fixes the start seq at prime time (Radio_start_seq is random), so the track we primed is
//   the track we play — prime and open cannot disagree about where the needle lands.
//  Era-guarded across its awaits like every other async in this pump, and single-flight (c.priming):
//   a second prime racing the first would decode the same chunks twice and hand back the loser.
async Radio_prime(radio, era):
    // END-USER PAGES ONLY — the same humdinger gate Radio_start_seq uses, and for a sharper reason.
    //  Priming is a FEEL optimisation: it decodes ahead and then opens the next track from PCM that
    //   already exists, which changes when decoding happens and where the pump's first feed begins.
    //    A Book must see the plain deterministic path or its recorded snaps stop matching — measured
    //     the hard way, MusuHeist going red the first time this ran ungated.
    if (!this.top_House().c.humdinger) return
    if (radio.c.priming) return
    let rec = this.Radio_peek_next(radio)
    if (!rec || !rec.sc.id) return
    // THE FILE ROAD PRIMES BY DECODING (Radio_file_kick): the next record's whole PCM, so its open lays sound on the spot.
    //  A dead decode takes it off the file road (Radio_file_road answers ''), and the chunk prime below covers it.
    let froad = this.Radio_file_road(radio, rec)
    if (froad) {
        radio.c.file_next = rec
        this.Radio_file_kick(radio, rec, froad)
        return
    }
    // THE SKIP SHAPE IS THE STANDING BET — see the 2026-08-12 reasoning below — but it is no longer
    //  the ONLY prime.  The finish stopped being coverable by its 2s of slack once the head landed:
    //   a finish-onto-a-whole-head opens with hbase>0, the skip-shape prime gets DROPPED for it
    //    (prime-drop), and the cold decode plus the tape-out grind at the old track's tail was the
    //     seconds of dead air the owner heard between every pair of tracks (2026-08-21: "get the
    //      next track really ready").  So: near the end — when the coming transition is KNOWN to be
    //       a finish unless a key intervenes — ALSO prime the finish shape (head chunk 0, the hbase
    //        Radio_hbase will answer for went='finish').  Both primes ride the same peeked record;
    //         Radio_open still re-decides from policy and spends whichever shape matches, so neither
    //          can be handed the wrong timeline.
    // ALWAYS PRIME THE SKIP SHAPE — never the head (2026-08-12, when the rule became finish-only).
    //  Prime runs while the PREVIOUS track is still playing, so it cannot know whether the coming
    //   transition will be a finish or a skip, and the two now want different first bytes: a finish
    //    opens at head chunk 0, a skip at offer chunk 0.  It has to bet, and the bet is not close.
    //  A FINISH HAS SLACK; A SKIP HAS NONE.  The advance branch turns the dial ~2s BEFORE the audio
    //   frontier (:564) precisely so the next track opens while this one plays out — a cold decode
    //    there lands well ahead of when it is due, and nobody hears it.  A skip is a keypress with
    //     the voice already cut, which is the entire lag prime was built for ("there's a lag between
    //      click and sound coming out").  So the wasted prime, when it is wasted, is wasted on the
    //       path that can afford it.
    //  AND IT IS DETERMINISTIC, which is what the old all-zero rule was really buying.  With hbase 0
    //   the start is Radio_start_seq, and that is 0 for every open after the first — so prime and a
    //    skipped open agree exactly, with no shared latch to keep in step.  Radio_open re-decides
    //     from policy and DROPS a prime whose hbase disagrees, so a finish can never be handed the
    //      mid-song PCM by accident.
    if (!radio.c.ready) {
        // a POOLED record's skip shape IS the head shape (Radio_hbase) — prime it so the open keeps the prime
        let hbase = (this.Radio_rec_pooled(radio, rec) && this.Ra_head_whole && this.Ra_head_whole(rec)) ? +(rec.sc.pv_off || 0) : 0
        let m = this.Radio_map(rec, hbase)
        let start = hbase ? 0 : this.Radio_start_seq(radio, rec)
        if (m.bytes[start] == null) return
        let nch = Math.min(2, +(rec.sc.nch || 1))
        let dec = this.Radio_dec_open(nch)
        if (!dec) return
        radio.c.priming = 1
        let PRIME = 3
        let s = start
        let fed = 0
        while (fed < PRIME && m.bytes[s] != null) {
            this.Radio_dec_feed(dec, this.Ra_chunk_packets(m.bytes[s]))
            s = s + 1
            fed = fed + 1
        }
        let got = null
        try { got = await this.Radio_dec_drain(dec) } catch (er) { got = null }
        this.Radio_dec_close(dec)
        radio.c.priming = 0
        if (radio.c.era !== era) return
        if (!got || !(got.n > 0)) return
        radio.c.ready = { id: String(rec.sc.id), start: start, seq: s, nch: nch, hbase: hbase,
            pre: +(m.heads[start] || 0), at0: start * (+(rec.sc.seg_secs || 2)), got: got }
        this.Radio_trace(radio, { ev: 'primed', id: String(rec.sc.id).slice(0, 8), start: start, chunks: fed })
        return
    }
    // the finish shape, inside the endgame window only.  Stale-ready first: if the peek has moved on
    //  (the pool changed under us), let the open drop the stale skip prime and re-prime fresh next
    //   pass rather than priming a finish for a record the skip prime disagrees with.
    if (radio.c.ready.id !== String(rec.sc.id)) return
    if (radio.c.ready_fin && radio.c.ready_fin.id === String(rec.sc.id)) return
    let AC = radio.c.gat ? radio.c.gat.AC : null
    if (!AC) return
    if (((radio.c.end || 0) - AC.currentTime) > 12) return
    // headless record ⇒ the finish shape IS the skip shape (hbase 0 both ways); ready covers it.
    let hb = (this.Ra_head_whole && this.Ra_head_whole(rec)) ? +(rec.sc.pv_off || 0) : 0
    if (!(hb > 0)) return
    let mf = this.Radio_map(rec, hb)
    if (mf.bytes[0] == null) return
    let nchf = Math.min(2, +(rec.sc.nch || 1))
    let decf = this.Radio_dec_open(nchf)
    if (!decf) return
    radio.c.priming = 1
    let PRIMEF = 3
    let sf = 0
    let fedf = 0
    while (fedf < PRIMEF && mf.bytes[sf] != null) {
        this.Radio_dec_feed(decf, this.Ra_chunk_packets(mf.bytes[sf]))
        sf = sf + 1
        fedf = fedf + 1
    }
    let gotf = null
    try { gotf = await this.Radio_dec_drain(decf) } catch (er) { gotf = null }
    this.Radio_dec_close(decf)
    radio.c.priming = 0
    if (radio.c.era !== era) return
    if (!gotf || !(gotf.n > 0)) return
    radio.c.ready_fin = { id: String(rec.sc.id), start: 0, seq: sf, nch: nchf, hbase: hb,
        pre: +(mf.heads[0] || 0), at0: 0, got: gotf }
    this.Radio_trace(radio, { ev: 'primed-fin', id: String(rec.sc.id).slice(0, 8), hbase: hb, chunks: fedf })

Radio_start_seq(radio, rec):
    if (!this.top_House().c.humdinger) return 0
    if (radio.c.tuned) return 0
    let total = +(rec.sc.total || 0)
    let m = this.Radio_map(rec)
    // the contiguous run held from 0 — a hole is where the pump would splice, so never start past one
    let have = 0
    while (have < total && m.bytes[have] != null) have = have + 1
    // never spend more than the first half of what we hold, and always leave RUNWAY ahead
    let RUNWAY = 8
    let room = Math.min(Math.floor(have / 2), have - RUNWAY)
    if (room < 1) return 0
    return this.Ra_rand(radio.c.w, room)

// Radio_hide_arm — A CLOSED TAB STILL SAYS HOW LONG IT LISTENED (2026-11-25: every stranger's tally read played:0, and every one
//  left inside five minutes).  Once per radio: on `pagehide` the playing track is told ended.  Best effort — the frame is handed to
//   the station as the page dies and may not get out, and a phone killed from the app switcher fires nothing.  Live tabs only.
Radio_hide_arm(radio):
    if (radio.c.hide_armed || typeof window === 'undefined' || !this.top_House().c.humdinger) return
    radio.c.hide_armed = 1
    window.addEventListener('pagehide', () => { try { this.Radio_tell_ended(radio) } catch (er) {} })
    // TIME ON THE PAGE (owner 2026-12-02: "an amount of time they stayed on the page … syncing up every 20s").  Every 20s while a
    //  friend's track is up, tell that track's source "still here" — so a page killed without a pagehide still counted every 20s it
    //   was open.  heard (tracks begun) already says how many skips; this says how long.  The source adds it up (Repli_tally 'stayed').
    let beat = setInterval(() => {
        if (this.top_House().stopped) { clearInterval(beat); return }
        let rec = radio.c.rec
        if (rec && !(typeof document !== 'undefined' && document.hidden && !radio.c.tuned)) {
            try { this.Stoker_tell_listened(radio.c.w, rec, 20, 1) } catch (er) {}
        }
    }, 20000)

// Radio_tell_ended — the track playing now has ended here: tell its source how long it really played (owner 2026-11-21:
//  "the client [should] send actually-listened stats up").  Wall time since its open, so a pause counts; the source caps
//   and judges it (Repli_tally).  Called where a track lets go (a play-through, a skip) BEFORE radio.c.rec is cleared, and by
//    Radio_open for a straight switch.  Once per open: it spends open_at.  (Until 2026-11-23 only Radio_open sent it, after both
//     of those had already cleared rec, so not one report ever left.)
Radio_tell_ended(radio, next):
    let rec = radio.c.rec
    if (!rec || !radio.c.open_at || rec === next) return 0
    let secs = (Date.now() - radio.c.open_at) / 1000
    radio.c.open_at = 0
    return this.Stoker_tell_listened(radio.c.w, rec, secs)

Radio_open(radio, rec):
    let w = radio.c.w
    this.Radio_tell_ended(radio, rec)
    this.Radio_hide_arm(radio)
    this.Ra_term_stream_open(w, rec, {})
    radio.c.rec = rec
    radio.c.open_at = Date.now()
    // THE TRACK STARTED — one oblique Card per (id, pub) on the durable heard Mag (Heard.g).  This is
    //  the one place every route into the playhead passes through, which is why the mark lives here.
    this.Heard_mark(w, this.Radio_pub(w) || '', rec)
    // …and tell the track's source, whose listeners' cursor counts what each of us has started (Stoker_tell_listened)
    this.Stoker_tell_listened(w, rec)
    // SPEND THE PRIMED TRACK if this is the one we prepared (Radio_prime).  Its chunks are already
    //  decoded, so the sound starts on THIS tick instead of after a fresh decoder has been opened,
    //   fed and waited on.  A prime for a different record is stale — drop it and let the pump
    //    prepare the new next one.
    let ready = radio.c.ready
    let readyf = radio.c.ready_fin
    radio.c.ready = null
    radio.c.ready_fin = null
    if (ready && ready.id !== String(rec.sc.id)) ready = null
    if (readyf && readyf.id !== String(rec.sc.id)) readyf = null
    // HOW MANY HEAD CHUNKS RIDE IN FRONT (Radio_hbase).  POLICY DECIDES, THEN THE PRIME IS CHECKED
    //  AGAINST IT — the inverse of how this read until 2026-08-12, and the inversion is the point.
    //   While every open after the first wanted the head, a prime could not be wrong and so was
    //    allowed to carry its own answer.  Now the answer depends on how the LAST track ended, which
    //     prime cannot know when it runs, so a prime is a GUESS about the timeline and a guess must
    //      be checkable.  Same shape as the id check one line up: a prime for the wrong thing is
    //       simply dropped.  Dropping costs a cold decode, and see Radio_prime for why the path that
    //        pays it is the path with two seconds of runway.
    let went = String(radio.c.went || '')
    let hbase = this.Radio_hbase(radio, rec)
    // …and the verdict is CONSUMED here, so it can never be spent twice.  Any route that drops
    //  `c.rec` without saying how (an error, a re-gate, a tuned pick) then falls to the conservative
    //   answer rather than inheriting a stale `finish` and opening some later track at its beginning
    //    for no reason anyone could trace.
    delete radio.c.went
    // …and now the OTHER shape can answer (2026-08-21): a finish prime exists precisely so that a
    //  policy verdict of hbase>0 has decoded head PCM to spend instead of the drop.  Whichever prime
    //   matches the verdict is spent; prime-drop now means BOTH shapes missed, which is worth the
    //    same ring mark it always was.
    let had_skip = ready ? +(ready.hbase || 0) : -1
    if (ready && +(ready.hbase || 0) !== hbase) ready = null
    if (!ready && readyf && +(readyf.hbase || 0) === hbase) {
        ready = readyf
        this.Radio_trace(radio, { ev: 'primed-fin-use', hbase: hbase })
    } else if (!ready && (had_skip >= 0 || readyf)) {
        this.Radio_trace(radio, { ev: 'prime-drop', want: hbase, had: had_skip, had_fin: readyf ? +(readyf.hbase || 0) : -1 })
    }
    radio.c.hbase = hbase
    let start = ready ? ready.start : (hbase ? 0 : this.Radio_start_seq(radio, rec))
    // TUNE-IN SPENT.  Set AFTER the read and in the opener, not inside Radio_start_seq: the prime
    //  calls that function too, and burning the latch there would make "have we tuned in yet" depend
    //   on whether a prime happened to run first.  Here it means exactly one thing — a needle has
    //    landed this sitting — so the next open is a continuation and starts at 0.
    radio.c.tuned = 1
    radio.c.seq = ready ? ready.seq : start
    // the true position in the track, which Radio_face_tick adds to the scheduled-sample count and
    //  Swarm_share_beat reads to aim its want-ahead window.  Zero unless we tuned in late.
    radio.c.at0 = start * (+(rec.sc.seg_secs || 2))
    radio.c.primed_use = ready || null
    // THE FILE ROAD (Radio_file_choose): a file here whose PCM stands, or a record with no chunks to play, opens from the
    //  file — the chunk prime is spent on nothing, and a whole-track open draws its bar against the whole track.
    if (this.Radio_file_choose(radio, rec, hbase, start)) {
        radio.c.primed_use = null
        if (radio.c.file.whole) radio.c.at0 = 0
    }
    radio.c.dec = null
    radio.c.dec_bad_at = -1
    radio.c.pre = 0
    radio.c.sched = 0
    radio.c.cap = 0
    radio.c.drained = 0
    radio.c.starved_at = 0
    radio.c.first_feed = 0
    radio.c.first_sound = 0
    // `hbase` on the open mark is the ONLY place this is visible: a from-the-start open and a
    //  mid-song one produce identical audio bookkeeping otherwise, and pixels|sound never reach a
    //   snap.  hbase>0 means "this track opened at the beginning of the song".
    //  `went` rides beside it because hbase alone cannot tell a refused head from an absent one: a
    //   skip and a finish-onto-a-headless-record both stamp 0, and only one of those is a policy
    //    decision.  Without it, "why did this open mid-song" is unanswerable from the ring.
    this.Radio_trace(radio, { ev: 'open', total: +(rec.sc.total || 0), preview: +(rec.sc.preview || 0), hbase: hbase, went: went || 'none', pv_off: +(rec.sc.pv_off || 0), wire: rec.c.from ? 1 : 0, ...(radio.c.file ? { file: radio.c.file.road } : {}) })
    radio.c.nch = Math.min(2, +(rec.sc.nch || 1))
    radio.sc.title = this.Radio_clean(rec.sc.title || rec.sc.id || 'unknown')
    let artist = this.Radio_clean(rec.sc.artist || '')
    if (artist) {
        radio.sc.artist = artist
    } else {
        delete radio.sc.artist
    }
    // WHAT THE BAR IS DRAWN AGAINST — the length of the thing we are ACTUALLY PLAYING, which is not
    //  always the offer.  A mid-track cut (Ra_preview_offset) means the offer starts at pv_off, so a
    //   bar against the whole file could never reach its end; but when a HEAD run rides in front
    //    (hbase, Radio_hbase) we play the whole track, and a bar against the offer reaches 100% with
    //     pv_off × seg_secs still to go — 20–30s of a bar pegged at the end while music kept playing.
    //      The owner saw exactly that and read it as a stall before the next track (2026-08-12).
    //  So: head ⇒ the file's duration; no head ⇒ the offer's, the old number exactly.
    let whole = (+(radio.c.hbase || 0) > 0) || !!(radio.c.file && radio.c.file.whole)
    radio.sc.of = whole
        ? Math.round(Math.max(0, +(rec.sc.seconds || 0)))
        : Math.round(Math.max(0, +(rec.sc.seconds || 0) - (+(rec.sc.pv_off || 0) * this.Ra_seg_secs())))
    radio.sc.at = Math.round(+(radio.c.at0 || 0))
    // ...AND SAY THE CUT OUT LOUD (the human 2026-08-08: "indicate the portion the Record has skipped
    //  past ... 0:40 + 0:04 / 2:45").  `of` above already SUBTRACTS the skipped head, which keeps the
    //   bar honest but silently — the face couldn't distinguish a 2:05 track from a 2:45 track cut at
    //    0:40.  `skip` is that head in seconds, so the face can render skip + elapsed / full-length.
    //     Absent-when-zero (a from-the-start cut stamps nothing), and DELETED on the else branch, not
    //      set 0 — a stale skip surviving from the previous track would shift the next clock by a lie.
    //  AND ZERO WHEN A HEAD RIDES: `skip` is what the offer's cut threw away, so a track opened at
    //   its beginning has skipped NOTHING.  Leaving it set would have the face draw "0:32 + elapsed /
    //    2:45" over a play that started at 0:00 — the same lie as the bar above, in words.
    let skip = whole ? 0 : Math.round((+(rec.sc.pv_off || 0)) * this.Ra_seg_secs())
    if (skip > 0) {
        radio.sc.skip = skip
    } else {
        delete radio.sc.skip
    }
    delete radio.sc.note
    // source attribution — the wire side of "· from X": a friend track names whose music this is,
    //  my own stock names no one.  play_by rides from the Lineup card (Radio_dial stashes it before
    //   the card drops); the fallbacks are the snappable origin breadcrumb then the crate-owner climb
    //    (Ra_pub_of).  Guarded non-undefined + delete-when-mine, so a JS boolean|undef never snaps.
    let me = this.Radio_pub(w) || 'me'
    // a pool card is the ORIGINAL's, never mine — say so on .c for the face and the ♥ seam (Ra_rec_pooled)
    if (!rec.sc.of && this.Radio_pool_card && this.Radio_pool_card(radio, rec) === rec) { rec.c.pooled = 1 }
    let src = rec.c.play_by || rec.sc.from || this.Ra_pub_of(rec)
    if (src && src !== me) {
        radio.sc.by = src
        radio.sc.by_name = this.Radio_friendly(w, src)   // the friendly to SHOW ("from Lefto"), not a hex pub
        delete radio.sc.solo                             // a friend's track is playing — we are not alone any more
        delete radio.sc.solo_by
        radio.c.crossed = 0                              // …so a later stopgap (they drop, we fill with ours) may cross in again
    } else {
        delete radio.sc.by
        delete radio.sc.by_name
    }
    radio.bump()
    // THE POOL CATCHES WHAT THE RADIO SERVES (see Radio_pool_catch) — after the by-stamp, so the
    //  holder is known; fire-and-forget so a keep never delays the sound.
    this.Radio_pool_catch(w, radio, rec)
    this.Radio_media_now(radio, rec)

// Radio_pool_catch — SOUNDPOOLING RIDES RADIO + HEIST (owner 2026-09-03: "ideally it works on top of the
//  Radio+Heist protocols, asking for Radio from a given area and then Heisting it all. saves us building
//   a file browser?").  It does, and this is the whole of it.
//
//  THE INSIGHT, worth keeping: choosing music is a SOLVED problem here — the dial already does it, over
//   friends' mirrors, honouring the aim-lock, skipping what you've heard.  A file browser would be a
//    second, worse answer to the same question.  So the pool does not choose at all: it KEEPS what the
//     dial already chose and you already heard.  Tune to an area, let it play, and the pool is the
//      sediment of the listening.  What fills your phone is then a fact about your evening, not a
//       filing decision — which is the SoundPooling premise ("book it and walk away") stated properly.
//
//  MECHANISM — three existing things and no new ones:
//   · the AREA is `radio.sc.aim` (Radio_aim_at), the one-friend lock the dial already honours;
//   · the ACT is Radio_keep's own %Heist intent — the same particle the ⇊ button mints;
//   · the DESTINATION is `into:'pool'` (Heist_keep_mardir), so the keep chain lands it on the pool
//      shelf instead of the library, with no second lane and no new byte machinery.
//  A `%Pool,take:'radio'` compartment is the declaration that turns it on; its `cap` is the bound.
//   No such pool = this verb costs one Pool_defs read and returns.
//  Humdinger-gated: a Book must never heist real bytes.  Never keeps my OWN track (nothing to fetch),
//   never a track from outside the aimed area when an aim stands, and never past the cap — the steward
//    does the evicting, so the catch simply stops.
Radio_pool_catch(w, radio, rec):
    let top = this.top_House ? this.top_House() : null
    if (!top || !top.c || !top.c.humdinger) { return 0 }
    if (!w || !rec) { return 0 }
    if (!this.Pool_consent(w)) { return 0 }        // nothing touches bytes before the device said yes
    let by = String(radio.sc.by || '')
    if (!by) { return 0 }                       // my own track — already held
    let aim = String(radio.sc.aim || '')
    if (aim && !String(by).startsWith(aim) && !String(aim).startsWith(by)) { return 0 }
    let pools = this.Pool_defs(w, 0).filter((p) => p.name && String(p.take) === 'radio')
    if (!pools.length) { return 0 }
    let cap = 0
    for (const p of pools) { cap = cap + (+p.cap || 0) }
    if (cap < 1) { return 0 }
    let me = this.Radio_pub(w) || 'me'
    let pshelf = this.Pool_stock(w, me)                  // probe-first: a read never mints a home
    let seed = String(rec.sc.id || '')
    if (!seed) { return 0 }
    let shop = this.Ra_home_shop(w, me)
    if (shop.o({ Heist: 1, seed: seed })[0]) { return 0 }  // already keeping this one
    if (this.Radio_pool_card(radio, rec)) { return 0 }       // already pooled (by id or of:) — nothing to fetch
    // THE CAP MUST COUNT INTENT, NOT JUST SEDIMENT.  A landed track and a keep still in flight both
    //  spend the same room, and an evening of radio mints far more keeps than it lands tracks — so
    //   counting only the pool shelf would let a cap of 12 grow a hundred outstanding %Heists behind
    //    it, each one a standing claim on someone's wire.  Count both, and the cap means what it says.
    let held = pshelf ? this.Ra_recs(pshelf).length : 0
    for (const k of shop.o({ Heist: 1 })) { if (this.Pool_is_machinery(k) && String(k.sc.state || '') !== 'done') { held = held + 1 } }
    if (held >= cap) { return 0 }
    let keep = shop.i({ Heist: this.Radio_clean(rec.sc.title || 'this'), seed: seed, pub: by, state: 'primed', into: 'pool', why: 'radio' })
    keep.c.up = shop
    keep.c.last_touch = Date.now()
    if (this.Heist_keep_born) { this.Heist_keep_born(keep, this.Swarm_now ? this.Swarm_now(w) : 0) }
    keep.sc.from_name = this.Radio_friendly(w, by)
    if (rec.sc.artist) { keep.sc.artist = this.Radio_clean(rec.sc.artist) }
    // THE MACHINE'S OWN PRESS (rung 4, SoundPooling_todo §0.0) — see Pool_fill_land's twin call.
    if (this.Heard_pool_take) { try { this.Heard_pool_take(w, me, seed, by, rec.sc.title, rec.sc.artist) } catch (er) {} }
    console.log('🏊⇊ pooling what is playing — ' + String(rec.sc.title || seed).slice(0, 32) + ' from ' + String(keep.sc.from_name || by).slice(0, 12) + ' (' + (held + 1) + '/' + cap + ')')
    return 1

// Radio_pool_wanted — WOULD THIS BODY BENEFIT FROM POOLING?  (owner 2026-09-03: "the Cave should SoundPool
//  to the Captain right?" — and then: "we should get consent to start SoundPooling… it'll start putting big
//   files in an obscure location on their phone, which might be low on space already").  So this verb
//    DECLARES NOTHING.  It answers a question the surfaces ask: a Cave — crew, not the Captain — with no
//     library of its own can only ever get music over the wire from its crew, which is what a radio pool is.
//      The source chip reads it to say "needs setup"; the Pool cell reads it to offer the crew preset; and
//       Pool_start, the consent act, is the only thing that turns a yes into a declared pool.
//  `who` lets a Book name the identity; live, the tab's own self answers.
Radio_pool_wanted(w, who):
    let M = this.top_House()
    let ident = who || (M.Swarm_live_self ? M.Swarm_live_self() : null)
    if (!ident || !M.Swarm_captain_here) { return 0 }
    if (M.Swarm_captain_here(ident)) { return 0 }
    let crew = ident.o({ Crew: 1 })[0]
    if (!crew || !crew.o({ mate: 1 }).length) { return 0 }
    let me = this.Radio_pub(w) || 'me'
    let lhome = w.o({ Mine: 1, pub: me })[0]
    let lib = lhome ? lhome.o({ stock: 1, pub: me })[0] : null
    if (lib && this.Ra_recs(lib).length) { return 0 }
    return 1

// Radio_friendly — a source pub → the friend's chosen name (%Pier.friendly under my Peering), the SAME
//  lookup Riffle_homes and the lineup error already use; falls back to a short pub when the Pier isn't
//   sealed yet.  The human 2026-07-28 wanted "to know which Pier we're streaming from" — this names it.
// Radio_who — a holder as ONE token for a log line: @<name>+<prepub4>, e.g. @Lump+940f (the owner 2026-10-03).
//  Me reads as my own friendly name; a pub nobody has named reads @?+<prepub4>.
Radio_who(w, pub):
    let p = String(pub || '')
    if (!p) { return '@?' }
    let me = this.Radio_pub ? String(this.Radio_pub(w) || '') : ''
    let name = ''
    if (me && (p.startsWith(me) || me.startsWith(p))) {
        let self = this.Swarm_live_self ? this.Swarm_live_self() : null
        name = self && self.sc.friendly ? String(self.sc.friendly) : 'me'
    } else {
        let f = this.Radio_friendly ? this.Radio_friendly(w, p) : ''
        name = f && f !== p.slice(0, 8) ? f : ''
    }
    return '@' + (name || '?') + '+' + p.slice(0, 4)

Radio_friendly(w, pub):
    let M = this.top_House()
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    // THE LEDGER, deliberately (the four questions, Swarm.g:5540): naming a peer is not a permission.
    //  A friend whose Music grant lapsed still has a NAME, and dropping to a hex prefix the moment a
    //   grant ends would make the face lie about who we streamed from.  Guarded: a world with no Swarm
    //    keeps the raw walk unchanged.
    let pier = (ident && M.Swarm_peers)
        ? M.Swarm_peers(ident, { live: 'all' }).find(p => String(p.sc.pub) === String(pub))
        : ((ident && M.Swarm_peering) ? M.Swarm_peering(ident)?.o({ Pier: 1, pub: String(pub) })[0] : null)
    if (pier?.sc?.friendly) { return String(pier.sc.friendly) }
    // A FRIEND'S OTHER BODY (2026-11-28): their second tab's seat <prepub>_N is still them; their laptop speaking as its own body
    //  key is "<friend> · <that device>" — the source menu then reads as one friend's devices, not a stray hex row.
    if (ident && M.Swarm_peering && pub) {
        let base = String(pub).split('_')[0]
        let home = M.Swarm_peering(ident)?.o({ Pier: 1, pub: base })[0]
        if (home?.sc?.friendly) { return String(home.sc.friendly) }
        let bhome = M.Swarm_pier_of_body ? M.Swarm_pier_of_body(ident, base) : null
        if (bhome?.sc?.friendly) {
            let b = bhome.o({ Body: 1 }).find((x) => String(x.sc.pub || '').startsWith(base))
            let dev = b ? String(b.sc.name || b.sc.post || '') : ''
            return String(bhome.sc.friendly) + ' · ' + (dev || base.slice(0, 6))
        }
    }
    return String(pub).slice(0, 8)

// Radio_heard — THE DEDUP SET THE DIAL SKIPS BY, {id:1}, read off the durable %Mag:heard (Heard.g).
//  It replaced `radio.c.heard` + Radio_heard_cap/Radio_heard_add (2026-09-04): a 100-cap runtime bag
//   that forgot everything on reload, with a cap chosen to bound a map nobody could see.  The Mag is
//    bounded by heard_ttl instead — thirty days of hearing, then the Card goes — which is a bound a
//     human can read, and the very ruling Mag_todo §8 made and could not house.
//  ONE WALK PER CALL, so every caller hoists it out of its own loop exactly as it hoisted the bag.
Radio_heard(radio):
    let w = radio ? radio.c.w : null
    if (!w) { return {} }
    let set = this.Heard_set(w, this.Radio_pub(w) || '')
    // …plus what this browser started lately (Radio_heard_recent): the heard Mag keeps a bare hearing only until the next reload
    //  (the stash carries reactions), so every reload dealt the same first friend track again (owner 2026-11-10: "it keeps
    //   playing the same track, Chunk Of Funk").  Live pages only — a Book's heard set is its own fixture.
    let M = this.top_House()
    if (M.c.humdinger && !(typeof this.Story_replaying === 'function' && this.Story_replaying())) {
        for (const id of Object.keys(this.Radio_heard_recent())) set[id] = 1
    }
    return set

// Radio_heard_recent — ids this browser started in the last 7 days ({id: ms}), kept in localStorage by Stoker_tell_listened.
//  Read at most every 2s (the census asks every beat).  A per-browser convenience: storage that throws reads as nothing heard.
Radio_heard_recent():
    let M = this.top_House()
    if (M.c.heard_recent && Date.now() - M.c.heard_recent_at < 2000) return M.c.heard_recent
    let got = {}
    try { got = JSON.parse(localStorage.getItem('radio_heard_recent') || '{}') || {} } catch (er) { got = {} }
    M.c.heard_recent = got
    M.c.heard_recent_at = Date.now()
    return got
Radio_heard_note(id):
    try {
        let got = JSON.parse(localStorage.getItem('radio_heard_recent') || '{}') || {}
        let now = Date.now()
        got[String(id)] = now
        // …and the 2s read cache with it: a skipper dials again inside 2s, and a stale cache re-dealt the track just played
        let M = this.top_House()
        if (M.c.heard_recent) M.c.heard_recent[String(id)] = now
        let ids = Object.keys(got)
        for (const k of ids) { if (now - +got[k] > 7 * 86400000) delete got[k] }
        ids = Object.keys(got).sort((a, b) => +got[a] - +got[b])
        while (ids.length > 400) { delete got[ids.shift()] }
        localStorage.setItem('radio_heard_recent', JSON.stringify(got))
        this.top_House().c.heard_recent = got
        this.top_House().c.heard_recent_at = now
    } catch (er) {}
// the supply loop: while the preview plays, transcode the %Stream continuation into being
//  (the demand-driven encode, self-served — no Repli needed for one's own stock).  A record
//   whose source is unreadable CAPS at its preview (the dead-source rule already dropped its
//    stock file): the radio plays the 32s it holds and moves on, honestly.
async Radio_supply_go(radio, era, rec):
    let w = radio.c.w
    let total = +(rec.sc.total || 0)
    let P = +(rec.sc.preview || 0)
    if (!(total > P)) return
    // a FRIEND's record (rec.c.from set) is supplied over the WIRE, not by a local transcode: its
    //  source lives on THEIR disk, so Ra_transcode_ensure here ALWAYS fails and used to CAP the track
    //   at its 32s preview ("preview only — source unreadable" — a lie: it IS readable, over the wire).
    //    That cap is exactly "friend tracks cut at 32s / doesn't play well".  Leave the continuation to
    //     the remote pull (Swarm_share_beat keeps the wire ahead of the real playhead, head+16); the
    //      pump plays what lands and starve-splices any gap.  NEVER cap a wire record — no local source
    //       to read, and capping it throws away the pages the wire is already pulling.
    if (rec.c.from) return
    this.Radio_trace(radio, { ev: 'supply-start', total: total, preview: P })
    let passes = 0
    // how long a still-running decode is allowed to be "not yet" before the cap calls it too slow.
    //  Generous on purpose: the measured whole-file decodes run seconds, and the cost of waiting is
    //   only that the preview keeps playing, while the cost of capping early is a truncated track.
    let WAIT_DECODE = (w.c.ra_decode_wait == null ? 60000 : +w.c.ra_decode_wait)
    let waited0 = 0
    while (radio.c.era === era && radio.c.rec === rec) {
        let m = this.Radio_map(rec)
        let missing = 0
        let s = P
        while (s < total) {
            if (m.bytes[s] == null) {
                missing = 1
                break
            }
            s = s + 1
        }
        if (!missing) return
        let ra = null
        this.Radio_trace(radio, { ev: 'transcode-ensure', pass: passes })
        try { ra = await this.Ra_transcode_ensure(w, rec) } catch (er) { ra = null }
        if (radio.c.era !== era || radio.c.rec !== rec) return
        if (!ra) {
            // "NOT YET" IS NOT "NEVER" (2026-08-07) — the third instance of the pattern named in
            //  Heist_todo §0, and the origin of the recurring "own tracks cut at 32s".
            //  Ra_transcode_ensure returns null on its FIRST call for any track whose source PCM is not
            //   already decoded: it kicks the whole-file decode off DETACHED and bows out, expecting a
            //    later pump to find rec.c.pcm ready (read its comment in Ra.g).  This branch took that
            //     null as a VERDICT — capped the track at its 32s preview and wrote the note "source
            //      unreadable" about a source it had not finished reading.  It is deterministic, not
            //       flaky: the first play of any track hits it.  It only ever LOOKED intermittent
            //        because a track whose PCM happened to be warm from an earlier play sailed through.
            //  MusuOgg's driver had the identical bug and the identical cure (HeistTesting.g, found
            //   2026-08-05): keep asking, and let a REAL death be the thing that caps.  There are
            //    exactly three real deaths, and each has its own tell — `pcm_dead` names the two silent
            //     ones (no card / no nav, stamped by Ra_source_pcm), `pcm_why` carries a decode that
            //      actually threw, and pcm-present-yet-still-null means Ra_encode_open refused.  Anything
            //       else is the decode still running, and the honest answer is to wait for it.
            //  The wait is bounded and cannot outlive the track: the enclosing loop is era|rec-gated, so
            //   a skip or a dial exits it at once.  Capping at the bound still tells the truth — it says
            //    "too slow", not "unreadable", because at that point slow is all we actually know.
            let dead = null
            if (rec.c.pcm_dead === 'nav') dead = 'source unreadable — share not open'
            else if (rec.c.pcm_dead) dead = 'source unreadable — not in the collection'
            else if (rec.c.pcm_why) dead = 'source will not decode'
            else if (rec.c.pcm && !rec.c.pcm_pending) dead = 'encoder would not open'
            if (!dead) {
                if (!waited0) {
                    waited0 = Date.now()
                    this.Radio_trace(radio, { ev: 'transcode-wait', pass: passes })
                }
                if (Date.now() - waited0 < WAIT_DECODE) {
                    await new Promise((r) => setTimeout(r, 150))
                    passes = passes + 1
                    continue
                }
            }
            this.Radio_trace(radio, { ev: 'transcode-fail', why: dead || 'decode never finished' })
            radio.c.cap = P
            radio.sc.note = 'preview only — ' + (dead || 'source too slow to decode')
            radio.bump()
            return
        }
        waited0 = 0
        this.Radio_trace(radio, { ev: 'transcode-advance', pass: passes })
        try { await this.Ra_transcode_advance(w, rec) } catch (er) {
            // a transcode-advance throw used to VANISH here → the loop re-ensures + re-advances (throws again),
            //  a quiet spin producing zero new chunks while the peer's parked wants starve.  SHOUT it (throttled)
            //   so the stall is visible; the ensure-fail sibling above (transcode-fail / "preview only") still
            //    owns the give-up path — this only stops the ADVANCE throw being invisible.  .c writes, no throw.
            let enow = Date.now()
            if (enow - (radio.c.adv_warn_ts || 0) > 2000) {
                radio.c.adv_warn_ts = enow
                this.Radio_trace(radio, { ev: 'transcode-throw', pass: passes })
                console.log(`📻⚠ Ra_transcode_advance threw — stream starving, no new chunks (pass ${passes})`, er)
            }
        }
        passes = passes + 1
        await new Promise((r) => setTimeout(r, 150))
    }

// the display heartbeat: seconds-into-track off the REAL clock (samples scheduled minus what
//  the timeline still owes).  Written WITHOUT a bump — a version bump per second would drag the
//   whole glass through rescan+retessellate; the face runs its own second-hand poll (RadioFace),
//    and bumps stay reserved for real state changes (track|state|drops).
//  `c.at0` is the offset we TUNED IN at (Radio_start_seq).  sched/48000 counts samples scheduled
//   since the open, so without it `at` would read 0 while the song is genuinely a minute in — and
//    `at` is not just the display: Swarm_share_beat derives its want-ahead window from it
//     (`head = at / seg_s`), so a lying `at` would aim every full-length pull at the wrong chunks.
Radio_face_tick(radio, AC):
    let left = Math.max(0, (radio.c.end || 0) - AC.currentTime)
    let at = Math.max(0, Math.round((+(radio.c.at0 || 0)) + ((radio.c.sched || 0) / 48000) - left))
    if (radio.sc.at !== at) radio.sc.at = at

// Radio_render_note — THE OTHER KIND OF STUTTER, the one 'gap' is structurally blind to (2026-08-13).
//  A 'gap' mark means we failed to SUPPLY: wall clock overtook the end of scheduled audio.  This mark
//   means the supply was fine and the DEVICE dropped it anyway — the audio callback missed its render
//    deadline while this main thread was busy with the Cyto|Vyto render, the WebCodecs callbacks and the
//     relay.  Through that entire fault `end` sits 8s ahead of `now` and sc.gaps never moves, which is
//      why the stutter the owner reported went un-instrumented for so long: the only counter we had
//       could not have seen it.  SoundSystem.render_watch collects (Audio.svelte.ts); this judges.
//  `under` is underruns per 1000 render quanta, `peak`|`load` are percent — integers, so a snap line
//   stays scalar and a reader can compare two marks without decoding floats.
//  ONLY ON CHANGE (the Radio_head_note doctrine): steady state is silence, a change is the whole signal.
//   A zero reading never traces at all, so a healthy sit costs the ring nothing.
Radio_render_note(radio, gat):
    if (!gat || !gat.render) return
    let r = gat.render
    let under = Math.round((+(r.under || 0)) * 1000)
    if (!(under > 0)) return
    let peak = Math.round((+(r.peak || 0)) * 100)
    let k = under + ':' + peak
    if (radio.c.render_note === k) return
    radio.c.render_note = k
    this.Radio_trace(radio, { ev: 'glitch', under: under, peak: peak, load: Math.round((+(r.load || 0)) * 100), worst: Math.round((+(r.worst || 0)) * 1000) })
//#endregion

//#region dec — ONE persistent AudioDecoder per encode run, fed as chunks schedule
//  (Ra_decode_packets decodes a whole run at once; the radio needs the STREAMING twin — feed
//   packets as the playhead wants them, harvest whatever frames have landed, never reset
//    mid-encode.  flush() only at a run's end: in WebCodecs a flush RESETS decoder state.)
// Radio_map(rec, hbase) — the record's chunks as ONE playable timeline.
//  `hbase` > 0 CONCATENATES the head run (%Prehead, source segments [0, pv_off), its own 0-based
//   `hseq`) in front of the offer, so index i < hbase is head chunk i and index hbase+j is offer
//    chunk j.  That is the whole trick for "the next track starts at the beginning of the song":
//     the pump keeps ONE cursor over ONE array and needs no new state, and the seam at index hbase
//      is just another `heads[]` entry — the drain-and-reopen the %Preview→%Stream seam already
//       does, with that encode's own preskip.
//  hbase 0 (the default, and every caller that thinks in OFFER seqs — the supply loop, the tune-in
//   scan) gets exactly the array this function always returned.
Radio_map(rec, hbase):
    let bytes = []
    let heads = {}
    let H = +(hbase || 0)
    if (H > 0) {
        for (const ch of rec.o({ hseq: 1 })) {
            let hb = this.Repli_chunk_bytes(ch)
            if (hb != null) bytes[+ch.sc.hseq] = (hb instanceof Uint8Array) ? hb : new Uint8Array(hb)
            if (ch.sc.head) heads[+ch.sc.hseq] = +(ch.sc.preskip || 312)
        }
    }
    for (const ch of rec.o({ seq: 1 })) {
        let b = this.Repli_chunk_bytes(ch)
        if (b != null) bytes[H + (+ch.sc.seq)] = (b instanceof Uint8Array) ? b : new Uint8Array(b)
        if (ch.sc.head) heads[H + (+ch.sc.seq)] = +(ch.sc.preskip || 312)
    }
    return { bytes: bytes, heads: heads }

// Radio_hbase — how many head chunks ride in front of THIS open, and the one place the policy lives.
//  IT IS KEYED ON HOW THE LAST TRACK ENDED, not on whether we have tuned in (the owner 2026-08-12:
//   *"I want them to start from the middle when next-track is clicked, but go end-to-start when they
//    play all the way through"*).  Sitting through a whole track is the thing that earns the next one
//     its beginning; turning the dial is re-tuning the radio, and a radio you retune lands mid-song.
//  THE FIRST READING WAS `!radio.c.tuned`, and it was too generous by exactly one case: it read
//   "every open after the first" as "continuation", which swept skips in with finishes.  With a full
//    catalog of whole heads that meant EVERY track opening at 0:00 — the owner's report ("seems like
//     all the Records are starting from the start now?") is that generosity, seen from the outside.
//  `went` is CONSUMED by Radio_open, so the absence of a verdict means mid-song.  That default is the
//   safe direction: the failure it produces is one track that could have opened at its beginning and
//    didn't, against a stale `finish` opening some unrelated later track at 0:00 with nothing in the
//     trace to explain why.
//  Partial is 0 (Ra_head_whole is all-or-nothing): starving three chunks into the first verse is
//   worse than the mid-song open this replaces.
//  Books get 0 for free — pv_off is only ever cut on a humdinger, so a driven world has no head.
// Radio_head_ahead — keep the LINEUP's heads made, one encode at a time.
//  THE SEAM COST ME TWO WRONG GUESSES, so it is worth saying which and why.  Radio_prime looked
//   right ("the next track, while there is slack") and Radio_peek_next looked right ("which record
//    the dial will pick") — both ask peek_next, which SKIPS already-heard cards and so answers
//     `none` outright once a small catalog has been played through.  Measured on the live tab:
//      `next=none` every pass while tracks advanced perfectly normally.  Ra_restock_beat was the
//       third wrong guess — it walks the MIRROR, so every record it sees is somebody else's.
//  The LINEUP is the honest set: it is the programme, it holds local and mirrored cards alike, and
//   unlike peek_next it does not care what has already been heard — which is exactly right here,
//    because a head outlives the play that wanted it.
//  LOCAL ONLY for now: a mirrored record has no source on this machine to encode from, so its head
//   has to be asked for over the wire like any other chunk.  Until that exists, `rec.c.from` records
//    keep today's mid-song continuation rather than pretending.
//  ONE AT A TIME.  Ra_head_ensure single-flights per record, but the lineup would otherwise start
//   an encode for every card in one pass — concurrent encodes competing with the track playing now,
//    which is the very thing Radio_prime refuses to risk.
Radio_head_ahead(radio):
    let w = radio.c.w
    if (!w || !this.Ra_home_self) return
    // THE OWN STOCK SHELF, and it took three wrong seams to get here — worth naming them, because
    //  each looked more obviously right than this one:
    //   · Radio_prime / Radio_peek_next — both walk `Mag:Lineup`, which on a live tab has ZERO Card
    //      children (measured: `lu=1 cards=0`).  peek_next therefore always answers `none`, the dial
    //       falls through to its direct ladder, and Radio_prime has consequently never primed here.
    //   · Ra_restock_beat — walks the MIRROR, so every record it sees is somebody else's.
    //  The own shelf is the only place records we can actually ENCODE from live, which is the whole
    //   requirement: a head is made from the source file, and we only hold our own.
    // A PURE READ, and the fourth thing this function got wrong.  `Ra_home_self` is an `oai` — a
    //  find-or-CREATE — so calling it from the pump minted a fresh empty `Mine,pub:'me'` home
    //   every pass whenever Radio_pub was not yet answering, and then faithfully reported that the
    //    shelf it had just created held no records.  A probe that collects: o() only in here.
    let pub = (this.Radio_pub ? this.Radio_pub(w) : '') || ''
    if (!pub) return
    let home = w.o({ Mine: 1, pub: pub })[0]
    let shelf = home ? home.o({ stock: 1, pub: pub })[0] : null
    let recs = shelf ? this.Ra_recs(shelf) : []
    let cut = 0
    let looked = 0
    // DISCRETIONARY, SO IT STANDS DOWN UNDER LOAD (2026-08-13 audit #4): this is the second warm-head
    //  loop, and it missed the Ra_piers_pulling gate its twin got — so it kept spending whole-file
    //   decodes on nobody's demand while listeners starved.  Same gate, same reason.
    if (typeof this.Ra_piers_pulling === 'function' && this.Ra_piers_pulling(w)) {
        this.Radio_head_note(radio, { lu: shelf ? 1 : 0, cards: recs.length, looked: 0, local: recs.length, cut: 0, go: 0 })
        return
    }
    for (const rec of recs) {
        if (looked >= 12) break
        looked = looked + 1
        if (!(+(rec.sc.pv_off || 0) > 0)) continue
        cut = cut + 1
        if (this.Ra_head_whole(rec)) continue
        // CONTINUE past a refused kick, never return (audit #4b): the first unadmittable record used to
        //  head-of-line block the whole warm loop — 60 head-wait-pcm marks at 2.5/s spinning on a record
        //   the admission gate will never pass while a warmable sibling sat right behind it.
        let went = 0
        this.Ra_head_ensure(w, rec).then((r) => 0).catch((er) => 0)
        if (rec.c.head_making || rec.c.pcm_pending) went = 1
        if (!went) continue
        this.Radio_head_note(radio, { lu: 1, cards: recs.length, looked: looked, local: recs.length, cut: cut, go: 1 })
        return
    }
    this.Radio_head_note(radio, { lu: shelf ? 1 : 0, cards: recs.length, looked: looked, local: recs.length, cut: cut, go: 0 })

// Radio_head_note — the head-ahead census, emitted ONLY WHEN THE ANSWER CHANGES and never on a
//  timer.  The pump runs at ~400ms against a 1200-mark ring, so even a 5s re-emit would quietly
//   evict every other electrode over a long sit — a diagnostic that erases the evidence around it
//    has stopped being one.  Steady state here is silence; a change is the whole signal.
Radio_head_note(radio, o):
    let k = o.lu + ':' + o.cards + ':' + o.looked + ':' + o.local + ':' + o.cut + ':' + o.go
    if (radio.c.head_note === k) return
    radio.c.head_note = k
    this.Radio_trace(radio, { ev: 'head-ahead', lu: o.lu, cards: o.cards, looked: o.looked, local: o.local, cut: o.cut, go: o.go })

// Radio_head_want — ask a friend for the HEAD RUN (0:00 → the offer's cut) of the ONE track the dial will pick next, so a finish
//  opens it at its beginning (Radio_hbase).  Asked only from the pump's last 45s, for one record: the holder encodes on demand
//   (Repli_serve_head) and nothing else is ever made — the per-boot head-cutting of every mirrored record stays off (Ra_heads_on).
//  A few pages in flight at once so a long head (70% of a song) lands inside the window; each page re-asked at most every 4s.
//   Nothing to cancel: a skip in the meantime just leaves a head made for a track that may still come up.
Radio_head_want(radio):
    let w = radio.c.w
    // WHY NOT, said once per change (the head-ahead census idiom): the pump runs every ~400ms, so a reason repeated is noise
    let why = (r, rec) => {
        let k = r + ':' + (rec ? String(rec.sc.id).slice(0, 8) : '') + '@' + String(radio.c.rec ? radio.c.rec.sc.id : '')   // once per playing track
        if (radio.c.head_want_why === k) return
        radio.c.head_want_why = k
        this.Radio_trace(radio, { ev: 'head-want-not', why: r, id: rec ? String(rec.sc.id).slice(0, 8) : null })
    }
    // END-USER PAGES ONLY (the Radio_prime gate): a cut point exists only on a humdinger, and the peek below draws from Ra_rand —
    //  a Book must keep its own draws
    if (!this.top_House().c.humdinger) return
    if (!w || !this.Repli_want_next || !this.Ra_head_have || !this.Ra_head_whole) return why('no machinery', null)
    // THE STATION SENDS (the restock beat's world, Jamsend.g Swarm_share_go): the radio world holds the records but not the
    //  Piers; `repli_mirror_pier` (my prepub, the want's from) and Peeroleum_send both live on A:Clustation/w:Swarm.  Probed, never minted.
    let A = this.top_House().o({ A: 'Clustation' })[0]
    let sw = A ? A.o({ w: 'Swarm' })[0] : null
    if (!sw || !sw.c.repli_mirror_pier) return why('no station pier', null)
    let rec = this.Radio_peek_next(radio)
    let off = rec ? +(rec.sc.pv_off || 0) : 0
    if (!rec) return why('no next pick', null)
    if (!rec.c.from || !rec.c.rx) return why('next is not a friend\'s', rec)
    if (!(off > 0)) return why('next has no cut point', rec)
    if (this.Ra_head_whole(rec)) return why('head already whole', rec)
    let PAGE = +(sw.c.repli_page || 2)
    let have = this.Ra_head_have(rec)
    sw.c.ra_want_ts = sw.c.ra_want_ts || {}
    let nowms = Date.now()
    if (!rec.c.head_wanted) {
        rec.c.head_wanted = nowms
        this.Radio_trace(radio, { ev: 'head-want', id: String(rec.sc.id).slice(0, 8), of: off })
    }
    let asked = 0
    for (let hoff = 0; hoff < off && asked < 6; hoff = hoff + PAGE) {
        if (have[hoff] != null) continue
        asked = asked + 1
        let key = rec.sc.id + ':h' + hoff
        if (nowms - (sw.c.ra_want_ts[key] || 0) < 4000) continue
        sw.c.ra_want_ts[key] = nowms
        Promise.resolve(this.Repli_want_next(sw, rec.c.rx, sw.c.repli_mirror_pier, rec.c.from, rec.sc.id, 'opus_head', hoff)).catch((er) => 0)
    }

Radio_hbase(radio, rec):
    if (!this.Ra_head_whole) return 0
    // A POOLED TRACK IS YOURS, ON DISK — it opens at 0:00 like an own record whenever its head is whole,
    //  tune-in or skip (the owner 2026-09-12, eed: "it still seems to play them from part way through").
    //   The tune-in feel (mid-song on a skip) is a BROADCAST feel and stays for a friend's live offer.
    if (radio.c.went !== 'finish' && !this.Radio_rec_pooled(radio, rec)) return 0
    if (!this.Ra_head_whole(rec)) return 0
    return +(rec.sc.pv_off || 0)

// Radio_rec_pooled — is this record a card on MY pool shelf?  Probe-first (never mints a home); by id, so a
//  pool card and the mirror card it was pressed from answer alike.  Uncached on purpose: a mirror card's answer
//   flips the moment its id lands in the pool, and this is asked once per open, not per chunk.
Radio_rec_pooled(radio, rec):
    if (!rec || !rec.sc || !rec.sc.id) return false
    let w = radio && radio.c ? radio.c.w : null
    if (!w || !this.Pool_stock) { return false }
    let shelf = this.Pool_stock(w, this.Radio_pub(w) || 'me')
    return !!(shelf && this.Ra_rec_find && this.Ra_rec_find(shelf, { Record: 1, id: String(rec.sc.id) }))

Radio_dec_open(nch):
    if (typeof AudioDecoder === 'undefined') return null
    let st = { outs: [], bad: null, ts: 0, nch: nch }
    st.dec = new AudioDecoder({ output: (d) => { st.outs.push(d) }, error: (e) => { st.bad = e } })
    st.dec.configure({ codec: 'opus', sampleRate: 48000, numberOfChannels: nch })
    return st

Radio_dec_feed(st, packets):
    for (const p of packets) {
        let b = new Uint8Array(p.length)
        b.set(p)
        st.dec.decode(new EncodedAudioChunk({ type: 'key', timestamp: st.ts, data: b }))
        st.ts = st.ts + Math.round(this.Ra_opus_samples(p) * 1e6 / 48000)
    }

// drain whatever AudioData frames have arrived into planar Float32 — the copy logic is
//  Ra_decode_packets' read side, minus the one-shot lifecycle.
Radio_dec_harvest(st):
    if (!st || !st.outs.length) return null
    let outs = st.outs
    st.outs = []
    let total = 0
    for (const d of outs) total = total + d.numberOfFrames
    let nch = st.nch
    let L = new Float32Array(total)
    let R = nch > 1 ? new Float32Array(total) : null
    let off = 0
    for (const d of outs) {
        let n = d.numberOfFrames
        if (d.format === 'f32-planar') {
            let b = new Float32Array(n)
            d.copyTo(b, { planeIndex: 0 })
            L.set(b, off)
            if (R) {
                let b2 = new Float32Array(n)
                d.copyTo(b2, { planeIndex: Math.min(1, d.numberOfChannels - 1) })
                R.set(b2, off)
            }
        } else {
            let dn = d.numberOfChannels
            let all = new Float32Array(n * dn)
            d.copyTo(all, { planeIndex: 0 })
            let i = 0
            while (i < n) {
                L[off + i] = all[i * dn]
                if (R) R[off + i] = all[i * dn + Math.min(1, dn - 1)]
                i = i + 1
            }
        }
        off = off + n
        d.close()
    }
    return { channels: R ? [L, R] : [L], n: total }

async Radio_dec_drain(st):
    if (!st) return null
    // don't flush a corpse.  WebCodecs closes the decoder itself on a decode error (see
    //  Radio_dec_dead just below), and `flush()` on a closed codec REJECTS — a guaranteed throw
    //   on the exact path that matters, swallowed.  The catch stays for a live decoder dying
    //    mid-flush, which is a real thing and genuinely exceptional; harvest whatever landed either way.
    if (st.dec && st.dec.state !== 'closed') { try { await st.dec.flush() } catch (er) {} }
    return this.Radio_dec_harvest(st)

// ASK, DON'T THROW (2026-08-12 — the twin of Ra_encode_close).  `close()` on an already-closed codec
//  throws `InvalidStateError: Cannot call 'close' on a closed codec`, and this fires on the ORDINARY
//   path: the decoder that errored closed ITSELF, then a pause/skip/teardown closes it again.  The
//    file already knew — Radio_dec_dead three lines down reads exactly this state — so the catch was
//     hiding a question that was already being asked next door.
Radio_dec_close(st):
    if (!st || !st.dec || st.dec.state === 'closed') return
    try { st.dec.close() } catch (er) { this.Radio_trace(null, { ev: 'dec-close-threw', why: String((er && er.name) || er).slice(0, 24) }) }

// Is this decoder a CORPSE?  WebCodecs closes an AudioDecoder ITSELF when a decode errors — the
//  error callback lands in st.bad and the codec's state goes 'closed'.  Nothing used to read
//   either, so radio.c.dec kept pointing at the dead thing and every later feed threw
//    "Cannot call 'decode' on a closed codec" forever: the pump SURVIVED (Radio_pump catches and
//     reschedules) but could never make progress again — permanent dead air behind a loop that
//      looked healthy in the log.  Half the lesson of Radio_pump's own comment had landed: the
//       LOOP was made unkillable, the DECODER was not.
Radio_dec_dead(st):
    if (!st) return 0
    if (st.bad) return 1
    if (st.dec && st.dec.state === 'closed') return 1
    return 0

// lay harvested PCM on the timeline at the frontier (max(end, now) — a late landing past the
//  frontier is a REAL gap the audio clock opened; count it).  Preskip pending from the last
//   head chunk is dropped off the front here — it can span harvests.
Radio_place(radio, got):
    if (!got || !(got.n > 0)) return
    let AC = radio.c.gat ? radio.c.gat.AC : null
    let aud = radio.c.aud
    if (!AC || !aud) return
    let chans = got.channels
    let n = got.n
    let pre = radio.c.pre || 0
    if (pre > 0) {
        let d = Math.min(pre, n)
        let cut = []
        for (const c2 of chans) cut.push(c2.subarray(d))
        chans = cut
        n = n - d
        radio.c.pre = pre - d
        if (!(n > 0)) return
    }
    let buf = AC.createBuffer(chans.length, n, 48000)
    let ci = 0
    while (ci < chans.length) {
        buf.copyToChannel(chans[ci], ci)
        ci = ci + 1
    }
    let now = AC.currentTime
    let at = Math.max(radio.c.end || 0, now)
    if ((radio.c.end || 0) > 0 && (radio.c.sched || 0) > 0 && at > (radio.c.end || 0) + 0.02) {
        // A WRITE-ONLY COUNTER IS NOT AN INSTRUMENT (2026-08-13).  sc.gaps was incremented HERE and read
        //  NOWHERE — not RadioFace (which computes drops and, per the owner, renders no ledger chip), not a
        //   Book, not the CLI — and the increment carries no bump(), so sc being non-reactive meant it could
        //    never have reached a face anyway.  It is the one number that separates "our buffering underran"
        //     from "their audio device is glitching", and nobody could see it.  So mark the TRACE ring
        //      instead of a chip: `world` already surfaces it with inter-event deltas, it costs a tiny object
        //       on a real gap only, and it says HOW BIG — a 30ms seam artefact and a 2s starve hole are not
        //        the same fault and must never again be one undifferentiated tally.
        radio.sc.gaps = (+(radio.sc.gaps || 0)) + 1
        this.Radio_trace(radio, { ev: 'gap', ms: Math.round((at - (radio.c.end || 0)) * 1000), seq: radio.c.seq, n: radio.sc.gaps })
    }
    radio.c.end = aud.schedule(buf, at, 1)
    radio.c.sched = (radio.c.sched || 0) + n
    if (!radio.c.first_sound) {
        radio.c.first_sound = 1
        this.Radio_trace(radio, { ev: 'first-sound', n: n })
        // THE PAGE'S FIRST SOUND LIFTS THE SPLASH (owner 2026-11-26: "we started playing music before the splash lifted").  Runtime
        //  .c on the top House, read by BigSoundland and ArriveSplash; never snapped.
        this.top_House().c.sounding = 1
    }

Radio_spill(radio):
    this.Radio_place(radio, this.Radio_dec_harvest(radio.c.dec))
//#endregion

//#region file — THE FILE ROAD: a file on this device plays straight onto the timeline, no chunks (SoundPooling_todo §0.a.3)
//  The owner, 2026-11-10: *"it needs to 'get' how to play local originals directly on the Radio and do similar for Pool
//   tracks"*.  Until now every track went Opus chunks → AudioDecoder → the timeline, even my own original (decoded, re-encoded
//    to Opus, decoded again) and even a whole pooled %Lofi sitting in OPFS — which could only play once a preview had been
//     lent to it (Ra_rec_previews_carry) or encoded on the phone (the pocket encode).  The file road decodes the FILE once
//      (rec.c.pcm, the same registry Ra_source_pcm feeds, so the belt frees it) and lays ~2s slices on the same timeline
//       Radio_place chains, so seams, fades, pause and the advance are the chunk road's own.
//  Two roads in: 'own' — my library's original, read through its radiostock card (Ra_source_pcm, gain baked as the preview's
//   was); 'lofi' — a pooled card's file under pool/ (Radio_file_lofi_pcm, gain measured to the same target).  Live pages only
//    (humdinger, Pool_file_plays): a Book keeps the chunk road it recorded.  `top.c.file_road_off = 1` turns it off live.
//  WHEN: Radio_open takes the file road when the PCM is already decoded (the prime decodes the next track's ahead of time), or
//   when the record has no chunks to play at all (a never-heard pool fill) and must wait for its decode.  Otherwise the chunk
//    road plays this one and the decode lands for next time.

// WHICH ROAD A TRACK TAKES — the whole rule, in one place (owner 2026-11-22: "the two roads" was spread over comments).
//  THE CHUNK ROAD: the track is one continuous Opus encode cut into ~2s %Preview|%Stream chunks; they feed IN ORDER into one
//   AudioDecoder per encode run (#region dec), which only a `head` chunk opens.  Every friend's track over the wire.
//  THE FILE ROAD: the whole file decodes once to PCM (Ra_source_pcm | Radio_file_lofi_pcm, needs OfflineAudioContext) and ~2s
//   PCM slices go on the same timeline.  No WebCodecs.  Only for a file on THIS device:
//    Radio_file_road(radio, rec) → 'lofi'  a pooled card's own file: ALWAYS (a pool copy has no chunks, so it is its only road)
//                                → 'own'   my own library original: OPT-IN (top.c.file_road), else it plays by chunks
//                                → ''      anything else, a friend's track (rec.c.from) above all
//  AT THE OPEN (Radio_file_choose): the file road wins when its PCM already stands (the prime decodes the next track ahead) or
//   when the chunk road has nothing to play (Radio_playable false, so it waits for the decode); otherwise chunks play THIS
//    time and the decode lands for next time.  A dead decode (rec.c.file_dead) takes it off the file road for good.
//  WHETHER IT CAN PLAY AT ALL here (the dial's probes): Radio_can_play — either road.
Radio_can_play(radio, rec):
    return !!(this.Radio_playable(rec) || this.Radio_file_road(radio, rec))

// Radio_file_road — can this record play from a file on THIS device?  '' when not, 'lofi' for a pooled card's own file,
//  'own' for my own library's original.  A wire record (rec.c.from) is a friend's, never a file here.
Radio_file_road(radio, rec):
    if (!rec || !rec.sc || !rec.sc.id || rec.c.file_dead) return ''
    let top = this.top_House()
    if (!top.c.humdinger) return ''
    if (typeof OfflineAudioContext === 'undefined') return ''
    // THE POOL'S LOFI ALWAYS PLAYS THIS WAY (owner 2026-11-12, finding the pool silent after a reload: *"switch the file_road on?
    //  what the hell is that? wasn't part of my beautiful 2-Mag vision"*).  A pooled lofi has no Preview chunks — that is the
    //   Pooling Mag's whole shape — so its file is the only road it has, and an opt-in that a reload clears made the pool mute.
    //    The 6GB leak that made it opt-in is fixed (one decode at a time, abandoned at 25s, let go on leaving the track).
    if (this.Radio_pool_file(radio, rec)) return 'lofi'
    // …my OWN originals from file stay OPT-IN (`top.c.file_road`, poke Radio_file_road_toggle): the chunk road plays them already
    if (!top.c.file_road) return ''
    let w = radio.c.w
    let me = this.Radio_pub(w) || ''
    if (!rec.c.from && me && this.Ra_pub_of(rec) === me && !this.Radio_rec_pooled(radio, rec)) return 'own'
    return ''

// Radio_file_road_toggle — the file road on|off for this page life (a poke verb; .c, so a reload turns it off again)
Radio_file_road_toggle(radio):
    let top = this.top_House()
    if (top.c.file_road) {
        delete top.c.file_road
    } else {
        top.c.file_road = 1
    }
    console.log("📻 file road " + (top.c.file_road ? "ON" : "off"))
    radio.bump()

// Radio_pool_file — the pool card behind this record, when its file is on this device and can play (Pool_file_plays).
//  By id (the card itself, or a mirror card it was pressed from) or by `of:` — a lofi copy wears its own id and names the
//   friend's record it came from.  So a FRIEND's record already in my pool plays from my disk, not their wire (the owner
//    2026-11-11: *"we might as well not peer-Radio play what's also pooling-Radio playable"*).
Radio_pool_file(radio, rec):
    let card = this.Radio_pool_card(radio, rec)
    if (!card || !this.Pool_file_plays(radio.c.w, card)) return null
    return card

// Radio_pool_card — the pool card for this record, by id or by of:, whether or not its file plays here
Radio_pool_card(radio, rec):
    let w = radio.c.w
    if (!rec || !rec.sc || !rec.sc.id || !this.Pool_stock || !this.Pool_file_plays) return null
    let shelf = this.Pool_stock(w, this.Radio_pub(w) || 'me')
    if (!shelf) return null
    let id = String(rec.sc.id)
    return this.Ra_rec_find(shelf, { Record: 1, id: id }) || this.Ra_rec_find(shelf, { Record: 1, of: id }) || null

// Radio_pool_heard — a pool card the radio LET GO of (played out or skipped) has been heard: the pool's wander moves
//  on from it (Pool_draw_random), and its replacement may pull at once (Pool_roll).  At the let-go, not the open, so
//   the steward never evicts the card that is playing.  Live pages only, and no bump: the pool shelf rides the
//    identity, and a play must never cost an account write.
Radio_pool_heard(radio, rec):
    if (!rec || !rec.sc || rec.sc.heard) return 0
    if (!this.top_House().c.humdinger) return 0
    if (!(rec.sc.of || (rec.c && rec.c.pooled))) return 0
    if (this.Radio_pool_card(radio, rec) !== rec) return 0
    rec.sc.heard = '1'
    // …and the pool remembers it PASSED, by the original's id, after the card itself is evicted (Pool_passed_mark)
    if (this.Pool_passed_mark) this.Pool_passed_mark(radio.c.w, String(rec.sc.of || rec.sc.id))
    return 1
// Radio_file_pcm — the decoded whole-track PCM when it stands (never a partial — Ra_source_pcm's head-only decode), else null
Radio_file_pcm(rec):
    if (!rec || !rec.c.pcm || rec.c.pcm_partial || !rec.c.pcm[0]) return null
    return rec.c.pcm

// Radio_file_kick — make sure the PCM is coming: 1 when it already stands, 0 while it is decoding (or must wait its turn).
//  ONE FILE DECODE AT A TIME, TAB-WIDE (top.c.file_decoding), and none may hang: a job not landed in 25s is abandoned — its
//   record goes off the file road (rec.c.file_dead) and the slot frees (Radio_file_abandon).  The first live run had neither
//    rule: every skipped-to pool track kicked a decode, none landed, each held its whole decode, and eed grew to 6GB.
Radio_file_kick(radio, rec, road):
    let top = this.top_House()
    let busy = top.c.file_decoding
    if (busy && !busy.done && Date.now() - busy.at > 25000) this.Radio_file_abandon(busy, 'timeout')
    if (this.Radio_file_pcm(rec)) {
        // the prime asks every pump pass, minutes ahead of the open: each ask keeps the belt (Ra_pcm_sweep, 30s idle) off it
        rec.c.pcm_ts = Date.now()
        return 1
    }
    if (rec.c.file_dead) return 0
    // THE PLAY-IN rides beside the slot (Radio_file_head_kick): a short head decode, so a Next lands in sound before the whole is in
    if (road === 'lofi') this.Radio_file_head_kick(radio, rec)
    if (rec.c.pcm_pending) return 0
    if (+(rec.c.pcm_retry_at || 0) > Date.now()) return 0
    busy = top.c.file_decoding
    if (busy && !busy.done) return 0
    let w = radio.c.w
    if (this.Ra_pcm_admit && !this.Ra_pcm_admit(w, rec)) return 0
    if (rec.c.pcm) {
        // a head-only partial under an open encode is that encode's; leave it, the chunk road plays this one
        if (rec.c.ra && !rec.c.ra.done) return 0
        this.Ra_pcm_drop(rec, 'file-road')
    }
    let job = { rec: rec, road: road, at: Date.now(), stage: 'start', done: 0 }
    top.c.file_decoding = job
    rec.c.file_job = job
    rec.c.pcm_pending = job.at
    let go = road === 'lofi' ? this.Radio_file_lofi_pcm(radio, rec, job) : this.Ra_source_pcm(w, rec)
    go.then((p) => this.Radio_file_landed(radio, job, p, null)).catch((er) => this.Radio_file_landed(radio, job, null, er))
    return 0

// Radio_file_landed — a decode settled.  An abandoned job's late PCM is let go at once; a failed one takes its record off the
//  file road; one for a track the listener has already moved past (neither playing nor next) is let go too.
Radio_file_landed(radio, job, p, er):
    let rec = job.rec
    let top = this.top_House()
    if (job.done) {
        if (p && rec.c.pcm === p) this.Ra_pcm_drop(rec, 'file-late')
        return
    }
    job.done = 1
    if (top.c.file_decoding === job) top.c.file_decoding = null
    rec.c.file_job = null
    rec.c.pcm_pending = 0
    let title = String(rec.sc.title || rec.sc.id).slice(0, 40)
    if (er || !p) {
        rec.c.file_dead = 1
        // nothing read and nothing thrown = the file is not there (read_range/bin_read answer null) — say so, not "decode" (2026-11-15:
        //  a pooled card outliving its file read as a codec fault, here and in the pool face's tally)
        if (!er && job.stage === 'read') { rec.c.file_gone = 1; console.log('📻⚠ file road: ' + title + ' — its file is missing'); return }
        console.log('📻⚠ file road: ' + title + ' would not decode at ' + job.stage + (er ? ' — ' + String(er).slice(0, 80) : ''))
        return
    }
    if (rec !== radio.c.rec && rec !== radio.c.file_next && !(rec.c.ra && !rec.c.ra.done)) {
        this.Ra_pcm_drop(rec, 'file-unwanted')
        return
    }
    // the whole is in: the play-in head is spent unless the pump is still laying from it (Radio_file_tick swaps, then frees it)
    if (!(radio.c.file && radio.c.file.head && radio.c.file.id === String(rec.sc.id))) rec.c.pcm_head = null
    console.log('📻 file road: ' + title + ' decoded in ' + (Date.now() - job.at) + 'ms (' + job.road + ')')

// Radio_file_abandon — give up on a decode that never settled: free its slot, take its record off the file road, say where it stuck
Radio_file_abandon(job, why):
    let top = this.top_House()
    job.done = 1
    if (top.c.file_decoding === job) top.c.file_decoding = null
    job.rec.c.file_job = null
    job.rec.c.pcm_pending = 0
    job.rec.c.file_dead = 1
    console.log('📻⚠ file road: ' + String(job.rec.sc.title || job.rec.sc.id).slice(0, 40) + ' stuck at ' + job.stage + ' for ' + Math.round((Date.now() - job.at) / 1000) + 's — ' + why + ', abandoned')

// Radio_file_let_go — the listener left this track (skip, or played out): free its decode unless it is next, or an open encode
//  is serving a friend from it.  Live only — a Book's PCM lifetime stays the belt's.
Radio_file_let_go(radio, rec):
    if (!rec || !rec.c || !this.top_House().c.humdinger) return
    if (rec === radio.c.file_next) return
    if (!rec.c.pcm) { rec.c.pcm_head = null; return }
    if (rec.c.ra && !rec.c.ra.done) return
    this.Ra_pcm_drop(rec, 'file-left')

// Radio_file_lofi_pcm — read a pooled card's file off pool/ and decode it whole, gained to the previews' loudness target
//  (Ra_target_lufs) so a pooled track sits level beside a friend's.  `job.stage` says how far it got, for the abandon line.
//   No copy of the decode (the channel views ARE the PCM; a copy only past stereo), no second render for loudness.
async Radio_file_lofi_pcm(radio, rec, job):
    let w = radio.c.w
    let card = this.Radio_pool_file(radio, rec)
    let nav = w.c.ra_nav || this.Crate_nav()
    if (!card || !nav) return null
    let parts = ('pool/' + String(card.sc.path)).split('/').filter(Boolean)
    let name = parts.pop()
    let dir = parts.join('/')
    job.stage = 'read'
    let raw = null
    if (nav.read_range) {
        let got = await nav.read_range(dir, name, 0)
        raw = got ? got.buffer : null
    } else {
        raw = await nav.bin_read(dir, name)
    }
    if (raw && raw.buffer && raw.byteLength != null && !(raw instanceof ArrayBuffer)) raw = raw.buffer.slice(raw.byteOffset, raw.byteOffset + raw.byteLength)
    if (!raw || !raw.byteLength || job.done) return null
    job.stage = 'decode ' + Math.round(raw.byteLength / 1024) + 'KB'
    let decoded = await new OfflineAudioContext(1, 1, 48000).decodeAudioData(raw)
    raw = null
    if (job.done) return null
    let nch = Math.min(2, decoded.numberOfChannels)
    let channels = []
    let ch = 0
    while (ch < nch) {
        channels.push(decoded.numberOfChannels > 2 ? new Float32Array(decoded.getChannelData(ch)) : decoded.getChannelData(ch))
        ch = ch + 1
    }
    decoded = null
    // LOUDNESS WITHOUT A SECOND RENDER: Ra_lufs re-renders the whole track in another OfflineAudioContext and waits on a meter
    //  worker, doubling the memory of every decode.  A sampled RMS read as a rough LUFS, through the same gain decision and its
    //   peak ceiling, is good enough to sit a pooled track level beside a friend's.
    job.stage = 'gain'
    let lufs = this.Radio_file_rms_lufs(channels)
    let g = this.Ra_gain_for(w, lufs, this.Ra_peak(channels))
    // the play-in already set a level the listener is hearing: keep it, so the swap onto the whole is seamless
    if (rec.c.head_gain) g = rec.c.head_gain
    await this.Ra_bake_gentle(channels, g.linear)
    if (job.done) return null
    rec.c.pcm = channels
    rec.c.pcm_partial = 0
    this.Ra_pcm_hold(rec)
    this.Radio_trace(radio, { ev: 'file-decoded', id: String(rec.sc.id).slice(0, 8), ms: Date.now() - job.at, secs: Math.round(channels[0].length / 48000), db: g.db })
    return channels

// THE PLAY-IN (owner 2026-11-12: *"could we decode the next track already? or just the first 10s of it so we can cover play-in while
//  the rest decodes?"* — eed: `Hello Mo'Girl decoded in 3525ms` after quick Nexts outran the prime).  The first FILE_HEAD_BYTES of the
//   pooled .ogg decode on their own — small, so outside the one-at-a-time slot — into rec.c.pcm_head; Radio_file_tick lays sound from
//    it and swaps onto the whole PCM the moment that lands, at the same sample (both decodes start at 0).  Its gain is the whole's too
//     (head_gain), so the swap has no step.  The truncated decode's last second is dropped: a cut Ogg page decodes ragged.
Radio_file_head_bytes():
    return 262144
Radio_file_head_kick(radio, rec):
    if (rec.c.pcm_head || rec.c.head_pending || rec.c.head_dead || this.Radio_file_pcm(rec)) return
    rec.c.head_pending = 1
    this.Radio_file_head(radio, rec)
        .then((ch) => { rec.c.head_pending = 0; if (ch && !this.Radio_file_pcm(rec)) { rec.c.pcm_head = ch } else if (!ch) { rec.c.head_dead = 1 } })
        .catch(() => { rec.c.head_pending = 0; rec.c.head_dead = 1 })
async Radio_file_head(radio, rec):
    let w = radio.c.w
    let card = this.Radio_pool_file(radio, rec)
    let nav = w.c.ra_nav || this.Crate_nav()
    if (!card || !nav || !nav.read_range) return null
    let parts = ('pool/' + String(card.sc.path)).split('/').filter(Boolean)
    let name = parts.pop()
    let dir = parts.join('/')
    let HB = this.Radio_file_head_bytes()
    let got = await nav.read_range(dir, name, 0, HB)
    let raw = got ? got.buffer : null
    // a small file decodes whole about as fast — no play-in needed
    if (!raw || !(got.size > HB * 1.5)) return null
    if (raw.byteLength > HB) raw = raw.slice(0, HB)
    let decoded = await new OfflineAudioContext(1, 1, 48000).decodeAudioData(raw)
    let n = decoded.length - 48000
    if (!(n > 48000 * 4)) return null
    let channels = []
    let ch = 0
    while (ch < Math.min(2, decoded.numberOfChannels)) {
        channels.push(new Float32Array(decoded.getChannelData(ch).subarray(0, n)))
        ch = ch + 1
    }
    decoded = null
    let g = this.Ra_gain_for(w, this.Radio_file_rms_lufs(channels), this.Ra_peak(channels))
    rec.c.head_gain = g
    await this.Ra_bake_gentle(channels, g.linear)
    console.log('📻 file road: ' + String(rec.sc.title || rec.sc.id).slice(0, 40) + ' play-in ready (' + Math.round(n / 48000) + 's)')
    return channels

// Radio_file_rms_lufs — a rough integrated loudness off every 16th sample: 20·log10(rms) − 0.7.  null on silence.
Radio_file_rms_lufs(channels):
    let sum = 0
    let n = 0
    for (const chan of channels) {
        let i = 0
        while (i < chan.length) {
            sum = sum + chan[i] * chan[i]
            n = n + 1
            i = i + 16
        }
    }
    if (!(n > 0) || !(sum > 0)) return null
    return 20 * Math.log10(Math.sqrt(sum / n)) - 0.7

// Radio_file_choose — at the open: take the file road for this record?  Yes when its PCM stands, or when the chunk road has
//  nothing to play (it must wait for the decode).  `whole` opens at 0:00 (a pooled track, or a head the policy earned); else
//   the needle lands where the chunk road's would (the offer's cut, plus the tune-in start), so the face reads the same.
Radio_file_choose(radio, rec, hbase, start):
    radio.c.file = null
    if (radio.c.file_next === rec) radio.c.file_next = null
    let road = this.Radio_file_road(radio, rec)
    if (!road) return null
    let have = this.Radio_file_kick(radio, rec, road)
    if (!have && this.Radio_playable(rec)) return null
    let whole = (road === 'lofi' || hbase > 0) ? 1 : 0
    let secs = whole ? 0 : (+(rec.sc.pv_off || 0)) * this.Ra_seg_secs() + start * (+(rec.sc.seg_secs || 2))
    radio.c.file = { id: String(rec.sc.id), road: road, whole: whole, start: Math.round(secs * 48000), at: Math.round(secs * 48000), since: Date.now(), ch: null, n: 0 }
    return radio.c.file

// Radio_file_tick — the pump's look while the file road plays: wait for the decode, lay slices up to the ahead-window,
//  advance at the end.  The chunk road's own advance (Radio_played_out), face and prime.
async Radio_file_tick(radio, era, rec):
    let w = radio.c.w
    let AC = radio.c.gat.AC
    let f = radio.c.file
    // THE PLAY-IN SWAP: laying from the head and the whole is in ⇒ carry on from the whole at the same sample
    if (f.ch && f.head && this.Radio_file_pcm(rec)) {
        f.ch = this.Radio_file_pcm(rec)
        f.n = f.ch[0].length
        f.head = 0
        rec.c.pcm_head = null
        if (!(+(rec.sc.seconds || 0) > 0)) {
            radio.sc.of = Math.round(f.n / 48000)
            radio.bump()
        }
        this.Radio_trace(radio, { ev: 'file-whole', at: Math.round(f.at / 48000), secs: Math.round(f.n / 48000) })
    }
    if (!f.ch) {
        let pcm = this.Radio_file_kick(radio, rec, f.road) ? this.Radio_file_pcm(rec) : null
        let head = 0
        if (!pcm && f.whole && rec.c.pcm_head && f.at < rec.c.pcm_head[0].length) {
            pcm = rec.c.pcm_head
            head = 1
        }
        if (!pcm) {
            // STILL DECODING — or it never will.  Give up after 30s or on a dead decode: back to the chunks if any stand,
            //  else the dial turns.  Meanwhile the face says 'digging', not a silent 'playing'.
            if (rec.c.file_dead || Date.now() - f.since > 30000) {
                this.Radio_trace(radio, { ev: 'file-give-up', road: f.road, dead: rec.c.file_dead ? 1 : 0 })
                radio.c.file = null
                if (this.Radio_playable(rec)) {
                    this.Radio_supply_go(radio, era, rec)
                } else {
                    radio.c.rec = null
                    w.c.play = null
                    radio.bump()
                }
                this.Radio_pump_soon(radio, era, 50)
                return
            }
            if (radio.sc.Radio === 'playing' && !(radio.c.end > AC.currentTime)) this.Radio_state(radio, 'digging')
            this.Radio_pump_soon(radio, era, 250)
            return
        }
        f.ch = pcm
        f.n = pcm[0].length
        f.head = head
        if (f.at >= f.n) {
            f.at = 0
            f.start = 0
        }
        // a pool card often knows no length — the decode does (the whole's, never the play-in's)
        if (!head && !(+(rec.sc.seconds || 0) > 0)) {
            radio.sc.of = Math.round(f.n / 48000)
            radio.bump()
        }
        this.Radio_trace(radio, { ev: 'file-open', road: f.road, at: Math.round(f.at / 48000), secs: Math.round(f.n / 48000), waited: Date.now() - f.since })
    }
    // the belt (Ra_pcm_sweep) frees what nobody touched for 30s — we are touching it
    rec.c.pcm_ts = Date.now()
    let now = AC.currentTime
    let SLICE = 96000
    let fed = 0
    while (((radio.c.end || now) - now) < 8 && f.at < f.n && fed < 4) {
        let to = Math.min(f.n, f.at + SLICE)
        let chans = []
        for (const c2 of f.ch) chans.push(c2.subarray(f.at, to))
        this.Radio_place(radio, { channels: chans, n: to - f.at })
        f.at = to
        fed = fed + 1
    }
    if (fed > 0) {
        radio.c.first_feed = 1
        radio.c.ever_played = 1
        if (radio.sc.Radio !== 'playing') this.Radio_state(radio, 'playing')
    }
    now = AC.currentTime
    // the play-in ran out before the whole landed: wait on it (kick keeps it coming), never "played out"
    if (f.head && f.at >= f.n) {
        this.Radio_file_kick(radio, rec, f.road)
        if (radio.sc.Radio === 'playing' && !(radio.c.end > now)) this.Radio_state(radio, 'digging')
    } else if (f.at >= f.n && now >= (radio.c.end || 0) - 2.0) {
        radio.c.file = null
        this.Radio_played_out(radio)
    }
    this.Radio_face_tick(radio, AC)
    this.Radio_render_note(radio, radio.c.gat)
    if (((radio.c.end || 0) - now) > 4) {
        await this.Radio_prime(radio, era)
        if (radio.c.era !== era) return
    }
    if (radio.c.era !== era) return
    this.Radio_pump_soon(radio, era, 400)

// Radio_file_pause — rewind the file cursor to what was actually heard (the scheduled-but-unplayed tail dies with the voice)
Radio_file_pause(radio, AC):
    let f = radio.c.file
    let left = Math.max(0, (radio.c.end || 0) - AC.currentTime)
    let heard = Math.max(0, (radio.c.sched || 0) - Math.round(left * 48000))
    if (f.ch) f.at = Math.min(f.n, f.start + heard)
    radio.c.sched = heard
//#endregion

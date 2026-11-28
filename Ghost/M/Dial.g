// Dial.g — WHAT PLAYS NEXT: where music can come from (Radio_sources), the dial that picks a record (fresh first),
//  a choice of source as an arrival (Dial_decide, Radio_press — AtheoryArrive_todo §7 rung 3), and the lineup, the standing
//   programme the radio plays through.
//  Part of the radio family (Radio.g's header has the map; split out of Radio.g 2026-11-22 — Radio_todo §0.t).

//#region dial — pick the next record off the shelf, FRESH first (the stoker keeps it stocked)
Radio_pub(w):
    // A WORLD MAY PIN ITS OWN IDENTITY (2026-09-03).  Every other world-scoped fact the music layer
    //  needs is already pinnable on `.c` — `w.c.ra_nav`, `w.c.mardir` — but the pub was always resolved
    //   from the LIVE self, so a Book's shelves ended up keyed by whichever runner tab happened to run it
    //    and its fixture would not verify on a second tab (caught exactly that way: `shop,pub:e747cbed…`
    //     against `shop,pub:da060c94…`).  A pinned world answers for itself; a live one is unchanged.
    if (w && w.c && w.c.ra_pub) { return String(w.c.ra_pub) }
    let M = this.top_House()
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    // the prepub rides sc (Clustation_concrete) — c.keys is {pub, key} only, so the old
    //  c.keys.prepub read was ALWAYS undefined: the live shelf never keyed by identity,
    //   which silently orphaned the share's serving side from the stoker's stock.
    let p = ident?.sc?.prepub
    if (p) return String(p)
    let lw = M.o({ A: 'Lies' })[0]?.o({ w: 'Lies' })[0]
    return M.Lies_self?.(lw)?.prepub ?? null

// the dial reads the shelf and NEVER digs (that's the stoker's loop): (1) a FRESH pick — a
//  record not in heard-this-sitting (skip_ids); (2) none fresh = the set is EXHAUSTED — poke
//   the stoker to CHURN and REPLAY meanwhile (a radio never goes quiet because the crate ran
//    out; sc.replays counts the honesty, and it stops climbing the moment fresh stock lands).
// Radio_source_next — the source chip's cycle verb (Siphon_todo P2 / SoundPooling_todo §3.2):
//  stamp `sc.source` on the %Radio particle and let the dial obey it.  V1 cycles '' (the friends-
//   first ladder) ⇄ 'pool' (the OPFS SoundPool rung); the <friend> aim-lock stop joins the cycle
//    when the aimed dial grows a source face.  '' rides as ABSENT (the local delete idiom — see
//     aim_by above), so an untouched radio snaps byte-identically.
// ── WHO AM I LISTENING WITH — THE CHOOSER (the owner 2026-09-05: *"it's online but I can't switch to it
//  yet! when multiple Pier are online we should make the Grink in 'from Grink' a dropdown (but upwards)
//   chooser"*).  `radio.sc.aim` ALREADY narrowed the dial to one holder (Radio_dial_pool prefers the aimed
//    records; Radio_pool_catch obeys it) — but nothing let a PERSON set it: the only writer was the
//     aim_wish a just-sealed join stashes, so a friend who came online after the seal was unreachable
//      except by luck of the draw.  These two verbs are the whole missing half: read the choices, pick one.
// Radio_sources — the pickable holders, richest-first: one row per %Theirs crate that has something
//  playable, wearing the friendly name, the count, whether they are LIVE right now (the same
//   `ra_source_live` presence the restock uses — absent hook = assume live), and whether the aim
//    is on them.  Pure: `o` throughout and no mints, so a face may call it every poll.
Radio_sources(w, radio):
    let out = []
    if (!w || !w.o) { return out }
    let aim = String(radio && radio.sc ? (radio.sc.aim || '') : '')
    for (const home of w.o({ Theirs: 1 })) {
        let pub = String(home.sc.pub || '')
        if (!pub) { continue }
        let shelf = home.o({ stock: 1, pub: pub })[0]   // probe-first: a poll must not vivify a shelf
        if (!shelf) { continue }
        let n = 0
        let pooled = 0
        for (const rec of this.Ra_recs(shelf)) { if (this.Radio_playable(rec)) { n = n + 1; if (this.Ra_rec_pooled && this.Ra_rec_pooled(rec)) { pooled = pooled + 1 } } }
        if (!n) { continue }
        let live = w.c.ra_source_live ? (w.c.ra_source_live(pub) ? 1 : 0) : 1
        let row = { pub: pub, name: this.Radio_friendly(w, pub), tracks: n, live: live }
        // ONLY THEIR POOL (owner 2026-11-28): every playable track they offer is a pool copy — no original of theirs is online
        //  (a phone with no folder).  The face says so, with a "?" that explains what a ♥ does then.
        if (pooled === n) { row.pool_only = 1 }
        if (aim && (pub.startsWith(aim) || aim.startsWith(pub))) { row.aimed = 1 }
        out.push(row)
    }
    // CREW FIRST, LABELLED (owner 2026-10-04: "group|label the Crew in sources") — my own other bodies are a different
    //  kind of source from a friend: same soul, no seat, no loan.  `crew:1` off the crew view; the face groups on it.
    let cself = this.Swarm_live_self ? this.Swarm_live_self() : null
    let crewpubs = (cself && this.Swarm_crew_view) ? this.Swarm_crew_view(cself).filter((r) => !r.mine).map((r) => String(r.prepub)) : []
    for (const row of out) { if (crewpubs.some((c) => c && (row.pub.startsWith(c) || c.startsWith(row.pub)))) { row.crew = 1 } }
    // A FRIEND'S BODIES ONLINE (owner 2026-11-28, the crew view on their boast — Swarm_crew_live): each row lists who of theirs is
    //  up and which of those hold music, so the face can show "laptop · phone" under a friend.  Read-only for now: choosing one
    //   body needs per-body routing (App_todo §0 (d)), so the list informs, it does not aim.
    let fpeering = (cself && this.Swarm_peering) ? this.Swarm_peering(cself) : null
    if (fpeering && this.Swarm_crew_live) {
        for (const row of out) {
            if (row.crew) { continue }
            let fpier = fpeering.o({ Pier: 1 }).find((p) => p.sc.pub && (String(p.sc.pub).startsWith(row.pub) || row.pub.startsWith(String(p.sc.pub))))
            let bodies = fpier ? this.Swarm_crew_live(null, fpier) : []
            if (bodies.length) { row.bodies = bodies.map((b) => ({ pub: b.pub, name: b.name, post: b.post, records: b.records, pocket: b.pocket })) }
        }
    }
    out.sort((a, b) => ((b.crew || 0) - (a.crew || 0)) || (b.live - a.live) || (a.name < b.name ? -1 : (a.name > b.name ? 1 : 0)))
    // BORROWABLE FRIENDS (GrantBorrowing): a Cave lists its Captain's friends too — reachable by presenting a
    //  loan when chosen.  One with a live loan reads as a normal (empty-until-seated) row; one without says
    //   the Captain must come online.  A crate row already standing for the same friend just gets the flag.
    let bself = this.Swarm_live_self ? this.Swarm_live_self() : null
    let brows = (bself && this.Swarm_borrow_sources) ? this.Swarm_borrow_sources(bself) : []
    for (const br of brows) {
        let hit = out.find((r) => r.pub === br.of)
        if (hit) { if (!br.live) { hit.needs_captain = 1; hit.live = 0 }; continue }
        let row = { pub: br.of, name: br.name, tracks: 0, live: br.live, borrow: 1 }
        if (!br.live) { row.needs_captain = 1 }
        if (aim && (br.of.startsWith(aim) || aim.startsWith(br.of))) { row.aimed = 1 }
        out.push(row)
    }
    // YOUR OWN SHELF IS A PLACE TO LISTEN FROM TOO (the owner 2026-09-06: *"LOCAL isn't in the source list —
    //  only friends and any friend and soundpool"*).  The dial has had an own rung behind sc.own all along
    //   (Radio_source_toggle flips it), but the chooser was built from %Theirs crates only, so a listener
    //    who wanted their own records had no row to press.  Probe-first like every other row; a body with
    //     no playable record of its own (a bare Cave) gets no row, which is the honest answer.  Last, after
    //      the friends, and marked own:1 so the face wires it to Radio_own_set rather than an aim.
    let me = this.Radio_pub(w) || 'me'
    let mineHome = w.o({ Mine: 1, pub: me })[0]
    let mineShelf = mineHome ? mineHome.o({ stock: 1, pub: me })[0] : null
    if (mineShelf) {
        let own = 0
        for (const rec of this.Ra_recs(mineShelf)) { if (this.Radio_playable(rec)) { own = own + 1 } }
        if (own) { out.push({ pub: '', own: 1, name: 'LOCAL', tracks: own, live: 1, aimed: (radio && radio.sc && radio.sc.own) ? 1 : 0 }) }
    }
    return out
//#region THE DIAL ON ROWS — a choice of where to listen is an arrival (AtheoryArrive_todo §7 rung 3)
//  The source chooser (a friend · any friend · your own · SoundPool · the chip's flip) used to decide in the FACE: each handler
//   captured `changed` before any ghost call, because Radio_own_set clears `own` and a skip read after it missed (RadioFace's own
//    warning).  Now a press is said once — the press and the radio's choice as it stood (Dial_reading) — and Dial_decide, pure,
//     turns it into Takes in order.  On /Radio that is a MOVE: the press is taped on A:Radio > A:Dial (Radio_press → TheA_io), the
//      run loop moves it (Dial_woken) and the holder's edge does the Takes (Radio_ran → Dial_do).  Anywhere else (/, a Book) the same
//       rules are decided and done at once.  ▶ and ⏭ stay direct: the click is the gesture the AudioContext waits on.
//
//      A:Radio %TheAAttend:run
//        A:Dial / w:Dial
//          %TheAIO:press,heard,takes,keep:32
//            %TheAHeard:3,take:3,press:aim,pub:940f…,state:playing,gat,own     ← what was pressed, and the choice it was pressed on
//          %TheASynapse:press,sum:count      ← every press is its own decision
//          %Take:own,off · %Take:aim,pub:940f… · %Take:skip                   ← decided; Radio_ran does them in order

// the radio's choice as it stands: the reading a press is decided against (a yes rides as 1 or absent)
Dial_reading(radio):
    let r = { state: String(radio.sc.Radio || 'off') }
    if (radio.c.gat) r.gat = 1
    if (radio.sc.own) r.own = 1
    if (radio.sc.source === 'pool') r.pool = 1
    if (radio.sc.aim) r.aim = String(radio.sc.aim)
    return r

// Dial_decide — PURE: a press (aim+pub · any · own · pool · flip) against a reading → the Takes, in order.  A choice that changes where
//  the music comes from is heard at once (owner 2026-09-22: "when I change the source it should hit the next track button for me") —
//   a skip, or, with no device yet, a go (Radio_skip's own rule)
Dial_decide(r, p):
    let takes = []
    let heard = (changed) => {
        if (changed) takes.push(r.gat ? { Take: 'skip' } : { Take: 'go' })
    }
    if (p.press === 'aim') {
        takes.push({ Take: 'aim', pub: String(p.pub) })
        heard(!!r.own || !!r.pool || String(r.aim || '') !== String(p.pub))
    }
    if (p.press === 'any') {
        takes.push({ Take: 'own', off: 1 })
        takes.push({ Take: 'aim', any: 1 })
        heard(!!r.own || !!r.pool || !!r.aim)
    }
    if (p.press === 'own') {
        takes.push({ Take: 'own', on: 1 })
        heard(!r.own)
    }
    if (p.press === 'pool' && !r.pool) {
        takes.push({ Take: 'flip' })
        heard(1)
    }
    if (p.press === 'flip') takes.push({ Take: 'flip' })
    return takes

// Radio_press — what the face calls: { press, pub? }.  Taped on the page's dial when there is one, else decided and done at once
Radio_press(radio, p):
    if (!radio || !radio.sc || !p || !p.press) return 0
    let r = this.Dial_reading(radio)
    let A = this.top_House().o({ A: 'Radio' })[0]
    let B = A && radio.c.w && A.o({ w: 'Radio' })[0] === radio.c.w ? A.o({ A: 'Dial' })[0] : null
    if (B && this.TheA_io) {
        let sc = { press: String(p.press), ...r }
        if (p.pub) sc.pub = String(p.pub)
        this.TheA_io(B, 'press', sc)
        this.knock?.('press', 'Radio')
        return 1
    }
    this.Dial_do(radio, this.Dial_decide(r, p))
    return 1

// Dial_aw — stand the dial's compartment under a holder (RadioPage's think, or a Book)
Dial_aw(A):
    if (!A) return null
    let B = A.o({ A: 'Dial' })[0]
    let dw = B ? B.o({ w: 'Dial' })[0] : null
    if (dw) return dw
    dw = A.oai({ A: 'Dial' }).oai({ w: 'Dial' })
    dw.oai({ TheAIO: 'press' }, { keep: 32 })
    dw.oai({ TheASynapse: 'press' }, { sum: 'count' })
    return dw

// Dial_woken — THE MOVE: one press, its Takes written after any still waiting (sum:count — each press decides against the reading taped
//  with it)
Dial_woken(w, synapse, pulse):
    let s = pulse.sc
    let p = { press: s.press, pub: s.pub }
    for (const t of this.Dial_decide(s, p)) w.i(t)

// Dial_do — THE EDGE: the Takes, in order, through the radio's own verbs (each keeps its own laws: the one-control exclusivity, the
//  pin, the stash mirror)
Dial_do(radio, takes):
    for (const t of takes) {
        if (t.Take === 'aim') this.Radio_aim_set(radio, t.any ? '' : String(t.pub || ''))
        if (t.Take === 'own') this.Radio_own_set(radio, t.on ? 1 : 0)
        if (t.Take === 'flip') this.Radio_source_next(radio)
        if (t.Take === 'skip') this.Radio_skip(radio)
        if (t.Take === 'go') {
            let p = this.Radio_go(radio, null)
            if (p && p.catch) p.catch((er) => {})
        }
    }
    if (takes.length) this.top_House().bump_version?.()
//#endregion
// Radio_own_set — PIN the dial to your own shelf, or release it, as a SETTER (Radio_source_toggle is a flip,
//  which a chooser row cannot use — pressing LOCAL twice must not bounce you back to friends).  Choosing own
//   is one control with the pool and the aim, the same law Radio_aim_set keeps: you cannot be on your own
//    records AND aimed at a friend AND on the pool at once, so the other two clear.  Kept by Radio_choice_keep
//     like every deliberate choice (sc.own rides the same radio stash the source and aim do).
Radio_own_set(n, on):
    let radio = n
    if (!radio || !radio.sc) { return 0 }
    let was = radio.sc.own ? 1 : 0
    if (on && was) { return 1 }
    if (!on && !was) { return 0 }
    this.Radio_source_toggle(radio)
    if (on) {
        if (radio.sc.source) { delete radio.sc.source }
        if (radio.sc.aim) { delete radio.sc.aim }
        if (radio.sc.aim_by) { delete radio.sc.aim_by }
        if (radio.sc.note) { delete radio.sc.note }
        console.log('📻 listening to your own records')
    }
    radio.bump()
    this.Radio_choice_keep(radio)
    return on ? 1 : 0
// Radio_choice_keep — A CHOICE IS DURABLE MATTER (2026-09-05, the owner: *"can we get it to stay on
//  SoundPooling if that was where its last source was pointed"*).  The two verbs below are the only
//   places a PERSON says who they want to listen with, and until now that answer lived exactly as long
//    as the tab did: `sc.source` / `sc.aim` sit on the %Radio particle in a runtime world, and a world
//     is not persisted.  Refresh and the dial walked silently back to friends-first — the listener's
//      deliberate choice undone by nothing more than a reload, with no line saying so.
//  So every deliberate choice is mirrored into the House stash, the ONE durable home a device with no
//   folder actually has (the ninth pillar — Swarm_radio_stash in Swarm.g holds the reasoning, the
//    new-friend exception, and the live-self guard that keeps a Book's puppets out of it).  Fire-and-
//     forget: no stash (a Book world, a runner, Swarm not yet deposited) simply means no mirror, and the
//      radio behaves exactly as it did before.
Radio_choice_keep(radio):
    let M = this.top_House()
    if (!radio || typeof M.Swarm_radio_stash !== 'function') { return 0 }
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    if (!ident) { return 0 }
    return M.Swarm_radio_stash(radio.c.w, ident, radio)
// Radio_aim_set — PIN the radio to one holder, or let it roam again with an empty pub.  Choosing a friend
//  also leaves SoundPool mode (the chip is one control: you cannot be aimed at a friend AND on the pool),
//   and clears the note the empty-pool rung may have left.  Deletes rather than blanks — a snapped scalar
//    rides as a value or is ABSENT.  Returns the name now aimed at, or '' when roaming.
//  ⚠ MUST ALSO LEAVE `own` (found live, 2026-09-22): Radio_own_set's own comment states the three-way
//   law — "you cannot be on your own records AND aimed at a friend AND on the pool at once, so the other
//    two clear" — and enforces it when TURNING own ON (clears source+aim+aim_by there). This direction
//     never enforced the same law: aiming at a friend while `own` was still set left both flags standing
//      together, and the dial's own fallback ladder checks `radio.sc.own` FIRST, unconditionally, before
//       ever reaching the friend/pool path — so the aim silently never took effect. A live tab was found
//        wearing exactly this: `aim:940f93acb9267404,aim_by:Lump,own` all at once, the face reporting
//         "listening with Lump" while the dial kept serving the listener's own shelf forever.
Radio_aim_set(n, pub):
    let w = n ? n.c.w : null
    let radio = n
    if (!w || !radio || !radio.sc) { return '' }
    let want = String(pub || '')
    if (want !== String(radio.sc.aim || '')) { this.Radio_queue_clear(radio) }
    // PINNED = A HUMAN CHOSE THIS (2026-10-04, Lump aimed at Grav kept playing Inko): the dial's own aim lock
    //  (Radio_aim_at, "who we are listening with") hands the radio on when its holder runs dry; a CHOSEN source
    //   never does — it waits for that holder and says so.  On .c (runtime; a restored stash re-pins it,
    //    Swarm_radio_rehydrate), so no snap moves.
    if (want) { radio.c.pinned = 1 } else { delete radio.c.pinned }
    if (!want) {
        if (radio.sc.aim) { delete radio.sc.aim }
        if (radio.sc.aim_by) { delete radio.sc.aim_by }
        radio.bump()
        this.Radio_choice_keep(radio)
        return ''
    }
    // LEAVE `own` THE SAME WAY Radio_own_set DOES (Radio_source_toggle) — not a bare delete: it also
    //  wipes the now-stale Lineup/Streams cards (drawn from the OTHER side of the exclusivity rule)
    //   and clears solo/solo_by/ready, exactly the cleanup own→friends has always needed and never got.
    if (radio.sc.own) { this.Radio_source_toggle(radio) }
    radio.sc.aim = want
    let nice = this.Radio_friendly ? this.Radio_friendly(w, want) : ''
    if (nice) { radio.sc.aim_by = nice } else if (radio.sc.aim_by) { delete radio.sc.aim_by }
    if (radio.sc.source) { delete radio.sc.source }
    if (radio.sc.note) { delete radio.sc.note }
    // SWITCHING TO A FRIEND PROCURES THE SEAT (GrantBorrowing, owner 2026-09-28: "when you switch sources it'll
    //  procure the Borrow and kick another Cave ... it can also indicate your Captain needs to come online to
    //   reach such source").  A Cave presents its loan (the friend seats it, logs the last one out, casts it
    //    the catalog at once); the Captain takes a lent seat back; a Cave with no live loan is told why.
    //  Live-only: a Book world has no live self, so nothing here moves a fixture.
    let bself = this.Swarm_live_self ? this.Swarm_live_self() : null
    let bw = bself && this.Swarm_station_world ? this.Swarm_station_world() : null
    if (bself && bw && this.Swarm_borrow_use) {
        let got = this.Swarm_borrow_use(bw, bself, want)
        if (got === 'needs_captain') radio.sc.note = this.Radio_clean('your Captain needs to come online to reach ' + (nice || want.slice(0, 8)))
    }
    radio.bump()
    this.Radio_choice_keep(radio)
    console.log('📻 listening with ' + (nice || want.slice(0, 8)))
    return nice || want.slice(0, 8)
Radio_source_next(n):
    let radio = n
    if (!radio || !radio.sc) { return '' }
    if (radio.sc.source === 'pool') {
        delete radio.sc.source
    } else {
        radio.sc.source = 'pool'
    }
    radio.bump()
    this.Radio_choice_keep(radio)
    return radio.sc.source || ''
// Radio_dial_pool_local — the SOUNDPOOL rung (SoundPooling_todo §3.2): the own-shelf dial walk
//  (Ra_dial_next — heard-gated, stock-aware) pointed at MY OPFS pool shelf instead of the library.
//   PROBED, never minted (the ShuffleFace law: a dial poll must not vivify a home) — no pool home
//    standing simply means nothing pooled yet.  `retry` is the replay pass (exhaustion is not
//     starvation — the same law as the friend pool).
Radio_dial_pool_local(w, radio, retry):
    let pub = this.Radio_pub(w) || 'me'
    let shelf = this.Pool_stock(w, pub)
    if (!shelf) { return null }
    // a pooled card whose file plays here needs no preview (the file road, Radio_file_road)
    let playable = (r) => !!(this.Pool_file_plays && this.Pool_file_plays(w, r))
    if (retry) { return this.Ra_dial_next(w, shelf, { playable }) }
    return this.Ra_dial_next(w, shelf, { skip_ids: this.Radio_heard(radio), playable })
// Radio_pocket_why — is the SoundPool THE music on this body, rather than a chip below the friends?  '' when not;
//  'norelay' when the relay socket has been down past a grace (nobody can reach us); 'nofolder' when the body has no
//   FSA folder (`listen_only`: no picker, or thin by choice — a phone, an installed PWA) so its own shelf is empty.
//  Both are TAB-WIDE live facts, so a Book never reads them (Story_replaying — the live-reads-leak scar).
Radio_pocket_why(w):
    if (typeof this.Story_replaying === 'function' && this.Story_replaying()) return ''
    if (this.Radio_relay_down()) return 'norelay'
    let top = this.top_House()
    if (top && top.c && top.c.listen_only) return 'nofolder'
    return ''
// Radio_relay_down — the station socket (Socket_real on w:Swarm) has been unreachable for over 5s.  PROBED, never
//  vivified: no station standing yet is "unknown", not down.  The grace keeps a reconnect blip from flipping the dial.
Radio_relay_down():
    let A = this.top_House().o({ A: 'Clustation' })[0]
    let sw = A ? A.o({ w: 'Swarm' })[0] : null
    let port = sw ? sw.o({ transport: 1, type: 'websocket' })[0]?.c?.port : null
    if (!port || !port.real || port.is_open()) return false
    return !!port.down_since && Date.now() - port.down_since > 5000
// Radio_pocket_dial — the SoundPool, the way the pool source dials it: what stands; else rebuild the catalog from
//  pool/ on disk (a folderless tab has no account snap, so its pool CATALOG dies on reload while the FILES do not)
//   and heal previews, then dial again; else replay.  null = the pocket really is empty.
async Radio_pocket_dial(w, radio):
    let prec = this.Radio_dial_pool_local(w, radio)
    if (prec) { console.log('📻 next [pocket] ✓ ' + (prec.sc.title || prec.sc.id)); return prec }
    if (typeof this.Pool_owner === 'function') {
        let powner = this.Pool_owner(w)
        if (typeof this.Pool_resurrect === 'function') {
            try { await this.Pool_resurrect(w, powner) } catch (er) { console.log('🏊⚠ pool resurrect: ' + er) }
        }
        if (typeof this.Pool_previews_heal === 'function') {
            try { await this.Pool_previews_heal(w, powner) } catch (er) {}
        }
        prec = this.Radio_dial_pool_local(w, radio)
        if (prec) { console.log('📻 next [pocket] ✓ ' + (prec.sc.title || prec.sc.id) + ' (after the heal)'); return prec }
    }
    prec = this.Radio_dial_pool_local(w, radio, 1)
    if (prec) {
        radio.sc.replays = (+(radio.sc.replays || 0)) + 1
        radio.bump()
        console.log('📻 next [pocket] ↻ replay ' + (prec.sc.title || prec.sc.id))
    }
    return prec
// Radio_pool_steward — the AMBIENT STEWARD OCCASION (SoundPooling_todo §3.1): at a track advance (a
//  natural session seam) sit the Quartermaster down over MY OWN library and let it press into the
//   OPFS pool.  DEFAULT-OFF behind `top.c.pool_steward` (the backpressure-knob precedent — flip it
//    live: `H.top_House().c.pool_steward = 1`).  Humdinger-gated (a Book must never press real
//     bytes), and OWN-LIBRARY ONLY — the lib mapping for a shareless streaming phone is the open
//      Portability_todo §3/§4 question this deliberately does NOT guess at (the doc's tripwire);
//       a phone with no library gets the Siphon's explicit act instead.
//  The cap is `top.c.pool_steward_cap` tracks (default 24), COMPOSED through the declared %Pool
//   compartments (Pool_defs — pools of defined size); no %Pool declared = one taste-pool.
//  ⚠ NAMED _pool_steward, NOT _autopress: Radio_autopress ALREADY EXISTS below (~line 2269) as the
//   auto-PLAY-your-own-shelf verb — a totally different thing.  The earlier collision made this
//    steward dead code (the later def won) AND turned the dial's call into an accidental auto-play.
async Radio_pool_steward(w, radio):
    let top = this.top_House ? this.top_House() : null
    if (!top || !top.c || !top.c.humdinger) { return null }
    if (!this.Pool_consent(w)) { return null }     // nothing touches bytes before the device said yes
    // the same expiring latch as Pool_fill_pump (2026-09-12): a sit-down that never came back is dead, not busy
    if (top.c.pool_steward_busy && Date.now() - (+top.c.pool_steward_busy) < this.Pool_knobs().pump_latch_ms) { return null }
    let pub = this.Radio_pub(w) || 'me'
    let lhome = w.o({ Mine: 1, pub: pub })[0]
    let lib = lhome ? lhome.o({ stock: 1, pub: pub })[0] : null
    let held = lib ? this.Ra_recs(lib).length : 0
    // DECLARING A POOL IS THE CONSENT (2026-09-03 — MusuPoolRandom already says this in a sworn sentence;
    //  it just was not true of the steward yet).  Two different acts were sharing one default-off knob:
    //   · the AMBIENT PRESS over your own library into an undeclared taste-pool — nobody asked for that,
    //      so it stays behind `top.c.pool_steward` exactly as before;
    //   · keeping a compartment YOU DECLARED at the cap YOU SET — that is not an extra liberty, it is the
    //      declaration's whole meaning.  A cap that never evicts is not a cap.
    //  This mattered most on the one body that pools by default: a bare Cave has no library, so the
    //   own-library bail below returned before the steward could ever evict, and its pool would fill to
    //    the cap and then simply stop — the radio catch stops catching and nothing ever rotates out.
    let declared = this.Pool_defs(w, 0).filter((p) => p.name).length
    if (!declared && !top.c.pool_steward) { return null }
    if (!held && !declared) { return null }
    // no Mine at all (the bare Cave) — stand my own empty shelf, the same one Radio_dial stands, so
    //  the goal/diff pass has a lib to read: with nothing held, every want is a 'pull' and the only work
    //   the serve loop finds is the eviction the cap is asking for.
    if (!lib) { lib = this.Ra_home_self(w, pub) }
    let nav = w.c.ra_nav || (this.Crate_nav ? this.Crate_nav() : null)
    if (!nav) { return null }
    let pool = this.Ra_home_pool(w, pub)
    let cap = +(top.c.pool_steward_cap || 24)
    top.c.pool_steward_busy = Date.now()
    let got = null
    try {
        // CIRCULATION (SoundPooling_todo, 2026-09-03): a 'random' pool draws from every mirrored catalog;
        //  its pull-wants become standing bookings toward their holders (reach_on-gated, like every reach).
        got = await this.Pool_quarter_serve(w, nav, lib, pool, lib, cap, this.Pool_sources(w))
        let self = this.Swarm_live_self ? this.Swarm_live_self() : null
        // the yes IS the fills switch — a consented pool books its pulls (the old reach_on knob stays as an override)
        if (self && (w.c.reach_on || this.Pool_consent(w))) { let b = this.Pool_fill_wants(w, self); if (b && w.c.pool_fill_fresh) { console.log('🏊 steward: booked ' + w.c.pool_fill_fresh + ' circulation fill(s) (' + b + ' standing)') } }
    } catch (er) { console.log('🏊 steward: press round failed — ' + String(er).slice(0, 140)) }
    delete top.c.pool_steward_busy
    if (got && (got.pressed || got.evicted || got.fails)) {
        console.log('🏊 steward: pressed ' + got.pressed + ' · evicted ' + got.evicted + ' · deferred ' + got.deferred + (got.fails ? ' · FAILS ' + got.fails : ''))
    }
    return got
async Radio_dial(radio):
    let w = radio.c.w
    let pub = this.Radio_pub(w) || 'me'
    let shelf = this.Ra_home_self(w, pub)
    let stoker = this.Stoker_ensure(w)
    // A JOIN IN FLIGHT OUTRANKS EVERY RUNG (2026-08-11, the owner: *"we need some way to stop the
    //  Radio starting until we finish the Invite... otherwise it starts playing some other Pier who
    //   is online"*).  because='joining' is the INVITEE mid-join (Swarm_expect_joining arms it at
    //    redeem-time): a tab that scanned a QR is here to hear THAT friend, and the lineup/pool
    //     rungs below would happily start whoever else is live in the meantime.  So hold everything
    //      until the seal lands (the arrival probe meets and hoping stops) or the 15s patience gives
    //       up — then every rung behaves exactly as before.  The INVITER's because='invite' keeps
    //        only the bottom-rung hold further down: minting a QR mid-session must never stop the
    //         music already playing.
    let supj = this.Supervisor_w ? this.Supervisor_w(this.top_House()) : null
    if (supj && this.Supervisor_hoping(supj, 'swarm.arrival') && this.Supervisor_because(supj, 'swarm.arrival') === 'joining') {
        let jnote = 'joining your friend — one moment'
        if (radio.sc.note !== jnote) { radio.sc.note = jnote; radio.bump() }
        return null
    }
    // THE AIM WISH — a just-sealed join names who to listen with (Swarm_accept stashes it; the
    //  radio may not even have been standing at seal-time).  Consumed into the ordinary aim lock,
    //   which the dial's aimed pool prefers as soon as any of their records land; until then every
    //    pick falls through exactly as before (an aim over an empty crate narrows nothing).
    //  ⚠ SAME LAW Radio_aim_set keeps (found live, 2026-09-22, same day as that fix): a listener who
    //   was on their own shelf before scanning the invite still wears `own`, and the dial's own
    //    fallback runs FIRST, unconditionally, below — so a fresh join's aim would be silently
    //     preempted forever, the exact symptom just fixed for the manual switch, hitting every
    //      newcomer who happened to be playing their own music before joining.
    let wish = this.top_House().c.aim_wish
    // a PINNED aim (a human chose it — Radio_aim_set) outranks any wish: the wish is spent, the choice stands
    if (wish && radio.c.pinned && radio.sc.aim) { delete this.top_House().c.aim_wish; wish = '' }
    if (wish) {
        delete this.top_House().c.aim_wish
        if (radio.sc.own) { this.Radio_source_toggle(radio) }
        radio.sc.aim = String(wish)
        let wname = this.Radio_friendly ? this.Radio_friendly(w, String(wish)) : ''
        if (wname) radio.sc.aim_by = wname
        if (!wname) delete radio.sc.aim_by
        radio.bump()
    }
    // THE SOUNDPOOL RUNG (SoundPooling_todo §3.2): the listener flipped the source chip to the
    //  OPFS pocket cache — a DELIBERATE flip, so the dial obeys it EXCLUSIVELY: no lineup, no
    //   friends, no own fall-through (a silent fall-through would mask an empty pool exactly the
    //    way the old own-replay masked a dead share).  Dry pool ⇒ the replay pass, then an honest
    //     note — flip the chip back for the ordinary ladder.
    if (radio.sc.source === 'pool') {
        // HEAL BEFORE GIVING UP (2026-09-05).  A pool card lands with its bytes and — until
        //  Ra_rec_previews_carry existed — with no `preview`, and Ra_dial_next skips every record without
        //   one.  So a full pocket dialled as "empty", which is the whole of what the owner has been
        //    seeing.  THE DIAL IS THE RIGHT SEAM for the retro pass: it is the one place guaranteed to run
        //     the moment a listener actually asks for their pool, it already mutates, and the sweep is
        //      bounded reads over a shelf that is already in hand.  The pump does it too, for the tab that
        //       is pooling in the background and never presses Next.
        // EVERY NEXT SAYS HOW IT WENT (the owner 2026-09-05): one line per click — the rung, the pick or the
        //  give-up, and the pocket's own sentence (Pool_whys) beside it so "empty" is never bare again.
        let pw = (typeof this.Pool_whys === 'function') ? this.Pool_whys(w) : null
        let pwl = pw ? '  (' + pw.line + ')' : ''
        let pname = (r) => (r.sc.artist ? String(r.sc.artist) + ' — ' : '') + String(r.sc.title || r.sc.id || '?')
        // WHAT IS READY, FIRST — A CLICK MUST NOT WAIT ON DISK (2026-09-12, eed: "doesn't seem to respond to me
        //  clicking next track very well").  This rung used to await the resurrect (a pool/ walk + hash of every
        //   new file) and the preview heal (up to 4 carries + ONE WHOLE-FILE ENCODE) BEFORE looking at the shelf —
        //    on every Next, while the pool was filling.  Eight dial ticks queued behind one encode; the eighth
        //     opened.  The heal was built for the "empty" pocket (cards with no preview), so it belongs on the
        //      empty road only: dial what stands; heal; dial again.  The pump keeps healing in the background.
        // THE STANDING ORDER FIRST — the prime decoded THIS record's opening (Radio_peek_next on the pool
        //  source); dialling anything else wastes it.  Drop, then validate, exactly as the ladder below does.
        let pheard = this.Radio_heard(radio)
        let pmag = w.o({ Mag: 'Streams' })[0]
        if (pmag) {
            for (const oc of pmag.o({ Card: 1 })) {
                let orec = oc.c.rec
                pmag.drop(oc)
                pmag.bump()
                if (!orec || oc.sc.own || pheard[String(orec.sc.id)]) continue
                if (!this.Radio_rec_pooled(radio, orec) || !this.Radio_can_play(radio, orec)) continue
                console.log('📻 next [pool] ✓ ' + pname(orec) + ' (primed)' + pwl)
                return orec
            }
        }
        let prec = this.Radio_dial_pool_local(w, radio)
        if (prec) { console.log('📻 next [pool] ✓ ' + pname(prec) + pwl); return prec }
        // A REPLAY STANDS ⇒ PLAY IT NOW, HEAL BEHIND (2026-11-16, Vingas: skipped through the unheard, then four Nexts sat
        //  ~17s silent — each awaited the resurrect + a whole-file preview heal before falling to the replay it already had).
        //   The disk work still runs; the next Next sees what it found.
        let pready = this.Radio_dial_pool_local(w, radio, 1)
        if (pready && typeof this.Pool_owner === 'function') {
            let powner = this.Pool_owner(w)
            let pbg = async () => {
                if (typeof this.Pool_resurrect === 'function') { await this.Pool_resurrect(w, powner) }
                if (typeof this.Pool_previews_heal === 'function') { await this.Pool_previews_heal(w, powner) }
            }
            if (!w.c.pool_heal_bg) {
                w.c.pool_heal_bg = 1
                pbg().catch((er) => console.log('🏊⚠ pool resurrect: ' + er)).finally(() => { w.c.pool_heal_bg = 0 })
            }
            radio.sc.replays = (+(radio.sc.replays || 0)) + 1
            radio.bump()
            console.log('📻 next [pool] ↻ replay ' + pname(pready) + ' — everything playable was heard' + pwl)
            return pready
        }
        if (typeof this.Pool_previews_heal === 'function' && typeof this.Pool_owner === 'function') {
            let powner = this.Pool_owner(w)
            // …AND FROM DISK FIRST (2026-09-05, the owner's "empty" after every reload): a tab with no folder
            //  has no account snap, so the pool CATALOG dies on reload while the pool FILES do not.  Rebuild the
            //   cards from pool/ before healing their previews — bounded, idempotent, silent when nothing is new.
            if (typeof this.Pool_resurrect === 'function') {
                try { await this.Pool_resurrect(w, powner) } catch (er) { console.log('🏊⚠ pool resurrect: ' + er) }
            }
            try { await this.Pool_previews_heal(w, powner) } catch (er) {}
            prec = this.Radio_dial_pool_local(w, radio)
            if (prec) { console.log('📻 next [pool] ✓ ' + pname(prec) + ' (after the heal)' + pwl); return prec }
        }
        let pagain = this.Radio_dial_pool_local(w, radio, 1)
        if (pagain) {
            radio.sc.replays = (+(radio.sc.replays || 0)) + 1
            radio.bump()
            console.log('📻 next [pool] ↻ replay ' + pname(pagain) + ' — everything playable was heard' + pwl)
            return pagain
        }
        console.log('📻 next [pool] ✗ gave up — nothing the dial can play' + pwl)
        let pnote = 'empty'   // the most minimal effective comms (owner 2026-09-03)
        // …UNLESS IT IS NOT EMPTY, ONLY NOT READY (2026-09-05: *"claims to have four but it says empty"*).  The
        //  cards are there — the wants were booked — and the bytes have not landed; "empty" then contradicts
        //   the count the chooser shows for the same shelf.  Same census the face reads (Pool_census).
        let pc = this.Pool_census ? this.Pool_census(w, this.Radio_pub(w) || 'me') : null
        if (pc && pc.cards > 0 && pc.ready === 0) { pnote = pc.cards + ' pooled · none playable yet' }
        if (radio.sc.note !== pnote) { radio.sc.note = pnote; radio.bump() }
        // SAY WHY, IN FULL, when the listener asked for the pool and got nothing — the one report (Pool_report)
        //  that a human at the console and a snap reader see identically.  Throttled to one a half-minute so a
        //   held-down Next does not scroll the console; humdinger-only so no Book ever prints it.
        let topD = this.top_House ? this.top_House() : null
        if (topD && topD.c && topD.c.humdinger && typeof this.Pool_report === 'function' && Date.now() - (+(w.c.pool_reported_at || 0)) > 30000) {
            w.c.pool_reported_at = Date.now()
            try { await this.Pool_report(w, this.Pool_owner ? this.Pool_owner(w) : null) } catch (er) {}
        }
        return null
    }
    // THE STANDING ORDER outranks the fallback ladder (2026-08-21): if peek placed a %Card on
    //  `Mag:'Streams'`, the prime decoded THAT record's opening and Radio_stream_ahead has been
    //   bringing it whole — dialling anything else would waste all of it on a coin flip.  Consume
    //    the order exactly the way the lineup rung below consumes its head: drop first, then
    //     validate (a stale card must not survive), aim on the actual pick.  Below the joining
    //      hold on purpose: a mid-join tab holds everything, order or no order.  Books never have
    //       a Streams Mag (peek is prime-gated), so this rung is inert in a driven world.
    let stheard = this.Radio_heard(radio)
    let stmag = w.o({ Mag: 'Streams' })[0]
    if (stmag) {
        for (const oc of stmag.o({ Card: 1 })) {
            let orec = oc.c.rec
            let oby = oc.sc.by
            let oown = oc.sc.own ? 1 : 0
            stmag.drop(oc)
            stmag.bump()
            if (!orec) continue
            if (oown !== (radio.sc.own ? 1 : 0)) continue
            if (stheard[String(orec.sc.id)]) continue
            if (!this.Radio_playable(orec)) continue
            if (oby) orec.c.play_by = oby
            this.Radio_aim_at(w, radio, orec)
            return orec
        }
    }
    // THE LINEUP first (the standing programme, the human 2026-07-19: "constantly producing
    //  Mag, up to 20 tracks further than the listened-to cursor"): consume its head card —
    //   the fill keeps it deep and every contributor represented.  Playing IS the cursor:
    //    a consumed card drops, the programme advances.
    this.Radio_lineup_fill(w, radio)
    let lu = this.Radio_lineup_ensure(w)
    let heard = this.Radio_heard(radio)
    // consume the lineup head — but SKIP any card already heard this sitting (#6): the user may have
    //  riffle-auditioned a track that was already queued, and the dial reaching its stale card would
    //   replay it, breaking "never repeat a track this sitting".  Drop-and-continue past heard heads.
    for (const head of lu.o({ Card: 1 })) {
        let hrec = head.c.rec
        let hby = head.sc.by                        // the %Card wears the friend crate pub; the raw %Record does not
        lu.drop(head)
        lu.sc.up_next = String(lu.o({ Card: 1 }).length)   // #7: keep the printed count live at consume-time (was only set at fill)
        // one re-balance token per consumed card — the throttle Radio_lineup_fill spends.  Minted
        //  HERE because a consumed card is the honest definition of "a track has gone by".
        lu.c.rebal_ok = 1
        lu.bump()
        if (hrec && heard[String(hrec.sc.id)]) continue    // already heard — drop the repeat, keep looking
        if (hrec) {
            if (hby) hrec.c.play_by = hby           // stash the source so Radio_open names it once the card is gone
            return hrec
        }
    }
    // no lineup (empty crates) — the direct dial as the fallback ladder, SOURCE-EXCLUSIVE.
    //  The human 2026-07-28: the tabs are "meant to be listening to each other's collections
    //   exclusively, unless they click to do so, or Pier finding|connection totally fails, and
    //    we tell the user there's nobody online".  So: FRIENDS by default; own stock ONLY when
    //     the listener flipped radio.sc.own (the RadioFace source switch).  Friend-only with
    //      nothing playable ⇒ an HONEST park — Radio_reason writes the "nobody online / gathering"
    //       note and we return null (the pump shows it) — NEVER a silent own-replay that masked a
    //        dead share and had both tabs quietly playing their own records.
    if (radio.sc.own) {
        let fresh = this.Ra_dial_next(w, shelf, { skip_ids: this.Radio_heard(radio) })
        if (fresh) return fresh
        this.Stoker_churn(stoker)
        let again = this.Ra_dial_next(w, shelf, {})
        if (again) {
            radio.sc.replays = (+(radio.sc.replays || 0)) + 1
            radio.bump()
        }
        return again
    }
    let pool = this.Radio_dial_pool(w, radio)
    if (pool) return pool
    // EXHAUSTION IS NOT STARVATION (2026-08-06).  The `own` ladder six lines up already concedes the
    //  principle in its own comment — "a radio never goes quiet because the crate ran out" — and then
    //   REPLAYS, counting the honesty in sc.replays.  The friend path had no such rung: once every
    //    playable friend record had been heard this sitting, the pool went empty and the dial fell
    //     straight through to Radio_reason, which wrote "gathering music from <them> — nothing has
    //      arrived yet".  That note is simply FALSE in this state, and it is the exact line the human
    //       read as the radio being broken.  Measured live: `starved recs=18 probe=4` — eighteen records
    //        in the crate, four of them fully playable and already played, and the page saying nothing
    //         had arrived.
    //  A friend crate deepens continuously anyway (Ra_restock_beat on the share beat), so nothing needs
    //   poking here the way Stoker_churn pokes the SELF shelf — that stoker does not fill friend crates
    //    and calling it here would be aiming the repair at the wrong producer.  Just replay, and let the
    //     count say so.  Radio_reason is then reached only when NOTHING is playable, which is the one
    //      state its note actually describes.
    let again = this.Radio_dial_pool(w, radio, 1)
    if (again) {
        radio.sc.replays = (+(radio.sc.replays || 0)) + 1
        radio.bump()
        return again
    }
    // THE LAST RUNG — SILENCE IS NOT AN ANSWER (2026-08-08, the human: "it should kinda be a form of
    //  failure — it's really not ideal that they don't find their friend online — but yeah just clearly
    //   label playing your own music").  The 2026-07-28 ruling stands where it bites: friends FIRST, and
    //    every friend rung above is tried before this one, so a reachable peer is always what you hear.
    //     What changes is the bottom of the ladder.  A dry friend pool used to fall straight through to
    //      Radio_reason and park, so a machine with a full shelf sat silent behind an accurate note —
    //       and a diagnostic Book measuring "did music run" could never go green on a solo tab.  The
    //        no-friend fact is not suppressed by playing: `solo` is exactly the label the human asked
    //         for, and it is what the face and the report read to keep saying so WHILE the music runs.
    // HOLD WHILE WE ARE STILL EXPECTING SOMEBODY (the owner 2026-08-09: *"give up on the other Pier
    //  only if none are online in 5s or so"*).  Falling to your own shelf the instant the friend pool
    //   reads dry is what made a page "stuck on local music only" a second before the friend's chunks
    //    landed.  So if an invite armed an expectation and its five seconds have not run out, say so
    //     and dial nothing — the next beat re-asks, and once the clock expires this falls through to
    //      the local rung exactly as before.
    //  UNARMED IS UNCHANGED, and that is the safety: Supervisor_hoping answers 0 when no expectation
    //   exists (no Supervisor at all, a Book, a machine with no friends and no invite in flight), so
    //    every existing path keeps its behaviour to the byte.
    //  TWO EVENTS ARM IT NOW (2026-08-10): minting an invite, and our own standup on a machine that
    //   already has friends — the owner killed a peer to show that the second case was the common one
    //    and went unwaited-for ("that start-playing-our-own-music situation… I actually want it to
    //     wait").  Both are bounded by the same five seconds and both fall through to the local rung
    //      when the clock runs out, so the worst case this can cost a solo listener is five seconds.
    // THE POCKET (2026-10-17, the owner: *"it should switch to soundpool if no FSA"* + *"SoundPooling should be the go if the
    //  relay is not reachable"*).  On a folderless body the own shelf below is empty by construction, and with the relay
    //   down no friend can reach us at all — so the SoundPool is the music, not a chip the listener has to find.  NO RELAY
    //    also skips the five-second hope: we are not expecting anybody we could hear.
    let pocket = this.Radio_pocket_why(w)
    let sup = this.Supervisor_w ? this.Supervisor_w(this.top_House()) : null
    if (pocket !== 'norelay' && sup && this.Supervisor_hoping(sup, 'swarm.arrival')) {
        // same two events, same distinction as the give-up below: say which one we are waiting on.
        let waitnote = this.Supervisor_because(sup, 'swarm.arrival') === 'invite'
            ? 'waiting for someone to answer your invite'
            : 'looking for your friends'
        if (radio.sc.note !== waitnote) { radio.sc.note = waitnote; radio.bump() }
        return null
    }
    // THE POCKET BEFORE THE OWN SHELF, as a stopgap (owner 2026-11-10: *"we could try playing some soundpooling at first but switch to
    //  the first peer that appears"*): on a live page, a fresh pooled track (friends' music kept here) plays before our own, marked solo
    //   like it so the crossover still leaves it for a friend.  Fresh only — no heal, no replay: an empty or heard-through pocket falls to
    //    the own shelf exactly as before.  Books (no humdinger) never take it.
    if (!pocket && this.top_House().c.humdinger) {
        let srec = this.Radio_dial_pool_local(w, radio)
        if (srec) {
            console.log('📻 next [pocket] ✓ ' + (srec.sc.title || srec.sc.id) + ' (a stopgap until a friend plays)')
            let swhy = this.Radio_alone_why(w)
            radio.sc.solo = swhy.tag
            if (swhy.name) radio.sc.solo_by = swhy.name
            if (!swhy.name) delete radio.sc.solo_by
            radio.bump()
            return srec
        }
    }
    if (pocket) {
        let prec = await this.Radio_pocket_dial(w, radio)
        if (prec) {
            // solo, like the mine rung: involuntary, still wishing for friends — so Radio_crossover cuts to a friend
            //  the moment one is playable.  No relay is its own reason; a folderless body keeps the friend reason.
            let pwhy = pocket === 'norelay' ? { tag: 'norelay', name: '' } : this.Radio_alone_why(w)
            radio.sc.solo = pwhy.tag
            if (pwhy.name) radio.sc.solo_by = pwhy.name
            if (!pwhy.name) delete radio.sc.solo_by
            radio.bump()
            return prec
        }
    }
    let mine = this.Ra_dial_next(w, shelf, { skip_ids: this.Radio_heard(radio) })
    if (!mine) {
        this.Stoker_churn(stoker)
        mine = this.Ra_dial_next(w, shelf, {})
        if (mine) radio.sc.replays = (+(radio.sc.replays || 0)) + 1
    }
    if (mine) {
        // `solo` and NOT sc.note: Radio_open deletes note the instant a track opens (:631), by design —
        //  a standing note beside playing music would be stale within the second.  solo is the durable
        //   half, cleared in Radio_open the moment a friend's track actually opens.
        //  IT CARRIES THE REASON, not a bare 1 — `gathering` (a friend is live, their bytes are still
        //   crossing) reads completely differently to `alone` (no Pier at all), and telling a listener
        //    "nobody online" while their friend is mid-transfer is worse than saying nothing.
        let why = this.Radio_alone_why(w)
        radio.sc.solo = why.tag
        if (why.name) radio.sc.solo_by = why.name
        if (!why.name) delete radio.sc.solo_by
        radio.bump()
        return mine
    }
    this.Radio_reason(w, radio)
    return null

// Radio_watch_shelf — register the empty-share watch.  STANDING, not a milestone, and the choice
//  matters: a share is opened, closed and re-opened, and a folder that empties after being full is
//   exactly the case worth shouting about.  A milestone would latch met the first time one record
//    was ever seen and then never speak again — the posed-heist failure in miniature.
//  DON'T FLASH RED ON A BOOT-EMPTY SHELF (the owner 2026-08-10, watching it happen live on Righto:
//   *"'there is no music in your share' was going off like a problem, then goes green. it should
//    stay unsolved until green, or get given up on properly"*).  Every shelf starts empty and the
//     stoker fills it within seconds — reading that instant as a FAULT is the HUD-flapping failure
//      this whole file exists to avoid, just with a shorter fuse than the invite/friend cases.
//  So: on a fresh empty read, arm the SAME patience primitive `swarm.arrival` uses (15s — Sounditron's
//   own `stoker_wait` budget, not a new number) instead of stamping wrong immediately.  While waiting
//    the watch is REGISTERED but not LOUD (Supervisor_speaking skips `patience:'waiting'`), so it is
//     genuinely quiet, not just visually suppressed.  Only past 15s does it speak — properly given up
//      on, per the ask, rather than a bare boolean flicker.
//  ARMED ONCE PER EMPTY EPISODE: `!watch.c.deadline` is true only right after Supervisor_patience has
//   cleared it (which happens the moment a read comes back ok), so a healthy tab never re-arms and a
//    share that empties again LATER (the folder unmounted, the disk emptied) gets a fresh grace
//     window rather than either re-flashing instantly or — worse — silently staying green forever on
//      a stale clock.  The probe call here is a PURE READ (Radio_probe_shelf mutates nothing); only
//       this registering function, never the probe itself, is allowed to arm.
//  AND IT MUST NOT GIVE UP WHILE THE SCAN IS STILL ADVANCING (2026-08-10, the owner watching a live
//   boot: *"it's just '⋯' and yellow, then goes failed, then goes OK.  how silly.  that leg of
//    progress needs more relaxing or micro-satisfying with the progress we are making"*).  Exactly
//     right, and this file's own doc already contains the rule it was breaking — Supervisor_todo §2:
//      **elapsed time cannot tell SLOW from STUCK, and the distinguisher is monotonic progress.**  A
//       flat 15s window asks "has it been long?" when the question is "has anything advanced?", so a
//        cold walk over a 500-directory share reliably blew the window and then succeeded, which is
//         the HUD-flapping failure the whole roster exists to avoid — with an extra insult, since it
//          announced FAILURE about something that was working the whole time.
//  THE COUNTER: how many directories the wander has actually stood in (Crate's `meander_learn` map,
//   one key per visited path, climbing on every hop whether or not it found audio).  While that
//    climbs we are looking, not stuck, so the patience is RE-ARMED — Supervisor_expect restarts its
//     own clock by design ("re-arming is the point").  When it stops climbing and the shelf is still
//      empty, the 15s runs out and the give-up is honest: we walked and found nothing.
//  A share with no disk access never walks at all, so nothing re-arms and the give-up is immediate-
//   ish, which is also correct — that machine is not slow, it has nowhere to look.
Radio_watch_shelf(w):
    let sup = this.Supervisor_w ? this.Supervisor_w(this.top_House()) : null
    if (!sup) return
    let watch = this.Supervisor_watch(sup, 'radio.shelf', 'there is music in your share — records to play', 'standing', 'Radio_probe_shelf', w, this.Supervisor_stage('share'))
    if (!watch) return
    if (this.Radio_probe_shelf(w, sup)?.verdict !== 'wrong') return
    // ADVANCE IS NEW GROUND, not footsteps — see Radio_shelf_fresh.  Re-treading the same five
    //  folders is a wander working, but it is not a search that can still succeed, and only the
    //   latter earns more patience.
    let walked = this.Radio_shelf_fresh()
    // REMEMBERING IS ADVANCE TOO, and leaving it out is what put a FAILED under a warm boot (the
    //  owner, 2026-08-13: *"also goes FAILED sometimes when 1000 directories remembered"*).  On a warm
    //   page the census restore is a Berth_open over the whole stored map and it is SLOW in proportion
    //    to how much we remember — 1465 directories landed at t+49s on the tab that produced the
    //     report, while this clock started at t+2s with 15s of patience.  Nothing walks during that
    //      read, so `moving` was false the whole way, and the watch gave up ~30s BEFORE the very
    //       memory that answers it arrived.  The bigger the share, the more certainly it failed —
    //        a progress bar that runs out faster the more progress there is to make.
    //  The doctrine was already in this file's header (elapsed cannot tell SLOW from STUCK; the
    //   distinguisher is monotonic progress); the restore was simply not counted as progress.  Two
    //    gates below, and both are advance, not clemency: `remembering` is the read in flight, and
    //     `learned` is the one-shot the moment the memory lands.
    let memo = this.Radio_shelf_memory()
    let fresh = !watch.c.deadline
    let moving = watch.c.walked != null && walked > watch.c.walked
    let remembering = this.Radio_shelf_remembering()
    let learned = watch.c.memo != null && memo > watch.c.memo
    // MEMORY BUYS TIME, IT DOES NOT BUY FOREVER.  A share we have seen music in is not a share with
    //  nowhere to look, so it earns a longer window — but a remembered folder can be revoked, moved
    //   or emptied since, so the clock must still be able to run out and say something true.
    if (fresh || moving || remembering || learned) {
        this.Supervisor_expect(sup, 'radio.shelf', watch.sc.sentence, 'Radio_probe_shelf', w, memo ? 60 : 15, this.Supervisor_stage('share'))
    }
    // THE GIVE-UP SENTENCE, stamped by the registrar (Supervisor_expect's own header: "the arming
    //  caller should also stamp sc.advice").  Shown only at gaveup, so stamping it every pass is
    //   just keeping the registrar's current words fresh.  This is what the Butler says INSTEAD of
    //    a progress claim once the patience is spent — the empty-share fail-noise fix
    //     (Supervisor_todo §0, the owner's granted-empty-folder trial).
    //  IT MUST NOT ACCUSE WHAT WE REMEMBER.  "no music found here — add some" is a FALSE sentence on a
    //   share whose own census says 1465 folders of it, and telling an owner to add music they already
    //    have is worse than saying nothing: it sends them to fix the one thing that is not broken.
    //     With memory the failure is reachability, never absence, so the advice names the door.
    let advice = memo ? 'we remember music here but cannot reach it — the folder may need opening again' : 'no music found here — add some, or open a different folder'
    if (watch.sc.advice !== advice) {
        watch.sc.advice = advice
        watch.bump()
    }
    watch.c.walked = walked
    watch.c.memo = memo

// Radio_shelf_fresh — DISTINCT directories stood in this session (Crate.g's `meander_fresh`).  The
//  patience gate must read this, never `walked`: a wander re-treading five empty folders bumps
//   `walked` forever, so `moving` re-armed forever and the give-up could never fire — an empty share
//    said `still looking — 240 folders walked` until the tab closed (the owner, 2026-08-13).  It is
//     also the honest number for the SENTENCE: "240 folders walked" on a five-folder share is a
//      counter wearing a claim it cannot support.
Radio_shelf_fresh():
    let TOP = this.top_House ? this.top_House() : null
    return TOP ? (+(TOP.c.meander_fresh || 0)) : 0

// Radio_shelf_memory — how many music-bearing directories this share is REMEMBERED to have, from the
//  census restored off disk (Census.svelte stamps the count once, at restore).  This is the owner's
//   *"we can insta-remember where it is aye?"*: the map that steers the wander straight at the music
//    also knows, before a single listing, that the music is there.  It cannot say a RECORD is ready
//     — that still takes a walk and a mint — so it never moves the verdict, only the note.  0 is the
//      honest answer on a first-ever boot and on a page whose census has not landed yet.
Radio_shelf_memory():
    let TOP = this.top_House ? this.top_House() : null
    return TOP ? (+(TOP.c.census_music || 0)) : 0

// Radio_shelf_remembering — is the census restore IN FLIGHT?  The one stretch of a warm boot where the
//  share is making real progress toward the answer while standing perfectly still: Berth_open is
//   reading the stored map off .jamsend and nothing walks until it lands.
//  IT READS 'restoring' AND NOT "not ready", which is the whole care in this verb.  Census.svelte
//   claims the phase only AFTER it has a nav (a null nav returns without claiming, by design), so an
//    UNSET phase is the no-disk-access share — the one case the shelf watch's header insists must give
//     up promptly, because that machine is not slow, it has nowhere to look.  Reading "not ready" as
//      remembering would have handed infinite patience to exactly the share that deserves none.
//  BOUNDED, for the same reason the memory below only buys 60s: a Berth_open that never settles would
//   otherwise re-arm the clock forever and the row would wait politely until the tab closed, which is
//    the flap's mirror image and just as useless to look at.
Radio_shelf_remembering():
    let TOP = this.top_House ? this.top_House() : null
    if (!TOP || TOP.c.census_phase !== 'restoring') return 0
    let at = +(TOP.c.census_phase_at || 0)
    if (!at) return 1
    return (Date.now() - at) < this.Radio_remember_ms() ? 1 : 0

// Radio_remember_ms — how long a census restore is allowed to count as progress.  A dial, not a
//  constant, so a share far bigger than the owner's can be given room without a recompile.
Radio_remember_ms():
    let TOP = this.top_House ? this.top_House() : null
    let v = TOP ? TOP.c.census_remember_ms : null
    return v == null ? 180000 : +v

// Radio_probe_shelf — how many records the listener's OWN shelf holds.  A pure read: `o()[0]`
//  throughout, never Ra_home_self, which is an `oai` chain that would MINT the shelf it was asked
//   about on every Supervisor tick (the "a probe that collects" trap the Supervisor header names).
//  THREE ANSWERS, not two, because "I cannot see a shelf" and "I can see it and it is empty" send a
//   listener to different places — the first is a boot that has not got there yet, the second is a
//    share with no music in it, which is the thing the owner asked to notice.
Radio_probe_shelf(w, sup):
    if (!w) return { verdict: 'unknown', note: 'no radio world' }
    // A LISTENER WITH NO FOLDER HAS NO SHARE TO BE EMPTY (2026-11-25, prod health logs: every stranger's tab reported this one
    //  watch given-up — 'no music found here' — so none was ever 'happy').  Chose '…without a folder', or a browser with no
    //   folder picker (a phone): nothing was asked of this claim, so it is moot, not wrong.
    let topc = this.top_House().c
    if (topc.listen_only || (typeof window !== 'undefined' && typeof window.showDirectoryPicker !== 'function')) return { verdict: 'moot', note: 'listening without a folder' }
    let pub = this.Radio_pub(w) || 'me'
    let home = w.o({ Mine: 1, pub: pub })[0]
    let shelf = home ? home.o({ stock: 1, pub: pub })[0] : null
    if (!shelf) return { verdict: 'unknown', note: 'no shelf yet — still starting up' }
    let recs = this.Ra_recs(shelf)
    // MICRO-SATISFY THE WAIT.  An empty shelf on a cold boot is not one fact, it is two, and a
    //  listener staring at a spinner deserves the difference: "we have walked 37 folders and not
    //   found any yet" is a machine working, "no folders walked" is a machine with nowhere to look.
    //    The SENTENCE stays fixed (it is the stable claim a Book asserts and a face keys on); only
    //     the note moves, and this roster lives on Mundo so no fixture churns on it.
    if (!recs.length) {
        // the DISTINCT count, for the same reason the patience uses it: "240 folders walked" on a
        //  five-folder share is a visit counter wearing a claim about ground covered.
        let walked = this.Radio_shelf_fresh()
        let memo = this.Radio_shelf_memory()
        // A GIVE-UP IS A PROMISE THAT THE ADVICE IS NOW TRUE — and a progress claim beside a FAILED
        //  bracket is the opposite (the owner's granted-empty-folder trial: `[FAILED] there is music
        //   in your share … still looking — 336 folders walked`, a sentence no longer true).  The
        //    patience re-arms while the walk ADVANCES (the registrar's `moving` gate), so an expired
        //     clock here means the looking has genuinely stopped — say what a person should DO, not
        //      what the machine used to be doing.  Same words as the registrar's advice: one message,
        //       two surfaces, no second opinion.
        if (this.Supervisor_given_up && sup && this.Supervisor_given_up(sup, 'radio.shelf')) {
            // ONE MESSAGE, TWO SURFACES — and it must fork the same way the registrar's advice does, or
            //  the give-up contradicts the census sitting right next to it.  See Radio_watch_shelf.
            if (memo) return { verdict: 'wrong', note: 'we remember ' + memo + ' folders of music here but cannot reach them — the folder may need opening again' }
            return { verdict: 'wrong', note: 'no music found here — add some, or open a different folder' }
        }
        // WHAT WE REMEMBER IS PART OF THE MICRO-SATISFACTION, and it is the difference between "this
        //  might be an empty share" and "we know there is music here, we are fetching it".
        if (walked && memo) return { verdict: 'wrong', note: 'fetching — ' + memo + ' folders of music remembered here, ' + walked + ' walked' }
        if (walked) return { verdict: 'wrong', note: 'still looking — ' + walked + ' folders walked' }
        if (memo) return { verdict: 'wrong', note: memo + ' folders of music remembered here — getting to them' }
        return { verdict: 'wrong', note: 'no music in your share — open a folder with some in it' }
    }
    return { verdict: 'ok', note: recs.length + ' records' }

// Radio_dials — register the radio's OVERALL STATES.  Registered from Stoker_ensure alongside the
//  shelf watch, for the same reason: idempotent and re-entered, so they stand from the first dial.
Radio_dials(w):
    let sup = this.Supervisor_w ? this.Supervisor_w(this.top_House()) : null
    if (!sup) return
    this.Supervisor_dial(sup, 'radio.remote', 'remote music', 'Radio_dial_remote', w, this.Supervisor_stage('friend'))
    this.Supervisor_dial(sup, 'radio.solo', 'listening alone', 'Radio_dial_solo', w, this.Supervisor_stage('friend'))
    this.Supervisor_dial(sup, 'radio.fresh', 'fresh music', 'Radio_dial_fresh', w, this.Supervisor_stage('sound'))

// Radio_dial_remote — THE LADDER THE OWNER DESCRIBED, in three rungs that must never be collapsed:
//  *"remote exists, has heard of music, and then has music ready to play"*.  Each rung is a genuinely
//   different situation with a different thing to do about it, and a boolean "have remote music"
//    would answer yes to all three and no to the one that matters.
//   no friend at all           → `no`,   and say so
//   a friend, no records known → `part`, we are still learning what they have
//   records known, none warm   → `part`, the bytes are owed — this is the one that used to read yes
//   playable records           → `yes`,  with the count that would ACTUALLY be drawn
//  Rule 3: the reading shows its parts throughout, never an AND.
Radio_dial_remote(w, sup):
    if (!w) return { state: 'unknown', reading: 'no radio world' }
    let radio = w.o({ Radio: 1 })[0]
    let c = this.Radio_pool_census(w, radio)
    let who = c.names.length ? c.names.join(' + ') : ''
    if (!c.friends) return { state: 'no', reading: 'nobody' }
    if (!c.known) return { state: 'part', reading: who + ' — nothing counted yet' }
    if (!c.playable) return { state: 'part', reading: who + ' — knows of ' + c.known + ' · none ready' }
    return { state: 'yes', reading: c.playable + ' playable of ' + c.known + ' from ' + c.friends + ' (' + who + ')' }

// Radio_dial_solo — are we listening alone?  `radio.sc.solo` is already the real fact, carrying its
//  own reason tag (gathering|offline|alone|gaveup), but it is DELETED the moment a friend's track
//   opens — an absence nobody can watch, snap or assert.  As a dial it becomes all three.
//  Reads the radio's own tag rather than recomputing it: two copies of one judgement is how a face
//   starts lying, and this file already carries that scar.
Radio_dial_solo(w, sup):
    if (!w) return { state: 'unknown', reading: 'no radio world' }
    let radio = w.o({ Radio: 1 })[0]
    if (!radio) return { state: 'unknown', reading: 'no radio' }
    if (radio.sc.Radio !== 'playing') return { state: 'unknown', reading: 'not playing' }
    if (!radio.sc.solo) return { state: 'no', reading: radio.sc.aim_by ? ('with ' + radio.sc.aim_by) : 'with a friend' }
    let why = String(radio.sc.solo)
    let by = radio.sc.solo_by ? (' — ' + radio.sc.solo_by) : ''
    // GATHERING IS NOT ALONE — it is `part`, and rounding it to yes is exactly the thing the dial
    //  region forbids (*"`part` is not a convenience: it is rule 3 made unfakeable, so a face showing
    //   a half-seal cannot round it to yes or no"*).  Seen on the owner's live tab reading
    //    `✓ listening alone — your own music (gathering) — Righto` beside `✓ remote music — 3 playable
    //     from Righto`: two dials flatly contradicting each other, because a friend WAS there and we
    //      were fetching from them.  `alone` and `offline` are genuine solitude and stay yes; `gaveup`
    //       too — we stopped waiting, which is a decision, not a wait.
    if (why === 'gathering') return { state: 'part', reading: 'your own music while we gather' + by }
    return { state: 'yes', reading: 'your own music (' + why + ')' + by }

// Radio_dial_fresh — HAVE WE STARTED GOING ROUND AGAIN (the owner: *"there's a state of running out of
//  fresh music and going around what you've already heard"*).  Rule 5 in the flesh: `replays` is a
//   monotone count and on its own reads as healthy activity, so the reading pairs it with how much is
//    actually left — "0 fresh of 14 · round 3" is a state, "3 replays" is a number that only climbs.
//  Counts the FRIEND pool, because that is where exhaustion is a social fact rather than a shelf size;
//   the own-shelf ladder replays by design and says so in `replays` already.
Radio_dial_fresh(w, sup):
    if (!w) return { state: 'unknown', reading: 'no radio world' }
    let radio = w.o({ Radio: 1 })[0]
    let c = this.Radio_pool_census(w, radio)
    let round = +(radio?.sc?.replays || 0)
    if (!c.playable) return { state: 'unknown', reading: 'nothing playable to be fresh' }
    if (c.fresh) return { state: 'yes', reading: c.fresh + ' fresh of ' + c.playable }
    return { state: 'no', reading: 'round again — 0 fresh of ' + c.playable + (round ? ' · replay ' + round : '') }

// Radio_reason — friend-exclusive and nothing playable: say WHY, plainly, on radio.sc.note
//  (RadioFace renders it as the standing line, and it clears itself the instant a track opens —
//   Radio_open deletes note).  Three honest cases, in order of "closer to hearing music":
//    a peer live but every track a husk ⇒ "gathering from <name>" (the bytes are owed);
//     a peer known but offline ⇒ "friends are offline"; no Pier at all ⇒ "nobody online yet".
// Radio_alone_why — WHY there is no friend music to play, as a tag, so the note and the solo label can
//  never disagree.  Split out 2026-08-08: the last rung stamped a hardcoded "nobody online right now"
//   while this function knew better, so a page GATHERING from a live friend was told nobody was there.
//    The human saw exactly that ("these seem stuck on local music only… oh wait it came right") — the
//     friend's chunks landed a moment later and the next dial picked them up, but for that window the
//      page asserted the opposite of the truth.  Two copies of one judgement is how a face starts lying.
Radio_alone_why(w):
    let M = this.top_House()
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    let liveName = null
    let anyPier = 0
    let me = String(ident?.sc?.prepub || '')
    if (ident && M.Swarm_peering) {
        // THE MEMBERSHIP DOOR (2026-09-07, Social_demarcation §2): `anyPier` decides between the tags
        //  `offline` ("your friends are offline") and `alone` — so a RETIRED pier made this page claim a
        //   relationship the human ended in the Door. That is the flaw the paragraph below names, in its
        //    other half: a stored %Pier is not an expectation if the bond is over. Nascent piers still
        //     count (a half-sealed friend really is someone to wait for) — which is what the door's
        //      default means. Guarded: a world with no Swarm keeps the raw walk unchanged.
        for (const p of (M.Swarm_peers ? M.Swarm_peers(ident) : (M.Swarm_peering(ident)?.o({ Pier: 1 }) ?? []))) {
            if (!p.sc.pub) continue
            if (me && String(p.sc.pub) === me) continue   // skip the self-pier — "gathering from Righto" on Righto is the same self-mirror bug
            anyPier = 1
            // GRANT ≠ PRESENCE, and conflating them is why this used to say "gathering from X" about
            //  somebody who is not running the app: Swarm_pier_live is a GRANT check — "is this a
            //   friend at all", not "is this a friend who is HERE".  The relay knows the difference,
            //    so ask it (Presence.g), and skip a friend it has positively placed elsewhere.
            //  Only a FRESH POSITIVE offline skips: unknown, stale, unasked and every Book keep the
            //   old grant-only behaviour, so this can subtract a wrong sentence and never add one.
            //  Withdrawn once (2026-08-10) for flaking SwarmShare — these readers run against the LIVE
            //   identity even inside a Story, and presence is wall-clock-varying.  Re-applied 2026-08-11
            //    on top of Story_replaying(), the tab-wide gate inside Presence_live.
            if (M.Presence_offline && M.Presence_offline(p.sc.pub)) continue
            if (M.Swarm_pier_live && M.Swarm_pier_live(p, 'Music')) {
                liveName = p.sc.friendly ? String(p.sc.friendly) : String(p.sc.pub).slice(0, 8)
            }
        }
    }
    if (liveName) return { tag: 'gathering', name: liveName }
    // WE INVITED SOMEBODY AND NOBODY CAME — a different fact from "your friends are offline", and the
    //  only one of these tags that names something the listener just DID.  Checked after `gathering`
    //   (someone live always wins) and before the stored-pier cases, because an expired invite
    //    explains the silence better than a contact list does.  This is the narrow repair to this
    //     function's real flaw: `anyPier` treats any stored %Pier as an expectation, when the thing
    //      that actually creates one is an invite.
    // NOT IN A BOOK (2026-10-14, MusuRadioAim step 3 red 5/5): the Supervisor is the RUNNER TAB's own live watch, so a
    //  long-lived runner whose arrival watch once gave up told every Book run since "your friends did not come online".
    //   Same tab-wide gate the Presence read above already rides (Story_replaying) — a live read never leaks into a Book.
    if (this.Supervisor_w && !(typeof this.Story_replaying === 'function' && this.Story_replaying())) {
        let sup = this.Supervisor_w(this.top_House())
        // `because` is the arming event, carried by whoever armed it — an invite ("come here", and
        //  nobody came) or our own standup on a machine with friends ("they're just not up").  Two
        //   very different sentences to a listener, and guessing between them is how the note starts
        //    lying: the owner killed a peer to make exactly this case, and the honest line there is
        //     that the friend is offline, not that an invite went unanswered.
        if (sup && this.Supervisor_given_up(sup, 'swarm.arrival')) return { tag: 'gaveup', name: '', because: this.Supervisor_because(sup, 'swarm.arrival') }
    }
    if (anyPier) return { tag: 'offline', name: '' }
    return { tag: 'alone', name: '' }

Radio_reason(w, radio):
    let why = this.Radio_pocket_why(w) === 'norelay' ? { tag: 'norelay', name: '' } : this.Radio_alone_why(w)
    let note = why.tag === 'norelay'
        ? 'cannot reach the relay — and nothing is in your pocket yet'
        : why.tag === 'gathering'
        ? ('gathering music from ' + why.name + ' — nothing has arrived yet')
        : (why.tag === 'gaveup'
            ? (why.because === 'invite'
                ? 'nobody answered your invite — playing your own music'
                : 'your friends did not come online — playing your own music')
            : (why.tag === 'offline'
                ? 'your friends are offline — nobody online to play right now'
                : 'nobody online yet — connect a friend to hear their music'))
    if (radio.sc.note !== note) {
        radio.sc.note = note
        radio.bump()
    }
    // ELECTRODE (2026-08-06, the human: "can't reload one tab at a time and have radio turn up again",
    //  "radio is buggered on the reloading tab too — nothing has arrived yet").  This note fires when a
    //   peer is LIVE but every record reads as a husk, and until now it could not say which of two very
    //    different things happened: the records rehydrated WITHOUT their bytes (a reload-persistence
    //     bug), or the husk probe is wrong and the bytes are sitting right there (my own 2026-08-06
    //      Ra_chunk_map → Repli_chunk_at swap, which must be ruled out rather than assumed innocent).
    //  `chunks` counts chunk PARTICLES, `byted` counts those whose Repli_chunk_bytes is non-null, and
    //   `probe` is what the husk gate actually returns.  chunks>0 && byted==0 ⇒ bytes lost on reload.
    //    byted>0 && probe==0 ⇒ the probe is lying, and that one is MINE.  Only runs on the nothing-to-
    //     play path, so it costs nothing when music is flowing.  `.c`-only.
    if (typeof this.Radio_trace === 'function') {
        try {
            let homes = 0, recs = 0, chunks = 0, byted = 0, probe = 0, probe0 = 0, lowseq = ''
            for (const home of w.o({ Theirs: 1 })) {
                if (!home.sc.pub) continue
                homes = homes + 1
                for (const rec of this.Ra_recs(this.Ra_home_them(w, String(home.sc.pub)))) {
                    recs = recs + 1
                    let zero = 0, lo = null
                    for (const ch of rec.o({ seq: 1 })) {
                        chunks = chunks + 1
                        if (this.Repli_chunk_bytes(ch) != null) {
                            byted = byted + 1
                            // the NUMERIC reading of the same fact — Ra_chunk_map indexed by `+ch.sc.seq`,
                            //  which is what the husk gate used before the 2026-08-06 swap.
                            if (+ch.sc.seq === 0) zero = 1
                            if (lo === null || +ch.sc.seq < lo) lo = +ch.sc.seq
                        }
                    }
                    if (zero) probe0 = probe0 + 1
                    if (lo !== null && lowseq.length < 40) lowseq = lowseq + (lowseq ? ',' : '') + String(lo)
                    if (this.Repli_chunk_at(rec, 0) != null) probe = probe + 1
                }
            }
            // probe vs probe0 (2026-08-06): the two readings of "does this record hold its opening page".
            //  `probe` is the LITERAL query the gate now uses (rec.o({seq:'0'})); `probe0` is the NUMERIC
            //   coercion the old Ra_chunk_map used (+ch.sc.seq === 0).  They are only equal if every seq
            //    really does ride as the exact string '0'.  probe0 > probe ⇒ the swap is the bug and the
            //     bytes are sitting right there.  probe == probe0 < recs ⇒ the records genuinely lack
            //      their opening page and the fault is upstream, in what the offer/restock actually fills.
            //  `lowseq` is the lowest held seq per record (first few) — it names WHICH page arrived first,
            //   which is the difference between "nothing came" and "the wrong end came".
            // `why` here is the Radio_alone_why VERDICT computed at the top of Radio_reason — the old
            //  `liveName`/`anyPier` locals it once read live ONLY in Radio_alone_why's own scope and were
            //   a ReferenceError here (thrown every starved tick, caught + swallowed → a dead diagnostic
            //    that also spammed the console).  Read the verdict's tag instead, which says the same thing.
            this.Radio_trace(radio, { ev: 'starved', why: why.tag === 'gathering' ? 'gathering' : (why.tag === 'offline' ? 'offline' : 'nobody'),
                homes: homes, recs: recs, chunks: chunks, byted: byted, probe: probe, probe0: probe0, lowseq: lowseq })
        } catch (er) {}
    }

// Radio_source_toggle — the RadioFace source switch: flip between the friends' collections
//  (the default) and your OWN records.  Wipes the lineup (it's full of the old source's cards)
//   and the note so the next dial fills fresh from the chosen side; the current track finishes.
// AND IT CLEARS `solo` (2026-08-10), because THIS is the one seam where that flag's meaning changes
//  underneath it.  `sc.solo` says one precise thing everywhere it is read — *on my own shelf
//   INVOLUNTARILY, wishing for friends*: minted only on the mine rung (:996, which `own` makes
//    unreachable) and retired only in Radio_open when a friend's track opens (:695).  Flipping to
//     "my records" makes own-shelf a CHOICE, and nothing was telling the flag.  So a listener who
//      booted alone and then flipped sat in `own=1 && solo` for the rest of the sitting, and two
//       readers believed it:
//   • `Radio_crossover` (:1637) gates on `sc.solo` and NOT on `sc.own` — deliberately, since with
//      this line present `own=1 ⇒ solo absent` holds STRUCTURALLY.  Without it, a friend's first
//       chunk burned the once-a-sitting `crossed` latch into a `Radio_skip` that the dial answered
//        from the `own` branch (:917) — your own record, latch spent, the listener's explicit source
//         choice overridden for nothing.  Fixing it HERE rather than adding an `sc.own` gate there is
//          the point: one fact, one place.  A second copy is free to drift, and it would have left
//           the second reader lying anyway —
//   • `Radio_dial_solo` (:1141), which was reporting *"listening alone"* over a deliberate own-mode
//      to the roster and the face.
//  Cleared on BOTH directions, and own→friends is not a special case: the next dial re-mints solo
//   honestly (with its `why` tag) if we really are still alone, which is the only reading that can
//    be trusted anyway — an inherited one is a memory of a different question.
Radio_source_toggle(radio):
    let w = radio.c.w
    if (radio.sc.own) {
        delete radio.sc.own
    } else {
        radio.sc.own = 1
    }
    // the standing order and its primes flip with the source: they name a record from the OTHER
    //  side of the exclusivity rule, so keeping them would spend the next seam on a stale pick.
    this.Radio_queue_clear(radio)
    radio.c.ready = null
    radio.c.ready_fin = null
    delete radio.sc.note
    delete radio.sc.solo
    delete radio.sc.solo_by
    radio.bump()

// Radio_song_key / Radio_song_held — "do I already hold this SONG", across id-spaces.  An id is per-holder
//  (a haul re-files the bytes under the listener's own path ⇒ a new id), so the self-held gate needs a
//   content key too.  title + artist, lowercased with whitespace folded; LENGTH disambiguates when both
//    sides carry `seconds` (±3s — a live take or a remix under the same name is a different song).  A
//     record with no title yields no key and is never matched this way (only by id).
Radio_song_key(rec):
    let t = String(rec && rec.sc ? (rec.sc.title || '') : '').toLowerCase().replace(/\s+/g, ' ').trim()
    if (!t) return ''
    let a = String(rec.sc.artist || '').toLowerCase().replace(/\s+/g, ' ').trim()
    return t + '|' + a
Radio_song_held(songs, rec):
    let sk = this.Radio_song_key(rec)
    if (!sk || !songs[sk]) return 0
    let secs = +(rec.sc.seconds || 0)
    for (const m of songs[sk]) {
        if (!secs || !m) return 1
        if (Math.abs(m - secs) <= 3) return 1
    }
    return 0

// Radio_queue_clear — drop what is QUEUED (Lineup cards + the Streams standing order), not what plays.
//  Any change of source makes the queue a lie: it was drawn under the old choice.  Found live
//   2026-09-28 (owner: "eed setting its source to Incog doesn't restrict to that source") — switching
//    from one friend to another left up to 20 lineup cards from everybody standing, and the dial eats
//     the lineup head first, so the pick showed for a track or twenty before it did anything.
Radio_queue_clear(radio):
    let w = radio.c.w
    let lu = w ? w.o({ Mag: 'Lineup' })[0] : null
    if (lu) {
        for (const c of lu.o({ Card: 1 })) lu.drop(c)
        lu.c.fill_i = 0
        lu.sc.up_next = '0'
        lu.bump()
    }
    let stg = w ? w.o({ Mag: 'Streams' })[0] : null
    if (stg) {
        for (const c of stg.o({ Card: 1 })) stg.drop(c)
        stg.bump()
    }

//#region lineup — the STANDING PROGRAMME: a rolling %Mag the radio plays through
//  The radio stops dialling blind one track at a time: %Mag:'Lineup' holds %Card referring
//   rows — up to 20 tracks past the listened-to cursor — and the pump consumes its head.
//    EVERY crate contributes round-robin: my stock and each granted friend's mirror (a Pier
//     means their music plays here automatically).  A granted friend who is HERE with
//      nothing playable to give is an %error on the lineup (the human: "noticeable = an
//       error") — self-clearing the moment a track of theirs lands.

Radio_lineup_ensure(w):
    let lu = w.o({ Mag: 'Lineup' })[0]
    if (!lu) {
        lu = w.i({ Mag: 'Lineup', face: 'Lineup', crew: 'Radio' })
        lu.c.up = w
    }
    lu.c.w = w
    return lu

// Radio_queue_dir — PLAY THIS ALBUM, in its own order (2026-09-09, the owner: *"we need to get this all
//  built up like a CRUD thing. work heaps on Hauls"*).  HaulFace could show you what landed and, as of
//   today, delete it — and there was no way to simply HEAR it, which is the one thing a list of your own
//    music is for.  `Radio_lineup_fill` deals at RANDOM across contributors, correctly, for the dial; an
//     album is the opposite request and wants its own verb rather than a mode flag inside that one.
//  IN PATH ORDER, NOT RANDOM: a folder's track order is the order its files sort in, and an album played
//   shuffled is not the thing that was asked for.  Front of the lineup, so it plays NEXT rather than in
//    twenty minutes — the press means "this, now".
//  `Radio_playable` gates each record exactly as the fill does (a husk with no bytes is not a track yet),
//   so a half-landed album queues the part that actually arrived instead of stalling the dial on a hole.
//  Returns how many cards went in — 0 is a real answer (nothing under that dir is playable yet) and the
//   caller is expected to say so rather than look like a dead button.
Radio_queue_dir(w, dir):
    if (!w || !dir) { return 0 }
    let M = this.top_House ? this.top_House() : null
    let rw = (M && M.c.radio_w) || w
    let me = this.Radio_pub(rw) || 'me'
    let key = String(dir)
    let mine = []
    for (const rec of this.Ra_recs(this.Ra_home_self(rw, me))) {
        let p = String(rec.sc.path || '')
        if (!p || (p !== key && p.indexOf(key + '/') !== 0)) { continue }
        if (!this.Radio_playable(rec)) { continue }
        mine.push(rec)
    }
    if (!mine.length) { return 0 }
    mine.sort((a, b) => String(a.sc.path || '') < String(b.sc.path || '') ? -1 : 1)
    let lu = this.Radio_lineup_ensure(rw)
    // AT THE FRONT.  `i()` appends, so the existing queue is re-seated behind the album rather than the
    //  album being buried under twenty random cards the dial happened to have lined up already.
    let standing = lu.o({ Card: 1 })
    for (const c of standing) { lu.drop(c) }
    let n = 0
    for (const rec of mine) {
        let card = lu.i({ Card: 1, id: String(rec.sc.id) })
        card.c.up = lu
        card.c.rec = rec
        if (rec.sc.title) { card.sc.title = this.Radio_clean(String(rec.sc.title)) }
        let artist = this.Radio_clean(String(rec.sc.artist || ''))
        if (artist) { card.sc.artist = artist }
        n = n + 1
    }
    for (const c of standing) {
        let card = lu.i({ Card: 1, id: String(c.sc.id) })
        card.c.up = lu
        card.c.rec = c.c.rec
        if (c.sc.title) { card.sc.title = String(c.sc.title) }
        if (c.sc.artist) { card.sc.artist = String(c.sc.artist) }
        if (c.sc.by) { card.sc.by = String(c.sc.by) }
    }
    lu.sc.up_next = String(lu.o({ Card: 1 }).length)
    lu.bump()
    console.log('📻⇉ album queued — ' + key + ' — ' + n + ' track' + (n === 1 ? '' : 's') + ' next')
    return n

// fill to 20 ahead: round-robin the contributor pools (mine + each friend crate with a
//  playable record), skipping lined and heard ids.  Cheap when already full.
Radio_lineup_fill(w, radio):
    let lu = this.Radio_lineup_ensure(w)
    let AHEAD = 20
    // SPEND THE STALE MARK (2026-08-08 — Radio_nudge sets it when stock lands while the radio plays).
    //  Trim the TAIL back to KEEP so the very next fill round-robins the newcomer in within a track
    //   or two, instead of at position 20.  The HEAD is never touched: what is playing and what is
    //    next stay exactly as they were, so nothing the listener is hearing is disturbed.  Dropped
    //     cards cost nothing — their records were never marked heard, so they fall back into the
    //      pools and get re-drawn.  Iterated off a fresh o() snapshot, so the drops cannot corrupt it.
    //  THROTTLED TO ONE RE-BALANCE PER TRACK, and this is the load-bearing half of the fix.  The
    //   mark is set PER LANDED CHUNK, and Stoker_look nudges and then fills in the SAME pass — so
    //    honouring every mark would run the expensive pool walk (Repli_chunk_at over every friend
    //     record) on every look for the whole of a transfer, which is exactly the burn the
    //      2026-08-06 note above exists to prevent.  Radio_dial hands out one token per card it
    //       consumes; a re-balance spends it.  So the cost is bounded at one extra fill per track
    //        played — and "within a track or two" was all the fix ever promised.
    let KEEP = 3
    if (lu.c.restale && lu.c.rebal_ok) {
        lu.c.restale = 0
        lu.c.rebal_ok = 0
        let cards = lu.o({ Card: 1 })
        let ci = KEEP
        while (ci < cards.length) {
            lu.drop(cards[ci])
            ci = ci + 1
        }
        lu.sc.up_next = String(lu.o({ Card: 1 }).length)
        lu.bump()
    }
    if (lu.o({ Card: 1 }).length >= AHEAD) return lu
    let lined = {}
    for (const c2 of lu.o({ Card: 1 })) lined[c2.sc.id] = 1
    let pub = this.Radio_pub(w) || 'me'
    // ONE walk of the heard Mag for the whole fill (it used to be a .c bag, free to probe inline).
    let heard = this.Radio_heard(radio)
    let pools = []
    // SOURCE-EXCLUSIVE (the human 2026-07-28): the lineup draws from ONE side — the friends'
    //  collections by default, or your OWN only once you've flipped radio.sc.own.  It never
    //   round-robins the two together: that co-equal mix (own always full via the stoker, friend
    //    mirrors wire-dependent) is exactly why both tabs played mostly their own records.
    if (radio && radio.sc.own) {
        let mine = []
        for (const rec of this.Ra_recs(this.Ra_home_self(w, pub))) {
            if (lined[rec.sc.id]) continue
            if (heard[rec.sc.id]) continue
            mine.push(rec)
        }
        if (mine.length) pools.push({ key: 'mine', recs: mine })
    } else {
        // SELF-HELD IS NEVER A FRIEND CANDIDATE (2026-09-23, owner: "this one mechanism works... for
        //  Radio as well as SP right?") — the exclusivity law two lines up already says own vs friend
        //   never mix; a friend's mirror handing back content you already hold natively (Grav re-
        //    serving Lump's own uploads, the live case that started this) violates that law's SPIRIT
        //     even though it passed the `heard` gate (content you own but never explicitly played
        //      would sail through `heard` and get treated as "new").  `mineIds` is the SAME `held_raw`
        //       idea `Pool_facts` already computes (`Ghost/M/Pool.g:66`) — one shared notion of "do I
        //        already have these exact bytes", read here on the RADIO side and, via `f.held_raw`
        //         feeding `Pool_goal`'s skip below, on the SP side too: one mechanism, both doors.
        let mineIds = {}
        // …AND BY THE SONG, NOT ONLY THE ID (2026-09-28, owner on Incog: "switching source to Grav, a bunch of
        //  Incog-only tracks come out still").  They were Grav's copies of the albums Incog had just HAULED from
        //   Grav: a haul lands as the listener's own Record under a NEW id (its own path), so the id match
        //    missed every one and the radio played your fresh download back to you from its source.
        //     Radio_song_key matches title + artist (+ length when both sides know it) — see its header.
        let mineSongs = {}
        for (const rec of this.Ra_recs(this.Ra_home_self(w, pub))) {
            mineIds[rec.sc.id] = 1
            let sk = this.Radio_song_key(rec)
            if (sk) { if (!mineSongs[sk]) { mineSongs[sk] = [] } mineSongs[sk].push(+(rec.sc.seconds || 0)) }
        }
        // STATS PER HOLDER (2026-09-23, owner: "a coherent C** somewhere about such situations, so
        //  you can diagnose it via runner_ask") — Radio_lineup_errors used to see only the WINNERS
        //   (pools), so every starve reason collapsed into one alarming "no music coming across",
        //    whether the wire was truly silent, still landing chunks, or — the live case that started
        //     this — every candidate was already durably heard or, more precisely, self-held (a
        //      content-exhaustion VALVE, not a fault). Counting where each candidate actually fell
        //       out turns that guess into a fact, stamped on the error row itself (Radio_lineup_errors
        //        below), legible in a snap.
        let stats = {}
        for (const home of w.o({ Theirs: 1 })) {
            let hp = String(home.sc.pub || '')
            if (!hp) continue
            let frecs = []
            let st = { total: 0, lined: 0, mine: 0, heard: 0, notplay: 0 }
            for (const rec of this.Ra_recs(this.Ra_home_them(w, hp))) {
                st.total = st.total + 1
                if (lined[rec.sc.id]) { st.lined = st.lined + 1; continue }
                if (mineIds[rec.sc.id] || this.Radio_song_held(mineSongs, rec)) { st.mine = st.mine + 1; continue }
                if (heard[rec.sc.id]) { st.heard = st.heard + 1; continue }
                // husk gate by PRESENCE, not by materialising the record (the Radio_deal idiom, below).
                // WHY (2026-08-06, the human "downloader is still CPU burning ... goes away when Heist
                //  finishes"): this ran Ra_chunk_map — which COPIES every held chunk into a fresh
                //   Uint8Array — over every record of every friend crate, just to test chunk 0.  And it
                //    runs PER LANDED CHUNK: Repli_attach_page fires repli_on_land → Radio_nudge →
                //     Radio_pump_tick → Radio_dial while the radio is 'digging', which is exactly the
                //      state a listener sits in during a heist.  Tens of MB memcpy'd per chunk × ~250
                //       chunks: the burn that starts with the heist and ends with it.
                if (!this.Radio_playable(rec)) { st.notplay = st.notplay + 1; continue }
                frecs.push(rec)
            }
            stats[hp] = st
            if (frecs.length) pools.push({ key: hp, recs: frecs })
        }
        this.Radio_lineup_errors(w, lu, pools, stats)
        // THE AIM NARROWS THE PROGRAMME TOO (2026-09-28).  Radio_dial_pool always honoured the aim, but the
        //  lineup — which the dial consumes FIRST — round-robined every friend regardless, so a picked
        //   source barely showed.  Same stance as Radio_dial_pool: the aimed holder alone while it has
        //    anything to give, everybody (the old draw) once it is dry, so a friend going quiet still hands
        //     the radio on rather than stranding it.  Errors above are counted before this, so a dry
        //      non-aimed friend still gets its honest row.
        let aimk = radio ? String(radio.sc.aim || '') : ''
        if (aimk) {
            let only = pools.filter((p) => p.key === aimk)
            // a PINNED source stays alone even when dry — the radio waits for it rather than leaking another holder
            if (only.length || radio.c.pinned) { pools = only }
        }
        // FALL BACK TO SP WHEN NO FRIEND YIELDS ANYTHING (2026-09-23, owner ruling on Option 2:
        //  "yeah fall back to SP I guess"). Every friend still gets their own precise %error row
        //   above (why they're dry) — this is the SEPARATE, Lineup-wide fact that the QUEUE ITSELF
        //    is about to run dry and the pool shelf (SoundPooling's own sediment of past listening,
        //     Pool_stock — PROBE only, never vivifies a home mid-poll) is standing in so the radio
        //      doesn't just stop. `exhausted` rides the Lineup particle itself — a snap-legible fact,
        //       and the UI's cue for its "puff" (LineupFace) — cleared the moment real friend content
        //        is flowing again.
        if (pools.length) {
            delete lu.sc.exhausted
        } else {
            let pshelf = this.Pool_stock ? this.Pool_stock(w, pub) : null
            let precs = []
            if (pshelf) {
                for (const rec of this.Ra_recs(pshelf)) {
                    if (lined[rec.sc.id]) continue
                    if (mineIds[rec.sc.id] || this.Radio_song_held(mineSongs, rec)) continue
                    if (heard[rec.sc.id]) continue
                    if (!this.Radio_playable(rec)) continue
                    precs.push(rec)
                }
            }
            if (precs.length) {
                pools.push({ key: 'pool', recs: precs })
                if (!lu.sc.exhausted) { lu.sc.exhausted = 1; lu.bump() }
            } else {
                delete lu.sc.exhausted
            }
        }
    }
    if (!pools.length) return lu
    let pi = lu.c.fill_i || 0
    let guard = 0
    while (lu.o({ Card: 1 }).length < AHEAD && guard < 80) {
        guard = guard + 1
        let pool = pools[pi % pools.length]
        pi = pi + 1
        if (!pool.recs.length) {
            let alive = 0
            for (const p2 of pools) {
                if (p2.recs.length) alive = alive + 1
            }
            if (!alive) break
            continue
        }
        let k = this.Ra_rand(w, pool.recs.length)
        let rec = pool.recs.splice(k, 1)[0]
        let card = lu.i({ Card: 1, id: String(rec.sc.id) })
        card.c.up = lu
        card.c.rec = rec
        if (rec.sc.title) card.sc.title = this.Radio_clean(String(rec.sc.title))
        let artist = this.Radio_clean(String(rec.sc.artist || ''))
        if (artist) card.sc.artist = artist
        if (pool.key !== 'mine') card.sc.by = pool.key
    }
    lu.c.fill_i = pi
    lu.sc.up_next = String(lu.o({ Card: 1 }).length)
    lu.bump()
    return lu

// the starve watch: a granted friend who has PULSED lately but contributed NO playable
//  record.  A real %error row, one per friend, dropped the moment their pool stands — but
//   NOT every starve is the same fact.  Four real causes, and they call for different words:
//    'no_records' — nothing has mirrored at all (the wire really does owe us their catalog);
//    'downloading' — records exist but none has its first chunks in yet (a transient state,
//     resolves on its own as Heist lands bytes); 'own_content' — every candidate traces back to
//      content the LISTENER already holds natively (mineIds, above) — the live case that started
//       this: a friend circulating your own library back at you; 'all_heard' — the rest, already
//        durably heard (Radio_heard, 30-day).  The last two are a CONTENT-EXHAUSTION VALVE, not a
//         fault: this friend genuinely has nothing NEW right now.  `why` rides the row itself
//          (a snap-legible fact for runner_ask/minisnap to read directly, never re-derived by
//           diffing pools against the heard Mag by hand) and `say` stays the human sentence,
//            worded so the valve cases read as a calm limit, not an alarm (owner, 2026-09-23:
//             "if nothing is available it gives up as a limiting valve, but the UI says so").
Radio_lineup_errors(w, lu, pools, stats):
    let M = this.top_House()
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    if (!ident || !M.Swarm_peering) return
    let me = String(ident.sc.prepub || '')
    // GRANTED FOR MUSIC (the four questions, Swarm.g:5540): "the wire owes us their music" is only true
    //  of a peer who granted it, so the door asks that question once instead of a raw walk plus a
    //   hand-rolled Swarm_pier_live beneath it.  Guarded: a world with no Swarm keeps the raw walk.
    for (const p of (M.Swarm_peers
            ? M.Swarm_peers(ident, { live: 'Music' })
            : (M.Swarm_peering(ident)?.o({ Pier: 1 }) ?? []).filter(q => M.Swarm_pier_live(q, 'Music')))) {
        if (!p.sc.pub) continue
        if (me && String(p.sc.pub) === me) continue   // never blame MYSELF for "no music coming across" (the self-pier)
        let hp = String(p.sc.pub)
        let has = 0
        for (const pl of pools) {
            if (pl.key === hp) has = 1
        }
        let here = p.c.heard_at && (Date.now() - p.c.heard_at) < 30000
        let err = lu.o({ error: 1, of: hp })[0]
        if (!has && here) {
            let name = p.sc.friendly ? String(p.sc.friendly) : hp.slice(0, 8)
            let st = (stats && stats[hp]) || { total: 0, lined: 0, mine: 0, heard: 0, notplay: 0 }
            let why = 'no_records'
            let say = 'no music coming across from ' + name
            if (st.total > 0) {
                if (st.notplay > 0) {
                    why = 'downloading'
                    say = name + "'s music is still arriving"
                } else if (st.mine > 0) {
                    why = 'own_content'
                    say = "everything " + name + " has right now is already yours"
                } else if (st.heard > 0) {
                    why = 'all_heard'
                    say = "you've already heard everything " + name + ' has right now'
                }
            }
            if (!err || String(err.sc.why || '') !== why) {
                if (err) { lu.drop(err) }
                lu.i({ error: 1, of: hp, why: why, say: this.Radio_clean(say) })
                lu.bump()
            }
            continue
        }
        if (err) {
            lu.drop(err)
            lu.bump()
        }
    }
//#endregion

// Radio_playable — IS THERE ENOUGH OF THIS RECORD TO START? (2026-08-08, the owner: "perhaps we say
//  having the first 8s of a Record is enough before we start playing it".)  The old test was chunk 0
//   ALONE — two seconds — so a record became eligible the instant its first packet landed and the
//    playhead then raced the wire from a standing start.  That is the gappiness at its source: we
//     began almost empty and hoped.  Eight seconds banked is a real cushion for the same wire.
//  ONE PAGE (4s), NOT THE 8s FIRST WRITTEN — and the reason is a contract, not a preference.  The
//   §5 warm start (`Ra_mag_warm`, Ra.g:985) wants exactly "2 records × 2 chunks" and says outright
//    that is "enough for playback to begin the moment they land".  An 8s gate silently overrides
//     that: a warm-started record would hold 4s, fail this test, and sit ineligible until
//      `Ra_restock_beat` deepened it — turning the warm start's instant-on into a wait.  Two
//       subsystems disagreeing about "enough to begin" is worse than either number.
//  So this gate is now the warm page: DOUBLE the old two-second bar, and exactly what the puller
//   already promises to deliver.  Going to a true 8s means raising `Ra_mag_warm`'s depth in the same
//    change — a coordinated edit across Ra.g and here, not a number tweaked on one side.
//  SECONDS, NOT CHUNKS: seg_secs is per-record, so compute the count rather than hard-coding it.
//   Clamped to `total` — a preview shorter than the gate must not become permanently unplayable,
//    which would silently empty the pool on a collection of short tracks.
//  END-USER PAGES ONLY.  This moves WHEN a track becomes eligible, and every downstream timing a
//   Book records moves with it — exactly why Radio_prime is humdinger-gated, learned there when it
//    turned MusuHeist red the first time it ran ungated.  A Book keeps the one-chunk gate.
//  PRESENCE ONLY, never materialisation: Repli_chunk_at is the cheap probe (the 2026-08-06 burn was
//   Ra_chunk_map COPYING every held chunk; a handful of presence probes is not that).
Radio_playable(rec):
    if (this.Repli_chunk_at(rec, 0) == null) return 0
    if (!this.top_House().c.humdinger) return 1
    let seg_s = +(rec.sc.seg_secs || 2)
    let total = +(rec.sc.total || 0)
    let need = Math.ceil(4 / (seg_s > 0 ? seg_s : 2))
    if (total > 0 && need > total) need = total
    let k = 1
    while (k < need) {
        if (this.Repli_chunk_at(rec, k) == null) return 0
        k = k + 1
    }
    return 1

// Radio_dial_pool — an unheard friend-crate record whose preview has begun to land (map[0]
//  present — a husk plays silence, so presence IS playability).  Random across every crate.
// `all` (2026-08-06): ignore heard-this-sitting — the EXHAUSTION pass.  Without it the caller cannot
//  tell "no friend music has landed" from "I have played all of it", and those want opposite answers
//   (an honest note vs. a replay).  Same walk, one gate dropped, so the two readings can never drift.
// AIM — WHO WE ARE LISTENING WITH (the owner 2026-08-10: *"it plays radio with the first Pier to
//  connect anyway. but then subsequent Piers that connect, we don't aim the Radio at"*).
//  Until now this was one flat bag: every friend's records in a single uniform draw, so a second
//   friend arriving silently diluted the first mid-session — you were listening WITH somebody and
//    then, with no event and no notice, you were listening with a crowd.  That is a defensible
//     shuffle and an indefensible social act.
//  The aim LOCKS on the first friend we actually play, not on the first %Pier that exists: playing
//   somebody's record is the moment a session with them starts, and a sealed contact from weeks ago
//    is not.  It RE-AIMS only when the aimed friend yields nothing this dial — so a friend going
//     offline hands the radio on rather than stranding it, and nobody has to remember to clear it.
//  Falling back is never a downgrade: the fallback pool is exactly the old behaviour, so this can
//   only ever narrow a choice that had already been made arbitrarily.
// `peek` (2026-08-21): the same draw WITHOUT the aim lock — Radio_peek_next reads the pool a track
//  early, and "aim" means *who we are listening with*, which is decided when the pick is actually
//   consumed (the dial's Streams rung calls Radio_aim_at there), not when it is foreseen.
Radio_dial_pool(w, radio, all, peek):
    // `all` = the EXHAUSTION pass: ignore what has been heard entirely (2026-08-06).
    let heard = all ? {} : this.Radio_heard(radio)
    let cands = []
    let aimed = []
    let aim = String(radio.sc.aim || '')
    for (const home of w.o({ Theirs: 1 })) {
        if (!home.sc.pub) continue
        let pub = String(home.sc.pub)
        let shelf = this.Ra_home_them(w, pub)
        for (const rec of this.Ra_recs(shelf)) {
            if (heard[rec.sc.id]) continue
            // presence, not materialisation — the same per-landed-chunk burn as Radio_lineup_fill above.
            if (!this.Radio_playable(rec)) continue
            cands.push(rec)
            if (aim && pub === aim) aimed.push(rec)
            if (!rec.c.from_pub) rec.c.from_pub = pub
        }
    }
    let pool = aimed.length ? aimed : (aim && radio.c.pinned ? [] : cands)
    if (!pool.length) return null
    let pick = pool[this.Ra_rand(w, pool.length)]
    // THE REPLAY GOES ROUND, IT DOESN'T DICE (owner 2026-11-10, skipping: *"hitting the same tracks a lot"* — Variation XXI three
    //  times in five seconds).  Once everything warm is heard, a random pick among a handful repeats at once; on a live page take
    //   the one heard LONGEST ago (Radio_heard_recent's stamps — Radio_heard_note re-stamps each play), so a replay cycles the set.
    if (all && this.top_House().c.humdinger && typeof this.Radio_heard_recent === 'function') {
        let at = this.Radio_heard_recent()
        let oldest = null
        for (const rec of pool) {
            if (!oldest || +(at[String(rec.sc.id)] || 0) < +(at[String(oldest.sc.id)] || 0)) oldest = rec
        }
        if (oldest) pick = oldest
    }
    if (!peek) this.Radio_aim_at(w, radio, pick)
    return pick

// Radio_aim_at — lock (or re-lock) the aim onto whoever this pick belongs to.  Only ever called with
//  a record we are about to play, which is what keeps "aim" meaning *who we are listening with*
//   rather than *who exists*.  `from_pub` rides `.c` — it is a runtime backlink to the shelf we found
//    the record on, and a pub in the record's own sc would be a second particle impersonating the
//     holding.
Radio_aim_at(w, radio, rec):
    let pub = String(rec?.c?.from_pub || '')
    if (!pub || radio.sc.aim === pub) return
    if (radio.c.pinned && radio.sc.aim) return
    radio.sc.aim = pub
    let name = this.Radio_friendly ? this.Radio_friendly(w, pub) : ''
    if (name) radio.sc.aim_by = name
    if (!name) delete radio.sc.aim_by
    radio.bump()

// Radio_pool_census — ONE honest count of the friend pool, for the dial and for anyone else who asks.
//  This exists because the alternative — counting friend %Cards — is the trap: it says yes while the
//   radio has nothing to play.  Two things make a known record unplayable, and both are load-bearing:
//    a record is only reachable if chunk 0 is in the warm window (else the shuffle cannot see it at
//     all), which is what Radio_playable actually tests; and `radio.c.heard` is keyed by BARE id, so
//      your own listening drains the friend pool and two tabs on one box share ids.
//  So this counts three different things and never conflates them — the owner's own ladder:
//   `friends` (a remote exists) · `known` (it has heard of music) · `playable` (music ready to play).
//    Plus `fresh`, which is `playable` minus what this sitting has already heard, because "running out
//     of fresh music and going around what you've already heard" is a state worth naming.
//  A PURE READ: `o()[0]`-style throughout, no minting, nothing written.
Radio_pool_census(w, radio):
    let heard = this.Radio_heard(radio)
    let friends = 0
    let known = 0
    let playable = 0
    let fresh = 0
    let names = []
    let by = {}
    for (const home of w.o({ Theirs: 1 })) {
        if (!home.sc.pub) continue
        let pub = String(home.sc.pub)
        friends = friends + 1
        let shelf = home.o({ stock: 1, pub: pub })[0]
        let recs = shelf ? this.Ra_recs(shelf) : []
        known = known + recs.length
        for (const rec of recs) {
            if (!this.Radio_playable(rec)) continue
            playable = playable + 1
            by[pub] = (by[pub] || 0) + 1
            if (!heard[rec.sc.id]) fresh = fresh + 1
        }
        let nm = this.Radio_friendly ? this.Radio_friendly(w, pub) : ''
        names.push(nm || pub.slice(0, 8))
    }
    return { friends: friends, known: known, playable: playable, fresh: fresh, names: names, by: by }

// Radio_nudge — the stoker's landing announcement: stock JUST stood, and a digging radio must
//  not wait out its 800ms dig poll (Radio_pump_tick's own tail call; this said "3s" until
//   2026-08-08 — measured off the Radio_pump_soon callsites, not off the prose) — pump NOW.  The
//    fresh era cancels the pending timer chain (two chains on one era would double-pump forever).
//  The PUMP is still gated hard on 'digging': a playing radio is never restarted and a paused|off
//   one is never woken.  What changed on 2026-08-08 is that 'playing' is no longer a plain no-op —
//    it re-opens the LINEUP instead, which touches no timer and cuts no track.
Radio_nudge(w):
    // a new user's first patient moments: radio_w isn't minted yet, so the peerless-zero settle edge
    //  (SwarmStandup) nudges with an undefined world — w.o() then threw (caught, but noisy in every fresh
    //   boot, owner 2026-08-31).  A nudge at nothing is simply a no-op.
    if (!w) return
    // news for a page whose arrival is a compartment (RadioPage.g RadioPage_news — coalesced, O(1) here)
    if (this.RadioPage_news) this.RadioPage_news(w)
    let radio = w.o({ Radio: 1 })[0]
    if (!radio) return
    // A PLAYING RADIO IS NOT DEAF (2026-08-08, the human: a friend who comes online mid-track stays
    //  inaudible).  The pump must NOT be restarted — that would cut the track, and the hard 'digging'
    //   gate above is right about that.  But the LINEUP must be reconsidered, and it never was:
    //    Radio_lineup_fill returns instantly once the programme is 20 deep, and cards are APPENDED,
    //     so a newcomer could not enter the programme at all until the listener had consumed 20
    //      tracks.  Mark it stale instead; the next fill (every stoker look, every dial) spends the
    //       mark.  O(1) here ON PURPOSE — this runs PER LANDED CHUNK, and the burn fixed on
    //        2026-08-06 was exactly an expensive per-chunk walk reached from this same path.
    //  o() not Radio_lineup_ensure: a nudge must never MINT a lineup, only notice one.
    if (radio.sc.Radio === 'playing') {
        let lu = w.o({ Mag: 'Lineup' })[0]
        if (lu) lu.c.restale = 1
        this.Radio_crossover(w, radio)
        return
    }
    if (radio.sc.Radio !== 'digging') { this.Radio_autopress(w, radio); return }
    let era = (radio.c.era || 0) + 1
    radio.c.era = era
    this.Radio_pump(radio, era)

// Radio_autopress — THE PEERLESS LISTENER'S RADIO STARTS ITSELF (the owner 2026-08-28: *"do start
//  playing it automatically"* / *"should just get on with your own Radio ASAP"*).  A peered tab
//   auto-starts when a friend's track arrives (Sounditron_listen, beat 6) — but a COLD peerless tab
//    never runs beats (its 1-step toc finishes before any beat fires), so the only press was the
//     human's, behind a screen saying their own records are ready.  Reached from Radio_nudge's
//      radio-is-off path, which fires per stood record during the boot dig — so stock settling is
//       itself the trigger, no new heartbeat needed.
//  THE GATES, each load-bearing:
//   · humdinger — live end-user rooms only; Books run on runner tabs and stay byte-identical.
//   · !ever_played && !auto_pressed — once a sitting (both `.c`, reload re-arms — the c.crossed
//      discipline: an arrival, not a policy), and a radio that has ever played was paused
//       DELIBERATELY, which an auto-press must never overrule.
//   · radio off — a playing|digging|paused radio is already somebody's decision.
//   · stock > 0 — something of your own to actually play.
//   · Sounditron_peerless() === 1 — the SETTLED counted-zero; an about-to-be-peered tab keeps the
//      friend-first behaviour and waits for their music.
//  Radio_go without a gesture rolls the pipeline silently ('deaf' — the AC resumes on ANY page
//   interaction via the keep-awake tumble), so the worst case is music standing ready at first touch.
Radio_autopress(w, radio):
    let M = this.top_House ? this.top_House() : null
    if (!M || !M.c.humdinger) return 0
    if (radio.c.ever_played || radio.c.auto_pressed) return 0
    if (radio.sc.Radio && radio.sc.Radio !== 'off') return 0
    let st = w.o({ Stoker: 1 })[0]
    if (!st || !(+(st.sc.stock || 0) > 0)) return 0
    // ALONE NOW, not merely peerless (2026-08-28, the sealed-but-offline-friend stuck tab).  A device
    //  that adopted a Cave / sealed a friend is no longer "peerless" — but if that friend is OFFLINE,
    //   nothing streams to it and it must still play its own shelf, or it strands on *"nothing has started
    //    playing..."* forever.  Sounditron_alone_now is peerless OR (sealed friends, none reachable); a
    //     friend arriving later still cuts in via Radio_crossover.  Humdinger already gated above, so Books
    //      are untouched.
    let alone = this.Sounditron_alone_now ? this.Sounditron_alone_now(w) : (this.Sounditron_peerless ? this.Sounditron_peerless() : 0)
    if (alone !== 1) return 0
    radio.c.auto_pressed = 1
    let p = this.Radio_go(radio, null)
    if (p && p.catch) p.catch((er) => {})
    return 1

// Radio_crossover — THE FIRST FRIEND TRACK CUTS IN (the owner 2026-08-10: *"it should switch to
//  playing from the peer's stream when their first track becomes ready"*).
//  This is a deliberate, SCOPED reversal of the rule directly above.  "A playing radio is not deaf"
//   fixed the deafness by restaling the lineup — but a lineup entry is the NEXT track, and while we
//    are filling with our own music the listener sits through the rest of a stopgap before hearing the
//     thing they actually opened the app for.  Waiting was right for every later track and wrong for
//      the first one, because the first one is the moment the app becomes what it is for.
//  FOUR GATES, and every one of them is what keeps this from being the track-cutting bug it replaces:
//   • ONCE A STOPGAP (`c.crossed`, runtime-only; re-armed when a friend's track opens, so each own-music stretch crosses at most
//      once — 2026-11-09, it was once a sitting and a friend who dropped and came back never crossed in).
//   • ONLY OUT OF SOLO (`sc.solo` is set ⇒ we are on our own shelf; Radio_open deletes it the instant
//      a friend's track opens).  Cutting a friend's track to start another friend's track is just
//       skipping someone's music at random, which nobody asked for.
//   • ONLY WHEN SOMETHING IS ACTUALLY PLAYABLE — `census.playable` is Radio_playable's real test (chunk
//      0 warm plus the first seconds), not "a card exists".  A cut to a husk is silence.
//   • THROTTLED, and this one is not politeness, it is the burn this whole function is shaped around.
//      Radio_nudge runs PER LANDED CHUNK and its comment insists on O(1); `Radio_pool_census` walks
//       every crate and every record.  1.5s bounds it to a handful of walks across the gathering
//        window, and after the crossover the `crossed` latch makes it free forever.
//  It SKIPS rather than opening a chosen record: Radio_skip already blends instead of cutting, and the
//   dial already prefers the friend pool — so this asks the existing machinery for "the next thing"
//    the moment the answer changes, rather than growing a second opinion about what to play.
Radio_crossover(w, radio):
    if (radio.c.crossed) return 0
    if (!radio.sc.solo) return 0
    let now = Date.now()
    if (radio.c.cross_at && now - radio.c.cross_at < 1500) return 0
    radio.c.cross_at = now
    let c = this.Radio_pool_census(w, radio)
    if (!c.playable) return 0
    // THE AIM MUST BE ABLE TO ANSWER (2026-11-11, eed "still waiting on Vingas's music" while Vingas had 4 playable): the census
    //  counts every friend, but the dial obeys a PINNED aim (Radio_dial_pool) — aimed at S, who had nothing, the skip below landed
    //   straight back on my own shelf and the latch spent the crossover.  So when the aimed friend has nothing playable and
    //    another does, aim at that one (the pin goes too: a choice of someone silent is not one the radio can keep).
    let aim = String(radio.sc.aim || '')
    if (aim && !(c.by[aim] > 0)) {
        let to = Object.keys(c.by).find((p) => c.by[p] > 0) || ''
        if (to) {
            console.log('📻 crossover: ' + (this.Radio_friendly(w, aim) || aim.slice(0, 8)) + ' has nothing playable — aiming at ' + (this.Radio_friendly(w, to) || to.slice(0, 8)))
            delete radio.c.pinned
            radio.sc.aim = to
            let tname = this.Radio_friendly(w, to)
            if (tname) radio.sc.aim_by = tname
            if (!tname) delete radio.sc.aim_by
            this.Radio_queue_clear(radio)
            radio.c.ready = null
            radio.c.ready_fin = null
        }
    }
    radio.c.crossed = 1
    this.Radio_trace(null, { ev: 'crossover', playable: c.playable, of: (c.names[0] || '') })
    this.Radio_skip(radio)
    return 1
//#endregion

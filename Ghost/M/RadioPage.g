// RadioPage.g — the Radio as a page: /Radio, which is /Desk?I=<who>&G=Radio (spec/AtheoryArrive_todo.md §5).  Ground/Radio's Main is Radio, so Auto
//  stands A:Radio/w:Radio on Mundo and its think is Radio(A,w) below — the music page with no Book under it.  On / the same organs
//   stand inside the Sounditron Book's world (Sounditron_glass); here they stand on the Main's own w, and what the Book's beats used to
//    hold the boot on is said as rows instead: each of Ground/Radio's Arrive rows is met by an %Arrived:<key> this think writes on
//     w:Radio or its compartment (A:Arrive), and the Supervisor folds them (Ground.g Ground_arrive) for the splash (O/ui/ArriveSplash.svelte) to read.
//
//      A:Radio / w:Radio   %TheAAttend:run on A:Radio
//        %Radio:off,face:Radio          ← Radio_ensure — the face particle RadioFace draws
//        %Stoker:idle,face:Stoker,…     ← Stoker_ensure — preheated once, so the first ▶ finds stock
//        %Mag:Lineup,…                  ← Radio_lineup_ensure
//        %Door:open,face:Door           ← the front door's cell
//        %Arrived:spine                 ← stood at all ⇒ the spine loaded (Auto stands a Main only after the Creduler)
//      A:Radio / A:Arrive / w:Arrive    ← the rest of the arrival, decided as a MOVE (THE ARRIVAL ON ROWS, below):
//        %Arrived:shelf · radio · relay · friend · catalog · music   …each met, or moot with why — Ground/Radio's rows say `of:Arrive`, so
//         the Supervisor finds them by name (Ground_arrive_A), and when music settles every notch still open settles with it
//  The glass is Cello (O/Cellui.svelte, as on / — port-holes, no voronoi): RadioPageFace mounts it on Mundo, and with no Vyto world
//   commissioned it casts every faced particle under an A's w — these organs.  Not yet here: the Link cell (DoorFace's "link a
//    device" asks Sounditron_link_open, absent on this page), the friends' shelves, the Wikipedia cell, the focus a press asks for.

IMPORT()
    import RadioPageFace from "$lib/O/ui/RadioPageFace.svelte"

// Radio — the page's think: the face once, the organs every pass (each is find-or-create), then what has arrived
Radio(A, w):
    if (!w.c.face) {
        w.c.face = 1
        let uis = this.oai_enroll(this, { watched: 'UIs' })
        uis.oai({ UI: 'Radio' }, { component: RadioPageFace })
    }
    // the page's arrival is decided by a compartment this A holds (THE ARRIVAL ON ROWS, below); the spine is met by standing at all
    A.oai({ TheAAttend: 'run' })
    if (this.Dial_aw) this.Dial_aw(A)
    w.oai({ Arrived: 'spine' })
    this.Radio_ensure(w)
    let st = this.Stoker_ensure(w)
    this.Stoker_preheat(st)
    if (this.Radio_lineup_ensure) this.Radio_lineup_ensure(w)
    // the front door — who you are, your friends, the invite (DoorFace reads live House state; the particle is only its cell)
    let door = w.o({ Door: 1 })[0]
    if (!door) {
        door = w.i({ Door: 'open', face: 'Door' })
        door.c.up = w
    }
    this.RadioPage_organs(w)
    this.RadioPage_sense(w)
    this.RadioPage_clock(w)
    this.RadioPage_pump(w)

// RadioPage_organs — the cells' anchors, minted HERE (the think) and only read by Page_cast: the glass asks for its cast inside a
//  Svelte derive, where a mint would be a state mutation mid-render.  The Wikipedia cell; the friends' organs once a pier exists
//   (the Pooling cell); the Yay cell once a heart or a nay exists (asked until then, never after).  Called by the think AND the pulse:
//    the think stops re-running once the radio has arrived, so a first ♥ made later is only noticed on the pulse's beat.
RadioPage_organs(w):
    if (this.Wiki_ensure) this.Wiki_ensure(w)
    let ident = this.Swarm_live_self ? this.Swarm_live_self() : null
    let piers = ident && this.Swarm_peering ? (this.Swarm_peering(ident)?.o({ Pier: 1 }) ?? []) : []
    if (piers.length >= 1) {
        let pooling = w.oai({ Pooling: 1, face: 'Pooling', dontSnap: 1 })
        if (pooling.c.up !== w) pooling.c.up = w
    }
    if (!w.o({ Yay: 1 })[0] && this.Page_yays(w).length) {
        let yay = w.i({ Yay: 1, face: 'Yay', dontSnap: 1 })
        yay.c.up = w
        this.top_House().bump_version?.()
    }

// the station socket is open (Radio_relay_down's probe, the other way round): A:Clustation > w:Swarm's websocket transport — that A
//  as named (TheA_named), else the top's
RadioPage_relay_open(A):
    A = A || this.top_House().o({ A: 'Clustation' })[0]
    let sw = A ? A.o({ w: 'Swarm' })[0] : null
    let port = sw ? sw.o({ transport: 1, type: 'websocket' })[0]?.c?.port : null
    return !!(port && port.is_open && port.is_open())

// the live self's sealed friends (off A:Clustation as named, else the top's), and whether one was heard in the last 30s (any vouched
//  frame stamps heard_at)
RadioPage_piers(A):
    let ident = A && this.Swarm_active_ident ? this.Swarm_active_ident(A) : (this.Swarm_live_self ? this.Swarm_live_self() : null)
    return ident && this.Swarm_peering ? (this.Swarm_peering(ident)?.o({ Pier: 1 }) ?? []) : []
RadioPage_online(p):
    if (p.c && p.c.heard_at && (Date.now() - p.c.heard_at) < 30000) return true
    return !!(this.Presence_here && this.Presence_here(String(p.sc.pub || '')) === true)

// RadioPage_ask — ASK AGAIN FOR A FRIEND'S MUSIC WE DON'T HAVE (owner 2026-11-10: *"still waiting on S's music for a minute sometimes,
//  but sometimes it all goes nice and fast… feels like forgetting to ask"*).  Our repli_ready reached S and S offered at once, but
//   the offer (repli_lines, ephemeral) landed while our handshake with S was still finishing, and a frame in that window is not
//    taken — so it was lost, and S's next offer waited out its 60s floor (Peeroleum's "KNOWN SEAM").  So every beat, each friend
//     online whose catalog we still don't hold is greeted again (Swarm_share_greet: repli_ready; S answers with
//      offer-now) — at most every 5s.  Once their records stand here it stops.  Live only (the pump is humdinger-only).
RadioPage_ask(w):
    let M = this.top_House()
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    let sw = ident && M.Swarm_station_world ? M.Swarm_station_world() : null
    if (!sw || !sw.c.station_up || !sw.c.share_up || !this.Swarm_share_greet) return 0
    let now = Date.now()
    let asked = 0
    for (const p of this.RadioPage_piers()) {
        let pub = String(p.sc.pub || '')
        if (!pub || pub === String(ident.sc.prepub) || !this.RadioPage_online(p)) continue
        let home = w.o({ Theirs: 1, pub: pub })[0]
        let shelf = home ? home.o({ stock: 1, pub: pub })[0] : null
        if (shelf && this.Ra_recs(shelf).length) { if (p.c.music_asks) p.c.music_asks = 0; continue }
        // (not gated on Peeroleum_peer_ready: a station route carries no %req:handshake, so it read false forever and nothing was
        //  ever asked — measured 2026-11-10.  The greet re-registers the rx too, which is what lets the lines land.)
        let route = this.Swarm_station_pier(sw, ident, pub)
        if (!route) continue
        // A FRIEND WITH NOTHING TO SHARE IS ASKED LESS AND LESS (2026-11-12, Vingas: 306 asks in 27 min at 5s to InkRogogo, a body with
        //  no folder of its own).  5s for the first three — the come-back case this exists for — then doubling to a 5-minute floor;
        //   their shelf filling resets it.  Runtime only (`.c`): a reload starts eager again, which is right after a reload.
        let n = +(p.c.music_asks || 0)
        let gap = n < 3 ? 5000 : Math.min(300000, 5000 * Math.pow(2, n - 2))
        if (p.c.music_asked_at && now - p.c.music_asked_at < gap) continue
        p.c.music_asked_at = now
        p.c.music_asks = n + 1
        this.Radio_trace(null, { ev: 'ask-music', of: pub.slice(0, 8) })
        try { if (this.Swarm_share_greet(sw, ident, p)) asked = asked + 1 } catch (er) {}
    }
    return asked

// RadioPage_recent — was this friend heard by this tab within the last minute before now (a reload included)?  The pulse writes every
//  online friend's time to localStorage (RadioPage_remember); heard_at is .c and dies with the page.  A per-browser convenience only:
//   storage that throws or is empty just means nobody is expected.
RadioPage_recent(pub):
    try {
        let seen = JSON.parse(localStorage.getItem('radio_recent_peers') || '{}')
        return !!(seen[pub] && (Date.now() - +seen[pub]) < 60000)
    } catch (er) { return false }
RadioPage_remember():
    let on = this.RadioPage_piers().filter((p) => this.RadioPage_online(p))
    if (!on.length) return
    try {
        let seen = JSON.parse(localStorage.getItem('radio_recent_peers') || '{}')
        let now = Date.now()
        for (const p of on) seen[String(p.sc.pub)] = now
        for (const k of Object.keys(seen)) { if (now - +seen[k] > 86400000) delete seen[k] }
        localStorage.setItem('radio_recent_peers', JSON.stringify(seen))
    } catch (er) {}

// RadioPage_friend_ready — can the radio start a friend's track now?  Playable (warm here: Radio_pool_census), OR their catalog is
//  known and the lineup holds one of their cards — the lineup rung hands a card out and its track streams on demand.  Waiting for
//   "playable" alone held a stopgap until the local track ended (owner 2026-11-10: *"takes an end of a local track to kick over to S?"*):
//    the next dial took S off the lineup at once, while the crossover was still waiting for a warmed record.
RadioPage_friend_ready(w, radio, c):
    c = c || this.Radio_pool_census(w, radio)
    // FRESH, not playable: a heard track is playable too, and crossing to it replays it (the dial's replay pass)
    if (c.fresh) return true
    if (!c.known || radio.sc.own) return false   // own-music mode lines up our own cards — never a friend's
    if (this.Radio_lineup_fill) this.Radio_lineup_fill(w, radio)
    let lu = w.o({ Mag: 'Lineup' })[0]
    return !!(lu && lu.o({ Card: 1 }).some((k) => k.c.rec))

// RadioPage_latest — the friend to listen with: of those with a playable track, the one heard most recently.  Aims the radio at them,
//  unpinned (the dial prefers their records and falls through to everyone's once theirs are heard); a human's pinned aim is left alone.
RadioPage_latest(w, radio):
    if (radio.c.pinned) return ''
    let heard = {}
    for (const p of this.RadioPage_piers()) {
        let pub = String(p.sc.pub)
        heard[pub] = +(p.c?.heard_at || 0)
        if (!heard[pub] && this.RadioPage_online(p)) heard[pub] = 2
        if (!heard[pub] && this.RadioPage_recent(pub)) heard[pub] = 1
    }
    let best = ''
    let at = -1
    for (const home of w.o({ Theirs: 1 })) {
        let pub = String(home.sc.pub || '')
        if (!pub || !(heard[pub] > at)) continue
        let shelf = home.o({ stock: 1, pub: pub })[0]
        if (!shelf || !this.Ra_recs(shelf).some((r) => this.Radio_playable(r))) continue
        best = pub
        at = heard[pub]
    }
    if (best && radio.sc.aim !== best) {
        radio.sc.aim = best
        let name = this.Radio_friendly ? this.Radio_friendly(w, best) : ''
        if (name) radio.sc.aim_by = name
        if (!name) delete radio.sc.aim_by
        radio.bump()
    }
    return best

// ── THE ARRIVAL ON ROWS (2026-11-19, AtheoryArrive_todo §7) — the page's decisions are an Atheory compartment.  What used to be read
//  and decided on every think (and a 1s timer that re-ran the whole think "because the stoker tells nobody") is three parts now:
//   - THE EDGE SENSES (RadioPage_sense): a reading of the world — the shelf, the radio's state, the relay, the friends, their
//      catalog — said as one row and TAPED (Theory TheA_io) only when it changed, or when the move asked to be woken by then;
//   - THE MOVE DECIDES (Arrive_woken: sync, its own rows only, from the reading alone): which notches are met or moot, when it next
//      wants a reading (%Wake — a deadline is a row, not a timer), and what to do — %Take:press, %Take:cross;
//   - THE EDGE ACTS (Radio_ran, Theory TheA_edge — after the run, outside it): presses, crosses, and drops the Takes it did.
//  So the splash's whole story is the tape: what was seen, when, and what was decided — and a Book can play one back (AtheRadioArrive).
//
//      A:Radio  %TheAAttend:run              ← holds the compartment; still thought (Radio(A,w) above)
//        w:Radio …the organs
//        A:Arrive / w:Arrive
//          %TheAIO:sense,heard,takes,keep:32
//            %TheAHeard:7,take:7,ms:5210,stock:12,resting,radio,state:off,relay,piers:2,online:1,expected,stood,known
//          %TheASynapse:sense,sum:latest     ← a reading is whole: the newest wins
//          %TheASees:Radio · %TheASees:Clustation   ← what the reading named (TheA_named): the frame's watch list, observed
//          %Arrived:shelf · %Arrived:friend · %Arrived:music,moot:none of your friends are online …
//          %Since:music,ms:1180              ← the wait for a friend's music began (page clock, ms)
//          %Wake,ms:9180                     ← a reading is wanted by then, changed or not
//          %Alone                            ← off with nothing playable when first looked: a friend arriving presses
//          %Take:press,why:arrived           ← decided; Radio_ran does it
RadioPage_aw(A):
    if (!A) return null
    let B = A.o({ A: 'Arrive' })[0]
    let aw = B ? B.o({ w: 'Arrive' })[0] : null
    if (aw) return aw
    aw = A.oai({ A: 'Arrive' }).oai({ w: 'Arrive' })
    aw.oai({ TheAIO: 'sense' }, { keep: 32 })
    aw.oai({ TheASynapse: 'sense' }, { sum: 'latest' })
    return aw

// RadioPage_reading — the world as the move needs it, every fact a plain scalar (a yes rides as 1 or absent).  The edge's read: it may
//  mint (Radio_lineup_fill inside friend_ready), the move never does.  Once in, only what the radio's next decision needs is read.
//   Its sources are NAMED from the compartment (TheA_named, AtheoryNexus_todo §3.15 step 2), so w:Arrive says what it reads as
//    %TheASees rows: A:Radio (its holder — w:Radio's stoker, radio, lineup) and A:Clustation (the live self, its friends, the station
//     socket).  Still by hand: Presence (top.c.presence_w — a handle, not a name) and the humdinger flag on the top House
RadioPage_reading(B, aw):
    let r = {}
    let RA = this.TheA_named(B, 'Radio')
    let w = RA ? RA.o({ w: 'Radio' })[0] : null
    if (!w) return r
    let CA = this.TheA_named(B, 'Clustation')
    let st = w.o({ Stoker: 1 })[0]
    // the shelf only until it has said: after that the stoker's churn is no news to this move
    if (st && st.sc.stock != null && !aw.o({ Arrived: 'shelf' }).length) {
        r.stock = +st.sc.stock
        if (st.sc.Stoker !== 'churning') r.resting = 1
    }
    let radio = w.o({ Radio: 1 })[0]
    if (!radio || !this.Radio_pool_census) return r
    r.radio = 1
    let state = String(radio.sc.Radio || 'off')
    r.state = state
    if (radio.sc.solo) r.solo = 1
    if (radio.c.crossed) r.crossed = 1
    if (radio.c.ever_played || radio.c.auto_pressed) r.played = 1
    if (this.top_House().c.humdinger) r.humdinger = 1
    let arriving = !aw.o({ Arrived: 'music' }).length
    let listening = state === 'playing' ? (r.solo && !r.crossed) : (state === 'off' && !r.played)
    if (!arriving && !listening) return r
    if (CA && this.RadioPage_relay_open(CA)) r.relay = 1
    let piers = CA ? this.RadioPage_piers(CA) : []
    let online = piers.filter((p) => this.RadioPage_online(p))
    r.piers = piers.length
    r.online = online.length
    if (online.length || piers.some((p) => this.RadioPage_recent(String(p.sc.pub)))) r.expected = 1
    if (piers.length && piers.every((p) => this.Presence_offline && this.Presence_offline(String(p.sc.pub)))) r.all_off = 1
    let sw = CA ? CA.o({ w: 'Swarm' })[0] : null
    if (sw && sw.c && sw.c.station_up) r.stood = 1
    let c = this.Radio_pool_census(w, radio)
    if (c.known) r.known = 1
    if (c.playable) r.playable = 1
    if (this.RadioPage_friend_ready(w, radio, c)) r.ready = 1
    return r

// RadioPage_sense — the edge: read, and tape the reading if it says something new (or a %Wake came due), knocking the House so its run
//  loop moves the compartment.  Called by the think, the page clock and the pulse; reading is cheap and taping is rare
RadioPage_sense(w):
    let A = this.top_House().o({ A: 'Radio' })[0]
    let aw = this.RadioPage_aw(A)
    if (!aw || !this.TheA_io) return null
    let B = A.o({ A: 'Arrive' })[0]
    let r = this.RadioPage_reading(B, aw)
    let said = JSON.stringify(r)
    let ms = Math.round(performance.now())
    let wake = +(aw.o({ Wake: 1 })[0]?.sc.ms || 0)
    if (said === aw.c.said && !(wake && ms >= wake)) return null
    aw.c.said = said
    let heard = this.TheA_io(B, 'sense', { ms, ...r })
    this.knock?.('sense', 'Radio')
    return heard

// RadioPage_clock — time arrives when someone waits for it.  While the page is arriving, the next reading is taken AT the move's %Wake
//  (its deadline — 8s with no friends, 20s for an expected one), or within 5s whatever happens: a net under what doesn't yet tell (the
//   relay opening).  What does tell calls RadioPage_news: the stoker (Radio.g Stoker_told), a chunk or a friend's catalog landing
//    (Radio_nudge — Repli's repli_on_land calls it), the radio's state (Radio_state), a presence answer (Presence.g Presence_take).
//     Once in, the pulse senses every 2.5s instead
RadioPage_clock(w):
    if (w.c.clock) return
    let aw = this.RadioPage_aw(this.top_House().o({ A: 'Radio' })[0])
    if (aw && aw.o({ Arrived: 'music' }).length && this.top_House().c.humdinger) return
    let wake = aw ? +(aw.o({ Wake: 1 })[0]?.sc.ms || 0) : 0
    let ms = wake ? Math.max(50, Math.min(5000, wake - Math.round(performance.now()))) : 5000
    w.c.clock = setTimeout(() => {
        w.c.clock = null
        this.RadioPage_sense(w)
        this.RadioPage_clock(w)
    }, ms)

// RadioPage_news — something the arrival reads may have moved: sense soon (100ms — a burst of landed chunks is one reading).  Only for
//  the page's own radio world: a Book's, or no page at all, is no one's news
RadioPage_news(w):
    let pw = this.Page_w ? this.Page_w() : null
    if (!pw || (w && w !== pw) || pw.c.news_soon) return
    pw.c.news_soon = setTimeout(() => {
        pw.c.news_soon = null
        this.RadioPage_sense(pw)
        // a reading may have set a nearer %Wake than the clock is waiting for
        if (pw.c.clock) {
            clearTimeout(pw.c.clock)
            pw.c.clock = null
        }
        this.RadioPage_clock(pw)
    }, 100)

// Arrive_woken — THE MOVE.  From the newest reading alone (the pulse), decide again from scratch: the notches (met once, a moot that comes
//  true is said again met), the next %Wake, and the %Take rows.  The rules are the splash's (owner 2026-11-10, tuned live): the shelf has
//   said either way ⇒ the radio is ready; a friend's track ready ⇒ music; no friends once the station stood (or 8s); none online and
//    nobody expected (or 8s); an expected friend gets 20s.  Then going in: an off radio that never played is pressed once music has
//     settled (a humdinger page), or the first time a friend's track is playable after it waited alone; a stopgap crosses to a friend
//      the moment one is ready
Arrive_woken(w, synapse, pulse):
    let s = pulse.sc
    let ms = +(s.ms || 0)
    for (const t of w.o({ Take: 1 })) w.drop(t)
    for (const t of w.o({ Wake: 1 })) w.drop(t)
    let met = (key, moot) => {
        let row = w.o({ Arrived: key })[0]
        if (row && (row.sc.moot || null) === (moot || null)) return row
        if (row) w.drop(row)
        return w.i(moot ? { Arrived: key, moot } : { Arrived: key })
    }
    let once = (key) => {
        let row = w.o({ Arrived: key })[0]
        if (!row || row.sc.moot) met(key)
    }
    let has = (key) => w.o({ Arrived: key }).length > 0
    let settle = (why) => {
        for (const key of ['relay', 'friend', 'catalog']) {
            if (!has(key)) met(key, why || 'not needed — the music is here')
        }
        if (why) {
            met('music', why)
        } else {
            met('music')
        }
    }
    if (s.stock != null && +s.stock > 0) {
        met('shelf')
    } else if (s.stock != null && s.resting) {
        met('shelf', 'no music found to stock')
    }
    if (has('shelf')) met('radio')
    if (has('radio') && !has('music')) this.Arrive_music(w, s, ms, once, settle)
    this.Arrive_listen(w, s)

// …the wait for a friend's music: the notches on the way, the deadlines as %Wake
Arrive_music(w, s, ms, once, settle):
    if (!s.radio) return settle('no radio here')
    let since = w.o({ Since: 'music' })[0]
    if (!since) since = w.i({ Since: 'music', ms })
    let waited = ms - +(since.sc.ms || 0)
    if (s.relay) once('relay')
    if (s.online) once('friend')
    if (s.known) once('catalog')
    if (s.ready) return settle('')
    if (!s.piers && (s.stood || waited > 8000)) return settle('no friends yet')
    let at = +(since.sc.ms || 0)
    if (!s.piers) return w.i({ Wake: 1, ms: at + 8001 })
    if (!s.expected && (s.all_off || waited > 8000)) return settle('none of your friends are online')
    if (waited > 20000) return settle('their music is still on its way')
    w.i({ Wake: 1, ms: at + (s.expected || waited > 8000 ? 20001 : 8001) })

// …going in: what the radio should do, as Takes
Arrive_listen(w, s):
    if (!s.radio) return
    if (s.state === 'playing') {
        if (s.solo && !s.crossed && s.ready) w.i({ Take: 'cross' })
        return
    }
    if (s.state !== 'off' || s.played) return
    if (w.o({ Arrived: 'music' }).length && s.humdinger) {
        w.i({ Take: 'press', why: s.ready ? 'the latest friend' : 'arrived' })
        return
    }
    if (!s.playable) {
        w.oai({ Alone: 1 })
        return
    }
    if (w.o({ Alone: 1 }).length) w.i({ Take: 'press', why: 'a friend came' })

// Radio_ran — THE EDGE ACTS (Theory TheA_edge, after each run of A:Radio's compartments — the dial's and the arrival's): does what the
//  Takes say and drops each one done.
//  What it changes (pressed, crossed) is read back by the next sense — the edge never decides, the move never acts.  Off a page (a Book
//   stands A:Radio with no w:Radio) there is nothing to act on and the Takes stay, for the Book to read
Radio_ran(P, run):
    let w = P.o({ w: 'Radio' })[0]
    let radio = w ? w.o({ Radio: 1 })[0] : null
    if (!radio) return
    // the dial's Takes first (a choice pressed — Radio.g THE DIAL ON ROWS), in the order they were decided
    let dw = P.o({ A: 'Dial' })[0]?.o({ w: 'Dial' })[0]
    if (dw && this.Dial_do) {
        let takes = dw.o({ Take: 1 })
        for (const t of takes) dw.drop(t)
        this.Dial_do(radio, takes.map((t) => t.sc))
    }
    let aw = P.o({ A: 'Arrive' })[0]?.o({ w: 'Arrive' })[0]
    if (!aw) return
    for (const t of aw.o({ Take: 1 })) {
        aw.drop(t)
        if (t.sc.Take === 'press' && !radio.c.auto_pressed) {
            radio.c.auto_pressed = 1
            let who = this.RadioPage_latest(w, radio)
            this.Radio_trace(null, { ev: 'autopress', why: String(t.sc.why || ''), of: who.slice(0, 8) })
            let p = this.Radio_go(radio, null)
            if (p && p.catch) p.catch((er) => {})
        }
        if (t.sc.Take === 'cross' && !radio.c.crossed) {
            radio.c.crossed = 1
            let who = this.RadioPage_latest(w, radio)
            this.Radio_trace(null, { ev: 'crossover', of: who.slice(0, 8) })
            console.log('📻⇢ crossing to ' + (radio.sc.aim_by || who.slice(0, 8) || 'a friend') + ' — off the stopgap')
            this.Radio_skip(radio)
        }
    }
    this.RadioPage_sense(w)

// ── WHAT THE AUDIO DID (2026-11-19, AtheoryArrive_todo §7 rung 4, first slice — observation only).  Every move of the radio's state word
//  (Radio.g Radio_state: off · digging · playing · starved · paused) is taped on A:Radio > A:Sound as it happens, with the page clock and
//   the track — so a page keeps the true story of its sound, which the state word alone overwrites.  The move only keeps the newest as
//    %Sounding; nothing decides from it yet.  Read it: runner_ask minisnap 'mundo>A:Radio>A:Sound' --depth=3 --player=<pub>
//
//      A:Radio > A:Sound / w:Sound
//        %TheAIO:sound,heard,takes,keep:64
//          %TheAHeard:12,take:12,ms:48211,state:starved,was:playing,id:3f2a…
//        %TheASynapse:sound,sum:count
//        %Sounding:playing,ms:51003,id:3f2a…
RadioPage_heard_sound(radio, state, was):
    let A = this.top_House().o({ A: 'Radio' })[0]
    if (!A || !this.TheA_io || !radio.c.w || A.o({ w: 'Radio' })[0] !== radio.c.w) return
    let B = A.o({ A: 'Sound' })[0]
    if (!B) {
        B = A.oai({ A: 'Sound' })
        let sw = B.oai({ w: 'Sound' })
        sw.oai({ TheAIO: 'sound' }, { keep: 64 })
        sw.oai({ TheASynapse: 'sound' }, { sum: 'count' })
    }
    let sc = { ms: Math.round(performance.now()), state: String(state), was: String(was || 'none') }
    let id = radio.c.rec && radio.c.rec.sc ? String(radio.c.rec.sc.id || '').slice(0, 8) : ''
    if (id) sc.id = id
    this.TheA_io(B, 'sound', sc)
    this.knock?.('sound', 'Radio')

// Sound_woken — the move: the newest observation, kept
Sound_woken(w, synapse, pulse):
    let s = pulse.sc
    for (const row of w.o({ Sounding: 1 })) w.drop(row)
    let sc = { Sounding: String(s.state), ms: s.ms }
    if (s.id) sc.id = s.id
    w.i(sc)

// ── THE PAGE'S NAVIGATION (2026-11-07) — what a face asks of the page: make a cell the main one, open the Link cell, open a friend's.
//  These lived in Sounditron (Sounditron_focus / _link_* / _pier_*), a Book that watched the radio start; a face reaches them through
//   O/ui/page_nav.ts, which prefers these and falls back to Sounditron's on /.  The page's focus is a row on w:Radio — %Focus,cell —
//    read by the glass (RadioPageFace hands it to Cellui).  The Radio is home, said as ABSENCE (Sounditron's law: "no pick" and "the
//     Player" are one state, so nothing pins it)
//
//      w:Radio
//        %Focus,cell:Link             ← the main cell, when it isn't the Radio
//        %Link,face:Link              ← the device-link ceremony's cell — cast while focused, or while a link is in flight
//        %PierView,face:PierView,of:<pub>   ← a friend's cell, re-pointed per open — cast while focused
//        %Plug,face:Plug              ← the folders this browser holds handles to (PlugFace) — cast while focused

Page_w():
    return this.top_House().o({ A: 'Radio' })[0]?.o({ w: 'Radio' })[0] ?? null

Page_focus_get():
    let w = this.Page_w()
    return String(w?.o({ Focus: 1 })[0]?.sc.cell || '')

Page_focus(key):
    let w = this.Page_w()
    if (!w) return 0
    // naming a cell lets go of a pinned keep (Sounditron_focus_to's law) — else a press on the Radio under a running heist does nothing
    if (key) delete w.c.focused_keep
    let f = w.oai({ Focus: 1 })
    let val = key && key !== 'Radio' ? String(key) : ''
    if (String(f.sc.cell || '') !== val) {
        if (val) {
            f.sc.cell = val
        } else {
            delete f.sc.cell
        }
        f.bump()
    }
    this.top_House().bump_version?.()
    return 1

// the Door's "link a device": the Link cell, made the main one
Page_link_open():
    let w = this.Page_w()
    if (!w) return 0
    let link = w.o({ Link: 1 })[0]
    if (!link) {
        link = w.i({ Link: 1, face: 'Link' })
        link.c.up = w
    }
    return this.Page_focus('Link')

// the ceremony finished: back to the Door, where the new pier stands
Page_link_done(w):
    return this.Page_focus('Door')

// "no" / cancel: tear down any ceremony in flight, and stay on the Link cell (its start screen)
Page_link_close(w):
    try {
        if (this.Swarm_ferry_cancel) this.Swarm_ferry_cancel(w)
    } catch (er) {}
    return this.Page_focus('Link')

// a friend's dot in the Door: their cell
Page_pier_open(pub):
    let w = this.Page_w()
    if (!w || !pub) return 0
    let pv = w.o({ PierView: 1 })[0]
    if (!pv) {
        pv = w.i({ PierView: 1, face: 'PierView', of: String(pub) })
        pv.c.up = w
    }
    if (String(pv.sc.of || '') !== String(pub)) {
        pv.sc.of = String(pub)
        pv.bump()
    }
    return this.Page_focus('PierView')

// the Door's 🔌: the folders this browser can reach (owner 2026-11-25), a cell that folds when you leave it
Page_plug_open():
    let w = this.Page_w()
    if (!w) return 0
    let plug = w.o({ Plug: 1 })[0]
    if (!plug) {
        plug = w.i({ Plug: 1, face: 'Plug' })
        plug.c.up = w
    }
    return this.Page_focus('Plug')

Page_plug_close():
    let w = this.Page_w()
    if (!w) return 0
    this.Page_focus('Door')
    let plug = w.o({ Plug: 1 })[0]
    if (plug) w.drop(plug)
    return 1

Page_pier_close():
    let w = this.Page_w()
    if (!w) return 0
    this.Page_focus('Door')
    let pv = w.o({ PierView: 1 })[0]
    if (pv) w.drop(pv)
    return 1

// ── THE PULSE (2026-11-09) — the standing cadence a live page owes its friends.  On / it rode Sounditron_trickle, the only caller of
//  Swarm_pulse_all: without it nobody hears us (our dot stays dark in every friend's Door) and a lost reliable frame (pier_accept,
//   reinvite_seal, suggest) is never re-sent — Peeroleum's own whittle rides Runstepped, which only a Story step drains.  Same beat as
//    the trickle: every 2.5s, the pulse + the sweeps every other beat.  One loop per page (an era on the top House), detached — the think
//     only starts it; a beat that throws still re-arms.  Humdinger only: a Book's pier traffic is its own to pace.
RadioPage_pump(w):
    let M = this.top_House()
    if (!M.c.humdinger || M.c.page_pump) return
    M.c.page_pump = 1
    this.RadioPage_pump_beat(w, 0)

async RadioPage_pump_beat(w, n):
    let M = this.top_House()
    try {
        let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
        let sw = ident && M.Swarm_station_world ? M.Swarm_station_world() : null
        this.RadioPage_organs(w)
        this.RadioPage_sense(w)
        this.RadioPage_remember()
        this.RadioPage_ask(w)
        if (sw && n % 2 === 0) {
            if (M.Swarm_pulse_all) M.Swarm_pulse_all(sw, ident)
            if (M.Peeroleum_retx_sweep) M.Peeroleum_retx_sweep(sw)
            if (M.Peeroleum_liveness_sweep) M.Peeroleum_liveness_sweep(sw)
            if (M.Peeroleum_runstepped) await M.Peeroleum_runstepped(sw)
        }
    } catch (er) {
        if (!w.c.pump_warned) console.warn('⚠ RadioPage pulse threw — beating on', er)
        w.c.pump_warned = 1
    }
    setTimeout(() => { this.RadioPage_pump_beat(w, n + 1) }, 2500)

// ── THE CAST (2026-11-09) — which cells the glass draws, decided here and only read by RadioPageFace.  Sounditron_commission's
//  rules, minus the Vyto: the radio and the Door always; the Wikipedia cell always (a minicell unless pressed); the Pooling
//   cell once there is a sealed friend; the Yay cell once a heart or a nay exists; the Link and a friend's cell while focused.
//  THE KEEPS (§6 (2)): every %Heist I pressed (pool keeps are machinery, never cells).  A keep that is a FORM — primed|wanted|
//   asking|choosing: folders to tick, a section to type, ▶ — takes the main cell: it wears `.c.stage_want`, Cellui's insistent ask
//    (and its "no" refuses it).  One form asks at a time: the pinned one (a press on its minicell), else the one touched last
//     (Sounditron_belly_keep's law).  A running keep is a progress bar and rides as a minicell; a heart carried from another body
//      never asks — nobody here pressed it.
Page_cast():
    let w = this.Page_w()
    if (!w) return []
    let out = []
    let add = (n) => { if (n) out.push(n) }
    add(w.o({ Radio: 1 })[0])
    add(w.o({ Door: 1 })[0])
    let me = this.Radio_pub ? this.Radio_pub(w) : null
    // FOUND, never minted (Ra_home_shop is find-or-create): the shop is %Mine,pub:<me> > %shop,pub:<me>
    let home = me ? w.o({ Mine: 1, pub: String(me) })[0] : null
    let shop = home ? home.o({ shop: 1, pub: String(me) })[0] : null
    let keeps = shop ? shop.o({ Heist: 1 }).filter((k) => !(this.Pool_is_machinery && this.Pool_is_machinery(k))) : []
    let forms = keeps.filter((k) => {
        let ks = k.sc.state || 'primed'
        // a ♥'s keep with the Door's "ask to heist" off never asked anything (no sc.ask): it is a haul, not a form
        if (k.sc.take && !k.sc.ask) return false
        return !k.c.carried && ks !== 'pulling' && ks !== 'committing' && ks !== 'done'
    })
    let pin = w.c.focused_keep && keeps.indexOf(w.c.focused_keep) >= 0 ? w.c.focused_keep : null
    let asker = null
    for (const k of forms) { if (!asker || +(k.c.last_touch || 0) > +(asker.c.last_touch || 0)) asker = k }
    if (pin) asker = pin
    for (const k of keeps) {
        if (k === asker) {
            k.c.stage_want = 1
        } else if (k.c.stage_want) {
            delete k.c.stage_want
        }
        add(k)
    }
    // the anchors RadioPage_organs minted — read only: this runs inside the glass's derive
    add(w.o({ Wikipedia: 1 })[0])
    let ident = this.Swarm_live_self ? this.Swarm_live_self() : null
    let piers = ident && this.Swarm_peering ? (this.Swarm_peering(ident)?.o({ Pier: 1 }) ?? []) : []
    // (no Riffle — the owner 2026-11-09: a forgotten organ, its Flip does nothing; no Supervisor row — "nobody has come online" twice
    //  is not a thing to show a listener.  Both still stand; the ▦ guts show the Supervisor.)
    // the Pooling cell once it stands (RadioPage_organs mints it only once a friend exists).  Not gated on the piers here: this
    //  runs inside the glass's derive, where Swarm_live_self can read null mid-tick — the cell flapped in and out of the cast every
    //   render (owner 2026-11-10, "Cello INTENT … cells=3 / cells=4" back and forth)
    add(w.o({ Pooling: 1 })[0])
    add(w.o({ Yay: 1 })[0])
    let f = this.Page_focus_get()
    let linking = 0
    try { linking = this.Swarm_link_active ? this.Swarm_link_active(w) : 0 } catch (er) {}
    if (f === 'Link' || linking) add(w.o({ Link: 1 })[0])
    if (f === 'PierView') add(w.o({ PierView: 1 })[0])
    if (f === 'Plug') add(w.o({ Plug: 1 })[0])
    // what landed (HaulFace, the %Hauls bag) — no minicell of its own any more; the Yay cell links it, and naming it brings it in
    if (f === 'Hauls') add(w.o({ Hauls: 1 })[0])
    return out

// a keep's minicell pressed: that keep is the one the room is for (form or run), until another cell is named
Page_focus_keep(w, keep):
    let pw = this.Page_w()
    if (!pw || !keep) return 0
    pw.c.focused_keep = keep
    if (this.Heist_keep_touch) this.Heist_keep_touch(keep)
    this.Page_focus(null)
    return 1

// ── CELL:YAY (owner 2026-11-09, AtheoryArrive_todo §6 (2)) — every heart and nay, and what became of each.  The ledger is Heard's
//  (%Mag:heard > %Cloud > %Card, my own and my devices' mirrors — so the list is the same on both); this only reads it.  The
//   anchor %Yay,face:Yay stands from the first reaction on (RadioPage_organs; the ♥ flies into it), dontSnap like the Wikipedia anchor.

// the rows, newest first: { card, id, title, artist, react: take|nay, fate, later, at }
Page_yays(w):
    let me = this.Radio_pub ? this.Radio_pub(w) : null
    if (!me || !this.Heard_cards_union) return []
    let home = w.o({ Mine: 1, pub: String(me) })[0]
    let shop = home ? home.o({ shop: 1, pub: String(me) })[0] : null
    let ident = this.Swarm_live_self ? this.Swarm_live_self() : null
    let myname = ident ? String(ident.sc.friendly || '') : ''
    let out = []
    for (const c of this.Heard_cards_union(w, me)) {
        if (this.Heard_is_machine(c) || !c.sc.id) continue
        let react = this.Heard_reaction(c)
        if (react !== 'take' && react !== 'nay') continue
        let at = +(react === 'take' ? c.sc.hearted_at : c.sc.nayed_at) || 0
        // a call-off is news on the row: it sorts by the cancel, not the old ♥, so the ↻ is at the top where you just pressed ✕
        //  (owner 2026-11-12: *"the cancelled Heist's Yay should still be in the Yay after that so I could resume it"*)
        if (react === 'take' && this.Heard_cancelled && this.Heard_cancelled(c)) { at = Math.max(at, +(c.sc.cancelled_at || 0), +((c.c && c.c.u_cancelled_at) || 0)) }
        let later = react === 'take' ? this.Heard_later(c) : 0
        // its Heist, when one stands here — the row links through to it (YayFace → page_nav focus_keep)
        let keep = react === 'take' && shop ? shop.o({ Heist: 1, seed: String(c.sc.id) })[0] || null : null
        // a card that never got a name (a Nay before 2026-11-12 stamped none) is looked up by id — a read, never written back
        let nm = c.sc.title ? null : this.Page_yay_name(w, String(c.sc.id))
        let title = String(c.sc.title || (nm && nm.title) || c.sc.id)
        let artist = String(c.sc.artist || (nm && nm.artist) || '')
        // ↻ wherever asking again is the answer: called off, or a verdict that says "♥ again to retry"
        let retry = react === 'take' && !keep && ((this.Heard_cancelled && this.Heard_cancelled(c)) || this.Heard_verdict(c) === 'landfail' || this.Heard_verdict(c) === 'unvouched') ? 1 : 0
        out.push({ card: c, id: String(c.sc.id), title, artist, react, fate: this.Page_yay_fate(c, react, shop, myname, later), later, at, keep, retry })
    }
    out.sort((a, b) => b.at - a.at)
    return out

// Page_yay_name — a nameless card's title and artist, found by id in the friends' mirrors or the pool (by id or the pool copy's
//  `of`).  Cached per id on the world (.c) — a found name never changes, and a miss is retried no more than once a minute.
Page_yay_name(w, id):
    let cache = (w.c.yay_names = w.c.yay_names || {})
    let hit = cache[id]
    if (hit && (hit.title || Date.now() - hit.at < 60000)) return hit.title ? hit : null
    let found = null
    for (const them of w.o({ Theirs: 1 })) {
        let stock = them.o({ stock: 1 })[0]   // probe-first: a read never mints a shelf
        let r = (stock && this.Ra_rec_find) ? this.Ra_rec_find(stock, { Record: 1, id: id }) : null
        if (r && r.sc.title) { found = r; break }
    }
    if (!found && this.Pool_stock && this.Radio_pub) {
        let shelf = this.Pool_stock(w, this.Radio_pub(w) || 'me')
        if (shelf) {
            found = this.Ra_recs(shelf).find((r) => (String(r.sc.id) === id || String(r.sc.of || '') === id) && r.sc.title) || null
        }
    }
    cache[id] = found ? { title: String(found.sc.title), artist: String(found.sc.artist || ''), at: Date.now() } : { at: Date.now() }
    return found ? cache[id] : null

// Page_yay_heists — EVERY Heist standing in my shop, for the top of the Yay cell (owner 2026-11-12: *"if there's a Heist running or
//  to-be, it should be indicated in Yay atop the scroll"*) — a ♥'s, a ⇊'s or a ⏎'s alike; the pool's own fills are left out (they are
//   one-track transients the Pooling cell already counts).  Rows: { keep, title, from, line }.
Page_yay_heists(w):
    let me = this.Radio_pub ? this.Radio_pub(w) : null
    if (!me) return []
    let home = w.o({ Mine: 1, pub: String(me) })[0]
    let shop = home ? home.o({ shop: 1, pub: String(me) })[0] : null
    if (!shop) return []
    let out = []
    for (const k of shop.o({ Heist: 1 })) {
        if (k.sc.into === 'pool') continue
        let ks = String(k.sc.state || 'primed')
        let tot = +(k.sc.total_n || 0)
        let line = ks === 'pulling' && tot ? (+(k.sc.landed_n || 0)) + ' of ' + tot + ' tracks'
            : ks === 'done' ? 'done'
            : ks === 'primed' ? (k.sc.ask ? 'waiting for you to start it' : 'getting ready')
            : ks
        out.push({ keep: k, title: String(k.sc.Heist || k.sc.seed), from: String(k.sc.from_name || ''), line })
    }
    return out

// what became of one — the first true sentence, in the order a reader would ask
Page_yay_fate(c, react, shop, myname, later):
    if (react === 'nay') return 'nay — never drawn again'
    let hearted = +(c.sc.hearted_at || 0)
    if (this.Heard_cancelled && this.Heard_cancelled(c)) return 'cancelled'
    // a heart on my own music is a taste fact — it was never fetched (2026-11-12: those read "heisted — here")
    let mepub = this.Radio_pub ? String(this.Radio_pub(this.Page_yay_w()) || '') : ''
    if (mepub && String(c.sc.pub || '') === mepub && !(this.Heard_pool_holds && this.Heard_pool_holds(this.Page_yay_w(), mepub, String(c.sc.id)))) return 'in your own collection'
    if (c.sc.landed_at && +c.sc.landed_at >= hearted) {
        let by = String(c.sc.carried_by || '')
        return 'heisted' + (by && by !== myname ? ' — on ' + by : ' — here')
    }
    let v = this.Heard_verdict(c)
    if (v === 'held') return 'you already had it'
    if (v === 'landfail') return c.sc.why ? String(c.sc.why) : 'could not land'
    if (v === 'unvouched') return 'the offer was unsigned'
    if (later) return 'saved for later'
    let keep = shop ? shop.o({ Heist: 1, seed: String(c.sc.id) })[0] : null
    if (keep) {
        let ks = String(keep.sc.state || 'primed')
        let tot = +(keep.sc.total_n || 0)
        if (ks === 'pulling' && tot) return 'heisting here — ' + (+(keep.sc.landed_n || 0)) + ' of ' + tot + ' tracks'
        if (ks === 'done') return 'heisted — here'
        return 'heisting here — ' + (keep.sc.ask ? 'waiting for you to start it' : 'asking ' + String(keep.sc.from_name || 'them') + ' for the album')
    }
    if (c.sc.carried_by && String(c.sc.carried_by) !== myname) return 'being heisted by ' + c.sc.carried_by
    // 'to' naming THIS device is no news ("sent to eed…" while sitting at eed — owner 2026-11-12)
    let selfp = this.Swarm_live_self ? String((this.Swarm_live_self() || { sc: {} }).sc.prepub || '') : ''
    if (c.sc.to && !(selfp && (String(c.sc.to).startsWith(selfp) || selfp.startsWith(String(c.sc.to))))) {
        let name = this.Heard_to_name ? this.Heard_to_name(c) : ''
        return 'sent to ' + (name || String(c.sc.to).slice(0, 8))
    }
    if (c.sc.waiting_for) return 'waiting for ' + c.sc.waiting_for
    if (!(this.Crate_nav && this.Crate_nav())) return 'kept — what we liked (no folder here; link a device to fetch it)'
    if (c.sc.came_from) return 'waiting to be heisted from ' + this.Radio_friendly(this.Page_yay_w(), String(c.sc.came_from))
    return 'waiting to be heisted'

// the Yay cell's world: the /Radio page's, else (on /, the Sounditron glass) the live radio world
Page_yay_w():
    return this.Page_w() || this.top_House().c.radio_w || null

// the Yay cell's ✕ on a row — the reaction stops counting (Heard_drop)
Page_yay_drop(id, react):
    let w = this.Page_yay_w()
    let me = w && this.Radio_pub ? this.Radio_pub(w) : null
    if (!me || !this.Heard_drop) return 0
    let row = this.Page_yays(w).find((r) => r.id === String(id) && r.react === String(react))
    if (!row) return 0
    let n = this.Heard_drop(w, me, row.card)
    this.top_House().bump_version?.()
    return n

// the Yay cell's ↻ on a cancelled or failed heart — ask again (Heard_retry)
Page_yay_retry(id):
    let w = this.Page_yay_w()
    let me = w && this.Radio_pub ? this.Radio_pub(w) : null
    if (!me || !this.Heard_retry) return 0
    let row = this.Page_yays(w).find((r) => r.id === String(id) && r.react === 'take')
    if (!row) return 0
    let n = this.Heard_retry(w, me, row.card)
    this.top_House().bump_version?.()
    return n

// the Yay cell's ⇊ on a saved-for-later heart
Page_yay_go(id):
    let w = this.Page_yay_w()
    let me = w && this.Radio_pub ? this.Radio_pub(w) : null
    if (!me) return 0
    let row = this.Page_yays(w).find((r) => r.id === String(id))
    if (!row) return 0
    let card = this.Heard_adopt ? (this.Heard_adopt(w, me, row.card) || row.card) : row.card
    let n = this.Heard_go(w, me, card)
    this.top_House().bump_version?.()
    return n

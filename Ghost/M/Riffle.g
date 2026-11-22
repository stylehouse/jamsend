// Riffle.g — the DISPLAY-SYSTEM deck: rifle through a collection, a card dealt off a shelf at a time (RiffleFace).
//  Part of the radio family (Radio.g's header has the map; split out of Radio.g 2026-11-22 — Radio_todo §0.t).

//#region riffle — rifle through a collection: the DISPLAY-SYSTEM deck
//  %Riffle (mainkey value = shut|open) wears face:'Riffle' + crew:'Riffle'.  The deck deals
//   %Riff CARDS — each its own CELL in the glass with its own face (face:'Riff'), never rows
//    inside one sprawling panel: dir cards open folders, track cards audition (▶ = tune).
//     Cards are REFERRING particles (the identity law: id|path + display scalars, never a
//      second %Record impersonating a holding).
//  THE INTERACTION (reimagined — the human: "deal|sweep is feckin weird"):
//   • a CRATE CHIP opens a crate, always a fresh spread (Riffle_blat).
//   • a FOLDER card (dir or '..') NAVIGATES (Riffle_enter) — no click-through-four-levels tax.
//   • ONE button, FLIP (Riffle_flip): replace the track hand with the next random handful,
//      the dir/'..' cards staying put; exhausting the pool reshuffles — a riffle never dead-ends.
//   • CLOSE (Riffle_close, the ✕ by the title) shuts the deck.
//  DEEP BY DEFAULT (the human: "can we please see the WHOLE testsounds/"): MY crate's track
//   hand draws from the ENTIRE SUBTREE below the current folder (Riffle_paths — a bounded BFS),
//    so a nested album four folders down is one flip away, not four clicks.  Dir cards still
//     deal one level (alphabetical, cap 12) for SCOPING the deep draw.  sc.tracks is the honest
//      subtree total ("128 tracks below"); a clipped walk says so.
//  A FRIEND's crate is their %Theirs mirror (the live Repli fill): flat record hand, ▶
//   auditions the mirror record itself; flip replaces its hand too.  Deal-state, the deep path
//    cache, and PATHS ride .c only (paths carry commas; browsing is viewer furniture) — sc holds
//     only clean display scalars.  An unstocked track stocks on demand at ▶ (Riffle_tune:
//      Ra_stock_one, then the radio plays it NOW).
Riffle_ensure(w):
    let ri = w.o({ Riffle: 1 })[0]
    if (!ri) {
        ri = w.i({ Riffle: 'shut', face: 'Riffle', crew: 'Riffle' })
        ri.c.up = w
    }
    ri.c.w = w
    return ri

// every card is minted here: face:'Riff' makes it a faced cell of its own, crew Riffle tucks
//  the whole spread behind one tuner toggle.
Riffle_card(ri, sc):
    let card = ri.i(Object.assign({ face: 'Riff', crew: 'Riffle' }, sc))
    card.c.up = ri
    return card

// split a share-rooted path into the stoker's (base, rest) discipline: the first segment is
//  the base when the path nests — so metadata parsing and the radiostock card's base/path
//   fields match what a dig of the same file would have minted (one enid economy throughout).
Riffle_base_split(p):
    let segs = String(p || '').split('/').filter(s => s.length)
    if (segs.length > 1) return { base: segs[0], rest: segs.slice(1).join('/') }
    return { base: '', rest: segs.join('/') }

// Riffle_meta — display metadata for a DEEP track path.  The last segment is the filename; if
//  its stem carries ' - ' it is the flat "NN Artist - Title" shape (parse the filename alone);
//   otherwise it is the nested "Artist/Album/NN Title" shape (parse the last THREE segments, so
//    the artist/album come off the FOLDERS the file sits under).  Crate_meta_from_path does both.
Riffle_meta(p):
    let segs = String(p || '').split('/').filter(s => s.length)
    let file = segs.length ? segs[segs.length - 1] : String(p || '')
    let dot = file.lastIndexOf('.')
    let stem = (dot < 0) ? file : file.slice(0, dot)
    if (stem.includes(' - ')) return this.Crate_meta_from_path(file)
    return this.Crate_meta_from_path(segs.slice(-3).join('/'))

// Riffle_paths — the DEEP walk: a bounded breadth-first sweep of the whole subtree below `rel`,
//  collecting every audio file's SHARE-ROOTED path (so a card's c.path stocks the same as a dig
//   would).  Noise dirs (dotfiles, node_modules) never descend.  Bounded by construction — at
//    most 512 directories visited and 3000 paths kept — so even a giant share answers a hand
//     without enumerating forever; clipped:1 tells the face the walk hit a cap.
async Riffle_paths(nav, rel):
    let paths = []
    let queue = [String(rel || '')]
    let seen = 0
    let clipped = 0
    while (queue.length) {
        if (seen >= 512) { clipped = 1; break }
        let cur = queue.shift()
        seen = seen + 1
        let dl = null
        try { dl = await nav.dir_at(cur) } catch (er) { dl = null }
        if (!dl) continue
        await dl.expand()
        for (const f of dl.files) {
            let nm = String(f.name || '')
            if (!this.Crate_is_audio(this.Crate_ext(nm))) continue
            paths.push(cur ? (cur + '/' + nm) : nm)
        }
        if (paths.length >= 3000) { clipped = 1; break }
        for (const dn of this.Crate_walkable_dirs(dl)) queue.push(cur ? (cur + '/' + dn) : dn)
    }
    if (paths.length > 3000) paths = paths.slice(0, 3000)
    return { paths: paths, dirs_seen: seen, clipped: clipped }

// Riffle_deep_ensure — the cached subtree pool for the current folder.  Recomputed only when the
//  deck's path moved (Riffle_enter nulls the cache; opening a crate nulls it on a switch); a flip
//   at the same folder reuses the pool.  Rides ri.c (paths carry commas — never sc).
async Riffle_deep_ensure(ri, nav):
    let rel = ri.c.path || ''
    if (ri.c.deep && ri.c.deep.key === rel) return ri.c.deep
    let deep = await this.Riffle_paths(nav, rel)
    ri.c.deep = { key: rel, paths: deep.paths, clipped: deep.clipped }
    return ri.c.deep

// the collections one can rifle: MY crate + every friend crate standing (a %Theirs home
//  exists only once something pulled — few rows is honest, not an error).  Friendly names
//   come off the sealed %Pier; a nameless friend shows their prepub8.
Riffle_homes(w):
    let out = []
    let pub = this.Radio_pub(w) || 'me'
    out.push({ key: 'mine', name: 'my crate', shelf: this.Ra_home_self(w, pub) })
    let M = this.top_House()
    let ident = M.Swarm_live_self ? M.Swarm_live_self() : null
    for (const home of w.o({ Theirs: 1 })) {
        let hp = String(home.sc.pub || '')
        if (!hp) continue
        // THE LEDGER, same reason as Radio_friendly: a crate I still hold keeps its owner's name even
        //  after the grant that filled it ended.  The shelf is mine; the name is theirs.
        let pier = (ident && M.Swarm_peers)
            ? M.Swarm_peers(ident, { live: 'all' }).find(p => String(p.sc.pub) === hp)
            : ((ident && M.Swarm_peering) ? M.Swarm_peering(ident)?.o({ Pier: 1, pub: hp })[0] : null)
        let name = pier?.sc?.friendly ? String(pier.sc.friendly) : hp.slice(0, 8)
        out.push({ key: hp, name: name, shelf: this.Ra_home_them(w, hp) })
    }
    return out

// Riffle_blat — OPEN the chosen crate, always a fresh spread.  'mine' deals the current folder
//  whole (dir cards + a deep track hand); a friend key deals a flat hand off their mirror shelf.
//   Switching crates resets the walk (path, deep cache, dealt-set) so the new crate opens clean.
async Riffle_blat(ri, key):
    let w = ri.c.w
    let homes = this.Riffle_homes(w)
    let home = null
    for (const h of homes) {
        if (h.key === key) home = h
    }
    if (!home) home = homes[0]
    if (!home) return
    if (ri.c.crate_key !== home.key) {
        for (const card of ri.o({ Riff: 1 })) ri.drop(card)
        ri.c.dealt = {}
        ri.c.path = ''
        ri.c.deep = null
    }
    ri.c.crate_key = home.key
    ri.sc.Riffle = 'open'
    ri.sc.crate = this.Radio_clean(home.name)
    if (home.key === 'mine') {
        await this.Riffle_deal_dir(ri)
    } else {
        ri.c.dealt = {}
        this.Riffle_deal_shelf(ri, home)
    }
    ri.sc.out = ri.o({ Riff: 1 }).length
    ri.bump()

// Riffle_flip — the ONE action: replace the track hand with the next random handful, the dir
//  and '..' cards staying put.  MY crate re-draws from the deep subtree pool; a friend crate
//   re-draws from its mirror shelf.  The dealt-set persists across flips (each flip a fresh
//    handful) and reshuffles when exhausted — a riffle never dead-ends.
async Riffle_flip(ri):
    let w = ri.c.w
    if (ri.c.crate_key && ri.c.crate_key !== 'mine') {
        let home = null
        for (const h of this.Riffle_homes(w)) {
            if (h.key === ri.c.crate_key) home = h
        }
        if (home) this.Riffle_deal_shelf(ri, home)
        ri.sc.out = ri.o({ Riff: 1 }).length
        ri.bump()
        return
    }
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (nav) await this.Riffle_deep_ensure(ri, nav)
    this.Riffle_deal_deep(ri)
    ri.sc.out = ri.o({ Riff: 1 }).length
    ri.bump()

// drop ONLY the track cards (sc.Riff === 1 — dir/'..' cards stay), then deal up to 6 fresh
//  undealt tracks from the deep subtree pool; reshuffle on exhaustion.  sc.tracks carries the
//   honest subtree total.
Riffle_deal_deep(ri):
    for (const card of ri.o({ Riff: 1 })) {
        if (card.sc.Riff === 1 || card.sc.Riff === '1') ri.drop(card)
    }
    if (!ri.c.dealt) ri.c.dealt = {}
    let all = (ri.c.deep && ri.c.deep.paths) || []
    ri.sc.tracks = String(all.length)
    let pool = []
    for (const p of all) {
        if (!ri.c.dealt[p]) pool.push(p)
    }
    if (!pool.length && all.length) {
        ri.c.dealt = {}
        pool = all.slice()
    }
    let dealt = 0
    while (dealt < 6 && pool.length) {
        let k = this.Ra_rand(ri.c.w, pool.length)
        let p = pool.splice(k, 1)[0]
        ri.c.dealt[p] = 1
        let meta = this.Riffle_meta(p)
        let last = String(p).split('/').pop()
        let card = this.Riffle_card(ri, { Riff: 1 })
        card.c.path = p
        card.sc.title = this.Radio_clean(meta.title || last)
        let artist = this.Radio_clean(meta.artist || '')
        if (artist) card.sc.artist = artist
        dealt = dealt + 1
    }

// the flat hand off a shelf of standing %Records (friend crates): REPLACE the track hand (drop
//  only track cards), the dealt-set persisting across flips; reshuffle on exhaustion.
Riffle_deal_shelf(ri, home):
    for (const card of ri.o({ Riff: 1 })) {
        if (card.sc.Riff === 1 || card.sc.Riff === '1') ri.drop(card)
    }
    if (!ri.c.dealt) ri.c.dealt = {}
    delete ri.sc.at
    delete ri.sc.folders
    let all = this.Ra_recs(home.shelf)
    // deal only PLAYABLE tracks — a husk (no chunk 0) has no bytes yet, so its ▶ would starve+skip and its
    //  ★ would fave a copy that plays nothing.  A friend's crate fills husk-first over the wire, so this is
    //   what keeps the deck honest for a peer (the same husk-gate Radio_dial_pool / lineup already apply).
    let playable = []
    for (const r of all) {
        // was Ra_chunk_map(r)[0] — building (and COPYING) the whole seq→bytes map of every record
        //  on the shelf just to ask whether chunk 0 exists.  Repli_chunk_at finds the one particle.
        if (this.Repli_chunk_at(r, 0) == null) continue
        playable.push(r)
    }
    // COUNT the playable ones, not the raw shelf — else the deck claims "N tracks below" while dealing zero
    //  cards (all husks), a blank spread with no explanation.  When a friend crate is metadata-only so far,
    //   SAY the bytes are still coming rather than show an unexplained empty deck.
    ri.sc.tracks = String(playable.length)
    if (!playable.length && all.length) { ri.sc.note = 'their tracks are still arriving over the wire' } else { delete ri.sc.note }
    let recs = []
    for (const r of playable) {
        if (!ri.c.dealt[r.sc.id]) recs.push(r)
    }
    if (!recs.length && playable.length) {
        ri.c.dealt = {}
        recs = playable.slice()
    }
    let dealt = 0
    while (dealt < 6 && recs.length) {
        let k = this.Ra_rand(ri.c.w, recs.length)
        let rec = recs.splice(k, 1)[0]
        ri.c.dealt[rec.sc.id] = 1
        let card = this.Riffle_card(ri, { Riff: 1, id: rec.sc.id })
        card.c.rec = rec
        card.sc.title = this.Radio_clean(rec.sc.title || rec.sc.id)
        let artist = this.Radio_clean(rec.sc.artist || '')
        if (artist) card.sc.artist = artist
        dealt = dealt + 1
    }

// one FOLDER of the share as SCOPING cells: '..' + every subdir (alphabetical, capped 12 —
//  sc.folders carries the honest total) — plus a DEEP track hand drawn from the whole subtree
//   below here (Riffle_deep_ensure).  Noise dirs (dotfiles, node_modules) never deal — a share
//    root is often a working tree; the riffle is for MUSIC.  Always a fresh spread.
async Riffle_deal_dir(ri):
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (!nav) {
        ri.sc.note = 'no share granted yet'
        return
    }
    delete ri.sc.note
    let rel = ri.c.path || ''
    let dl = null
    try { dl = await nav.dir_at(rel) } catch (er) { dl = null }
    if (!dl && rel) {
        // the folder we tried to open is gone (deleted mid-session / a transient FSA hiccup) — recover to
        //  the root, but SAY SO instead of teleporting silently (the module's honesty stance for the other
        //   nav failures).  Cleared by the `delete ri.sc.note` at the top of the next deal.
        ri.sc.note = 'that folder went away — back to the top'
        ri.c.path = ''
        ri.c.deep = null
        rel = ''
        try { dl = await nav.dir_at('') } catch (er) { dl = null }
    }
    if (!dl) {
        ri.sc.note = 'the share did not answer'
        return
    }
    await dl.expand()
    for (const card of ri.o({ Riff: 1 })) ri.drop(card)
    ri.c.dealt = {}
    let segs = rel.split('/').filter(s => s.length)
    ri.sc.at = this.Radio_clean(segs.length ? segs.slice(-2).join(' / ') : 'the share')
    if (segs.length) {
        let up = this.Riffle_card(ri, { Riff: 'up' })
        up.c.path = segs.slice(0, -1).join('/')
        up.sc.title = '..'
    }
    let dirs = this.Crate_walkable_dirs(dl)
    dirs.sort()
    ri.sc.folders = String(dirs.length)
    let di = 0
    while (di < dirs.length && di < 12) {
        let nm = dirs[di]
        let card = this.Riffle_card(ri, { Riff: 'dir' })
        card.c.path = rel ? (rel + '/' + nm) : nm
        card.sc.title = this.Radio_clean(nm)
        di = di + 1
    }
    let deep = await this.Riffle_deep_ensure(ri, nav)
    if (deep.clipped) ri.sc.note = 'clipped at 3000 — step into a folder'
    this.Riffle_deal_deep(ri)

// enter a folder card (a dir or the '..'): move the deck's path, drop the deep cache so the new
//  folder's subtree recomputes, and re-deal the level whole.
async Riffle_enter(card):
    let ri = card.c.up
    if (!ri) return
    ri.c.path = String(card.c.path || '')
    ri.c.deep = null
    ri.c.dealt = {}
    await this.Riffle_deal_dir(ri)
    ri.sc.out = ri.o({ Riff: 1 }).length
    ri.bump()

// ▶ on a card: a standing record tunes at once; a bare path STOCKS first (the whole Ra
//  pipeline — read, gain, preview encode — then the radio plays it NOW).  sc.tuning is the
//   honest wait the face shows; an unreadable source says so instead of pretending.
async Riffle_tune(card):
    let ri = card.c.up
    let w = ri ? ri.c.w : null
    let radio = w ? w.o({ Radio: 1 })[0] : null
    if (!radio) return
    if (card.c.rec) {
        this.Radio_tune(radio, card.c.rec)
        return
    }
    if (!card.c.path) return
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (!nav) return
    card.sc.tuning = 1
    card.bump()
    let pub = this.Radio_pub(w) || 'me'
    let shelf = this.Ra_home_self(w, pub)
    let bs = this.Riffle_base_split(card.c.path)
    let got = null
    try { got = await this.Ra_stock_one(w, shelf, nav, bs.base, bs.rest) } catch (er) { got = null }
    delete card.sc.tuning
    let rec = got && got.id ? this.Ra_rec_find(shelf, { Record: 1, id: got.id }) : null
    if (rec) {
        card.c.rec = rec
        this.Radio_tune(radio, rec)
    } else {
        card.sc.note = 'unreadable'
    }
    card.bump()

// Riffle_close — shut the deck (drop every %Riff, forget the walk): the glass shrinks back in
//  one wave.  The ✕ by the title calls this.
Riffle_close(ri):
    for (const card of ri.o({ Riff: 1 })) ri.drop(card)
    ri.c.dealt = {}
    ri.c.deep = null
    delete ri.sc.out
    delete ri.sc.at
    delete ri.sc.folders
    delete ri.sc.tracks
    delete ri.sc.note
    ri.sc.Riffle = 'shut'
    ri.bump()

// Radio_tune — the riffle's audition: play THIS record now.  The chosen-record skip: the pick
//  rides c.tune_rec and the pump's next dial consumes it before any shelf draw (cold radio
//   included — skip's no-gat path runs Radio_go, whose first pump finds the pick waiting).
Radio_tune(radio, rec):
    if (!rec) return
    radio.c.tune_rec = rec
    this.Radio_skip(radio)
//#endregion

// Repli.g — the PAGINATED STREAMING C** REPLICATION protocol.  Extracted from Ghost/Story/MusuTesting.g's
//  //#region repli (the Radiobuddies regroup — spec: src/lib/O/spec/Radiobuddies_handover.md): shared,
//   real software, NO test scaffolding, NO per-Book scenario.  A general system for replicating a C** of
//    scalars + buffers from one Pier to another, paginatedly — you COMMUNICATE ABOUT a thing (ship its
//     head as an enWaft-shaped line fragment) then DEAL OUT the rest on demand (bytes PULLED page by page).
//      The verbs kept their Repli_ prefix (already a real-verb family name, not scenario vocabulary), so
//       every caller in the Books resolves unchanged cross-ghost (this.Repli_*).
//
//  Sits ABOVE the transport spine: it rides Peeroleum_send / Peeroleum_on / Pier_next_seq (Ghost/N/Peeroleum.g)
//   and sha256-verifies each body via Peeroleum_body_digest.  The Se progress mirror is a real
//    Selection.process (imported below).  The users are the demo Books MusuReplica / MusuReco (still in
//     Ghost/Story/MusuTesting.g), which compose this protocol from the outside via this.Repli_*.

IMPORT()
    import { Selection } from "$lib/Selection.svelte"
    import { sha256_hex } from "$lib/Common"
    import { APP_DATA_DIR } from "$lib/app_data_dir"

//#region repli — the PAGINATED STREAMING C** REPLICATION protocol (shared real software; users: the demo Books in Ghost/Story/MusuTesting.g)
// ══ A general system for replicating a C** of scalars + buffers from one Pier to another, paginatedly.  You
//  start by COMMUNICATING ABOUT a thing — ship a particle's HEAD (its identity + a few scalars) as an enWaft-
//   shaped line fragment — and then DEAL OUT the rest of its content on demand.  The bulk (a track's audio) is
//    a %Stream child whose bytes are PULLED page by page: the receiver's mirror asks `want from:N`, the sender
//     answers a page whose lines carry objecties.buffer=<id> and whose bytes ride a nearby frame tagged
//      header.bufferid=<id>.  The receiver holds the incoming deLines structure and reconciles each
//       objecties.buffer against the arrived buffer frame, WARNING if bytes it was promised don't turn up
//        promptly (they're sent together — ~150k for the first couple of chunks).
//  THE PULL IS EAGER: a want that outruns the transcode frontier (a Record still being made serveable)
//   PARKS as a %parked_want and is answered the moment the frontier passes it — streaming starts with the
//    FIRST transcoded slice, never waiting for the preview set.  And a %Reco (a note about a Record — the
//     knowledge graph around the thing) rides the SAME offer fragment as the Record it annotates.
//  TWO PAYLOAD SUBSTRATES (2026-07-10, the chunk-particle rebuild): the original Float32 staging array
//   (rec.c.chunks + .c.page_bytes + mirror .c.pages — MusuReplica/MusuReco) and CHUNK PARTICLES — real
//    child particles whose bytes ride a binary .sc value (Ra's %Preview,seq/%Stream,seq).  What snaps,
//     replicates: a chunk's presence is its fill state, on the observable plane, and the SAME offer/want/
//      park/serve machinery moves both — no side arrays, no .c.bollocks to manage beside the protocol.
//  PRINCIPLE (owner, 2026-07-04): this is a SINGULARITY for elegant data delivery — a landscape of ONE
//   type (C) with clearly defined frontiers | paginations and methods of navigating them.  It is NOT a
//    %Good and must never fold into one: %Good/req:Store is the legacy request-response RPC floor
//     (GET /something); the C** stream is the elegant alternative.  You WALK the landscape, you don't GET it.
//  THE FORMAT looks mostly like enWaft's storage form (enL per particle, tab-objecties) but STREAMY: each
//   fragment is a partial UPDATE the mirror merges, not a one-shot snapshot.  Each arriving particle is a
//    "replace of itself": UPSERT by default (o()-locate, then mutate; else create — like oai), BUT the line
//     carries more than identity, so the sender declares the LOCATORY keys in objecties.loc (the rest are
//      merge props — the latter half of an oai()'s args) and any non-default intent in objecties.op
//       (dupe = force a new particle; delete = locate and remove).  The unicode-marker idea lives here, in
//        objecties, rather than as a magic key inside the data.
//  THE Se (the "sent" walk) is a REAL Selection.process per library (Repli_sent_se): its D** mirror rides
//   under its OWN name %Sent_Tree/%Sent — beside %Tree and %Cyto_Tree — tracking how much of each Record is
//    where (the sender's tree reads what it has SENT off rec.c.sent; the far Pier's tree reads what has
//     ARRIVED off its mirror %Stream — "the adjusted reality of how much is where", a tree per side).
//      The resolved neus|goners ARE the protocol's drive: a Record newly in a library offers itself
//       (library.c.repli_on_neu), a withdrawn one retires by an op:delete line (library.c.repli_on_goner).
//        The trees are %dontSnap — the D basis re-traces every pass by construction, so the fixture gates on
//         the replicated Records (the subject) while Cyto + the witnesses read the live mirror.

// ─── encode: a C** subtree → enWaft-shaped line fragment (+ a bufmap of out-of-band buffer pages) ───

// ── THE IDENTITY TABLE (Mag_todo §0.1 item 5, the v1.0 step; §0.2 is the evidence) ──────────────
// Repli_identity_keys — which sc keys make a particle THAT particle on the wire, declared per mainkey
//  by whoever authored the shape, instead of GUESSED from key spelling.  `loc` is the UPSERT KEY:
//   Repli_merge splits an incoming line into `pattern` (the loc keys) and `props` (all the rest),
//    then `parent.o(pattern)[0]` — hit ⇒ write each prop key THE LINE CARRIES onto what it found,
//     miss ⇒ mint.  Only carried keys are touched: the hit particle's other sc keys, its children
//      and its siblings are all left alone (children merge by their own lines at their own depth).
//       The asymmetry to know: ABSENCE IS NOT DELETION — a key cleared at the source stays set on
//        the mirror forever (so the `1`-or-absent boolean idiom cannot be UN-set over this wire;
//         op:delete removes a whole particle, nothing removes one key).  And a loc that is too
//          NARROW makes two different things silently become one.
//
// WHAT THIS REPLACES, and why the replacement is not a refactor.  The old Repli_loc_keys took the
//  mainkey plus a following key if that key was SPELLED one of id|name|seq|pier|kind.  That list
//   covers the HOLDINGS Ra mints and covers NONE of the referring particles — `of`, the codebase's
//    documented many:1 join key (CLAUDE.md: "%Spin,of:X / %Like,of:X … many events per track"), was
//     never on it, nor `with`, `by`, `key`, `wish`, `page`, `pub`.  So the wire could address what a
//      peer HAS and could not address any statement a peer MADE about it: every %Spin in a friend's
//       %Jam ledger upserted onto the first, and the mirror's Jam_tally read {spins:1} forever no
//        matter how many tracks played.  Invisible because every Book mints exactly one of each.
//   It had already been hand-patched SEVEN times in production (.c.repli_loc at Ra.g, Heist.g ×4,
//    Radio.g, each with a comment describing the disaster it averts), and THREE of those want a
//     three-key loc the old helper structurally could not return — it only ever produced one or two.
//
// THE RULE: identity = the mainkey, PLUS every listed key that is actually PRESENT on this particle.
//  "Present" rather than "required" is what lets one entry cover a shape that varies:
//   - %Cloud carries `page` (a real coordinate) or `randomic` (the machine-draw marker §0.0 drops) —
//      one entry retires four separate hand-stamps.
//   - %Rummage's loc was CONDITIONAL in code (`want ? [Rummage,want,pier] : [Rummage,seed,pier]`);
//      listing all three subsumes the branch, because a Rummage wears one of want|seed and a pier.
//   - %Stream is POLYSEMOUS and honestly declared so — see the note on its row.
//
// THE FALLBACK for an unlisted mainkey is ALL of its keys, which SPLITS rather than merges.  That is
//  deliberate and it matches the receiver's own default (Repli_merge: `loc` absent ⇒ locKeys = every
//   key) — the protocol was already fail-CLOSED and it was this helper that turned the safe default
//    into an unsafe one.  A too-wide loc mints a new row where it should have updated one: churn,
//     visible in a snap, recoverable.  A too-narrow loc loses data silently.  Wide is the safe way to
//      be wrong.  The console warn fires once per unknown mainkey so the table gap announces itself
//       instead of hiding for a month, which is exactly how the last four instances got in.
Repli_identity_keys(mainkey):
    let T = {
        // ── holdings: what a peer HAS.  These were already right under the old heuristic. ──
        // %Card is TWO things wearing one mainkey by design (both are 1:1 references naming a track by
        //  `id`, the referring-particle rule): the Lineup's dial card on the world floor, which never
        //   crosses, and a heard Card in `%Mag:heard` (Heard.g), which never crosses either but DOES ride
        //    the account export.  `pub` is part of its identity — one Card per (id, holder) — so keying on
        //     `id` alone would merge two friends' Cards for the same track on a re-import.
        Record: ['id'], Card: ['id', 'pub'], ask: ['id'],
        Preview: ['seq'], Original: ['seq'], Lossy: ['seq'],
        // %Blob is keyed by (id, GRADE) at its mint — `home.oai({Blob:1, id, grade:'ogg128'})`
        //  (Orig.g:261).  The old heuristic stopped at ['Blob','id'], so a SECOND export grade of the
        //   same track would have upserted onto the first.  Latent, not yet fired: one grade exists.
        Blob: ['id', 'grade'],
        // ── the Musu shelves.  Each is `home.oai({<name>:1, pub})` via Ra_home_shelf, so `pub` is
        //  half its identity — one per (home, name) today, which is why nothing has bitten. ──
        stock: ['pub'], shop: ['pub'], bay: ['pub'], radiostocking: ['pub'], the: ['pub'],
        // %Stream is ONE thing again (the owner, 2026-08-05: "it's obviously not a %Stream"):
        //  `Stream,seq,cid` — one opus packet, a MEMBER, many per Record (minted Ra.g).  The
        //   Float32-page fill counter that squatted under this mainkey is now %Fill (below).
        Stream: ['seq'],
        // %Prehead — the head run's chunks (Ra_head_ensure mints `rec.oai({Prehead:1, hseq})`), one
        //  per head segment, many per Record — the same shape %Stream wears one row up.  Crossed the
        //   wire unlisted the night the head serve went live (2026-08-13, the sink's console:
        //    "no identity declared for mainkey %Prehead … falling back to ALL keys, which SPLITS"),
        //     so every re-offer minted a fresh copy of every head chunk at the mirror.
        Prehead: ['hseq'],
        // %Fill — the Float32-page path's fill counter, one per Record (minted Crate.g's
        //  transcode-begin + the Book stocks; sent hand-built in Repli_serve_want, which is why
        //   this row is belt-and-braces).  Named for what it is: the fill state of a pour of
        //    samples.  Destined to home under %PCM when the disk-becomes-a-Mag restructure lands.
        Fill: ['name'],
        // ── the publication: Mag > Cloud > Card/Record ──
        // %Mag has NO identity key yet — every mag crosses as pattern {Mag:<name>}, so two Piers'
        //  collections stay apart only by the container they land in.  §0.1 item 2 ruled the key
        //   (`Mag,pub`, pub = the prepub of the Pier who serves it).  **This row becomes ['pub'] in
        //    the same change that MINTS the key, never before** — a loc naming a key the line does
        //     not carry patterns on `undefined` and would mint a fresh mag every frame.  When it is
        //      minted, the row also degrades safely by PRESENCE: the local-UI `%Mag:'Lineup'` on the
        //       world floor (Radio.g) carries no pub and keeps loc ['Mag'], which is right — it
        //        never crosses.  Cost of landing it, measured 2026-08-05: 21 Books / ~250 fixture
        //         snaps re-record.  See Ra_mag_shuffle and Mag_v1_handover.md next-move step 3.
        Mag: [],
        Cloud: ['page', 'randomic'],
        // ── the referring particles: what a peer SAYS.  `of` is the many:1 pointer. ──
        //  (%Spin/%Like/%Grab/%Jam were here until 2026-09-04 — the whole Jam ledger went with Jam.g.)
        Caperlet: ['of', 'pier'], Rummage: ['want', 'seed', 'pier'],
        Caper: ['at', 'wish', 'hid'], Renamed: ['key', 'from'],
        // %Reco is keyed by WHO recommended — `rec.oai({Reco:1, by})` (this file, Repli_reco_*).
        //  Read it off the mint, not off the Books: two Books do `rec.o({Reco:1})[0]`, which reads
        //   like a 1:1 and is only "the first one".  Inferring ['Reco'] from that would have shipped
        //    a fresh instance of the very bug this table exists to kill — two people recommending
        //     one track, merged into one row on arrival.
        Reco: ['by'],
    }
    return T[mainkey] || null

// Repli_loc_for — resolve one particle's loc: an explicit .c.repli_loc wins (it can narrow OR widen),
//  else the table, else every key with a one-shot warn.  `keys` is the particle's stringy sc keys in
//   order, so keys[0] is the mainkey.
Repli_loc_for(node, keys):
    if (node && node.c && node.c.repli_loc) return node.c.repli_loc
    if (!keys.length) return []
    let listed = this.Repli_identity_keys(keys[0])
    if (listed) return [keys[0]].concat(listed.filter((k) => keys.includes(k)))
    let seen = (this.c.repli_unknown_mk = this.c.repli_unknown_mk || {})
    if (!seen[keys[0]]) {
        seen[keys[0]] = 1
        console.log(`🛰☠ repli: no identity declared for mainkey %${keys[0]} (keys: ${keys.join(',')}) — falling back to ALL keys, which SPLITS. Add a row to Repli_identity_keys.`)
    }
    return keys.slice()

// Repli_loc_shadow — the sent-shadow loc: compare this particle's stringies against what was last
//  sent (.c.repli_sent_sc, runtime-only), refresh the shadow, and derive loc.  No shadow (first
//   send, or a reload — .c never persists) ⇒ all keys, fail-closed: worst case a stale mirror row
//    splits into a visible twin, never a silent merge.  Everything unchanged ⇒ all keys (they all
//     still match the mirror).  Something changed ⇒ the UNCHANGED keys are the pattern; if nothing
//      held still it is not the same thing any more — all keys, let it split.
Repli_loc_shadow(node, stringies):
    let keys = Object.keys(stringies)
    let shadow = node.c && node.c.repli_sent_sc
    node.c.repli_sent_sc = { ...stringies }
    if (!shadow) return keys
    let same = keys.filter((k) => shadow[k] === stringies[k])
    if (!same.length || same.length === keys.length) return keys
    return same

// Repli_is_binary — an .sc value that is raw bytes.  The chunk-particle principle (owner 2026-07-10:
//  WHAT SNAPS REPLICATES): a transport chunk is a REAL child particle whose bytes ride an .sc value —
//   the snap encoder mutes it to a ~12-byte description ("Uint8Array()", objecties.ref), so presence
//    stays on the observable plane while the weight stays off it.  NOTE the STORAGE/toc encoder is a
//     different animal — an object .sc value is FATAL there, so a subtree carrying sc-bufs must never
//      ride a Waft toc-persist; its disk home is its own binary format (Ra's .jam).
Repli_is_binary(v):
    if (typeof Uint8Array !== 'undefined' && v instanceof Uint8Array) return true
    if (typeof ArrayBuffer !== 'undefined' && v instanceof ArrayBuffer) return true
    return false

// Repli_chunk_bytes — the (single) binary .sc value of a chunk particle, or null.  One buffer per
//  particle is the model (a chunk IS its bytes); a second binary key would silently lose — keep one.
Repli_chunk_bytes(node):
    let sc = node.sc || {}
    for (const k of Object.keys(sc)) {
        if (this.Repli_is_binary(sc[k])) return sc[k]
    }
    return null

// Repli_chunk_at — the chunk particle at seq s under a Record, ANY mainkey (%Preview and %Stream share
//  ONE seq space across the boundary), located by its seq value.  seq rides as a STRING everywhere (mint
//   and query both) so a literal query never trips the {k:1} presence wildcard.  Presence of the particle
//    WITH its bytes IS fill state — there is no have= counter to keep honest.
Repli_chunk_at(rec, s):
    for (const c of rec.o({ seq: '' + s })) {
        if (this.Repli_chunk_bytes(c) != null) return c
    }
    return null

// Repli_head_at — the HEAD run's twin of Repli_chunk_at, on `hseq`.  A separate key rather than a
//  mainkey test because both of these walks are deliberately mainkey-blind (%Preview and %Stream
//   share one seq space), so the head could not have used `seq` without colliding with the offer's
//    chunks 0..pv_off-1 and quietly serving the wrong audio for them.
Repli_head_at(rec, s):
    for (const c of rec.o({ hseq: '' + s })) {
        if (this.Repli_chunk_bytes(c) != null) return c
    }
    return null

// Repli_serve_head — serve %Prehead pages: source segments [0, pv_off), the run that lets a listener
//  open a track at the BEGINNING of the song rather than at the offer's mid-track cut point.
//  ONLY THE HOLDER CAN MAKE THESE.  The head is encoded from the source file, so a mirror can never
//   produce its own — which is exactly why it has to cross the wire, and why this function ensures
//    before it serves: the asker's want IS the trigger for the encode, the same way a want past the
//     preview triggers Ra_transcode_ensure.  Optional-by-typeof like every other Ra call in this
//      file (Repli never imports Ra; a world with no Ra is unchanged).
//  PARKS rather than fails when the run is not made yet — the encode is seconds of ffmpeg/WebCodecs
//   and Repli_serve_parked already exists to answer a want once the frontier passes.  A miss here
//    would have the sink re-asking on the ladder forever for something that was merely not ready.
async Repli_serve_head(w, pier, h, rec):
    let off = +(rec.sc.pv_off || 0)
    if (!(off > 0)) { this.Repli_serve_miss(w, h, 'no cut point — the offer already starts at the song'); return }
    if (typeof this.Ra_head_ensure === 'function' && !this.Ra_head_whole(rec)) {
        // A PIER IS WAITING ON THIS HEAD RIGHT NOW — stamp the demand so Ra_pcm_admit can rank it
        //  above background work (the lead pass building buffer for tracks already playing).  Measured
        //   2026-08-13: two busy continuations held ~296MB, the listener dialled a fresh track, and its
        //    134MB head decode was refused every beat for minutes (296+134 > cap 384) — the sink ran
        //     off the tape against a source that was healthy but too polite to interrupt itself.
        rec.c.head_asked_ts = Date.now()
        // KICKED, NEVER AWAITED (2026-08-13, the 68s-mutex audit).  This await was the off-the-tape:
        //  Repli_serve_want runs inside the inbound drain's single post_do — ONE beliefs-mutex hold for
        //   the whole ws batch — and Ra_head_ensure feeds a whole head (measured off=234 ⇒ 468s of audio)
        //    through WebCodecs synchronously.  Nine heads in one window summed to a 68-SECOND mutex hold:
        //     radio drive, share beat, and the pcm sweep (the only memory bound) all frozen behind it,
        //      held climbing to 4GB.  The miss path below already returns-and-lets-the-ladder-retry; the
        //       encode losing its awaiter changes nothing the sink can observe except that the tab lives.
        //  `1` = asked: made on demand even with background heads off (Ra_heads_on) — the listener asks only for its next track.
        this.Ra_head_ensure(w, rec, 1).catch((er) => 0)
    }
    let from = +(h.from_idx || 0)
    if (from >= off) return
    let PAGE = +(w.c.repli_page || 2)
    let end = Math.min(from + PAGE, off)
    let s = from
    let miss = 0
    while (s < end) {
        if (!this.Repli_head_at(rec, s)) miss = miss + 1
        s = s + 1
    }
    // NOT PARKED, deliberately, and this is the one place the head departs from the chunk path.
    //  Repli_serve_parked gates its retry on `Repli_page_ready` — the OFFER's seq space — which for
    //   from_idx 0 is ready the moment the preview exists.  A parked head want would therefore be
    //    unparked immediately, find its run still un-encoded, and park again: a spin that climbs the
    //     `waiting` count without ever making progress (measured: waiting=6,7,8 in consecutive marks).
    //  The sink re-asks on its own 4s ladder, so silence here costs one ladder step and the encode
    //   kicked above gets its time.  Dispatch is safe either way — serve_parked passes `stream`
    //    through, so a parked head could never have been answered with offer chunks — but a retry
    //     gated on the wrong readiness is still the wrong retry.
    if (miss) {
        this.Radio_trace(null, { ev: 'head-serve-wait', id: String(rec.sc.id || '').slice(0, 8), at: from, miss: miss, off: off })
        return
    }
    let out = []
    let bufmap = { list: [], tx: pier }
    out.push(this.enL({ d: 0, stringies: { Record: 1, id: rec.sc.id }, objecties: { loc: ['Record', 'id'] } }))
    s = from
    while (s < end) {
        this.Repli_lines_of(this.Repli_head_at(rec, s), 1, out, bufmap)
        s = s + 1
    }
    await this.Repli_send_lines(w, pier, h.to, h.from, out.join('\n'), bufmap)

// Repli_lines_of — recurse a subtree, one enL line per particle.  objecties.loc names the locatory keys;
//  objecties.op carries a non-default change intent (dupe|delete) off .c.repli_op.  TWO buffer-leaf forms:
//   bytes staged on .c.page_bytes (the Float32-page path — MusuReplica/MusuReco's PCM chunks), and a binary
//    .sc value (the chunk-particle path — the bytes ARE a scalar child, objecties.bufk names the key the
//     far side restores them to).  Either way the particle gets objecties.buffer=<fresh per-Pier id> and its
//      bytes register in bufmap.list to ride as a page frame.  (bufmap.tx.c.bufseq mints the unique ids.)
//   opts.husk: an OFFER is the catalog card, not the payload — skip children that carry a binary .sc value
//    (their bytes cross only when WANTED; a mirror chunk minted bufless would lie to presence-is-fill-state).
Repli_lines_of(node, d, out, bufmap, opts):
    let sc = node.sc || {}
    let keys = Object.keys(sc)
    let stringies = {}
    let bufk = null
    for (const k of keys) {
        if (this.Repli_is_binary(sc[k])) {
            if (!bufk) bufk = k
            continue
        }
        stringies[k] = sc[k]
    }
    let objecties = {}
    objecties.loc = this.Repli_loc_for(node, Object.keys(stringies))
    // THE SEEM EXPERIMENT (the owner 2026-08-05: identity OBSERVED, not declared — "I want the Seem
    //  that tracks the Repli to notice there's no big deal most of the time, and set op and or loc
    //   when things are complicated").  With opts.shadow_loc, loc derives from a per-particle
    //    sent-shadow instead of the table: an unchanged line patterns on ALL keys (self-matching
    //     resend — it lands on its own last transmission); a changed line patterns on the keys that
    //      did NOT change (identity is what holds still — the sender is the sole writer, so the
    //       mirror's copy equals the shadow).  No table, no stamps, no schema.  Gated to the
    //        RepliShadow Book until ruled; see Mag_todo §0.2e.
    if (opts && opts.shadow_loc) objecties.loc = this.Repli_loc_shadow(node, stringies)
    if (node.c && node.c.repli_op) objecties.op = node.c.repli_op
    if (bufk) {
        let id = (bufmap.tx.c.bufseq = (bufmap.tx.c.bufseq || 0) + 1)
        objecties.buffer = id
        objecties.bufk = bufk
        let v = sc[bufk]
        bufmap.list.push({ id: id, bytes: (v instanceof Uint8Array) ? v : new Uint8Array(v) })
    }
    if (node.c && node.c.page_bytes) {
        let id = (bufmap.tx.c.bufseq = (bufmap.tx.c.bufseq || 0) + 1)
        objecties.buffer = id
        bufmap.list.push({ id: id, bytes: node.c.page_bytes })
        node.c.page_bytes = null
    }
    out.push(this.enL({ d: d, stringies: stringies, objecties: objecties }))
    for (const child of node.o()) {
        if (opts && opts.husk && this.Repli_chunk_bytes(child) != null) continue
        // LOCAL FURNITURE never crosses: a child wearing .c.repli_skip (an export %Blob and its
        //  path, device-local scaffolding) is the sender's own business, whatever fragment its
        //   holder rides in — the Mag fragment made pages cross whole, so page-homed locals opt out.
        if (child.c && child.c.repli_skip) continue
        this.Repli_lines_of(child, d + 1, out, bufmap, opts)
    }
    return out

// Repli_fragment — the whole fragment for a node: { text, bufmap }.  `tx` is the sending Pier (its bufseq
//  mints buffer ids).  opts passes through to Repli_lines_of (husk: skip buffer-leaf children).
Repli_fragment(node, tx, opts):
    let out = []
    let bufmap = { list: [], tx: tx }
    this.Repli_lines_of(node, 0, out, bufmap, opts)
    return { text: out.join('\n'), bufmap: bufmap }

// ─── decode: MERGE an enWaft-shaped fragment into a mirror tree (streamy upsert, not a snapshot) ───
// Repli_merge — parse the lines; at each depth find the parent on a small stack; for each line split its
//  stringies into a locatory `pattern` (objecties.loc) and merge `props` (the rest), then UPSERT: locate by
//   pattern under parent → mutate with props if found, else create; objecties.op overrides (dupe = always
//    create; delete = locate + remove).  Surface objecties.buffer as .c.await_buffer for the page reconciler.
//     Returns the touched mirror particles.
async Repli_merge(mirrorTop, text):
    let lines = (text || '').split('\n')
    let stack = [{ d: -1, c: mirrorTop }]
    let touched = []
    for (const raw of lines) {
        if (!raw.trim()) continue
        let parsed = this.deL(raw)
        if (!parsed) continue
        while (stack.length > 1 && stack[stack.length - 1].d >= parsed.d) stack.pop()
        let parent = stack[stack.length - 1].c
        let sc = parsed.stringies || {}
        let objs = parsed.objecties || {}
        let keys = Object.keys(sc)
        if (!keys.length) continue
        let locKeys = Array.isArray(objs.loc) ? objs.loc : keys
        let pattern = {}
        let props = {}
        for (const k of keys) {
            let isloc = locKeys.includes(k)
            if (isloc) pattern[k] = sc[k]
            if (!isloc) props[k] = sc[k]
        }
        let op = objs.op
        if (op === 'delete') {
            // rm is DIRECT-CHILD-ONLY, but a mirror %Record may sit paged under %Mag/%Cloud (the
            //  wire cut) — locate through the census and remove from its true holder, so a retire
            //   reaches a paged card exactly as it reached a flat one.
            let hit = parent.o(pattern)[0]
            if (!hit && this.Ra_is_holding_sc(pattern) && typeof this.Ra_rec_find === 'function') hit = this.Ra_rec_find(parent, pattern)
            if (hit) await ((hit.c && hit.c.up) || parent).rm(pattern)
            continue
        }
        let c = null
        let census = null
        if (op === 'dupe') {
            c = parent.i({ ...pattern, ...props })
        } else {
            let found = parent.o(pattern)[0]
            // ONE TRUE RECORD: a lean page fragment names its %Record at depth 0, but the wire cut
            //  homes a mirror record under %Mag/%Cloud — locate through the census before minting,
            //   so pulled chunks land under the paged head itself, never a flat way-station twin.
            if (!found && this.Ra_is_holding_sc(pattern) && typeof this.Ra_rec_find === 'function') {
                census = this.Ra_rec_find(parent, pattern)
                // ESCALATE TO THE WHOLE CRATE (2026-08-07).  The census above searches only the
                //  ARRIVING parent — the %Cloud this frame happens to name — so it answers "is this
                //   record on this page?" when the ruling it enforces is "there is only one of
                //    anything ON THIS SHELF" (Ra_rec_home, the landing-Mag ruling).  The sender's own
                //     shelf CHURNS: the tour drops and re-stocks tracks, and Ra_mag_page always lands a
                //      re-stocked one on the LAST page — so a track that crossed on page 1 crosses again
                //       later on page 8, misses the page-local census, and mints a TWIN.  Measured live
                //        on Righto 2026-08-07: 65 records over 53 distinct ids across 11 pages —
                //         a14602e5 on pages 1 AND 8, dc8eac48 on 1 AND 9 — and the twins are exactly the
                //          ids the source then answers `serve-miss ... materialise gone` for, forever,
                //           because the sink re-asks a holding the source has long since re-paged.
                //  mirrorTop is the crate root (Repli_mirror_lib's stock shelf), so this is the same
                //   shelf-wide question Ra_rec_home asks locally — one door, one answer, both sides.
                //  The found record STAYS WHERE IT SITS rather than moving to the named page: paging is
                //   a listening ramp, not identity (Ra_recs walks Mag** regardless), and tearing a head
                //    out from under its landed chunks to satisfy a page number would cost real bytes.
                if (!census && mirrorTop && mirrorTop !== parent) census = this.Ra_rec_find(mirrorTop, pattern)
                found = census
            }
            if (found) {
                c = found
                for (const k of Object.keys(props)) {
                    if (c.sc[k] !== props[k]) c.sc[k] = props[k]
                }
            } else {
                c = parent.i({ ...pattern, ...props })
            }
        }
        // a census-found head keeps its true holder — restamping up here would tear it out of its page.
        if (!census) c.c.up = parent
        if (objs.buffer != null) {
            c.c.await_buffer = objs.buffer
            if (objs.bufk) c.c.await_bufk = objs.bufk
        }
        c.bump()
        stack.push({ d: parsed.d, c: c })
        touched.push(c)
    }
    return touched

// ─── buffer pages: Float32 chunks ⇄ bytes (mirrors Musu_chunk_bytes / Musu_bytes_pcm, for a range) ───
// Repli_pack_chunks — a contiguous run of Float32 chunks [from,end) → one Uint8Array page.
Repli_pack_chunks(chunks, from, end):
    let total = 0
    let i = from
    while (i < end) { total = total + chunks[i].length; i = i + 1 }
    let out = new Uint8Array(total * 4)
    let off = 0
    i = from
    while (i < end) {
        out.set(new Uint8Array(chunks[i].buffer, chunks[i].byteOffset, chunks[i].length * 4), off)
        off = off + chunks[i].length * 4
        i = i + 1
    }
    return out

// Repli_unpack_page — a page's bytes back to one Float32Array (aligned copy, byteOffset-safe).
//  RAGGED PAGES RETURN null, THEY DO NOT THROW (2026-08-08).  A Float32Array view demands a byte
//   length that is a multiple of 4, and a truncated|damaged page is not — so this threw straight out
//    of the recv handler, which the wire layer reports as `unemit NOT acked … handler-threw — byte
//     length of Float32Array should be a multiple of 4` and which STRANDS THE SENDER'S EMIT.  The
//      sender's own comfort ("self-heals via the app-layer re-ask") is false in that state: the
//       re-ask lands on the same ragged bytes and throws again, which is the re-ask storm in the
//        2026-08-08 log.  A null here is honest — the caller treats it exactly like the cid breach
//         below: refuse the bytes, leave the chunk UNFILLED, and let the want stand so the NEXT ask
//          can actually succeed.  Never round the length down to a multiple of 4: that would decode
//           a damaged page as if it were sound, and presence is fill state on this path.
Repli_unpack_page(bytes):
    if (bytes.length % 4 !== 0) return null
    let u8 = new Uint8Array(bytes.length)
    u8.set(bytes)
    return new Float32Array(u8.buffer)

// ─── sender (Pier A) ───
// Repli_send_lines — emit a repli_lines frame (the enWaft text as the sha256-verified body) plus one
//  repli_page frame per buffer the fragment referenced (objecties.buffer=id ↔ header.bufferid=id).  The pages
//   follow the lines immediately — they should arrive together (the receiver's awaitbuf warns if they don't).
async Repli_send_lines(w, tx, from, to, text, bufmap):
    let body = new TextEncoder().encode(text)
    let bh = await this.Peeroleum_body_digest(body)
    let seq = this.Pier_next_seq(tx)
    this.Peeroleum_send(w, { header: { type: 'repli_lines', from: from, to: to, seq: seq, body_hash: bh, body_len: body.length }, buffer: body })
    let txb = body.length
    for (const page of (bufmap.list || [])) {
        let ph = await this.Peeroleum_body_digest(page.bytes)
        let pseq = this.Pier_next_seq(tx)
        this.Peeroleum_send(w, { header: { type: 'repli_page', from: from, to: to, seq: pseq, bufferid: page.id, body_hash: ph, body_len: page.bytes.length }, buffer: page.bytes })
        txb = txb + page.bytes.length
    }
    this.Repli_meter(w, 'tx', 1 + (bufmap.list || []).length, txb)

// Repli_allowed — the consent hook as a question (racast_allow generalised — the Keep's seam, §9.7).
//  Open only when no predicate is wired (a bare demo); otherwise exactly what w.c.repli_allow answers
//   for that peer.  Asked at EVERY leg, cached nowhere — a grant revoked between two wants shuts the
//    second one.  The Book wires a Swarm_pier_live lookup in; Repli never imports Swarm.
//  `at` names the SERVING side (its prepub — frame.header.to at a serve, `from` at an offer): a
//   multi-caster world holds one hook that must answer per-relationship (Uno's grant for the listener
//    is not Duo's), so the question carries WHO is being asked, not only who asks.  Single-pair hooks
//     ignore the extra argument unchanged.
Repli_allowed(w, peer, at):
    if (!w.c.repli_allow) return true
    return !!w.c.repli_allow(peer, at)

// Repli_register_caster — enroll one serving Pier with the library it casts FROM (multi-caster worlds;
//  the single-pair w.c.tx + w.c.repli_src wiring stays the legacy default).  All runtime refs on .c —
//   never snapped, never encoded.
Repli_register_caster(w, pier, lib):
    pier.c.repli_src = lib
    w.c.repli_casters = w.c.repli_casters || []
    if (!w.c.repli_casters.includes(pier)) w.c.repli_casters.push(pier)

// Repli_register_rx — enroll one receiving Pier (the mirror side of one wire).  A listener chasing N
//  sources holds N rx Piers, all landing into the ONE mirror library (w.c.repli_mirror_pier).
Repli_register_rx(w, pier):
    pier.c.repli_rx = 1

// Repli_src_for — the library an arriving Pier serves from: its registration, else the legacy
//  single-pair pair (pier IS w.c.tx ⇒ w.c.repli_src).  null = this Pier serves nothing — the same
//   silence the old `pier !== w.c.tx` guard bought, kept so a want landing at a listener stays unanswered.
Repli_src_for(w, pier):
    if (pier && pier.c.repli_src) return pier.c.repli_src
    if (pier && w.c.tx === pier) return w.c.repli_src
    return null

// Repli_rx_ok — is this Pier a registered receiving end (or the legacy w.c.rx)?  The recv guards ask it.
Repli_rx_ok(w, pier):
    if (pier === w.c.rx) return true
    return !!(pier && pier.c.repli_rx)

// Repli_offer — communicate about a Record: ship its HUSK (the head + non-buffer children) as a
//  repli_lines frame.  husk:1 skips chunk particles — their bytes cross only when WANTED, so a catalog
//   card stays a card however much stock stands behind it.  CONSENT-GATED: a peer the hook refuses gets
//    no card at all.  Returns did-it-cross (a revoke probe counts the falses).
async Repli_offer(w, tx, from, to, rec):
    if (!this.Repli_allowed(w, to, from)) return false
    // the same offline gate as Swarm_deliver (2026-09-11): a standing publish re-offered the Mag
    //  (repli_lines) to two long-gone peers every change, dropped at the relay.  null (unknown) sends.
    if (typeof this.Presence_offline === 'function' && this.Presence_offline(String(to))) return false
    let frag = this.Repli_fragment(rec, tx, { husk: 1 })
    await this.Repli_send_lines(w, tx, from, to, frag.text, frag.bufmap)
    return true

// Repli_retire — un-communicate about a Record: one op:delete line locates it at the mirror and removes it.
//  The goner twin of Repli_offer — a withdrawal crosses the wire the same way an offer did.
async Repli_retire(w, tx, from, to, id):
    let line = this.enL({ d: 0, stringies: { Record: 1, id: id }, objecties: { loc: ['Record', 'id'], op: 'delete' } })
    await this.Repli_send_lines(w, tx, from, to, line, { list: [] })

// Repli_retire_flush — drain a shelf's goner ledger (`shelf.c.retire_due`, stamped where records are
//  dropped — the tour whittle first, Radio.g) to EVERY registered caster.  This is the live wiring the
//   goner-diff never had: Repli_retire existed and its receive side handles paged mirrors, but until
//    2026-08-08 nothing in the live app ever called it — sources silently retired records and every
//     friend's mirror went stale (§3.9, the symmetric `no record for id` storm).
//  Drains BEFORE sending (a throw mid-flush loses that batch's tells rather than re-sending forever —
//   the 60s re-offer floor cannot resurrect a deleted record, and a stale mirror is exactly what we
//    already had, so the failure mode is bounded by the status quo).  One line per id per caster; the
//     tour drops ~1 record/90s, so this is noise-level wire.
async Repli_retire_flush(w, from, shelf):
    let due = shelf && shelf.c && shelf.c.retire_due
    if (!due || !due.length) return 0
    shelf.c.retire_due = []
    let piers = []
    for (const p of (w.c.repli_casters || [])) piers.push(p)
    if (w.c.tx && !piers.includes(w.c.tx)) piers.push(w.c.tx)
    let sent = 0
    for (const id of due) {
        for (const pier of piers) {
            let to = pier && pier.sc && pier.sc.pub
            if (!to) continue
            await this.Repli_retire(w, pier, from, String(to), String(id))
            sent = sent + 1
        }
        this.Radio_trace(null, { ev: 'retired', id: String(id).slice(0, 8), piers: piers.length })
    }
    return sent

// Repli_recommend — communicate about a Record WITH a word about it: the %Reco note is knowledge attached
//  to the Record (the C** around a Record IS the knowledge graph), so the ONE offer fragment carries the
//   thing and what's said about it together — record head + %Stream + %preview set + %Reco, all as lines.
//    THE GATE: a Pier may only recommend a Record it has STARTED (≥1 transcoded chunk serveable) — no
//     hyping music you cannot begin to stream.  Returns the %Reco, or null refused.  (Keep notes comma-
//      free: a comma tips encode_stringies into its JSON fallback — roundtrips fine but ugly in the snap.)
async Repli_recommend(w, tx, from, to, rec, note, by):
    if (!rec || !rec.c.chunks || !rec.c.chunks.length) return null
    let reco = rec.oai({ Reco: 1, by: by })
    reco.c.up = rec
    reco.sc.note = note
    reco.bump()
    await this.Repli_offer(w, tx, from, to, rec)
    return reco

// Repli_page_ready — can [from, from+PAGE) serve NOW?  Yes when the full page exists; a SHORT
//  page only at the true end of a COMPLETE record, so the stride stays aligned while the producer
//   runs and pipelined offsets never overlap.  TWO substrates: rec.c.chunks (the Float32 staging
//    array, promise on sc.nchunks — MusuReplica/MusuReco) and CHUNK PARTICLES (promise on sc.total;
//     particle presence IS the frontier — nothing to count, only to see).
Repli_page_ready(rec, from, PAGE):
    if (rec.c.chunks) {
        let chunks = rec.c.chunks
        let promised = +(rec.sc.nchunks || 0)
        let complete = chunks.length >= promised
        if (from >= chunks.length) return false
        if (!complete && (from + PAGE) > chunks.length) return false
        return true
    }
    let total = +(rec.sc.total || 0)
    if (!(total > 0) || from >= total) return false
    let end = Math.min(from + PAGE, total)
    let s = from
    while (s < end) {
        if (!this.Repli_chunk_at(rec, s)) return false
        s = s + 1
    }
    return true

// Repli_park_want — a want that outran the transcode frontier waits VISIBLY: a %parked_want under the
//  serving Pier (a plain particle, not a %req — there is nothing to pump; the transcoder's advance is the
//   event that serves it).  oai keeps a re-asked offset one particle; w.c.repli_parked counts fresh parks
//    for the witnesses.  from_idx rides as a string so a literal query never trips the {k:1} wildcard.
async Repli_park_want(w, pier, h):
    let p = pier.oai({ parked_want: 1, id: h.id, stream: h.stream, from_idx: '' + (+(h.from_idx || 0)) })
    p.c.up = pier
    // THE ASK IS THE LEASE (2026-08-14).  Every re-ask lands here (oai, same particle) — so this
    //  stamp, OUTSIDE the !counted latch below, is the proof someone still wants these bytes.
    //   Ra_transcode_pump culls a want whose lease has lapsed; see the cull there for the story.
    p.c.asked_at = Date.now()
    if (!p.c.counted) {
        p.c.counted = 1
        p.c.reply_to = h.from
        p.c.reply_from = h.to
        p.c.parked_at = Date.now()
        w.c.repli_parked = (w.c.repli_parked || 0) + 1
        // TRACE (2026-08-06, the human watching a live heist wedge at 254/255: "where it's rattling").
        //  The park is rung 2 of the source-side ladder and until now it was INVISIBLE off-tab: the world
        //   snap only carries the Story world, so a Pier's %parked_want children are unreachable from
        //    `runner_ask world`, and the only other tell (Ra's L3 bark) is a console.log nobody can read
        //     remotely. Mark it on the supply ring instead, where it gets a timestamp and an inter-mark
        //      delta for free. FIRST park only — this sits inside the !counted latch, so a re-asked
        //       offset marks once, not per want (the flood the throttles elsewhere exist to prevent).
        if (typeof this.Radio_trace === 'function') {
            this.Radio_trace(null, { ev: 'serve-park', id: String(h.id || '').slice(0, 8),
                                     off: +(h.from_idx || 0), waiting: +(w.c.repli_parked || 0) })
        }
    }
    // §5.3 (Backpressure_todo.md): tell the sink it's not lost — ECN semantics, "not lost, stop
    //  spending" — instead of leaving it to guess against an ambiguous 4s timeout. Ephemeral by the
    //   FRAME RELIABILITY POLICY (Peeroleum.g): it is the response to a self-re-asking want, so
    //    losing it costs nothing — the sink just falls back to the timer it already has. MUST ride
    //     Peeroleum_send's ephemeral set AND Tribunal's ambient log map (§9.1) or it re-creates the
    //      outbox melt / log flood those two lists exist to prevent.
    //  ANSWER EVERY RE-ASK, not just the first (the human 2026-08-06, a heist frozen at 120/137 with the
    //   source showing nothing going out).  This send used to sit INSIDE the !counted latch, so the second
    //    and every later ask for the same offset got total SILENCE — and silence is the one thing the sink
    //     cannot read: its park suspension is bounded (PARK_CEIL), so it expires, the sink re-asks, and the
    //      answer is nothing at all.  From the sink's side that is indistinguishable from a dead source, and
    //       it burns the backoff ladder to ×8 against a source that is working perfectly and just slow.  The
    //        latch was right to keep the COUNTER and the trace one-shot (that is the flood it exists to
    //         prevent); it was wrong to gate the reply.  Throttled instead, well under PARK_CEIL so a
    //          suspension always gets refreshed before it lapses.
    let PARK_REPLY_MS = (w.c.repli_park_reply_ms == null ? 2000 : +w.c.repli_park_reply_ms)
    let nowp = Date.now()
    if (nowp - (p.c.told_at || 0) > PARK_REPLY_MS) {
        p.c.told_at = nowp
        let seq = this.Pier_next_seq(pier)
        let body = new TextEncoder().encode('parked')
        let bh = await this.Peeroleum_body_digest(body)
        this.Peeroleum_send(w, { header: { type: 'repli_parked', from: h.to, to: h.from, id: h.id, stream: h.stream, from_idx: h.from_idx, seq: seq, body_hash: bh, body_len: body.length }, buffer: body })
    }

// Repli_recv_parked — the SINK hearing its want got parked, not lost: suspend the RTO for this
//  (id, offset) rather than let it burn re-ask budget against a source that has already answered.
//   w.c.ra_parked rides beside ra_want_ts/ra_wanted (Ra_pull_beat) — same key shape, cleared together
//    on rebirth (Swarm_note_era). The suspension is bounded (Ra_pull_beat's PARK_CEIL), not indefinite:
//     a park that never resolves (a dead transcoder) must still fall back to the ordinary re-ask.
Repli_recv_parked(w, frame):
    let h = frame.header
    if (h.id == null) return
    w.c.ra_parked = w.c.ra_parked || {}
    w.c.ra_parked[h.id + ':' + (+(h.from_idx || 0))] = Date.now()

// Repli_tell_miss — the MISS TRAVELS (2026-08-06).  Repli_serve_miss logs and traces on the SOURCE, and
//  its own comment concedes the shape of the problem: "if a sink stalls, look at the friend's console for
//   this".  The sink was told nothing, so an unservable want is indistinguishable from a merely slow one,
//    and the only repair was Heist's blind ladder — 3 unanswered asks at 4s apiece behind a 20s re-census
//     throttle.  Measured live after a reload: `heist-noprogress asked:12 landed:1 of:8 secs:46`, then
//      full-speed serving the instant the re-census landed.  Forty-five seconds of silence to carry one
//       fact the source knew immediately.
//  Exact twin of `repli_parked` above — same lane, same shape, opposite meaning.  PARKED says "found it,
//   waiting on bytes, keep your RTO suspended"; MISSED says "I cannot resolve this id at all, re-census
//    me".  They are the two halves of the only question a stalled sink has, and until now one half was
//     answered and the other was not.
//  Advisory and lossy BY DESIGN: dropping it costs nothing, the sink just falls back to the ladder it
//   already has.  Throttling is the caller's — Repli_serve_miss's existing 5s-per-id gate.
// `dead` (optional, 2026-09-10 — Radio_todo §0's "STILL NOT DONE", and Loose_ends #3).  A plain
//  `repli_missed` means "I cannot resolve this id — RE-CENSUS ME", which is the right answer when the
//   record is merely absent.  It is the WRONG answer for the case this flag names: the id resolves
//    perfectly and the BYTES cannot be made — an unreadable source file, a producer that has died.
//  A re-census there re-mints the identical id off the identical broken file and fails identically, so
//   the sink pays ~6min of census churn to arrive back where it started (the doc: *"FUTILE … would only
//    add ~6min of census churn until Heist_pull_giveup fires"*).
//  It is NOT `no_idspace` either: that says "this id was never mine", and here it plainly is. The three
//   negatives now read as one scale — **parked** (found it, bytes coming) · **missed** (can't resolve,
//    re-census) · **missed+dead** (resolved, unmakeable — stop asking, a census will not help) ·
//     **no_idspace** (never mine, stop forever).
//  Carried as a flag on the existing frame rather than a fourth type, deliberately: an older sink
//   ignores the flag and behaves exactly as it does today (the retriable ladder), which is the same
//    lossy-by-design contract every tell on this lane already keeps.
async Repli_tell_miss(w, pier, h, dead):
    let seq = this.Pier_next_seq(pier)
    let body = new TextEncoder().encode(dead ? 'missed_dead' : 'missed')
    let bh = await this.Peeroleum_body_digest(body)
    this.Peeroleum_send(w, { header: { type: 'repli_missed', from: h.to, to: h.from, id: h.id, stream: h.stream, from_idx: h.from_idx, seq: seq, body_hash: bh, body_len: body.length, ...(dead ? { dead: 1 } : {}) }, buffer: body })

// Repli_tell_no_idspace — the TERMINAL NEGATIVE (Repli_idspace_todo §4).  `repli_missed` is a
//  retriable backoff: 60s window, consumed by Heist's told-miss census, wiped on rebirth — so an id
//   that can NEVER resolve here (a keep-id minted against another peer's disk, sha256(pub+base+path)
//    of a file this box does not hold) kept a want/missed loop alive for the life of both tabs
//     (the 7950f300→eed flood, ~40-145KB/s).  This frame says the stronger thing: "this id is not in
//      my id-space AT ALL — stop asking, and don't let a rebirth make you forget I said so."
//  Exact twin of tell_miss in shape and lane; advisory and lossy BY DESIGN (dropping it costs
//   nothing — the sink just stays on the missed ladder).  Throttled by the caller exactly like
//    tell_miss (Repli_serve_miss's 5s-per-id gate), so it adds no unbounded budget.
async Repli_tell_no_idspace(w, pier, h):
    let seq = this.Pier_next_seq(pier)
    let body = new TextEncoder().encode('no_idspace')
    let bh = await this.Peeroleum_body_digest(body)
    this.Peeroleum_send(w, { header: { type: 'repli_no_idspace', from: h.to, to: h.from, id: h.id, stream: h.stream, from_idx: h.from_idx, seq: seq, body_hash: bh, body_len: body.length }, buffer: body })

// Repli_recv_missed — the SINK hearing that the source cannot resolve this id.  Repli never imports
//  Heist (every Book and the plain radio run with no Heist at all), so this does not reach for the repair
//   itself — it drops a flag in the same `.c` neighbourhood as ra_parked, and Heist's pull beat reads it
//    to skip straight past the ask-count and throttle gates that exist only to GUESS at what this frame
//     states outright.  Guessing is what those gates were for; a fact retires them.
//  `dead:1` on the frame is the DISTINGUISHED disclaim (see Repli_tell_miss): the id resolved and the
//   bytes cannot be made.  Stamped in its own map, because it retires a different gate — `ra_missed`
//    means "re-census me", and a re-census is exactly the thing that cannot help here.  Kept BESIDE the
//     ordinary stamp rather than instead of it, so every existing reader keeps behaving as it does today
//      and only a reader that knows the stronger word acts on it.
Repli_recv_missed(w, frame):
    let h = frame.header
    if (h.id == null) return
    w.c.ra_missed = w.c.ra_missed || {}
    w.c.ra_missed[String(h.id)] = Date.now()
    if (h.dead) {
        w.c.ra_dead = w.c.ra_dead || {}
        w.c.ra_dead[String(h.id)] = Date.now()
        console.log(`◈☠ source disclaims id=${String(h.id).slice(0, 8)} — resolvable but unmakeable; a re-census will not help`)
    }

// Repli_missed_hot — "has the source recently told us, in as many words, that it does not have this?"
//  Until 2026-08-08 `ra_missed` had exactly ONE reader (Heist's pull beat) and the MUSIC path had none,
//   so every crate-walking want site re-asked a disclaimed id on its RTO ladder for the life of the tab.
//    Measured on the human's console: ~600 `repli_missed` frames in two minutes, both directions.
//  A BACKOFF, NEVER A BAN — a source can genuinely regain a record (a re-stock, a re-page, a rebirth),
//   so the entry SELF-EXPIRES: past the window the key is deleted and the next ask goes through. That
//    also keeps the map from growing without bound, which a permanent blacklist would not.
//  Deliberately does not touch `pcm_retry_at` or any try counter: being told "I don't have it" is a
//   FACT, not a failure, and conflating the two would make a recovered record pay a failure ladder.
Repli_missed_hot(w, id):
    let m = w.c.ra_missed
    if (!m || id == null) return 0
    let key = String(id)
    let at = +(m[key] || 0)
    if (!at) return 0
    // `?? `, NOT `|| ` — THE DIAL MUST BE SETTABLE TO ZERO.  `+(w.c.x || 60000)` silently ignores a
    //  configured 0 (it is falsy) and uses the default, so "no backoff at all" — the natural way to
    //   disable this gate, and the only way to exercise its expiry in a test without sleeping a
    //    minute — was unreachable. Caught by SupplyGuards.spec.ts on its FIRST run, which is a fair
    //     advert for the layer: nobody would ever have noticed from a console.
    //  The `|| DEFAULT` idiom is everywhere in this repo and is fine wherever 0 is meaningless (a
    //   count, a byte total). It is a bug wherever 0 is a legitimate SETTING. Check which you have.
    let hold = w.c.ra_missed_hold_ms == null ? 60000 : +w.c.ra_missed_hold_ms
    if (Date.now() - at < hold) return 1
    delete m[key]
    return 0

// Repli_recv_no_idspace — the SINK hearing the TERMINAL negative: this id is structurally not in the
//  source's id-space (Repli_idspace_todo §4b).  PERMANENT on purpose, three ways `ra_missed` is not:
//   · not time-expiring (no hold window — the id-space partition does not heal with time);
//   · not consumable (Heist's told-miss census dance must NOT eat it — a census re-materialises the
//      source's OWN disk and cannot mint an id that belongs to someone else's);
//   · not wiped on rebirth (Swarm_note_era spares it — the partition is per-peer, not per-era).
//  The ONE way back in is the source itself offering the id again (a holding Record landing from that
//   peer clears the entry in Repli_recv_lines) — meaning it now genuinely holds it.
Repli_recv_no_idspace(w, frame):
    let h = frame.header
    if (h.id == null) return
    w.c.ra_no_idspace = w.c.ra_no_idspace || {}
    w.c.ra_no_idspace[String(h.id)] = 1

// Repli_no_idspace_has — "has the source declared this id outside its id-space, terminally?"
//  The permanent twin of Repli_missed_hot: no window, no delete, no guess.  Every want site may gate
//   on it; Repli_want_next gates CENTRALLY (every pull path funnels through there), so the per-site
//    checks are wasted-work savers, not correctness.
Repli_no_idspace_has(w, id):
    let m = w.c.ra_no_idspace
    if (!m || id == null) return 0
    if (m[String(id)]) return 1
    return 0

// Repli_serve_parked — the transcoder advanced: every parked want whose page is NOW ready re-enters
//  Repli_serve_want with its remembered addressing, and the spent %parked_want goes; the rest keep
//   waiting.  Call after each Crate_transcode_release (the Book does; the app would hang it off the
//    encoder's progress).
async Repli_serve_parked(w, pier):
    if (!pier) return
    let PAGE = +(w.c.repli_page || 2)
    let lib = this.Repli_src_for(w, pier)
    // BURST BUDGET (Backpressure_todo §3.3 + the 2026-08-26 field note — the live 2050-unemit flood).  A
    //  transcode-frontier advance can make HUNDREDS of accumulated parked wants ready at once, and this loop
    //   served EVERY one in a single synchronous pass — an un-paced burst of repli_page straight into the
    //    sink's SERIAL inbox drain (sha256-verify + mint per frame, under the beliefs mutex), which is exactly
    //     the arrival rate the inbox backstop sheds at 2000.  This WAS the one ask/serve path with no budget
    //      (⚠ the sentence read "is" until 2026-09-10 — twelve lines above the `BUDGET` that fixed it. A
    //       comment describing the PROBLEM it was written about reads, later, as a description of the STATE):
    //      the sink's asks are already bounded (Ra_pull_beat INFLIGHT=2 × LEAD, Ra_restock_beat want<B), so a
    //       flood this deep can only come from the SOURCE dumping a backlog it accumulated while parked.  Cap
    //        the pages served per advance; the REST stay parked — still visible, re-served on the next release
    //         or self-healed by the sink's RTO re-ask — so a backlog DRIBBLES out instead of dumping.
    //  Book-invisible by construction: no Book parks anywhere near this many, so no fixture moves — a
    //   production-only ceiling, exactly like the inbox backstop it relieves (heaviest Book step books ~46).
    let BUDGET = +(w.c.repli_serve_parked_budget || 32)
    let served = 0
    for (const p of pier.o({ parked_want: 1 })) {
        if (served >= BUDGET) break
        let rec = this.Repli_find_record(w, p.sc.id, lib)
        if (!rec || !this.Repli_page_ready(rec, +(p.sc.from_idx), PAGE)) continue
        await this.Repli_serve_want(w, pier, { header: { id: p.sc.id, stream: p.sc.stream, from_idx: +(p.sc.from_idx), from: p.c.reply_to, to: p.c.reply_from } })
        served = served + 1
        w.c.repli_unparked = (w.c.repli_unparked || 0) + 1
        await pier.rm({ parked_want: 1, id: p.sc.id, from_idx: '' + (+(p.sc.from_idx)) })
    }

// Repli_find_record — locate a source Record by id: in the given library, or the legacy single-pair
//  w.c.repli_src when none is passed (a multi-caster caller resolves the shelf via Repli_src_for first).
Repli_find_record(w, id, lib):
    // HEIST folder census takes precedence (RaHeist, 2026-07-28): a rummage pull promised the ORIGINAL
    //  file bytes off the source's scratch RummageLib, but the route's caster serves the OPUS radio stock
    //   of the same id — search the (usually-empty) rummage libs FIRST so an id there is served original.
    //    Additive + safe: no rummage libs (every Book, the idle app) ⇒ byte-identical to the plain lookup.
    //     The libs are time-swept (Heist_keep_beat) so a served-original id can shadow the radio opus for
    //      at most the sweep window — bounded, and the seed the asker is streaming is excluded chooser-side.
    // ONE ID, TWO LIBS (2026-09-07, eed↔S live: repli_want ×35/10s unanswered, no miss, no park, serve.live
    //  empty).  The folder DESCRIBE lib holds the seed track as a chunkless husk under its keep-id, and a
    //   content-id want materialised the SAME keep-id into a fresh lib of its own (Heist_materialise_one's
    //    stocked branch, since fixed to land on the husk) — so the first-registered lib answered with the
    //     husk (total 0) and Repli_serve_chunks returned without a word while 18 full chunks sat one lib
    //      over.  Prefer a hit that carries a PROMISE (total > 0 — a released body still re-materialises
    //       through the park); fall back to the first bare husk only when no lib holds better.
    let husk = null
    for (const rl of (w.c.rummage_libs || [])) {
        for (const hk of this.Ra_holding_keys()) {
            let q = { id: id }
            q[hk] = 1
            let hit = this.Ra_rec_find(rl, q)
            if (!hit) continue
            if (+(hit.sc.total || 0) > 0) return hit
            if (!husk) husk = hit
        }
    }
    if (husk) return husk
    let l = lib || w.c.repli_src
    if (!l) return null
    // Ra_rec_find walks the Mag model (paged self stock) AND the flat shape (mirrors, Book srcs).
    //  Over the HOLDING SET (Ra_holding_keys — one key today, so byte-identical), not the spelled
    //   name: a served id must be findable whatever holding mainkey carries it.
    for (const hk of this.Ra_holding_keys()) {
        let q = { id: id }
        q[hk] = 1
        let hit = this.Ra_rec_find(l, q)
        if (hit) return hit
    }
    return null

// Repli_serve_miss — the SILENT-DEATH tell (the human 2026-07-29 "higher level Repli cursor moving info"): a
//  want we cannot serve USED to `return` with no trace, so the asker re-asks every 4s forever and the download
//   stalls with a QUIET console (exactly the landed_n=0 the Download_stall handover chases).  Surface it,
//    throttled per (id) so a re-asked hole logs ~once/5s, not per want.  Off-snap; no version bump.  This fires
//     on the SOURCE tab (whoever HOLDS the bytes) — if a sink stalls, look at the friend's console for this.
Repli_serve_miss(w, h, why):
    let id = h && h.id != null ? String(h.id) : '?'
    w.c.serve_miss_ts = w.c.serve_miss_ts || {}
    let nowms = Date.now()
    if (nowms - (w.c.serve_miss_ts[id] || 0) < 5000) return
    // PRUNE while we're here.  This throttle is keyed by RECORD ID, so unlike its siblings
    //  (land_warn_ts keyed by a fixed key set, reseq_warn_ts by frame type) its key space grows with
    //   every distinct track ever missed — a slow unbounded map on a long-lived w.  Entries older than
    //    the 5s window can never gate anything again, so drop them; the map stays the size of the
    //     active miss set instead of the session's whole history.
    for (const k of Object.keys(w.c.serve_miss_ts)) {
        if (nowms - w.c.serve_miss_ts[k] > 60000) delete w.c.serve_miss_ts[k]
    }
    // returns 1 when this miss PASSED the throttle — Repli_serve_want gates the repli_missed frame on
    //  it so the wire tell and the console line share one budget.
    w.c.serve_miss_ts[id] = nowms
    let from = h && h.from ? String(h.from).slice(0, 8) : '?'
    console.log(`◈✗ serve want id=${id.slice(0, 8)}@${+(h && h.from_idx || 0)} ← ${from} — ${why}`)
    // TRACE (2026-08-06): rung 1 of the source ladder — the want ARRIVED and could not be answered.
    //  Rides the same 5s-per-id throttle as the log above, so it costs one mark per stuck track per 5s.
    //   Distinguishing this from `serve-park` is the whole point: a MISS means the source cannot find the
    //    record at all (id-space or a swept lib), a PARK means it found it and is waiting on bytes. They
    //     look identical from the sink — both are simply silence — and they want opposite fixes.
    if (typeof this.Radio_trace === 'function') {
        this.Radio_trace(null, { ev: 'serve-miss', id: id.slice(0, 8), off: +(h && h.from_idx || 0),
                                 from: from, why: String(why || '').slice(0, 40) })
    }
    return 1

// Repli_land_warn — the SINK-side attach probe (the human 2026-07-29 "downloader says 0/13 ... can you figure
//  out why"): bytes arrive at the source's tx-meter rate but never STICK — a cid breach refuses them, or a page
//   lands with no awaiter — leaving the chunk UNFILLED, so held never climbs and the pull re-asks forever (the
//    re-serve storm the uploader melts under).  Both were silent; surface them, throttled per (key) ~once/5s.
Repli_land_warn(w, key, why):
    w.c.land_warn_ts = w.c.land_warn_ts || {}
    let nowms = Date.now()
    if (nowms - (w.c.land_warn_ts[key] || 0) < 5000) return
    w.c.land_warn_ts[key] = nowms
    console.log(`◈✗ land ${why}`)

// Repli_meter — the HIGHER-LEVEL Repli line (the human 2026-07-29 "say higher level things about Repli"): the
//  raw repli_page/repli_lines frames log one line per 32KB chunk and drown the console, so they are gated
//   (wire_verbose) and this coalesces them into ONE rollup per ~1.5s of activity — how much moved each way and
//    at what rate — the "cursor is turning, this fast" signal.  `dir` is 'rx'|'tx'; off-snap counter on w.c,
//     no version bump.  Silent when nothing flowed (only prints on real traffic).
Repli_meter(w, dir, frames, bytes):
    let nowms = Date.now()
    let m = w.c.repli_meter
    if (!m) { m = w.c.repli_meter = { rxf: 0, rxb: 0, txf: 0, txb: 0, since: nowms } }
    if (dir === 'rx') { m.rxf = m.rxf + frames; m.rxb = m.rxb + bytes } else { m.txf = m.txf + frames; m.txb = m.txb + bytes }
    // a cumulative, never-reset rx byte odometer (off-snap on .c) so a downstream reader can sample a DELTA over
    //  its own window — the live-flow dial (Heist pulling branch) reads this every 0.3s to jiggle with real
    //   packet arrival.  Cheap (one add per meter call), no bump; distinct from the 1.5s rollup counters above
    //    which reset each print.
    if (dir === 'rx') w.c.repli_rx_total = (w.c.repli_rx_total || 0) + bytes
    let dt = nowms - m.since
    if (dt < 1500) return
    if (m.rxf || m.txf) {
        let kb = (n) => Math.round(n / 1024)
        let rx_kbps = Math.round(m.rxb * 1000 / dt / 1024)
        let tx_kbps = Math.round(m.txb * 1000 / dt / 1024)
        // THE CONSOLE LINE ROLLS UP SLOWER ON A MUSIC PAGE (2026-11-13: 54 lines in 5 min on 855f): 10s there, 1.5s
        //  where Books run.  Its own accumulator, so the HUD below keeps its 1.5s rates.
        let say = m.say
        if (!say) { say = m.say = { rxf: 0, rxb: 0, txf: 0, txb: 0, since: m.since } }
        say.rxf = say.rxf + m.rxf; say.rxb = say.rxb + m.rxb; say.txf = say.txf + m.txf; say.txb = say.txb + m.txb
        let top = this.top_House ? this.top_House() : null
        let say_ms = (top && top.c && top.c.humdinger) ? 10000 : 1500
        let sdt = nowms - say.since
        if (sdt >= say_ms) {
            let skbps = Math.round((say.rxb + say.txb) * 1000 / sdt / 1024)
            console.log(`◈ Repli  rx ${say.rxf}p/${kb(say.rxb)}KB  tx ${say.txf}p/${kb(say.txb)}KB  ${skbps}KB/s`)
            m.say = { rxf: 0, rxb: 0, txf: 0, txb: 0, since: nowms }
        }
        // LIVE TRANSFER TELEMETRY (the human 2026-07-30 "more transfer visual feedback but I don't see any"):
        //  feed the shared xfer object the %Transfer glass HUD + `runner_ask world` both read — the rates and a
        //   rolling spark of rx.  All .c/runtime, no snap byte.
        let x = this.Repli_xfer_get()
        if (x) {
            x.ts = nowms; x.rx_kbps = rx_kbps; x.tx_kbps = tx_kbps
            x.spark.push(rx_kbps); if (x.spark.length > 32) x.spark.shift()
            // the §5.1 bulk-lane depth (Tribunal.g's port.send) — the first genuine congestion signal
            //  on the path we actually use, once control has its own lane: a non-zero queue here means
            //   the wire itself is the limit, not self-inflicted head-of-line. Read straight off the
            //    world particle Tribunal already stamps it on; §5.6's AIMD wants this as its RTO trigger.
            x.bulk_queued = +(w.c.relay_bulk_queued || 0)
            x.bulk_dropped = +(w.c.relay_bulk_dropped || 0)   // how far "sent" overcounts "arrived"
        }
    }
    m.rxf = 0; m.rxb = 0; m.txf = 0; m.txb = 0; m.since = nowms

// Repli_xfer_get — the shared LIVE transfer snapshot on the top House (top_House().c.xfer), find-or-create.
//  The one place the wire's motion is legible: rates + a rolling rx spark (Repli_meter), the active pulls
//   (Ra_pull_beat), the source's serves (Repli_serve_chunks), recent releases (Heist_release_rec), dropped
//    frames (Peeroleum_deliver's no-Pier path), and landing breaches (Heist_land — a byte gate failing on
//     the sink side, until 2026-07-30 silent). All runtime .c — never a snap byte. Read by the %Transfer
//      HUD face and surfaced in `runner_ask world`.
Repli_xfer_get():
    let top = this.top_House ? this.top_House() : null
    if (!top) return null
    if (!top.c.xfer) top.c.xfer = { ts: 0, rx_kbps: 0, tx_kbps: 0, spark: [], pulls: {}, serves: {}, freed: [], drops: 0, last_drop: '', drop_ts: 0, breaches: 0, last_breach: '', breach_ts: 0 }
    return top.c.xfer

// Repli_tally — HOW MUCH EACH FRIEND HAS HAD FROM ME (owner 2026-11-20: "start collecting quantity of listened, quantity
//  heisted").  Each count is taken where it is TRUE, so it cannot balloon:
//   heard   — the listener's own report that one of my tracks STARTED playing there (Stoker_listened, the
//              `listened` frame a sealed friend sends).  Not what I served: previews fetched ahead and skipped tracks
//               would count, and that over-counts (owner 2026-11-21).
//   played, secs — the listener's report that the track ENDED there after `secs` (Radio_open, at the next track).
//              `played` counts the ones that ran 30s or more (the early-skip "meh" is under 20s); `secs` sums them,
//               each capped at 20 minutes because it is wall time and a pause counts.  This is the real "listened".
//   stayed — SECONDS ON THE PAGE: the listener says "still here" every 20s while one of my tracks is up (Radio_hide_arm), so a page
//              killed without a pagehide still counted.  heard (tracks begun) − played (ran 30s+) ≈ skips; stayed is how long they stayed.
//   heisted — a Heist body served to its LAST chunk (Repli_serve_chunks): a whole track that left for their disk.
//  Each once per friend+track per DAY (the key carries the day — a daemon's page life is a week, and "once per life" stopped counting
//   a re-listen for good), so re-asks and repeat reports add nothing.
//  PER ACCOUNT, NOT ON IT: `.jamsend/account/<me>/tally.snap` beside the account's toc.snap (one
//   `Tally:<prepub>,heard:N,stayed:N,played:N,secs:N,heisted:N,last:<s>,since:<s>,friendly:<name>` line per friend; since and
//    friendly are copied off their %Pier at each write, so a reader needs no account toc beside it).  The toc.snap holds the key and is rewritten whole on
//    every change, so counts never ride it.  They sit on top.c and are read-add-written every 5 minutes; a restart
//     loses at most one window.  Only a humdinger counts (a music page or the daemon), so no Book's runner writes one.
Repli_tally(me, to, kind, id, secs):
    let top = this.top_House ? this.top_House() : null
    if (!top || !top.c.humdinger || !me || !to || !kind) return
    let t = top.c.tally || (top.c.tally = { add: {}, seen: {}, timer: 0 })
    let m = String(me).slice(0, 16)
    let k = String(to).slice(0, 16)
    if (m === k) return
    let day = Math.floor(Date.now() / 86400000)
    if (t.day !== day) { t.day = day; t.seen = {} }
    let once = kind + ':' + m + ':' + k + ':' + String(id || '')
    if (t.seen[once]) return
    t.seen[once] = 1
    let mine = t.add[m] || (t.add[m] = {})
    let r = mine[k] || (mine[k] = {})
    if (kind === 'stayed') {
        r.stayed = (r.stayed || 0) + Math.max(0, Math.min(30, Math.round(+secs || 0)))
    } else if (kind === 'played') {
        let s = Math.max(0, Math.min(1200, Math.round(+secs || 0)))
        r.secs = (r.secs || 0) + s
        if (s >= 30) r.played = (r.played || 0) + 1
    } else r[kind] = (r[kind] || 0) + 1
    r.last = Math.floor(Date.now() / 1000)
    if (!t.timer) t.timer = setTimeout(() => { t.timer = 0; this.Repli_tally_flush() }, 300000)

// Repli_tally_names — {<prepub>: {friendly, since}} off the station's Piers for account `me`, for the tally line.  The name is a
//  display copy: commas and line breaks out, so the line still parses.  No station (a Book, a bare daemon) ⇒ {}.
Repli_tally_names(me):
    let out = {}
    let top = this.top_House ? this.top_House() : null
    let sw = top ? top.o({ A: 'Clustation' })[0]?.o({ w: 'Swarm' })[0] : null
    if (!sw) return out
    for (const peering of sw.o({ Peering: 1 })) {
        if (me && peering.sc.name && String(peering.sc.name).slice(0, 16) !== String(me).slice(0, 16)) continue
        for (const p of peering.o({ Pier: 1 })) {
            let k = String(p.sc.pub || '').slice(0, 16)
            if (!k || out[k]) continue
            let friendly = String(p.sc.friendly || p.o({ Peering: 1 })[0]?.sc?.friendly || '').replace(/[,\n\r]+/g, ' ').trim()
            out[k] = { friendly: friendly, since: +p.sc.since || 0 }
        }
    }
    return out

// Repli_tally_flush — add this window's counts to each account's file and write it back.  No nav (a phone) keeps them.
async Repli_tally_flush():
    let top = this.top_House ? this.top_House() : null
    let t = top && top.c.tally
    if (!t || !Object.keys(t.add).length) return 0
    let nav = this.Crate_nav ? this.Crate_nav() : null
    if (!nav || !nav.read_file || !nav.write_file || nav.atime_async) return 0
    let wrote = 0
    for (const me of Object.keys(t.add)) {
        let add = t.add[me]
        delete t.add[me]
        let dir = APP_DATA_DIR + '/account/' + me
        let rows = {}
        let text = null
        try { text = await nav.read_file(dir, 'tally.snap') } catch (er) { text = null }
        const KEYS = ['heard', 'stayed', 'played', 'secs', 'heisted']
        let names = this.Repli_tally_names(me)
        for (const line of String(text || '').split('\n')) {
            let x = line.match(/^Tally:([0-9a-f]{16})((?:,[a-z]+:\d+)*)/)
            if (!x) continue
            let r = rows[x[1]] = {}
            for (const kv of x[2].split(',').slice(1)) { let [key, v] = kv.split(':'); r[key] = +v }
            let fm = line.match(/,friendly:(.*)$/)
            if (fm) { r.friendly = fm[1] }
        }
        for (const k of Object.keys(add)) {
            let r = rows[k] || (rows[k] = {})
            for (const key of KEYS) if (add[k][key]) r[key] = (r[key] || 0) + add[k][key]
            r.last = Math.max(r.last || 0, add[k].last || 0)
        }
        let out = Object.keys(rows).sort((p, q) => (rows[q].last || 0) - (rows[p].last || 0))
            .map(k => 'Tally:' + k + KEYS.map(key => ',' + key + ':' + (rows[k][key] || 0)).join('') + ',last:' + (rows[k].last || 0)
                + ((names[k] && names[k].since) || rows[k].since ? ',since:' + ((names[k] && names[k].since) || rows[k].since) : '')
                + (names[k] && names[k].friendly ? ',friendly:' + names[k].friendly : (rows[k].friendly ? ',friendly:' + rows[k].friendly : '')))
        try { await nav.write_file(dir, 'tally.snap', out.join('\n') + '\n') }
        catch (er) {
            let back = t.add[me] || (t.add[me] = {})
            for (const k of Object.keys(add)) { let r = back[k] || (back[k] = {}); for (const key of KEYS) if (add[k][key]) r[key] = (r[key] || 0) + add[k][key]; r.last = Math.max(r.last || 0, add[k].last || 0) }
            console.log('🧮⚠ tally not written for ' + me.slice(0, 8) + ' — ' + String(er && er.message || er))
            continue
        }
        wrote = wrote + 1
        console.log('🧮 tally ' + me.slice(0, 8) + ' — ' + Object.keys(add).length + ' friend(s) this window, ' + out.length + ' in all')
    }
    return wrote

// Repli_serve_want — A got a `want id/stream/from_idx`: take the page [from_idx, from_idx+PAGE) of the
//  Record's chunks, stage the bytes, and ship a lean page fragment (Record identity + a %Stream update whose
//   have advances and whose objecties.buffer carries the bytes).  drop_next fakes a lost page (the warn test):
//    the lines still cross but the buffer frame is withheld, so B's awaitbuf goes overdue.
//     PAGE is a knob (w.c.repli_page, default 2 chunks); a want the transcode frontier hasn't reached
//      PARKS rather than fails (see Repli_page_ready / Repli_park_want).
async Repli_serve_want(w, pier, frame):
    let h = frame.header
    let lib = this.Repli_src_for(w, pier)
    // SELF-HEAL AT THE REFUSAL (2026-08-13 audit #4): repli_src is registered only inside the share
    //  beat's peers phase — behind the grant gate, under the beliefs mutex — so a beat that a mutex jam
    //   (or a reload) kept from reaching that line left every arriving want refused with this exact
    //    string while the sink re-asked forever.  The refusal site knows everything registration needs;
    //     heal here and serve THIS want.  Consent is still checked right below — nothing is widened.
    if (!lib && typeof this.Ra_home_self === 'function' && typeof this.Repli_register_caster === 'function') {
        let M0 = this.top_House ? this.top_House() : null
        let rw0 = M0 && M0.c.radio_w
        let me0 = rw0 && this.Radio_pub ? this.Radio_pub(rw0) : ''
        if (rw0 && me0) {
            this.Repli_register_caster(w, pier, this.Ra_home_self(rw0, me0))
            lib = this.Repli_src_for(w, pier)
            if (lib) console.log(`◈⟲ serve source self-healed for ${String(h.from || '').slice(0, 8)} — the beat hadn't registered it yet`)
        }
    }
    if (!lib) { this.Repli_serve_miss(w, h, 'no serve source for this pier'); return }
    if (!this.Repli_allowed(w, h.from, h.to)) { this.Repli_serve_miss(w, h, 'consent refused — grant revoked or wrong peer'); return }
    // A PAGE WANT (SoundPooling_todo §0.a.7): a reader's cursor nearing the end of my Pooling Mag — not a record's bytes.  The
    //  holder generates ahead (Pool_pooling_wanted, Pool.g); the new page crosses on the next offer.  An old holder never reaches here.
    if (h.stream === 'page') {
        if (typeof this.Pool_pooling_wanted === 'function') { try { this.Pool_pooling_wanted(w, lib, String(h.from || ''), +(h.from_idx || 0)) } catch (er) {} }
        return
    }
    let rec = this.Repli_find_record(w, h.id, lib)
    // RELOAD-RECOVERY HEAL (2026-08-04): a miss here USED to be terminal — the want died with one
    //  throttled log line and the sink re-asked every 4s forever, which is exactly what a sink that
    //   reloads and re-pulls AFTER its scratch serve-lib was swept hits.  Ask the Heist layer whether
    //    it remembers how to rebuild this keep-id (Heist_reheal_id — a bounded runtime memo of
    //     base+path+total+body_hash, outliving any lib sweep) and let the ordinary park→re-materialise
    //      →serve-parked path take it from there.  Optional-by-typeof like Heist_body_at below: Repli
    //       never imports Heist, and a world with no Heist (every Book, the plain radio) is unchanged.
    if (!rec && typeof this.Heist_reheal_id === 'function') {
        rec = this.Heist_reheal_id(w, h.id)
        if (rec) this.Repli_serve_miss(w, h, 'serve lib swept — rebuilt husk from memo, re-materialising')
    }
    // SHELF-RELOAD HEAL (2026-08-08): the OTHER way a miss happens, and by count the dominant one —
    //  the source tab reloaded, its Stoker re-stood only the newest few cards, and the friend's
    //   mirror still lists everything offered before the reload, so the pair starves against a full
    //    disk.  Measured on one starved pair: 61 distinct missed ids, 50 standing under the server's
    //     own pub, 10 under another pub, 1 genuinely gone — a 98%-resurrectable storm this path
    //      answered `no record for id` to.  Ask Ra to stand the card back up (Ra_reheal_id:
    //       radiostock → Ra_record_from, throttled per id) and serve from the rehealed record on
    //        THIS same want.  Optional-by-typeof like Heist_reheal_id above: Repli never imports Ra,
    //         and a world with no Ra (or no nav — every Book) is unchanged.
    if (!rec && typeof this.Ra_reheal_id === 'function') {
        try { rec = await this.Ra_reheal_id(w, lib, h.id) } catch (er) { rec = null }
        if (rec) this.Repli_serve_miss(w, h, 'shelf reloaded — rehealed from radiostock, serving')
    }
    // TELL THE SINK (2026-08-06): only when the throttle let this one through, so the frame inherits the
    //  same 5s-per-id budget as the log rather than adding a second, unbounded one.
    // RETRIABLE vs TERMINAL (Repli_idspace_todo §4c): by here EVERY resolver has failed — rummage libs
    //  + radio stock (Repli_find_record), the keep-memo rebuild (Heist_reheal_id), the radiostock
    //   re-stand (Ra_reheal_id).  The one heal left is the SINK-driven re-census, which re-materialises
    //    THIS box's own folders — it can only ever re-mint ids of files this disk holds, and the durable
    //     keep_memo remembers those (cap 2000, disk-mirrored).  So: memo knows the id ⇒ retriable
    //      ("materialise gone", a census can rebuild it) ⇒ tell_miss as before; memo has never heard of
    //       it ⇒ TERMINAL ("wrong id-space") ⇒ tell_no_idspace, and the asker stops forever.
    // KNOB-GATED, DEFAULT OFF (the backpressure-knob discipline, and a measured lesson: the first cut
    //  read "no keep_memo ⇒ terminal", and MusuMag went 0.1 red on the spot — in a Book (and the plain
    //   radio) there is no keep_memo and a miss is transient by construction (the id was offered by
    //    this very peer; the stock just hasn't landed yet), so every early miss became a permanent
    //     stop and the warm-start pull never recovered.  The terminal negative is for LIVE tabs where
    //      the wrong-id-space flood actually lives (7950f300→eed) — flip `w.c.repli_no_idspace_on = 1`
    //       there (console or daemon).  Off ⇒ byte-identical to before: every miss is tell_miss.
    //        The recv side + the permanent gate stay armed unconditionally, so a flipped peer's
    //         declarations are honoured whichever way OUR knob points.
    if (!rec) {
        if (this.Repli_serve_miss(w, h, 'no record for id — materialise gone / wrong id-space')) {
            let armed = w.c.repli_no_idspace_on == null ? 0 : +w.c.repli_no_idspace_on
            let memo = w.c.keep_memo
            let retriable = memo && memo[String(h.id)]
            if (armed && !retriable) {
                await this.Repli_tell_no_idspace(w, pier, h)
            } else {
                await this.Repli_tell_miss(w, pier, h)
            }
        }
        return
    }
    // last-wanted stamp (Evening 5 A2): the release-after-serve sweep frees a rec's bytes only once its wants
    //  have gone idle, so an actively-asking sink (serve OR park) keeps its bytes held.  .c-only, inert for opus.
    rec.c.want_ts = Date.now()
    // THE HEAD RUN rides the existing want as its own `stream` kind, which is why this protocol did
    //  not need a new frame type: `repli_want` already carries {id, stream, from_idx}, and the head
    //   is simply a different run of the same record indexed from 0.  Unknown kinds fall through to
    //    the ordinary chunk path exactly as before, so an old peer asking 'opus' is unaffected.
    if (h.stream === 'opus_head') { await this.Repli_serve_head(w, pier, h, rec); return }
    if (!rec.c.chunks) { await this.Repli_serve_chunks(w, pier, h, rec); return }
    let chunks = rec.c.chunks || []
    let from = +(h.from_idx || 0)
    let PAGE = +(w.c.repli_page || 2)
    // the frontier: pages are FIXED-STRIDE while the transcode runs (a short page would skew every later
    //  offset a pipelining puller pre-asked for), so a want whose FULL page isn't transcoded yet doesn't
    //   fail — it PARKS, and Repli_serve_parked answers it the moment the frontier passes.  Eager by
    //    construction: the first full page serves the moment it exists; nobody waits for the set.
    if (!this.Repli_page_ready(rec, from, PAGE)) {
        // A PARK PROMISES BYTES ARE COMING.  Do not promise that when the producer is DEAD (2026-09-10).
        //  `rec.c.pcm_dead` is Ra's own verdict after a source has failed repeatedly — 'card' (no stock
        //   card), 'nav' (the file cannot be read: the U+FFFD path that can never round-trip to disk),
        //    'headless' (no decoder here).  It is stamped and then nothing on this lane ever read it, so
        //     a want for such a record parked, the leash ABANDONED it ~90s later, the sink re-asked, and
        //      the pair cycled `parked want ABANDONED → transcode STALLED` on one id for as long as both
        //       tabs lived — the exact loop Radio_todo §0 opens with.
        //  Say the true thing instead: resolved, unmakeable, and a re-census cannot help (`dead:1`).
        //   The sink's give-up ladder still converges without this; what this buys is minutes instead of
        //    minutes-per-track, and a REASON in place of silence.
        if (rec.c.pcm_dead) {
            if (this.Repli_serve_miss(w, h, `producer is dead (${rec.c.pcm_dead}) — resolvable but unmakeable`)) {
                await this.Repli_tell_miss(w, pier, h, 1)
            }
            return
        }
        if (from < +(rec.sc.nchunks || 0)) await this.Repli_park_want(w, pier, h)
        return
    }
    let end = Math.min(from + PAGE, chunks.length)
    let bytes = this.Repli_pack_chunks(chunks, from, end)
    rec.c.sent = end
    // build the lean page fragment by hand (Record identity line + a %Stream update line).
    let id = (pier.c.bufseq = (pier.c.bufseq || 0) + 1)
    let out = []
    out.push(this.enL({ d: 0, stringies: { Record: 1, id: rec.sc.id }, objecties: { loc: ['Record', 'id'] } }))
    // total is the PROMISE (sc.nchunks), not the frontier — a mid-transcode page must not shrink the
    //  mirror's idea of the whole track (its pull window clamps on total).
    // PROGRESS ONLY.  This line used to also carry `total` (a copy of the Record's own nchunks, which
    //  crosses in the same fragment) plus page_from/page_to — and page_to was the SAME local `end` as
    //   have, one value under two names.  Nothing ever read either page_* key; a repo-wide grep found
    //    only this write.  They mattered because ABSENCE IS NOT DELETION on this wire: once landed on
    //     a mirror %Fill they could never be cleared again.
    let sline = { Fill: 1, name: h.stream, have: end }
    let drop = w.c.repli_drop && w.c.repli_drop === (rec.sc.id + ':' + from)
    // the lines PROMISE the buffer either way (objecties.buffer=id); a drop withholds only the BYTES frame,
    //  so B opens an awaitbuf that never lands — the missing-buffer condition the reconciler must warn on.
    let sobj = { loc: ['Fill', 'name'], buffer: id }
    out.push(this.enL({ d: 1, stringies: sline, objecties: sobj }))
    let bufmap = { list: drop ? [] : [{ id: id, bytes: bytes }] }
    await this.Repli_send_lines(w, pier, h.to, h.from, out.join('\n'), bufmap)

// Repli_serve_chunks — the chunk-particle serve: one FIXED-STRIDE page [from, from+PAGE) of a Record
//  whose chunks are real child particles.  The fragment is the Record's identity line + one line per
//   chunk — Repli_lines_of lifts each chunk's binary .sc value into the bufmap, so the page frames ride
//    behind the lines exactly like the Float32 path (per-frame sha256 pins each chunk's byte identity).
//     The frontier logic is IDENTICAL: a want whose page is not all present PARKS (the parked want IS
//      the demand a producer answers — Ra's on-demand transcode hangs off it), and Repli_serve_parked
//       releases it when the chunks appear.  rec.c.sent feeds the %Sent_Tree, as ever.
async Repli_serve_chunks(w, pier, h, rec):
    let from = +(h.from_idx || 0)
    let PAGE = +(w.c.repli_page || 2)
    let total = +(rec.sc.total || 0)
    // NEITHER SERVABLE NOR PARKABLE used to return in silence — the exact shape Repli_serve_miss's
    //  comment calls SILENT DEATH, reached live 2026-09-07 through a chunkless describe husk (total 0)
    //   standing in for a materialised twin.  Name it, on the same 5s-per-id throttle (log only, no
    //    tell: the asker's materialise ask is the repair, not a re-census).
    if (!this.Repli_page_ready(rec, from, PAGE)) {
        if (from < total) { await this.Repli_park_want(w, pier, h); return }
        this.Repli_serve_miss(w, h, total > 0 ? ('want past the end (' + from + ' >= total ' + total + ')') : 'record is a chunkless husk (total 0) — not materialised')
        return
    }
    let end = Math.min(from + PAGE, total)
    let out = []
    let bufmap = { list: [], tx: pier }
    out.push(this.enL({ d: 0, stringies: { Record: 1, id: rec.sc.id }, objecties: { loc: ['Record', 'id'] } }))
    let s = from
    while (s < end) {
        this.Repli_lines_of(this.Repli_chunk_at(rec, s), 1, out, bufmap)
        s = s + 1
    }
    if (end > +(rec.c.sent || 0)) {
        rec.c.sent = end
        // source-side supply mark (the human: "the uploader should know what's going out"): a world-visible
        //  serve cursor, gated to a real frontier advance + a 2s throttle so the 4s re-asks and the per-PAGE
        //   cadence never flood the capped ring.  Pairs with the sink's heist-open/done/stall.
        //  ONLY a HEIST body chunk (%Original|%Lossy) marks — this same serve path ALSO ships on-demand
        //   %Stream/%Preview opus for the LIVE CAST, whose slow transcode rate (pcm-decode) must never
        //    masquerade as a heist serve.  Heist_body_at is null for a stream/preview record → no mark.
        if (this.Heist_body_at(rec, from) != null) {
            let now_serve = Date.now()
            if (end >= total || now_serve - (rec.c.serve_mark_ts || 0) > 2000) {
                rec.c.serve_mark_ts = now_serve
                this.Radio_trace(null, { ev: 'heist-serve', id: String(rec.sc.id || '').slice(0, 8), n: end, of: total, to: String(h.from || '').slice(0, 8) })
            }
            // transfer HUD: the source's live serve cursor (uploader side) — what's going out, to whom.
            let x = this.Repli_xfer_get()
            if (x) { x.ts = now_serve; x.serves[String(rec.sc.id || '').slice(0, 8)] = { title: rec.sc.title || rec.sc.id, n: end, total: total, to: String(h.from || '').slice(0, 8), ts: now_serve } }
        }
    } else if (this.Heist_body_at(rec, from) != null) {
        // RE-SERVE (2026-08-06) — the mark that was missing when it was most needed. `heist-serve` above is
        //  gated on a FRONTIER ADVANCE (end > sent), which is right for a progress cursor and exactly wrong
        //   for a retransmit: the source answering a re-ask for a page it already sent leaves NO mark at all.
        //    So the live wedge (sink at 254/255, source traced n=255 of=255 then went silent) could not be
        //     told apart from the source never hearing the re-ask — the two ends of the ladder, one silence.
        //      Throttled per rec like its sibling; a healthy transfer never re-serves, so this ring stays quiet.
        let now_re = Date.now()
        if (now_re - (rec.c.reserve_mark_ts || 0) > 2000) {
            rec.c.reserve_mark_ts = now_re
            this.Radio_trace(null, { ev: 'heist-reserve', id: String(rec.sc.id || '').slice(0, 8),
                                     at: from, n: end, of: total, to: String(h.from || '').slice(0, 8) })
        }
        // ...AND ON THE HUD (the human 2026-08-06: the stuck track "disappeared from the uploaded side").
        //  The serve row only ever got written on a FRONTIER ADVANCE, so a source doing nothing BUT retransmits
        //   — precisely the state worth watching — left its row's ts frozen, and TransferFace shows the four
        //    most-recent serves, so it sank out of sight behind healthier transfers.  The uploader looked idle
        //     while it was working hardest.  `re` marks it a retransmit so the row reads as repair, not progress.
        let xr = this.Repli_xfer_get()
        if (xr) {
            let k = String(rec.sc.id || '').slice(0, 8)
            let e = xr.serves[k] || (xr.serves[k] = {})
            e.title = rec.sc.title || rec.sc.id; e.n = Math.max(+(e.n || 0), end); e.total = total
            e.to = String(h.from || '').slice(0, 8); e.ts = now_re; e.re = (+(e.re || 0)) + 1
            xr.ts = now_re
        }
    }
    // a whole Heist track gone to this friend (per friend: rec.c.sent above is the record's frontier, shared by all)
    if (end >= total && this.Heist_body_at(rec, from) != null) this.Repli_tally(h.to, h.from, 'heisted', rec.sc.id)
    await this.Repli_send_lines(w, pier, h.to, h.from, out.join('\n'), bufmap)

// ─── receiver (Pier B) ───
// Repli_mirror_lib — B's growing MIRROR collection (find-or-create).  The mirror side of the Musu
//  homes (Radio_spec §2.2 rung 3): what I hold OF another rides a `%Theirs,pub:<them>` / stock
//   shelf.  The pub key defaults to the demo's 'Crowd'; a real listener names its shelf
//    (w.c.repli_mirror_pier — the source's key, the census convention).  Returns the stock shelf,
//     which stands in for the old flat %Library one-for-one (Records live directly under it).
//  Two OPT-IN live extensions (unset = the Book behaviour, byte-identical):
//   w.c.repli_mirror_by_from — key the shelf by the frame's SENDER, so N friends grow N
//    per-friend %Theirs crates (what Riffle_homes browses) instead of one merged pile.
//   w.c.repli_mirror_w — mint the homes in THAT world (the radio/glass world) rather than the
//    transport world the frames ride: the station world is plumbing, the crates are furniture.
Repli_mirror_lib(w, from):
    let mw = w.c.repli_mirror_w || w
    // a frame whose SENDER is ME (a relay echo, or a self-Pier casting to itself) must not mint a friend
    //  crate of myself: in live by-from mode w.c.repli_mirror_pier IS my own prepub, so from===it means
    //   "my own stock coming back" — fold it into my OWN shelf (idempotent dedup), never %Theirs,pub:<me>.
    if (w.c.repli_mirror_by_from && from && String(from) === String(w.c.repli_mirror_pier)) return this.Ra_home_self(mw, String(from))
    let key = (w.c.repli_mirror_by_from && from) ? String(from) : (w.c.repli_mirror_pier || 'Crowd')
    // CRATE-BIRTH electrode (2026-08-06, the trace lane): the %Theirs home minting is the exact
    //  moment the dial's `homes` count goes 0→1 — the seam between `advertise homes=1` (the census
    //   of MY OWN shelf) and `starved homes=0` (the dial's count of THESE).  Mark the birth, once,
    //    so the ring can say whether a "gathering" tab ever grew a friend crate at all.  .c-only.
    let had = mw.oa({ Theirs: 1, pub: key })
    let shelf = this.Ra_home_them(mw, key)
    if (!had && typeof this.Radio_trace === 'function') {
        try { this.Radio_trace(null, { ev: 'crate-born', of: String(key).slice(0, 8) }) } catch (er) {}
    }
    return shelf

// Repli_recv_lines — B got a repli_lines frame: decode + merge into the mirror; for every merged particle that
//  referenced objecties.buffer, open a holding %req:awaitbuf under the Pier (the extra unemit processing).
async Repli_recv_lines(w, pier, frame):
    if (!this.Repli_rx_ok(w, pier)) {
        // a catalog dropped at the gate is silent but for this: the first offer lost mid-handshake (Daemon_todo §0) shows here
        if (typeof this.Radio_trace === 'function') this.Radio_trace(null, { ev: 'rx-drop', from: String(frame.header.from || '').slice(0, 8), pier: pier ? String(pier.sc.Pier || pier.sc.pub || '?').slice(0, 8) : 'none' })
        return
    }
    this.Repli_meter(w, 'rx', 1, frame.buffer ? frame.buffer.length : 0)
    let text = new TextDecoder().decode(frame.buffer)
    let lib = this.Repli_mirror_lib(w, frame.header.from)
    let touched = await this.Repli_merge(lib, text)
    let nrec = 0
    let born = 0
    for (const c of touched) {
        if (c.c.await_buffer != null) this.Repli_open_awaitbuf(w, pier, c, c.c.await_buffer)
        // the SOURCE breadcrumb (runtime-only, .c never snaps): which Pier this mirror Record came
        //  through and whose shelf it lives on — the multi-source pull addresses its wants by these
        //   (rec.c.rx to ride, rec.c.from to ask), and the chase knows which source a track is FROM.
        if (this.Ra_is_holding_sc(c.sc)) {
            nrec = nrec + 1
            // BIRTH, not touch — the latch the mark below needs (see it for why).
            if (!c.c.mirror_seen) {
                c.c.mirror_seen = 1
                born = born + 1
            }
            c.c.from = frame.header.from
            c.c.rx = pier
            // THE WAY BACK IN (Repli_idspace_todo §4b): a holding Record landing FROM this peer is the
            //  peer saying "I hold this id now" — the one fact that overturns a terminal no_idspace
            //   declaration (a restock, a fresh Heist on its own disk).  Clear the permanent entry so
            //    the pull may ask again; everything else leaves it standing (rebirth included).
            if (w.c.ra_no_idspace && c.sc.id != null && w.c.ra_no_idspace[String(c.sc.id)]) delete w.c.ra_no_idspace[String(c.sc.id)]
            // OWED (attended, pairs with a SwarmShare re-record): stamp a
            //  SNAPPABLE twin `c.sc.from = String(frame.header.from)` here, GATED on
            //   `w.c.repli_mirror_by_from`, so source attribution survives snap+reload+wire (a .c ref
            //    dies with the process; over the real relay the source is invisible to a reloaded
            //     face).  Held back tonight because it moves SwarmShare's fixtures and the re-record
            //      needs a live runner — land the line + re-record + declare in one attended sitting.
        }
    }
    // MIRROR-MERGE electrode (2026-08-06, the trace lane): records actually landing on the mirror —
    //  the dial's `recs` count moving.  Marked only when a Record was among the touched (lines frames
    //   also carry clouds/cards — those aren't the birth story).  .c-only, one mark per frame.
    //  COUNTS BIRTHS, NOT TOUCHES (2026-08-07).  It counted `nrec` — every Record the frame touched —
    //   and a CHUNK frame touches its record too (that is what the await_buffer branch above is), so
    //    this fired roughly once a second for the whole life of a tab and said `recs=1` every time.
    //     The ring caps at 1200 marks, so ~20 minutes of ordinary transfer traffic evicted every
    //      advertise, tour, want-first and page-first behind it — the marks that carry the story.
    //       Read one on 2026-08-07: 37 `mirror-merge` in a single dump against 4 `want-first`.
    //  It also made the comment above FALSE — "records actually landing" described a birth, and a
    //   re-touch is not one.  This is the honest reading, and it costs one `.c` latch per record.
    //    The chunk path is not lost: `page-first` and `stream-first-chunk` already mark it, once each.
    if (born && typeof this.Radio_trace === 'function') {
        try { this.Radio_trace(null, { ev: 'mirror-merge', recs: born, of: String(frame.header.from || '').slice(0, 8) }) } catch (er) {}
    }
    // ONE OF ANYTHING, ENFORCED (2026-08-07).  The census escalation in Repli_merge stops a twin being
    //  BORN; this clears the ones a long-open tab is already holding — and only a birth can have made one,
    //   so it runs on birth rather than every frame (a chunk frame touches records constantly).  Inert on a
    //    clean crate: it walks the census, finds no repeated id, drops nothing, and marks nothing.  Optional
    //     by typeof for the same reason as Heist_reheal_id above — Repli never imports Ra, and the Books that
    //      run with no Ra at all must be unchanged.
    if (born && typeof this.Ra_crate_dedupe === 'function') await this.Ra_crate_dedupe(w, lib)
    w.c.repli_tick = (w.c.repli_tick || 0) + 1

// Repli_recv_page — B got a repli_page frame (bytes already sha256-verified by req_unemit): stash by bufferid
//  and reconcile against any mirror particle waiting on it.
Repli_recv_page(w, pier, frame):
    if (!this.Repli_rx_ok(w, pier)) return
    this.Repli_meter(w, 'rx', 1, frame.buffer ? frame.buffer.length : 0)
    let id = frame.header.bufferid
    pier.c.bufs = pier.c.bufs || {}
    pier.c.bufs[id] = frame.buffer
    // CAP the page stash (Evening 5 A4): a page whose lines were lost FOREVER (never re-sent under this same
    //  bufferid) would otherwise pin its ~256KB in pier.c.bufs indefinitely under a ws-churn storm.  Bound it
    //   drop-oldest (insertion-ordered keys) so a genuine orphan can't leak.  The 4s app-layer re-ask re-serves
    //    the page under a FRESH bufferid + fresh lines, so dropping a stale stashed id loses nothing recoverable.
    let bufkeys = Object.keys(pier.c.bufs)
    let BUFCAP = +(w.c.repli_buf_cap || 64)
    if (bufkeys.length > BUFCAP) {
        let goners = bufkeys.slice(0, bufkeys.length - BUFCAP)
        for (const gk of goners) {
            delete pier.c.bufs[gk]
            // ORPHAN THE REQ TOO (2026-08-05).  Dropping the stashed page left its %req:awaitbuf and
            //  its pier.c.awaiting entry standing forever: the re-ask returns under a FRESH bufferid
            //   (see the note above), so the old req can NEVER be served — it just gets pumped for the
            //    rest of the session and sits in every snap.  Swarm_share_why (Swarm.g:1604) already
            //     censuses exactly these three collections as things that accrue without GC; nobody
            //      had added the sweep.  Clear all three together or the leak just moves.
            if (pier.c.awaiting) delete pier.c.awaiting[gk]
            let orphan = pier.o({ req: 'awaitbuf', bufferid: String(gk) })[0]
            if (orphan) pier.drop(orphan)
        }
        this.Repli_land_warn(w, 'buf-stash-cap', `page stash > ${BUFCAP} — dropped ${goners.length} stale orphan page(s) + their awaitbuf reqs (lines lost forever; a re-ask re-serves under a fresh id)`)
    }
    this.Repli_attach_page(w, pier, id, frame.buffer)

// Repli_open_awaitbuf — the holding req: finishes when the page's bytes arrive (attaching them to the mirror's
//  buffer) and WARNS if they're overdue (the page should have come WITH the lines).  If the page already
//   arrived (page-before-lines), attach immediately.
Repli_open_awaitbuf(w, pier, mirror, id):
    pier.c.awaiting = pier.c.awaiting || {}
    pier.c.awaiting[id] = mirror
    // bufferid rides as a STRING in mint and query alike.  bufseq starts at 1, so a numeric
    //  `bufferid: 1` would read as the {k:1} PRESENCE WILDCARD and match any awaitbuf at all —
    //   the same footgun this file already dodges twice on purpose (Repli_chunk_at:195 "seq rides
    //    as a STRING everywhere", Repli_park_want:475 for from_idx).  Mostly self-cancelling while
    //     bufseq climbs monotonically, but bufseq lives on .c and does NOT survive a reload while
    //      unlanded awaitbuf reqs do — so post-reload, id 1 comes round again to a populated shelf.
    let bid = String(id)
    let req = pier.oai({ req: 'awaitbuf', bufferid: bid })
    req.c.up = pier
    req.c.mirror = mirror
    if (req.c.armed == null) req.c.armed = (w.c.repli_tick || 0)
    let set = pier.doai({ req: 'awaitbuf', bufferid: bid })
    if (set) set(async (rq) => { this.Repli_awaitbuf_do(w, pier, rq) })
    if (pier.c.bufs && pier.c.bufs[id] != null) this.Repli_attach_page(w, pier, id, pier.c.bufs[id])

// Repli_attach_page — attach a page's bytes to the awaiting mirror particle, clear the wait, and finish
//  the holding req.  TWO landings: a bufk wait restores the bytes AS the named .sc value (the chunk-
//   particle path — the mirror chunk becomes real the moment its bytes land; presence IS fill state, no
//    got counter to ride the snap); otherwise the Float32-page path pushes onto .c.pages and ticks got.
Repli_attach_page(w, pier, id, bytes):
    pier.c.awaiting = pier.c.awaiting || {}
    let mirror = pier.c.awaiting[id]
    if (!mirror) {
        // page arrived AHEAD of its lines (normal under wire reordering): the bytes are already STASHED in
        //  pier.c.bufs (Repli_recv_page, above) and Repli_open_awaitbuf attaches them the moment the lines land —
        //   NOT a loss.  (The old `bytes dropped` warn was a false alarm that flooded under ws churn; this is the
        //    ONLY caller that can reach a null mirror, and it always stashed first.  A truly orphaned page — lines
        //     lost forever — is bounded by the stash cap in Repli_recv_page, which warns for real.)
        return
    }
    let landed = 0
    // A CHUNK PARTICLE IS BYTES, WHATEVER THE LINE SAID (2026-09-12, eed pulling lofi copies off the daemon: the last
    //  page of every track — 253301 bytes, "not a multiple of 4" — was refused as a ragged Float32 page, so the
    //   landing's digest never matched, the keep breached (#29 and counting) and re-landed every five seconds).
    //    The mirror already wore `Original,seq,cid,buf` — a content-addressed chunk — and only `await_bufk` was
    //     missing on the line.  The particle's own shape is the better witness: a seq'd, cid'd chunk under a Record
    //      lands as opaque bytes on `buf` and is checked against its cid; the Float32 road is for %Fill pages only.
    let bufk = mirror.c.await_bufk
    if (!bufk && mirror.sc && mirror.sc.seq != null && mirror.sc.Fill == null && (mirror.sc.cid != null || mirror.sc.buf !== undefined)) {
        bufk = 'buf'
        if (!w.c.repli_bufk_inferred) { w.c.repli_bufk_inferred = 1; console.log('◈ page for a chunk particle arrived without bufk — landing on buf by its shape (seq/cid); the serving side should say bufk') }
    }
    if (bufk) {
        mirror.c.await_bufk = bufk
        let u8 = new Uint8Array(bytes.length)
        u8.set(bytes)
        // RUNG-0 GATE (the arrival twin of Heist's landing check, Heist.g:130): the bytes MUST hash to
        //  the chunk's own content-address. body_hash proved the FRAME arrived intact from the sender;
        //   it can NOT catch a sender whose local (cid,bytes) pair drifted — a stale buf, a re-transcode
        //    that never re-cid'd, or a bad caster. A mismatch is a BREACH: refuse the bytes, mark it, and
        //     leave the chunk UNFILLED (presence = fill state, so no garbage ever decodes on the pulled
        //      path). No cid = the Float32/legacy substrate — nothing to content-address, land as before.
        let got = mirror.sc.cid ? sha256_hex(u8) : null
        if (mirror.sc.cid && got !== mirror.sc.cid) {
            mirror.c.breach = 'cid'
            this.Repli_land_warn(w, 'cid-breach', `cid breach seq=${mirror.sc.seq} got=${String(got).slice(0, 8)} want=${String(mirror.sc.cid).slice(0, 8)} — bytes REFUSED, chunk unfilled → held stalls → re-ask storm`)
        } else {
            mirror.sc[mirror.c.await_bufk] = u8
            landed = 1
            // PAGE-FIRST electrode (2026-08-06, the trace lane): the first bytes ever to land on this
            //  record — a husk becoming playable, the moment `byted` goes 0→1 in the starve electrode's
            //   terms.  The latch is ON the record (.c, runtime-only) and IS read: by this mark, and by
            //    anyone asking "did anything ever arrive?" — not a write-only latch.
            let rec = mirror.c && mirror.c.up
            if (rec && !rec.c.first_page_t && typeof this.Radio_trace === 'function') {
                rec.c.first_page_t = Date.now()
                try { this.Radio_trace(null, { ev: 'page-first', id: String(rec.sc.id || '').slice(0, 8), seq: mirror.sc.seq }) } catch (er) {}
            }
        }
        mirror.c.await_bufk = null
        mirror.c.await_buffer = null
        mirror.bump()
    } else {
        let pcm = this.Repli_unpack_page(bytes)
        if (pcm == null) {
            // the Float32 twin of the cid breach above: a ragged page is damaged, so REFUSE it and
            //  leave the chunk unfilled rather than pushing a half-sample onto the timeline.  got is
            //   deliberately NOT ticked — the want must stay outstanding or the re-ask has nothing to
            //    chase.  Loud, because a silent refusal here reads exactly like a slow wire.
            mirror.c.breach = 'ragged'
            this.Repli_land_warn(w, 'ragged-page', `ragged page seq=${mirror.sc.seq} bytes=${bytes.length} (not a multiple of 4) — bytes REFUSED, chunk unfilled → want stands for re-ask`)
            console.log('◈✗ ragged-page mirror: ' + Object.keys(mirror.sc || {}).join(',') + ' bufk=' + String(mirror.c.await_bufk) + ' up=' + String(mirror.c && mirror.c.up && mirror.c.up.sc ? (mirror.c.up.sc.id || '?') : '?').slice(0, 8))
        } else {
            mirror.c.pages = mirror.c.pages || []
            mirror.c.pages.push(pcm)
            mirror.sc.got = (+(mirror.sc.got || 0)) + 1
            landed = 1
        }
        mirror.c.await_buffer = null
        mirror.bump()
    }
    // LANDING SIGNAL (generic; music-agnostic): a real chunk just filled.  A consumer that wants to
    //  react the instant bytes cross — the radio waking a digging playhead mid-poll, never waiting out
    //   its dig poll (800ms; this said "3s" until 2026-08-08) — registers w.c.repli_on_land; unset,
    //    this costs nothing.  A breach (bytes
    //    refused, chunk still UNFILLED) does NOT fire it: presence is fill state, so nothing plays.
    //  FIRE ON THE MIRROR WORLD: in the live share Repli_arm runs on the STATION world, but the mirror
    //   crates AND the radio (which registered the hook in Radio_ensure) live in w.c.repli_mirror_w —
    //    the run/radio world.  Without this hop the wake lands on the wrong world and never nudges
    //     (the audit's CRITICAL).  Solo/no-share: repli_mirror_w is unset, so it falls back to w itself.
    let land_w = w.c.repli_mirror_w || w
    if (landed && land_w.c.repli_on_land) { try { land_w.c.repli_on_land(land_w, mirror) } catch (er) {} }
    // §5.5 (Backpressure_todo.md): the ARRIVAL half of the RTT sample.  This is the one place a landed
    //  page is known, and until now it told the pull layer NOTHING — the sink learned that a want had
    //   been answered only by noticing, four seconds later, that it no longer needed re-asking.  The
    //    departure half already exists (Ra's w.c.ra_want_ts stamp at send), so a measurement costs one
    //     subtraction.  Same world by construction: Repli_arm and Ra_pull_beat both ride the STATION w
    //      (Swarm_share_up arms here, Heist_keep_step/Ra_mag_warm are called with the same w) — the
    //       repli_mirror_w hop above is for the radio's hook, not for the pull cursors.
    if (landed) this.Repli_land_rtt(w, pier, mirror)
    delete pier.c.awaiting[id]
    if (pier.c.bufs) delete pier.c.bufs[id]
    // the holding req has SERVED: its bytes landed, so RETIRE it whole rather than leave a landed+finished
    //  row in every later snap (the human 2026-07-14: "they just need dropping when they are done with —
    //   they are not interesting").  Only a LANDED awaitbuf drops; an UNLANDED one stays (a real in-flight
    //    pull + the warn-if-late reconciler), and MusuReplica's warns_missing reads only the unlanded set, so
    //     the cull is invisible to the missing-buffer proof.  Safe from inside a sibling's OR its own do: the
    //      req sweep iterates a fresh o() snapshot array, so detaching a req never corrupts the live iteration.
    let req = pier.o({ req: 'awaitbuf', bufferid: String(id) })[0]
    if (req) pier.drop(req)

// Repli_land_rtt — §5.5's sink-side bookkeeping at the moment a page COMPLETES: take an RTT sample if
//  this arrival is unambiguous, then clear the per-key pull state so "a stamp exists" MEANS "outstanding"
//   (which is the accounting §5.6's window then reads directly).  O(PAGE) and allocation-free — it runs
//    inside the Peeroleum inbox drain, inside the beliefs mutex, so it must never do real work here.
//  PER PAGE, NOT PER CHUNK: a want asks for a page (PAGE chunks, PAGE frames), so the stamp may only fall
//   when the LAST of them is in.  Clearing on the first chunk would leave the second in flight with no
//    stamp behind it — and if the pair landed out of order, the very next beat would see map[off]==null
//     with an expired timer and re-ask a page that was already arriving.  A completed page is also the
//      honest thing to time: the RTO governs "when should I give up on this PAGE", not on one frame.
//  KARN'S RULE: an arrival for a re-asked (id, offset) is ambiguous — it may answer either ask — so a key
//   marked ra_retx yields no sample.  A key landing out of a PARK is likewise no sample: its elapsed time
//    measures the far transcoder waking up, not the path.  Either way the state still clears.
Repli_land_rtt(w, pier, mirror):
    let rec = mirror.c && mirror.c.up
    if (!rec || !rec.sc || rec.sc.id == null || mirror.sc.seq == null) return
    if (rec.c.chunks) return                                    // Float32 staging path — no page cursor rides it
    let PAGE = +(w.c.repli_page || 2)
    let seq = +mirror.sc.seq
    let off = seq - (seq % PAGE)
    if (!this.Repli_page_ready(rec, off, PAGE)) return           // the page's other chunk(s) are still crossing
    let key = rec.sc.id + ':' + off
    let nowms = Date.now()
    let ts = w.c.ra_want_ts && w.c.ra_want_ts[key]
    let ambiguous = (w.c.ra_retx && w.c.ra_retx[key]) || (w.c.ra_parked && w.c.ra_parked[key])
    if (ts && !ambiguous) this.Repli_rtt_note(pier, nowms - ts)
    // CLEAR ALL FOUR TOGETHER.  Two of these leaked before this line existed: ra_want_ts only went stale
    //  (so a landed page still read as "asked recently"), and ra_parked only aged out — lingering as a
    //   20s re-ask SUPPRESSOR for an offset whose bytes were already in hand.
    if (w.c.ra_want_ts) delete w.c.ra_want_ts[key]
    if (w.c.ra_retx) delete w.c.ra_retx[key]
    if (w.c.ra_parked) delete w.c.ra_parked[key]
    if (w.c.ra_tries) delete w.c.ra_tries[key]                  // a clean landing resets the backoff ladder
    rec.c.last_land_ts = nowms                                  // the tail probe's quiet-clock (Ra_pull_beat)
    // §5.6 (Backpressure_todo.md) — the ACK-CLOCK, gated OFF by default. A completed page is the one event
    //  that PROVES the pipe has capacity, and until now it drove nothing: the next want waited on the 600ms
    //   beat, so throughput was bound at window÷beat (§1.1). If the pull side registered a clock (only when
    //    w.c.heist_selfclock is on — Ra_pull_beat), tell it a page just landed so it can issue AHEAD at wire
    //     speed between beats. Unregistered — every Book, the idle app, self-clock off — this is a dead branch
    //      and NOTHING changes (byte-identical, the repli_on_land stance one hop up). O(1) here: the hook only
    //       ARMS a coalesced post_do; it never sends inline in this drain (inside the beliefs mutex).
    if (w.c.repli_clock) { try { w.c.repli_clock(w, rec) } catch (er) {} }

// Repli_rtt_note — Jacobson/Karels, verbatim, per source Pier: srtt tracks the mean, rttvar the mean
//  deviation, and RTO = srtt + 4·rttvar leaves room for the jitter a mean alone hides (the 1988 result:
//   a variance-blind timer retransmits a merely-slow path and makes congestion worse).  Off-snap on .c —
//    this is a MEASUREMENT, not model state, the same stance as repli_meter; no particle, no version bump.
//     `rto` starts at 4000, today's hardcoded constant, so behaviour before the first sample is
//      byte-identical to what it replaces: the estimator can only ever TIGHTEN the timer, never loosen it.
//   The state survives a rebirth (Swarm_note_era wipes the want cursors, not this): the PATH outlives the
//    peer's boot, and a one-boot-old srtt is a better prior than starting blind again.
Repli_rtt_note(pier, s):
    if (!pier || !(s > 0) || s > 60000) return                   // a wild sample (tab slept, clock jumped) is not a path
    let r = pier.c.rtt
    if (!r) { r = pier.c.rtt = { srtt: s, rttvar: s / 2, rto: 4000, n: 0 } }
    else if (r.n === 0) { r.srtt = s; r.rttvar = s / 2 }
    else {
        r.rttvar = 0.75 * r.rttvar + 0.25 * Math.abs(r.srtt - s)
        r.srtt = 0.875 * r.srtt + 0.125 * s
    }
    r.n = r.n + 1
    r.last = s
    r.rto = Math.max(250, Math.min(8000, Math.round(r.srtt + 4 * r.rttvar)))

// Repli_rto — the measured retransmit timeout for a record's source path, with the 4s fallback for a
//  path that has never yielded a sample (a fresh pull's very first want, or a record with no rx
//   breadcrumb).  The ONE reader for every re-ask gate; the two hardcoded 4000s used to be the policy.
Repli_rto(rec):
    let r = rec && rec.c && rec.c.rx && rec.c.rx.c && rec.c.rx.c.rtt
    return (r && r.n > 0) ? r.rto : 4000

// Repli_srtt — the smoothed round trip for a record's path, or 0 when unmeasured (the tail probe falls
//  back to its beat-resolution floor).
Repli_srtt(rec):
    let r = rec && rec.c && rec.c.rx && rec.c.rx.c && rec.c.rx.c.rtt
    return (r && r.n > 0) ? r.srtt : 0

// Repli_awaitbuf_do — pumped each pass while the req is open: attach if the bytes are here now, else WARN once
//  the promised page is overdue (a few ticks).  The reconcile itself is driven by Repli_attach_page on arrival;
//   this do_fn is the timeout warner.
Repli_awaitbuf_do(w, pier, req):
    let id = req.sc.bufferid
    if (pier.c.bufs && pier.c.bufs[id] != null) {
        this.Repli_attach_page(w, pier, id, pier.c.bufs[id])
        return
    }
    // count unfulfilled pumps (robust to lines having stopped) — warn once the promised page is overdue.
    req.c.waited = (req.c.waited || 0) + 1
    if (req.c.waited > 1 && !req.oa({ warned: 1 })) {
        req.i({ warned: 'buffer_late' })
        req.bump()
    }
    // AGE-OUT, the time-based half of the orphan sweep.  The BUFCAP path above catches an orphan whose
    //  stashed page we dropped; this catches the other shape — lines that promised a buffer whose page
    //   never arrived at all, so there is nothing in pier.c.bufs to evict and nothing will ever finish
    //    this req.  GENEROUS on purpose: the warn fires at 2 pumps and MusuReplica's warns_missing proof
    //     reads the UNLANDED set, so the threshold sits far beyond any Book's reach (the longest runs ~14
    //      steps) — this is a production ceiling, not a Book-visible behaviour.  req.c.armed (the arming
    //       tick, written since forever and never once read) is what makes the age legible in a debugger.
    //  500, not 60: `waited` counts PUMPS (every belief pass), not steps, so a 14-step Book can rack
    //   up hundreds — and MusuReplica's warns_missing proof needs its stuck awaitbuf to survive to the
    //    last step.  A page that has not arrived in 500 pumps is dead by any measure.
    let AWAIT_MAX = +(w.c.repli_await_max || 500)
    if (req.c.waited > AWAIT_MAX) {
        if (pier.c.awaiting) delete pier.c.awaiting[id]
        this.Repli_land_warn(w, 'awaitbuf-aged', `awaitbuf bufferid=${id} waited ${req.c.waited} pumps since tick ${req.c.armed} with no page — retired (its lines are lost; a re-ask re-serves under a fresh id)`)
        pier.drop(req)
    }

// Repli_want_next — B asks A for the next page of a Record's stream (the PULL).
async Repli_want_next(w, rx, from, to, id, stream, fromIdx):
    // THE TERMINAL GATE (Repli_idspace_todo §4b): every pull path funnels through here, so ONE check
    //  covers them all — an id the source has declared outside its id-space is never asked again,
    //   whatever site (pull beat, mag warm, heist keep) wanted it.  Per-site gates upstream are
    //    wasted-work savers; THIS is the correctness stop that breaks the want/missed loop.
    if (this.Repli_no_idspace_has(w, id)) return
    //  the FIRST want per record is one latch in one place — the moment a husk stopped being merely
    //   admired and was actually asked for.  Between `mirror-merge` and this mark lives every
    //    "records stood but nobody asked" bug; between this and `page-first` lives every serve/land
    //     bug.  Latch on the top House .c (runtime-only; the record id keys it).
    if (typeof this.Radio_trace === 'function') {
        let wf = this.top_House().c.want_first || (this.top_House().c.want_first = {})
        if (!wf[id]) {
            wf[id] = 1
            try { this.Radio_trace(null, { ev: 'want-first', id: String(id).slice(0, 8), at: fromIdx, of: String(to || '').slice(0, 8), stream: String(stream), by: String(new Error().stack || '').split('\n').slice(2, 4).map((l) => l.trim().split(' ')[1] || '').join('<') }) } catch (er) {}
        }
    }
    let body = new TextEncoder().encode('want')
    let bh = await this.Peeroleum_body_digest(body)
    // A SIBLING TAB ASKS FROM ITS OWN SEAT (Identity_persist_todo §0.1): callers pass the bare prepub (w.c.repli_mirror_pier),
    //  and a want from the bare name was answered to:<bare> — the relay hands that to the PRIMARY tab, so this tab never got its
    //   bytes, and its seqs shared the primary's stream at the friend.  The session suffix (top.c.vessel_addr) is the address the
    //    friend's lane route answers.  No suffix (every Book, a primary tab) ⇒ unchanged.
    let vs = this.top_House()?.c?.vessel_addr?.[String(from)]
    if (vs && String(vs).startsWith(String(from) + '_')) { from = String(vs) }
    let seq = this.Pier_next_seq(rx)
    this.Peeroleum_send(w, { header: { type: 'repli_want', from: from, to: to, id: id, stream: stream, from_idx: fromIdx, seq: seq, body_hash: bh, body_len: body.length }, buffer: body })

// Repli_arm — register the three handlers (both directions share w.c.on, so each disambiguates by which Pier
//  the frame arrived at: a want serves where Repli_src_for finds a shelf — w.c.tx or a registered caster;
//   lines/pages land where Repli_rx_ok says receiver — w.c.rx or a registered rx.  N casters and N wires
//    into one listener therefore coexist in one w; an unregistered Pier stays silent on both sides).
Repli_arm(w):
    this.Peeroleum_on(w, 'repli_want', async (cw, pier, frame) => { await this.Repli_serve_want(w, pier, frame); return true })
    this.Peeroleum_on(w, 'repli_lines', async (cw, pier, frame) => { await this.Repli_recv_lines(w, pier, frame); return true })
    this.Peeroleum_on(w, 'repli_page', (cw, pier, frame) => { this.Repli_recv_page(w, pier, frame); return true })
    this.Peeroleum_on(w, 'repli_parked', (cw, pier, frame) => { this.Repli_recv_parked(w, frame); return true })
    this.Peeroleum_on(w, 'repli_missed', (cw, pier, frame) => { this.Repli_recv_missed(w, frame); return true })
    this.Peeroleum_on(w, 'repli_no_idspace', (cw, pier, frame) => { this.Repli_recv_no_idspace(w, frame); return true })

// Repli_sent_se — the D** progress mirror as a REAL Selection.process: one Se per library
//  (library.c.sent_se), one %Sent_Tree per side (keyed pier:), a %Sent D per Record carrying
//   have/total/got.  Each pass re-traces the D basis; resolve() pairs a %Sent with its last-pass
//    self by id (counts changing is continuity — no resolve_strict), so the UNPAIRED ends are the
//     protocol's events: a neu %Sent = a Record newly here → library.c.repli_on_neu (the offer);
//      a goner = a Record withdrawn → library.c.repli_on_goner (the retire).
//       The hooks ride the LIBRARY (not w): the far Pier's mirror runs the same Se hook-free —
//        its records appearing is replication arriving, not something to re-offer.
async Repli_sent_se(w, library, pier):
    let se = library.c.sent_se
    if (!se) { se = new Selection(); library.c.sent_se = se }
    // the tree is STABLE (snap header line + Cyto anchor + witness read) and %dontSnap at birth —
    //  its %Sent basis re-mints every pass by construction, exactly the churn a fixture shouldn't gate on.
    let tree = w.oai({ Sent_Tree: 1, pier: pier, dontSnap: 1 })
    tree.c.up = w
    // est_D_T throws D~T on a topD still holding last pass's Travel; Housing's organise dodges it by
    //  re-r()ing a fresh topD each pass.  We keep the C stable for the readers above, so we forget
    //   the Travel in place instead — the same freshness, without a new tree identity each pass.
    tree.c.T = null
    await se.process({
        n: library,
        process_D: tree,
        match_sc: {},
        trace_sc: { Sent: 1 },
        each_fn: async (D, n, T) => {
            // depth 0 is the library: walk its Records — via the shape-agnostic census, so a
            //  paged self stock (%Mag:shuffle/%Cloud) serves exactly as the flat shape did.  The
            //   Se's D basis stays FLAT by design (a progress tree per Record, not a shelf copy)
            //    even now that Ra_offer_stock carries the Mag shape across the wire whole.
            //     A Record is a leaf of this walk (its %Stream is read at trace time, not traveled).
            if (T.c.path.length - 1 === 0) {
                T.sc.more = this.Ra_recs(n)
            } else {
                T.sc.more = []
            }
        },
        trace_fn: async (uD, n, T) => {
            let fill = n.o({ Fill: 1 })[0]
            // the sender's truth is what it has SERVED (rec.c.sent); the mirror's is what has ARRIVED —
            //  chunk particles COUNTED (presence is fill state) where the Record carries them, else the
            //   %Fill counter's have — each side's tree reads its own adjusted reality.
            let have = 0
            if (n.c.sent != null) {
                have = +n.c.sent
            } else {
                let held = 0
                for (const ch of n.o({ seq: 1 })) {
                    if (this.Repli_chunk_bytes(ch) != null) held = held + 1
                }
                if (held) { have = held } else { have = fill ? +(fill.sc.have || 0) : 0 }
            }
            let D = uD.i({ Sent: 1, id: n.sc.id, name: n.sc.title || n.sc.id,
                have: have,
                // the promise reads off the RECORD, per substrate: sc.total for chunk particles,
                //  sc.nchunks for the Float32 staging array.  (It used to fall back to fill.sc.total,
                //   the duplicate that no longer exists.)
                total: +(n.sc.total || n.sc.nchunks || 0),
                got: +(fill ? (fill.sc.got || 0) : 0) })
            D.c.rec = n
            n.c.Sent_D = D
            return D
        },
        resolved_fn: async (T, N, goners, neus) => {
            if (T.c.path.length - 1 !== 0) return
            for (const b of neus) {
                if (library.c.repli_on_neu) { await library.c.repli_on_neu(b, library) }
            }
            for (const a of goners) {
                if (library.c.repli_on_goner) { await library.c.repli_on_goner(a, library) }
            }
        },
    })
    return tree
//#endregion

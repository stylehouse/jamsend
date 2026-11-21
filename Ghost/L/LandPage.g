// LandPage.g — the land as a page: /Desk?I=<who>&G=Land, the code landscape (spec/Wordland_todo.md §0).  Waft:Everything's land
//  What wears `main:Land,role:hacker`, so the derived Ground/Land carries Main:Land and Role:hacker, Auto stands A:Land/w:Land on
//   Mundo, and its think is Land(A,w) below.  The Hackarium (/BigWordland) stands the same land inside a Book's Run House, with the
//    docks and Langui; this is the land with no Book under it — what it knows, said as rows, and its controls, which are the verbs.
//  Role hacker: a verb that writes is refused (Verb_run) and the tab claims no editor seat.  It DOES stand the wire (2026-11-18, the
//   owner: "the hacker page might want to have a remote runner, I see no reason why it has to be scared of the relay"): A:Wire /
//    w:Wire,hacker on the top House binds the relay's read-only player door, so the page hears what the server pushes (control:gen,
//     code moved → A:Code's tape; control:docindex) and runner_ask reaches it with --player=.  Only the wire — not an A:Lies, which
//      stands the whole Lies dock (tried 2026-11-18: a LIES panel and a stuck GhostList download on a folderless page).
//
//      A:Land / w:Land
//        %Census:Atlas,docs,mapped          ← what the code SAYS — files rostered, and mapped so far
//        %Census:Electrode,armed?,flavour?  ← what it DOES — the tap armed, and the build this tab stands its Books on
//        %Census:Lagoon                     ← the reader standing (its face, UI:Lagoon, sits beside this one)
//        %Exercise:<Book>,flows             ← each Book's measured edge set on disk (wormhole/Story/<Book>/Exercise, Electrode_exercise)
//
//  The face (L/LandFace.svelte) draws these and holds a hole for `:verb args` — `lagoon oath`, `electrode top`, `verbs`.
//   And panes: `%Pane:<n>,doc,line,at?` + `%Layout` — docs side by side, each its own CodeMirror (L/LandPane.svelte), aligned on a
//    method (`:pane …`, verbs_Land below; Wordland_todo §0 "ANSWERED" says why not Langui).
//   Building the flavour, arming, flavour on/off and pruning twins are the controls it grows next (Electrode_todo §0, PARKED).

IMPORT()
    import LandFace from "$lib/L/LandFace.svelte"
    import { ground_include, ground_closure, ground_loads } from "$lib/A/ground"
    import { land_map } from "$lib/L/land_map"
    import { land_see } from "$lib/L/land_see"
    import DOCINDEX from "$lib/O/spec/DocIndex.md?raw"
    // the hand-kept map, shipped with the code for a folderless page (a page with a folder reads the wormhole — fresher: vite's
    //  watcher ignores wormhole/, so this copy can lag until the server restarts, as Ground's shipped tocs do)
    const SHIPPED_WAFTS = import.meta.glob(['/wormhole/Ghost/Everything/toc.snap', '/wormhole/Ghost/*/*/toc.snap', '!/wormhole/Ghost/Rest/**'],
        { query: '?raw', import: 'default', eager: true })
    const LAND_GROUNDS = ['Land']
    const LAND_TELL_MS = 2000
    // a quiet this long between deliberate acts SUGGESTS a new slice (cut automatically, marked auto — merge it back if wrong)
    const LAND_SLICE_GAP_MS = 120000
    // how many neighbouring docs an erupt opens, busiest first
    const LAND_ERUPT_K = 3
    // how many of an area's docs open when it is pressed (the ones holding most of its main functions)
    const LAND_AREA_K = 4
    const LAND_PLAY_MS = 300          // a played creation's heart — its own clock decides what a beat means (the Workshop's HEART_MS)
    // what a hacker page may ask a runner (Land_ask): reading, running a Book ON THE RUNNER, and a catch there (Electrode's — capture
    //  on the runner, written nowhere; the Gardener commissions it) — never accept|reload|declare|poke
    const LAND_ASK_OPS = ['ping', 'state', 'steps', 'run', 'snap', 'minisnap', 'console', 'rungos', 'tapes', 'sees', 'catch']
    const LAND_ASK_MS = 20000

// Land — the page's think: the face once, the land's Ground once (with what it stands on — the cave wants the glass), then the rows
Land(A, w):
    this.Land_wire()
    if (!w.c.face) {
        w.c.face = 1
        let uis = this.oai_enroll(this, { watched: 'UIs' })
        uis.oai({ UI: 'Land' }, { component: LandFace })
    }
    if (!w.c.stood) {
        w.c.stood = 1
        // fire and forget, as Hackarium does: an include's eatfunc lands only on later ticks, and this think holds the mutex
        ground_include(this.top_House(), LAND_GROUNDS)
            .then((r) => {
                if (r.failed.length) console.log(`🗺 Land — ${r.failed.length} .g did not load: ${r.failed.join(' ')}`)
                this.i_elvisto(w, 'Land_grounded')
            })
            .catch((er) => console.log(`🗺 Land could not stand its Ground — ${String(er?.message ?? er)}`))
    }
    if (this.Land_tell(w)) w.c.ui?.commit?.()
    // the censuses move on their own passes and tell nobody, so the page looks again in a while
    if (w.c.tell_again) return
    w.c.tell_again = setTimeout(() => {
        w.c.tell_again = null
        this.main()
    }, LAND_TELL_MS)

// Land_wire — the relay channel and nothing else, each think (every step is idempotent): the live spine's transport (gen/N, as a code room rides it), the
//  channel (Lies_role reads w%hacker → the player door, never a seat), and its keepalive.  Not in a production build (Lies_player_seen)
Land_wire():
    let wire = this.top_House().oai({ A: 'Wire' }).oai({ w: 'Wire', hacker: 1 })
    this.Lies_transport_up(wire)
    this.Lies_channel_up(wire)
    this.Lies_keepalive(wire)
    return wire

// e_Land_grounded — the land's code is in: stand its worlds on the top House, where every reader looks them up by name, with the
//  reader's face on this page.  Then read what the Books measured, once
e_Land_grounded(A, w, e):
    let top = this.top_House()
    for (const name of ['Atlas', 'Electrode', 'Lagoon', 'Gardener']) {
        if (!top.Lies_ghost_get('Ghost/L/' + name + '.g')) continue
        let gw = top.oai({ A: name }).oai({ w: name })
        // the reader stands FACELESS here: LandFace draws its seek and opens hits as panes (Lagui is the pre-Stuffica
        //  rendering, polling on a leash, and its clicks go to Lies_ghost_pick — there is no A:Lies on this page)
        if (name === 'Lagoon') gw.c.faceless = 1
    }
    if (this.Ground_stand) this.Ground_stand(A, LAND_GROUNDS)
    this.Land_exercise_read(w)
    this.Land_map_read(w)
    this.i_elvisto(w, 'think')

// Land_say — one census row, moved only when what it reports moved.  kv's absent keys are dropped (a flag rides 1 or absent)
Land_say(w, name, kv):
    let row = w.oai({ Census: name })
    let moved = 0
    for (const k of Object.keys(kv)) {
        let v = kv[k]
        if (v == null) {
            if (row.sc[k] != null) {
                delete row.sc[k]
                moved = 1
            }
        } else if (row.sc[k] !== v) {
            row.sc[k] = v
            moved = 1
        }
    }
    if (moved) row.bump_version?.()
    return moved

// Land_tell — the census rows, off the worlds that keep them.  Returns whether any moved
Land_tell(w):
    let top = this.top_House()
    let moved = 0
    let aw = top.o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    if (aw) {
        let docs = aw.o({ Doc: 1 })
        let mapped = docs.filter((d) => d.o({ Map: 1 }).length).length
        let waiting = aw.o({ see: 'atlas' })[0]?.sc.waiting
        moved |= this.Land_say(w, 'Atlas', { docs: '' + docs.length, mapped: '' + mapped, waiting: waiting ? String(waiting) : null })
    }
    if (top.o({ A: 'Electrode' })[0] && this.Electrode_T) {
        let T = this.Electrode_T()
        moved |= this.Land_say(w, 'Electrode', { armed: T.armed ? 1 : null, flavour: top.c.flavour || null })
    }
    if (top.o({ A: 'Lagoon' })[0]) moved |= this.Land_say(w, 'Lagoon', {})
    // code moved (A:Code's tape, LiesLies Code_heard): how many builds the server pushed, and the last — the page stays on its own build
    let tape = top.o({ A: 'Codes' })[0]?.o({ A: 'Code' })[0]?.o({ w: 'Code' })[0]?.o({ TheAIO: 'moved' })[0]
    if (tape) {
        let heard = tape.o({ TheAHeard: 1 })
        let last = heard[heard.length - 1]
        let said = last ? String(last.sc.gen).split('/').pop() + (last.sc.dige ? '@' + String(last.sc.dige).slice(0, 8) : ' gone') : null
        moved |= this.Land_say(w, 'Code', { heard: '' + (tape.sc.heard || 0), last: said })
    }
    return moved

// Land_exercise_read — every Book's Exercise toc, read OUTSIDE Atime (a few hundred disk reads), landed by e_Land_exercised inside it
async Land_exercise_read(w):
    let nav = this.Atlas_nav ? this.Atlas_nav() : null
    if (!nav) return
    let books = await nav.dir_at('wormhole/Story')
    if (!books) return
    await books.expand()
    let got = []
    for (const b of books.directories) {
        let text = await nav.read_file('wormhole/Story/' + b.name + '/Exercise', 'toc.snap')
        if (!text) continue
        let m = /^Exercise:[^,\n]*,flows:(\d+)/m.exec(text)
        got.push({ book: b.name, flows: m ? m[1] : '?' })
    }
    w.c.exercise = got
    this.i_elvisto(w, 'Land_exercised')

e_Land_exercised(A, w, e):
    let got = w.c.exercise || []
    let have = new Set(got.map((x) => x.book))
    for (const row of w.o({ Exercise: 1 })) {
        if (!have.has(row.sc.Exercise)) w.drop(row)
    }
    for (const x of got) {
        let row = w.oai({ Exercise: x.book })
        if (row.sc.flows !== x.flows) row.sc.flows = x.flows
    }
    w.c.ui?.commit?.()

// Land_verb — the face's hole: `:verb args`, parsed as the cave's command line is (Lagoon_cave_command), run through Verb_run, the
//  gate the relay dispatch shares — so a writing verb is refused by name here, as in any hacker room
async Land_verb(w, line):
    let parts = String(line ?? '').trim().replace(/^:/, '').split(/\s+/).filter(Boolean)
    let name = parts.shift() || 'verbs'
    if (typeof this.Verb_run !== 'function') return { ok: false, result: { error: 'no verb registry on this tab' } }
    if (name === 'verbs') return { ok: true, result: this.Verbs_all().map((v) => `${v.name}${v.writes ? ' ✎' : ''} ${v.args || ''} — ${v.desc || ''}`) }
    let def = this.Verb_find(name)
    let ask = {}
    let pos = []
    for (const p of parts) {
        if (p.indexOf('--') === 0) {
            let kv = p.slice(2).split('=')
            ask[kv[0]] = kv.length > 1 ? kv.slice(1).join('=') : 1
        } else {
            pos.push(p)
        }
    }
    // args beginning `verb` or a choice list (`top|arm|…`) take the first positional as the verb; a lone choice is the name too
    //  (`flavour electrode` reads name, `electrode arm` reads verb)
    let first = String(def?.args || '').split(/\s+/)[0]
    if (def && (/^verb\b/.test(first) || first.indexOf('|') >= 0)) {
        if (pos[0]) ask.verb = pos[0]
        if (pos[1] || pos[0]) ask.name = pos[1] || pos[0]
        ask.args = pos
    } else if (pos[0]) {
        ask.name = pos[0]
    }
    return await this.Verb_run(w, name, ask, { hand: 1 })

// verbs_Land — the page's panes: several docs open at once, each its own CodeMirror (L/LandPane.svelte) with its own EditorState
//  — Langui is ONE view swapping states by a single foreground doc; here a pane stands alone, so there can be any number.  The
//   layout is particles on w:Land (`%Pane:<n>,doc,line,at?` in order, `%Layout:grid|row|column`); text rides each row's .c.
//  ALIGN is by a key, not by position: `align <method>` sets every pane's line to where that method is defined in its doc, and
//   each pane scrolls that line to its top — so the panes line up on it.  None writes: the page reads.
verbs_Land():
    let H = this
    return [
        { name: 'pane', where: 'terminal', writes: 0, args: 'open|close|align|arrange|code|fold|weave|erupt|aim|ghosts|area|see|play <path[:line]|method …|n|all|row|column|grid|n [method|line]|Book|off> [--at=method] [--reuse] [--code] [--off]',
          desc: 'panes — docs side by side as members (their objects) or CodeMirror (code n) · wires between them · weave <Book> colours the wires by its Exercise · see n|all — what each line does, and what a .g line becomes · play <Name> — a creation under Ghost/Play, living while you look at it',
          read: (w, a) => H.Land_pane_read(a),
          land: (w, a, got) => H.Land_pane_land(a, got) },
        { name: 'ask', where: 'terminal', writes: 0, args: 'ping|state|steps|run|snap|minisnap|console|rungos|tapes|sees|catch [Book|n|path|fn] [--to=<pub>] [--depth=n] [--tail=n] [--grep=re] [--n=k]',
          desc: 'ask a runner over this page’s wire, as runner_ask does — the relay lets it through only once this tab proved a cluster flock key; run drives the RUNNER, never this page',
          run: (w, a) => H.Land_ask(a) },
        { name: 'slice', where: 'terminal', writes: 0, args: 'cut|merge|split|go <k> [act]',
          desc: 'the slices of looking — cut one now · merge k into the one before · split k before its act i · go back to k (acting there branches)',
          run: (w, a) => H.Land_slice(a) },
    ]

// Land_ask — one runner_ask from THIS page, over its wire (Land_wire): the frame scripts/runner_ask.mjs sends, answered by the corr-matched
//  runner_ack the relay routes back (its ackBack) and Tribunal fans to w:Wire's on_control_list.  The relay's ASK GATE refuses a socket that
//   never proved a flock key at hello — so a page with no identity (no ?I=) or no flock key is told so, by the relay, in the answer.
//  The page stays on its own build; what it can do with the answer is look — the remote half of the save→running loop (AtheoryNexus §0.00)
async Land_ask(a):
    let op = String(a.verb || 'ping')
    if (LAND_ASK_OPS.indexOf(op) < 0) return { error: op + ' is not askable from a hacker page — only ' + LAND_ASK_OPS.join(' ') }
    let wire = this.top_House().o({ A: 'Wire' })[0]?.o({ w: 'Wire' })[0]
    let port = wire?.o({ transport: 1, type: 'websocket' })[0]?.c.port
    let ws = port?.ws
    if (!ws || ws.readyState !== 1) return { error: 'this page has no live wire to the relay' }
    let arg = a.args && a.args.length > 1 ? String(a.args[1]) : ''
    let ask = { op: op, client: 'land:' + (location?.pathname || 'page') }
    if (op === 'run') {
        if (!arg) return { error: 'run needs a Book' }
        ask.book = arg
    }
    if (op === 'snap') ask.n = Number(arg) || 1
    if (op === 'minisnap') ask.path = arg || 'mundo'
    if (a.depth) ask.depth = Number(a.depth)
    if (a.tail) ask.tail = Number(a.tail)
    if (a.grep) ask.grep = String(a.grep)
    // tapes (Theory.g, the cursor): how many arrivals per tape
    if (a.n) ask.n = Number(a.n)
    // catch (Electrode.g): the method, the query its C** must match, how many occasions, or --off
    if (op === 'catch') {
        if (arg) ask.name = arg
        if (a.when) ask.when = String(a.when)
        if (a.k) ask.k = Number(a.k)
        if (a.off) ask.off = 1
    }
    let to = a.to ? String(a.to) : 'runner'
    let corr = 'land-' + Date.now() + '-' + Math.random().toString(36).slice(2, 7)
    let hooks = (wire.c.on_control_list ??= [])
    let got = await new Promise((resolve) => {
        let timer = null
        let hear = (frame) => {
            if (frame?.control !== 'runner_ack' || String(frame.corr) !== corr || frame.phase === 'received') return
            done(frame)
        }
        let done = (frame) => {
            clearTimeout(timer)
            let i = hooks.indexOf(hear)
            if (i >= 0) hooks.splice(i, 1)
            resolve(frame)
        }
        hooks.push(hear)
        timer = setTimeout(() => done(null), LAND_ASK_MS)
        try {
            ws.send(JSON.stringify({ header: { type: 'runner_ask', from: 'player', to: to, seq: Date.now(), corr: corr }, ask: ask, corr: corr }))
        } catch (er) {
            done({ ok: false, result: { error: 'send failed — ' + String(er?.message ?? er) } })
        }
    })
    if (!got) return { error: 'no answer in ' + LAND_ASK_MS / 1000 + 's from ' + to }
    return { to: to, op: op, ok: got.ok !== false, result: got.result ?? got }

// the w:Land this page holds — a verb arrives on whichever w asked (the face's, or a relay's), so find it by name
Land_w():
    return this.top_House().o({ A: 'Land' })[0]?.o({ w: 'Land' })[0]

// where a method is defined, off Atlas's maps: [{ doc, line }], a .g first — the census already knows, no read
Land_def_at(method, only_doc):
    let aw = this.top_House().o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    let got = []
    if (!aw) {
        return got
    }
    for (const d of aw.o({ Doc: 1 })) {
        let path = String(d.sc.Doc)
        if (only_doc && path !== only_doc) continue
        let map = d.o({ Map: 1 })[0]
        if (!map) continue
        for (const def of map.o({ def: 1 })) {
            if (def.sc.method === method) got.push({ doc: path, line: Number(def.sc.line) || 1 })
        }
    }
    got.sort((p, q) => (/\.g$/.test(q.doc) ? 1 : 0) - (/\.g$/.test(p.doc) ? 1 : 0))
    return got

// the read half, outside Atime: for `open`, each named thing's text — a path (`Ghost/L/Atlas.g:120`) or a method (found by Atlas)
async Land_pane_read(a):
    if (a.verb === 'erupt') return this.Land_erupt_plan(a)
    if (a.verb === 'see') return await this.Land_see_read(a)
    if (a.verb === 'play') return await this.Land_play_read(a)
    if (a.verb !== 'open' && a.verb !== 'weave' && a.verb !== 'code') return {}
    let nav = this.Atlas_nav ? this.Atlas_nav() : null
    if (!nav) return { error: 'no repo on this tab — Atlas has no nav (open the page on a tab with a folder)' }
    if (a.verb === 'weave') return await this.Land_weave_read(nav, a)
    if (a.verb === 'code') {
        // a member opened as code wants its text — read it once, the first time
        let p = this.Land_w()?.o({ Pane: String(a.args && a.args[1] ? a.args[1] : a.name ?? '') })[0]
        if (!p || p.c.text) return {}
        let doc = String(p.sc.doc)
        let cut = doc.lastIndexOf('/')
        try {
            return { text: String(await nav.read_file(doc.slice(0, cut), doc.slice(cut + 1)) ?? '') }
        } catch (er) {
            return { text: '' }
        }
    }
    let names = a.args && a.args.length > 1 ? a.args.slice(1) : [a.name]
    let opened = []
    let missing = []
    for (const name of names) {
        if (!name) continue
        let m = /^(.*?)(?::(\d+))?$/.exec(String(name))
        let doc = m[1]
        let line = m[2] ? Number(m[2]) : 1
        let at = null
        if (doc.indexOf('/') < 0) {
            let defs = this.Land_def_at(doc)
            if (!defs.length) {
                missing.push(name)
                continue
            }
            at = doc
            doc = defs[0].doc
            line = defs[0].line
        }
        let cut = doc.lastIndexOf('/')
        let text = null
        try {
            text = await nav.read_file(doc.slice(0, cut), doc.slice(cut + 1))
        } catch (er) {
            text = null
        }
        if (text == null) {
            missing.push(name)
            continue
        }
        opened.push({ doc: doc, line: line, at: at || a.at || null, text: String(text) })
    }
    return { opened: opened, missing: missing }

// the land half, in Atime: the rows move, the face redraws
Land_pane_land(a, got):
    let w = this.Land_w()
    if (!w) return { error: 'no w:Land on this tab — the panes live on the land page (/Desk?G=Land)' }
    let verb = a.verb
    let said = null
    if (verb === 'open') {
        let n = 0
        for (const p of w.o({ Pane: 1 })) n = Math.max(n, Number(p.sc.Pane) || 0)
        let made = []
        for (const x of got.opened || []) {
            // --reuse (a seek hit): the last pane already on that doc moves to the line instead of a new one standing
            let have = a.reuse ? w.o({ Pane: 1 }).filter((p) => p.sc.doc === x.doc).slice(-1)[0] : null
            if (have) {
                have.sc.line = '' + x.line
                if (x.at) {
                    have.sc.at = x.at
                } else if (have.sc.at) {
                    delete have.sc.at
                }
                have.c.text = x.text
                have.bump_version?.()
                made.push(`${have.sc.Pane} ${x.doc}:${x.line} (moved)`)
                continue
            }
            n = n + 1
            let row = w.i({ Pane: '' + n, doc: x.doc, line: '' + x.line })
            if (x.at) row.sc.at = x.at
            if (a.code) row.sc.code = 1
            row.c.text = x.text
            made.push(`${n} ${x.doc}:${x.line}`)
        }
        said = { opened: made, missing: got.missing || [] }
    } else if (verb === 'area') {
        // an area of Everything opened: the docs its main functions live in, as members, those functions as each member's %Focus
        //  (bold, their beads open, the rest folded) — the busiest docs first, LAND_AREA_K of them
        let title = a.args && a.args.length > 1 ? a.args.slice(1).join(' ') : String(a.name ?? '')
        let area = w.o({ Area: title })[0]
        if (!area) return { error: `no area '${title}' — the map has: ${w.o({ Area: 1 }).map((x) => x.sc.Area).join(', ')}` }
        let by = new Map()
        for (const d of area.o({ Def: 1 })) {
            let doc = String(d.sc.doc || '')
            if (!doc) continue
            if (!by.has(doc)) by.set(doc, [])
            by.get(doc).push(String(d.sc.Def))
        }
        let docs = [...by.entries()].sort((p, q) => q[1].length - p[1].length)
        let n = 0
        for (const p of w.o({ Pane: 1 })) n = Math.max(n, Number(p.sc.Pane) || 0)
        let made = []
        for (const [doc, fns] of docs.slice(0, Number(a.k) || LAND_AREA_K)) {
            let p = w.o({ Pane: 1 }).filter((x) => x.sc.doc === doc)[0]
            if (!p) {
                n = n + 1
                p = w.i({ Pane: '' + n, doc: doc, line: '1' })
            }
            for (const fn of fns) p.oai({ Focus: fn })
            p.bump_version?.()
            made.push(`${p.sc.Pane} ${doc} (${fns.length})`)
        }
        said = { area: title, opened: made, more: docs.slice(Number(a.k) || LAND_AREA_K).map((x) => `${x[0]} (${x[1].length})`) }
    } else if (verb === 'aim') {
        // the Ground in view
        let name = String(a.args && a.args[1] ? a.args[1] : a.name ?? '')
        let aim = this.Land_aim(name)
        if (aim.unknown.length) return { error: `no Ground ${name}` }
        let row = w.o({ Aim: 1 })[0]
        if (row) w.drop(row)
        w.i({ Aim: name })
        said = { aim: name, chain: [...aim.chain].reverse().join(' ← '), loads: aim.loads.length }
    } else if (verb === 'ghosts') {
        // a Ground's own .g (not what it stands on), opened as members — the patch a Ground IS
        let name = String(a.args && a.args[1] ? a.args[1] : a.name ?? (w.o({ Aim: 1 })[0]?.sc.Aim ?? ''))
        let open = new Set(w.o({ Pane: 1 }).map((p) => String(p.sc.doc)))
        let n = 0
        for (const p of w.o({ Pane: 1 })) n = Math.max(n, Number(p.sc.Pane) || 0)
        let made = []
        for (const g of ground_loads(name)) {
            if (open.has(g)) continue
            n = n + 1
            w.i({ Pane: '' + n, doc: g, line: '1' })
            made.push(`${n} ${g}`)
        }
        said = { ghosts_of: name, opened: made }
    } else if (verb === 'erupt') {
        // the neighbours a pane (or a method) calls and is called by, opened as members — busiest first
        let n = 0
        for (const p of w.o({ Pane: 1 })) n = Math.max(n, Number(p.sc.Pane) || 0)
        let made = []
        for (const x of got.docs || []) {
            n = n + 1
            w.i({ Pane: '' + n, doc: x.doc, line: '1' })
            made.push(`${n} ${x.doc} (${x.out ? x.out + '→' : ''}${x.out && x.in ? ' ' : ''}${x.in ? '←' + x.in : ''})`)
        }
        said = { erupted: got.from, opened: made }
    } else if (verb === 'code' || verb === 'fold') {
        // a member opened as CodeMirror (at a method or a line), or folded back to its member
        let n = a.args && a.args[1] ? String(a.args[1]) : String(a.name ?? '')
        let p = w.o({ Pane: n })[0]
        if (!p) return { error: `no pane ${n}` }
        if (verb === 'fold') {
            if (p.sc.code) delete p.sc.code
        } else {
            p.sc.code = 1
            if (got.text != null && !p.c.text) p.c.text = got.text
            let at = a.args && a.args[2] ? String(a.args[2]) : null
            if (at && /^\d+$/.test(at)) {
                p.sc.line = at
            } else if (at) {
                let defs = this.Land_def_at(at, p.sc.doc)
                if (defs.length) {
                    p.sc.line = '' + defs[0].line
                    p.sc.at = at
                }
            }
        }
        p.bump_version?.()
        said = { pane: n, code: p.sc.code ? 1 : 0, line: p.sc.line }
    } else if (verb === 'play') {
        // stand the creation's world on the top House, open its doc seeing (reusing a pane already on it), arm the tap, give it a heart
        if (got.error) return { error: got.error }
        let top = this.top_House()
        let cw = top.oai({ A: got.name }).oai({ w: got.name })
        let p = w.o({ Pane: 1 }).filter((x) => x.sc.doc === got.doc).slice(-1)[0]
        if (!p) {
            let n = 0
            for (const x of w.o({ Pane: 1 })) n = Math.max(n, Number(x.sc.Pane) || 0)
            p = w.i({ Pane: '' + (n + 1), doc: got.doc, line: '1' })
        }
        p.sc.code = 1
        p.sc.see = 1
        if (got.text != null) p.c.text = got.text
        p.c.see = land_see(got.rows, p.c.text, got.gen)
        p.bump_version?.()
        let ew = top.o({ A: 'Electrode' })[0]?.o({ w: 'Electrode' })[0]
        let armed = false
        if (ew && this.Electrode_T && !this.Electrode_T().armed) {
            this.Electrode_arm(ew)
            armed = true
        }
        this.Land_play_heart(got.name, got.doc, cw)
        said = { playing: got.name, pane: p.sc.Pane, tap: armed ? 'armed now — the lines that run will light' : (ew ? 'already armed' : 'no Electrode here — no glow'),
            stop: 'close the pane (:pane close ' + p.sc.Pane + ') and it rests' }
    } else if (verb === 'see') {
        // rung 2, see: each pane's reading rides its .c (derived from Atlas's rows, never snapped); %Pane,see says it is on
        if (got.error) return { error: got.error }
        let seen = []
        for (const x of got.panes || []) {
            let p = w.o({ Pane: x.n })[0]
            if (!p) continue
            if (x.off) {
                if (p.sc.see) delete p.sc.see
                p.c.see = null
            } else {
                p.sc.see = 1
                p.sc.code = 1
                if (x.text != null && !p.c.text) p.c.text = x.text
                p.c.see = land_see(x.rows, x.text ?? p.c.text, x.gen)
                seen.push(p.sc.Pane + ' ' + p.sc.doc + ' — ' + Object.entries(p.c.see.count).map((kv) => kv[1] + ' ' + kv[0]).join(' ') + (x.gen ? ' · ' + Object.keys(p.c.see.compiled).length + ' lines compile to something else' : ''))
            }
            p.bump_version?.()
        }
        said = { seeing: seen, off: (got.panes || []).filter((x) => x.off).map((x) => x.n), unmapped: got.unmapped || [] }
    } else if (verb === 'weave') {
        // the Book whose Exercise colours the wires — or off
        let row = w.o({ Weave: 1 })[0]
        if (row) w.drop(row)
        w.c.weave = null
        if (got.book) {
            w.i({ Weave: got.book, flows: '' + got.flows.length })
            w.c.weave = new Set(got.flows)
        }
        said = { weave: got.book || 'off', flows: got.flows ? got.flows.length : 0 }
    } else if (verb === 'close') {
        let panes = w.o({ Pane: 1 })
        let which = a.name === 'all' ? panes : a.name ? panes.filter((p) => p.sc.Pane === String(a.name)) : panes.slice(-1)
        for (const p of which) w.drop(p)
        said = { closed: which.map((p) => p.sc.Pane) }
    } else if (verb === 'align') {
        if (!a.name) return { error: 'align on what? — :pane align <method>' }
        let lined = []
        let without = []
        for (const p of w.o({ Pane: 1 })) {
            let defs = this.Land_def_at(String(a.name), p.sc.doc)
            if (defs.length) {
                p.sc.line = '' + defs[0].line
                p.sc.at = String(a.name)
                lined.push(p.sc.Pane)
            } else {
                without.push(p.sc.Pane)
            }
            p.bump_version?.()
        }
        said = { aligned_on: a.name, lined: lined, without: without }
    } else if (verb === 'arrange') {
        let how = ['row', 'column', 'grid'].indexOf(String(a.name)) >= 0 ? String(a.name) : 'grid'
        let row = w.o({ Layout: 1 })[0]
        if (row) {
            row.sc.Layout = how
            row.bump_version?.()
        } else {
            w.i({ Layout: how })
        }
        said = { arranged: how }
    } else {
        return { error: `pane what? — open|close|align|arrange|code|fold|weave (got '${verb ?? ''}')` }
    }
    let wires = this.Land_wires(w)
    if (wires) said.wires = wires
    // a deliberate act that changed what is held is an Act in the current slice (Trail); a seek hit only moving a pane is a glance
    if (['open', 'close', 'align', 'weave', 'erupt', 'ghosts', 'aim', 'area', 'see', 'play'].indexOf(verb) >= 0) {
        let rest = a.args && a.args.length > 1 ? a.args.slice(1).join(' ') : String(a.name ?? '')
        this.Land_slice_note(w, (verb + ' ' + rest).trim(), a.reuse ? 1 : 0)
    }
    w.c.ui?.commit?.()
    return said

// Land_see_read — rung 2's read half, outside Atime: for each pane named (n, or all), its doc's %Map rows off Atlas — mapped now if
//  Atlas hasn't reached it yet (Atlas_map_one, the one generator) — and, for a .g, its .go beside it (src/lib/gen/<X>.go), whose lines
//   say what each .g line becomes.  --off (or a last arg 'off') turns it back off.
async Land_see_read(a):
    let w = this.Land_w()
    if (!w) return { error: 'no w:Land on this tab' }
    let args = a.args && a.args.length > 1 ? a.args.slice(1) : (a.name != null ? [String(a.name)] : [])
    let off = !!a.off || args[args.length - 1] === 'off'
    let want = args.filter((x) => x !== 'off')
    let panes = w.o({ Pane: 1 })
    let which = want.length === 0 || want[0] === 'all' ? panes : panes.filter((p) => want.indexOf(String(p.sc.Pane)) >= 0)
    if (!which.length) return { error: 'see which pane? — :pane see <n|all> [off]' }
    if (off) return { panes: which.map((p) => ({ n: String(p.sc.Pane), off: 1 })) }
    let nav = this.Atlas_nav ? this.Atlas_nav() : null
    if (!nav) return { error: 'no repo on this tab yet — Atlas has no nav' }
    let aw = this.top_House().o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    if (!aw) return { error: 'no A:Atlas standing — it keeps the maps a pane is read by' }
    let out = []
    let unmapped = []
    for (const p of which) {
        let got = await this.Land_see_doc(nav, aw, String(p.sc.doc), !!p.c.text)
        if (got.unmapped) unmapped.push(got.unmapped)
        out.push({ n: String(p.sc.Pane), rows: got.rows, text: got.text, gen: got.gen })
    }
    return { panes: out, unmapped: unmapped }

// one doc's reading for `see`: its %Map rows (mapped now if Atlas hasn't reached it), its text unless the pane has it, and for a .g its .go
async Land_see_doc(nav, aw, doc, have_text):
    let d = aw.o({ Doc: doc })[0]
    if (!d) d = aw.i({ Doc: doc })
    if (!d.o({ Map: 1 })[0]) await this.Atlas_map_one(aw, nav, d)
    let map = d.o({ Map: 1 })[0]
    let rows = map ? map.o({}).map((r) => r.sc) : []
    let cut = doc.lastIndexOf('/')
    let text = null
    if (!have_text) {
        try {
            text = String(await nav.read_file(doc.slice(0, cut), doc.slice(cut + 1)) ?? '')
        } catch (er) {
            text = null
        }
    }
    let gen = null
    let gm = /^Ghost\/(.+)\.g$/.exec(doc)
    if (gm) {
        let go = 'src/lib/gen/' + gm[1] + '.go'
        let gcut = go.lastIndexOf('/')
        try {
            gen = await nav.read_file(go.slice(0, gcut), go.slice(gcut + 1))
        } catch (er) {
            gen = null
        }
    }
    return { rows: rows, text: text, gen: gen == null ? null : String(gen), unmapped: map ? null : doc + (d.sc.error ? ' (' + d.sc.error + ')' : '') }

// Land_play_read — `:pane play <Name>`, the read half: a creation under Ghost/Play loaded onto this tab (its .go — the Workshop's
//  own load), and its doc read for seeing.  The land half stands its world, opens it seeing, arms the tap and gives it a heart.
async Land_play_read(a):
    let name = String(a.args && a.args[1] ? a.args[1] : a.name ?? '').trim()
    if (!/^[A-Z][A-Za-z0-9]*$/.test(name)) return { error: 'play which creation? — :pane play Ants (anything under Ghost/Play)' }
    let path = 'Ghost/Play/' + name + '.g'
    let top = this.top_House()
    if (typeof top[name] !== 'function') {
        let stood = await top.Lies_ghost_include(path)
        if (!stood) return { error: 'could not load ' + path + ' — is it compiled? (src/lib/gen/Play/' + name + '.go)' }
    }
    let nav = this.Atlas_nav ? this.Atlas_nav() : null
    let aw = top.o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    if (!nav || !aw) return { error: 'the creation is loaded, but seeing it needs Atlas and the repo — not here yet' }
    let got = await this.Land_see_doc(nav, aw, path, false)
    return { name: name, doc: path, rows: got.rows, text: got.text, gen: got.gen }

// A CREATION LIVES WHILE YOU LOOK AT IT: a targeted think a few times a second (the Workshop's heart), stopping itself the moment no
//  pane shows its doc or its world is gone — closing the pane is how you stop it
Land_play_heart(name, doc, cw):
    if (cw.c.heart) return
    let H = this
    let top = this.top_House()
    cw.c.heart = setInterval(() => {
        let still = top.o({ A: name })[0]?.o({ w: name })[0] === cw
        let w = H.Land_w()
        let looked = !!w && w.o({ Pane: 1 }).some((p) => p.sc.doc === doc)
        if (!still || !looked) {
            clearInterval(cw.c.heart)
            delete cw.c.heart
            return
        }
        top.i_elvisto(name + '/' + name, 'think')
    }, LAND_PLAY_MS)

// Land_weave_read — a Book's kept Exercise (Electrode_exercise's toc), outside Atime: the caller→callee pairs it measured
async Land_weave_read(nav, a):
    let book = String(a.args && a.args[1] ? a.args[1] : a.name ?? '')
    if (!book || book === 'off' || book === 'weave') return { book: null, flows: [] }
    let text = null
    try {
        text = await nav.read_file('wormhole/Story/' + book + '/Exercise', 'toc.snap')
    } catch (er) {
        text = null
    }
    if (!text) return { error: `no Exercise kept for ${book} — runner_sweep --exercise measures one` }
    let flows = []
    for (const line of String(text).split('\n')) {
        let m = /^\s+Flow,of:([^,]+)(?:,from:([^,]+))?\s*$/.exec(line)
        if (m && m[2]) flows.push(m[2] + '>' + m[1])
    }
    return { book: book, flows: flows }

// Land_wires — the %Wire rows between members: every call Atlas declares from a method in one pane to a method defined in another
//  (`%call,via,method`), plus — when a Book is woven — the measured pairs between panes the code never declared.  State is the
//   Book's word on it: ran · never (declared, not measured) · undeclared (measured, not declared); no Book, no state.  Rebuilt only
//    when the set moved.  Returns the count, or null when nothing changed
Land_wires(w):
    let aw = this.top_House().o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    let where = new Map()
    let calls = []
    for (const p of w.o({ Pane: 1 })) {
        let d = aw ? aw.o({ Doc: String(p.sc.doc) })[0] : null
        let map = d ? d.o({ Map: 1 })[0] : null
        if (!map) continue
        for (const def of map.o({ def: 1 })) {
            if (def.sc.method && !where.has(def.sc.method)) where.set(def.sc.method, p.sc.Pane)
        }
        for (const c of map.o({ call: 1 })) {
            if (c.sc.via && c.sc.method) calls.push([c.sc.via, c.sc.method])
        }
    }
    let flows = w.c.weave || null
    let want = new Map()
    for (const [from, to] of calls) {
        let pa = where.get(from)
        let pb = where.get(to)
        if (!pa || !pb || pa === pb) continue
        let k = from + '>' + to
        // intensity: how many call sites the code declares for this pair
        if (want.has(k)) {
            want.get(k).n = want.get(k).n + 1
            continue
        }
        let state = flows ? (flows.has(k) ? 'ran' : 'never') : ''
        want.set(k, { from: from, to: to, from_pane: pa, to_pane: pb, state: state, n: 1 })
    }
    if (flows) {
        for (const k of flows) {
            if (want.has(k)) continue
            let [from, to] = k.split('>')
            let pa = where.get(from)
            let pb = where.get(to)
            if (!pa || !pb || pa === pb) continue
            want.set(k, { from: from, to: to, from_pane: pa, to_pane: pb, state: 'undeclared', n: 1 })
        }
    }
    let have = w.o({ Wire: 1 })
    let sig = (x) => `${x.from}>${x.to}@${x.from_pane}>${x.to_pane}:${x.state || ''}*${x.n || 1}`
    let had = new Set(have.map((r) => sig(r.sc)))
    let same = had.size === want.size
    if (same) {
        for (const x of want.values()) {
            if (!had.has(sig(x))) same = false
        }
    }
    if (same) return null
    for (const r of have) w.drop(r)
    for (const x of want.values()) {
        let row = w.i({ Wire: 1, from: x.from, to: x.to, from_pane: x.from_pane, to_pane: x.to_pane, n: '' + x.n })
        if (x.state) row.sc.state = x.state
    }
    return want.size

// Land_erupt_plan — read off Atlas (outside Atime; reads only): which docs hold the other ends of a pane's calls, or one method's.
//  Out-edges are the calls its methods make to defs elsewhere; in-edges are calls elsewhere to its methods.  Ranked by both
Land_erupt_plan(a):
    let w = this.Land_w()
    let aw = this.top_House().o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    if (!w || !aw) return { error: 'no w:Land or no A:Atlas here' }
    let what = String(a.args && a.args[1] ? a.args[1] : a.name ?? '')
    let pane = w.o({ Pane: what })[0]
    let own = pane ? String(pane.sc.doc) : null
    let mine = new Set()
    let def_doc = new Map()
    for (const d of aw.o({ Doc: 1 })) {
        let map = d.o({ Map: 1 })[0]
        if (!map) continue
        let path = String(d.sc.Doc)
        for (const def of map.o({ def: 1 })) {
            let m = def.sc.method
            if (!m) continue
            if (!def_doc.has(m) || (/\.g$/.test(path) && !/\.g$/.test(def_doc.get(m)))) def_doc.set(m, path)
            if (own && path === own) mine.add(m)
        }
    }
    if (!own) {
        if (!def_doc.has(what)) return { error: `erupt what? — a pane number or a method (${what} is neither)` }
        mine.add(what)
        own = def_doc.get(what)
    }
    let open = new Set(w.o({ Pane: 1 }).map((p) => String(p.sc.doc)))
    let tally = new Map()
    // a .ts holds the House's own primitives (o, i, oai, top_House) that every ghost calls — the join's rule: skip them unless --all
    let bump = (doc, dir) => {
        if (!doc || doc === own || open.has(doc)) return
        if (!a.all && /\.ts$/.test(doc)) return
        let t = tally.get(doc)
        if (!t) {
            t = { doc: doc, out: 0, in: 0 }
            tally.set(doc, t)
        }
        t[dir] = t[dir] + 1
    }
    for (const d of aw.o({ Doc: 1 })) {
        let map = d.o({ Map: 1 })[0]
        if (!map) continue
        let path = String(d.sc.Doc)
        for (const c of map.o({ call: 1 })) {
            if (!c.sc.via || !c.sc.method) continue
            if (mine.has(c.sc.via) && path === own) bump(def_doc.get(c.sc.method), 'out')
            if (mine.has(c.sc.method) && path !== own) bump(path, 'in')
        }
    }
    let k = Number(a.k) || LAND_ERUPT_K
    let docs = [...tally.values()].sort((p, q) => (q.out + q.in) - (p.out + p.in)).slice(0, k)
    return { from: pane ? `pane ${what} (${own})` : what, docs: docs }

// Land_slice_note — a deliberate act joins the current slice, or begins one: by hand (`slice cut` sets w.c.slice_cut), or by a quiet
//  longer than LAND_SLICE_GAP_MS (then marked auto — a suggestion the user can merge back).  The slice's MATTER is its %Doc rows,
//   the docs held over its acts; its REASON is its %Act rows, in order.  Acting after `slice go` branches: the new slice says from:
Land_slice_note(w, reason, glance):
    let now = Date.now()
    let slices = w.o({ Slice: 1 })
    let cur = slices.slice(-1)[0]
    let quiet = cur && cur.c.t_last ? now - cur.c.t_last : 0
    if (!cur || w.c.slice_cut || quiet > LAND_SLICE_GAP_MS) {
        let k = 0
        for (const s of slices) k = Math.max(k, Number(s.sc.Slice) || 0)
        cur = w.i({ Slice: '' + (k + 1) })
        if (!w.c.slice_cut && slices.length) cur.sc.auto = 1
        if (w.c.branch_from) cur.sc.from = w.c.branch_from
        w.c.slice_cut = null
        w.c.branch_from = null
    }
    cur.c.t_last = now
    let docs = w.o({ Pane: 1 }).map((p) => String(p.sc.doc))
    let act = cur.i({ Act: reason, docs: docs.join(' ') })
    if (glance) act.sc.glance = 1
    // +time (Story_future §13.4): a doc the slice before also held is CARRIED; one it didn't is fresh here (not `new` — a session key the encoder strips)
    // read the list again: a slice minted just now is not in `slices`
    let all = w.o({ Slice: 1 })
    let at = all.indexOf(cur)
    let before = at > 0 ? all[at - 1] : null
    for (const d of docs) {
        if (cur.o({ Doc: d })[0]) continue
        let row = cur.i({ Doc: d })
        if (!before || !before.o({ Doc: d })[0]) row.sc.fresh = 1
    }
    cur.bump_version?.()

// Land_slice_matter — a slice's %Doc rows re-derived from its acts (after a merge or a split moved acts between slices)
Land_slice_matter(s):
    for (const d of s.o({ Doc: 1 })) s.drop(d)
    let seen = new Set()
    for (const act of s.o({ Act: 1 })) {
        for (const d of String(act.sc.docs || '').split(' ')) {
            if (d && !seen.has(d)) {
                seen.add(d)
                s.i({ Doc: d })
            }
        }
    }
    s.bump_version?.()

// Land_slice — the slices reshaped by hand: cut (the next act begins a slice) · merge k (into the one before it) · split k i (acts
//  from i on become a new slice after k) · go k (the panes become k's matter, as members; the next act branches from k)
Land_slice(a):
    let w = this.Land_w()
    if (!w) return { error: 'no w:Land on this tab' }
    let verb = String(a.verb ?? '')
    let args = a.args || [verb, a.name]
    let k = String(args[1] ?? a.name ?? '')
    let slices = w.o({ Slice: 1 })
    let s = slices.filter((x) => x.sc.Slice === k)[0]
    let said = null
    if (verb === 'cut') {
        w.c.slice_cut = 1
        said = { cut: 'the next act begins a slice' }
    } else if (verb === 'merge') {
        let at = slices.indexOf(s)
        if (at < 1) return { error: `merge what? — a slice with one before it (got ${k})` }
        let into = slices[at - 1]
        for (const act of s.o({ Act: 1 })) into.i({ ...act.sc })
        w.drop(s)
        this.Land_slice_matter(into)
        said = { merged: k, into: into.sc.Slice }
    } else if (verb === 'split') {
        if (!s) return { error: `no slice ${k}` }
        let i = Number(args[2] ?? a.at)
        let acts = s.o({ Act: 1 })
        if (!(i > 0 && i < acts.length)) return { error: `split ${k} where? — an act index 1..${acts.length - 1}` }
        let n = 0
        for (const x of slices) n = Math.max(n, Number(x.sc.Slice) || 0)
        // a new slice placed right after k: everything after k is re-minted behind it, so order on w stays file order
        let tail = slices.slice(slices.indexOf(s) + 1)
        let neu = w.i({ Slice: '' + (n + 1) })
        for (const act of acts.slice(i)) {
            neu.i({ ...act.sc })
            s.drop(act)
        }
        for (const x of tail) {
            let again = w.i({ ...x.sc })
            for (const kid of x.o()) again.i({ ...kid.sc })
            w.drop(x)
        }
        this.Land_slice_matter(s)
        this.Land_slice_matter(neu)
        said = { split: k, at: i, into: neu.sc.Slice }
    } else if (verb === 'go') {
        if (!s) return { error: `no slice ${k}` }
        for (const p of w.o({ Pane: 1 })) w.drop(p)
        let n = 0
        for (const d of s.o({ Doc: 1 })) {
            n = n + 1
            w.i({ Pane: '' + n, doc: String(d.sc.Doc), line: '1' })
        }
        w.c.slice_cut = 1
        w.c.branch_from = k
        this.Land_wires(w)
        said = { went: k, panes: n }
    } else {
        return { error: `slice what? — cut|merge|split|go (got '${verb}')` }
    }
    w.c.ui?.commit?.()
    return said

// Land_map_read — the top-down view (src/lib/L/land_map.ts): Waft:Everything's areas joined to DocIndex's topics, read OUTSIDE Atime
//  through Atlas's nav when this tab has a folder, else from the copy shipped with the code; landed as rows by e_Land_mapped
async Land_map_read(w):
    let nav = this.Atlas_nav ? this.Atlas_nav() : null
    let toc = async (key) => {
        if (nav) {
            try {
                let t = await nav.read_file('wormhole/' + key, 'toc.snap')
                if (t) return String(t)
            } catch (er) {
                // fall through to the shipped copy
            }
        }
        return SHIPPED_WAFTS['/wormhole/' + key + '/toc.snap']
    }
    w.c.map = await land_map(toc, DOCINDEX)
    if (w.c.map.problems.length) console.log('🗺 Land map — ' + w.c.map.problems.join(' · '))
    this.i_elvisto(w, 'Land_mapped')

//  %Area:<title>,waft,ground?,stands?,sec?,main?,hue,desc   ← an area of Everything, in DocIndex's section
//    %Topic:<title>,doc,n · %Def:<method>,doc?,desc? · %Cites:<path> · %Tests:<Book>
//  %Aim:<Ground>                                            ← the Ground in view: what the page measures and builds for
e_Land_mapped(A, w, e):
    let map = w.c.map
    if (!map) return
    for (const row of w.o({ Area: 1 })) w.drop(row)
    for (const a of map.areas) {
        let row = w.i({ Area: a.title, waft: a.waft, hue: '' + a.hue })
        if (a.ground) row.sc.ground = a.ground
        if (a.stands.length) row.sc.stands = a.stands.join('|')
        if (a.sec) row.sc.sec = a.sec
        if (a.main) row.sc.main = a.main
        if (a.desc) row.sc.desc = a.desc
        for (const t of a.topics) row.i({ Topic: t.title, doc: t.doc, n: t.n })
        for (const d of a.defs) {
            let r = row.i({ Def: d.method })
            if (d.doc) r.sc.doc = d.doc
            if (d.desc) r.sc.desc = d.desc
        }
        for (const c of a.cites) row.i({ Cites: c })
        for (const b of a.books) row.i({ Tests: b })
    }
    if (!w.o({ Aim: 1 })[0]) w.i({ Aim: 'Land' })
    w.c.ui?.commit?.()

// Land_aim — the Ground in view: its closure (what it stands on, Core first) and every .g that closure loads — the set the page
//  addresses Electrode by (its measuring twin is Hacky/<Name>), and the set `ghosts` opens
Land_aim(name):
    let { order, unknown } = ground_closure([name])
    let loads = []
    for (const step of order) {
        for (const p of ground_loads(step.name)) {
            if (loads.indexOf(p) < 0) loads.push(p)
        }
    }
    return { name: name, chain: order.map((x) => x.name), loads: loads, unknown: unknown }

// Land_reach — one method's neighbourhood, off Atlas (sync — a press, never a sweep): who calls it and what it calls, grouped by
//  the doc each lives in, busiest first.  The light rendering a member draws when a def is pressed, to pull panes in from
Land_reach(method, own):
    let aw = this.top_House().o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]
    if (!aw) return { error: 'no A:Atlas standing' }
    let def_doc = new Map()
    let callers = new Map()
    let callees = []
    for (const d of aw.o({ Doc: 1 })) {
        let map = d.o({ Map: 1 })[0]
        if (!map) continue
        let path = String(d.sc.Doc)
        for (const def of map.o({ def: 1 })) {
            let m = def.sc.method
            if (m && (!def_doc.has(m) || (/\.g$/.test(path) && !/\.g$/.test(def_doc.get(m))))) def_doc.set(m, path)
        }
        for (const c of map.o({ call: 1 })) {
            if (c.sc.method === method && c.sc.via) {
                if (!callers.has(path)) callers.set(path, new Map())
                let g = callers.get(path)
                g.set(c.sc.via, (g.get(c.sc.via) || 0) + 1)
            }
            if (c.sc.via === method && c.sc.method && (!own || path === own)) callees.push(c.sc.method)
        }
    }
    let out_by = new Map()
    for (const m of callees) {
        let doc = def_doc.get(m)
        if (!doc) continue
        if (!out_by.has(doc)) out_by.set(doc, new Map())
        let g = out_by.get(doc)
        g.set(m, (g.get(m) || 0) + 1)
    }
    let shape = (by) => [...by.entries()].map(([doc, g]) => ({ doc: doc, n: [...g.values()].reduce((p, q) => p + q, 0),
        methods: [...g.entries()].sort((p, q) => q[1] - p[1]).map((x) => x[0]) })).sort((p, q) => q.n - p.n)
    return { method: method, doc: own || def_doc.get(method) || '', callers: shape(callers), callees: shape(out_by) }

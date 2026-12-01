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
    import { calls_graph, calls_touches } from "$lib/L/land_calls"
    import { patch_saw } from "$lib/L/cytoss_patch"
    import { kinds_census, kinds_declared, kinds_fold, facts_new, kinds_seen, kinds_unseen, kinds_undeclared, as_said, world_for } from "$lib/L/land_kinds"
    import DOCINDEX from "$lib/O/spec/DocIndex.md?raw"
    // the hand-kept map, shipped with the code for a folderless page (a page with a folder reads the wormhole — fresher: vite's
    //  watcher ignores wormhole/, so this copy can lag until the server restarts, as Ground's shipped tocs do)
    const SHIPPED_WAFTS = import.meta.glob(['/wormhole/Ghost/Everything/toc.snap', '/wormhole/Ghost/*/*/toc.snap', '!/wormhole/Ghost/Rest/**'],
        { query: '?raw', import: 'default', eager: true })
    const LAND_GROUNDS = ['Land']
    const LAND_TELL_MS = 2000
    // a quiet this long between deliberate acts SUGGESTS a new slice (cut automatically, marked auto — merge it back if wrong)
    const LAND_SLICE_GAP_MS = 120000
    const LAND_JOURNEY_MAX = 60       // steps the journey keeps (its safe steps always)
    // how many neighbouring docs an erupt opens, busiest first
    const LAND_ERUPT_K = 3
    // how many of an area's docs open when it is pressed (the ones holding most of its main functions)
    const LAND_AREA_K = 4
    const LAND_CALLS_EVERY = 1000     // how often a calls pane takes its dump from this tab's runner, unless --every= says
    const LAND_PLAY_MS = 100          // a played creation's heart — fine enough that its OWN clock (STEP_MS) is the step it takes: at 300 a 700ms gate stepped every 900
    // what a hacker page may ask a runner (Land_ask): reading, running a Book ON THE RUNNER, and a catch there (Electrode's — capture
    //  on the runner, written nowhere; the Gardener commissions it) — never accept|reload|declare|poke
    const LAND_ASK_OPS = ['ping', 'state', 'steps', 'run', 'snap', 'minisnap', 'console', 'rungos', 'tapes', 'sees', 'catch']
    const LAND_ASK_MS = 20000
    const LAND_KINDS_MS = 1000        // how often the observer looks at a world a pane shows
    const LAND_KINDS_LEARNT = 16      // the newest facts kept as %Learnt sentences
    const LAND_PLAY_KEEP_MS = 5000    // how often a played creation is kept in the stash (when it changed)
    const PLAY_DIR_LAND = 'Ghost/Play'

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
        // the page says it is starting — a %Starting row the face spins on, until the session has resumed (owner: "can we make it spinner
        //  while starting up? it's a bit confusing for a few seconds there")
        w.oai({ Starting: 1 }).sc.doing = 'standing the land — its readers, its tap, its census'
        // fire and forget, as Hackarium does: an include's eatfunc lands only on later ticks, and this think holds the mutex
        ground_include(this.top_House(), LAND_GROUNDS)
            .then((r) => {
                if (r.failed.length) console.log(`🗺 Land — ${r.failed.length} .g did not load: ${r.failed.join(' ')}`)
                this.i_elvisto(w, 'Land_grounded')
            })
            .catch((er) => console.log(`🗺 Land could not stand its Ground — ${String(er?.message ?? er)}`))
    }
    this.Land_journey_code(w)
    this.Land_kinds_watch(w)
    this.Land_play_keep(w)
    if (this.Land_tell(w)) w.c.ui?.commit?.()
    this.Land_session_keep(w)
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
    this.Land_session_resume(w)

// THE SESSION RESUMES (owner 2026-11-22: "can we make the sessions of this thing resume as well?").  A session is the verbs that would
//  make the screen again — the panes in order, what each holds (a doc at a line, a creation playing, a graph, a world, a find, the kinds
//   lit) — kept in the House's stash (top.stashed.land, Dexie: the one durable home a tab has) whenever it changes, and replayed once the
//    page has stood its Ground.  Verbs, not rows: a replay goes through the same doors a hand does, so a stale doc just answers an error.
//     `@<doc>` in a kept verb is the pane on that doc, found at replay (pane numbers are re-dealt).
Land_session_of(w):
    let out = []
    for (const p of w.o({ Pane: 1 })) {
        let doc = String(p.sc.doc ?? '')
        let play = p.o({ Play: 1 })[0]
        if (play) {
            out.push(':pane play ' + play.sc.Play)
            if (play.sc.paused) out.push(':pane pause @' + doc)
            for (const k of p.o({ Kind: 1 })) out.push(':pane kind ' + k.sc.Kind)
        } else if (p.sc.calls) {
            out.push(':pane calls ' + p.sc.calls)
        } else if (p.sc.world) {
            out.push(':pane world ' + p.sc.world)
        } else if (p.sc.data) {
            out.push(':pane data ' + p.sc.data)
        } else if (p.sc.tour) {
            out.push(':pane tour ' + p.sc.tour)
        } else if (p.sc.find != null) {
            out.push(':pane find ' + p.sc.find + (p.sc.in ? ' --in=' + p.sc.in : ''))
            if (p.sc.all) out.push(':pane widen')
        } else if (doc && doc[0] !== '(') {
            out.push(':pane open ' + doc + ':' + (Number(p.sc.line) || 1) + (p.sc.code ? ' --code' : '') + (p.sc.at ? ' --at=' + p.sc.at : ''))
            if (p.sc.see) out.push(':pane see @' + doc)
        }
    }
    let layout = String(w.o({ Layout: 1 })[0]?.sc.Layout ?? 'grid')
    if (layout !== 'grid') out.push(':pane arrange ' + layout)
    // a creation's play brings its graph: keep each verb once
    return out.filter((x, ix) => out.indexOf(x) === ix)

// keep it when it changed — only once this page has resumed (or there was nothing to resume), so a fresh page never wipes the kept one
Land_session_keep(w):
    if (!w.c.resumed) return
    let top = this.top_House()
    if (!top.stashed) return
    let verbs = this.Land_session_of(w)
    let journey = this.Land_journey_of(w)
    let was = top.stashed.land
    if (was && JSON.stringify(was.verbs) === JSON.stringify(verbs) && JSON.stringify(was.journey ?? []) === JSON.stringify(journey)) return
    top.stashed.land = { verbs: verbs, journey: journey, at: Date.now() }

// once: replay the kept session, if this page holds no panes yet
async Land_session_resume(w):
    if (w.c.resumed || w.c.resuming) return
    w.c.resuming = 1
    let top = this.top_House()
    let verbs = top.stashed?.land?.verbs
    // the journey comes back first, as rows, so the replay below is not a second copy of it — and the resume itself is a step
    if (!w.o({ Step: 1 }).length) this.Land_journey_restore(w, top.stashed?.land?.journey)
    // what the observers had learnt, before any pane makes them look again
    this.Land_kinds_thaw(w)
    if (Array.isArray(verbs) && verbs.length) this.Land_journey_mint(w, { verb: '(resumed)', resumed: '' + verbs.length })
    if (Array.isArray(verbs) && verbs.length && !w.o({ Pane: 1 }).length) {
        let st = w.o({ Starting: 1 })[0]
        if (st) st.sc.doing = 'bringing back where you were — ' + verbs.length + ' step' + (verbs.length === 1 ? '' : 's')
        w.c.ui?.commit?.()
        console.log('🗺 Land resumes ' + verbs.length + ' verb(s): ' + verbs.join(' · '))
        for (const v of verbs) {
            let line = String(v)
            let m = /@(\S+)/.exec(line)
            if (m) {
                let p = w.o({ Pane: 1 }).find((x) => x.sc.doc === m[1])
                if (!p) continue
                line = line.replace(m[0], String(p.sc.Pane))
            }
            try {
                let r = await this.Land_verb(w, line)
                if (r && r.ok === false) console.log('🗺 Land resume: ' + line + ' — ' + JSON.stringify(r.result ?? r).slice(0, 160))
            } catch (er) {
                console.log('🗺 Land resume: ' + line + ' threw — ' + String(er?.message ?? er))
            }
        }
    }
    w.c.resumed = 1
    delete w.c.resuming
    for (const st of w.o({ Starting: 1 })) w.drop(st)
    w.c.ui?.commit?.()

// THE JOURNEY (owner 2026-11-23: "resume as C means Waft captures what we're doing and controls it… an attention trail going on… always on
//  the screen… hold the latest thing we're doing, and the breadcrumb back to where we'd call sane|safe… TheACode moving into place").
//   A straight list first: one row per step, in order, on w:Land — the journey IS these rows, and the stash keeps them (resume as C):
//    %Step:<n>,verb          ← a verb a hand applied (Land_verb), err:1 if it answered an error
//    %Step:<n>,code,dige     ← ⧉ a played creation's code moved into place (its %TheACode dige changed under it)
//    %Step:<n>,verb,resumed  ← the page came back, replaying that many verbs · went:<k> — went back to safe step k
//     from:<k>               ← a step on the branch from safe step k (every step after a ↶, until the next)
//     note:<text>            ← ✎ what the hand wrote on that step
//     safe:1 + %Back:<verb>… ← ◉ sane to come back to: the verbs that make the screen as it was then (Land_session_of)
//   The face (LandJourney.svelte) draws it fixed at the top left, over whatever else is there.  Branching is owed (HackTe §0).
Land_journey_mint(w, sc, r):
    let n = 0
    for (const s of w.o({ Step: 1 })) n = Math.max(n, Number(s.sc.Step) || 0)
    // A BRANCH: after going back to safe k, every step is on a branch from k (until the next ↶) — the latest step says which
    let prev = w.o({ Step: 1 }).slice(-1)[0]
    let from = prev ? (prev.sc.went || prev.sc.from) : null
    let st = w.i({ Step: '' + (n + 1), ...sc })
    if (from && !st.sc.went) st.sc.from = String(from)
    if (r && (r.ok === false || r.result?.error || r.result?.refused)) st.sc.err = 1
    st.c.t = Date.now()
    // a long trail keeps its safe steps and forgets the oldest of the rest
    let steps = w.o({ Step: 1 })
    let extra = steps.length - LAND_JOURNEY_MAX
    for (const old of steps) {
        if (extra <= 0) break
        if (old.sc.safe) continue
        w.drop(old)
        extra = extra - 1
    }
    w.c.ui?.commit?.()
    this.Land_session_keep(w)
    return st

// the journey as plain rows for the stash (a safe step's %Back verbs ride beside its sc), and back again
Land_journey_of(w):
    return w.o({ Step: 1 }).map((s) => {
        let row = { ...s.sc }
        if (s.sc.safe) row.backs = s.o({ Back: 1 }).map((b) => String(b.sc.Back))
        return row
    })

Land_journey_restore(w, rows):
    if (!Array.isArray(rows)) return
    for (const row of rows) {
        let sc = {}
        for (const k of Object.keys(row)) {
            if (k !== 'backs' && row[k] != null) sc[k] = String(row[k])
        }
        if (!sc.Step) continue
        let st = w.i(sc)
        for (const b of row.backs || []) st.i({ Back: String(b) })
    }

// the step k, or the latest
Land_journey_at(w, k):
    let steps = w.o({ Step: 1 })
    return k ? steps.find((s) => s.sc.Step === String(k)) : steps[steps.length - 1]

// :journey safe|note|back|clear — the trail's own controls (not steps themselves)
Land_journey(a):
    let w = this.Land_w()
    if (!w) return { error: 'no w:Land on this tab' }
    let verb = String(a.verb ?? '')
    let args = a.args || [verb]
    let said = null
    if (verb === 'safe') {
        // where you are now is sane: the latest step remembers the verbs that make this screen
        let st = this.Land_journey_at(w, null) || this.Land_journey_mint(w, { verb: '(here)' })
        for (const b of st.o({ Back: 1 })) st.drop(b)
        let verbs = this.Land_session_of(w)
        for (const v of verbs) st.i({ Back: v })
        st.sc.safe = 1
        st.bump_version?.()
        said = { safe: st.sc.Step, verbs: verbs.length }
    } else if (verb === 'note') {
        let st = this.Land_journey_at(w, a.at)
        if (!st) return { error: 'no step to write on yet' }
        let text = args.slice(1).join(' ').trim()
        if (text) {
            st.sc.note = text
        } else if (st.sc.note) {
            delete st.sc.note
        }
        st.bump_version?.()
        said = { step: st.sc.Step, note: text || null }
    } else if (verb === 'back') {
        let k = args[1]
        let safes = w.o({ Step: 1 }).filter((s) => s.sc.safe)
        let st = k ? safes.find((s) => s.sc.Step === String(k)) : safes[safes.length - 1]
        if (!st) return { error: k ? `step ${k} is not marked safe` : 'no safe step yet — :journey safe marks where you are' }
        // this runs INSIDE the House's think (a verb is an elvis), and each replayed verb is an elvis of its own — so the replay is let go
        //  to run after this think, never awaited here (awaiting it would wait on the mutex this think holds)
        this.Land_journey_back(w, st)
        said = { going: st.sc.Step, verbs: st.o({ Back: 1 }).length }
    } else if (verb === 'clear') {
        let gone = 0
        for (const s of w.o({ Step: 1 })) {
            if (s.sc.safe) continue
            w.drop(s)
            gone = gone + 1
        }
        said = { forgot: gone }
    } else {
        return { error: `journey what? — safe|note|back|clear (got '${verb}')` }
    }
    w.c.ui?.commit?.()
    this.Land_session_keep(w)
    return said

// going back to a safe step: close every pane, replay its verbs through the same doors a hand does — not steps of their own (w.c.resuming)
//  — then one step saying so
async Land_journey_back(w, st):
    if (w.c.resuming) return
    let verbs = st.o({ Back: 1 }).map((b) => String(b.sc.Back))
    w.c.resuming = 1
    let failed = []
    try {
        await this.Land_verb(w, ':pane close all')
        for (const v of verbs) {
            let r = await this.Land_verb(w, v)
            if (r && (r.ok === false || r.result?.error)) failed.push(v)
        }
    } catch (er) {
        failed.push(String(er?.message ?? er))
    } finally {
        delete w.c.resuming
    }
    let step = this.Land_journey_mint(w, { verb: ':journey back ' + st.sc.Step, went: st.sc.Step })
    if (failed.length) step.sc.note = 'did not come back: ' + failed.join(' · ')

// ⧉ code moving into place: a played creation's %TheACode dige changed under it (Theory re-stood it on a new build) — a step of its own.
//  The first sight of a dige is where it started, not a move
Land_journey_code(w):
    let top = this.top_House()
    for (const p of w.o({ Pane: 1 })) {
        let play = p.o({ Play: 1 })[0]
        if (!play) continue
        let name = String(play.sc.Play)
        let dige = String(top.o({ A: name })[0]?.o({ TheACode: 1 })[0]?.sc.dige ?? '')
        if (!dige) continue
        if (play.c.dige_seen == null || play.c.dige_seen === dige) {
            play.c.dige_seen = dige
            continue
        }
        play.c.dige_seen = dige
        this.Land_journey_mint(w, { code: name, dige: dige.slice(0, 6) })
    }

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
        // …and every positional word, so a verb of two args gets its second (`:tune regrow 2`, `:poke Snail_2 graze` — the second was dropped)
        ask.args = pos
    }
    let r = await this.Verb_run(w, name, ask, { hand: 1 })
    // every verb a hand applies is a step on the journey — not a replay (resume, going back), not the journey's own controls
    if (!w.c.resuming && name !== 'journey') this.Land_journey_mint(w, { verb: String(line).trim() }, r)
    return r

// verbs_Land — the page's panes: several docs open at once, each its own CodeMirror (L/LandPane.svelte) with its own EditorState
//  — Langui is ONE view swapping states by a single foreground doc; here a pane stands alone, so there can be any number.  The
//   layout is particles on w:Land (`%Pane:<n>,doc,line,at?` in order, `%Layout:grid|row|column`); text rides each row's .c.
//  ALIGN is by a key, not by position: `align <method>` sets every pane's line to where that method is defined in its doc, and
//   each pane scrolls that line to its top — so the panes line up on it.  None writes: the page reads.
verbs_Land():
    let H = this
    return [
        { name: 'pane', where: 'terminal', writes: 0, args: 'open|close|align|arrange|code|fold|weave|erupt|aim|ghosts|area|see|play|pause|step|find|widen|calls|world|data|tour|kind <path[:line]|method …|n|all|row|column|grid|n [method|line]|Book|off> [--at=method] [--reuse] [--code] [--off]',
          desc: 'panes — docs side by side as members (their objects) or CodeMirror (code n) · wires between them · weave <Book> colours the wires by its Exercise · see n|all — what each line does, and what a .g line becomes · play <Name> — a creation under Ghost/Play, living while you look at it',
          read: (w, a) => H.Land_pane_read(a),
          land: (w, a, got) => H.Land_pane_land(a, got) },
        { name: 'ask', where: 'terminal', writes: 0, args: 'ping|state|steps|run|snap|minisnap|console|rungos|tapes|sees|catch [Book|n|path|fn] [--to=<pub>] [--depth=n] [--tail=n] [--grep=re] [--n=k]',
          desc: 'ask a runner over this page’s wire, as runner_ask does — the relay lets it through only once this tab proved a cluster flock key; run drives the RUNNER, never this page',
          run: (w, a) => H.Land_ask(a) },
        { name: 'journey', where: 'terminal', writes: 0, args: 'safe|note|back|clear [k|text…]',
          desc: 'the journey — every verb you applied, in order, kept across reloads · safe marks where you are as sane to come back to · note <text> writes on the latest step · back [k] closes the panes and replays the safe step k (the latest safe if no k) · clear forgets the steps that are not safe',
          run: (w, a) => H.Land_journey(a) },
        { name: 'kinds', where: 'terminal', writes: 0, args: '[Name]',
          desc: 'the observer — every kind a world has shown (how many, the most, what it carries, what it turns up inside), what its code speaks of and never showed, and what it showed that no line spells',
          run: (w, a) => H.Land_kinds(a) },
        { name: 'journal', where: 'terminal', writes: 0, args: '[<post> [slide]]',
          desc: 'the journal — dated posts on what is changing (wormhole/Journal/<date>-<name>, src/lib/L/journal.ts), read as slides over this page; refs open code, Books, runners',
          run: (w, a) => ({ journal: { post: String(a.name || ''), slide: Number((a.args && a.args[1]) || 0) } }) },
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
        // A CREATION OUTLIVES A RELOAD (2026-11-29): everything a creation is lives in rows — so its A, kept in the House's stash (Land_play_keep),
        //  is thawed here (Theory.g TheA_thaw) before it stands, and it carries on where it was.  `--fresh` starts it over
        let kept = top.stashed?.land_play?.[got.name]
        if (a.fresh && kept) {
            let rest = { ...top.stashed.land_play }
            delete rest[got.name]
            top.stashed.land_play = rest
            kept = null
        }
        if (kept && !top.o({ A: got.name })[0] && this.TheA_thaw) this.TheA_thaw(top, String(kept))
        // the creation's A stands WITH its code (Theory TheA_stand: %TheACode › %TheALayer:<its .g>,dige) — so a rebuilt .g arrives as a
        //  %TheACodePush and is taken in (%TheACodeTaken, a new dige), which the play bar shows: code moving into place, live
        let cA = this.TheA_stand ? this.TheA_stand(top, got.name, [got.doc]) : top.oai({ A: got.name })
        let cw = cA.oai({ w: got.name })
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
        let prow = p.oai({ Play: got.name })
        if (prow.sc.paused) delete prow.sc.paused
        let held = cw.o({ Paused: 1 })[0]
        if (held) cw.drop(held)
        this.Land_play_heart(got.name, cw)
        // …and its call graph beside it, unless one stands already (the graph comes with play — owner: "I don't see the graph")
        let gp = w.o({ Pane: 1 }).find((x) => x.sc.calls === got.doc)
        if (!gp) {
            let gn = 0
            for (const x of w.o({ Pane: 1 })) gn = Math.max(gn, Number(x.sc.Pane) || 0)
            gp = w.i({ Pane: '' + (gn + 1), doc: '(calls)', calls: got.doc })
        }
        if (this.Land_calls_stand(gp, Number(this.Land_calls_w(gp)?.o({ Every: 1 })[0]?.sc.ms) || LAND_CALLS_EVERY)) {
            this.Land_calls_sense(gp)
            this.Land_calls_clock(gp)
        }
        said = { playing: got.name, pane: p.sc.Pane, tap: armed ? 'armed now — the lines that run will light' : (ew ? 'already armed' : 'no Electrode here — no glow'),
            stop: 'close the pane (:pane close ' + p.sc.Pane + ') and it rests' }
    } else if (verb === 'calls') {
        // a CALL GRAPH pane: a doc's methods as nodes, its calls as arrows — declared (Atlas) and measured (Electrode), drawn live by
        //  Cytoss.svelte.  `calls <Name|doc>`: a bare Name means the creation Ghost/Play/<Name>.g.  One graph per doc
        let what = String(a.args && a.args[1] ? a.args[1] : a.name ?? '').trim()
        if (!what) return { error: 'calls of what? — :pane calls Ants (a creation) or :pane calls Ghost/L/LandPage.g' }
        let doc = what.indexOf('/') >= 0 ? what : 'Ghost/Play/' + what + '.g'
        let cp = w.o({ Pane: 1 }).find((x) => x.sc.calls === doc)
        if (!cp) {
            let n = 0
            for (const x of w.o({ Pane: 1 })) n = Math.max(n, Number(x.sc.Pane) || 0)
            cp = w.i({ Pane: '' + (n + 1), doc: '(calls)', calls: doc })
        }
        let had = this.Land_calls_w(cp)
        let every = Math.max(100, Number(a.every) || Number(had?.o({ Every: 1 })[0]?.sc.ms) || LAND_CALLS_EVERY)
        if (!this.Land_calls_stand(cp, every)) return { error: 'no A:Land to hold the graph' }
        if (cp.c.clock) {
            clearTimeout(cp.c.clock)
            cp.c.clock = null
        }
        this.Land_calls_sense(cp)
        this.Land_calls_clock(cp)
        cp.bump_version?.()
        let armed = !!(this.Electrode_T && this.Electrode_T().armed)
        said = { calls: doc, pane: cp.sc.Pane, every: every + 'ms', tap: armed ? 'armed — arrows thicken as calls happen' : 'unarmed — only the declared calls show; :electrode arm to see them run' }
    } else if (verb === 'find' || verb === 'widen') {
        // ONE find pane (an editor's search panel): `find <words> [--in=<doc>]` looks in that doc; `widen` lets it look everywhere
        //  (the reader's seek, over every doc).  The hits are the face's to draw — read off the source pane's text, or Lagoon_seek
        let fp = w.o({ Pane: 1 }).find((x) => x.sc.find != null)
        if (verb === 'widen') {
            if (!fp) return { error: 'no find pane — Ctrl+Shift+F in a pane, or :pane find <words>' }
            if (fp.sc.all) {
                delete fp.sc.all
            } else {
                fp.sc.all = 1
            }
            fp.bump_version?.()
            said = { find: fp.sc.find, where: fp.sc.all ? 'everywhere' : (fp.sc.in || 'everywhere') }
        } else {
            let words = (a.args || []).slice(1).join(' ').trim()
            if (!words) return { error: 'find what? — :pane find <words> [--in=<doc>]' }
            if (!fp) {
                let n = 0
                for (const x of w.o({ Pane: 1 })) n = Math.max(n, Number(x.sc.Pane) || 0)
                fp = w.i({ Pane: '' + (n + 1), doc: '(find)', find: words })
            }
            fp.sc.find = words
            if (a.in) {
                fp.sc.in = String(a.in)
                if (fp.sc.all) delete fp.sc.all
            } else {
                if (fp.sc.in) delete fp.sc.in
                fp.sc.all = 1
            }
            fp.bump_version?.()
            said = { find: words, pane: fp.sc.Pane, where: fp.sc.in || 'everywhere' }
        }
    } else if (verb === 'world') {
        // THE MATTER BESIDE THE CODE: a pane holding a played creation's world itself, live (LandWorld.svelte — a Stuffing of its rows).
        //  `world [Name]` — the creation playing, if no Name.  One world pane per creation
        let name = String(a.args && a.args[1] ? a.args[1] : a.name ?? '').trim()
        if (!name) name = String(w.o({ Pane: 1 }).map((x) => x.o({ Play: 1 })[0]).find((x) => x)?.sc.Play ?? '')
        if (!name) return { error: 'the world of what? — :pane play Ants first, or :pane world Ants' }
        if (!this.top_House().o({ A: name })[0]?.o({ w: name })[0]) return { error: 'no ' + name + ' world stands — :pane play ' + name }
        let wp = w.o({ Pane: 1 }).find((x) => x.sc.world === name)
        if (!wp) {
            let n = 0
            for (const x of w.o({ Pane: 1 })) n = Math.max(n, Number(x.sc.Pane) || 0)
            wp = w.i({ Pane: '' + (n + 1), doc: '(world)', world: name })
        }
        said = { world: name, pane: wp.sc.Pane, try: 'tap a kind (Ant, Scent…) and the code lights every line that names it' }
    } else if (verb === 'data') {
        // THE DATA GRAPH (Cytoss, owner 2026-11-25: "I'd like another graph pane for data"): a world drawn as CytossWorld.svelte — every
        //  particle a node in a slot it keeps, sprouting and vanishing, its past streaming away behind.  `data [Name]` — any A on the top
        //   House with a same-named w (a creation playing, if no Name; Land, Post, Electrode…).  One data pane per world
        let name = String(a.args && a.args[1] ? a.args[1] : a.name ?? '').trim()
        if (!name) name = String(w.o({ Pane: 1 }).map((x) => x.o({ Play: 1 })[0]).find((x) => x)?.sc.Play ?? '')
        if (!name) return { error: 'the data of what? — :pane play Post first, or :pane data Post' }
        if (!this.top_House().o({ A: name })[0]?.o({ w: name })[0]) return { error: 'no ' + name + ' world stands — :pane play ' + name }
        let dp = w.o({ Pane: 1 }).find((x) => x.sc.data === name)
        if (!dp) {
            let n = 0
            for (const x of w.o({ Pane: 1 })) n = Math.max(n, Number(x.sc.Pane) || 0)
            dp = w.i({ Pane: '' + (n + 1), doc: '(data)', data: name })
        }
        said = { data: name, pane: dp.sc.Pane, try: 'watch them sprout and vanish — tap one to read its row; ≈ cycles the trail' }
    } else if (verb === 'tour') {
        // THE TOUR OF THE DATATYPES (HackTe_todo §0 0b direction 2): the observer's rows on a world, as cards (L/LandKinds.svelte) — what it
        //  has shown of itself, what the code speaks of and it never showed, what it showed that no line spells.  `tour [Name]` — the creation
        //   playing, if no Name.  The pane being open is what makes the observer look (Land_kinds_watch).  One tour pane per world
        let name = String(a.args && a.args[1] ? a.args[1] : a.name ?? '').trim()
        if (!name) name = String(w.o({ Pane: 1 }).map((x) => x.o({ Play: 1 })[0]).find((x) => x)?.sc.Play ?? '')
        if (!name) return { error: 'the kinds of what? — :pane play Post first, or :pane tour Post' }
        if (!this.top_House().o({ A: name })[0]?.o({ w: name })[0]) return { error: 'no ' + name + ' world stands — :pane play ' + name }
        let tp = w.o({ Pane: 1 }).find((x) => x.sc.tour === name)
        if (!tp) {
            let n = 0
            for (const x of w.o({ Pane: 1 })) n = Math.max(n, Number(x.sc.Pane) || 0)
            tp = w.i({ Pane: '' + (n + 1), doc: '(tour)', tour: name })
        }
        said = { tour: name, pane: tp.sc.Pane, try: 'tap a kind to light its lines in the code — ✚ and ? open the method that makes or asks after it' }
    } else if (verb === 'kind') {
        // MATTER → CODE: `kind <Kind>` lights, in every pane showing a played creation, the lines that name that kind of particle — a
        //  %Kind row on the pane, toggled (lit anywhere → unlit everywhere); `kind off` clears them all.  The face reads the rows
        let k = String(a.args && a.args[1] ? a.args[1] : a.name ?? '').trim()
        if (!k) return { error: "which kind? — :pane kind Ant (a mainkey in the creation's world), or :pane kind off" }
        let ps = w.o({ Pane: 1 }).filter((x) => x.o({ Play: 1 })[0])
        if (!ps.length) return { error: 'no creation is playing — :pane play <Name>' }
        let was = ps.some((p) => p.o({ Kind: k })[0])
        for (const p of ps) {
            for (const x of p.o({ Kind: 1 })) {
                if (k === 'off' || x.sc.Kind === k) p.drop(x)
            }
            if (k !== 'off' && !was) p.i({ Kind: k })
            p.bump_version?.()
        }
        said = { kind: k, lit: k !== 'off' && !was ? 1 : 0, panes: ps.map((x) => x.sc.Pane) }
    } else if (verb === 'pause' || verb === 'step') {
        // pause toggles a played creation's beat; step gives it exactly one beat (pausing it first)
        let n = a.args && a.args[1] ? String(a.args[1]) : String(a.name ?? '')
        let p = n ? w.o({ Pane: n })[0] : w.o({ Pane: 1 }).find((x) => x.o({ Play: 1 })[0])
        let row = p?.o({ Play: 1 })[0]
        if (!row) return { error: 'no creation is playing in pane ' + (n || '(any)') + ' — :pane play <Name>' }
        let name = String(row.sc.Play)
        let cw = this.top_House().o({ A: name })[0]?.o({ w: name })[0]
        if (!cw) return { error: 'the ' + name + ' world is gone — :pane play ' + name }
        let held = cw.o({ Paused: 1 })[0]
        if (verb === 'step') {
            row.sc.paused = 1
            if (!held) held = cw.i({ Paused: 1 })
            held.sc.steps = '' + (Number(held.sc.steps || 0) + 1)
        } else if (row.sc.paused) {
            delete row.sc.paused
            if (held) cw.drop(held)
        } else {
            row.sc.paused = 1
            if (!held) cw.i({ Paused: 1 })
        }
        p.bump_version?.()
        said = { creation: name, pane: p.sc.Pane, state: verb === 'step' ? 'stepped once (paused)' : row.sc.paused ? 'paused' : 'running' }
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
    if (['open', 'close', 'align', 'weave', 'erupt', 'ghosts', 'aim', 'area', 'see', 'play', 'find', 'calls', 'world', 'data'].indexOf(verb) >= 0) {
        let rest = a.args && a.args.length > 1 ? a.args.slice(1).join(' ') : String(a.name ?? '')
        this.Land_slice_note(w, (verb + ' ' + rest).trim(), a.reuse ? 1 : 0)
    }
    w.c.ui?.commit?.()
    this.Land_session_keep(w)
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
    let which = (want.length === 0 || want[0] === 'all' ? panes : panes.filter((p) => want.indexOf(String(p.sc.Pane)) >= 0)).filter((p) => p.sc.find == null && p.sc.calls == null)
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

// THE CALL GRAPH AS A COMPARTMENT — a Seem view on the scheduler (owner 2026-11-22: "make the dump a proper Seem view on the scheduler";
//  the /Radio arrival's shape, RadioPage.g "THE ARRIVAL ON ROWS").  Each calls pane stands one compartment under A:Land, which holds it
//   (%TheAAttend:run — Housing's run loop moves what is under it, by pulse, never thought or pumped):
//
//      A:Land  %TheAAttend:run
//        A:Calls_<pane> / w:Calls
//          %TheAIO:tally,heard,takes,keep:4
//            %TheAHeard:7,take:7,ms:21500,ran:Ants=146 Ants_step=55 …,flows:Ants>Ants_step=55:d …,kinds:e_Ants_fed=e
//          %TheASynapse:tally,sum:latest       ← a reading is whole: the newest wins
//          %Of:Ghost/Play/Ants.g               ← what it graphs
//          %Every,ms:500                       ← THE EXPLICIT FREQUENCY: how often the edge reads this tab's runner
//          %Wake,ms:22000                      ← the move asks for its next reading by then
//          %Method:Ants,ran:146 · %Flow:Ants,to:Ants_step,n:55,declared      ← what the move made of the reading
//          %Touch:Ants_born,to:Ant,how:mint · %Matter:Ant,n:12                 ← the body's matter: declared makes|asks, the world now
//          %TheAView:graph · %TheASeem:graph (Method, Flow, Matter, Touch)    ← the Stuffica view Cytoss draws
//
//   - THE EDGE SENSES (Land_calls_sense, on the clock): the graph read off Atlas (declared) and Electrode's tally (measured) — land_calls.ts —
//      said as three plain strings, and TAPED (TheA_io) only when it changed: a quiet program is no news, so nothing runs and nothing commits.
//   - THE MOVE DECIDES (Calls_woken, sync, its own rows only, from the reading alone): the %Method / %Flow rows, and the next %Wake.
//   - THE VIEW COMMITS (Theory TheA_edge → Stuffica_commit, after the run): walked because the run moved it, committed only if what it shows
//      changed — one bump of the page's handle; Cytoss reads Stuffica_points, nothing else.
//  A view is NOT deep here, on purpose: a deep Seem reading its own compartment walks into the points it is making (Theory TheA_seem_source,
//   the 2026-10-25 freeze) — so a Flow is a row beside its Method (%Flow:<caller>,to:<callee>), not under it.

// the compartment for a calls pane, stood once: its tape, its synapse, what it graphs, its frequency, its view
Land_calls_stand(cp, every):
    let top = this.top_House()
    let LA = top.o({ A: 'Land' })[0]
    if (!LA) return null
    LA.oai({ TheAAttend: 'run' })
    let name = 'Calls_' + cp.sc.Pane
    let cw = LA.oai({ A: name }).oai({ w: 'Calls' })
    cw.oai({ TheAIO: 'tally' }, { keep: 4 })
    cw.oai({ TheASynapse: 'tally' }, { sum: 'latest' })
    let of = cw.o({ Of: 1 })[0]
    if (!of) {
        cw.i({ Of: String(cp.sc.calls) })
    } else if (of.sc.Of !== cp.sc.calls) {
        of.sc.Of = String(cp.sc.calls)
    }
    let ev = cw.o({ Every: 1 })[0]
    if (!ev) ev = cw.i({ Every: 1 })
    ev.sc.ms = '' + every
    if (this.Stuffica_view) this.Stuffica_view(cw, 'graph', ['Method', 'Flow', 'Matter', 'Touch'], this.Land_w()?.c.ui)
    cp.sc.compartment = name
    return cw

Land_calls_w(cp):
    let LA = this.top_House().o({ A: 'Land' })[0]
    let CA = LA && cp.sc.compartment ? LA.o({ A: String(cp.sc.compartment) })[0] : null
    return CA ? CA.o({ w: 'Calls' })[0] : null

// THE EDGE: read the graph and tape it if it says something new; the knock lets the House's run loop move the compartment
Land_calls_sense(cp):
    let cw = this.Land_calls_w(cp)
    if (!cw || !this.TheA_io) return null
    let top = this.top_House()
    let doc = String(cw.o({ Of: 1 })[0]?.sc.Of || cp.sc.calls)
    let d = top.o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]?.o({ Doc: doc })[0]
    let map = d?.o({ Map: 1 })[0]
    if (!map) {
        cp.sc.waiting = 'Atlas has not mapped ' + doc + ' yet'
        return null
    }
    if (cp.sc.waiting) delete cp.sc.waiting
    let T = top.c.electrode
    let g = calls_graph(map.o({}).map((r) => r.sc), T && T.tally ? T.tally.values() : [])
    // a reading is three strings, space-separated — so a name with a space in it (⟵ outside) rides with a no-break space
    let id = (x) => String(x).replace(/ /g, '\u00a0')
    let r = {
        ran: g.nodes.map((x) => id(x.id) + '=' + x.ran).join(' '),
        flows: g.edges.map((e) => id(e.from) + '>' + id(e.to) + '=' + e.n + ':' + (e.declared ? 'd' : '') + (e.later ? 'l' : '')).join(' '),
        kinds: g.nodes.filter((x) => x.kind).map((x) => id(x.id) + '=' + x.kind).join(' '),
        // THE BODY'S MATTER (Cytoss): which methods make|ask after which kinds (declared, off the map), and how many of each kind the doc's
        //  own world holds now (a creation's w:<Name>, when it stands on this tab) — the data's current state, beside the calls
        touches: calls_touches(map.o({}).map((r) => r.sc), g.nodes.map((x) => x.id)).map((t) => id(t.from) + '>' + t.to + '=' + t.how).join(' '),
        matter: this.Land_calls_matter(doc),
    }
    let tape = cw.o({ TheAIO: 'tally' })[0]
    let last = tape ? tape.o({ TheAHeard: 1 }).slice(-1)[0] : null
    if (last && last.sc.ran === r.ran && last.sc.flows === r.flows && last.sc.kinds === r.kinds && last.sc.touches === r.touches && last.sc.matter === r.matter) return null
    let heard = this.TheA_io(String(cp.sc.compartment), 'tally', { ms: Math.round(performance.now()), ...r })
    this.knock?.('calls', 'Land')
    return heard

// the world a doc keeps, counted by kind (the first key of each row is what it IS): `Ant=12 Scent=3` — a creation's w:<Name> on this tab
Land_calls_matter(doc):
    // the world the doc keeps, by what its code makes (Land_world_for — LandPage.g keeps w:Land); the basename when the code says nothing
    let name = this.Land_world_for(doc) || String(doc).split('/').pop().replace(/\.\w+$/, '')
    let cw = this.top_House().o({ A: name })[0]?.o({ w: name })[0]
    if (!cw) return ''
    let by = new Map()
    for (const r of cw.o({})) {
        let k = Object.keys(r.sc)[0]
        if (!k || k === 'self') continue
        by.set(k, (by.get(k) || 0) + 1)
    }
    return [...by.entries()].map(([k, n]) => k + '=' + n).join(' ')

// THE CLOCK: time arrives when the compartment waits for it — the next reading at its %Wake, or one %Every from now.  It stops, and the
//  compartment goes, when its pane closes.  The timer's handle rides cp.c: a runtime ref, not state
Land_calls_clock(cp):
    if (cp.c.clock) return
    let cw = this.Land_calls_w(cp)
    if (!cw) return
    let every = Number(cw.o({ Every: 1 })[0]?.sc.ms) || LAND_CALLS_EVERY
    let wake = Number(cw.o({ Wake: 1 })[0]?.sc.ms) || 0
    // a %Wake still ahead and sooner than a whole %Every is the move's ask; one already past is the LAST reading's (the move that answers
    //  this one hasn't run yet) — so wait the frequency, or the clock would read again at once and the cadence would race ahead of %Every
    let due = wake - Math.round(performance.now())
    let ms = wake && due > 0 ? Math.max(50, Math.min(every, due)) : every
    let H = this
    cp.c.clock = setTimeout(() => {
        cp.c.clock = null
        let w = H.Land_w()
        if (!w || !w.o({ Pane: 1 }).includes(cp)) {
            let LA = H.top_House().o({ A: 'Land' })[0]
            let CA = LA && cp.sc.compartment ? LA.o({ A: String(cp.sc.compartment) })[0] : null
            if (CA) LA.drop(CA)
            return
        }
        H.Land_calls_sense(cp)
        H.Land_calls_clock(cp)
    }, ms)

// THE MOVE — the reading made into rows, from the reading alone: a %Method per node (ran, kind), a %Flow per arrow (to, n, declared, later),
//  only what moved rewritten, what is gone dropped; and the next %Wake, one %Every after this reading
Calls_woken(w, synapse, pulse):
    let s = pulse.sc
    let kinds = {}
    for (const kv of String(s.kinds || '').split(' ')) {
        if (!kv) continue
        let at = kv.lastIndexOf('=')
        kinds[kv.slice(0, at)] = kv.slice(at + 1)
    }
    let keep = new Set()
    for (const kv of String(s.ran || '').split(' ')) {
        if (!kv) continue
        let at = kv.lastIndexOf('=')
        let id = kv.slice(0, at)
        let ran = kv.slice(at + 1)
        keep.add(id)
        let m = w.o({ Method: id })[0]
        if (!m) {
            m = w.i({ Method: id, ran: ran })
            if (kinds[id]) m.sc.kind = kinds[id]
        } else if (m.sc.ran !== ran) {
            m.sc.ran = ran
        }
    }
    for (const m of w.o({ Method: 1 })) {
        if (!keep.has(m.sc.Method)) w.drop(m)
    }
    let seen = new Set()
    for (const f of String(s.flows || '').split(' ')) {
        if (!f) continue
        let fm = /^(.+)>(.+)=(\d+):(d?)(l?)$/.exec(f)
        if (!fm) continue
        seen.add(fm[1] + '>' + fm[2])
        let row = w.o({ Flow: fm[1], to: fm[2] })[0]
        if (!row) {
            row = w.i({ Flow: fm[1], to: fm[2], n: fm[3] })
            if (fm[4]) row.sc.declared = 1
            if (fm[5]) row.sc.later = 1
        } else if (row.sc.n !== fm[3]) {
            row.sc.n = fm[3]
        }
    }
    for (const row of w.o({ Flow: 1 })) {
        if (!seen.has(row.sc.Flow + '>' + row.sc.to)) w.drop(row)
    }
    // the body's matter: %Touch:<method>,to:<Kind>,how:mint|probe (declared) · %Matter:<Kind>,n (the world now)
    let touched = new Set()
    for (const t of String(s.touches || '').split(' ')) {
        let tm = /^(.+)>(.+)=(mint|probe)$/.exec(t)
        if (!tm) continue
        touched.add(tm[1] + '>' + tm[2])
        let row = w.o({ Touch: tm[1], to: tm[2] })[0]
        if (!row) {
            w.i({ Touch: tm[1], to: tm[2], how: tm[3] })
        } else if (row.sc.how !== tm[3]) {
            row.sc.how = tm[3]
        }
    }
    for (const row of w.o({ Touch: 1 })) {
        if (!touched.has(row.sc.Touch + '>' + row.sc.to)) w.drop(row)
    }
    let counted = new Set()
    for (const kv of String(s.matter || '').split(' ')) {
        if (!kv) continue
        let at = kv.lastIndexOf('=')
        let k = kv.slice(0, at)
        let n = kv.slice(at + 1)
        counted.add(k)
        let row = w.o({ Matter: k })[0]
        if (!row) {
            w.i({ Matter: k, n: n })
        } else if (row.sc.n !== n) {
            row.sc.n = n
        }
    }
    for (const row of w.o({ Matter: 1 })) {
        if (!counted.has(row.sc.Matter)) w.drop(row)
    }
    let every = Number(w.o({ Every: 1 })[0]?.sc.ms) || LAND_CALLS_EVERY
    for (const old of w.o({ Wake: 1 })) w.drop(old)
    w.i({ Wake: 1, ms: '' + (Number(s.ms || 0) + every) })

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
//  pane holds its %Play row or its world is gone — closing the pane is how you stop it.  PAUSE IS A PARTICLE IN THE CREATION'S WORLD
//   (%Paused, its `steps` a budget ⏭ adds to): the page's own thinks walk every world on the top House, so a beat withheld here would
//    not hold it — the creation reads %Paused itself (Ants.g's first lines).  The interval's handle rides cw.c — a runtime ref, not state
Land_play_heart(name, cw):
    if (cw.c.heart) return
    let H = this
    let top = this.top_House()
    cw.c.heart = setInterval(() => {
        let still = top.o({ A: name })[0]?.o({ w: name })[0] === cw
        let row = H.Land_play_row(name)
        if (!still || !row) {
            // the pane closed: the creation rests — a %Paused in its world, or the page's own thinks would keep it going
            if (still && !cw.o({ Paused: 1 })[0]) cw.i({ Paused: 1 })
            clearInterval(cw.c.heart)
            delete cw.c.heart
            return
        }
        top.i_elvisto(name + '/' + name, 'think')
    }, LAND_PLAY_MS)

// the %Play row a pane holds for a creation, if any pane does
Land_play_row(name):
    let w = this.Land_w()
    if (!w) return null
    for (const p of w.o({ Pane: 1 })) {
        let row = p.o({ Play: name })[0]
        if (row) return row
    }
    return null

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

//#region THE OBSERVER — what a world has shown of itself, kept as rows (HackTe_todo §0 0b direction 1; src/lib/L/land_kinds.ts)
// The owner, 2026-11-26: "some observer of the game must reduce that information as it plays out".  A compartment per world watched —
//  A:Kinds_<World> / w:Kinds — whose rows ARE what has been learnt, so it outlives the screen (and the tab, once stashed) and a Book can
//   swear to it.  Facts only grow; only each kind's count now moves.
//
//      w:Kinds
//        %Of:<World>,looks=N                      the world watched, and how many times it was looked at
//        %Kind:<K>,n,most,since,top?,as,eg        a kind: how many now, the most at once, the look it was first seen on (absent: never
//          %Key:<k>,as,eg                          seen), whether it stood on its own, what its value is (num|word|text|flag), an example
//          %Within:<Holder>                       a kind it turned up inside
//          %Made:<method>  %Asked:<method>        what the code says makes it | asks after it (Atlas's %Map — declared, not measured)
//          %Learnt:<sentence>,look=N              (under %Of) the newest facts, as sentences (the last LAND_KINDS_LEARNT)
//
//  The reductions are land_kinds.ts (pure, gate scripts/LandSee.spec.ts); these methods only read the world and write the rows.  The
//   facts are cached on kw.c and rebuilt from the rows when the cache is gone (a reload, a thaw) — the rows are the truth.  They are kept
//    in the House's stash when they learn something and thawed on resume (Land_kinds_keep / Land_kinds_thaw), so a reload loses nothing.

// what the observer looks at for a world: its rows — and, for a creation made of Js (As standing in its A, each wearing %TheAJ:<what>),
//  each creature as a row of its kind holding its own world's rows, so a snail's Leaf is "found inside Snail" (Meadow.g).  A plain
//   stand-in, read only: { sc, o() }
Kinds_world(name, gw):
    let A = this.top_House().o({ A: name })[0]
    let js = A ? A.o({ A: 1 }).filter((S) => S.o({ TheAJ: 1 }).length) : []
    if (!js.length) return gw
    let as_row = (S) => ({ sc: { [String(S.o({ TheAJ: 1 })[0].sc.TheAJ)]: String(S.sc.A) }, o: () => S.o({ w: 1 })[0]?.o({}) ?? [] })
    return { sc: gw.sc, o: () => [...gw.o({}), ...js.map(as_row)] }

// stand the observer of world `of` in holder (an A): find-or-create, its %Of said once
Kinds_stand(holder, of):
    let kw = holder.oai({ A: 'Kinds_' + of }).oai({ w: 'Kinds' })
    if (!kw.o({ Of: 1 })[0]) kw.i({ Of: String(of), looks: '0' })
    return kw

// the facts as the rows say them (the cache, else rebuilt)
Kinds_facts(kw):
    if (kw.c.facts) return kw.c.facts
    let f = facts_new()
    f.looks = Number(kw.o({ Of: 1 })[0]?.sc.looks || 0)
    let set = (s) => new Set(String(s || '').split('|').filter((x) => x))
    for (const r of kw.o({ Kind: 1 })) {
        let keys = new Map()
        for (const k of r.o({ Key: 1 })) keys.set(String(k.sc.Key), { as: set(k.sc.as), eg: String(k.sc.eg ?? '') })
        f.kinds.set(String(r.sc.Kind), {
            n: Number(r.sc.n || 0), most: Number(r.sc.most || 0), since: Number(r.sc.since || 0), top: !!r.sc.top,
            as: set(r.sc.as), eg: String(r.sc.eg ?? ''), keys: keys,
            within: new Set(r.o({ Within: 1 }).map((x) => String(x.sc.Within))),
            made: new Set(r.o({ Made: 1 }).map((x) => String(x.sc.Made))),
            asked: new Set(r.o({ Asked: 1 }).map((x) => String(x.sc.Asked))),
        })
    }
    kw.c.facts = f
    return f

// ONE LOOK: read the world, fold it in, write what moved.  `declared` (kinds_declared off a %Map) is optional — the code's word, when known.
//  Returns the sentences learnt
Kinds_look(kw, world, declared):
    let f = this.Kinds_facts(kw)
    let learnt = kinds_fold(f, kinds_census(world), declared)
    this.Kinds_write(kw, f, learnt)
    // and the screen hears it: the calls pane racks its kinds and draws "found inside" off these facts (cytoss_patch patch_saw) — the
    //  data's own nesting, not what a data pane happened to draw
    let of = String(kw.o({ Of: 1 })[0]?.sc.Of || '')
    if (of && learnt.length) {
        let top = []
        let inside = []
        for (const [k, K] of f.kinds) {
            if (!K.since) continue
            if (K.top) top.push(k)
            for (const h of K.within) inside.push([k, h])
        }
        patch_saw(of, top, inside)
    }
    return learnt

// the facts said as rows — a row only rewritten where it moved (an unchanged look commits nothing but the look count)
Kinds_write(kw, f, learnt):
    let of = kw.o({ Of: 1 })[0]
    of.sc.looks = '' + f.looks
    let put = (row, k, v) => {
        if (v === '' || v == null) {
            if (row.sc[k] != null) delete row.sc[k]
        } else if (String(row.sc[k] ?? '') !== String(v)) {
            row.sc[k] = String(v)
        }
    }
    for (const [name, k] of f.kinds) {
        let r = kw.o({ Kind: name })[0]
        if (!r) r = kw.i({ Kind: name })
        put(r, 'n', k.since ? k.n : '')
        put(r, 'most', k.since ? k.most : '')
        put(r, 'since', k.since || '')
        if (k.top && !r.sc.top) r.sc.top = 1
        put(r, 'as', as_said(k.as))
        put(r, 'eg', k.eg)
        for (const [key, kk] of k.keys) {
            let kr = r.o({ Key: key })[0]
            if (!kr) kr = r.i({ Key: key })
            put(kr, 'as', as_said(kk.as))
            put(kr, 'eg', kk.eg)
        }
        for (const h of k.within) r.oai({ Within: h })
        for (const m of k.made) r.oai({ Made: m })
        for (const m of k.asked) r.oai({ Asked: m })
    }
    // the sentences hang under %Of, so the kinds read as one block above them
    if (learnt.length) {
        for (const s of learnt) of.i({ Learnt: s, look: '' + f.looks })
        let all = of.o({ Learnt: 1 })
        for (const x of all.slice(0, Math.max(0, all.length - LAND_KINDS_LEARNT))) of.drop(x)
    }
    return kw

// what the code of `doc` says it makes and asks after — off Atlas's %Map for it, when Atlas has mapped it (else undefined: unknown, not none)
Kinds_declared_of(doc):
    let map = this.top_House().o({ A: 'Atlas' })[0]?.o({ w: 'Atlas' })[0]?.o({ Doc: String(doc) })[0]?.o({ Map: 1 })[0]
    if (!map) return undefined
    return kinds_declared(map.o({}).map((r) => r.sc))

// THE DOC → WORLD MAP: the world on this tab that `doc`'s code keeps — the one holding most of the kinds it makes (land_kinds world_for);
//  the basename when the code says nothing (Ghost/Play/Ants.g → Ants; Ghost/L/LandPage.g → Land, not LandPage)
Land_world_for(doc):
    let top = this.top_House()
    let base = String(doc).split('/').pop().replace(/\.\w+$/, '')
    let worlds = []
    for (const A of top.o({ A: 1 })) {
        let name = String(A.sc.A)
        let gw = A.o({ w: name })[0]
        if (!gw) continue
        worlds.push({ name: name, kinds: new Set(gw.o({}).map((r) => Object.keys(r.sc)[0])) })
    }
    let made = []
    for (const [k, d] of this.Kinds_declared_of(doc) || []) if (d.made.size) made.push(k)
    return world_for(made, worlds, base)

// THE WATCH, each Land think: every world a pane shows (a data pane, a world pane, a creation playing) is looked at — at most once a
//  LAND_KINDS_MS — by its observer on A:Land.  The doc the world comes from gives the code's word (a creation is Ghost/Play/<Name>.g)
Land_kinds_watch(w):
    let top = this.top_House()
    let LA = top.o({ A: 'Land' })[0]
    if (!LA) return
    let names = new Set()
    for (const p of w.o({ Pane: 1 })) {
        if (p.sc.data) names.add(String(p.sc.data))
        if (p.sc.world) names.add(String(p.sc.world))
        if (p.sc.tour) names.add(String(p.sc.tour))
        let play = p.o({ Play: 1 })[0]
        if (play) names.add(String(play.sc.Play))
    }
    let now = performance.now()
    let at = w.c.kinds_at || (w.c.kinds_at = new Map())
    for (const name of names) {
        if (now - (at.get(name) || 0) < LAND_KINDS_MS) continue
        let gw = top.o({ A: name })[0]?.o({ w: name })[0]
        if (!gw) continue
        at.set(name, now)
        let kw = this.Kinds_stand(LA, name)
        let decl = this.Kinds_declared_of(PLAY_DIR_LAND + '/' + name + '.g')
        let learnt = this.Kinds_look(kw, this.Kinds_world(name, gw), decl)
        if (learnt.length) {
            kw.bump_version?.()
            this.Land_kinds_keep(LA.o({ A: 'Kinds_' + name })[0], name)
        }
    }

// every played creation's A, said as text (TheA_persist) into the House's stash at most every LAND_PLAY_KEEP_MS and only when it changed —
//  so a reload thaws it where it was (the play verb).  Fire and forget: the persist is async and this runs inside the think
Land_play_keep(w):
    let top = this.top_House()
    if (!top.stashed || !this.TheA_persist) return
    let now = performance.now()
    if (now - (w.c.play_kept_at || 0) < LAND_PLAY_KEEP_MS) return
    w.c.play_kept_at = now
    for (const p of w.o({ Pane: 1 })) {
        let play = p.o({ Play: 1 })[0]
        if (!play) continue
        let name = String(play.sc.Play)
        let cA = top.o({ A: name })[0]
        if (cA) this.Land_play_keep_one(cA, name)
    }

async Land_play_keep_one(cA, name):
    let top = this.top_House()
    let text = await this.TheA_persist(cA)
    if (!text || top.stashed?.land_play?.[name] === text) return
    top.stashed.land_play = { ...(top.stashed.land_play || {}), [name]: text }

// KEPT ACROSS A RELOAD: an observer that learnt something is said as text (Theory.g TheA_persist — its rows, never its .c) into the House's
//  stash (top.stashed.land_kinds, Dexie), and thawed back onto A:Land when the page resumes (Land_kinds_thaw).  Fire and forget: the
//   persist is async and this runs inside the think; the newest text wins
async Land_kinds_keep(KA, name):
    let top = this.top_House()
    if (!KA || !top.stashed || !this.TheA_persist) return
    let text = await this.TheA_persist(KA)
    if (!text) return
    top.stashed.land_kinds = { ...(top.stashed.land_kinds || {}), [name]: text }

// the kept observers, stood again (once, on resume) — a world's facts come back before anything is looked at, and the next look carries on
Land_kinds_thaw(w):
    let top = this.top_House()
    let LA = top.o({ A: 'Land' })[0]
    let kept = top.stashed?.land_kinds
    if (!LA || !kept || !this.TheA_thaw) return 0
    let n = 0
    for (const [name, text] of Object.entries(kept)) {
        if (LA.o({ A: 'Kinds_' + name })[0]) continue
        if (this.TheA_thaw(LA, String(text))) n++
    }
    if (n) console.log('🗺 Land thawed ' + n + ' observer(s): ' + Object.keys(kept).join(' '))
    return n

// :kinds [Name] — the observer's answer: what the world has shown, what the code speaks of and never showed, what it showed that no line
//  spells.  Looks once first, so it answers about NOW even with no pane open on the world
Land_kinds(a):
    let top = this.top_House()
    let name = String(a.verb || a.name || '').trim()
    let LA = top.o({ A: 'Land' })[0]
    if (!name) {
        let have = LA ? LA.o({ A: 1 }).map((x) => String(x.sc.A)).filter((x) => x.indexOf('Kinds_') === 0).map((x) => x.slice(6)) : []
        return { watched: have, try: ':kinds Post — what the Post world has shown of itself' }
    }
    let gw = top.o({ A: name })[0]?.o({ w: name })[0]
    if (!gw) return { error: 'no ' + name + ' world stands — :pane play ' + name }
    if (!LA) return { error: 'no A:Land on this page' }
    let kw = this.Kinds_stand(LA, name)
    this.Kinds_look(kw, this.Kinds_world(name, gw), this.Kinds_declared_of(PLAY_DIR_LAND + '/' + name + '.g'))
    let f = this.Kinds_facts(kw)
    let say = (k, K) => {
        let keys = [...K.keys.entries()].map(([key, kk]) => key + ':' + as_said(kk.as)).join(' ')
        return K.since
            ? `${k} ×${K.n} (most ${K.most})${K.within.size ? (K.top ? ' — also inside ' : ' — only inside ') + [...K.within].join('|') : ''}${keys ? ' · ' + keys : ''}`
            : `${k} — never seen${K.made.size ? ' (made by ' + [...K.made].join(' ') + ')' : ''}${K.asked.size ? ' (asked by ' + [...K.asked].join(' ') + ')' : ''}`
    }
    return {
        world: name, looks: f.looks,
        seen: kinds_seen(f).map((k) => say(k, f.kinds.get(k))),
        unseen: kinds_unseen(f).map((k) => say(k, f.kinds.get(k))),
        undeclared: kinds_undeclared(f),
        learnt: (kw.o({ Of: 1 })[0]?.o({ Learnt: 1 }) || []).slice(-6).map((x) => x.sc.Learnt),
    }
//#endregion

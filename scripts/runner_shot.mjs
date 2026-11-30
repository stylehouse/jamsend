// scripts/runner_shot.mjs — "take a PNG of the live Cyto canvas."  The PIXEL twin of runner_ask:
//  runner_ask reads the SNAP (what a fixture can carry); this reads the CANVAS (what it can't).  Asks
//   the LIVE runner tab (booted ?B=<Book> on :9091) to render its Cytoscape power-diagram to a base64
//    PNG via cy.png() and ships it back over the SAME /relay corr rails — so a headless caller can finally
//     SEE the render faults (cells-not-drawn, everything-Stuffing, the diagonal collapse) instead of
//      relying on a human's eyes.  Handler: op:'shot' in Lies_runner_ask_recv (LiesFunk.svelte); cy is
//       stashed on top_House by Cytui onMount (RELOAD the runner tab once after the handler first lands).
//
//  Rides the runner_ask/runner_ack corr rails (ask.op:'shot') so the relay needs NO change — it already
//   corr-remembers runner_ask asks and routes the {control:'runner_ack'} reply straight back here.
//
//  Every shot ALSO prints the render telemetry (the "film strip" beside the frame): the over-time
//   story of what the pipeline did to turn the model into cells — wave / armed / remorph / morph /
//    settle / diag events since the last layout settle, plus the live gate (voronoi_on, seeds, cells).
//     `--why` skips the png and prints ONLY that (cheap, pollable).  It's the Cyto twin of reactap —
//      render-side, so it can never be a snapped world (metaphysics #2); this is its home.
//
//  Usage:
//    node scripts/runner_shot.mjs                     # /tmp/runner_shot.png + telemetry, full extent, last runner
//    node scripts/runner_shot.mjs shots/voro.png      # a named outfile
//    node scripts/runner_shot.mjs --why               # telemetry ONLY (no png) — what's processing into cells
//    node scripts/runner_shot.mjs --svg               # the GLASS: the voronoi SVG layer itself (cells, tuple
//                                                       #  regions, labels — everything cy.png() can't see), scoped
//                                                        #  CSS baked in, saved standalone (/tmp/runner_shot.svg);
//                                                         #  text stays text, so it also greps
//    node scripts/runner_shot.mjs --viewport          # only what's on screen (default is the full extent)
//    node scripts/runner_shot.mjs --scale=2           # 2x pixels (sharper + bigger)
//    node scripts/runner_shot.mjs --w=1200            # cap maxWidth (px)
//    node scripts/runner_shot.mjs --runner=49dee9     # court ONE runner by prepub|prefix (else the sticky, else broadcast)
//
//  TARGET defaults to the runner runner_ask last courted (its /tmp/runner_ask.target sticky) so a shot lands
//   on the same tab you just ran a Book on.  RUNNER_URL overrides the relay origin (default the dev server
//    as seen from this container).  Exit 1 on error/no-reply, so it scripts.
import { WebSocket } from 'ws'
import { relayHello } from './relay_hello.mjs'
import { readFileSync, writeFileSync } from 'node:fs'

const argv  = process.argv.slice(2)
if (argv.includes('--help') || argv.includes('-h')) {
    console.log(`runner_shot.mjs — "take a PNG of the live Cyto canvas."  The pixel twin of runner_ask.

Usage:
  node scripts/runner_shot.mjs                     # /tmp/runner_shot.png + telemetry, full extent, last runner
  node scripts/runner_shot.mjs shots/voro.png      # a named outfile
  node scripts/runner_shot.mjs --why               # telemetry ONLY (no png)
  node scripts/runner_shot.mjs --svg               # the voronoi SVG layer itself, standalone (/tmp/runner_shot.svg)
  node scripts/runner_shot.mjs --viewport          # only what's on screen (default is the full extent)
  node scripts/runner_shot.mjs --scale=2           # 2x pixels (sharper + bigger)
  node scripts/runner_shot.mjs --w=1200            # cap maxWidth (px)
  node scripts/runner_shot.mjs --runner=49dee9     # court ONE runner by prepub|prefix

Env: RUNNER_URL overrides the relay origin. Exit 1 on error/no-reply.`)
    process.exit(0)
}
const flags = new Set(argv.filter(a => a.startsWith('--') && !a.includes('=')))
const kv    = Object.fromEntries(argv.filter(a => a.startsWith('--') && a.includes('=')).map(a => a.slice(2).split('=')))
const out   = argv.find(a => !a.startsWith('-')) || '/tmp/runner_shot.png'

// A BARE SUBCOMMAND IS A TYPO, NOT A FILENAME (guarded 2026-08-06).  The modes are FLAGS
//  (`--svg`, `--why`, `--arm`); the lone positional is the OUTPUT PATH.  So `runner_shot.mjs svg`
//   silently took `svg` as a filename, ran the default `shot` op, and failed with "no Cytoscape
//    canvas" — an error about the wrong thing entirely, which is the expensive kind.  Same class as
//     tracelog's mtime footgun: an arg that falls on the floor is worse than one that is rejected.
if (['svg', 'why', 'arm', 'shot', 'face'].includes(out)) {
    console.error(`runner_shot: '${out}' is a MODE, not a filename — did you mean --${out}?`)
    console.error(`  usage: node scripts/runner_shot.mjs [--svg|--why|--arm] [out.png] [--runner=<full-prepub>]`)
    process.exit(2)
}

// TARGET — the runner runner_ask last courted (sticky), so a shot lands on the tab you just ran on;
//  --runner=<id> overrides; else the role broadcast 'runner' (first ack wins — fine with one tab up).
// Unlike runner_ask, this script does NOT court — the relay routes `to:` by FULL prepub (or the
//  'runner' role), so a bare PREFIX ('77d26228') is unroutable and the ask silently drops (12s
//   timeout that reads as a dead/stale tab — a footgun that cost a whole debugging saga once).
//    So: resolve a short --runner against the sticky runner_ask wrote (its full courted prepub);
//     if they match, use the full addr; else warn loudly to court first rather than time out blind.
let TARGET = 'runner'
if (kv.runner) {
    TARGET = kv.runner
    if (TARGET !== 'runner' && TARGET.length < 16) {   // a full prepub is 16 hex; less = a prefix
        let sticky = ''
        try { sticky = readFileSync('/tmp/runner_ask.target', 'utf8').trim() } catch { /* none */ }
        if (sticky.startsWith(TARGET) && sticky.length >= 16) { TARGET = sticky; console.error(`⇢ --runner=${kv.runner} resolved to full prepub ${TARGET} via the sticky`) }
        else console.error(`⚠ --runner=${kv.runner} is a PREFIX — the relay needs a FULL prepub, so this will time out.  Court it first:  node scripts/runner_ask.mjs state --runner=${kv.runner}  then re-run WITHOUT --runner (uses the sticky).`)
    }
}
else { try { TARGET = readFileSync('/tmp/runner_ask.target', 'utf8').trim() || 'runner' } catch { /* no sticky — broadcast */ } }

// ── --player=<full prepub> — address someone's MUSIC PAGE (2026-09-09) ────────────────────────────
//  WHY THIS EXISTS.  The film strip Vytui now pushes can only report MOTION from a live page: a
//   runner tab is `parked` (a driven world jumps to target and strikes no settle) and a hidden ?B=
//    tab lands instantly, so `--why` against a runner is a census and never a movement.  The only
//     surfaces that actually animate are role:'player' tabs — and runner_shot could not address one,
//      so the instrument could not reach the only place worth measuring.  That was the last wall
//       between the strip and its purpose (Glassbeast §0).
//  HOW.  Same shape runner_ask uses: the ask goes to the `player` SLOT with the pub INSIDE the ask
//   (the relay's own-door rule drops a to:<prepub> ask on a station socket), and sendAsk stamps it.
//  READ-ONLY, LIKE runner_ask's PLAYER_OPS.  A player is somebody's actual music page, so only the
//   reading modes may target one.  `--arm` MUTATES (it arms faces) and is refused — picking a
//    stranger's tab by accident is exactly what that discipline prevents.
//  FULL PREPUB ONLY.  The relay needs 16 hex; resolving a prefix means reading the cluster snap or
//   sweeping the flock, which is runner_ask's job and not worth duplicating here.  Court it first:
//    `node scripts/runner_ask.mjs runners` lists the ♪player rows with their full ids.
let PLAYER_PUB = ''
if (kv.player !== undefined) {
    if (kv.runner !== undefined) { console.error('✗ pass --runner= or --player=, not both'); process.exit(2) }
    if (flags.has("--arm")) { console.error("✗ --arm is not allowed on a --player (someone's music page) — the reading modes only: --why, --svg, or a plain shot"); process.exit(2) }
    if (!/^[0-9a-f]{16}$/.test(kv.player)) {
        console.error(`✗ --player needs a FULL 16-hex prepub (got '${kv.player}') — the relay cannot route a prefix.`)
        console.error('  list them:  node scripts/runner_ask.mjs runners      (the ♪player rows)')
        process.exit(2)
    }
    PLAYER_PUB = kv.player
    TARGET = 'player'
}

const HTTP   = process.env.RUNNER_URL || 'http://172.17.0.1:9091'
const WS_URL = HTTP.replace(/^http/, 'ws').replace(/\/$/, '') + '/relay'
const stamp  = Date.now()
const corr   = `shot-${stamp}`
const addr   = `runshot-${stamp}`   // ephemeral — the reply comes back corr-routed, not by addr

const why = flags.has('--why')                          // telemetry only — no png
const svg = flags.has('--svg')                          // the voronoi SVG layer, standalone
const arm = flags.has('--arm')                          // remote face-arm: set the tab's ◈/▦ prefs
// --arm default arms ◈+▦ ONLY — never regions (arming ▧ once STASHED Cyto_regions=1 onto the
//  human's tab and the washes stuck across reloads; a remote arm must not leave surprise state).
//   --face=k:v,k:v overrides/extends, e.g. --face=regions:0 to clean that stash off a tab, or
//    --face=vsub:star to A/B the ▦ face parameter ('tuples' is the default face).
const faces = Object.fromEntries((kv.face ?? 'voronoi:1,subgraph:1').split(',').map(s => {
    const [k, v] = s.split(':')
    return [k, v === 'tuples' || v === 'star' ? v : Number(v)]
}))
// --drag-list | --drag=<id|random>,<dx>,<dy>[,<hold ms>] — a remote hand on the Cyto graph (op:'drag')
const drag = flags.has('--drag-list') ? { op: 'drag', list: 1 }
           : kv.drag ? (([id, dx, dy, hold]) => ({ op: 'drag', ...(id && id !== 'random' ? { id } : {}), dx: Number(dx) || 0, dy: Number(dy) || 0, ...(hold ? { hold: Number(hold) } : {}) }))(kv.drag.split(','))
           : null
const ask = drag ? drag : arm ? { op: 'face', faces }
          : why ? { op: 'why' } : svg ? { op: 'svg' } : { op: 'shot', full: !flags.has('--viewport') }
if (kv.scale) ask.scale = Number(kv.scale)
if (kv.w)     ask.maxWidth = Number(kv.w)
if (kv.h)     ask.maxHeight = Number(kv.h)
if (kv.bg)    ask.bg = kv.bg

// print the render telemetry (the over-time model→cells story) — shared by `shot` (rides r.render)
//  and `--why` (the whole reply IS it).  dt = ms from the last layout settle (the epoch the owner named).
function printRender(cr) {
    if (!cr) { console.log('  (no render telemetry — reload the runner tab so the renderer remounts)'); return }
    // TWO RENDERERS (2026-09-09): Vytui pushes its own film strip to vy_render and the runner serves
    //  whichever renderer actually stood the Book.  The Vyto shape answers a different question — not
    //   "did the model become cells" but "is it SMOOTH" — so it prints its own verdict line.
    if (cr.renderer === "vytui") return printVyto(cr)
    const sy = (b) => b == null ? '?' : b ? 'yes' : 'no'
    console.log(`render gate: voronoi_on=${sy(cr.voronoi_on)} saw_stuffy=${sy(cr.saw_stuffy)} pref=${cr.voronoi_pref == null ? 'auto' : sy(cr.voronoi_pref)}`)
    console.log(`   now: seeds=${cr.seeds} cells=${cr.cells} nodes=${cr.nodes}${cr.since_settle_ms != null ? ` · ${cr.since_settle_ms}ms since last settle` : ''}${cr.diag_cures ? ` · ♒ diag cured ×${cr.diag_cures}` : ''}`)
    if (cr.cells === 0 && cr.seeds >= 2) console.log('   ⚠ ≥2 seeds but 0 cells — the render gate is trapping data (F1/F6)')
    if (cr.saw_stuffy === false) console.log('   ⓘ never armed (saw_stuffy=no) — no crushed chunks reached the render (empty world, or the seed never fired)')
    console.log('   log (dt ms from last settle):')
    for (const e of cr.log ?? []) {
        const { t, ev, dt, ...rest } = e
        const kv = Object.entries(rest).map(([k, v]) => `${k}:${v}`).join(' ')
        console.log(`     ${String(dt == null ? '·' : (dt >= 0 ? '+' + dt : dt)).padStart(6)}  ${ev.padEnd(9)} ${kv}`)
    }
}

// the VYTO film strip: a smoothness verdict, not a model→cells story.  The four tells are forced
//  watchdog landings (never settles), motion EPISODES (many short ones = flashing), jank frames
//   (>32ms), and how soon after a settle something re-woke the loop (a small number repeated = chatter).
function printVyto(r) {
    const v = []
    if (r.forced > 0) v.push(`\u25a3\u26a0 ${r.forced} FORCED landing(s) — the layout never settled on its own`)
    if (r.jank > 0)   v.push(`${r.jank}/${r.frames} janky frames (>32ms)`)
    console.log(`vyto render: ${r.worlds} LIVE world(s) · ${r.springs} springs · ${r.cells} cells · ${r.moving ? "MOVING" : "at rest"}${r.leaked ? ` · \u26a0 ${r.leaked} dead world(s) still tracked` : ""}`)
    console.log(`   smoothness: ${r.episodes} motion episode(s) · ${r.forced} forced · ${r.jank} jank · mean frame ${r.ft_mean_ms ?? "?"}ms · worst ${r.ft_max_ms}ms`)
    console.log(`   calm: disp ${r.last_disp} / drift ${r.last_drift} (floors ${r.calm_eps} / ${r.drift_eps}) · settle needs ${r.settle_frames} calm frames · watchdog at ${r.max_motion_frames}`)
    if (r.since_settle_ms != null) console.log(`   ${r.since_settle_ms}ms since the last settle`)
    for (const line of v) console.log(`   ${line}`)
    if (!r.frames) console.log('   \u24d8 no frames integrated — a driven Book is PARKED (it jumps to target and strikes no settle); run --why on a LIVE page to see motion')
    console.log('   log (dt ms from last settle):')
    for (const e of r.log ?? []) {
        const { t, ev, dt, ...rest } = e
        const kv = Object.entries(rest).map(([k, v]) => `${k}:${v}`).join(' ')
        console.log(`     ${String(dt == null ? '\u00b7' : (dt >= 0 ? '+' + dt : dt)).padStart(6)}  ${ev.padEnd(9)} ${kv}`)
    }
}

const ws = new WebSocket(`${WS_URL}?addr=${encodeURIComponent(addr)}`)
ws.on('error', (e) => { console.error(`✗ relay ${WS_URL}: ${String(e?.code ?? e?.message ?? e)}`); process.exit(1) })
const opened = await new Promise((r) => { const wd = setTimeout(() => r(false), 5000); ws.on('open', () => { clearTimeout(wd); r(true) }) })
if (!opened) { console.error(`✗ relay ${WS_URL}: connect timeout (5s) — is the dev server up and ?B= a runner booted?`); process.exit(1) }
await relayHello(ws)

const reply = await new Promise((resolve) => {
    const timer = setTimeout(() => resolve({ ok: false, error: 'no reply in 12s — is a runner tab open (and reloaded since the shot handler landed)?' }), 12000)
    ws.on('message', (data) => {
        let m; try { m = JSON.parse(String(data)) } catch { return }
        if (m.corr !== corr) return                                  // relay control:log + other corrs — ignore
        clearTimeout(timer)
        if (m.control === 'undeliverable') resolve({ ok: false, error: 'no runner connected to the relay (frame dropped)' })
        else if (m.control === 'runner_ack') resolve(m)
    })
    ws.send(JSON.stringify({ header: { type: 'runner_ask', from: addr, to: TARGET, seq: stamp, corr }, ask: PLAYER_PUB ? { ...ask, pub: PLAYER_PUB } : ask, corr }))
})
try { ws.close() } catch { /* already closing */ }

if (reply.control !== 'runner_ack' || reply.ok === false) {
    console.error(`✗ ${ask.op}: ${reply.error ?? reply.result?.error ?? 'failed'}`)
    process.exit(1)
}
const r = reply.result || {}
if (drag) { console.log(JSON.stringify(r)); process.exit(0) }
if (arm) { console.log(`◈ faces armed: ${JSON.stringify(r)}`); process.exit(0) }
if (why) { printRender(r); process.exit(0) }   // the whole reply IS the telemetry
if (svg) {
    if (!r.svg) { console.error(`✗ svg: runner returned no svg (${JSON.stringify(r)})`); process.exit(1) }
    const svgout = out.endsWith('.png') ? '/tmp/runner_shot.svg' : out
    writeFileSync(svgout, r.svg)
    console.log(`🩻 ${svgout} — ${(r.svg.length / 1024).toFixed(0)}KB · ${r.w}×${r.h} · ${r.paths} paths ${r.labels} labels${r.groups != null ? ` · ${r.groups} vsub-groups (state ${r.state_vsubs})` : ''}${r.svgs > 1 ? ` · ${r.svgs} svgs` : ''}${r.cands ? ` · cands [${r.cands.join(' ')}]` : ''}`)
    // THE MOLD MAP — Vyto's faces are HTML over the svg, so they never appeared in this capture and
    //  "the overlays are puddled while the cells are spread" was unreadable from here.  Now every mold
    //   rides the svg as a dashed box, and the overlap tally says how bad the puddle is in one number.
    // THE ROOM READOUT — "is the glass using the bag it was given?"  The owner's report ("a 16:9 space
    //  with one big orb in the middle, with gaps on either side of it") was a geometric fact nobody could
    //   read off this capture without hand-parsing paths, so read it here: the cloud's extent against the
    //    viewBox, per axis.  A cloud filling under ~70% of an axis is the gap being described.
    {
        const vb = (r.svg.match(/viewBox="([^"]+)"/) ?? [])[1]?.trim().split(/[\s,]+/).map(Number)
        const cells = [...r.svg.matchAll(/class="cell([^"]*)"\s+d="([^"]+)"/g)]
        if (vb?.length === 4 && cells.length) {
            let mnx = Infinity, mny = Infinity, mxx = -Infinity, mxy = -Infinity
            let crushed = 0
            for (const [, cls, d] of cells) {
                if (/\bcrushed\b/.test(cls)) crushed++
                const n = d.match(/-?\d+(?:\.\d+)?/g)?.map(Number) ?? []
                for (let k = 0; k + 1 < n.length; k += 2) {
                    if (n[k] < mnx) mnx = n[k]; if (n[k] > mxx) mxx = n[k]
                    if (n[k + 1] < mny) mny = n[k + 1]; if (n[k + 1] > mxy) mxy = n[k + 1]
                }
            }
            const fx = ((mxx - mnx) / vb[2] * 100).toFixed(0), fy = ((mxy - mny) / vb[3] * 100).toFixed(0)
            console.log(`▦ frame ${vb[2]}×${vb[3]} · cloud ${mnx.toFixed(0)},${mny.toFixed(0)} → ${mxx.toFixed(0)},${mxy.toFixed(0)}`
                + ` · uses ${fx}% × ${fy}% of the bag · ${cells.length} cells (${crushed} crushed)`
                // rows that got NO cell — crowded out by the cut, or under the vanish floor.  They are
                //  chips in the corner note on screen, and that note is HTML, so this line is the only
                //   place a capture can learn they exist.  A SILENT ZERO AND A TAB THAT CANNOT ANSWER
                //    LOOK THE SAME, which is the whole a-no-op-that-answers failure — so say which, the
                //     way the fit column does.  (The attribute is read off the live element; the rebuilt
                //      svg does not carry it, so grepping the file will never find it.)
                + `${r.noroom == null ? ' · (no-room: old tab)' : r.noroom ? ` · ${r.noroom} with no room` : ' · 0 with no room'}`
                + `${r.foamereo != null ? ` · foamereo "${r.foamereo}"` : ''}`)
            // THE SEAT REGIME's own line, printed only when it is actually on — a foam capture should
            //  read exactly as it always did.  `bad` is the worst aspect ratio the standing deal is
            //   producing (the re-deal trigger) and `wait` is rows the grid could not seat one-each;
            //    both are zero on a healthy glass, and both are invisible in the svg without this.
            //  AND SAY WHEN THE TAB CANNOT ANSWER.  `seat: null` means the tab is running a build from
            //   before the regime existed — which looks EXACTLY like "the regime is off" if you only
            //    print the on case, and that ambiguity is the whole a-no-op-that-answers failure.  It
            //     is also the first thing to check when a switch appears not to work.
            if (r.seat == null) console.log('▤ seat  (old tab — no data-seat; it has not picked up the seat build)')
            else if (r.seat) console.log(`▤ seat  ON · deal badness ${r.seatbad ?? '?'} · waiting ${r.seatwait ?? '?'}`
                + ` · re-deals ${r.redeals ?? '?'} this session`)
            // the FOCUS regime outranks the seat and the foam both — say which regime is actually
            //  drawing, off the foamereo the tab itself declared (2026-08-10, the belly pivot).
            else if (String(r.foamereo ?? '').split(',').indexOf('focus') >= 0)
                console.log('▤ focus ON (belly regime — one big blob + icon buds; assigned, still)')
            else console.log('▤ seat  off (foam regime)')
        }
    }
    if (Array.isArray(r.molds)) {
        console.log(`▣ molds: ${r.molds.length} · overlapping pairs: ${r.overlaps}`)
        // ── THE CELL JOIN (2026-08-11, the owner: *"I need the Heist given more measurements to check
        //  it's fitting into the cell good"*).  A mold's own numbers can only ever say what the FACE did
        //   with its box; the question is about the box's relationship to the WALL it sits in, and until
        //    the cell paths carried `data-key` the two layers could not be joined at all.  Now they can,
        //     so do the arithmetic here rather than ship more numbers over the wire:
        //      · the cell's polygon area (shoelace over the path's points — the Q control points ARE the
        //         original corners, so including them measures the un-rounded cell, which is the honest
        //          one: corner rounding is decoration, not room),
        //      · what share of it the mold covers — the "am I using my cell" number,
        //      · and how many of the mold's four corners are actually INSIDE the wall.  <4 is the fault
        //         that matters: a face hanging out of its own cell, which no size or fit column can show.
        const cellPolys = new Map()
        for (const mm of r.svg.matchAll(/<path[^>]*class="cell[^"]*"[^>]*>/g)) {
            const tag = mm[0]
            const key = (tag.match(/data-key="([^"]*)"/) ?? [])[1]
            const d = (tag.match(/\sd="([^"]+)"/) ?? [])[1]
            if (!key || !d) continue
            const n = d.match(/-?\d+(?:\.\d+)?/g)?.map(Number) ?? []
            const pts = []
            for (let k = 0; k + 1 < n.length; k += 2) pts.push([n[k], n[k + 1]])
            if (pts.length >= 3) cellPolys.set(key, pts)
        }
        const area_of = (p) => {
            let a = 0
            for (let i = 0, j = p.length - 1; i < p.length; j = i++) a += p[j][0] * p[i][1] - p[i][0] * p[j][1]
            return Math.abs(a) / 2
        }
        const inside = (x, y, p) => {
            let win = false
            for (let i = 0, j = p.length - 1; i < p.length; j = i++) {
                const [xi, yi] = p[i], [xj, yj] = p[j]
                if ((yi > y) !== (yj > y) && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) win = !win
            }
            return win
        }
        // `fit` is the whole point of this map (2026-08-10): a mold's SIZE cannot say whether the face
        //  got what it asked for.  Print it beside the natural box, and flag anything under 0.95 —
        //   `fit` is an area penalty squared, so 0.70 is a face at 49%, which is what an aspect-ratio
        //    starve looks like and is invisible in the size column.  Older tabs send no fit; say so
        //     rather than printing a confident 1.000 nobody measured.
        for (const m of r.molds) {
            const size = `${m.w}×${m.h}`
            if (m.fit == null) { console.log(`    ${String(m.key).padEnd(28)} ${String(m.x).padStart(7)},${String(m.y).padStart(7)}  ${size}   (fit: old tab)`); continue }
            const pct = Math.round(m.fit * m.fit * 100)
            const mark = m.fit < 0.95 ? `  ⟵ ${pct}% of its natural area` : ''
            console.log(`    ${String(m.key).padEnd(28)} ${String(m.x).padStart(7)},${String(m.y).padStart(7)}  ${size.padEnd(14)} fit ${m.fit.toFixed(3)} of ${m.nw}×${m.nh}${mark}`)
            // ── the fit-into-the-cell lines, one indent deeper, printed only when the tab sent them
            //  (a tab predating this build says so once rather than printing confident blanks).
            if (m.ovx == null) { console.log(`      ↳ (box: old tab — no ovx/sl; reload the runner)`) }
            else {
                // OVER THE BOX IS ONLY A FAULT FOR A FACE THAT WAS HANDED ITS BOX.  A stretched face
                //  (`lay` present) is laid out at an ASSIGNED column inside an assigned rectangle, so
                //   content past it really is cut.  Every other face lays out at its natural size under
                //    `overflow: visible` and spills UNDER its smaller neighbours on purpose — the spill
                //     law.  Printing "CUT OFF" at that is the instrument crying wolf at the design.
                const over = m.ovx > 1.01 || m.ovy > 1.01
                const air = (m.slx ?? 0) > 0.15 || (m.sly ?? 0) > 0.15
                const pct = Math.round((Math.max(m.ovx, m.ovy) - 1) * 100)
                console.log(`      ↳ box: ${m.lay ? `stretched · lay ${m.lay} · ` : ''}col ${m.col}px`
                    + ` · content ${m.ovx.toFixed(2)}×${m.ovy.toFixed(2)} of its box`
                    + (m.slx == null ? '' : ` · air ${(m.slx * 100).toFixed(0)}%×${(m.sly * 100).toFixed(0)}%`)
                    + (over ? (m.lay ? `  ⟵ CUT OFF (${pct}% over)` : `  ⟵ spilling ${pct}% (visible — the spill law)`) : '')
                    + (!over && air ? `  ⟵ rattling (air on ${(m.slx ?? 0) > 0.15 ? 'x' : ''}${(m.sly ?? 0) > 0.15 ? 'y' : ''})` : ''))
            }
            const poly = cellPolys.get(m.key)
            if (!poly) { console.log(`      ↳ cell: (no wall keyed ${m.key} — a disc/loose cell, or an old tab)`); continue }
            const ca = area_of(poly), ma = m.w * m.h
            const corners = [[m.x, m.y], [m.x + m.w, m.y], [m.x, m.y + m.h], [m.x + m.w, m.y + m.h]]
            const inn = corners.filter(([x, y]) => inside(x, y, poly)).length
            console.log(`      ↳ cell: area ${Math.round(ca)} · mold ${Math.round(ma)} = ${(ma / ca * 100).toFixed(0)}% of the wall`
                + ` · corners inside ${inn}/4`
                + (inn < 4 ? `  ⟵ HANGING OUT of its own cell` : ''))
        }
    }
    process.exit(0)
}
if (!r.png) { console.error(`✗ shot: runner returned no png (${JSON.stringify(r)})`); process.exit(1) }
const buf = Buffer.from(r.png, 'base64')
writeFileSync(out, buf)
console.log(`📸 ${out} — ${(buf.length / 1024).toFixed(0)}KB · canvas ${r.w}×${r.h}${r.full ? ' (full extent)' : ' (viewport)'} · ${r.nodes} nodes ${r.edges} edges${r.diag_cures ? ` · ♒ diagonal satan cured ×${r.diag_cures}` : ''}`)
printRender(r.render)
process.exit(0)

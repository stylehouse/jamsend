# CLAUDE.md

Project context loaded by every Claude Code session in this repo.
Keep it current; it is the memory you would otherwise re-type into each fork.

Distilled from a run of handover notes; only the durable shape was kept,
 not any single session's fixes or open threads. Correct anything stale.

**Before touching the belief loop, `req`/`ttlilt`, the compile pipeline, or anything a Story
 snaps: read `src/lib/O/spec/Coding_guide.md` — the non-obvious mechanics (wake ≠ hold, the
  ttlilt rules, the all-holds compile→rerun chain, and "verify a timing fix by re-running").**

## The one bet

Everything here is one bet made at every layer: **turn every kind of state — a song, a
 test, a friendship, an error — into the same legible living matter, held where a group
  can see it, prove it, and rewrite it while it runs; pour music through it first.**
The posture doc — the community of ghosts, what counts as true, the tells that the bet is
 being broken — is `src/lib/O/spec/Homethink_todo.md`. Read it to stand somewhere before
  touching anything.

## What jamsend is

A peer-to-peer music app: Svelte 5, served by the dev container on 9091,
 WebRTC for the streaming (so the dev server must be reachable on localhost,
  which is a secure context), peerjs alongside, a music library mounted
   read-only at /music.
On top of the app sits a large authored machine: a test|story runner, a live
 Cytoscape visualisation, and a compile|run pipeline for editable docks.
Most work happens in that machine, not the streaming itself.

## The data model — C objects (particles)

Everything is a particle, a `C` (TheC). A particle's type is its **mainkey**,
 the first key of its `sc` map. `mainkey(n)` is `Object.keys(n.sc)[0]`.
Mainkeys are mutually exclusive type tags; the first key of any sc should
 never appear as a non-first key of another.

Two child stores:
  `sc`: scalar string-children, encoded and persisted.
  `c`:  runtime refs and backlinks, never encoded.
Objects|functions belong in `.c` only; an object value in `.sc` is fatal
 at encode time.
A snapped boolean rides as `1` or **absent**, never `false`/`0`: a JS boolean is not
 a clean scalar string and snaps inconsistently (a flat `dim:false` one tick, a munged
  `{"dim":false}` JSON object the next). Prefer **deleting** the key to setting it `0`,
   and prefer a C method (`replace()`/`r()`/roai's replace) over a raw `delete n.sc.key`
    so the change is tracked and the snap stays consistent.

**Identity is per-shelf; a mainkey is what the thing IS, and a reference is its own
 kind.** A thing exists ONCE under a given container as its mainkey — the **holding**
  (a `%Record` in a `%Library` carries or materialises its audio chunks). Anything that
   merely NAMES that thing elsewhere is a **referring particle** wearing its OWN mainkey
    and carrying the id — never a second particle impersonating the holding's mainkey.
     A 1:1 reference can let the mainkey carry the identity, keeping the join key beside
      it (`Card,id:X` — a catalog listing — sits beside `Record,id:X` — the holding — and
       the shared `id` IS the join). A **many:1** reference wears an `of:` pointer
        (`Reco,by:X` / `Heist,of:X` — many events per track; the `Spin`/`Like`/`Grab` Jam ledger that
          used to illustrate this was deleted 2026-09-04, see spec/Radio_circuit_todo.md).
         The tell you got this wrong: two DIFFERENT shapes under one mainkey (the old
          magazine minted `%Record` cards that looked exactly like holdings — "there's
           only one of anything", the human).

**Never stamp a maybe-undefined sc value.** `i({ path: rec.sc.path })` where `rec` has
 no `path` writes `undefined` into sc, and the encoder faithfully brands the line
  `{"undef":["path"]}` (Text.svelte `objecties.undef`) — an honest marker of a sloppy
   mint. Guard it: `if (rec.sc.path) card.sc.path = rec.sc.path` (the album/body_hash
    idiom). An `undef` marker in a snap is a **mint bug**, not furniture — go fix the mint.

**An owner drops its finished transient reqs.** `finish(req)` marks `%finished` and bumps
 but does NOT detach the req, so a snap fills with dead `req:...,finished` rows (38 landed
  `awaitbuf`s per pulled track, before the cull). Once a transient `%req` has served, DROP
   it (`host.drop(req)`) at a safe seam — the req sweep iterates a fresh `o()` snapshot, so
    a detach never corrupts the live iteration. Transient reqs are scaffolding, not ledger;
     leave in the snap only the reqs whose in-flight state is worth SEEING.

Notation we use when talking about particles:
  `%Text` means `{Text:1}`; `%LE` means `{LE:1}`, never write `%LE,1`,
   unless the property obviously carries a value, as in `%Spotlight,src`.
  alone: `%like,this`; in a structure: `/like,this/written:is`.
  a property of a thing: `Text%dige`.

**Mainkeys can be multi-word — ruled 2026-09-20, correcting an over-tight reading a session gave itself.**
 One word is the ideal, not a rule: the codebase already carries `NotGrant`, `TimeTotal`, `EntropyProfile`,
  `ActiveInterest`, `MyCave` as live mainkeys. A weird/compound particle can wear a weird/compound name —
   pick what a reader would recognise, not what fits a syllable budget.

Find-or-create on a container:
  `C.o(sc)` returns matching children; `C.o(sc)[0]` is the existing one.
  `C.i(sc)` creates.
  `C.oa(sc)` is a boolean probe only; retrieve with `o(sc)[0]`, not oa.
  `C.oai(...)` is find-or-create.
In a query, a numeric `1` is a **presence wildcard** (`{k:1}` = has key `k`, any value);
 a string or other value matches that value literally. `exactly(sc)` / `{exactly}`
  stringifies, so it forces a literal match — and turns a `{k:1}` marker into `k:"1"`,
   which no longer wildcards (the footgun behind moai's serial re-find).
Creation bumps version; watchers ($effect) react off that.

**Travel** is the tree-walk primitive over the C tree, depth-first.
 The encoders walk with Travel + mainkey to serialise generically. The mainkey
  **vocabulary gate is parked** (`enWaft`'s `all_knowing` defaults true — "relaxed
   about mainkeys so any tree encodes"), so an unknown mainkey does NOT skip or
    fault; a protocol (WAFT_PROTOCOL &c.) now only attaches `omit_sc` session-key
     stripping (`active, created_at, new, not_found` fall out silently). What still
      bites at encode: an **object|function value in `.sc` is fatal** (refs belong
       in `.c`), and `max_child_depth` silently cuts children below its bound.
A **snap** is the text serialisation of the C tree which Story makes between steps.

## Subsystems (each a "ghost" — a .svelte module of logic)

**House (H)**: the container hierarchy. `H:Mundo` is the root, things like
 `H:LeafFarm` nest under it, `top_House()` walks up to Mundo, and a mutex
  serialises ticks so a reader sees frozen state. `w:` are worlds (w:Lies,
   w:Cyto, w:Story), `A:` are actors. Particles classify by sc key; H|A are
    invisible, w is compound.

**The req machine** (Hovercraft.svelte): a stack of requirements at **maz**
 levels. `reqy(w).do()` runs each level; `needs_work = !finished && !ok` gates
  entry. `sc.ok` is pass-local: re-armed at the top of each do() pass, so it
   suppresses re-runs within one pass but never survives across ticks. A req can
    arm a **ttlilt** and bow out; `level.some(needs_work)` then halts descent.
 Lifetimes: `eternal` persists across ticks, `permanent` is one-per-ghost and
  owns a write.

**Story** (StoryGhost.svelte): the test|story runner. `toc.snap` decodes to
 **The**, whose buckets are `The/Steps` (each step + its notes), `The/OtherStuff`,
  and `The/Styles`. `The` is canonical storage (step), `This` is the live
   session (Step); `step_c(container, n, key)` is the unified find-or-create for
    both. `snap_step` reads world state via a ref pass (snap_H). `beliefs()` is
     a traced phase; `dige` is the change-sensitivity|digest used to decide what
      is worth re-emitting. A test may flag itself out of Cyto to spare the
       graph noise.
 New test assertions are SWORN: `this.story_swear(w, 'sentence')` — idempotent per run,
  harvested off the world to the `ave/%Assertioning` shelf before encode, and DECLARED in the
   Book's toc as `Assertion:<slug>,sentence:…` under its latch step — AUTOMATICALLY when a Book is recorded or
    accepted (`story_declare_all`, 2026-10-20; removing an oath = deleting its toc line) — so an absence reds the run
    by name even at `ok_pct:1` (`Cred_assertion_gaps` joins on the SENTENCE; slugs must be unique
     per step or Story wedges at `begun`). Prefer an em-dash to a comma in a sentence: a comma is safe (the
      encoder falls back to a JSON line) but reads worse. `%see:'sentence'` still exists but OBSERVES: it is expected to drop,
       and a drop is signal, not failure (`Seen_split_todo.md` is the migration ledger; 2026-09-08
        corrected — the older "authored as %see" reading here was stale). The snap-fixture diff
         stays the gate and the place to notice un-asserted detail.

**Cyto** (Cyto.svelte, view in Cytui): the live Cytoscape view. `cyto_scan`
 walks the particles, `cytyle_classify` returns skip|invisible|compound,
  surviving `n%*` become `cyto_node`s. Styling is **Matstyle** now, not the old
   cyto_nstyle branches. Animation is a **wave**: cyto_update_wave bumps version
    and a grawave duration drives the timing, Cytui animates off the $effect.
 `source_n` backlinks the node to its particle on `.c`, so no encode cost.

**Matstyle** (Matstyle.svelte): auto-swatch. Classifies a particle by mainkey
 and autovivifies a `matstyle:<key>` under `The/Styles`, with `%style:*` and
  `%meta:*` children stored C-within-C, not as flat sc keys. `dose_drives`
   interpolates a size from a dose value between min|max. The styles ride in
    `H.ave` beside This and swatches; the graph stays clean for streaming data.

**Text** (Text.svelte): the matching and encode|decode primitives. `enLine`
 encodes a line, `enWaft` encodes a Waft tree, and `mainkey_match` is the
  generalised rule matcher (returns skip|munging|thence|mainkey) that enLine
   calls internally. Protocols (WAFT_PROTOCOL and the like) are inline rule
    sets that attach omit_sc per mainkey.

**Lies**: the compile|run pipeline for editable docks, a req-stack all the way
 down. `LiesStore` (req:Store, the IO pump) settles finished writes|reads in
  phases. `LiesCortex` (req:Cortex) is the compile foreman. `req:Codebit` is
   one-per-dock and owns the generated write; `req:Rundown` is the runner, and
    `Pantheate` and `BlastPit` are where a run lands. Errors thread back to the
     editor through `Codebit%of_dock`. The document tree is Waft → What → Doc →
      Point (DocMinimap shows it, Lang_apply_openness folds it around engaged
       Points).

**The land (Ghost/L, src/lib/L)**: the bet turned on the code itself. `Atlas.g` keeps
 what the code SAYS (the compiler's `%Map` for every doc, headless, kept — `w:Atlas/Doc/Map`),
  `Electrode.g` keeps what it DOES (both ends of every ghost call, reduced on demand to
   `w:Electrode/Graph/Method/Flow`), `L/BigWordland.svelte` is the room — **Wordland, the modern search-first editor
    being built (`role:hacker`, read-only), distinct from Editron, the current `role:editor` webapp whose organs it
     repurposes**. **`/Desk?G=Land` is the land as a page** (Ghost/L/LandPage.g + L/LandFace.svelte — the censuses as rows, a `:verb` hole, `:pane` CodeMirrors aligned on a method;
     no Book under it).  L ghosts are NOT in the
    spine manifest: a runner gets them via `runner_ask ghost_load Ghost/L/X.g --stand=X`, and a
     tab reload drops them (and makes their Books run hollow until re-loaded). Read
      `spec/Wordland_todo.md` first; `Stemdex_todo.md §0` has Atlas's history.

**elvis|elvisto**: the deferred cross-ghost call, as in
 `this.elvisto('Story/Story', 'fn', {...})`; a method on another ghost, run
  later rather than reached into directly.

## Commits are the human's job

Never stage, commit, or push. Leave every change in the working tree.
The human reviews the diff on the host and writes the commit message.
When you think a commit point has been reached, say so; do not run git
 to record it.

## "handover" really means "handoff doc" or even "continuation brief."

At resting points similar to commit points, but for context management, we jot down and restart the session.
A handover that's a changelog (what I did) is the weakest, most disposable part.
The load-bearing part is `destination + the knowledge that detonates the bomb if the next person doesn't have it + the next move`.
Show the arc, not just the diff.


## Read Waft:Everything first

`wormhole/Ghost/Everything/toc.snap` is the front door: one `What` per area of the program, each pointing
 (`FromWhat:Waft:…`) at that area's Waft — `Ghost/Net/Easy`, `Ghost/Swarm/Easy`, `Ghost/Music/Ality`,
  `Ghost/Music/Cave`, `Ghost/Vis/Visua`, `Ghost/Land/Wordland`, `Ghost/Hoho/Easy` — plus `Credence` (every
   Book). An area Waft lists its ghosts' MAIN functions as `Point,method:X,desc:<keywords>`. The keeping
    policy is the last `What` of Everything. **Everything and the area Wafts are HAND-KEPT tocs**, like
     `wormhole/Credence/toc.snap` (`src/lib/L/everything.js` was sublated 2026-11-09): edit them, then
      `node scripts/wafts_everything.mjs` (`--check` writes nothing) validates every row through `src/lib/L/wafts_keep.js` —
       every Doc exists, every Point is a def, no comma in a desc, every Book exists — and rewrites ONLY what is derived:
        Waft:Ghost/Rest/Unsorted, Everything's counted Whats, the tagged `wormhole/Ground/<Name>` tocs, their measuring twins `wormhole/Ground/Hacky/<Name>` (`Flavour:electrode`, spec/Electrode_todo.md §0) and `src/lib/A/grounds.gen.js`
         (a change there reloads tabs).  Run it with no editor tab up — the editor saves open Wafts back.  Credence: one
          `Funkcion:Storying,of_Book:…` row per Book, beside its neighbours.  A new Book gets its row there, and `Stands:<Ground>` in its own toc.

## Docs: specs, todos, and the history/ shelf

`src/lib/O/spec/` holds the design docs; **`spec/DocIndex.md` is their front door** (four sections — metaphysics and the code itself, the app foundation, Jamsend, the visual end — and one doc to open per topic). Two naming stances and one shelf:

- **`*_todo.md` is the default working doc.** A topic gets **one** todo (e.g. `Radio_todo.md`), not a
   litter of handovers. Every `*_todo.md` opens with a **`## 0.`** section a fresh session reads to learn
    *what to get on with next* — a few vague candidates is fine — and makes the **overall arc** clear
     somewhere, so the next person sees the destination, not just the diff.
- **`*_spec.md` is earned, not chosen.** Only the human promotes a doc to `_spec`, after reading and
   *preening* it; a spec is a blessed, stable statement. Don't self-promote a working doc — leave it a
    `_todo` and say so if you think it's spec-worthy. If the human says "spec" about a doc, they mean they
     want to read + preen it first.
- **Retiring → `spec/history/`.** When a doc's work has landed or it's superseded, move the WHOLE file
   into `src/lib/O/spec/history/` and prepend a historicity notice at its top (what it was + where the
    living content went). Do **not** leave a forwarding stub. Corollary a reader relies on: **a referenced
     `spec/X.md` that isn't there is almost certainly `spec/history/X.md`.**

## The ~3k svelte-check warnings are baseline noise

svelte-check reports ~3000 pre-existing errors|warnings — mostly implicit-`any`
 on untyped params and "Property X does not exist on type 'House'" (eatfunc|ghost-
  injected methods the House type doesn't declare). Don't worry about the total; it
   even drifts run-to-run from the incremental cache. To judge whether an edit
    regressed, grep the check output for the *edited file's* line range, not the sum.

## node_modules is one tree on one libc — keep it that way; never `npm install` casually

**Every container is `node:22-bookworm-slim` (glibc) and runs as uid 1000** — `app` (the dev server),
 `claude`, `jamserve` — and they all bind-mount the SAME `/app/node_modules`. Until 2026-09-17 the dev
  server was `alpine` (musl), so a native binary installed from one side was missing on the other:
   `Cannot find module @rollup/rollup-linux-x64-musl` took the app down for hours on 2026-08-07, with a
    rollup version drift (4.62.4 vs the lockfile's 4.40.2) riding along that made every SSR request 500
     with `__SVELTEKIT_PATHS_BASE__ is not defined`. One base ended that class; the leftover
      `rollup-linux-x64-musl` in node_modules is unused and harmless.

What still holds: **don't `npm install` on a whim** — the lockfile pins the tree, and `"prepare":
 "svelte-kit sync"` fires on EVERY install (even `--no-save`), regenerating `.svelte-kit/` under a
  running server. ⚠ **Neither `npm run check` nor `npx svelte-check` is safe while a tab is live** (found 2026-11-12):
   svelte-check rewrites `.svelte-kit/generated`, Vite full-reloads EVERY tab, and each music tab must be re-granted its folder
    by hand (the tab's `⏮ last life … FULL RELOAD — triggeredBy=` line names it).  Type-check only with no tabs up. If the tree ever drifts from the lockfile, a bare `npm i <pkg>` reconciles it —
    do NOT delete `package-lock.json` + `node_modules` and `npm i` (that throws away the pins).

**Diagnosing without guessing.** The dev server lives OUTSIDE the claude container (no docker socket,
 not in `/proc`), so you cannot restart it — but you CAN stand up your own on a spare port to decide
  whether the fault is the repo or their process: `SVELTEKIT_OUTDIR=.svelte-kit-9099 npx vite dev --port 9099 --host 127.0.0.1`, then
   fetch `/BigSoundland` ⚠ **ALWAYS with `SVELTEKIT_OUTDIR=`** — and a plain `npx vitest run scripts/X.spec.ts` too (it loads the same plugin; reloaded every tab 2026-11-28) (found 2026-10-04): any fresh process loading the sveltekit plugin rewrites
    its outDir (the skip-unchanged cache is in-memory); on the shared `.svelte-kit/` that makes :9091's Vite full-reload
     EVERY live tab, wedging Books mid-run. svelte.config.js reads the env var for exactly this. ⚠ **And it still re-optimizes the SHARED
      `node_modules/.vite/deps`** (found 2026-10-21): every FRESH :9091 load then dies "reading 'source'" until you `touch vite.config.ts`
       (restarts :9091, which re-optimizes its own deps; gate on 3 green pings). (A 200 with ~280KB of SSR'd HTML means the repo is healthy; `/` legitimately
    404s, the app has no root route). Related tell: `fetch('…:9091/src/lib/O/X.svelte')` returning 200
     while `/` returns 500 means your SOURCE is fine and the fault is server/tree state.
**Ownership.** Everything the dev server writes into the mount (`.svelte-kit`, `node_modules/.vite/deps`,
 `wormhole/Docindex`) is uid 1000's now. A `root:root 755` dir there is a leftover from before the
  switch — `sudo chown -R 1000:1000 <dir>` on the host, once.

## Verbs: a tab's controls are pluggable, owned, and list themselves

A **terminal** is a tab holding the repo (Atlas's nav), the cluster (its relay seat) and the dev server at once —
 BigWordland or an editor.  Its controls are **verbs**: any ghost may define `verbs_<Ghost>()` returning
  `[{ name, desc, args, where, writes, run(w, ask) }]`; `eatfunc` merges ghost methods onto the House, so the registry
   is simply the `verbs_*` methods present (`Verbs_all`/`Verb_find`/`Verb_run`, LiesFunk) — a loaded ghost brings its
    verbs.  `runner_ask verbs` lists them; BigWordland's hole runs them as `:verb args` (Enter) and answers as spine.
 **A verb that `writes` is refused by name in a hacker room or a music page** — writes belong to the editor terminal.
 **A `verbs_*` must stay a SYNC declaration table**: the `.g` compiler makes any method holding an `await` (even inside an
  arrow) `async`, so put each body in its own method and point `run` at it.  LiesFunk's old op chain is the fallback while
   families move out — **add new controls as verbs, never as another `op ===` branch.**  `spec/Verbs_todo.md` has the
    inventory (which ops and scripts move, which stay as the floor) and the Workshop (`Ghost/L/Workshop.g`, `Ghost/Play/`).

## Running a Story Book: a real Lies%runner request, never headless

Verify a Book by asking a LIVE runner to run it — not a headless boot.
 A runner is meant to be always available: a browser tab on :9091 booted as a
  runner (`?B=<Book>`), reachable over the same `/relay` websocket the editor uses.

`scripts/runner_ask.mjs` is the CLI to it (request|reply correlated by corr, like
 `ghost_compile.ts` but targeting the runner; reply is the live world, real wall
  clock, real AudioContext muted). `RUNNER_URL` defaults to `http://172.17.0.1:9091`
   (the dev server as seen from this container; `http://localhost:9091` on the host).
  - `node scripts/runner_ask.mjs ping`               — liveness `{role,channel,running}`
  - `node scripts/runner_ask.mjs run <Book> --watch` — become_book + poll to done|failed
  - `node scripts/runner_ask.mjs state`              — verdict + phase/n/total
  - `node scripts/runner_ask.mjs steps`              — per-Step ok|caveat|dige
  - `node scripts/runner_ask.mjs snap <n>`           — one Step's live got_snap
  - `node scripts/runner_ask.mjs rungos`             — held runs, each addressable `@uid`
 Exit 1 when a `--watch` run finishes red, so it scripts. `story_repl.mjs` is the
  interactive twin (`@uid` addresses a held run).
 **Many Books: `scripts/runner_sweep.mjs [--runner=<id>] [--reload] [--swap=a.g,b.g] [--quiet] <Book|Glob*>…`** — one line per
  Book (✓ / ~ flake / ✗ with a capped digest: oath gaps, first failing step, its snap diff vs the fixture, that run's console warnings /
   ∅ HOLLOW), a tally, exit 1 on a red.  Globs skip every Credence row carrying `unusual:<why>` (destinations, migrations, stale
    fixtures, runner-killers); `--list` prints the selection and runs nothing.  `⏱ timeout step N(<w>/<req>)` on a line = that step ENDED because a hold ran out (`Step%timeout`, naming the wait) — a green made of waiting; read it as a suspect (2026-11-29: zero in 53 Musu+Hoho Books, so a new one is news).  ⚠ A Book runs HOLLOW (no `req:wrangle`, 0 sworn) when its toc lacks `Stands:<Ground>` —
     a new Book's toc is born without it; add `  Stands:CoreTesting` (or its Ground) after `Opt/For` with its Credence row.  `--swap` only hot-swaps a
      recompiled ghost into a tab without a reload; a reload already gets the fresh `.go`.
 **A REMOTE NODE** (another host's server) works the same way, with discovery off the wire
  instead of the local registry: `RUNNER_URL=https://box:9999 node scripts/runner_ask.mjs
   runners --live` (an https origin becomes `wss://…/relay`). `--live` is implied whenever
    RUNNER_URL names a foreign HOST — `wormhole/Cluster/toc.snap` is a file on THIS box and
     describes only this box's relay. The census broadcasts pings and sweeps: the relay spends
      an addr-less asker's `corr` on the FIRST ack, so one broadcast finds exactly one tab and
       only repeated rounds enumerate the flock (it can miss a wedged tab; it never invents one).
 **⚠ djamsend is NOT remote** (owner, 2026-09-28): `https://djamsend.duckdns.org:9999/?I=<pub>` is Caddy in
  front of THIS box's own `:9091` dev server (container `jamsend-dev`). Its music tabs sit on the local relay —
   use the DEFAULT `RUNNER_URL` and address one with `--player=<pub>` (`minisnap`, `console`, `crew`, `dump`,
    `gates`; never `reload` — only a runner is reloaded remotely). The djamsend URL is unreachable from this container; don't try it. A music tab only answers once
     DIAGNOSTIC-ARMED — the owner runs `localStorage.setItem('socklog','1')` in its DevTools and reloads (or
      opens it once with `&socklog`). `runners` lists only armed players; a missing one isn't armed.  It is the ONLY
       switch (verbs ride the same channel) — the how-to is **`spec/Tab_reach_todo.md`** (Everything: "reaching a live tab").
 A tab's ping ack carries a real `role` — `'runner'` or `'player'` (a music page answers `player`;
  `LiesLies` stamps it at the one place a role is ever stamped, and `runner_ask` filters on the ack's own
   value, so a player is never dispatched a Book; the transition is one-way). `supervisor`'s `humdinger`
    stays the deeper tell (a Sounditron is machine-role runner; a courted humdinger is re-courted rather
     than run on), but the ack is the first word. *(Corrected 2026-09-07 — the older "the ack always
      says runner" reading was stale.)*
 `scripts/runner_shot.mjs` rides the same rails to SEE the render, the one thing a snap can't carry
  (pixels never round-trip a fixture): `shot <file.png>` = `cy.png()` of the live Cyto canvas; `--svg`
   = the voronoi glass as standalone greppable SVG; `--why` = the render telemetry film strip
    (gate + wave/morph/settle ring). `--runner=` takes a RAW relay addr — court via runner_ask first.

A runner that won't connect ("relay down", no ws attempt in the Network tab): read
 `src/lib/O/spec/Cluster_spec.md` §3.2b (boot→channel map, standup guards) + §3.3 (Brink
  badges + the diagnostic ladder) — cross-wired `gen/N/Tribunal.go` first, the editor staying
   green while every runner is down IS that tell.

**Tests that are not Books** (vitest specs, node proofs like `relay-test.ts`, headless eyes like `twin_eye.mjs`) are listed in
 `src/lib/O/spec/Test_scripts_todo.md` — **a new test script gets its row there in the same change**.  `npm run checks` is the commit gate.

Do NOT verify with `scripts/Story_cli_run.mjs` (the headless node+jsdom boot). It
 has real disk access, so it loads the GhostList off the wormhole and quiesces at a
  DIFFERENT depth than a live runner — its fixtures match *itself* but go all-red on
   the real runner (the GhostList footprint + boot-progress diverge). A green there is
    a bubble, not a gate; recorded fixtures must come from the live runner too.

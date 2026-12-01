# AtheoryNexus_todo.md — the open concepts, in one place, as few as they reduce to

*Started 2026-11-01 from the owner's overnight read of the threads ("keep it all well rounded and aware of what's proto and how").
 Atheory's record of what is BUILT stays `Atheory_design.md` (and its ledger §2); the order of the main works stays THE MAP
  (`Atheory_todo.md` §0.0).  This doc holds what is still a CONCEPT, reduced over four rounds with the owner (2026-11-01/02): each
   thread says what it is, what is ruled, and the lean.  When a thread is built it leaves here for `Atheory_design.md`; when it is
    parked it leaves for the doc named.  Older lists it gathers: `Atheory_design.md` §1.15 "Remaining conceptualisations" and §3
     "Where it's heading".*

## WHERE WE ARE — one row per country (kept current at every handoff; last 2026-11-28)

*Owner 2026-11-19: "I'm failing to be informed of where we're at enough, when I wander along."  This table is the answer: read it
 first, then the doc its row names.  Update the row you moved, in the same change.  Its twin is `Organs_todo.md` (the
 panopticon, 2026-11-19): this table says where each country is GOING; that one says what is WRONG inside each organ — debt,
 murk, dark switches — a line deleted when cleared.*

| country | where it stands | next | doc |
|---|---|---|---|
| **Atheory: rows, not signals** (frontiers A–F below) | A door ✓ · B disk drains itself ✓ · C first part ✓ · D Jobs ✓ · E slices 1–3a ✓ · **F built (2026-11-28): `%timesup` — a req’s wait is a letter to its future (`i_req_timesup`, `TheA_until`/`TheA_watch`, `:letters`, Book:AtheTimesup, the fuse in Land’s data graph)**.  Two outside arrivals now RUN on it: code moved (A:Codes, AtheCodePin) and /Radio's arrival (A:Radio>A:Arrive, AtheRadioArrive); Theory's holder edge (`TheA_edge`) does what a move decided and commits views | §0 NOW (2026-11-29): **Sunpit and J built and played with — §3.8e is the one-screen summary; Meadow (`:pane play Meadow`) is the ecology to watch** · IOing as one word · F's rest.  **C parked by measurement** (0 timeouts in 53 Musu+Hoho Books).  The toy now has all four motions (`AthePondDeadline`, `AthePondAddressed`) | §0.0 below, Coding_guide |
| **/Radio onto Atheory + Stuffica** | on a Ground since 11-07; rung 1 (the arrival as a compartment) built 11-19; the stoker tells it (rung 2, first part); rung 2 done (the stoker, chunks, presence and the radio's state tell; the clock wakes at deadlines); rung 3a the source choices as a compartment (A:Dial, AtheRadioDial) — uncommitted, owner press owed; rung 4 first slice (A:Sound tapes what the audio did); THE CURSOR: `tapes` reads every compartment on any tab (Land `:ask tapes`) | rung 2 rest (friends + catalog tell) → 3 a press is an arrival → 4 the radio's state on rows → 5 faces as views | AtheoryArrive_todo §7 |
| **Stuffica** | views + door built (Aprac §0); real runs commit views (proven: AtheRadioDial step 7); every face stands on one `Screen` (O/ui/screen.svelte.ts — ArriveFace, Stuffmush, Storica; uncommitted) | the door becomes TheA_io once screen worlds stand in the loop | AtheoryArrive_todo §7, Aprac_todo |
| **The land** (code legible) | **THE OBSERVER (2026-11-28/29): a world's kinds kept as rows while it plays — `%Kind`/`%Key`/`%Within`/`%Made`, `:kinds`, `:pane tour` (cards, dive into rows), kept across reloads, feeding the data graph's facts; the doc→world map (HackTe_todo §0 0b (1)+(2), Book:LandKinds)** · **the hacker room's rung 2 "see" (`:pane see`, 11-22): each line's deed in words + what a .g line compiles to (Wordland_todo §0)**; Atlas, Electrode, /Desk?G=Land, panes, `:ask`, code push + content names; THE NEXUS hand-kept (8 Organs, 8 Edges); **`:catch`** (Electrode — one method, one query, the first N occasions kept) and **A:Gardener** (Ghost/L/Gardener.g — the duty with its awakeness, the map read by deWaft, `sees` → Edges, catches commissioned; Book:GardenerStaple) built 11-20 | the Land page stands the Gardener once the derived Ground/Land carries it (owner runs `wafts_everything.mjs`); then a home for A:Clustation; the Gardener writing the derived tocs (the script retires); Exercise per step; writing on the Land page | §3.14–3.15 here, Wordland_todo |
| **Jamsend** (the music) | /Radio tuned live 11-10; pile built, owner-unseen | owner's look at /Desk?G=Pile; Musu `cid:` re-record (owner's go) | Pile_todo, Radio_todo |
| **Identity + the socket** | first peel (Jamsend.g) ✓, one-socket carrier dark, every Desk page is someone ✓ | parked by the owner (wallet, appliance) | Wallet_todo, Social_demarcation_todo §0.5 |
| **Further off** | the language (Cstructures), the glass, Emotion | — | DocIndex |

## 0.0 The land — where the work is (2026-11-03, owner: "a big lay-of-the-Atheory-land picture … so I can direct you to the actual frontier")

**The spine of it.**  A thing should run because a row is WAITING for it (a pulse on a synapse, a knock kept at a door, a
 `%TheAWait` answered), never because a wake-up signal happened to fire (a timer, an `$effect`, a throttle, a ttlilt).  Rows
  can't be lost; signals can, and every stall of the last month was a lost or swallowed signal (the begun-wedge drain, the
   48s think-merge, the 90s hold that woke nothing, the Storui `$effect` that steered a Book).  So the map is two countries.

```
 relay / runner_ask ──▶ Otro · Auto · GhostList spine · everything.js(479)          OLD — the gate, retiring
                            │
                            ├─ H:Story ── Story.svelte(3329) ◀── twin tax ──▶ StoryFu.g(3401)   on A:Story in a Desk
                            │     waits: setTimeout 18 · ttlilt 28                waits: setTimeout 20 · ttlilt 30 · top_House() 22
                            │
                            ├─ Hovercraft reqs(1245) ── ttlilt 56, feebly_ponder 5
                            ├─ Storui/Storica ── $effect 18 / 3  (the UI used to steer Books from here)
                            │
 ═══════ Housing(3660) — the shared floor ══════════════════════════════════════════════════════════
   wakes by SIGNAL: main(true) · ponder_now · i_elvisto('think') · feebly_ponder(41 in Ghost/) · the todo_version $effect
                    · drain come-back + gate timers · stuffing_heartbeat 3s
   scaffolding over those (delete when the signals go): _drain_dog 🐕 · Wormhole 📭 hand-on guard · stop() diag (temp)
   the door, slice 1: knock / door_open / door_shut (a count, not rows yet)
 ═══════════════════════════════════════════════════════════════════════════════════════════════════
                            │
                            ├─ Desk (Ground.g 245) ── A:Desk / A:Story / A:Hand(%TheAAttend:run) / A:Strip
                            └─ Theory.g(1326) ── TheA_run · synapse · axon · Turn · tape · %TheAWait · tendrils     NEW — runs on ROWS
                                  run loop inside beliefs() for As under %TheAAttend:run · Stuffica views · /Pondland
```

**Already runs on rows** (the new country, 44 Athe Books green): the ponds and `TheA_run`; the run loop in `beliefs()`; the Desk
 strip (a click is a pulse); `%TheAWait` holds (toy only); time as a taped IO (`TheA_io`, toy only).
**Still runs on signals** (the old country, where the hours go): Housing's todo and drain; Wormhole disk replies; Story's drive
 (per-step blanket think, gate holds by ttlilt); Hovercraft reqs; the UI `$effect`s; runner_ask's `stop()` cascade and reloads.

**The frontiers — each is one country moving, biggest payoff first (my order):**
| | frontier | what moves | deletes | proof |
|---|---|---|---|---|
| **A** | **The door finished** (§3.4) | knocks as ROWS `{what,by,from,corr,at}`; `feebly_ponder`, `main(true)`, `ponder_now`, `i_elvisto` enter through it; the step's blanket think becomes the door's own | the drain dog's reason to exist; feebly_ponder's Story gate | Athe* green, `door` trace on every step, 🐕 never fires |
| **B** | **Disk replies are rows** | a Wormhole settle lands as a pulse on the asker, not a `ponder_now` | the 📭 guard; the 48s class | AthePondTendril + a cold sweep with 0 📭 |
| **C** | **Story waits by news** (§0.1 item 1) — *parked 2026-11-29: measured 0 timeouts, see C MEASURED* | gate holds → `%TheAWait` answered by `Story_at`; the leash a pulse; a ttlilt that runs out alarms | most of StoryFu's 20 timers; `⏱ timeout` greens | AtheStory* faster, 0 timeouts |
| **D** | **Jobs as arrivals** (pure runner, step 2) | a relay `run` is a pulse on A:Runner; each job its own Desk; ending it drops the Desk | Auto teardown, `stop()` cascade, the reload wedge | `runner_sweep --desk` = normal sweep |
| **E** | **A page is an Identity standing on a Ground** (THE MAP 1, reworded — owner 2026-11-03: no `?B=`, a runner is told its Books) | `?I=` says who; the Ground says what it stands on — `Ground/Runner` = Core + Story + Runner, whose `A:Runner` takes `%Job` arrivals (D) in place of Auto's pick/teardown/rebuild; the Story's buttons become pokes on the Desk's Hand (like the step strip). RULED: `/Desk?I=…&G=Runner` — the Ground names the role (default: its name lowercased); see *E thought through* below | the twin tax; Auto; everything.js | the fleet green on Ground/Runner tabs |
| **F** | **Timesup — the req's wait as a letter to its future** (Hovercraft; ruled 2026-11-28, see F below) | `%timesup:<Method>,fire_in` holds like a ttlilt and, fired, calls its method; one timer per House | the scattered `setTimeout`→`feebly_ponder` wakes, then the ttlilt itself | every Book byte-identical + `Book:AtheTimesup` |
| **G** | **The pile as a landscape** (owner 2026-11-03, replaces porting a music organ) — **its own doc now: `Pile_todo.md`** (the showroom for Atheory, with the intro) | a filesystem listing (local FSA or remote mount) drawn as a floaty space; then a Heist setup that shows what is already where it goes and offers the user's OWN categories; then a merge page: a second FSA's download pile listened through and dialled into the collection, a long workflow kept over sessions | — (the first app built on the fabric) | a Book per rung |

**C and F thought through (2026-11-19, a proposal for the owner's ruling — nothing built).**
- *Where Story's step time goes, measured* (runner e747, the last 60 steps of the day, `quiesce` marks in the supply trace): ~0.2s a step;
   the 50ms poll (`poll_step`) blamed 165 polls on `in_Atime` (the 75ms quiet window after the last think) and 8 on a ttlilt, none on
    todo or leave_running.  So for an Athe Book **the poll is not where the time goes** — the quiet window is, and it is small.  The hours
     are in the music/Hoho Books' HOLDS: 107 `expecting()` call sites, each a ttlilt that ends the step by running out (`⏱ timeout`) when the
      work's own finish isn't news.
- **C, proposed — the step ends on news.**  (1) A hold is a row with its answer: `expecting()` writes `%TheAWait` on the step and the work's
   promise ANSWERS it (a pulse); its deadline stays only as an ALARM — running out is a red, not a caveated green.  (2) The Run House says
    "settled" at the end of a beliefs cycle with no todo and no wait standing; Story arms ONE quiet-window timer per settled news (a new
     cycle cancels it) — `poll_step`'s 50ms chain goes.  (3) The rekick and the stall blip stay, as alarms on a 1s timer.  **First slice:
      (1) for `expecting()` alone** (one function, 107 callers unchanged) — gate: the Musu+Hoho sweep, `⏱ timeout` count before vs after.
- **C, MEASURED 2026-11-29 — the premise above is stale.**  A ⏱ now names the wait that ran out (StoryFu `ttlilt_held` → `Step%timeout:<of_w>/<req>`,
   runner_sweep prints `⏱ timeout step 4(VytoMemo/memo_wait)`).  The census: **53 Musu+Hoho Books on the Desk default, ZERO steps ended on a
    timeout** (47 ✓, 6 ✗ all known — MusuMag/RaChase/RaStream/HohoWaftMap drift, MusuRadio/MusuTune refused for want of an AudioContext
     gesture on the runner).  The only timeout left in the fleet is VytoMemo step 4 (its parked race, F below).  So the hours are no longer
      in holds running out, and C's slice 1 (expecting()'s deadline as an alarm) buys little now; C's remaining value is (2), the poll chain
       as news — measured small for Athe Books.  Leave C until a step's time is shown to matter again.
- **F — reqs keep their bundle; their wait becomes TIMESUP (owner, 2026-11-28; replaces the 11-19 "attrition or re-found?" ask).**
   *"they COULD be alarms huh, with %expired_cb?"* … *"we're actually moving to the new %timesup that occupies the same space in the
    worker and connects to the same concepts but in Atheory."*  A `%req` is a good bundle of cross-time connectables (a standing intent,
     a per-pass gate, lifetimes, `finish`) and stays the worker's unit.  What was wrong was how it WAITS.  So nothing hunts reqs down; the
      wait is the piece that moves, and it is the same piece in both countries.
   - **Why: the ttlilt is half a timer.**  It holds Story's snap, but when it runs out only Story's poll notices (`o_Story_req_ttlilt`,
      "Story timeout"): the req is never asked, and outside a Book the ttlilt does nothing.  The wake half is scattered instead (41
       `feebly_ponder` in Ghost/; of its 81 `setTimeout`s most are awaited sleeps inside async work — a sleep is a wait
        nobody can see, the same disease).  `Story_future.md §8.2` ("ttlilt owns the wake — one coalesced timer") designed the
        fold and was never built.
   - **Timesup = a ttlilt plus a decider.**  `req/%timesup:<Method>,fire_in:<secs>` — a letter the req posts to its own future, naming
      the METHOD that decides when it arrives (a name, never a closure: it shows in a snap, survives a reload, and joins Atlas's `%Map`
       def).  It HOLDS, as the ttlilt does — it is a decision still pending.  Then one of two things:
       **satisfied** — the work lands, the req finishes, the timesup is revoked with it;  **fired** — `Method(req, row)` runs and
        decides: fail, retry, or re-arm.  The deliver-at time rides `.c` (a wall clock in `.sc` reds every fixture); `fire_in` is
         relative, so it may snap.  Identity = (req, method): the process that posted it re-arms by REPLACING it.  One timer per House,
          at the soonest deliver-at; letters due together on one req arrive as one delivery.
   - **The words** (they had drifted).  An *elvis* is a queued call — target + method + sc, on `H.todo` (`i_elvisto`).  A *think* is an
      elvis whose method is `think` (no message: "run your loop").  A *knock* (`knock()`) is a think with a reason, kept as a
       `{what,from,at}` row while a Story's door is shut.  So knock ⊂ think ⊂ elvis.  Same-aimed thinks merge at the head of the todo
        (`answer_calls`); an elvis naming any other method never merges.  **Letters** — the owner's word for the next generation of
         elvises, kept apart under that name and swapped in later: an elvis that is a visible row, can be postdated, and can be revoked.
          ⚠ `%Letter` is already a mainkey in `Ghost/Play/Post.g` (the postie toy), so the row's mainkey is unruled.
   - **⚠ How async work re-enters the worker (a documentation point that bites).**  `expecting(w, name, secs, async_fn)` is porcelain
      over the req machine: it hangs a finishing `%req:<name>` on w with a no-op `do_fn`, arms the hold, runs `async_fn` OFF the House's
       mutex, and on settle calls `reqyoncile(req, {finished})`.  That is not a direct finish: it posts an elvis (`reqyonciliation`)
        aimed at the req, which finishes it inside the House's own turn and then thinks (`feebly_ponder`).  **Async work comes back only
         as a letter, and a think always follows.**
   - **The four motions** — teaching it as ballistics, how a row moves in time:  **sent** (a letter, next pass) · **postdated**
      (timesup, holds) · **awaited** (`%TheAWait`, a letter someone owes me) · **standing** (a Sunpit, woken by change).  The A is the
       enclosure that holds time understandably: an A's letters are its pending futures.  Who ELSE hears of an expiry is `Story_future`'s.
   - **✓ (1) BUILT 2026-11-28** — `i_req_timesup` · `_timesup_schedule` (one timer per House) · `_timesup_due` (one `e:timesup`
      per req) · `e_timesup` (the method decides, then a think) in `Hovercraft.svelte`; the walker and the poll hold a timesup
       until HANDLED (past its deadline it is in flight, never "expired"); `finish()` drops it (`Stuff.svelte.ts`).  `expecting()`
        takes the method as an optional fifth argument.  **`Book:AtheTimesup`** (5 steps, 5 oaths, every step `timeout:0`): nobody
         answers → its method gives up · the work lands first → revoked · armed twice → fires once · a method re-arms itself ×3.
          Baseline (committed build, 10 Books using expecting|ttlilt): 9 ✓ 1 ✗ (MusuRaChase, its known `now=` red).
       **✓ the post office, first reading** — the verb `letters` (Theory.g `TheA_letters`, read only; `runner_ask letters`, `:letters`):
        every House on a tab, its letters sent (the todo), its timesups (method, on which req, seconds left, fired) and the holds
         Story's poll reads.  It lives in Theory for now; step (3) gives it its own home.
   - **✓ (2) begun 2026-11-28 — waits by letter, not by sleeping.**  `TheA_watch(w, name, secs, truth_fn, Method, every)` (Theory.g): a
      held-open `%req:<name>` carrying two timesups, the DEADLINE (Method) and a LOOK every `every`s (`TheA_watch_look`, finishes the
       req when the truth holds, else re-arms).  The replacement for the 300ms sleep loops (`Sounditron_await`, `VytoStaple_await`
        …) — NOT yet swapped into them: each swap moves that Book's fixtures (a look is a think, so `self,round` counts change), so
         each is its own accept.  **`TheA_until(w, name, secs, truth_fn)`** is the awaitable form — `await` it from async work exactly
           where a sleep loop stood (true when the truth came, false at the deadline; the req drops itself once answered).  Pilot:
            `WorkshopStaple`'s two loads wait on it (its `WorkshopStaple_await` loop deleted) — green on its OLD fixtures (no re-accept needed).
             **A race found and fixed:** `e_timesup` woke with `feebly_ponder` (the 200ms ambient throttle) — with nothing left holding,
              Story could snap before the think that reads the decision (AtheTimesup step 6, red 1 in 3).  A decision is news: it now
               wakes with `ponder_now`.  A watch's round count is wall-clock (a look is a think), so AtheTimesup carries the
                `Self_round` Entcase like the AthePond Books; green 3/3 caveat 0 after.  ⚠ the name is the req's identity: two concurrent waits must not share one.  **The Vyto swap (2026-11-28):** `VytoStaple_await`
           (62 callers) now waits on `TheA_until`.  Baseline 20/20 ✓; the first after-sweep found two bugs of the porcelain's own —
            (i) a truth already true at `TheA_watch`'s first check finished the req UNANSWERED, so the awaiter hung to its ttlilt
             (VytoBunch, VytoOrchestra ⏱) — the promise now rides the req from the start (`TheA_watch_done`); (ii) each look forced an
              unthrottled think where the sleep loop only nudged `main()` (ambient — a Story run mostly suppresses it): VytoMemo went
               5 → 64 rounds.  So **a timesup method that returns `false` says nothing happened** and `e_timesup` wakes nobody for it;
                a look that finds nothing nudges `main()` exactly as the loop did.  ⚠ **VytoMemo's hold is PARKED on the old loop**
                 (`VytoMemo_sleep_await`): on letters its memo oath swears for the first time (the step has only ever ended ⏱) —
                  either the memo proven, or vacuous (the pokes' debounced repaints may not have landed when the counter is read
                   in-turn).  Owed: someone who knows Vyto's paint path rules which.
                    A third fix on the way: an AWAITED watch's look that finds the truth returns `false` too (the awaiter's settle is
                     the news) — otherwise one extra round per wait (VytoMemo step 3: 4 → 5).  **Result: 21/22 clean at caveat 0** (every
                      Vyto Book + AtheTimesup + WorkshopStaple).  VytoMemo step 4 is a **pre-existing race** — ~1 run in 5 the memo holds
                       before its 14s runs out, red against a fixture that recorded the timeout; seen with every VytoMemo wait on the old
                        loop too.  The fix is the step ending on the memo's verdict, not a clock (noted in VytoTesting.g).
                     **Next swap:** `Sounditron_await` (the music boot waits — /music and the daemon in play, so run it on a quiet runner).  `Book:AtheTimesup` steps 6–7 prove it (a bell rung by another timesup ends a watch early; a truth that
          never comes — the deadline gives up).
       **✓ Visible in Land** (owner: *"make these visible … the visual interconnects and animal soul of each feature … part of a state
        ballet"*): `Ghost/Play/Post.g`'s dog now posts itself a timesup when it gets out (`%req:dog_home` › `%timesup:Post_dog_home,
         fire_in:7`; paused, the method re-arms a step instead of sending it home).  `:pane play Post` + `:pane data Post` draws the
          card (seen headless); `:letters` lists it; `:catch Post_dog_home` catches the decision.  **✓ The first soul — the FUSE** (2026-11-28): `Stuffmush_tree` carries a
           timesup row's live deadline (`row.due` off the point's `.c.C.c.at`), and `MushLevel` draws ⏳ with a fuse burning down to it —
            CSS runs the clock, keyed on the deadline so a re-arm springs back full, a flash when fired (filmed headless on Post: full
             when the dog gets out, draining, empty as the row ghosts, full again next outing).  **Owed — the other souls:** sent letters (the todo) as darts from writer to
             target — they are not particles, so the post office reading feeds the pane.
   - **✓ The toy has it too (2026-11-28, `Book:AthePondDeadline`, Atheory_design §1.13):** `TheA_ask(…, within)` posts the deadline to a
      Postbox compartment on a clock; first to land ends the wait (`pulse.c.owed`); an answer first REVOKES the letter (a pulse); anything
       after is `%TheALate`.  The four motions now all exist in the toy — sent, postdated, awaited, standing.
   - **Build order.**  (1) The mechanism, additive: `i_req_timesup` + the House timer + `e_timesup`, and `expecting()` takes an optional
      timesup method — the 112 callers unchanged, so every existing Book must stay byte-identical (baseline sweep first), and a new Book
       proves it.  (2) The postmark on letters in general (the scattered `setTimeout`→`feebly_ponder` wakes move onto it).  (3) Pending
        letters read as rows — in a NEW home for analysing what a Story is trying to do, not the Land (it has a lot going on).  (4) The
         physical algebra of how the simulation is trying to progress: each wait drawn with its two futures (the answer's method, the
          timesup's method) and a countdown between them.

**Progress 2026-11-03 (afternoon).**  **A BUILT** — every think for a shut House is kept at the door as a row (`c.door_rows`), both
 Storys open/shut it, Run trace `door think×N`.  **B's root BUILT** — the drain drives itself (a push microtasks `answer_calls`, the gate
  timer comes back while rows wait); 🐕 and 📭 stay as alarms and fired 0× across ~280 runs.  Found on the way: the morning's merge fix
   merged no aimed think (a named elvis always carries `to_A`) — HohoWaftMap piled 1480 thinks; corrected.  **C, first part BUILT** —
    `Story_at`/`story_sel` knock their holder unthrottled; a step that ends on its ttlilt is ok WITH A CAVEAT (1 of 139 Books: VytoMemo
     step 4).  **D slice 2 BUILT** — `runner_ask run --desk` lands as `%Job:<Book>,n` on Mundo's `A:Runner/w:Runner`; the Runner's think
      stands a fresh Desk and releases the last (Ground.g `Runner`).  Sweeps: Athe* 42/42 normal; `--desk` 127/137 — red on both paths:
       SwarmGot, MusuMag, MusuReco, and MusuBuddy/Ogg/Reap/MusuMag's Preview `cid`s (every chunk hash moved, deterministic — the
        browser's encoder or /music, not timing); red only on `--desk`: MusuRadioAim (friends "did not come online"), HohoWaftMap and
         MusuRaStream NEVER STARTED.  HohoWaftMap's fixture is stale anyway (lists src/lib dirs culled 2026-09-16).  HohoNets/HohoSurprise
          re-accepted (a `see:lies` line the fixtures caught mid-drop).  Then the `--desk`-only reds: MusuRadioAim FIXED (`Story_replaying` now looks in a Desk too, both
           Storys — the live 'gave up' leaked in); MusuRaStream did run all 40 on the Desk (its known `now=` red) — the sweep called it
            NEVER STARTED because the Desk run's phase sat at `begun` while every step went red (a reporting gap, owed); HohoWaftMap is
             stale.  So **the Desk runner is at parity** with the page Story: E (the Desk is the page) is unblocked.

**E thought through (2026-11-03 evening, owner: "/Desk?I=...&G=Runner should do it! lowercase that for a role name, but allow
 Ground to define its own, as well as lots else").**  One page, `/Desk`, two knobs: `?I=` WHO (an Identity), `?G=` WHAT it stands on
  (a Ground).  Everything else a tab is told, or its Ground declares.

 *What the knobs replace* — today a tab's kind is smeared over 9 knobs: route (`/Otro` `/BigSoundland` `/BigWordland` `/BigShapeland`),
  `?A=` toplevel, `?B=` `?E=` `?H=` (the letter IS the role), `?I=` alone (= idle runner), and five `H.c` stamps (`boot_role` editor|runner|daemon,
   `role:hacker`, `id_role` word|sound, `humdinger`, `book`).  The ack's role (runner|player) is derived from those.  The map:

 | today | on a Ground |
 |---|---|
 | `/Otro?I=x` (idle runner), `?B=Book` | `/Desk?I=x&G=Runner`; Books arrive as `%Job` (D) — no `?B=` |
 | `/Otro?E=Editron` | `G=Editor` (later; the frozen spine rides it — last to move) |
 | `?H=`, `/BigWordland` | `G=Land` (role hacker) |
 | `/BigSoundland`, `/` | `G=Music` (role player); `/` stays a mount of it for the invite links |
 | `/BigShapeland` | `G=Glass` |
 | daemon | `G=Daemon` — a runner that claims no role (Auto's own comment: creduler without the seat) |

 *The Ground's toc carries it.*  `wormhole/Ground/<Name>/toc.snap` already is a row shape (`Ground:Music … / Load:… / Beside:…`).  Add:
  `Role:<r>` (default: the name lowercased — Runner→runner), `Main:<A>` (the A the page runs from — Runner's is `A:Runner`, the one D built),
   `Face:<svelte>` (what the page mounts), and the knobs that are now `H.c` stamps (`Seat:none` for a humdinger/daemon, `Audio:aim`).
    Mundo then holds ONE row, `%Page,I:<prepub>,G:<Name>,role:<r>`, and every `boot_role ===` check reads it.  HAND-KEPT (owner: "shouldn't you be hand editing the Waft-like structure of the Ground? these generate-the-list scripts are quick to become obsoleted"): `wormhole/Ground/Runner/toc.snap` is written by hand — `Stands:Story`, `Main:Runner`, `Role:runner`, nothing else; every Book's code comes in by that Book's own `Stands:` when its Job runs.  The floor keeps reading Core from the bake (it has no wormhole yet); every other Ground is read from its toc.  everything.js only writes the Grounds it derives and never deletes one, so a hand toc survives it — its Ground half retires as the derived tocs get hand-kept one by one.

 *Two kinds of Ground, one shape* (owner: "many Ground/* are partitions of code we might load separately, but they are also whatever we
  might pack into a single executable|interpretable|docker-compose-but-for-this-paradigm").  A **partition** (Music, Glass, Swarm, Wire) only
   loads code.  A **composition** stands on partitions and says how to RUN: `Main:` (repeatable — a daemon might run `Main:Runner` and
    `Main:Music` side by side, like compose services), `Role:`, `Face:`, `Seat:`.  Having a `Main:` is what makes a Ground bootable;
     `?G=` refuses one without.  Its closure (`ground_closure`) IS the pack — the list of code plus the run rows — so the same toc that a
      tab boots from is what you'd bake into one interpretable bundle (`grounds.gen.js` is a first, code-only bake of it).  Naming habit
       open: compositions named for what runs (Runner, Daemon, Player), partitions for what the code is.

 *Running from a Ground*: `/Desk` boots a bare Mundo, the floor (`ground.ts`) loads Core + the closure of `G`, `Ground_stand` says it as
  particles, then stands the `Main:` A — and the page is that A's think.  Auto splits along its own regions: identity (`?I=` ensure / arrest /
   adopt / mirror) → an `A:Identity` every Ground stands under Main; the Creduler Lies + Supervisor + keep-awake → `Ground/Runner`; the Library →
    `Ground/Music` (or nowhere).  Auto stays for `/Otro` until the fleet is green on `/Desk` tabs, then retires.

 *Slice 1 (proposed)*: `src/routes/Desk` + `wormhole/Ground/Runner/toc.snap` (`Role:runner`, `Main:Runner`, stands on Story) + `%Page` on
  Mundo; Auto still runs underneath for identity + Creduler, but reads role from `%Page`.  Gate: `runner_sweep --desk` on a `/Desk` tab at
   parity with today's 127/137.  Slice 2: identity out of Auto into `A:Identity`.  Slice 3: Creduler/Supervisor into Ground/Runner; Auto off
    `/Desk`.

 *Slice 1 BUILT + LIVE 2026-11-03* (the owner's tab `/Desk?I=e747…&G=Runner`: Mundo holds `%Page,G:Runner,role:runner,I:e747…/%Main:Runner`, `A:Runner` stood at boot; AthePondRounds, AtheStoryInStory, HohoKeep green with NO `--desk`, each a `%Job`.  Found on the way: a Desk run never reported `step_done` — StoryFu `runner_phase` dropped every phase of a nested Story, the runner's own Desk Story included — so `runner_ask` gave up on any Desk run longer than RUNNER_BEGUN_MS (MusuRaStream's 'NEVER STARTED'); fixed by `w.c.report_up`, MusuRaStream now runs 40/40 (red only on its stale `now=`)): `src/routes/Desk` (mounts Otro); Otro reads `?G=` → `H.c.ground`, boot_role = the name
  lowercased when that is runner|daemon (the bootstrap: Core stays hard-wired in the bake until a toc is readable); `ground.ts` learns read
   Grounds over the bake (`ground_learn`/`ground_read`/`ground_role`/`ground_from_toc`); Auto `auto_ground` reads
    `wormhole/Ground/<G>/toc.snap`, stamps `%Page,G,role,I` + `%Main` rows on Mundo, includes Core, stands each Main's A; LiesFunk
     `Lies_page_runs('Runner')` makes every Book on such a page a Desk run (as `--desk`).  The Ground's `Stands:` is NOT included on the
      page — Story stands aside in each Desk (Desk_story), and each Book's own `Stands:` brings its code.  Gate: `runner_sweep` on a
       `/Desk?I=…&G=Runner` tab at parity with `--desk` 127/137.

 *Slice 2 BUILT + LIVE 2026-11-03*: Auto's whole who-am-I region (?I= ensure, arrest, legacy adopt, role default, mirror) is one method,
  `identity_settle` (Auto.svelte); on a `?G=` page it is `A:Identity/w:Identity`'s own think, which says `%Who:<prepub>` (or `%Arrested` while
   the IdHatch waits), and Auto holds the rest of its think until `%Who` stands; every other page runs it inline as before.  The owner's tab:
    `Who:e747cbed6a9ca919`, 3/3 green.  Next (slice 3): the Creduler Lies + Supervisor + keep-awake out of Auto into Ground/Runner — then Auto
     has nothing left to do on a /Desk page.
  *Slice 3, re-aimed (owner 2026-11-03: "shall we sublate Auto into something else? leaving it behind until the Music app at / is
   ported, then it can delete. but copy Credular etc out … perhaps Supervisor wants writing in the light of Atheory")*: don't move out of
    Auto — COPY out.  Auto stays as it is for `/`, `/Otro` and the Big*land pages until the Music app at `/` is ported onto a Ground;
     then it is deleted, not refactored.  Ground/Runner gets its own Creduler — and the Creduler and TheACode must sync up first: the
      Creduler loads the spine through its Lies and keeps `%GhostInclude` rows, while an A holds its code as `%TheACode`/versions
       (Atheory_design §1.2–1.3) — two ledgers of "what code is live" that a Ground/Runner page should keep as one.  Supervisor is
        rewritten, not copied, in Atheory's terms (a Seem over the runs? its roster as rows) — design pass with the owner.  Keep-awake
         copies as is.
  *Slice 3a BUILT + LIVE (2026-11-03 night) — the spine is the Ground's.*  `wormhole/Ground/Runner/toc.snap` carries hand-kept
   `Spine:` rows (WireTesting MusicTesting CaveTesting SwarmTesting GlassTesting + two lone .g no Ground wears yet: ErrchannelTesting,
    Supervisor).  On a `?G` page the Creduler loads THAT (LiesLies `Creduler_ghosts` → ground.ts `ground_spine_paths`: closures, Core
     first), holding pending until `auto_ground` has read the toc and woken it; elsewhere it is still `CREDULER_GHOSTS`.  Once loaded,
      A:Runner stands those Grounds (Ground.g `Runner_spine`), so what's live reads as `%TheACode:Ground/<Name>,dige` on A:Runner — the
       rows a Desk's A carries — beside the per-file `%GhostInclude` rows on the Creduler's w:Lies (which ARE the include door's shelf:
        already one per-file ledger).  33 includes live; 12/12 runs green across the Grounds.  **The arc:** the Spine shrinks as Books
         say their own `Stands:` (171 tocs still don't) until Runner points at one Ground and the run-Book verb brings the rest.
   Found on the way: on a Desk, a Book's `this.Story_error` (flat Story.svelte) rang on Mundo while the nested StoryFu drained its
    own House — ErrChannel red.  The flat door now homes on the nearest House a run marked (`err_run`); page runs unchanged.
   *Same night, owner "yes" to Credulate + "Stands would say which test code .g it uses right? so we can stop including all that
    everywhere?"*: **106 Book tocs gained `Stands:<X>Testing`** (recipe file → its Ground; scratchpad `stands_map.mjs`).  **Credulate
     records the Book's code as Grounds**: `%TheACode:Ground/<Name>,dige` per Ground in closure(Story + its Stands), digested as Theory
      does (Auto `Cred_book_code`; the diges match A:Runner's rows), and its `%GhostInclude` rows narrow to those Grounds' files; the
       trail's runs and `last_ok` carry the Ground rows too.  Off a Ground page (no Theory) it records every ghost, as before.
   **Test Grounds still to make (owner: "a few different test Grounds … containing fairly huge piles of code — like anything Radioey,
    anything Appey, anything Voroey")**: the Books whose recipe isn't in a `.g` — Hoho*, Leaf*, Understand*, Snap*, Stuff*, Engage
     (`test/Machinery.svelte`), Educarium — ride `.svelte` test ghosts every tab mounts; and the big app-side piles (Radios.svelte & the
      radio UI, the App/Big*land page code, the Voro svelte side) are mounted everywhere too.  Each pile wants a test Ground the Books
       that need it say they stand on, so a tab mounts it only then.  Needs: the floor loading a `.svelte` ghost (today `ground_include`
        loads gen `.go` only), and a hand-kept Ground being readable by Story's loader (today only the bake + what auto_ground learns —
         why ErrchannelTesting still rides the Spine as a lone .g).
   **The Spine trimmed to `Wire` + the two lone .g** (10 files flat, was 33) — every other Ground now comes by a Book's Stands.
    It showed the test Grounds are TANGLED: Music/Cave/Swarm/Wire Testing call into each other (MusuPier needs PeerTesting's `Lake_link`;
     scratchpad `xref.mjs` lists every cross-Ground `this.X`), while Glass/Core/Land Testing need only Story.  So the 80 Books of those
      four stand on all four (`Stands:WireTesting` `MusicTesting` `CaveTesting` `SwarmTesting`) — the first "huge pile" test Ground,
       spelt out per Book until a hand-kept Ground is readable by Story's loader (then one `Stands:Musu`-ish line).
   **AtheoryArrive — TALKED + slice 1 BUILT 2026-11-04: now its own doc, `AtheoryArrive_todo.md` §0 (read that, not this brief).**  The outcome is a new
    `AtheoryArrive_todo.md`: startup top-down in Atheory terms — arrival as an Identity standing on a Ground, told as rows (%Who,
     %Page, the Spine, the Mains up), the splash as the Ground's Face reading them, the Supervisor saying arriving|stuck|finished off
      them.  It absorbs `Arrival_todo.md`'s arrival authority (2026-08-31, old-generation parts) and the Supervisor laws; Arrival_todo
       goes to history/ once absorbed.  The old Story retires only after `/` is ported onto this (AtheoryStory_todo "The arc").
    A TALK, not a build: the
    owner wants the paranoias aired about tracking a program's overall state "from the outside or the top", for guiding what the
     splash page says while a person waits.  Read first: `Supervisor_todo.md` §0 (the two false sentences), §2 (slow vs stuck), §4
      (two tiers — in-tab outside the belief loop; the daemon "above", NOT BUILT), §8 (who decides depends on who watches);
       `Ghost/O/Supervisor.g` header (the laws); BigSoundland's boot badges (`spine_pending` &c., the splash it already has).
    The laws it already keeps, to carry over or break on purpose: it never names what it watches (watches ARRIVE from their owners —
     the roster is the coverage); it lives on the top House so it can say "the run died"; it works with no glass; a probe may not
      mutate; milestone (latches) vs standing (never latches); elapsed time can't tell slow from stuck — only monotonic progress can;
       a give-up must never contradict the evidence beside it; "posted" is not "entered" (one surface short keeps a fixed diagnosis
        unfixed for the person looking).
    Atheory angles to bring: decide from rows, not signals (a watch is a row that progress ARRIVALS touch, not a timer that polls);
     As report up (Story's `report_up`, `%StoryAt`) — is the roster just what As standing in As already say?; nearness (a watch is
      read by the nearest Supervisor out, so a Desk could have its own); is it a Seem over the runs; where it stands on a Ground page
       (A:Supervisor as a Main? the Ground's `Face:` is the splash?); the "top" is itself an A that can die — who watches it (tier 2).
    Not forgotten while doing it: StoryFu is the Story that stays (Ground/Story, aside in each Desk); Story.svelte and Auto.svelte
     go, and most of `/O/` is ported or rebuilt in time — so nothing new should land in them except as a bridge, said so (last night's
      `Story_error` home walk in Story.svelte is one such bridge: until a Book's `this` reaches StoryFu through its A).
   **Diffmatication + Interesting marked `unusual:rethink`** in Credence (owner: random projects that proved we need more Atheory first).
   **Low need, left here (owner 2026-11-03):** the recipes — each makes its own `A:<Book>/w:<Book>` (one name said twice) and
    defines the `<Book>(A, w)` method the w runs — could be reimagined: how a Book's actor comes to stand, and where its think lives.
   **Next (3b):** stand the Creduler Lies, keep-awake, Supervisor and the storyFinished → `Cred_spool`/verdict from A:Runner instead of
    Auto on a `?G` page (the Lies stand is floor work — it precedes Core); Credulate records the Desk's `%TheACode` Ground diges
     beside its per-ghost rows (churns every Credulate file — owner's call); Book tocs gain `Stands:` (mechanical: recipe file → Ground).
  *Sweep on the /Desk tab, 2026-11-03 evening*: 139 Books — 125 ✓, 3 flake, 11 ✗, 0 hollow, 0 never-started (was `--desk` 127/137).  Baseline reds now
   green: HohoTiles, VytoBunch/Mitosis/Seek/Staple/Freeze.  Still red, known: SwarmGot, MusuMag/Reco/Buddy/Ogg/Reap (cid drift), MusuRaStream
    (`now=`), HohoWaftMap.  New: SwarmWire (its witness ran before the Piers' inbox reqs landed beat 4's frames — now witnessed in a post_do
     after the pass, 4/4 green); MusuRadio + MusuTune REFUSED — the tab's AudioContext lost its gesture to my reloads (environment).

 *Off to the side — one Identity in two tabs* (owner: "should be possible and sane somewhere around here").  Not sane today: the relay's
  `bind()` is additive and `deliverLocal` fans out, so two tabs on one prepub each get every frame, and both answer (the "two of you" hazard,
   memory doorkeeper-and-two-of-you).  The sane shape is the Crew one: the Identity is the soul, a tab is a **seat** — `%Seat:<n>` under the
    Identity, addressed `<prepub>/<n>`, the relay delivering `to:<prepub>` to the seat that claimed it (or the Crew's choice) and `to:<prepub>/<n>`
     to exactly one.  Needs a relay change, so its own slice after E; E only must not assume one tab per Identity (put the seat in `%Page`).
   *(2026-11-15: built narrowly as `<prepub>_N` session seats — `Identity_persist_todo.md` §0.1.)*

 *Identity drawn together — rulings 2026-11-16; the first two moves landed the same day (status at the end of this list).*  Identity is spread over Auto (`Clustation_*`, `identity_settle`),
  LiesLies (the flock key, its own socket and hello lock) and Swarm.g (10k lines, 278 methods, app-indifferent and Jamsend families
   interleaved).  Draw it up into two levels:
  - **The app-indifferent level** — `A:Identity`, which every Ground already stands: who (keys, `%Who`), the account kept (stash,
     mirror), **the page's ONE socket** and its seat (binds, `_N` tabs, cohort/heir/Web Lock, `family_gone`; the September design is
      `Social_demarcation_todo.md` §0.5, to be redone as rows on this A), my devices (Captain, `Grant:Crew`, charter, Link Device),
       **my people — the Door is this level** (invites, a Pier per friend, the membership door, presence), `%Remote` calls.  The owner:
        "Door-related stuff is indeed the lower level, it just has a default Invite `Grant:Music` defined by Jamsend."  **"Swarm" names
         the friends part** ("Swarm for friends or something").
  - **Jamsend on top** — sharing (`Grant:Music`, share up/greet/present), what-I've-got gossip and census, lending/borrowing seats,
     radio, heard, pools, suggestions: its own Ground and compartment, hearing the lower level's arrivals (friend arrived, left, grant
      changed) instead of reaching into Swarm's insides.  A runner tab stands Wire → Identity → Runner and never loads music code.
  - **Lies after the socket leaves** keeps ~10k of its 12k lines and becomes purely the CODE tenant: compile (Cortex, Codebit, Store,
     Funkcions), acquire+run+report (Pantheate, Rundown, become_book, the verdict wire), the runner roster and dispatch, minisnap,
      verbs.  What leaves it (~1.5k of LiesLies): channel standup, hello lock, keepalive/advertise, the role as a bind.
  - **More Lies-like tenants behind it**: anything that hears a kind of frame declares the kind and the trust it needs (flock key, or
     a friend's Grant) and gets the tape for free — tab reach (console/minisnap/dump, today gated by `socklog` on Lies), the docindex
      push, a runner's `%Job`, the Land page answering.  Open: is the flock key just another Grant kind on the same Door?
  - **Order (proposed)**: peel the Jamsend families off Swarm first (code moves, no network behaviour change, gated by Swarm + Musu
     Books; Electrode's cross-Ground call count is the measure of the tangle); the one-socket move second (§0.5's flag + relay-test +
      headless walks + `twin_eye.mjs`).
  - **Landed 2026-11-16.**  (1) **The first peel**: `Ghost/S/Jamsend.g` — the share session, suggestions, the ive_got boast and the
     music pillars of the stash, 1,490 lines moved verbatim out of Swarm.g (now 8.7k), method names kept (`Swarm_*` is history there,
      rename once named).  Its own Ground (`Ground/Jamsend`, stands on Swarm + Music + Cave; Swarm's tests stand on it — the tests drive
       the share); on the spine list and the /Radio page's Spine.  Still in Swarm: the frame dispatch (`Swarm_arm`), the restash calls, and
        GrantBorrowing (the seat/loan machinery is grant-generic; only `Swarm_slot_granted` names Music).  **Gated 2026-11-18** — the Swarm* + Musu*
         sweep on e747: 57 of 63 green, no red the split explains.  The 6 reds (MusuBuddy, MusuOgg, MusuReap, MusuMag, MusuRaStream,
          MusuReco) are fixture drift: every encoded Preview|Stream chunk `cid:` differs from the recording, STABLY run to run (the bytes
           changed, not nondeterminism; testsounds and encoder settings unchanged — suspect the runner's Chrome libopus, unproven), and
            MusuMag's step 2 also lacks the `Crew,soul` under each Account (its 002.snap is from 2026-09-04, before cert-crew minted one;
             MusuBuddy carries that shape).  Re-record owed, owner's go.  Next peel: hand Jamsend its own frame kinds.
         ⚠ **A page that loaded before the split runs without it** (seen live: an armed /Radio tab at 18 ghosts — `Swarm_ive_got is not a
          function` on every frame from its friend, emits stranding).  Two causes, both fixed 2026-11-16: vite ignored `wormhole/`, so the
           Ground copy bundled into `src/lib/A/ground.ts` stayed the boot-time one (vite.config now watches `wormhole/Ground/`); and a page
            read its wormhole's Ground FIRST — b8bc's wormhole is the GitHub mirror, a push behind the code (Auto `auto_ground` now stands on
             the shipped copy alone, 2026-11-17 — a Ground ships with the code or the page stands on nothing).
     (2) **One socket, stages 1–2, dark**: `Carrier_join` in Tribunal.g, armed per tab by `one_socket` — `Social_demarcation_todo.md`
      §0.5 "Built 2026-11-16" has what it does, what the build taught, the headless evidence, and the owner's steps to arm it.  It is a
       carrier on the top House, not yet rows on `A:Identity` — the rows come when the latch triple moves (the next step there).
     (3) **The app tree from the origin, BUILT, NOT WIRED (2026-11-17)**: the root of (1)'s ⚠ — a folderless page reads its Books and
      Grounds from github `main`, a push behind the code.  `src/lib/server/wormhole_serve.ts` serves `wormhole/`+`Ghost/` read-only
       (`/__wormhole/tree` listing with a per-file stamp and the server's `build`; `/__wormhole/raw/<path>`; fenced to what github shows),
        `src/lib/O/OriginNav.svelte.ts` reads it (LazyGithubNav's surface; stamp-validated memory cache, never stale-forever; notices the
         build moving = version skew), `scripts/OriginNav.spec.ts` gates both.  Wiring is `origin-nav-wiring.patch` (vite.config +
          Housing's app-tree mount, github kept as the fallback) — held back because both edits reload every live tab.  Owed after it:
           the no-share cloud mount (Housing ~2783, the eager github seed) onto it too; LazyGithubNav's seed never re-checks a blob once
            fetched (stale across pushes); production = one node server (adapter-node handler + `attachRelay` + `serve_wormhole`),
             and the ghost `.go` imports (`import(/* @vite-ignore */ …)` in LiesLies/LiesFunk) bundled through an `import.meta.glob` table.
      **WIRED 2026-11-18** (patch applied; `/__wormhole/tree` live, fence verified against the running server).  The restart it
       cost took ~4 min and the dev server then died of a full heap (`Reached heap limit`, ~1GB, after ~6.5 days up — vite restarts
        in-process, so every config save may strand a server's worth of heap; unmeasured: watch `docker stats jamsend-dev`).
     (4) **NEXT: code named by its content, and the push** — §0.00 below.

A→B→C is the "decide from rows" migration (disk replies, Story steps, clicks, then the ambient tick — that last step is where
 Housing's wake paths get deleted).  D and E ride on it; F is the same move in Hovercraft; G is the app the fabric is for: explore a pile, then merge a giant download folder into the collection with guided, mechanical moves.

**Loose ends, small, any time** (none blocks a frontier; re-checked against the code 2026-11-29): `mode:new` picked before the toc read lands;
 Stands inferred from the Credence row (still unbuilt — a new Book's toc is still born without `Stands:`); `%Clock` in place of `w.sc.now`
  (RaTesting still pins `w.sc.now` — the MusuRaChase/RaStream `now=` reds); HohoNets' verdict; TimeSpool and Credulation churn.
   *Gone since:* the `stop()` diag (removed 2026-11-03), the drain dog (retired 2026-11-04 — Atheory_design §2), and the 8 Desk-runner
    reds (the 2026-11-03 evening sweep left only the known drift).

## 0.00 The next piece — code named by its content, then the push (2026-11-18, owner's office hour)

*Agreed with the owner: the gen push is next.  This is the plan, the reasoning, and — just as load-bearing — what it is NOT
 spreading into.  Read before building.*

> **STATE, end of 2026-11-19 — read this block first; the bullets below are the trail.**
> - **Built and live:** code named by content (`gen_store.ts`, `src/lib/gen-dige/`), the `control:gen` push, and — as of today — the
>    runner's swap run BY ATHEORY: `A:Codes %TheAAttend:run / A:Code / w:Code` is a compartment.  An arrival (`Code_heard`) is taped
>     (`%TheAHeard`, its `take:` = the move that will eat it) and POKES `%TheASynapse:moved`; the House's run loop moves it; the move
>      (`Code_woken`, sync, own rows only) writes `%Take:<gen>,dige` for each held build due (`Code_due`: newest Heard ≠ `%Built`, none
>       while `%TheAPin` stands, none for `gone`); the EFFECT stays at the edge — `Creduler_reswap` imports what the Takes say, moves
>        `%Built`, drops the Take.  Book **AtheCodePin** proves it (5 steps, 4 oaths, ×3 green); live on e747 a spine compile went
>         heard → move → swapped in 12ms.  This is the first outside arrival Atheory RUNS on real code — the shape later arrivals follow.
> - **The hacker page** (`/Desk?G=Land`) needs no folder (code from the origin), hears pushes on a read-only wire, badges a pane whose
>    build moved, and `:ask`s a runner (gated by cluster trust).  Every Desk page is someone (`Otro`: its Role's identity).  OriginNav
>     now polls only as a fallback once a push is heard (6 tree asks before the first push, 0 in the 75s after).
> - **⚠ Knowledge that bites:** a runner can MISS a LiesLies HMR entirely (e747 ran pre-edit code for hours, no `hot updated`) —
>    after editing LiesLies, `runner_ask reload --runner=…` before trusting a live check.  Editing a module vite.config IMPORTS may
>     not restart the dev server — only `vite.config.ts` itself does (check `/__wormhole/tree`'s `build`).  The first swap after a
>      runner reload can come from vite's HMR wake (served map, `?swap=`) before any push is heard — fine, not a fault.
> - **Parked by the owner ("don't get lost in simulation; easy later"):** the wire pair — `:ask`'s answer as an outside Heard on the
>    page — and a Book that INJECTS an arrival into a real page.  The wallet (`Wallet_todo.md`) — "we might need it".  The
>     one-socket appliance + identity sprawl (ibid. §0).
> - **Next, when picked up:** (a) the Ground-included sweep has only been proven on the spine live — prove a shelf build swaps
>    (`👻 reswap … — Ground-included`); (b) push `wormhole/` changes too (new Books/Grounds), so OriginNav's fallback can go;
>     (c) owed housekeeping — timing reds (MusuMag, MusuBuddy, MusuRaStream), Hackarium's stale fixture, the production server.

**The three jobs, renamed while talking: wire → projection → cell.**  The wire is delivery (who, how, acked or not).
 Projection is what the rows MEAN when they land — a faithful copy of state from somewhere else, its staleness, its merge.
  A cell (Cello_todo.md: Door, Radio, Heist, Haul, Pier — panes Cellui fits) is where a projection is SEEN.
   "Rows arriving in a cell" is projection's last step.  (Candidate naming; Atheory_todo §0.0 still says "projecting reality".)

**Why the push needs content names first.**  Today one `.g` compiles to one `.go` per FLAVOUR, each flavour a parallel tree:
 `src/lib/gen/` (plain), `src/lib/gen-electrode/` (the Hacky measuring twins, `Flavour:electrode`), `src/lib/pinned_stable/`
  (the editor's frozen spine).  A flavour — or anyone's personal hack — costs a whole directory; it doesn't scale.  And a tab
   re-imports a changed `.go` by cache-busting its URL (`?swap=<etag>`, LiesLies `Creduler_reswap`), found by polling
    `/__gen/dige` every 2s — the noise the owner hates.

**The plan, in order.**
1. **Code named by its content.**  A compiled ghost is `(source, flavour) → dige`, stored once BY dige.  A Ground resolves to
    a small MANIFEST of those diges; a build is a manifest.  A tab imports by dige — a new dige is a new name, so no cache-busting
     and nothing can be stale.  This is where `%TheACode` is heading anyway (an A holds its code, by dige).
2. **The push.**  "Code moved" = "Ground X's manifest changed: Atlas.g is now dige Y", pushed over the relay to the tabs standing
    on X (the relay already pushes `control:docindex` to code rooms — digePlugin in vite.config).  It lands as an OUTSIDE
     arrival — a taped `%TheAHeard` — and the tab re-imports because a row says so.  The 2s poll goes (a long fallback at most).
3. **BUILT 2026-11-19 — what a tab runs, and when it may change, as rows** (LiesLies `Code_w/Code_pin/Code_unpin/Code_built/
    Code_due`; Book **AtheCodePin**, 5 steps, 4 oaths, green ×3).  `A:Code / w:Code` holds the tape (`%TheAHeard`), `%Built:<gen>,dige`
     per build the tab RUNS (spine AND Ground-included — the shelf is swept now too, re-mounted as `Lies_ghost_include` mounts), and
      `%TheAPin:<run>,book` while a Story run is in flight.  `Code_due` = held builds whose newest Heard dige ≠ `%Built`, nothing while
       a pin stands, nothing for a build `gone`.  `Creduler_reswap` takes exactly that (plus, for a missed push, the served map's
        word) and moves `%Built` — its old w.c maps (`reswap_diges`, `gen_pushed`) are gone.  Live on e747: `%Built` for 10 builds;
         a spine compile heard → swapped by content 29ms later → `%Built` moved.  The Book stands its OWN A:Code with made-up
          builds on its Run House, so the rule is proven without importing anything.  Found on the way: the one-sweep latch could
           never clear if a sweep hung (an import in flight across a dev-server restart) — it is a timestamp now, let go after 30s;
            and a runner can miss LiesLies HMR entirely (e747 ran pre-edit code for hours, no `hot updated` line) — `reload` it.
   The original wording, kept for the Story half still owed (a Book INJECTING a fake arrival into a real page and watching it react):
    **Story gets it free.**  A Book's run pins one manifest — "a run never mixes two versions" becomes structural, not a
    `running` guard.  A Book can INJECT "gen moved" as a fake outside arrival (like a key press) and watch the page react; it
     needs no remote tape.
- **Two arrivals, not one (owner, 2026-11-18: "is it supposed to be importing or editing that code?").**  About one ghost:
   **source moved** (the `.g` — a DOC; the page reads|edits it; `control:docindex` already pushes this) and **code moved** (the `.go`
    — the page RUNS it, standing on it).  A save → compile → land chain links them.  The push names which, with the dige; the page
     reacts by its RELATION to that ghost: holds a Doc of it (re-read; a source move that isn't my own save's echo is a CONFLICT —
      shown, never overwriting the buffer), stands on it (re-import at a seam), or both — then code-moved after my own save is the
       CONFIRMATION the edit landed and runs: the hacker page's save→running loop.  Open: how each relation reacts in the room.
- **Measured before designing:** how many tabs import how many `.go`; whether vite serves a dige-named file as cheaply.  And the
   flavour trees' consumers (Electrode, the editor's pinned spine — see [[editor-rides-the-frozen-spine]]) must keep working.
- **MEASURED + BUILT 2026-11-18 (steps 1+2, server half live-tested, wiring a held patch).**  Vite caches a module by its whole
   URL: a repeated `?swap=` ≈10ms, a new one = a fresh svelte compile (265–550ms).  But a query is NOT a content name — when the
    file moves, vite invalidates every module of it, so `?swap=<old>` serves the NEW bytes.  Hence real files: `src/lib/gen-dige/
     <Name>.<dige>.go`, never rewritten (every `.go` imports only `$lib/…`, so a copy runs anywhere).  `src/lib/server/gen_store.ts`
      (+ `scripts/GenStore.spec.ts`, in checks): the dige IS `/__gen/dige`'s, so a tab's map indexes the store; the flavour trees
       stay and the store mirrors them (105 builds, 11MB, cold sync 136ms, warm 2ms); `moved` = code moved; gc drops builds
        outside the manifest after 24h.  **The wiring** (one patch, restarts the dev server): digePlugin syncs on boot and on any
         `.go` change, broadcasting `control:'gen' {moved:[{gen,dige}]}` to runner+editor+hacker+player; LiesLies `Lies_gen_heard`
          keeps the pushed map on the top House, wakes the sweep, and drops the 2s poll to a 60s fallback; `Creduler_reswap`
           imports a PUSHED dige by name (only pushed — a failed module import stays failed for the page's life), else `?swap=`.
   **WIRED + LIVE-VERIFIED 2026-11-18** on e747 (a probe comment on ErrchannelTesting.g, compiled, then reverted): `🧬 code moved`
    heard 253–321ms after the `.go` write, one swap `(by content)`, no reload; Book ErrChannel green after.  Found + fixed on the way:
     the push AND vite's HMR wake each started a sweep, so one ghost swapped twice — `Creduler_reswap` now runs one sweep at a
      time (a mid-sweep wake asks for one more), and the HMR wake stands down once a push has been heard.
- **WHO SWAPS (owner, 2026-11-18: "the hacker page must run a stable version of the code").**  Swapping is per tab, by role:
   a RUNNER swaps at a seam (it exists to run the current code); the HACKER PAGE stays on its build — its tools must not move
    under it — and SHOWS what moved; to see edited code run it asks a runner, never itself.  So "sweep every stood ghost" is a
     runner-only change, not a page one.
- **The push as rows — BUILT 2026-11-18** (LiesLies `Code_heard`, live on e747): `A:Code / w:Code / %TheAIO:moved,keep:32`, one
   `%TheAHeard:<n>,take,gen,dige|gone` per build per push — Theory.g TheA_io's tape shape, with no synapse (nothing eats it yet;
    Stuffica's screen tape is the precedent).  It lands on the House it is called on: live, the top House (never snapped — Books
     snap their Run House); a Book calls it on its own House to FAKE an arrival.  Lag rides `.c`.  ⚠ The hacker page (LandPage)
      stands no relay channel, so today only a runner hears; giving it a read-only ear is the next piece.
- **The hacker page hears — BUILT 2026-11-18** (owner: "I see no reason why it has to be scared of the relay").  Two hacker pages,
   both `role:hacker`: `/BigWordland` (the Hackarium — the land inside a Book's Run House, with docks; it always had a channel) and
    `/Desk?G=Land` (LandPage — the land with no Book, not yet everything BigWordland is; it had none).  LandPage now stands ONLY
     the wire: `LandPage.g Land_wire` → `A:Wire / w:Wire,hacker` on the top House, transport + channel + keepalive, the read-only
      player door.  NOT an `A:Lies` — tried first: it mounts the whole Lies dock (a LIES panel, a stuck GhostList download).
       `Lies_has_docks` says no for `w:Wire`, so it never asks for the editor seat.  Headless-verified: `🧬 code moved` heard 255ms
        after the write, clean page.  Found on the way: a cold browser re-saved Atlas's 4MB supermap on EVERY settled pass (22× in
         70s) — `super_saved` now ends that.  Not yet: runner_ask reach (`--player=`) — the headless page sent no hello (no `?I=`),
          so check it on a real tab.
   **The page SHOWS it (2026-11-18):** `%Census:Code,heard,last` (LandPage `Land_tell`) → the groundline's "code moved N last
    X.go@dige" (headless-verified); and a pane whose doc built a heard `.go` (gen[-flavour]/X/Y.go ↔ Ghost/X/Y.g) wears
     "⚙ code moved" (LandPane + LandMember `moved` prop; the title says the page stays on its own build).  The badge is NOT yet
      seen live: a folderless page opens no panes ("no repo on this tab — Atlas has no nav").
- **A folderless hacker page reads the code from the ORIGIN — BUILT 2026-11-18** (owner: "all that and more").  `wormhole_serve`
   roots `src/` + `scripts/` too (2930 files, 81ms; the `gen-dige` store skipped); OriginNav listings carry each file's `modified` +
    `size` off its stamp (what Atlas keys its cache on — the same floored mtime `/__atlas/dige` serves); `Atlas_nav` falls back to
     `Atlas_origin_nav` (mounted once, read-only; writes throw).  Headless, no folder: census 718/718, a pane opened on
      `Ghost/A/AtheFishTesting.g`, and after a push it wore "⚙ code moved".  ⚠ Editing `wormhole_serve.ts` did NOT restart vite
       (only `vite.config.ts` itself does) — `touch vite.config.ts`, and check `/__wormhole/tree`'s `build` moved.
- **The page asks a runner — BUILT 2026-11-18**: LandPage verb `:ask ping|state|steps|run|snap|minisnap|console|rungos [arg]
   [--to=<pub>]` sends runner_ask's own frame over the page's wire and awaits the corr-matched `runner_ack` (no accept|reload|
    declare|poke).  Headless it was REFUSED by the relay's ask gate ("needs a hello signed by a cluster flock key") — right for a
     page with no identity or flock key; PASS PATH VERIFIED 2026-11-18 on the owner's Land tab (`&I=new` → 5c738deb): `runner_ask ask --player=5c738deb…` ran the verb there, the tab's wire passed the relay's ask gate (flock proven) and brought back e747's ping.  (A registered verb IS a runner_ask op — LiesFunk dispatches `Verb_find(op)` first.)  Oddity: `w:Wire` grows a `req:Store,eternal` — something treats it as a Lies world; harmless so far, unexplained.  Then the
      loop closes: save → code moved (badge) → `:ask run <Book>` on a runner → read its answer.
   Every Desk page is now someone (Wallet_todo §2, `Otro.svelte`): a Land page with no `?I=` is the `hacker` identity, as BigWordland.
   Owed, small: a folderless page's OriginNav still POLLS `/__wormhole/tree` (a 304 every ~9s while Atlas reads) — let the
    docindex/gen pushes mark it stale and stretch REFRESH_MS, the same push-not-poll as `/__gen/dige`.
   Hackarium is red on a fixture from 2026-09-08 (~1500 lines of drift: GroundUsed/TheACode rows, `examining loopy:1`) — none of
    it this work; not accepted (not obvious), wants a look.
   Still owed: Ground-loaded ghosts are not swept on a runner (spine only); Story pinning a manifest (step 3).

**Rulings from the talk (owner, 2026-11-18).**
- **An emit is a fact once sent.**  Data that changes is a NEW emit, never a rewrite; nothing rewinds or replays with different
   data.  Encode-once (Peeroleum's `body_hash`, `dige`) is caching — a speed-up, not meaning — and stays out of the core.
    Owner: "be a little wary of loading too much into a tiny space."
- **Names: roles in the code, addresses only on the tape.**  Code says `friend`; Identity resolves it at send time; the tape
   records who it actually reached (replay, audit).  Nothing is hardcoded.
- **Question 3 (same A both ends?) dissolved**: mirrors are naturally same-shape; pulses may go any A → any A it holds a grant to.

**NOT spreading into (each is real, each is parked — say so if one starts leaking in):**
- **Mirrors as a general thing.**  Not well understood.  Repli is the one network mirror (Seem's observed pairing at its core);
   a Story snap is a mirror; a cell drawing particles is a mirror.  The way in is a page with the three side by side — what is
    copied, what decides "the same thing", what happens when a row goes — and it is an owner session, not a build.
- **Pulse vs projection over the wire.**  Owner's point: going outside means ENCODING, which is a Seem-like act wanting to avoid
   re-encoding.  So a remote thing may arrive as a pulse (an event, a taped Heard) or as a projection (a Seem mirror that
    updates) — probably both.  The gen push is a pulse and needs no Seem; don't design projections from it.
- **Names across the wire.**  `_A_near` (Atheory_design §1.15) resolves a name inside one House — built, proven (AthePondNear).
   "friend" resolves by Swarm's Crew/Peering/grants.  That these are ONE act ("a name resolved by nearness; on the wire, near =
    by grant|crew") is a claim to test, not known.
- **Remote waits and vanishing peers.**  A cross-wire ask needs a lease; who sets its length, and what a LATE answer looks like
   after the lease lapsed, is uninvented.
- **Trust on the synapse.**  Is `grant:Music` enough, or does the flock key become a grant kind?
- **Remote tapes.**  A Heard's `from:` points into a tape you may not be able to read.  Whether tapes ever travel is open; Story
   does not need it (it injects locally).
- **Version skew between As.**  OriginNav now carries a server `build`; a pulse may need its sender's code version (build N
   hearing N+1).  Content-named code makes "version" = "manifest", which is the hook — don't build the check yet.
- **What a "place" is** — a tab, an A, an identity, a Crew?  Fuzzy today (one person, many tabs, one Crew).
- **Merge on the wire** (Repli's successor, fractures) — the vaguest of all.
- **The first wire pair** (`suggest`/`suggest_got` in Jamsend.g, or `runner_ask`+ack by `corr`) — after the push, which is the
   smallest real case of "a remote thing arrives as an outside Heard".

**Also owed, not Atheory:** three timing reds want holds, not accepts — MusuMag step 7 (finished `req:unemit` count at the snap),
 MusuBuddy step 7 (`parked_want` count), MusuRaStream step 2 (a `%see` not yet landed).  The finished `req:unemit` rows are
  Peeroleum's inbox keeping its dead transient reqs (CLAUDE.md "an owner drops its finished transient reqs") — spine surgery, so
   the Book-side hold (Coding_guide "Wake ≠ Hold") is the near fix.  And the dev server died of a full heap 2026-11-18 after ~6.5
    days of in-process vite restarts — unmeasured; `docker stats jamsend-dev` will say if it climbs.

## 0. What to get on with next

**NOW (2026-11-29) — read WHERE WE ARE at the top first; this is its "next" column, ordered.**  Everything below this block, down to §0.1,
 is the trail of 2026-11-02/03 (kept for its lessons; much of it is done — the table says what stands).
1. **Sunpit → J — BUILT and played with all of 2026-11-29; its own doc now: `J_todo.md` (⚠ §0: the nine Jaya Books await recording).**  The trail is §3.8b–h here.  Where it got to:
    passes · Sunpits · watch · reads · makes (lags, undeclared) · sends/when · J · doors/ears · voices · ears for a kind (`from:J:<what>`) · inboxes
     (`as:`) · kinds hosted as copies, and BRED (a kind's code upgraded) · lives that end themselves and are reaped · the runner proven to BE the
      hand Sunpit (culture included) · `Ghost/Play/Meadow.g` — a whole ecology on the Land page (tour cards with doors and Sunpit gauges,
       `:poke`, `:tune`, `:rewind`, `:look`), surviving reloads, rewinding EXACTLY because everything from outside (sun, hand) is taped.
     Books: JayaDoors · JHear · JMakes · PostJ · JTank · JHost · JBreed · JLife · JTape · MeadowStaple (all green ×2–3).
     **What it means for the real program — §3.8h**: every real compartment is a Sun (senses, no conversation); the /Radio arrival's eight
      hand-read sources are where ears and voices would pay first.
     **The first real app onto the runner is Pile** (checked 2026-11-29): its `Pile_turn` is a hand Sunpit, but `Pile_pass_Want` AWAITS a filesystem
      walk — the runner is sync (a move is one batch).  The Atheory shape is the edge: the pass writes `%Walking:<side>`, the page's edge walks
       and lands what it found as rows, and the next turn's passes read them.  A real refactor of an app the owner hasn't opened yet — wants
        the owner's look at `/Desk?G=Pile` first (Pile_todo §0).
     **Next, if wanted:** the toy tank moved onto the runner (re-records ~20 AthePond Books — obvious drift); IOing as one word (item 2) so the
      tour's "asked by" is whole; ✓ Theory's delivery keys kept out of payloads by construction (`TheA_send(w, axon, sc, to)`);
       ✓ a creation's knobs on its tour card (2026-11-29: 🎛 regrow − 4 + on the Snail card, shown only where the creation offers a `tune` verb; a
        press is `:tune` — news, taped — seen headless 4 → 2 on every snail).  Found on the way: the Land hole dropped a verb's SECOND word for any
         verb whose args aren't a choice list (`:tune regrow 2` lost the 2; `:poke Snail_2 graze` only worked because a snail has one door) —
          `Land_verb` now passes every positional word as `args`.
2. **IOing as one word** (IOexpr_todo §0, ruled 2026-11-02: `%ioing,input|output,mainkey,via`).  Now it has a reader that needs it: the Land
    observer's "asked by" misses every plain `.o({X` read (HackTe_todo §0 0b).  Costs an Atlas mapper bump and the six Hoho Books that snap
     Map rows re-recorded (obvious drift, pre-authorised).
3. **F's rest** (F below): the post office in a home of its own (build step 3); the sent-letter darts (needs Housing to keep a short trail of
    recent sends — a Housing edit reloads every tab); the `Sounditron_await` swap (parked by the owner).
4. **C is parked by measurement** — 0 steps ended on a timeout in 53 Musu+Hoho Books (C, "MEASURED 2026-11-29").
5. **D/E's rest**: Auto retires once `/` stands on a Ground; the test Grounds for the .svelte-ridden Books (§0.0 "Test Grounds still to make").
6. **G — the pile**: the owner's look at `/Desk?G=Pile` first (Pile_todo §0).

---

*The trail, 2026-11-02/03:*

**Built 2026-11-02** (THE MAP item 4, the scheduler for real, §3.5): Theory's scheduler addresses As, not names (`AthePondTwoClocks`);
 the run loop in `beliefs()` — an A marked `%TheAAttend:run` has its As moved by pulse (`AthePondAttend`); one R3 resolver
  (`Housing._A_near` with opts; `TheA_nearest` calls it); `TheA_near` renamed `TheA_seek_out`; an A or H is its object — `resolve()`'s
   veto (`AthePondIdentity`).  Ledger rows in `Atheory_design.md` §2.

**Evening 2026-11-02 — read this first.**
- **Aip BUILT** (§3.10): `Housing.Aip_claim` → `n.c.Aip` (Dip path, never reused, never snapped); `attend` and Theory `TheA_tree`
   claim; `TheA_by`/`TheA_aip`/`TheA_say`; `TheA_at`/`TheA_io`/`TheA_tape`/`TheA_refs` take an A, an Aip or a name.  Book
    `AthePondAip` accepted, green ×3; AthePond* + AtheStoryInStory/Walk swept green.  Left: `e%Aw` → Aip (Housing's elvis path).
- **One attention mark BUILT, recorded, swept green** (§3.2): Housing `attends(n)` — `%TheAAttend:think` (= `%TheABelieves`, still
   read) all four legs; `%TheAAttend:run` = findable + watched.  Book `AthePondAttendMark` accepted (3 oaths).
- **Storica's strip pocket — BUILT, recorded (night, 2026-11-02).**  Ground.g `Desk_pick` stands `A:Desk/A:Hand(%TheAAttend:run)/A:Strip/w:Desk_Strip`
   and pokes it; `Desk_Strip_woken` keeps `%Picked:n` and elvises `story_sel` to the inner Story.  Storica's `pick` calls it again.
    Book `AtheStoryPick` accepted (2 oaths), green ×3; inner-Story + AthePond Books swept green after.  Three bugs it took:
   - `TheA_poke` woke by `feebly_ponder`, which only fires on a Story Run House mid-step — a Desk sub-House never woke, the
      pulses sat.  Now a House with no Story clock (`c.runtime` never set) is woken by `main(true)`.
   - `e_story_sel` minted `This/Step:n` (`i_step`) for a step never run — the panel read it as run: "snap not yet loaded", not ok
      (owner's live glitch).  Now found only (`step_c(...,soft)`), in StoryFu.g and Story.svelte.
   - a nested `story_sel` never woke its holder (`Story_at` does) — a ttlilt HOLDS, it never wakes, so the outer step slept its
      90s ttlilt and was snapped on the timeout, `ok:1`, its gate and witness never run.  Now it wakes `TheA_base.up`.
   Also: the leash poll (`schedule()` every 200ms while held) no longer logs `⏭ schedule`.
- **A step that outlives its ttlilt — SURFACED, not yet red.**  It came out `ok:1`, a timeout recorded as the truth.  Now Story
   stamps `Step%timeout` (Story.svelte + StoryFu.g), `runner_ask steps` shows it, `runner_sweep` prints `⏱ timeout step N`.  Athe*
    sweep (42): ONE timeout, and it was a bug — AthePondIdentity held step 1 for twins stood at step 2, 90s every run, its
     fixture recording the held gate; fixed + re-recorded.  Before it caveats: sweep the music/Hoho families (expecting() waits)
      and count.  Also re-recorded AthePondAip (its fixtures were taken under the `--swap` misdiagnosis: TheACode without dige).
- **Hollow runs were a missing `Stands:CoreTesting`**, not stale code: a new Book's toc is born without it, so no runner loads
   AtheTesting.g for it (my `--swap` advice was a misdiagnosis; the swap only loaded it by hand).  Added to the 8 Books since
    AthePondNear.  Want: StoryFu inferring a missing Stands from the Credence
     row's ghost, so a new Book can't forget it.
- **A hollow first run saves itself (bug, 2026-11-02 night).**  AtheStoryPick dispatched with no toc and no Stands ran one empty
   step (its method never loaded) and wrote a 1-step toc + 001.snap — a blank Book, silently.  A new-mode run whose Book method
    is absent should refuse to save (and say so), not record nothing as the truth.  Its dir is now a bare toc with `Stands:CoreTesting`.
- **Wanted: a format to work in together (owner, 2026-11-02 night).**  What we say to each other — spec links, particle notation, .g
   excerpts, snaps — is printed into a terminal or buried in Waft tocs, so nothing links and nothing renders.  Wanted: a place where a
    reply can link a doc and a line (`spec/X.md §3`, `Ground.g Desk_pick`) and show the notation laid out (a particle tree as a tree,
     a snap with its diff) — a working surface, not a Waft database.  Candidates to weigh: Wordland's doc reading (spec/Wordland_todo.md)
      grown to render this notation; a published page per session; markdown with a renderer for `%particle` and snap blocks.  Unruled.
- **Inner Books are shared.**  AthePondRounds is the inner Book of AtheStoryInStory, Walk, Sabotage and Pick (AthePondFocus of Show):
   one fixture, four outer Books — a change to it reds all four.  Nested Stories no longer write TimeSpool into it (StoryFu
    `collect_time_sample` returns when `TheA_base`).  Story_future §19: the Credence `desc:` as the runner's headline would show this.
- **ReactiveWaft kept**: the only guard on the gated-vs-ungated read that once tore down KeepFace for weeks (subagent stopped
   short of deleting).  Re-record its fixtures, don't delete — owner to confirm.

**The night of 2026-11-02/03 — where it got to (read this first):**
- **The begun-wedge is a LOST DRAIN, not the disk.**  ~8% of Book starts (12 of 149 in the non-Athe sweep, at random) sat at
   `phase:begun` forever: the toc read settles in ~20ms, `ponder_now` pushes a think onto Mundo — *second* in the todo — the drain
    takes the item ahead of it, and Mundo's todo is never drained again (diag, HohoLocate: `ponder_now pushed … todo 2 waiting=true
     pending=true` → `drain took an item before it … todo now 1` → nothing).  Mundo is NOT stopped.  Suspect: the drain's own
      come-back timer and the gate timer that clears `answer_calls_waiting` fire at the same gate ms; when come-back loses, the
       next drain rests on the `todo_version` $effect re-bump, which Housing's own 2026-08-08 comment says can fail.  **Watchdog
        built** (Housing `ponder_now`): a ponder think still queued 2s on is logged with the drain counters (calls/gated/tries,
         drain_why, waiting/pending, mutex) and driven; `runner_ask world` prints "🐕 drain watchdog rescued N×".  Next: read a 🐕
          line, fix the re-arm at its root, keep the watchdog as the alarm.  (diag lines in `stop()`, `ponder_now`, Wormhole_park
           are TEMPORARY — take them out with the fix.)
- **The leash by news — built, re-gate owed.**  A held drive parks (`run.c.leash_resume`); `Desk_leash_carry` calls it when the
   leash moves; Storica's no-Desk hand sends `story_unleash`; a 5s fallback warns `⛓ leash moved with no news`.  The first cut
    elvised the inner w and broke every AtheStory* Book (`no House has A:[object Object]` — a w stood that same think has no
     route); fixed by calling the resume.  One mixed run after the fix (the owner was running Books on the same tab): Walk/Sabotage/
      Pick green, AtheStoryInStory red with its inner run snapping `open_at=2` — re-run it clean before believing.
- **Refuse a hollow recording — built (StoryFu only; Story.svelte left to drift, owner 2026-11-03).**  `Story_hollow`: no
   `Run_A_<Book>` and no handler for the Book's w ⇒ a new-mode run stops before step 1 with `∅ hollow`.
- **Another way to record from nothing:** a run that picks `mode:new` BEFORE its toc read lands (a slow read, or a diskless tab —
   the headless eye recorded AthePondAttend that way) records over a Book that has fixtures.  The mode must wait for the read.
- **The Desk runner, slice 1 — built, untested** (the pure Atheory runner, below).  `runner_ask run <Book> --desk` /
   `runner_sweep --desk`: `Lies_desk_book` stands Core if the tab lacks it, tears down H:Story, resets the tab's H:Desk and asks it
    for the Book (`%DeskRunner` on w:Desk → the Story's `w.c.report_up` → StoryFu `Story_finished` tells Auto, so verdict,
     Credence spool and run_result land as for any run).  `Lies_runner_story_w()` and `Cred_run_outcome` read the Desk's inner
      Story while `top.c.desk_running`.  First trial: the Athe Ponds, a few Hoho/Vyto/Swarm, then one normal run to see H:Story return.
- **The Desk runner, 2026-11-03 morning:** AthePond*, the AtheStory* re-gate (normal) and VytoStaple green; then after one fix
   **63 of 71** of Hoho*/Vyto*/AthePond* green with `--desk`.  The fix was the predicted class: Lang found the Story by
    `top.o({H:'Story'})` — none at the top under a Desk, so w:Lang grew its own `Styles` (HohoKeep/HohoFlush's only diff); Lang
     now walks up from its own House (page H:Story, a Desk's A:Desk/A:Story, or Mundo's own H:Story).  Left: HohoTiles, HohoWaftMap,
      VytoBunch, VytoMitosis, VytoSeek, VytoStaple (1–2 `see:` lines each), VytoFreeze (`⏱ timeout step 3`), and HohoKeep/VytoFoam
       NEVER STARTED at begun once each — the drain watchdog was ponder-only then; it is now **general** (`_drain_dog`, one timer per
        House armed by any push: the head waited 2s, no drain since, mutex free ⇒ say why + drive).  Not yet seen firing.
- **e747 twice failed to come back from an agent's `runner_ask reload`** ("refused (busy)" for an hour; a headless cold boot of the
   same code is fine both times; the owner's manual reload cured the first).  Until understood: after a reload, if 3 pings fail within
    3 min, stop and ask the owner — don't loop reloads.
- **The non-Athe census:** 0 `⏱ timeout` steps across ~149 Books — the timeout caveat costs nothing outside Athe.  Reds: MusuPier
   (order flake), MusuRaStream (wall-clock `now=` in sc), MusuReco (body_hash), MusuSmuggle/MusuMag (more steps than fixture),
    MusuRadio (needs AudioContext), SwarmGot (redeeming→sealed timing), PortPain (∅ — toc lacks `Stands:`); InvFerry/Seal/Walk
     "more steps than fixture" once, unverified.  Runner-killers this night: MundaneStaying, MusuRaChase (each wedged twice).
- **Diffmatication**'s committed toc said `c5c6…` while its own 001.snap hashes `539f…`; the toc now says `539f…`.
- **Sweep agents and tokens:** a Monitor that reports every poll wakes the agent AND the parent every few seconds — one batch cost
   ~25 double wakes.  Sweep prompts now say: emit only on batch-exit or a 60s wedge.

**The pure Atheory runner — the plan (owner 2026-11-03: "the next generation of this sit there and run every job that comes along
 thing … with the runner role on the editor").**  1. The Desk runner on today's spine (slice 1 above) — reds there are where StoryFu
  still assumes it is alone (its 22 `top_House()` reaches).  2. Jobs as arrivals: a relay `run` becomes a pulse on an A:Runner
   compartment, each job its own Desk, ending a job drops its Desk — no Auto teardown, no `stop()` cascade.  3. The editor's runner
    role through the same door.  4. Story.svelte retires when the fleet is green on Desk runners.

**Overnight queue (2026-11-02 night, owner leaving it running after a compact — no Book runs inline, a Sonnet agent per sweep):**
1. Sweep the music/Hoho/other non-Athe families for `⏱ timeout` (runner_sweep, unusual rows skipped) — the count decides whether a
    timeout caveats (§0 "a step that outlives its ttlilt").  Report per family; fix only Book-side holds that wait for nothing.
2. The leash by news (§0.1 item 1): `Desk_leash_carry` changing `%StoryLeash` wakes the inner drive; the leashed `schedule()` stops
    polling.  Gate: AtheStoryInStory/Walk/Sabotage/Pick green, and faster.
3. Refuse a hollow new-mode save (§0 "A hollow first run saves itself").
4. AtheStoryPick variant: let the inner run to step 2 before the clicks, so the selection lands on a ran step.
**Next, in order** (items 1–3 below are DONE as of 2026-11-02 night; next: the ttlilt-timeout-ok bug, the hollow-saves bug, Stands from Credence, `e%Aw` → Aip):
1. **Aip on `A.c.Aip`** (§3.10, ruled) — a Dip-path id claimed when an A stands, never snapped.  Then the by-name readers
    (`TheA_at`, `TheA_io`, `TheA_tape`, tendril addresses) look up by it — the tendril-printing Books re-record.
2. **One attention mark** (§3.2) — `%TheAAttend:think` (= today's `%TheABelieves`: thought, pumped, findable, watched) and
    `%TheAAttend:run` (findable + watched only).
3. **Storica's step strip, the first run-loop duty** (§6 DECISION A, ruled) — a click is one arrival through the door (Stuffica's
    "Out"), a pulse on the strip's compartment; the views commit after the run.

*Open for the owner:* §6 DECISION B (what a turf lease names).  *Side thread, any time:* IOexpr's `%ioing` rows (§3.3).
*Tooling:* `scripts/runner_sweep.mjs` runs Books one line each, skipping Credence's `unusual:` rows.  A new Book needs `Stands:<Ground>` in its toc (memory new-book-hollow-first-runs).

## 0.1 Where it's going — the night think (2026-11-02, owner: "read Atheory docs and give it a good long think")

**What tonight showed.**  Every bug in the strip pocket was a WAKE.  `TheA_poke` woke by `feebly_ponder`, which a Story clock gates
 (`c.runtime`) — a Story idea deciding whether an Atheory poke wakes a House.  A ttlilt held step 3 and woke nothing, so it slept 90s
  and was snapped on the timeout.  `story_sel` changed what the inner Story shows and told no one.  The leash is a 200ms poll.  And
   AthePondIdentity paid 90s every run on a hold with nothing to wait for — found only because a timeout is now stamped.  The legacy
    generation waits by TIME (ttlilt, poll, `setTimeout`: 14 in StoryFu alone, 13 gate holds in AtheTesting, 43 `feebly_ponder`s in
     Ghost/); Atheory waits by NEWS (a pulse on a synapse that declared it hears it).  Where the two meet, a wait that should have been
      a hearing becomes a timeout, and a timeout reads as a pass.

**So the arc, said once.**  From a House that thinks everything every tick and waits by clock, to a tree of compartments that move
 when news arrives — news entering at one door, written on a tape, with Story a reader of that tape.  Each level says which loop it
  attends (§3.2); each wait says what it is waiting FOR (a `%TheAWait` answered by a pulse), and its timeout is an alarm, not a verdict
   (design §3 "the Believer": "a `%ttlilt` that runs out should alarm, not only expire" — tonight is the proof).  The screen is pockets
    (§3.13): run-loop compartments the UI pokes and reads.  The Desk becomes the page and the old generation retires (THE MAP 1).

**Three things to hold onto.**
1. **The wait is the next duty, not another button.**  DECISION A put the strip on the run loop; the next run-loop duties are the
    WAITS the two generations share: the leash (a `%DeskLeash` change is a pulse into the inner Story, not a poll it notices), the
     gate holds (`AtheStoryInStory_hold` — a `%TheAWait` on the outer's compartment, answered when the inner says `Story_at`), and
      `Story_at` itself (already a wake; make it a pulse).  Each one converted deletes a timeout path, and its Book gets faster and
       more honest.  A Book's step that ENDS on news is causal; one that ends on time is now `Step%timeout` — the measure of progress.
2. **The harness must not believe absence.**  Tonight it took for truth: a hollow run (no `Stands`), an unaccepted new-mode run
    (it saved itself), a click-minted step (read as failed), a timeout (read as ok).  One motif (design §4.2 #5, "record what
     landed, not what was asked", has a twin): **nothing recorded from nothing.**  A recording should need positive evidence — a step
      that ended causally, the Book's method seen running, an oath per step that claims anything.  Credence's `desc:` as the
       headline (Story_future §19) is the human half of it.
3. **The poke's wake rule is a patch on a missing door.**  `TheA_poke` now asks `c.runtime === undefined` to decide how to wake — a
    House-level fact read off a Story field.  The door (§3.4: a per-House arrival queue, its own qualities) is where "wake this House
     for this arrival" belongs.
    *Checked 2026-11-02 (owner asked):* Story's between-steps freeze is **not** a shut door yet — it is half of one.  Between
     steps `Run.c.runtime = false` (StoryFu.g ~2688, Story.svelte ~2672) makes `feebly_ponder` (Housing.svelte.ts ~1177)
      return: the **knock is dropped**, not queued.  The **letter survives** — `TheA_poke` writes `%TheAPulse` onto the synapse
       before it knocks — and the next step's blanket `setTimeout(() => Run.i_elvisto(Run, 'think'), 1)` (StoryFu.g ~2520) is the
        hand that checks the mat: a whole-House think that finds it.  Meanwhile `main(true)` / `ponder_now` / `i_elvisto` walk
         straight past (Story_at, disk settles, Desk_pick).  So the door is: a queue of knocks held while shut, opened at step start
          in place of that blanket think, with the bypassers either going through it or named as exceptions.
    *First slice BUILT 2026-11-03* (Atheory_design §2 Housing row): Housing `knock()` / `door_open()` / `door_shut()`; a knock on a
     shut door is KEPT (`c.knocks`), counted in at the next `door_open` (Run trace `door`), delivered by the step's own think;
      `TheA_poke` knocks, its runtime rule gone.  Still owed: knocks as ROWS (with the arrival shape `{what, by, from, corr, at}`),
       `feebly_ponder` and the bypassers (`main(true)`, `ponder_now`, `i_elvisto`, `UItime`, Storica's In) entering through it, and
        the step's blanket think becoming the door's own.

**What that orders.**  (a) the waits onto the run loop, one by one, each with its Book faster and timeout-free; (b) "nothing from
 nothing" in the recorder (refuse hollow saves, refuse timeout greens — after the music/Hoho count); (c) the door, small: an arrival
  queue per House that `TheA_poke`, `UItime` and Storica's In movement all enter through.  THE MAP 1 (the Desk is the page) waits
   on all three: a StoryFu that waits by news is one worth making the page.

## 1. How real each part is

| how real | what | so |
|---|---|---|
| **Foundation** (keep; a ledger row per change) | As in As by mark (`%TheABelieves`); addressing R1–R3 (`_A_near` — the one resolver, `e.c.to_A`, `A.c.up` = holder); an A or H is its object (`resolve()` veto); code kept aside + `TheA_as`; `ghost_versions`, CodePush; Ground loading; the Atime ring | built to last |
| **Working proto** (real, thin — grows when a use asks) | StoryFu in a Desk: the leash (ready · step · red), Storica's hand, `Desk_reset`; the sabotage Book; Stuffica views | more debugger controls (run to N, rerun with a variant, break on an oath) whenever we actually need them — not before |
| **Toy, proven by hand** | the scheduler: `TheA_run`, move, batch, boundary, Turn, synapse, tape, hold (`%TheAWait`), tendrils | runs on ponds, Books and `/Pondland` — and, since 2026-11-02, inside `beliefs()` for any A marked `%TheAAttend:run` (no real duty marked yet: §0 item 3) |
| **Sketch** | the door, IO as compartments, `%J`, `@name`, spheres beyond Trace/Regard, turfs, the Believer, migrations riding code | words |
| **Tax** (paid while the old generation lives) | two Storys (every Story fix twice); everything.js; `%InnerRun`; a `Self_round` Entcase in every nested Book | ends when everything moves into the new tube-ways (§3.1) |

## 1b. The old machine, Atheorised — part by part

*Started 2026-11-04 (owner: "where we shall track which parts of the old machine are becoming Atheorised").*  One row per part of
 the old machine, what it becomes on the new fabric, and how far along it is.  Add a row when a part starts moving; move its status
  as it does; delete nothing (a part that's fully gone says so).  The land map (§0.0) is the picture; this is the list.

| old part | becomes | status | where |
|---|---|---|---|
| `/Otro?I=`, `?B=`, the nine knobs of a tab's kind | `/Desk?I=<who>&G=<Ground>`; a Ground's toc says how to run | slices 1–2 built and live | §0.0 E |
| Auto's who-am-I region | `A:Identity`'s think (`identity_settle`) saying `%Who` | built (slice 2) | §0.0 E |
| the GhostList spine + everything.js bundles | hand-kept `wormhole/Ground/<Name>/toc.snap` read by `ground.ts` | in progress: Story's loader still reads only baked Grounds; a Book's `Stands:` takes a lone `.g` (2026-11-04) | §0.0 E, `Pile_todo.md` §0.0 |
| Story.svelte | StoryFu on `A:Story` in a Desk | working proto; the twin tax until Story.svelte retires | §1, `AtheoryStory_todo.md` |
| Stuffing | Stuffica views | Show built; In and Out not | §3.12 |
| Hovercraft reqs, ttlilt, `feebly_ponder` | rows waiting: `TheA_run`, synapses, `%TheAWait` | toy, proven by hand | §0.0, §1 |
| Wormhole disk replies (a signal) | an arrival row | not started | §0.0 |
| **LiesStore** (w:Lies' IO: known digest, skip an unchanged write, reads on a `%Good` that wakes its subscribers) and **Heist's Berth** (a named toc.snap per Waft, parts appended) | **the storage reflex — an Atheory-era `%Good` portal**: `Ghost/A/Store.g`, `%TheAStore:<path>` on a stored Mag, one `%TheAStoring` Job per changed Mag after a run, a read handed back as an arrival.  Calls neither ancestor | **prototype built 2026-11-04** (`Ghost/A/Store.g`, proven by Book PileWalk on a memory nav: write, reload, same ids back, unchanged Mags not rewritten).  Still owed: a real nav (the app tree), the write as a run-tail Job, one-writer claim.  LiesStore and the Berth stay as they are until something moves onto it | `Atheory_design.md` §1.15, `Pile_todo.md` §3 |
| the House stash (one Dexie blob per House name, whole-blob last writer wins) | maybe the storage reflex, one file per stored thing | open | `Pile_todo.md` §3 "Beside the radio tab" |
| the `%Crate` tree / the Stoker's disk read | the disk becomes a Mag as it's read: Pile’s fs Mag, ids on the rows (no Seem kept beside them) that survive renames and moves | built: the tree with ids on the rows, sticky partitions, stored per Mag (Book PileWalk); the walk as streamed Jobs owed | `Pile_todo.md` §0.0 |
| Funkcion (Waft's little UIs) | not carried over; a control is a row on a Mag | ruled for `Ground/Pile` 2026-11-04 | `Pile_todo.md` §3 |

## 2. Words, pinned

- **compartment** — an addressable chunk of the belief-scape: an A's w today (`A:K_P/w:Athe_Tank`).  It has an address (R3 finds it
   by name, a ref reaches it by handle) and holds rows.  *Owner 2026-11-02:* w stays the compartment — "a nice round piece of work";
    an A is a more flexible container that divides space more incidentally, and may stand inside a w.
- **seam** — the edge between two compartments.  News crosses a seam only as a **pulse** (sent on an axon, landed at the boundary on
   a synapse that hears it).  A write that stays inside a compartment crosses no seam.
- **move** — one compartment's go: it eats its inbox, writes only its own rows, sends only into its outbox (`TheA_move`).
- **Turn** — the RECORD of one synapse's part in a move: what it ate (`%TheAAte`), the code it ran under, rows new and gone
   (`%TheANeu`, `%TheAGoner`), what it sent (`%TheASent`).  So **a write inside a move is not a Turn of its own — it is a Neu or Goner
    on the move's Turn.**
- **version** (of a compartment) — `(era, n)`: n counts its moves (the Turn number); era is its birth, or the code era, so a count
   compared across a reload or a `Desk_reset` reads as "everything changed", never "nothing did".  *Ruled 2026-11-02.*  (Not Stuff's
    `C.version`: that bumps on every C at every level and doesn't roll up.)
- **tendril** — the thread between two events: **back** is a pulse's `from:` (the address of the move that sent it, or `/Heard<n>`
   from outside); **forward** is the `%TheAAte` rows that name you (`TheA_led_to`).  Two particles on a Turn, opt-in per House
    (`%TheATendrils`), kept only while a `%TheAReader` follows them.  Built 2026-10-28 (Book `AthePondTendril`; the board on
     `/Pondland`).  Why: "event after event can be traced back or forward … consistent eventing" (owner).
- **elvis vs pulse** — an elvis is sender-addressed ("you, do this"); a pulse is receiver-declared (the synapse says whom it hears).
   Housing runs on elvises; Theory on pulses.  The door (§3.4) is where an elvis from outside becomes a Heard pulse.
- **loop** — a compartment with an axon: its beats are pulses, and to want its attention is to hear it.  `think` (Housing's walk),
   a clock, the door, a Story step, `TheA_run`'s rounds are all loops (§3.2).

**One shape at every zoom.**  Pass ⊂ move ⊂ batch ⊂ round ⊂ era; Sunpit ⊂ J ⊂ A\*\* ⊂ House ⊂ tab ⊂ flock.  The owner (2026-11-02):
 the spreading of words for one shape is the thing to watch.  The reduction: one kind seen at different magnifications, told apart
  by qualities (hosted more than once, attends which loop, declares its API), not species.

## 3. The threads

### 3.1 The tube-ways — everything moves into the new fabric
*Ruled (owner 2026-11-01): "everything has to move within the new tube-ways."*  The Desk becomes the page (`/Desk?B=`), the spine
 becomes `Ground/Runner`, everything.js is sublated (DONE 2026-11-09 — wafts_keep.js), Story.svelte/Otro/Auto retire once StoryFu has their greens.  THE MAP item 1.
  Mostly porting, but it is what ends the tax in §1.  Waits on: Lies (the relay seat) standable by a Ground.

### 3.2 Attention — each level says which loop it wants
*Ruled (owner 2026-11-01/02):* every level asks for attention by a mark; depth stops meaning anything.  **Absent means the `think`
 loop** — today's default, so every Book keeps working.  Other loops are named.  An A that names another loop is that loop's; an
  A\*\* pond is `TheA_run`'s.  Then the ponds and the Housing walk are one tree with several drivers, and the scheduler-in-beliefs is
   one more loop on it.
- *Shape (lean):* `%TheAAttend:<loop>` on the A; `%TheABelieves` becomes "my As attend my loop".
- **What `%TheABelieves` bundles today** (Housing, read 2026-11-02) — four things, and a loop mark must say which it carries:
  1. **thought** — organise/attend walk into the A's As and call their w's method each tick (`get_next_levels`);
  2. **pumped** — the req sweep tugs their reqs (`reqdo_sweep`);
  3. **findable** — `_A_near` walks into them, so a name from outside reaches them;
  4. **watched** — their w's `%watched` channels enrol for the UI (`enroll_watched`).
  The run mark (`%TheAAttend:run`, built) takes **none** of them today.  Lean: a run-marked A's As are **findable** and **watched**
   (an address and a screen need them), never **thought** or **pumped** (that is the think loop's; a run-loop A's reqs wake by pulse,
    §3.5 "reqs woken by pulse").  So the unified mark is `%TheAAttend:think` = all four (today's believing), `%TheAAttend:run` = 3+4.
- **The door, clocks, time and Story's steps are one thing** (owner: "indeed") — loops, each named by `@` (§3.9).

### 3.3 IO — boring `i|o`, reactive `S`, the two ends related
*Owner 2026-11-01:* "we have non-reactive i|o, and more plausibly reactive S i|o … something that meaningful not in the code is
 fundamentally discordant."
- **`i %X` stays boring** — `w.i({X:…})`, no runtime cost.  Inside a move it is a Neu on the Turn.
- **`S` is how an IOexpr is reactive, and what it reacts to is written in it** (*ruled 2026-11-02*): a `@name` mentioned in an `S`
   expression is a loose reference to another thing's version that should notify this one — the expression's `@`s ARE its watch
    list.  `S o @Clock/%Tick` reads and subscribes.  The compiler knows every `@` statically, so Atlas can draw the wire and check it
     (each `@` resolves; the `S` sits where a Sunpit may home, §3.8).  Svelte's runes track reads at runtime; here it is lexical, so
      an editor and an LLM see it without running anything.  (Syntax beyond that — play with it once the basics roll.)
- **Tendrils, extended: declared sensitivity against observed** (owner: "tendrils … extended to doing the inter-IO sensitivity").
   A tendril is OBSERVED — what a Turn ate, from whom.  An `S` expression's `@`s are the same thread DECLARED — "this read wakes on
    that"; at runtime the declaration stands a synapse and the Ates say whether it fired.  Three views of one wire, each checking the
     others: **static** (Atlas: this line reads X, made by those lines), **declared** (the `@`s), **observed** (the tendril).  A read
      that keeps seeing changes with no declaration = missing reactivity; a declaration never eaten = dead.  That is the dialectic an
       LLM can contribute inside: propose a declaration, and the three views agree or show where they don't.
- **The i end and the o end, related in the editor** — code-graph knowing.  Atlas's `%Map` has make rows (`%mint`, `%probe`, m16);
   missing are READ rows (raw `.o({` is 3080 sites) and the per-mainkey join (the shape census, IOexpr_todo §3–4).  The side thread
    in §0.

### 3.4 The door — one shape for every arrival
Every arrival (a frame, a key, a click, a verb, a timer, a `runner_ask`) is one shape `{what, by, from, corr, at}`, through the
 inbound batcher (which exists: Tribunal → `Lies_deliver_soon`), into a compartment as a taped `TheA_io` pulse.  Replay, audit,
  security and Story read one tape.  A click is one of these — Storica's hand calls `Desk_leash_on` directly today because the Desk
   is driven by Housing, not the scheduler.  THE MAP item 3; design `Atheory_design.md` §3 "The patch".
- **Writes into someone else's compartment become sends** (*ruled 2026-11-02: yes, eventually*).  Today a Book's drive writes
   `%DeskLeash` onto `w:Desk` and Storica writes `%StoryLeash` onto the inner w.  The rule: you send the compartment something and it
    changes itself; a click is one more sender; **turf** (a region someone holds the right to write — `seat:editor` on the relay is the
     one built) is checked on the send, in one place.

### 3.5 The scheduler for real — steps 1 and 2 BUILT 2026-11-02
`TheA_run` inside `beliefs()` for a believed tree first (the Desk); unwatched work costs nothing; reqs woken by pulse; every call
 through its A.  THE MAP item 4.  Its ground is laid: addressing R1–R3 (2026-10-30, Housing's elvis side).  **Step 1 — the same in
 Theory — BUILT 2026-11-02** (`Atheory_design.md` §1.15, Book `AthePondTwoClocks`; tendril addresses, `TheA_io` and `TheA_tape`
  still read by name).  What it was: a synapse hears `from:` when `synapse.sc.from === A.sc.A` — any
  A of that name anywhere in the House (`TheA_boundary`); `TheA_run`'s ready set and `TheA_boundary(names)` are sets of names, so two
   As of one name (a Story in a Story, two ponds each with a `Clock_A`) are one to the scheduler.  So: the ready set and the batch
    become As (refs), names accepted only at the edge and resolved once; a synapse's `from:` binds to the NEAREST A of that name from
     the synapse's own A (up through its holders, then down — R3's walk over the A\*\* tree), kept on `synapse.c`.  Proof: a pond Book —
      two ponds each holding a `Clock_A` and a tank; each tank hears only its own pond's clock (today each hears both).  **Step 2 — BUILT 2026-11-02** (Book `AthePondAttend`; Housing ledger row):
       an A marked `%TheAAttend:run`, found through believing As, has its As run by the House's own think whenever one has a pulse waiting
        (`TheA_attend_runs`, scoped `TheA_run`, `TheA_poke`); `beliefs()` is the abdomen the duties get racked in.  Was: `TheA_run` inside `beliefs()` for the Desk — shaped by §3.2.  Writes from the `think` loop stay gapped (no Turn, no pulse) — fine: we are moving into the new fabric,
   not bridging the old one (owner 2026-11-02).

### 3.6 Toc rows are programmatic; advice about a Book goes in Credence
*Ruled (owner 2026-11-01):* the declared sabotage **stays** in `wormhole/Story/AthePondRounds/toc.snap` — `AtheStorySabotage` reads
 it off the inner Story's The.  The rule: **a toc row is something a run reads; a note about a Book that no run reads goes in
  Credence**, as a child of its `Funkcion:Storying,of_Book:…` row.  The hand sabotages S1–S6 (`Atheory_design.md` §1.10) become toc
   rows when a Book runs them.

### 3.7 Addressing — built; one habit left
R1 holding, R2 refs, R3 nearness are built (`Atheory_design.md` §1.15, Book `AthePondNear`).  R4 — names only at a boundary (the
 wire, a toc, a Credence row, a person typing) — is a habit: a string `i_elvisto` becomes a ref the day a second one of its target
  stands.

### 3.8 `%J` — a hostable organism, its Sunpits its API
*Owner 2026-11-01:* "Sunpits should kinda hoist out of their context, as closures, so one blob of code can define some
 ExoticObject() it abstracts, and the Sunpit create an API of sorts to play with that object … register that whole thing as some
  named hostable computation … most like the %w methods, how they're the nexus of reality for that topic … Sunpit couples to our
   A|w|J things, rather than appearing in random lower level methods.  It implies more of a stately organism."  And: "%J is like a
    more particular, clearly named A, which we might end up modelling everything as, in the large."
- **J is an A that has said what it is** — *ruled 2026-11-02: a quality on A first* (one tree walk, one resolver, one ledger; a
   mainkey only if reading snaps shows it needs one).  Its code declares its rows and its Sunpits; it has a name a reader recognises;
    it can be hosted more than once.  A bare A is a J that hasn't said yet.
- **Its Sunpits are its API**: each an `S` read (what it watches, §3.3) with a body.  You reach a J by poking one; a Sunpit with a
   known watch list can be dispatched to directly, without waking a whole method.
- **Homed.**  Plain `i|o` sits anywhere, in any helper; a Sunpit belongs to an A, w or J — so it can be addressed, watched, moved and
   replayed.  "Coherent rules about when it'll be homed to what" (owner): a Sunpit homes to the nearest A|w|J enclosing its
    definition; an `S` outside one is an error Atlas reports.
- **Reqs.**  A Sunpit could be an eternal req on its J whose wake is its synapses — the req machine keeps doing, the Sunpit says
   when.  To test, not assume.
- *Used for real, 2026-11-05:* the Pile page's turn is a hand Sunpit (`Pile_pit`, `Pile_turn`); what building it asked of the
   Sunpit (where a pass's rows live, dispatch by name in Theory, a changed count, gestures as pulses, watch-woken traces) is
    listed in `Pile_todo.md` §0.0 "What building this asked of the Sunpit".
- *First build (when it's time):* a toy J on a pond — one kind, two instances on one tank, one Sunpit each, poked directly; a Book
   swears only the poked instance moved.

**§3.8b — J and the Sunpit, a proposal to answer yes|no (written 2026-11-29 so the owner needn't imagine it; nothing built).**  Grounded in
 what exists: the Sunpit is rows today (`%TheASunpit:<name>` › `%TheAPass:<Kind>` in order; `TheA_rows` reads it; the toy tank's and
  Pile_pit are written by hand), and Pile_todo §0.0 "What building this asked of the Sunpit" lists six asks.  Four answers, smallest first:
- **Y1 — Theory runs a Sunpit** (Pile asks 1–3).  `TheA_sunpit_turn(w, pit, prefix)`: each `%TheAPass:<Kind>[,in:<address>]` in order, its
   rows found where `in:` says (`@Taste` resolved from the pit's home, R3), handed to `<prefix>_pass_<Kind>(w, rows)`; the turn leaves a
    `%TheATurn` Neu/Goner diff, and "did anything happen" IS that diff — no hand-counted return.  Pile_turn and the tank's turn become one
     call each.  *Pure consolidation; no new meaning.*
- **Y2 — a Sunpit can WATCH** (Pile ask 5; the fourth motion, "standing").  `%TheAPass:<Kind>,watch:<Kinds>` (or `%TheAWatch:<Kind>` on the
   pit): the pass runs only when one of those kinds changed since the pit's last turn — coarse (a count and a digest of their rows), then
    fine inside ("wake coarse, land fine", §5).  A derived row (Pile's `%Spare`) stops being re-made every turn.
- **Y3 — J is an A wearing `%TheAJ:<what>`, and its Sunpits are its synapses** (§3.8, ruled "a quality on A first").  A synapse whose
   `wake:` names a Sunpit on the same w (`%TheASynapse:graze,wake:graze` beside `%TheASunpit:graze`) runs that Sunpit's turn when pulsed —
    so poking a J = a pulse on one of its Sunpits, and the Sunpit list IS its API, readable in a snap.  No new scheduler: TheA_move already
     dispatches a synapse's wake by name; it learns "a wake that names a pit".  **The first toy (Book `JayaDoors`, as §3.8 asked):** a tank
      holding two As `%TheAJ:Snail` (Snail_1, Snail_2), each a w with `%TheASunpit:graze` over its `%Leaf` rows; poke Snail_1's graze; swear
       only Snail_1 went (`TheAWent`, its Turn), Snail_2 unread.  Hosting twice = two As, one code.
- **Y4 — a Sunpit is NOT a req** (§3.8 "Reqs", to test): reqs stay the worker's unit, waiting by `%timesup` (F); a Sunpit is Atheory's, woken
   by pulses.  Joining them waits until the worker itself runs on pulses (frontier A's end) — then a req might BE a one-pass Sunpit.
 *Owner 2026-11-29: "yes to Y1-3 I suppose, although it kinda means nothing to me … perhaps experimenting and playing with it is required to
  discover what it wants to be."*
 **✓ BUILT 2026-11-29 — `Book:JayaDoors`** (5 steps, 4 oaths, green ×3; SunpitPassOrder/Frontier, Nest, Deadline, Addressed unchanged).
  Theory.g "The Sunpit, run by Theory — and J": `TheA_sunpit_turn(w, pit)` (Y1 — passes in order, `in:` a row of w's by its value, handler
   `<w>_pass_<Kind>(w, rows, pass)`, sync, each pass counting `ran`, the pit `turns`), `watch:<Kinds>` (Y2 — a pass sleeps, counting
    `slept`, while its watched rows say the same), a synapse with `pit:<name>` runs that Sunpit (Y3, opt-in — the tank's own `turn` synapse
     is untouched), `TheA_js(what)` / `TheA_api(A)` / `TheA_poke_pit(A, pit)`.  The toy: `Athe_Snail` (AtheFishTesting.g) — Leaf rows, a Belly,
      one Sunpit `graze`; two snails in A:Bed.  What a snail looks like after three pokes in one run:
```
A:Snail_1
  TheAJ:Snail
  w:Athe_Snail
    TheASunpit:graze,turns=4
      TheAPass:Leaf,ran=3
      TheAPass:Belly,watch:Leaf,ran=3,slept      ← the fourth turn found no leaf, so the belly was never re-said
    TheASynapse:graze,pit:graze,sum:count         ← the API: the one way in
    Eaten,count=3
    Belly:full
```
 **What playing with it showed** (the owner asked for discovery, so these are the findings, not rulings):
 - **The pit reads as a little machine with gauges.**  `TheAPass,ran,slept` and `turns` make "what this thing does and how often" readable in a
    snap with no tap armed — the counts Electrode measures from outside, said by the thing itself.  That may be the pit's best job.
 - **`watch` is Stuffica's rule again.**  A view "walks only when what it shows moved" (Atheory_design §1.12 AthePondView); a watching pass
    runs only when what it reads moved.  Same idea at two zooms — a view may BE a pit of watching passes (one to try).
 - **A pass must not read another compartment.**  `in:` was meant to reach `@Taste`; the obvious next toy (a thrush J whose pass reads a snail's
    leaves) would break the boundary (§1.5: no move sees another compartment mid-batch).  Across As, a Sunpit hears pulses; `in:` stays
     inside its own w.  So a J's API is inbound only — what it publishes must be SENT (an axon), which is §3.15's "a frame is a SOURCE".
 - **An A holding As but no code of its own** (A:Bed) leaves its J's `%TheACode` with no chain digest (`TheACode:Athe_Snail,variant:plain`, no
    `dige`) — heredity needs a coded holder; and `attend` mints a `w:Bed` for an A that had none.  Both harmless, both a little surprising.
 - **Answered by reading TheA_move:** a J with two pits poked in one batch runs them in its SYNAPSES' declared order (the move walks
    synapses in order) — so the order between pits is already data, as the order between passes is.
 - **Not yet tried:** a J with two pits over shared rows in a Book; the tank's own hand
    turn moved onto `TheA_sunpit_turn` (would re-record ~20 AthePond Books for the new `ran` counters); Pile_turn (its passes are async —
     the runner is sync, so Pile wants its awaits moved to the edge first).

**§3.8c — the J speaks and hears (BUILT 2026-11-29, `Book:JayaHear`, 3 oaths, green ×2; J, Addressed, Ask, Stream, Loop unchanged).**
 Two inventions, both small in Theory.g:
 - **`from:J:<what>` — a synapse hears a KIND of J.**  Any sender wearing `%TheAJ:<what>` lands on it, the pulse stamped `sender:<A>` (its
    `from:` names no one).  The thrush has ONE synapse for every snail — the one-sender-per-synapse limit AthePondAddressed hit (a feeder
     needing an `ask` synapse per asker) is what saying what you are buys you out of.
 - **`as:<Kind>` — an inbox is a kind.**  On a synapse that names a pit, each pulse lands as a row of that kind (what it carried + who sent it)
    and the pit runs once; its pass eats them.  Pile ask 4 answered: a gesture (`%Press`) and a pulse are one thing — a row a pass eats.
 - The snail publishes only when its belly CHANGES to full (an axon, sent from the pass) — so "a J speaks when what it knows changes" falls out
    of `watch`; poked when already full, nobody downstream is visited (rounds: `Snail_1` alone).

**§3.8d — what it may be meant to be (thinking, 2026-11-29; the owner: "work on figuring out how more of this might be meant to be").**
- **It is an ECS.**  Kinds are components, rows are entities wearing one, a pass is a SYSTEM ("this handler over all of these"), the pit is the
   system SCHEDULE (order is data), `watch` is change detection (Bevy's `Changed<T>`), `as:` is an event queue drained by a system.  The toy
    tank's Egg·Fish·Heron turn always was one.  What Atheory adds that game ECSes don't: compartments with a boundary (no system reads another
     world mid-step), a tape (replayable inputs), and identity across change (the Seem's points).  **Teach it that way** — kids who've touched a
      game engine already know it; HackEd §2's "universal intelligibility of labels" gets a vocabulary for free.
- **A J is an actor whose behaviour is a schedule.**  Mailbox = its `as:` kinds; behaviour = its pits; state = its other rows; it sends by axon,
   is reached by pit, is addressed by name (one) or kind (`J:Snail`, every one).  So: actor model outside, ECS inside.
- **✓ BUILT the same day — passes say what they MAKE** (`Book:JayaMakes`, 3 oaths: `TheA_pit_check` writes `%TheALag:<kind>,reader,maker`
   and derives the lag-free order; a run catches `%TheAUndeclared:<kind>,pass,n`; a lagging snail's belly is a turn late, then catches up).
   The design note, as written before building: (`%TheAPass:Belly,watch:Leaf,makes:Belly`).  Then the order inside a pit can be CHECKED (a pass reading
   what a later pass makes is a lag — like the boundary's one-batch-per-hop) or DERIVED (topological), a cycle is a named fault, and the whole
    pit draws as a little dataflow — the "physical algebra of how the simulation is trying to progress" the owner asked for on 2026-11-28 (F
     step 4).  The Land observer's `%Made` joins straight onto it: "made by pass Belly of pit graze".
- **✓ BUILT 2026-11-29 — the face pokes a J: `Ghost/Play/Meadow.g`**, the first creation made of Js (3 snails + a thrush as As in A:Meadow, each
   wearing `%TheAJ`; the sun pokes a snail's `graze` each step; a full snail says so; the thrush hears `from:J:Snail`).  `:poke <A> [pit]`
    (Theory verb) reaches any J on the tab through its doors (`:poke` alone lists every J and its doors).  The Land observer looks INSIDE a
     creation's Js (`Kinds_world`): the tour says "Leaf — only inside Snail", "Song — only inside Thrush".  Seen headless on /Desk?G=Land.
      Found: (i) an observer that looked only at the creation's own world called Leaf/Belly/Song "never seen" — a world made of Js keeps its
       matter one level down; (ii) a count of 1 reads as a flag (a snapped `1` IS presence) — the tour says `count: flag|num`; (iii) an
        inbox door (the thrush's `listen`, fed by `from:J:Snail`) is listed as pokeable too — poking it hands it an empty letter; whether a door
         says who may knock is the next small question; (iv) `A.i({ A: 'Snail_' + k })` is a mint no line spells by KIND — the J's kind word
          lives on its `%TheAJ` row, so the tour flags Snail/Thrush "no line spells it": a J's kind should be declared where it is stood.
 The design note, as first written: **the face pokes a J.**  A J's API is a list of names; the Land page can draw each pit as a button on the J (`:poke Snail_1 graze`), its
   passes as gauges (`ran`, `slept`).  A creation under `Ghost/Play/` written as Js gets its controls for free, as its header's things-to-try do.
- **✓ TRIED 2026-11-29 — the Postbox as a J (`Book:JayaPost`, 4 oaths, green ×2).**  `Athe_PostJ` (AtheFishTesting.g): two inboxes,
   `post as:Letter` and `clock as:Tick`, one Sunpit `mail`, two passes (Letter: a revoke takes its letter back, a new one waits with `left`;
    Tick: count every letter down, send the ones at nought).  Run through AthePondDeadline's exact scenario, **all ten runs' rounds are
     IDENTICAL to the hand-written `TheA_Postbox_woken`** — the J is the same machine said as rows: `Letter:K_P,wait:K_P#1,in=2,food:worms,left=2`
      is the pending future, readable, where the hand version kept `%TheAPostdated,due`.  What it says about reqs:
   - a **postdated letter** (the worker's `%timesup`, the toy's deadline) is a row in a J that a clock counts down — nothing special;
   - the **House's one timer** (`_timesup_schedule`) is that clock; the **decider method** (`Method(req,row)`) is the asker's pass over its `due`
      inbox — a name, as the owner ruled ("yes to method names"), now a PASS name;
   - so a **req** is the smallest J: one row (itself), one pit (its `do_fn`), a lifetime; `finish()` is "no more passes".  The worker keeps reqs
      (F's ruling stands); the claim to test, when the worker moves onto pulses, is that a req IS a J of one row and its timesup a Letter.
   - Retire the hand `TheA_Postbox` for the J one?  Same behaviour, fewer special words — but AthePondDeadline's fixtures name its rows
      (`TheAPostdated`); a small owner call, not urgent.
 The design note, as first written: **what a req is.**  A req with a `do_fn` is a one-pass pit over one row (itself) with a lifetime; `%timesup` is a postdated pulse into it.
   Worth trying the toy Postbox AS a J (its letters an `as:Letter` inbox, its tick a pit) before going near Hovercraft.
- **✓ TRIED 2026-11-29 — a view made of the same parts (Meadow's board, `Ghost/Play/Meadow.g`, seen headless).**  Each creature's pit ends in
   a `Sign` pass (`watch:'Leaf Belly'`, `makes:Sign`) that re-says its one-line sign only when what it watches moved, and SENDS it only when
    the words changed; the meadow's own world hears `from:J:Snail` and `from:J:Thrush` `as:Sign` and its Sunpit `board` keeps one `%Says` per
     creature.  The hand loop that read every creature to draw them is gone.  What it showed:
   - **A view as a J inverts the work**: sources push when what they show changed; the view never reads anyone (the boundary rule kept).  It
      cannot show something stale, and a quiet creature costs the board nothing — Stuffica's "commit only when what it shows changed" became
       "send only when the sign changed", one step earlier, at the source.
   - **The holder's own world is not in its scoped run — and that is the design, not a gap** (corrected the next round, on reading
      `TheA_attend_runs`: "its As move by pulse … A:Pond itself is still thought", and `TheA_edge`: "the holder is the edge").  A run moves the
       As standing IN a holder; the holder's own world is moved by the holder's think, after the run — which is what Meadow does with its board.
        No Theory change: the board is the meadow's EDGE.
   - A sign is a per-creature row the creature owns — so the observer finds it ("Sign — only inside Snail|Thrush") and the data pane (the board's
      `%Says`) shows it: one fact, two places, each honest about where it lives.
 The design note, as first written: **a Stuffica view as a J of watching passes**, its points the rows it makes; "walked only when what it shows moved" stops being a
   separate rule.

**§3.8d+ — the runner is the hand Sunpit (2026-11-29, `Book:JayaTank`, 2 oaths, green ×2).**  Four toy tanks, turned two ways side by side —
 the tank's own hand turn (`Athe_Tank_turn`, the first Sunpit ever written) and `TheA_sunpit_turn` over a pit of passes (Turns, Egg, Fish,
  Heron) — each with the default frontier and with `frontier:turn,gone:skip`: **every turn row-for-row identical** (`differ:0` over 42 turns, a
   heron coming and eating 5 both ways).  So the runner now carries the Sunpit's CULTURE (§1.4: frontier, gone), and two more things fell out:
 - **`always`** — a pass that may MAKE the first of its kind (the heron arriving; the turn counter's first tick) runs with no rows.  The default,
    "no rows, no pass", is right for a job over rows; `always` names the other sort of pass: a job that READS other kinds (the heron reads Fish).
     In ECS terms the pass's query isn't always its own kind — **so, the same day: `reads:<Kinds>` is a pass's QUERY** (it runs when any of
      them is there — the heron `reads:'Fish Heron'`: it comes when there are fish, and a lone heron still leaves), separate from `watch:` (the
       CHANGE filter).  `always` stays only for a pass that reads nothing (the turn's clock).  Re-recorded; still identical every turn.
 - **a prologue is a pass** — the hand turn's "count the turn, seed two eggs, return early" is a `Turns` pass (`always`) at the head of the pit.
 - **doors and ears** (`TheA_api` / `TheA_ears`): a pit synapse with `from:` is an EAR — it hears; nobody knocks.  `:poke` offers only doors
    and says the ears beside them (Meadow's thrush: "doors: — · ears: J:Snail→listen").
 Moving the toy tank itself onto the runner is now a mechanical change — owed only the ~20 AthePond Books' re-record for the `ran`/`turns`
  counters it would add to their snaps (obvious drift).

**§3.8f — a J's kind, declared once as rows, and hosted (2026-11-29, `Book:JayaHost`, 3 oaths, green ×2; Meadow uses it).**  §3.8's
 oldest wish — "register that whole thing as some named hostable computation … hosted more than once" — as rows: `%TheAKind:<what>` holds the
  world every one starts with (rows, Sunpits, doors, ears, voice); `TheA_host(holder, what, name)` stands an A wearing `%TheAJ:<what>` with a
   COPY of it.  The kind is found nearest the holder, walking out (`TheA_seek_out`).  Proven: hosts share no rows (with the kind or each other);
    a kind changed later changes only what is hosted after.  Meadow's two hand-built creature recipes became two kinds in the meadow's world.
 - **What it is**: a species, readable in a snap (`w:Bed › TheAKind:Snail › w:Athe_Snail › Leaf:1 …`) — code says how a snail BEHAVES (its
    pass methods), the kind row says what one IS when it starts.  Behaviour by name, shape by rows: the same split as Sunpit (order as rows,
     handlers by name).
 - **✓ A kind carries its code — a species upgraded (`Book:JayaBreed`, 4 oaths, green ×2; JHost, Versions, Nest unchanged).**  A kind
    that says `code:<name>` and holds `%TheALayer:<path>[,dige]` stands each host on it; `TheA_kind_push(holder, what, path, dige, variant)`
     gives the KIND a new version and pushes it to every J hosted from it (taken at the seam, as any push).  In the Book a greedy snail code
      (its Leaf pass eats two): `Bred:Snail,pushed:2` — the two hosts go greedy at the seam, Snail_3 hosted after is born greedy, and a wild
       snail of another kind keeps eating one leaf.  So **a kind is a species twice over**: what one IS (its rows, copied at hosting) and how it
        BEHAVES (its code, shared and upgradable).  Rows are an instance's own life; code is its kind's.
 - **Not yet**: a host re-shaped when its kind's ROWS change (migration — deliberately not: an instance's rows are its own life).
 - **✓ A life, as rows (`Book:JayaLife`, 3 oaths, green ×2).**  A hawk J hears any full snail and pecks it — an ADDRESSED pulse (`to:`);
    the snail's own `fate` Sunpit (an ear, `from:J:Hawk as:Peck`) writes `%Gone:pecked` in its world; the bed REAPS it at its edge
     (`TheA_reap(holder)` → `Reaped:Snail_1,why:pecked,kind:Snail`) and hosts a newborn from the kind.  The rounds tell it: `Snail_1 +1 / Hawk +1 /
      Snail_1`.  A peck sent afterwards to the reaped name spills.  **Nobody ends anybody**: a creature decides its own end (a pass), its holder
       only clears what said so — so a death is legible (who pecked, why, which kind) and replaceable (the kind hosts again).
    **In Meadow too** (2026-11-29, seen headless): a Hawk kind hears any full snail and pecks every HAWK_EVERY-th one; the meadow reaps at its
     edge (its board's `%Says` for the dead taken down, `%Died,count,last`, `%Born`) and hosts `Snail_<n>` from the kind.  At HAWK_EVERY 3 the
      whole meadow turned over in a minute (Snail_8–10 alive) — set to 5.  The whole ecology a kid can watch: species, birth, speech, hearing,
       death, replacement — all rows, all on the tour's cards.
    **And it outlives a reload** (LandPage.g `Land_play_keep`: every played creation's A persisted into the stash every 5s when it changed;
     the play verb thaws it first; `--fresh` starts over).  Headless, persistent profile: Snail_1, Snail_2, Thrush, Hawk back by name after the
      reload, and the next newborn Snail_5 — the count carried on.  The bet, tested on a whole ecology: everything it is was rows.
    **And it can be rewound** (Meadow `:rewind <beat>`, seen headless: `rewound:5, beats:5`, all six creatures stood again, the play bar at beat 5).
     Time became a creature: a Sun J whose ONLY way in is a tape (`%TheAIO:outside`, Theory's `TheA_io`); each step the outside says a beat,
      the sun shines on any snail (`from:J:Sun`), and each snail grows and grazes by its OWN Light pass — the old step that reached into every
       snail's leaves is gone (it broke "nobody reads another creature").  Rewind = copy the tape, stand the meadow again from its kinds,
        `TheA_replay` the beats with the edge after each run.  Found: (i) **a door fed by a tape is the outside's door** — `TheA_api` no longer
         offers it to a hand, or a poke would slip in input no replay knows; (ii) **a hand's `:poke` is not on any tape**, so a poked meadow
          replays differently — every door a hand may knock wants its own tape before replay is exact; (iii) rewinding branches: the tape now
           holds the replayed past, and ▶ makes a new future from it.
    **…and the replay is EXACT** (same day): a hand's `:knock <snail>` goes on the meadow's own hand tape (`%TheAIO:hand` › `TheAHeard,who,after:<beat>`),
     and `:rewind` plays the two tapes back interleaved — each sun beat, then the knocks that came after it.  Proven headless with `:look` (every
      creature's own rows and the board's signs, as text): live at beat 27 with three hand knocks, then rewound to 27 from nothing — **the same world,
       byte for byte**.  So in a world where everything is rows and everything from outside is on a tape, the present is a function of the tapes:
        time travel is a replay, and a branch is a replay that goes on differently.  (`:poke` stays untaped — the general door; a creation that wants
         exact replay tapes its own hand, as Meadow's `:knock` does.)  **✓ Then Theory tapes the hand itself**: a world keeping
          `%TheAIO:hand,after:<A>/<io>` gets every knock a hand makes on a J in it written there (`TheA_hand_note` — who, which door, how far the
           named tape had got), so `:poke` and the tour's 🚪 buttons are taped with no creation code.  Re-proven: a `:poke` and a `:knock` mixed,
            rewound to beat 28 — the same world.  *(Superseded 2026-11-30: the hand tape and its `after:` gave way to ONE outside tape per world —
            `%TheAOutside`, `TheA_knock`, `TheA_outside_replay`; J_todo §0.)*  **A hand is outside too**: the rule "everything from outside is on a tape" now covers the person.
           **Book:JayaTape** (3 oaths, green ×3) proves both rules without Meadow: a tape-fed door isn't offered to a hand (`Doors:Sun — /
            Snail_1 graze`); a hand's poke lands on the bed's hand tape as `TheAHeard:1,who:Snail_1,door:graze,after:2`; the sun refuses a hand by name
             ("its way in is the outside's — fed by a tape").  Writing it found a bug: `:poke` looked only on the top House, so it could not reach a J
              in a Book's Run House — it now looks on the House it is called on first.
    **Book:MeadowStaple** (WorkshopTesting.g, 5 oaths, green ×2) proves the meadow by hand, deterministically: stood from its kinds; thirty beats with
     hand knocks; **rewound from nothing to thirty, the same row for row**; rewound to one with a different knock, **a branch** (beat two differs) —
      and, found on the way, **by thirty the branch comes back to the same world**: in this meadow a knock changes WHEN a snail eats, never how much
       (leaves are the only currency, and the sun's supply is fixed; after beat three a knock on a leaf-starved snail is a no-op).  A creation's
        conservation law, discovered by its Book — exactly what a kid's "why does knocking do nothing?" would find.
    **Tuning, live** (`:tune regrow 2`; MeadowStaple step 6, 7 oaths now, green ×3): a creation's constant became a ROW each snail owns
     (`Knob:regrow,to:4`) and reads in its own pass; a tuning is NEWS — the meadow (now wearing `%TheAJ:Meadow`) sends it, each snail's `tune`
      ear (`from:J:Meadow`) sets its own knob; it goes on the hand tape and a rewind replays it.  Tuned to 1 at beat 30: `knob:1, fed:30` (every
       snail fed every beat), and rewound from nothing to 40 — the same world.  **A trap found**: the tune first carried its value as `to:1` — and
        `to:` is the ADDRESS key, so the boundary looked for an A called "1" and the tune spilled.  Payloads must not use `to:` (or `from:`,
         `sender:`, `wait:`): Theory's delivery keys share the pulse's sc with what it carries.  Candidate: a guard in `TheA_send` (a `to:` that
          names no A is a spill already — say WHY in the `%TheASpilled` row).  ✓ BOTH DONE the same day: a spill says why (`why:no A called K_R`), and
           **the address is its own argument** — `TheA_send(w, axon, sc, to)`; a payload carrying `to`, `from` or `sender` is stripped of it and
            counted (`%TheAFault:reserved_key`).  The four callers that addressed through the payload moved; pulse rows look the same, so 11 Books
             (Addressed, JLife, JHear, PostJ, Deadline, Ask, Stream, Loop, Tendril, JTape, MeadowStaple) stayed green with no re-record.

**§3.8g — the Sunpit, drawn (2026-11-29; F step 4, "the physical algebra of how the simulation is trying to progress").**  On `:pane tour`,
 a J kind's card draws each of its Sunpits as a flow of passes in order, gauges summed over every creature of the kind (L/LandKinds.svelte
  `pits_of`): 🚪 a door / 👂 reached only by what it hears; `×ran`, `💤slept`, 📣 speaks.  Meadow after a minute, seen headless:
```
🚪 graze   Light ×126 → Leaf ×39 → Belly ×9 💤118 → Sign ×9 💤118 📣
👂 fate    Peck ×0
```
 It reads as the meadow's story with no code open: light comes every beat, but there were leaves to eat only 39 times (the snails are
  leaf-starved — REGROW is the knob); the belly and the sign were re-said 9 times and SLEPT 118 — `watch` saved 93% of the work, visibly;
   the hawk has eaten nobody yet.  This is what the counters were for: a Sunpit is a little machine with gauges, and now the gauges are on
    the screen where a kid tunes the creation.

**§3.8h — what it is meant to be in the REAL program (thinking, 2026-11-29; read only, nothing built).**  A census of every compartment the
 real program stands (grep for `TheAIO`/`TheASynapse` outside the toys):

| compartment | its way in (a tape) | its move | voice / ears | what it does after (the edge) |
|---|---|---|---|---|
| `A:Codes/A:Code/w:Code` (LiesLies) | `TheAIO:moved` — code pushes | `Code_woken`: due `%Take` rows | — | `Creduler_reswap` imports |
| `A:Land/A:Calls_<n>/w:Calls` (LandPage) | `TheAIO:tally` — readings | `Calls_woken`: `%Method`/`%Flow`/`%Matter` | — | a Stuffica view |
| `w:Dial` (Dial.g) | `TheAIO:press` | the dial's choice | — | the radio tunes |
| Stuffica's screen (`TheAIO:screen`) | clicks | the door | — | views commit |
| `A:Desk/A:Hand/A:Strip` (Ground.g) | `pick` | `Desk_Strip_woken` | — | the inner Story's `story_sel` |
| `A:Radio/A:Arrive` (RadioPage) | `TheAIO:sense` — readings of 8 sources | "is the page in yet" | — | the Supervisor reads it |
| `A:Sound` (RadioPage) | `TheAIO:sound` | what the audio did | — | — |

 **Every real compartment is a SUN** — Meadow's shape: one taped way in, one hand move, no voice, no ears, effects at the holder's edge.  The real
  program uses Atheory's SENSES and none of its CONVERSATION; that layer (ears, voices, kinds, doors) exists only in the toys and Meadow.  Three
   places it would change something, in the order they'd pay:
 1. **The /Radio arrival's eight hand-read sources** (§3.15's "each relation written three times — the read, the tell, the Edge").  As Js:
     Presence, Stoker, the radio, the relay each SAY what changed (a voice, `sends:` on a pass — speaking on change); A:Arrive has one ear per
      kind (`from:J:Presence`, …) and an inbox kind per source.  The hand tells (`RadioPage_news()` call sites) become voices; the reads become
       ears; the Nexus Edge is the ear's `from:` — one fact instead of three.  §3.15 item 3 parked GENERATED tells for hand ghosts (versions); an
        ear by kind is not generated — it is declared on the listener, so it survives a source's new version.
     **The plan, ready to build on the owner's go (read off `RadioPage_reading`, RadioPage.g ~218, 2026-11-29):**
     | source today | how it is read now | how it is told now | as a J |
     |---|---|---|---|
     | the stoker | `w:Radio/%Stoker` row: `stock`, churning | `Stoker.g` ~126 `RadioPage_news()` | a voice `shelf` {stock, resting} — sent when the stock first stands |
     | the radio | `%Radio` row: state, solo, `c.crossed`, `c.ever_played` | `Radio.g` ~75 `RadioPage_news()` on a state change | a voice `radio` {state, solo, crossed, played} — on change |
     | the dial | (through the radio) | `Dial.g` ~1676 | folds into the radio's voice |
     | presence | `RadioPage_piers`/`_online`/`_recent`, `Presence_offline` | `Presence.g` ~111 | a voice `friends` {piers, online, expected, all_off} — on change |
     | the relay / station | `RadioPage_relay_open(CA)`, `sw.c.station_up` | — (read only) | a voice `wire` {relay, stood} on the Clustation |
     | the pool | `Radio_pool_census` (known, playable), `RadioPage_friend_ready` | — (read only) | a voice `pool` {known, playable, ready} |
     | the tab | `top.c.humdinger` | — | a fact the page stands with A:Arrive (a row, not a voice) |
      A:Arrive gets one ear per kind (`from:J:Stoker as:Shelf`, `from:J:Radio as:Heard` …) and a pit: one pass per inbox kind keeping the LATEST
       fact as its own row, then the decision pass (today's move) reading only A:Arrive's own rows (`watch:` the fact rows — it sleeps when
        nothing it decides on moved).  **The catch:** most sources are not As yet — the stoker and the radio are ROWS in `w:Radio`, presence is a
         handle (`top.c.presence_w`), the pool is a function.  So step 0 is standing each as an A wearing `%TheAJ` (the organ owns it), which is
          the organ work this section's census says the program hasn't done.  Steps: (0) stand the Js; (1) at each teller site, send on its voice
           BESIDE the old `RadioPage_news()`; (2) A:Arrive's ears + latest-fact passes, the hand read kept as a check (they must agree, sworn);
            (3) drop the hand read and the `RadioPage_news()` calls.  Gates: `Book:AtheRadioArrive` green at every step, and the headless newcomer
             on /Radio (all eight watches met or moot).
 2. **Land's calls compartment** — its move rewrites `%Method`/`%Flow`/`%Matter`/`%Touch` every reading.  As a Sunpit of four passes each
     `watch`ing the reading's own field, three would sleep on most readings (the gauge would show it, as Meadow's Belly 💤118).
 3. **A:Code's `%Take`** is already a pass in all but name (due builds → Take rows; the edge imports).  Its pin (`%TheAPin` while a Story runs)
     is a DOOR a Story knocks on — today a hand row.
 **What NOT to J:** the observers (the Land `Kinds_*`, a Seem) READ across compartments — that is their job; they never write another's rows and
  they run at the edge.  So the rule "nobody reads another creature" has one sanctioned exception: an OBSERVER, read-only, at the edge.

**§3.8e — the Sunpit in one screen (2026-11-29, for the owner: "it kinda means nothing to me").**  What the toys built today add up to, in
 plain words, smallest first.  Every word here is a row you can see in a snap.

| word | what it is | in a snap |
|---|---|---|
| **row** | a thing in a world, named by what it is | `Leaf:3` · `Belly:full` |
| **pass** | one job over one kind of row — "eat a leaf" | `TheAPass:Leaf,ran=3` |
| **Sunpit** | passes in order — "eat a leaf, then check the belly" | `TheASunpit:graze,turns=4` |
| **watch** | a pass that sleeps unless what it reads moved | `TheAPass:Belly,watch:Leaf,slept` |
| **makes** | what a pass says it changes — checked, and lags named | `makes:Belly` · `TheALag` · `TheAUndeclared` |
| **J** | a creature that says what it is | `TheAJ:Snail` |
| **door** | a Sunpit you can knock on — the only way in | `TheASynapse:graze,pit:graze` · `:poke Snail_2 graze` |
| **voice** | what it says out loud, to whoever listens | `TheAAxon:full` |
| **sends** | a pass whose changed rows Theory says out loud — speaking on change, unprompted; `when:` only as they turn to that value | `TheAPass:Sign,…,sends:sign` · `TheAPass:Belly,…,sends:full,when:full` |
| **ear for a kind** | hears ANY creature of a kind, and who spoke | `from:J:Snail` → `sender:Snail_1` |
| **inbox** | what's heard lands as rows a pass eats | `as:Heard` → `Heard:Snail_1` |
| **postdated letter** | a row a clock counts down, then sent back | `Letter:K_P,left=2` |
| **edge** | the holder's own world, moved by the holder, after its creatures run | Meadow's board → `Says:Snail_1,is:…` |
| **kind** | what every one of a sort starts as — declared once, as rows; hosting copies it | `TheAKind:Snail › w:Athe_Snail › Leaf:1 …` · `TheA_host(bed, 'Snail', 'Snail_3')` |
| **breed** | a kind's code upgraded — every one hosted from it takes the new version at the seam | `TheAKind:Snail,code:Athe_Snail` · `TheA_kind_push(…)` → `TheACode:Athe_Snail,variant:greedy` |
| **gone · reap** | a creature ends ITSELF (a pass writes `Gone`); its holder reaps it at the edge, and may host another | `Gone:pecked` → `TheA_reap(bed)` → `Reaped:Snail_1,why:pecked` |
| **tape · rewind** | everything from outside — the sun's beats, a hand's knocks — is written on a tape; stand the world again from its kinds and play the tapes back, and it comes out the same | `TheAIO:outside` · `TheAIO:hand,after:Sun/outside` · Meadow `:rewind 20` · `:look` |
| **reads** | a pass's query — it runs when any of these kinds is there (its own kind, by default) | `TheAPass:Heron,reads:Fish Heron` |
| **always** | a pass that reads nothing (a clock's tick) runs every turn | `TheAPass:Turns,always` |
| **culture** | how a pit takes its rows: as each pass starts, or once at the turn's start (and skipping the gone) | `TheASunpit:turn,frontier:turn,gone:skip` |
| **ear** | a door's twin: it hears, nobody knocks | `TheASynapse:full,from:J:Snail,pit:listen` |

 **The rules it keeps:** nobody reads another creature's rows (they hear what it says); a creature speaks when what it shows CHANGED; order is a
  row, so it can be read, checked and derived.  **What it is, said once:** an actor outside (doors, voice, ears), an ECS inside (passes over kinds),
   with a tape and a boundary.  **The toys:** JayaDoors, JayaHear, JayaMakes, JayaPost (Books); `Ghost/Play/Meadow.g` (play it).

### 3.9 One tree for names and attention
*Owner 2026-11-01:* "the recursive name-space and attention-space are very similar … one also wants to look for some data anywhere
 above, or in some @namething that we resolve at editortime … runtime looking for names is likely ok, but has to be fast … maybe some
  loops should be accessible via @namething, which brings attention from that time|loop into those S i|o expressions."
- **They are one tree.**  Names are found by walking it (R3, nearness from the asker); attention flows down it (§3.2).
- **`@name`** — a reference in code to the nearest thing called name.  Lean: **check at editor time** (against what the Grounds
   declare stands where), **bind at stand time** (R3 once, when the A|w|J holding the code is stood; a ref on `.c`), **re-bind when the
    tree under the binding changes** (an A stood or dropped).  R3's cost goes to stand time; a call costs a property read.  `@` is free
     in stho (reserved as a Sigil; only `$` is used).
- **`@Loop` in an `S` expression** brings that loop's attention to the line: `S o @Clock/%Tick` wakes on the nearest Clock's beats.

### 3.10 Aip — every standing A has an id of its own
*Owner 2026-11-02:* "perhaps we should have a Dip for the A that exist?  maybe call it Aip … I've been inventing the A in waves for a long
 time now."  Then: "it's just to have a unique id for all the A … yeah to A.c.Aip."
- **The want.**  A name is what you SAY (R3 finds the nearest A called it); a ref is what you HOLD (R2, dies with the tab).  Neither can be
   written down and read back exactly: `Aw` (`Desk/Story/Story`) is long and says nothing when two of a name stand; a tendril address
    (`Clock_A/Athe_Clock/Turn3`) points at whichever `Clock_A` comes first.  An Aip is a short id for one standing A.
- **RULED — it is a Dip, on `A.c.Aip`, never snapped.**  The value is the slot path (`Dip_assign`'s shape): `1.1.4.6` = the first H, its
   first H, its fourth A, that A's sixth A.  The holder (House or A) keeps the slot counter on its `.c`; never reused, so a dropped A's id
    can't turn up on a stranger.  The name is printed beside it for reading (`1.1.4.6 Clock_A`) and is never part of it.  Not in any
     snap, so no Book re-records for it; after a reload the tree re-stands in the same order and the ids come out the same.
- **H and w carry one too** (owner: "H is basically a type of A, and w a type of A, very loosely … having storage is via H") — one
   scheme for every standing thing; an Aip path says where the thing's storage lives (the H in it).
- **Identity, not resemblance — BUILT 2026-11-02.**  Se's `resolve()` paired a new D with an old one by what their particles look like,
   so a lookalike A could inherit another's D (and anything riding it).  Owner: "a total negation if !==, if %A or %H."  Now
    `Stuff.resolve()` takes `q.resolve_veto`; `Selection.process` passes `Se_veto_A_H` by default (`Se.c.resolve_veto` overrides, `false`
     = none); a w keeps resemblance (agency_officing re-adds the same w objects).  Book `AthePondIdentity`.
- **What it replaces (next):** `e%Aw` stamped as the target's Aip; tendril addresses `<Aip>/<w>/Turn<n>` — so `TheA_at`, `TheA_io`,
   `TheA_tape` look up the id, never the first A of a name; a board's places and a Stuffica point's key for an A.
- **Ties (owner):** "a tie is likely some warn|error situation.  Ground should advise if not to warn perhaps."  Warn by default (now); a
   Ground may advise per name — `%TieIs:error` refuses, `%TieIs:fine` stays quiet.  With Aips a tied name can always be said exactly.
- **Not yet:** ids unique across Houses beyond the path; Aips across the network (§3.11).

### 3.11 Turf — where an arrival is let in
*Owner 2026-11-02:* turf "should be where authorisation to do things is checked at the door, eg the %Grant:Music"; a synapse across the
 network "seems similar to the turf idea allowing some stuff to 'arrive' somewhere that matters."
- **One thought, three faces:** an arrival (§3.4) reaches a compartment; the door checks the turf it enters (who holds the lease, and
   whether the arrival's `by:` holds the Grant the turf asks for); a pulse to another body is the same arrival, routed to the lease's
    holder.  Today's one lease is `seat:editor` (relay.ts); the general one is `seat:<address>` — the address an Aip (§3.10).
- **Leases nest like As:** holding a compartment covers what stands in it unless something deeper is leased; who holds a thing is
   found by nearness.  A lease changing hands starts a new era of that compartment's version (§2), so readers see "everything changed".
- **Across the network:** the relay is the arbiter of record, the holder mirrors it, renews by heartbeat, writes locally while it
   holds; on a partition both sides' leases lapse, the side without it holds its sends as waits, and the tapes explain the merge.
    Authority beyond one relay is the crew's: a lease the Captain signs.  The pulse that crosses is the `%Remote` over Reach layer
     (RemoteHeist_todo) seen as a synapse — join the two rather than build a third.
- **Open for the owner:** a lease names a compartment or a whole A subtree; a relay-held lease is enough until the crew signs.

### 3.12 Stuffica's showroom — tracked, not yet a page
*Owner 2026-11-02:* "keep tracking all that … we'll rebuild those *ui at some point, when we have the core more worked out … the Editron
 has seemed quite sluggish and does want refactoring with the new model."
- **Where it is today:** `/Pondland` (every figure a view), Storica (the step strip on views, beside Storui in StoryFu), and Books
   AthePondView, Glass, Seem, Reseat.  The shape is `Atheory_design.md` "Stuffica, the shape": **Show** built; **In** (a backend pile
    swapped whole through the door) and **Out** (a click as one arrival) not.
- **`reactivity_docs.md`** is demoted, not retired: its hazards (`replace()` publishes its empty middle; the per-tick
   `agency_officing`) still bite every legacy UI — Cytui, Vytui, Langui, Editron.  When those move onto views, it goes to `history/`.
- **Owed:** a Book gating renders-per-commit; the first In/Out subject (a Book explorer, or Editron's slow paths).
- **Bug seen live (owner 2026-11-02, "Stuffica is buggy!"):** on the runner's Desk, Storica stood at step 0 (inner Story held at
   ready); a click on a step showed steps 1+2 failed.  Not yet told apart from the new click path (Ground.g `Desk_pick`, same day).
    Wants: what Storica draws for a step of a HELD Story (never run ≠ failed), checked against the old direct `story_sel`.

### 3.13 The UI arena — pieces of screen declared, then arranged
*Owner 2026-11-02:* "we need to standardise the to-UI channel … we send it some C to read stuff off, like %Languinio, but bringing the UI
 svelte component itself to some shared arena where they are all arranged … how to declare pieces of the UI and start doing some kind of
  window managing … each UI might be a tapestry of stuff with lots of layout options that might all join across with everything else on
   the screen.  the Otro list of each H with a list of their UIs, is just the basic first way."
- **Today:** a ghost puts `%UI:<Name>,component` on its House (`watched:UIs`); Otro lists each House and mounts its UIs in a column;
   what a UI reads comes on a C it is handed (`%Languinio`, a `%watched` channel).  Placement is the list's order — nobody declares more.
- **The want, in this paradigm:** a piece of UI is a declared thing — what it shows (a Stuffica view: compartment + kinds), what it
   wants of the screen (size, priority, which other pieces it sits beside), and its arrivals (clicks into the door, §3.4).  An **arena**
    holds every declared piece from every House and lays them out — first by rule, later computed — so pieces can join across Houses.
- **The channel:** the to-UI channel is the view's commit (one counter per view, Stuffica) — the arena only places components; it never
   carries data.  `%watched` channels are the legacy road (the believing bundle's 4th part, §3.2).
- *Next when it's time:* Storica as the first declared piece (it already reads only views); Otro's column as the first arena rule.
- **Pockets (owner 2026-11-02, a wild take to grow):** "perhaps some A are defined to be the interchangeable pockets that read|write
   the front|back end."  An A whose whole job is the seam: a run-loop compartment the screen pokes (clicks in, as pulses) and reads
    (its rows, as a view), and that speaks to the back end only by sending.  Interchangeable because the seam is its synapses and
     axons, not its code: swap a pocket (another layout, a test puppet, a remote screen) and nothing behind it changes.  Storica's
      `A:Strip` (§0 item 3) is the first pocket; the arena would hold pockets, not components.  Open: is a pocket a kind of A (a mark,
       `%TheAPocket`?) or just any A that a UI reads; does one pocket serve many screens (a turf question, §3.11).

### 3.14 The nexus — the Land's deeper meanings, kept as a Waft
*Owner 2026-11-20, after `tapes` read as loose figures and a drawn mock-up of A:Arrive "given a voice" missed:* "what you're going for
 is some nexus or society of properties that we might construct to attach further code to … various parts of the code want to be
  related together, presented as surface or a row or the space between two things.  that's another artifact we want to build in Waft
   space, tracking the Land's deeper meanings, which turn out to be the upper levels of the model of reality we have."
- **The miss it corrects:** a voice per compartment (`Voice:Arrive`, `Says:` per row kind) put the meaning INSIDE one compartment.  The
   meaning is wider than any one: "is the page in yet" is said by the sense (`RadioPage_aw`), decided by the move (`Arrive_woken`), acted
    on by the edge (`Radio_ran`), drawn by a face (ArriveFace), sworn by a Book (AtheRadioArrive), and claimed by the Supervisor's Health
     watches — six places, no home.  The home is a Waft row they all hang off.
- **Fits the vocabulary already:** Waft › What › Doc › Point is how the area Wafts map the code.  A meaning is a `What` whose Points
   cross Docs and kinds (a sense, a move, an edge, a face, an oath, a claim).  What is new is **how the meaning presents**:
    as a **surface** (a face draws it), a **row** (one line in a listing — the cursor, the Health log), or a **between** (the space
     between two things: a tape is the space between the sense and the move; a Take between the move and the edge; a Seat between
      two tabs).  A between needs two ends, so it names two Points.
- **Why "upper levels":** these rows are the model of reality the code serves — arrival, aim, presence, a friend — above any one
   ghost.  Further code ATTACHES to a row (a reader draws it, a Book swears it, a watch claims it) instead of re-saying it; `tapes`
    would then read a compartment through the meanings it serves, not as `TheAHeard:5,take:5`.
- **Its scope is the whole project** (owner, same day): "it needs to scope across this whole project... so the README kind of
   breaks that down, but also like App has Jamsend instantiating it, and App has social things Jamsend uses etc..."  So the top
    of the nexus is the project's layers, and its first rows are the relations BETWEEN layers:
    - three breakdowns exist and none of them relates: the README tells it as a story (the bet in the guise of music piracy; the arms
       stho, Atheory, Vyto, Story; Music), DocIndex as four sections of topics (metaphysics · app foundation · Jamsend · the visual end),
        Waft:Everything as areas of code.  Each lists; none says how one part stands on another.
    - the relations are verbs between layers: Jamsend **instantiates** the App (a person becomes a listener; a body becomes a
       Cave with a folder); Jamsend **uses** the App's social (presence, crew, trust); the App **stands on** Atheory (an arrival is a
        compartment); Story **proves** all of it; the glass **draws** all of it; the Land **reads** all of it.
    - the concrete meanings sit at the joints, as betweens: "a friend is online" is between the App (Presence) and Jamsend (Arrive
       crossing to them); "a Heist lands on the computer" is between Jamsend (Heist) and the App (crew, Link Device); "is the page in
        yet" is between the App's arrival and the Radio.  So a between is not a third kind beside surface and row; it is what the nexus
         is mostly made of.
- **It is the dependency graph of the organs** (owner, same day): "it's all becoming a bit of a dependency graph, for to make the
   one big map of all the organs."  `Organs_todo.md` already has one row per organ (what it is FOR, debt, murk, dark); the
    area Wafts list each organ's methods; neither has edges.  The nexus is those organs as nodes and the relations above as typed
     edges (instantiates · uses · stands on · proves · draws · reads), each edge carrying the meanings that cross it as its betweens.
      One map, so the Land can draw it, a Book can swear an edge, and an organ's trouble can be read along what depends on it.
- **BUILT 2026-11-20 (first slice):** `wormhole/Ghost/Land/Nexus/toc.snap` — 8 Organs in 4 layer Whats (the app foundation · jamsend ·
   atheory · story) and the 8 Edges /Radio's arrival crosses under `What:the arrival`.  `src/lib/L/wafts_keep.js` reads it beside the
    areas (`NEXUS`, `nexus_check`): both ends are Organs, `as:` is one of `EDGE_AS` (instantiates · uses · tells · stands on · acts on ·
     reads · draws · proves · claims), each end has a Point in its Organ's Doc; it claims no file for coverage and wears no Ground.
      Everything points at it with a plain What (no FromWhat, so land_map's areas don't pick it up).  Found on the way: ArriveFace draws
       the SUPERVISOR's watches, and Ground/Radio's `Arrive:…,says:…` rows are already the arrival's sentences — the voice was there.
        Nothing draws the graph yet (owner: wary of "can draw the whole map").  Next: more meanings' edges; layer edges (Jamsend
         instantiates the App) derived from organ edges, not authored.
- **The keeper belongs in an A — the Gardener** (owner, same day): "I'd like to keep the entire process in A rather than random scripts
   that don't decode the Lines properly (see Text.svelte? obviously we should be standards compliant always?) … that all needs to hang
    off the Gardener, who uses the Land to present Organs nicely."  Today the map is kept by `wafts_keep.js` with two hosts (the
     floor script `scripts/wafts_everything.mjs`, and Lagoon.g's `everything` verb on the editor terminal), and BOTH parse a toc by
      hand — split on `,` then `:` (`wafts_parse`), not Text's `deL`/`deWaft`.  So a JSON-fallback line (what `enLine` writes when a
       value holds a comma), a tab-carried objectie or a blockquote body would be misread — the policy "no commas in a desc" exists only
        to protect that parser.  The plan: an `A:Gardener` stands on the land page; it reads Everything, the area Wafts and the Nexus
         with `deWaft` into a live C tree (Organs and Edges as particles), checks them as a move, writes the derived tocs by `enWaft`, and
          the Land presents Organs from its rows.  The script retires to `runner_ask everything` (verbs pass through the CLI), giving up
           a no-tab check.
- **The Gardener is a duty, taken up when ready** (owner, same day): "it'd be a role you took on when ready, a lot of hackers shall
   just be looking at code for something else, not wanting to be the main person|agent doing things canonically.  it may need a level
    of awakeness concept… and manage a derived set of information like all this code-bridging scene drawing we're talking about
     commissioning into being as a natural part of the hacker machine's operations."
    - so not a role stamped at boot (`runner` · `player` · `hacker` · `editor`): a hacker room is a reader by default, and one tab
       TAKES UP the Gardener — the canonical keeper of the derived map — the way the editor holds the write duty (`Verb_run` refuses
        a writing verb where writing is not the tab's duty).  One holder at a time; the rest read what it keeps.
    - **awakeness**: how much the Gardener does — asleep (holds nothing) · dozing (re-checks the map when a toc or a source changes,
       by the docindex push) · awake (derives and commissions: the Organ scenes, the code-bridging drawings, the tocs it writes).  §3.2
        (each level says which loop it wants) and `Emotion_todo.md` (the will drives the work) are its kin.
    - **what it keeps** is derived, never authored: Organs and Edges read off the hand-kept Wafts, every reference in prose resolved
       to the thing it names (NOTATION "References"), the scenes the Land draws.
- **The competing standards** (owner: "there are almost some competing standards amongst all these Waft we might keep a higher level
   of meaning on top of the code with").  Each maps the program a different way and names its parts differently:

   | map | what it lists | its parts are called | kept |
   |---|---|---|---|
   | `Waft:Ghost/Everything` + the area Wafts | where code lives — areas › Docs › main Points | areas (the wire, the swarm, the music …) | by hand |
   | the Grounds (`Ground:<Name>`) | what loads with what — `stands:` is a dependency graph already | Grounds (Wire, Swarm, Music …) | derived from Everything's tags |
   | `Waft:Credence` | every Book, grouped | Whats by subject | by hand |
   | `Waft:Ghost/Land/Nexus` | what leans on what — Organs and typed Edges | Organs | by hand |
   | `DocIndex` | the docs — four sections, 21 topics | topics, sections I–IV | by hand, markdown |
   | `Organs_todo` | each organ's trouble — debt, murk, dark | organs (rows by ghost family) | by hand, markdown |
   | a Ground's `Arrive:` rows, the Supervisor's `claim:` | what a page expects to be true, in sentences | watches | by hand in the Ground |

   Four of them name the program's parts (areas, Grounds, topics, organs) and none joins to another except by sharing a Doc path
    (`land_map.ts` joins Everything to DocIndex that way).  The higher level the owner wants is the **constellation of top-level
     limbs** — the bet, then I metaphysics · II the app foundation · III Jamsend · IV the visual end (DocIndex's sections, which the
      README tells as a story) — with every area, Ground, topic and Organ joined to one limb, and the Nexus's layer Whats being those
       limbs.  Open: which map becomes the one the others are derived from (the Gardener's to keep), and which stay hand-kept.
- **WHERE IT'S HEADING — the illustration and structure of the program's guts** (owner, same day): "the main thing Gardener should
   be able to do is look at each computation, and commission a runner to interrupt there.  it should also be able to target C**
    surrounding it to isolate certain occasions, since some code is visited thousands of times but only once with a certain something
     you want to actually see.  the Story of the code is sitting nearby, with its demonstrations pointing to parts of the code, showing
      them … a light impression of the code involved beside the Story's illustration (of the C** that most matter?) … a lot of
       Stuffmush rapid-growth tree genetics, but we talking about regions and classes and defs."
    - **a catch**, the Gardener's main act: a commission to a runner — at `Organ:X`'s `fn()`, WHEN the C** around the call matches a
       query (an arg, or what it holds: `w` holding `%Take:cross`) — to stop there and keep that ONE occasion: the matched C** as a snap,
        the caller chain, the step it fell in.  "Interrupt" in this paradigm is capture, not a frozen tab (a paused tab stops the House and
         every Book on it); a catch may also HOLD the run (a `%TheAWait`) while someone looks, and let it go.
    - **what exists for it:** `Electrode_coat()` already wraps every ghost method on an armed runner and sees its args and caller —
       the catch is one test inside that wrapper; Electrode's Hacky flavour keeps the caller across an await; a Book's `Exercise/` lists
        the code a Book touches (`Flow,of:<callee>,from:<caller>`), per Book not yet per step; Atlas keeps every doc's `%Map` (regions,
         classes, defs); Story keeps the C** of every step; Stuffmush grows a tree fast.
    - **what's missing:** the catch itself (`:catch fn --when=<query>` on Electrode, rows `%Caught` on the runner, read back like
       `:tapes`); Exercise per STEP, so a step's illustration knows its code; the light impression — the step's code drawn small from
        Atlas's Map (region › class › def, sized by how much of it ran) beside the step's C**; the Gardener to commission catches and keep
         what came back.
    - *First move when it's time:* `:catch` — one method, one query, the first N occasions kept, on a runner running a Book.
    - **✓ BUILT 2026-11-20 — the catch.**  `catch <fn> --when=<path> [--k=N]` (Electrode.g "the catch"; `--off` ends one or all).
       It coats that ONE method on every House (a Book's Grounds haunt its Run House with a bag of their own, so the top's coat
        never reached the code a Book runs — the first try saw 0 calls; a 250ms sweep re-coats while a commission stands).  The test
         runs inside the coat, synchronously, before the raw call: an arg that is a particle, or what it holds two levels down,
          must start the path (`w:Arrive/Take:press` — NOTATION's form, `k` the presence wildcard).  A hit keeps: which arg,
           the matched line, the matched node said two levels deep (Text's enLine), the caller chain (coated frames, else the JS
            stack's ghost-shaped names), the Book step (`AtheRadioArrive:3`) and any tape turn.  Rows:
             `w:Electrode/%Catch:<fn>,when,k,kept,seen` › `%Caught:<i>,from,arg,step,heard` (the said lines on `.c`).
       First real catch: `catch TheA_edge --when=w:Arrive/Take:press --k=3` during AtheRadioArrive kept 3 of 6 edges, each with
        A:Arrive's whole tape at that turn (A:Lone step 1 `why:arrived` · A:Waiting step 3 `why:the latest friend` · A:Late
         step 4).  Found on the way: in that Book the holder is A:Waiting/A:Lone/A:Late, not A:Radio, so `Radio_ran` never runs
          there — the catch said so (seen 0) before anyone had to read the Book.
    - **✓ BUILT 2026-11-20 — A:Gardener** (`Ghost/L/Gardener.g`, one verb `gardener`; Book:GardenerStaple, 6 steps, 10 oaths).
       The duty: `take [--awake=dozing|awake]` / `drop`, a `%Duty:Gardener,awake` row; asleep refuses everything, dozing reads,
        awake commissions.  The levels GATE the acts; scheduling by level (dozing re-reads on a docindex push) is the next rung, and
         one holder across tabs (a relay lease) is owed.  `map` reads Everything, the areas and the Nexus with `deWaft`, lands
          Organs and Edges as rows, and compares Docs and Points with `wafts_parse` toc by toc: today they agree everywhere (the
           script's skip of the derived Whats is by design — `DERIVED_WHATS` now exported so both skip them).  `sees --to=<pub>`
            (Land_ask) and `catch --to=<pub>` reach another tab.  The script still WRITES; retiring it behind the Gardener is next.
- *The first move as planned:* a hand-kept `Waft:Ghost/Land/Nexus` (or the owner's name) under Everything: one row per organ, keyed
   like Organs_todo's, and one row per edge between two of them (`as:between`, two ends, the relation, the meanings that cross it).
    Start with the edges /Radio's arrival crosses (App arrival → Radio; Presence → Arrive; Stoker → Arrive; A:Arrive → ArriveFace;
     AtheRadioArrive proves A:Arrive; Supervisor claims it).  `wafts_keep.js` taught the edge row (both ends exist); then TapesFace
      reads a compartment through its edges.  Open: whether Organs_todo's rows move INTO the Waft (the trouble lines riding on the
       organ node) or stay prose and point at it; whether the Supervisor's `claim:` watches become edges.

### 3.15 The frame — where a name is said from and where an IOing's rows land are one A
*Owner 2026-11-20:* "I think there's some tissue to connect between findable|look-up-able names in Atheory somewhere, relativity or so,
 and Sunpit.  IOing brings rows in... does it create an A to do its job?  have a really good think."
- **What /Radio's arrival shows (built 11-19/20, read 11-20).**  `RadioPage_reading()` is a Sunpit written by hand: one function that
   reads eight sources and lands one reading on A:Arrive's tape.  Every source is found by a different hand lookup — `w.o({Stoker})`
    (local), `top_House().c.humdinger`, `RadioPage_piers()`, `RadioPage_relay_open()`, `Swarm_station_world()` — none by `_A_near()`.
     And nothing wakes it by itself: each source TELLS it by hand (`Presence_take()` → `RadioPage_news()`, `Stoker_told()` → the same,
      `Radio_state()` → `RadioPage_news()` AND `RadioPage_heard_sound()` — one change told twice to two compartments).  On the far side,
       the Supervisor reads what the move decided through its OWN walker (`Ground_arrive_A()`, breadth-first, not `_A_near()`) plus a
        special case (`Ground_arrive_row()` looks "one A down when the A holds compartments").  So each relation is written three times —
         the read, the tell, and now the Nexus Edge (`Waft:Ghost/Land/Nexus` `as:tells`, `as:reads`).
- **The tissue: an A is a FRAME.**  The same A does three jobs that look separate:
   1. **vantage** — a name means something only FROM somewhere: R3 resolves the nearest A called it, counted from the asker (§3.7, §3.9).
       A Sunpit's `@`s resolve from its home.
   2. **landing** — an IOing's rows need a place that is theirs: a tape (`%TheAHeard`), a turn, a version, a view (Stuffica), an Aip
       (§3.10).  Rows landed anywhere else are just more clutter in someone's w.
   3. **time** — the tape is what makes an occasion replayable and catchable (§3.14's `:catch` keeps "the C** around the call" — inside a
       compartment that is simply the tape at that turn).
   That is the relativity: a reading is relative to a frame the way a name is, and the frame is the same A.
- **So does IOing create an A?  No — a QUESTION does, and its IOings are its senses.**  A:Arrive was stood because "is the page in yet"
   needed rows of its own (`%Arrived`, `%Alone`, `%Wake`, `%Take`), not because it reads eight things.  Many `S` reads feed one question;
    one question, one compartment.  An `S` homes to the nearest A|w|J enclosing its definition (§3.8, ruled) and lands there; it stands
     a compartment of its own only when what it lands is a decision that wants its own tape, turn and view.  Lean, to test.  (In the
      zoom ladder, Sunpit ⊂ J ⊂ A: a Sunpit becomes a J when it is given a question.)
- **And the reverse — a frame is a SOURCE others name.**  Presence is read by the arrival and, soon, by the dial and the pile: as a J its
   Sunpits are its API (§3.8) — "friends online" published once, each reader's `@Presence/%Pier` a subscription, where today each reader
    hand-reads and Presence hand-tells each.
- **The one move this predicts:** an `@` in an `S` is the read, the tell and the edge at once.  Resolved from the home frame (R3), it says
   where to read; inverted, it is the subscription the source must wake (the tell, generated — no `RadioPage_news()` call sites); and when
    it resolves OUTSIDE the home frame it is a Nexus Edge, derivable by the Gardener from code instead of hand-kept (§3.14).  The hand
     Nexus becomes the check on the derived one until they agree.
- *Small steps it gives, in order:*
   1. ✓ BUILT 2026-11-20.  `Ground_arrive_A()` is `_A_near(H, name, { house: H, every: true })` (kept inside that House, into every A
       held in an A); `Ground_arrive_row()` lost its one-A-down special case; Ground/Radio's six decided rows say `of:Arrive` (spine and
        who unchanged).  One resolver, not two.  Seen: a fresh headless newcomer on /Radio — all eight watches met or moot through it.
   2. ✓ BUILT 2026-11-20.  `TheA_named(A, name)` (Theory.g): the A called name nearest the compartment, and the read said once on its w as
       `%TheASees:<name>`.  `RadioPage_reading(B, aw)` names its sources from A:Arrive — `TheASees:Radio` (w:Radio: stoker, radio, lineup)
        and `TheASees:Clustation` (the live self, its friends, the station socket; `RadioPage_relay_open(A)` / `RadioPage_piers(A)` take
         it).  Still by hand: Presence (`top.c.presence_w` — a handle, not a name) and `top.c.humdinger`.  Seen live on /Radio.  So yes —
          **looking for "such" means the nearest A:such** (R3); the frame a name is said from decides which one.
   3. ⏸ NOT for the app as written (owner 2026-11-20): generated tells belong to a CLASS of execution environment — toys where the code is
       synthesized (stho, a Sunpit's `S`) and the edge can be generated with it.  Hand ghosts have versions (a .go swaps under a running
        tab), so a wake-list derived from one version's reads is a claim about that version only.  The observed `%TheASees` is the
         record; it does not wire anything.
   4. ✓ BUILT 2026-11-20 (the derive; the live leg owed).  Theory's `sees` verb says every compartment's `%TheASees` rows, each
       name resolved again from its frame, and the file each end came from (`TheA_doc_of`: the A's own method, else its move,
        else any method under its name, off Housing's `ghost_origin`).  Both live /Radio tabs answer: A:Arrive (RadioPage.g) reads
         A:Radio (RadioPage.g — inside one Organ, no Edge) and A:Clustation (no file).  `Gardener_sees_land()` turns that into
          `%Seen:<organ>,to,nexus:<as>|lacks` / `%Unhomed` / `%Unmapped`.  **The predicted first diff came out differently:** not
           "RadioPage → Clustation lacking", but **A:Clustation has no home** — Swarm.g and Radio.g each `oai` it, no method wears
            its name, so no Organ can be named for it.  Deciding its Organ (Swarm? a Station organ?) is the owner's naming call.
       The live leg — the Land page's Gardener asking a music page — waits on the derived Ground/Land carrying Gardener.g
        (`node scripts/wafts_everything.mjs`, no editor tab up; it rewrites grounds.gen.js, which reloads every tab).
   5. **The public namespace** (owner 2026-11-20: "some kind of big public `o %Pier:suchid` namespace system").  Read with this
       section, it is "a frame is a SOURCE others name" made literal: Presence publishes one row per friend (`%Pier:<pub>,here`)
        on a frame anyone finds by name, and a reader's `@Presence/%Pier:<pub>` replaces `Presence_here(pub)` — that read IS a
         `%TheASees:Presence` row, which the Gardener turns into an Edge (GardenerStaple step 4 swears exactly that shape: a frame
          reading Presence by name is an Edge the hand Nexus lacks — today's Nexus has only Presence → RadioPage `tells`).  So the
           namespace is the set of names resolvable from where you stand; "public" means a frame that publishes rows, not functions.
            First slice when it's time: A:Presence standing (it is a handle today, `top.c.presence_w`), its `%Seen` rows read by name.

## 4. Parked — moved out, with where
- **A Story's runs as a collection** → `Story_future.md` "Open / deferred".  Owner: "might be useful eventually but is Story_future."
- **A step pointing at part of attention, snapping a subset** (a whole snap still at regular intervals); **Story as a reader / a step
   as a Sunpit**; **a warnings|errors layer for StoryFu** (a cut, a spill, an ambiguous name, a hold run out — warned so Story sees
    them) → AtheoryStory_todo §2's table.  Owner: stays on the todo "until we can see it's really time to build it".
- **More debugger controls** → AtheoryStory_todo §6, built when a use asks.
- **The loopy shadow's name, `%InnerRun`'s retirement, AtheStoryCode's own Ground** → AtheoryStory_todo §0 (small).
- **Spheres beyond Trace/Regard, merge on the wire, the Believer, migrations** → Atheory_todo §0.0 "Vaguer".

## 5. Notes kept from the rounds

- **Glitch-freedom from the boundary — the diamond.**  A changes; B and C both read A; D reads B and C.  A naive push system can run D
   after B and before C — D sees the new B with the old C (a "glitch"), then runs again.  In rounds: round 1 A moves and the boundary
    lands its pulse on B and C; round 2 B and C move (neither sees the other) and the boundary lands both on D; round 3 D moves ONCE,
     seeing both new.  *Honest limit:* rounds are not a topological order — if D also reads A directly (A→D and A→B→D), D moves in
      round 2 off A and again in round 3 off B.  A Turn records what it ate, so it shows; the fix, when one is needed, is D summing
       over the run (`sum` on its synapse) or a lag.
- **Coarse versions over-wake** — a Sunpit on `@Pond/%Fish` wakes when the heron moves.  Lean: wake coarse, land fine (a Sunpit's
   find-or-create lands only real changes).  Figure it out when one over-wakes.
- **A reactive loop** (P reads @Q, Q reads @P) is handled by rounds and capped by `TheA_run`'s `most` — silently today; the cap is
   one of the malfunctions to warn (§4).

## 6. Open, for when a build needs them
- **DECISION A — which duty gets the `run` mark first** (owner 2026-11-02: "I don't know.  perhaps you can present it for me
   better").  The mark moves a compartment off the `think` loop onto pulses.  The first real one should be small, already
   pulse-shaped, and seen by a Book:
  | candidate | what moves | for | against |
  |---|---|---|---|
  | **Storica's step strip** | a click → a pulse on the strip's compartment; the views commit after the run | already Stuffica views; StoryFu's debugger hand is where clicks land wrongly today (the AtheStoryWalk bug was a click) | Storui still beside it; two Storys |
  | **the Desk's leash** | ready · step · red as pulses into A:Story | the Desk is the believed tree §3.5 named; the leash is already rows | the inner Story is legacy `think` code — the run would only carry the leash, not the steps |
  | **the Atime ring / a clock** | a timer's beat → `TheA_io` → a Host, as /Pondland does | proven shape (AthePondTape); costs nothing when idle | no user-facing gain |
  | **a verb** | `e:Verb` arrival → the owner's compartment, taped | §3.4's one arrival shape; verbs already enter through UItime | touches every `verbs_*` owner |
  *RULED 2026-11-02 (owner: "should be fine doing it in Storica"):* **Storica's step strip** first — the frontend→backend vector: a click is one arrival through the door, a pulse on the strip's compartment.  Was the lean — clicks are the IO Stuffica's "Out" movement is missing, and a click that lands on the right Story
   by pulse is exactly what addressing and identity were built for.
- **DECISION B — what a turf lease names** (§3.11).  Three shapes:
  1. **a compartment** (`seat:<Aip>/<w>`) — finest; a flock of editors can each hold one doc.  Many leases, many heartbeats.
  2. **an A subtree** (`seat:<Aip>`) — holding the A covers every w and A standing in it unless something deeper is leased (nested,
     like R3).  Fewer leases; matches "authorisation at the door" — a Grant names an A (`%Grant:Music` ≈ the Music A).
  3. **a wormhole path** (`seat:wormhole/<path>`) — what FSA writes need, independent of the A tree.
  *Lean:* **2, with 3 as the disk's own case** — the door checks the nearest leased A above the target; files keep path leases since
   the disk is not an A tree.  A relay-held lease is enough until the crew signs (then the Captain signs the lease).
- **An A inside a w** (owner 2026-11-02, §2): what it means for the walk, the address (`A/w/A/w`) and R3.
- **What a stand-time `@name` binding listens to** — the House keeping a tree version (bumped on A stand/drop), one integer compare
   per use?
- **Three ways to say "not done yet"** — a req (ttlilt, needs_work), a Sunpit (wakes on change), a `%TheAWait` (holds for an answer).
   A Sunpit as an eternal req is the test of whether they collapse to one.

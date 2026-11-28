# Coding guide — the non-obvious mechanics

Things that bite because they look like something they're not. Read this before touching the belief
loop, `req`/`ttlilt`, the compile pipeline, or anything a Story snaps. The deep reference is
`Hovercraft.design.md`; this is the "what surprised us" layer on top, grown one lesson at a time.

## Wake ≠ Hold  (the one that bites most)

Two primitives look interchangeable and do **opposite** things:

- **Wake** — `feebly_ponder()`, `i_elvisto(w, 'think')`, a bare `bump_version()`. Means "run the
  loop again soon." It SCHEDULES a tick. It does **not** stop the loop going quiescent.
- **Hold** — a **ttlilt** (`i_req_ttlilt(req, secs, {...})`) on a live req. Means "the loop is NOT settled
  yet." It **prevents** Story from snapping until it clears.

**What Story actually reads.**  Its `poll_step` (StoryFu.g) snaps when the House has been quiet for
`quiesce_snap_time` (no think since), its todo is empty, nothing set `leave_running`, and **no ttlilt is
live** — that is the whole list.  An **unfinished `req`** is not on it: `needs_work` halts descent within a
pass, and it holds the snap only for as long as something keeps WAKING the loop (each wake resets the quiet
clock).  On its own it bows out, the loop goes quiet, and Story snaps with the req un-`ok` sitting IN the
snap — the tell to look for.
> 2026-11-09 (MusuRaStream, red at every step since September, identically every run): `req:crossing`
> held "until the boundary chunk arrives" by leaving itself un-ok.  Nothing woke the loop, so the step
> settled two rounds in and the snap showed `req:crossing,eternal` without `ok`; the transcoded chunk
> landed a step late and the head crossed on a drop.  This guide said an unfinished req holds — it
> doesn't.  Fix: `MusuRaStream_hold_boundary` — a one-shot gate req carrying a ttlilt, armed in the beat
> that sent the ask (the cause), waking the next pass itself while it waits (the wire and the transcode
> are pass-driven), finishing+dropping the moment the chunk lands (no fixture footprint).  Same shape as
> `MusuHeist_hold_for_a_pass`.  0 of 4 runs crossed → 3 of 3.

A pending async operation that must show up in the snap needs a **HOLD**, not just a WAKE. A wake
only ensures the work eventually runs — Story can still snap *before* it does.

**Why it hides:** interactively (no Story running) a wake is enough — the work runs, you see it. The
bug only appears under a Story run (which snaps at quiescence) and only when the work is slow enough
to lose the race. So it reads as a "flaky test," not a "missing hold." A slow compile or a cold read
widens the window and tips a ~50/50 race to mostly-fail.

**The fix shape:** arm the hold **synchronously, at the cause** — never in a later gate you reach via
a wake.
> 2026-07-01 (HohoTiles "didn't take the text manipulation"): `req_text_mutated`'s machine/test path
> set `dock.c.compile_ready = true` (a plain `.c` flag) + `feebly_ponder()`, and left the real re-arm
> of `req:compile` to a next-tick gate. Both are wakes — so Story could quiesce and snap in the gap,
> capturing the *stale* compile output (and its stale downstream Rundown rerun). The edit itself had
> applied fine; only the re-run raced. Fix: re-arm `req:compile` (`delete sc.finished`/`sc.firing` +
> `reqyoncile`) right there in `req_text_mutated`, so its `needs_work` holds the snap from the same
> pass. Flaky (ok_pct flip-flopping 0.33/0.89) → robustly green (4/4).

## ttlilt rules  (the hold with a timeout)

- A ttlilt is a **one-shot snap-timing advisor** — "don't snap for ~N seconds." Re-arming is a no-op;
  it does not re-fire a think. It is NOT a keep-alive. (memory: ttlilt-not-a-keepalive)
- A ttlilt must ride a `req` that **FINISHES** — finishing is the done-signal (hygiene drops ttlilts
  of finished reqs). Can't-finish host → `req/req/ttlilt` (a finishing child holds it). Finish-
  elsewhere → **DRIVE the host**, don't bridge with a bare ttlilt. (memory: ttlilt-rides-finishing-req)
- Prefer DRIVING a req to unfinished (`delete sc.finished` + `reqyoncile`) over a timeout bridge when
  the req's own work keeps the loop busy (a compile that writes, a run that lands) — that is a hold by
  wakes.  When it would only WAIT for something to arrive, give it a ttlilt: waiting makes no wakes.
- A ttlilt holds; it does not wake.  If the thing you are waiting for is pass-driven (a pump that only
  moves when the House thinks), the holder must wake the next pass itself while it waits.
- Bound it generously and let running out be the failure: a step that ended on its ttlilt reports
  `timeout:<of_w>/<req>` naming the wait(s) that ran out (runner_sweep prints `⏱ timeout step 4(VytoMemo/memo_wait)`; a bare `1` is
  leave_running) — read that as a starve, not a green.  Measured 2026-11-29: zero across 53 Musu+Hoho Books — a new one is news.

## timesup  (a ttlilt plus a decider — 2026-11-28, AtheoryNexus_todo F)

- `H.i_req_timesup(req, secs, 'Method')` arms `req/%timesup:Method,fire_in:secs`.  It **holds** exactly as a ttlilt does, and when
  it comes due the House posts the req a letter (`e:timesup`) whose turn calls `this.Method(req, row)`.  That method **decides**:
  finish (or drop) the req, re-arm (call `i_req_timesup` again — the same method REPLACES the row), or leave it (the row stays
  `fired:1` in the snap with the req un-finished — a visible tell).  A step that ends on a timesup's decision is NOT a timeout.
- Satisfied first — the req finishes — and `finish()` drops the timesup: its method never runs.
- A method that returns **`false`** says *nothing happened* — `e_timesup` then wakes nobody for it.  Anything else (including
  `undefined`) is a decision, and the House wakes unthrottled (`ponder_now`) so Story can't snap before the think that reads it.
- `expecting(w, name, secs, fn, 'Method')` — the optional fifth argument makes its hold a timesup.  Without it, the old ttlilt.
- **Waiting for a truth: never a sleep loop.**  `await this.TheA_until(w, 'name', secs, () => …)` (Theory.g) — a req with a LOOK
  timesup every 0.2s and a DEADLINE; true or false like the old loop, but the wait is rows (`:letters`, the data graph's fuse).  For a
  wait that decides by method instead, `TheA_watch(w, name, secs, truth_fn, 'Method')`.  One name per concurrent wait.
- Unlike a ttlilt, a timesup **wakes** — it is the hold and its own wake in one row.  Prefer it to `setTimeout`→`feebly_ponder`.
- **Async work re-enters the worker only as a letter.**  `reqyoncile(req, …)` (what `expecting()` calls on settle) does not finish
  the req where it stands: it posts `e:reqyonciliation` aimed at the req, which runs in the House's own turn, then thinks.  So a
  settle is never "direct" — a turn and a think always follow it.

## The compile → rerun chain  (worked example of an all-holds path)

edit → `Lang_texting` → `req:text_mutated` re-arms `req:compile` → `Lang_compile_dock` (gen write,
ttlilt held til written) → `e_Lies_compiled` un-finishes the sibling `req:Codebit` → Codebit finishes
with the new dige → `req:Rundown` computes a new *moment* → `req:BlatDo` fires the run and holds a
ttlilt → run lands → `req_run_method` drives Rundown → records `%ran` → BlatDo reaped. **Every link
holds the snap** (a ttlilt, or an unfinished req whose own work keeps waking the loop), so the snap
can never catch a half-done state. A missing hold anywhere in the chain = a race.

## Verify a timing fix by RE-RUNNING, not once

A race is invisible in a single green run. Run the Book several times — a race shows as different
diges / a flip-flopping `ok_pct`. **Robustly green across N runs is the gate**, not one pass. Always
via the live runner (`scripts/runner_ask.mjs`), never headless `Story_cli` (false greens).

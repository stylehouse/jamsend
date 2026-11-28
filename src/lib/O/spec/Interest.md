# Interest — the Lang↔Lies attention channel

> **The attention layer — one of three docs.** A Waft is an *indifferent medium* in which
> you expect Whats, Docs and Points (the medium itself is now documented atop `Waft.svelte`;
> the old `Waft_spec.md` is gutted to a pointer). Three docs *act* on that medium:
> **this** = the Lang↔Lies attention *channel*; **`Keeping_spec.md`** = its persistence
> (focus / cursor / open-set resume from `Waft:Keep`, `Lies_keep_*`); **`Lies_attention_todo.md`** (né `Lies_handover.md` (gone — last in git at `5f8cede56`), which took over from
> `history/Lang_handover.md`) = the editor surface the Interest's cursor points into; `LiesLang_todo.md` maps the whole machine. The "Rejoin the stack frame" and
> "Per-(Interest, Waft) cursor-memory" TODOs below are the resume half the Keep now backs.
>
> **Live decks are `Trail` + `Aside`.** `Aside` (stance `%aside`, the persisted daily
> scratch `Waft:Aside/<YMD>`) is the off-Trail exploration deck and walks like a Trail
> (full NaviCado, takes the stage, armed LE). **`Sidetrack` is dead code awaiting deletion** —
> its `↳` button is gone and nothing stamps `tentative`, so `e_Lang_sprout_sidetrack`,
> `interest_sprout_sidetrack`, `e_Lies_open_sidetrack` and the `tentative→Sidetrack` election
> all linger with no UI entry. Read any surviving "Sidetrack" below as "Aside" for the live
> system; the "Per-deck Sidetrack LEs" TODO is really the **Aside** deck-LE work.

The `%Interest` cluster + Lang↔Lies `waft_roster` channel is graduated into the real `w:Lies`/`w:Lang`
 and verified live. **Interests are attention channels: the IDE escalates state *through* them.** This
  doc merges the three former Interest handovers (graduation, the real-channel reshape, the surprise
   popover) into one: **foundation → the real channel end-to-end → the implemented items & phases →
    the popover/havoc surface → gotchas → FUTURE → TODO**.

Interest is the **UItime expression** of the `%subscribe` wire (`Wire_spec.md`); Editron is its Atime
 sibling — they share the subscribe/wake vocabulary, not a merge. The general push-dual-of-pull
  destination is **Hovercraft §7 (Subscriptions)**: one `%subscribe{target,on,wake}` primitive unifying
   Stuffing / watched / `%Good/%subscribe`.

## 1. Foundation (done, verified live)

- Reducers live in **`Interest.svelte`** (`interest_*` House methods) — pure logic over plain C,
   unchanged by the graduation; they are what `interest_reconcile` / `interest_foreground` /
    `interest_sprout_sidetrack` run.
- **Real subscription:** `Lang()` holds an eternal `req:waft_roster`, reconciles `req.c.roster` into
   `Languinio`, subscribes via `e_Lies_subscribe_waft_roster`; `Lies_waft_roster_pump` re-pushes when
    `interest_roster_sig` moves.
- The editing checkout is **unified onto the foreground Trail** in `Lang_set_interest` (non-destructive;
   found by `c.LE`). Editing works through it.
- **`HohoSurprise` Book** (`wormhole/Story/HohoSurprise/`, 11 Preps) is the sole regression gate; the
   `Interesting`/`InterLies`/`InterLang` stand-ins were retired 2026-06-17.

## 2. The real channel, end to end

- **Lang** (`Lang.svelte`): `Lang_plan` seeds `w/{Languinio:1}`. On every tick it holds the eternal
   `req:waft_roster`, whose do_fn calls `interest_reconcile(languinio, req.c.roster)`, and on first run
    hands the req to Lies via `i_elvisto('Lies/Lies','Lies_subscribe_waft_roster',{req})`.
- **Lies** (`Lies.svelte`): `e_Lies_subscribe_waft_roster` stashes the req in `w.c._waft_subs` and
   pushes once; `Lies_waft_roster_pump` (called each tick) re-pushes when `interest_roster_sig` moves.
- **Foreground** is NOT a standalone call on the real wire — it is a side effect of the editing
   checkout: `req_understanding` re-arms on cursor-src change and calls `Lang_set_interest`, which locks
    the foreground Trail and sets `ActiveInterest`. So "foreground a giver" == "land the cursor on that
     giver's Point".

Real Waft **stances** (input to `interest_stance_of`):
- giver / `active` (→ Trail): a plain opened Waft, or `Lies_spawn_look_waft` + `sc.active`.
- taker / `takes` (→ Ting, presence:always): `Lies_spawn_ting_waft`.
- lister / `lists` (→ GhostList): the GhostList singleton Waft.
- aside / `aside` (→ Aside): the persisted daily scratch `Waft:Aside/<YMD>` (`Lies_spawn_aside_waft`) — the live off-Trail deck.
- ~~tentative (→ Sidetrack)~~: **dormant** — a Waft opened by a sidetrack request; no UI stamps it now (the `↳` is gone).

**The Crux — resolved.** The real wire emits the full Interest family (Ting/Trail/GhostList +
 `ActiveInterest`) and `interest_reconcile` mints it correctly. An old `HohoNets/001.snap` carrying a
  single `{Interest:in_Doc}` was just stale (pre-Trail-unification); HohoNets/HohoFlush expected snaps
   want re-recording (the improvement, not a regression).

## 3. Implemented items & phases (all 2026-06-17, verified live; human re-records snaps)

**Item 1 — multi-giver foreground arbitration + the InterestStrip switcher.** On checkout,
 `Lang_set_interest` binds the giver-Trail whose Waft matches `waft_key_of(armed)` — each giver
  foregrounds its OWN Trail. It moves the single LE off any other Trail (exactly one bears `c.LE` =
   foreground), demotes the giver you left to `state:pending`, records the foreground on
    `ActiveInterest.waft`. `e_Lang_foreground({kind,waft})` is the switcher click: heavy kinds
     (Trail|Aside) set `ActiveInterest` eagerly then route to Lies `foreground_waft` to re-checkout;
      light kinds (GhostList) are a pure lens swap. `InterestStrip.svelte` (atop the MiniMap, mounted in
       `DocMinimap`) shows one button per **presence:active** Interest, highlights `ActiveInterest`, `×`
        dismisses (drops the Lies Waft → gone). Light kinds lock/mount their lens but do **NOT** become
         `ActiveInterest` — only Trail|Aside take the stage and drive the canonical cursor
          (the foreground rule). Add-Interest dropdown still unbuilt.

**Item 3 — Sidetrack origination — SUPERSEDED by Aside, now dead code.** The reverse-arrow drivers
 (`e_Lang_sprout_sidetrack` / `e_Lies_open_sidetrack`, minting a throwaway in-memory `tentative` Waft
  bound back by `%from`) were built and then displaced by `Aside`, which fills the same off-Trail role
   but **persists** instead of grafting home. The live reverse arrow is the **GhostList smart-click**
    throwing a Doc into today's `Waft:Aside/<YMD>` (`Lies_spawn_aside_waft`, §TODO below). The Sidetrack
     drivers + `interest_sprout_sidetrack` + the `tentative` save-exemption remain as **dead code to delete**.

**Phase A — dual-LE crossfade (the headliner).** *Was:* exactly one Understanding `w/{LE:1}`;
 foreground-switching re-armed it onto the new target and **discarded the previous working clone** (the
  in-flight `class:focus` edit vanished on switch and was lost on switching back). *Now:* the LE is
   **per-Interest** — each open giver carries its own `w/{LE:<waft_key>}` (keyed by the giver Waft so
    several coexist; parented under `w`, outside any `replace()`, so it survives checkouts), held on its
     Interest's `c.LE`. The foreground LE resolves via `%ActiveInterest`, not a singleton. Switching
      foreground **reuses the giver's preserved `Seem:working` clone** instead of re-pulling.
 Mechanism — **two-level arm gate:** `req.c.armed_src` gates "did the cursor move"; the per-LE
  `LE.sc.target` gates "does *this* LE need arming". On a switch, `req_understanding` calls
   `Lang_set_interest(w, want)` and **arms only if `LE.sc.target !== want`** — so switching back to an
    already-edited giver skips `LE_arm`/`LE_pull` and the working clone (with its drift) survives.
 Code map (all `Lang.svelte` unless noted):
  - `Lang_plan`: the singleton `w/{LE:1}` + `place` **removed**; workon no longer carries `LE`.
  - `Lang_active_interest(languinio)` / `Lang_active_LE(languinio)`: the foreground resolvers everything
     reads through. `active_LE` falls back to `languinio.c.active_LE` (so a light/LE-less foreground —
      GhostList, or a clone-less Sidetrack — leaves the last Trail's LE driving).
  - `Lang_set_interest(w, armed)`: **signature changed** (no LE param; returns the LE). Get-or-creates
     `interest.c.LE = w.oai({LE: waft_key})`; does NOT strip other Trails' `c.LE`; only demotes the ones
      we left `locked`→`pending`; sets `languinio.c.active_LE` + `bump_version()`. Now sync.
  - `req_understanding` / `req_workon`: drive `Lang_active_LE`, guarded for "nothing foregrounded yet".
  - `e_Lies_waft_mutated`: iterates **all** per-Interest LEs (`w.o({LE:1})` wildcards over them) and
     stales each whose target is in the mutated Waft.
  - Readers → active resolution: `LangGraft.svelte`, `Lang_Map_report`, `NaviCado.svelte` &
     `DocMinimap.svelte` LE derives (`$derived.by` on `languinio.vers`). `LE_for()` (`LangHold.svelte`, was `LiesEnd`):
      bare/`'Interest'` reason returns the active LE; named reasons (Undertaking) unchanged.
  - **Close → gone regression fixed Lang-side:** a giver whose Waft left the roster has its per-Interest
     LE retired (drop the clone + `c.LE`) so reconcile's gone-loop (which spares any `c.LE`-bearing
      Interest) marks it `gone`. Mid-bind and still-open demoted givers are spared.
 **Untouched on purpose:** the `Interest.svelte` reducers and `LE_arm/LE_pull/LE_push/Seem` mechanics.

**Phase B — lenses (item 4) — REFRAMED.** The handover premise (mount lenses Lang-side in the MiniMap,
 `ui/InterestLens.svelte`) was wrong, confirmed live (the Ting cloud in the minimap was "cool but not
  what I wanted"; the GhostList stub read "data pending" forever). The owner's model: **lenses live on the
   LIES side with their Wafts; the Lang side only switches them (InterestStrip).** `InterestLens` was
    reverted/deleted. What shipped instead: `Lies_order_wafts(w)` — the ambient taker **Ting sinks to the
     bottom** of the Waft list (`w.place({Waft:1}, sorted)`, identity no-op when ordered) so a giver and
      its Ting read top-then-bottom in one viewport.

**Phase C — polish.** Distinct doc per giver (`Interestily`→`Peeroleum.g`, `Interestily2`→
 `PeerTesting.g`, so foregrounding Interestily2 visibly switches the active dock). Drop-a-gone-Interest
  one step later (the ghost row), Lang-side and **gated on a roster EPOCH, not do_fn invocation** (the
   do_fn re-drives every settle tick with the same roster; bump `languinio.c.roster_epoch` only on a real
    push, stamp `it.c.gone_epoch ??= epoch` on freshly-gone rows, drop a row whose `gone_epoch < epoch`).
     All off-snap (`.c`).

**Determinism — the remaining blocker for a byte-stable gate.** Fixed: the pure key-value timestamps
 (`Good/known…at`, `Waft…seeded`, `Funkcion…walked_at`, `Doc…noticed_at`) are munged via central
  `story_matching`. **Still non-deterministic** (mainkey-VALUE timestamps, can't mung via `these_sc`):
   the **Ting waft name** `Ting/YYYY-MM-DD/HHMMSS` (recommend teaching `Lies_spawn_ting_waft` a fixed
    name under the Story runner for real Ting coverage), and `want=<ts>` rows + `time,compile`/`Change`
     durations (tolerated re-record noise; deferred to a future general Story revamp for timing/intent
      noise — see [[story-step-lines-drive-steps]]).

## 4. The surprise_read popover & havoc — the first attention-channel inhabitant

The through-line: a surprise_read (external edit conflict on an open Doc) **pops out of the Interest
 channel** — the giver Trail that owns the Doc is the natural place for the IDE to escalate "something
  big wants your attention." The Doc/`%Good` is *acquired separately* from the Interest (Good under
   `req:Store`, Interest is a Lang-side roster row) — but the *attention escalation* belongs to the
    Interest. The popover is the first inhabitant of the pattern the metromap later generalises.

**Done — the foundation (keep it):**
- **Backend stash** — `req_LiesStore_writeCarefully` stamps `good/%surprise_read` on an external-edit
   conflict: `sr.sc.text` (mine, on-snap), `sr.sc.dige`, `sr.sc.disk_dige` (theirs'), `sr.c.disk_text`
    (theirs, off-snap, re-fetched on reload).
- **Resume legs** (`Lies.svelte`): `e_Lies_surprise_keep_mine` (`LiesStore_write(sr.sc.text)`, drop
   stash; Phase 1 re-stamps `/known` so the next auto-save sees no divergence); `e_Lies_surprise_take_theirs`
    (drop stash, `delete good.c.content`, re-land disk text in the open editor).
- **Inline UI** — `ui/DocRow.svelte` conflict row (⚠ + keep/take + diff toggle); `ui/DocDiff.svelte` is
   a plain DMP line diff (theirs→mine), deliberately NOT `H.compute_diff` (that's snap/peel-normalised; a
    Doc is opaque source). The inline row is the fallback/proof.
- **Auto-pull when there's no local divergence:** on pull-before-push, if disk diverged but the buffer
   still equals the baseline (`dige === base_dige`, no local edits), pull theirs silently instead of
    stamping a surprise_read. The popover is raised only when there ARE local edits. (Fires on a *save*;
     a standalone disk-refresh poll would be the fuller version — still a Doc-only exception vs the §7
      general push.)

**Built — the popover:**
- `ui/SurprisePopover.svelte` scans `w:Lies/req:Store` Goods for the first `good/%surprise_read` (reaches
   w:Lies via `H.ave`'s `%examining.c.w`, the seam Liesui uses, so it stays live without a parent
    re-render). Renders a Storui-flavour `Vexpandy popup={true}` (position:fixed, top of viewport, z-index
     500 — FaceSucker wasn't needed): ⚠ + path, keep/take, and an **escalate** ("go to Lies ↓") that fires
      `Dock_open` then, after a 50ms layout settle, scrolls to **that doc's `DocRow`** (`.ls-doc-hdr[data-
       doc-path]`, the Liesui sub-element) via `scrollIntoView` — tightened off the whole-`scroll_to_house(H)`
        target, which stays the fallback when the row isn't mounted. Esc dismisses; resolving the conflict
         clears `good/%surprise_read` so the popover closes. No × kill.
- Mounted from `ui/InterestStrip.svelte`, rendered unconditionally with its own gate (pops regardless of
   whether any Interest caps show).
- The reseat chain is the bomb — break any link and the open editor stops updating, no error.
    %Good → LiesStore_drain_good_now() → e:dock_content → Lang_open_dock()
      req:Languish never finishes (eternal req:text_mutated) — never recreated
        so e_Lang_dock_content() must MANUALLY bump Text%disk_rev
          → Langui disk-reload $effect → minimal-diff dispatch (diff_to_changes, so cursor|folds|scroll map through)
- **Floating UI off the minimap MUST portal a single node** — `.lte-mm-host` (overflow:hidden) + `.lmm`
   (backdrop-filter) are containing blocks that clip/anchor `position:fixed`; portaling two Svelte-owned
    nodes corrupts the strip/minimap DOM.
- `examining.sc.active_path` is **DEAD** — active-doc truth is `H.Awo('Lang').c.active_dock_path`.

**Havoc — the drum-machine (dev test-triggers).** A **limb** is authored as content: a `%havoc`
 particle (`{havoc:<kind>}` + optional `emoji`/`hint`) dropped anywhere in a Waft tree.
  `Waft.svelte`/`waftitem` renders it inline as a strike pad (💥 + kind). The particle is pure config;
   behaviour lives in `Lies/HAVOC_LIMBS` (`kind → {run(H,w)}`), and `e_Lies_strike{kind}` runs it + wakes
    a tick. Add a limb = add a `HAVOC_LIMBS` entry. First limb `surprise_read` →
     `Lies_fabricate_surprise_on(w, path)` on the active doc. Havoc = config particle + code behaviour;
      the snap-vocab gate is parked so unknown mainkeys snap fine. See [[ballistics-drum-pad]].
- **Self-arming limbs — PARKED (known race; deprioritized).** A pad authored with `arm:1` strikes itself
   when its `What**` is looked at (`Lies_arm_engaged` climbs `src → containing What`, edge-triggers on
    `examining.c.engaged_what`, called from `Lies_i_Spotlight`). The race: firing synchronously in the
     Spotlight races the cold dock open (same cursor move opens the dock over later `req:Store` ticks), so
      `surprise_read` can fire before the `%Good` has content and silently no-op with no retry. **Run-level
       fix (deferred):** host the armed limb in the **Funkcion pump** — `req:Store` Phase 2b, after dock
        reads land, re-running every tick so it self-gates on readiness and retries; `maz`-leveled
         sequencing of those = the drum machine. See [[ballistics-drum-pad]], [[nested-req-needs-cup-stamped]].

## 5. Gotchas & code map

**Gotchas (durable):**
- **`o({k:1})` wildcards on value** — numeric `1` matches ANY value for key `k` (`n_matches_kv`). Use
   `o(exactly({k:1}))` for a literal `1`; audit every `o({key:1})` reader when promoting a value-1
    particle to a typed value. See [[o-query-wildcards-on-1]].
- **Source files round-trip through the app codec** — template-literal separators get NUL-normalized
   (`${a} ${b}` → `${a}\0${b}`), so `Edit` matches fail on those lines; anchor on NUL-free code.
- **`grep` is a wrapper** (ugrep `--ignore-files`) that silently skips ignored/binary files — use
   `command grep -a` for reliable source search. See [[grep-binary-spec-docs]].
- **svelte-check noise** — pervasive `Property X does not exist on type 'House'` is the dynamic `eatfunc`
   typing; scan for OTHER error kinds only.
- Don't hand-edit `step,dige:` / `TimeSpool` lines — the runner owns them ([[story-step-lines-drive-steps]]).
   Two agents share this tree — commit in passes, never blanket `commit -a`.

**Where the real-channel hooks live:** `e_Lang_foreground` / `e_Lang_sprout_sidetrack` (Lang.svelte);
 `e_Lies_foreground_waft` / `e_Lies_open_sidetrack` / `e_Lies_close_Waft` (Lies.svelte); `interest_*`
  reducers (Interest.svelte); switcher `ui/InterestStrip.svelte` (mounted in `ui/DocMinimap.svelte`).
   Per-Interest LE: `Lang_active_interest` / `Lang_active_LE` (Lang.svelte) are the foreground resolvers
    everything reads through; `Lang_set_interest` owns each giver's `c.LE`; `LE_for()` (LiesHold, was LiesEnd) returns
     the active LE for the bare reason. Gate Book: `wormhole/Story/HohoSurprise/` (11 Preps + `step=`
      lines; fixtures Interestily→Peeroleum.g, Interestily2→PeerTesting.g). Elvis names must match
       handlers verbatim ([[elvis-handler-name-verbatim]]).

## FUTURE

The beyond-reasonable picture — held in view, not scheduled.

- **The metromap.** A tiny **animated SVG metromap** of the two layers of Interest/Point working: (1)
   Interestily sprouts the activeWhat via an *obscured network*, then (2) the activeWhat sprouts its Points.
    Nodes carry **"elsewheres" that fold away** like a real folded metromap; the creased **horizon edges
     stay faintly readable behind the words**. Dismissal lives in `PeelInput`, no `×`. It extends the
      InterestStrip switcher from a button strip toward a spatial channel map. When revisited, evaluate
       **Svelvet** (github.com/open-source-labs/Svelvet) as the node/edge substrate before hand-rolling the SVG.
        **Gated behind really good cursoring** — first the ability to compose *a bunch of views* of a body
         of code (less noise, more pictures) for a later exploration/exposition; the metromap is that
          view-making capability turned on Interest/Point itself, so it waits on the cursoring landing.
- **The lens "generalissimo" — UI-pluggability.** Host the *meaning* of an Interest (at Lang or wherever),
   used only if something wants it, driven by `sc.lens`; Lies grows full UIs that strip back to the
    "unillusioned Waft", and via an Interest a thing offers a *tiny* UI. Generalize the lens into a placement
     router — an Interest declares which slot + which tiny UI; revive `InterestLens` as a multi-slot host. Per-
      kind menus, a "DJ mixer for spraying notes around": GhostList = recent ghosts + a search whose placeholders
       are **prefix boxes** for the context (`[Ghost/][N/][ ]`); Ting = a time-trail sorted into strata; a
        Pantheate run controller as an embeddable widget. The chip's controls land here too: a double-click on an
         Interest cap opens a per-Interest **PeelInput**-based menu where dismiss/rename live, retiring the strip's
          bespoke inline `.isx-x` × ("dismissal lives in PeelInput, no ×"). *Low motivation — reads as a UI-nester
           whose need isn't proven; don't start it on the metromap's behalf.*
- **Loose fancies.** Fold-into-chunks (auto-cluster a method's *internals* into ~3 chunks — a peer of StemHive
   stem clustering, but inside a body); "scribbles" (an annotation/marginalia layer over the doc).

## TODO

- **Escalate target tightened — DONE.** The surprise_read popover's "go to Lies ↓" now `scrollIntoView`s the
   conflicted doc's `DocRow` (`.ls-doc-hdr[data-doc-path]`) instead of the whole Lies House (which stays the
    fallback). The other half of the old "Popover follow-ups" line — moving the strip's `×` into `PeelInput` —
     was **dropped**: it's a fragment of the FUTURE lens-menu (a compact 10px chip can't host PeelInput's
      orb→irow→del without hiding a one-click dismiss behind a menu), folded into that bullet above.
- **GhostList click → one smart action — DONE.** A click is `e_Lies_ghost_pick{path}` (Lies, which owns the
   Waft knowledge):
   - **Already open on a giver Trail** → jump there and land on **that Doc's What** (a follow-up `Lies_want` on
      the found Doc wins over Lies_foreground_waft's land-on-first), so a re-click continues where that ghost
       lives. The scan counts a **real home only** — `active` givers and the `aside` daily scratch — skipping the
        GhostList's own lister Waft (it indexes every ghost as a `%Doc`, so it would always self-match) and taker/
         tentative Wafts.
   - **Not open anywhere** → thrown into today's **persisted `Waft:Aside/<YMD>`** (see below) as a fresh "moment"
      `%What` carrying `%FromWhat` — a loose `Waft:<key>/<mainkey>:<value>` locator of what we were looking at,
       matchable by mainkey+value (the "stringy cheese", deliberately NOT a hard C ref) — with the ghost `%Doc`
        inside it; the Waft is marked `active` and
        the cursor lands on the new What so the ghost opens off the Trail. (The earlier `Dock_open`/↳-badge split
         and its StemHive `onalt` were dropped; StemHive is back to baseline.)
- **`Aside` is now its own Interest kind — DONE.** Kinds are *elected by a stance mark on the Waft*
   (`interest_stance_of`: `takes`→Ting, `lists`→GhostList, **`aside`→Aside**, else→Trail; the dead
    `tentative`→Sidetrack arm still resolves but nothing stamps it);
    the kind is read off that, never self-declared. `Lies_spawn_aside_waft` now stamps `%aside` so the daily
     scratch Waft *knows itself* — its own warm-amber cap style (`isx-aside`), a `🗒` label, and a clean place to
      hang Aside-specific behaviour later — instead of masquerading as an undifferentiated Trail. It still walks
       like a Trail (`interest_cursor_for` + `interest_foreground` treat Aside as a Trail: NaviCado lens, takes
        the stage, armed LE) and still **persists** (`Lies_waft_save` exempts only `takes`/`tentative`, like the
         GhostList's `lists`). The smart-click "already open" scan now counts both `active` givers **and** `aside`,
          so re-throwing a ghost continues into today's Aside. *Throw-away for now, not permanent — but persists
           across reload (that was the point); could become permanent the way anything can.* *Open:* who garbage-
            collects stale days; the tidy in-Trail home (`Trail/Aside-<YMD>`) still waits on Waft-rename caretaking.
- **InterestStrip: bare × / ↳ gone, Interest inspector landed — DONE.** Dropped the per-cap `×` (dropping a
   Lies/Waft with no confirm was far too drastic) and the `↳` sprout button. Tapping a cap now: if it isn't the
    foreground, foregrounds it; if it already IS, opens its **inspector** — the open|edit step *just beyond*
     foregrounding. Crucial framing: the inspector manages the **Interest itself (the grapple), not its Waft
      content (the gripped)** — content stays the editor/NaviCado's job. It shows the Interest's own properties:
       a **hyperlink to its Waft** (`waft` — re-foregrounds/re-lands), its **posture** (`from` = the anchor it flew
        off, `state`/foreground vs background), `lens`, `presence`, `in_Doc`, and a **two-step confirm dismiss**
         (the safe replacement for ×; GhostList exempt — it's the singleton index). *Growth direction, footed in
          the panel:* an Interest **is a channel** (§4 "Interests are attention channels"), so "what it can
           tell · be-told" — escalations like surprise_read already pop out of it — is what the inspector grows to
            surface/drive. Lens-pick and Waft-rename land here too once rename-caretaking exists.
- **Sprout auto-foregrounds — DONE.** The InterestStrip's `↳` now *goes there*: a sprout marks
   `it.c.foreground_on_bind` (c-side, one-shot, off-snap) and `interest_reconcile` foregrounds the Sidetrack the
    moment it binds to its Waft. Also fixed a reactivity bug behind it — the in-place (Sidetrack/light)
     `interest_foreground` raw-assigned `it.sc.state='locked'` without bumping `languinio`, so the snap showed
      `locked` but the live cap tooltip stayed `pending`; it now `lang.bump_version()`s like the Trail path.
- **Grafted-spinner hang on non-`.g` Aside docs — FIXED.** Switching between Aside Whats (which hold plain
   `.svelte`/`.ts` docs) left DocMinimap's gold "grafting points" spinner spinning forever. `req_instrumentation`
    armed a `waiting:methods` ttlilt whenever a doc had no `%Map` — but a non-`.g` doc never compiles to one
     (Point-nav for those is the open tsstho TODO), and a ttlilt is a one-shot snap-timing advisor, not a
      keep-alive, so it timed out and nothing re-fired. Now the wait is gated on `Lies_gen_path(want)` (the
       compiler's own `.g`→`.go` gate): a `.g` waits exactly as before; a non-`.g` wipes Pmirrors, clears the
        spinner, and finishes. See [[ttlilt-not-a-keepalive]], [[nong-pointing-todo]].
- **Rejoin the stack frame — back to the Trail — TODO.** The Aside is a *pushed frame*: you throw a thread off
   the Trail you were on, then want to *pop back* to exactly where you were. Two halves:
   - **`%FromWhat` click-through** — render the moment-What's `FromWhat` locator as a link that resolves
      `Waft:<key>/<mainkey>:<value>` (match by mainkey+value) and foregrounds it, landing on that source What.
       Eventually a Trail What fraying with many Asides could *show* that (a frayed-edge affordance).
   - **Per-(Interest, Waft) cursor-memory** — any Interest, on leaving a Waft, remembers where its cursor was and
      restores it on return (instead of `Waft_cursor_first`'s land-on-first). The smart-click jump approximates
       this for one Doc. Pairs with the per-deck-LE item.
   Both need **reference-caretaking across Waft (maybe What) renames** — the same blocker behind the in-Trail
    Aside home; a stored locator must survive its target being renamed.
- **Strip collapses the "uninteresting" caps — DONE.** A cap is *engaged* (always shown) when it's the
   foreground, has been `locked` by a foreground, or carries an LE (the editing checkout's `c.LE` or an armed
    `{LE}` child). A merely-loaded giver (e.g. `Waft:Credence`) and the always-on GhostList sit at `pending` with
     no LE — those collapse into a muted **"+N more"** toggle (`InterestStrip.svelte`, `hot`/`cold` partition),
      reachable but not claiming a foreground slot. The fuller arc — promote to *more UI* on crossing the
       threshold, a per-Interest lens choosing its own slot — still waits on the FUTURE lens generalissimo; this
        is just the which-caps-render knob. (Heat as an extra threshold signal is not wired yet.)
- **Per-deck Aside LEs + dual-LE push-mutex** — an `Aside` foreground still falls back to the last Trail's
   LE (no off-anchor clone of its own); arming a Trail + an Aside at once needs a true simultaneous dual-LE
    push-mutex. Both are the second-deck half of `Waft_spec` §Presence. *(Was framed as "Sidetrack"; that
     kind is dormant — the live second deck is the Aside.)*
- **Self-arming havoc limbs — PARKED** (known race: firing synchronously in the Spotlight races the cold dock
   open, so `surprise_read` no-ops on an empty `%Good`). Fix: host the armed limb in the **Funkcion pump**
    (`req:Store` Phase 2b, after dock reads land) so it self-gates on readiness and retries.
     [[ballistics-drum-pad]], [[nested-req-needs-cup-stamped]].
- **Snap re-records pending** — HohoNets/HohoFlush expected snaps (the post-unification improvement).

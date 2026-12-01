# HackTe — the hacker room's technical innards

The **technical-innard** half of the land's docs: how the room's pieces are built, what they stand on, what's owed.  Its twin is
 `HackEd_todo.md` (the education experience — the ladder, the ideals in the owner's words, the quests).  The page is `/Desk?G=Land`
  (`Ghost/L/LandPage.g` + `src/lib/L/Land*.svelte`, pure readings in `src/lib/L/land_see.ts` and `land_calls.ts`, gate
   `scripts/LandSee.spec.ts`); how to USE it is `Land_guide.md`.  Moved out of `Wordland_todo.md §0` on 2026-11-23 (§2 below, as it landed).

## 0. What to get on with next

**THE JOURNEY AS WHERE YOU ARE (owner 2026-12-01: "we must make this hovering journey agent thing a representation of the dominance
 hierarchy we are currently in, ie, where we are and what's happening on the screen, and can always be there for navigating back to the
  Journal from a dip into this .md reference").**  First cut BUILT the same day: a trail on the journey's top line, shown even folded —
   `⌂ the land › 📰 <post> · <slide> › § <the doc a ref dipped into>` — each crumb goes back to its place (the 📰 one reopens the Journal on
    that slide; a dip scrolls to its pane).  It is face state today (`LandFace` `trail`, fed by `LandJournal`'s `onwhere`/`onfollow`).
     **Owed — the real shape:** what holds what on the screen as ROWS (a `%Where` stack on w:Land the session keeps and a Book can swear
      to), every room pushing its level (an area drawer, a played creation, a tour card, a Book stepping in a Desk), so the trail is the
       screen's own hierarchy, not a journal special case.
     **Trail AND hierarchy are two things (owner, same day):** *"there's a Trail AND a hierarchy of where we are … eventually it shall be
      more noticeable when the user moves to leak attention into some other part than where they were lowered into.  it's like a ropeway
       for putting users into spaces coherently, such that they can always leave (and go backwards, as it meshes with the notion of being a
        trail... ie the boss is usually older...)"*  So: the HIERARCHY is what holds what now (the ropeway's cars, the way out); the TRAIL is
         the order you went (the way back).  They mesh because the holder is usually the older step.  The tell worth building: attention
          leaking OUT of the level you were lowered into (scrolling off the dipped pane, opening something unrelated) — the hierarchy should
           show the leak, not silently re-root.
     **INSIGHT — what a selection IS (BUILT 2026-12-01, first cut).**  Owner: *"code it so the central idea is a pure layer of insight, which
      drains into somewhere for now … perhaps they can be given significance, or dragged onto another hovering pane to compose yet another
       pile of code."*  `src/lib/L/insight.ts` `insight_of(sel, line, know)` → readings, pure: GRAMMAR (the snap Line: mainkey / `X%key` /
        value / block key; a ref's kind) and CENSUS (the caller's `know`: Lagoon_seek defs + props + mentions, and named things — Grounds
         today).  A pane selection (LandPane `onsel`, 250ms) asks it; it drains into the journey hover under the trail, each reading's verb
          clickable.  Owed: Books and particle kinds as named things (a mainkey census: which ghosts mint/read `%X`), giving a reading
           significance (keep it as a row), dragging one onto a pane to start a pile.

Rounding out, not new toys (owner 2026-11-23).  In order:
0. **THE JOURNEY VIEWPORT — the limb of intent (owner 2026-11-23, unruled; resume-as-C lands here).**  *"resume as C means Waft captures what
    we're doing and controls it... quite a property-muncher? and also needs an attention trail going on... which needs to always be on the
     screen via fixed layout, at least... and hold the latest thing we're doing, and the breadcrumb back to where we'd call sane|safe.  we also
      want to see TheACode moving into place... so! some kind of 'journey' viewport is needed... where the verbs applied, our runners, their
       obsessions, our views and highlightings of things (potentially some part of a Story and how to catch and circuit-bend it) and notes...
        what's the limb of intent going to look like..."*  The sketch posed back (words, not a canvas):
    ```
    ┌ journey ─────────────────────────────────────────── fixed, always on screen ┐
    │ ◉ safe: Ants playing · see on              ← the breadcrumb back to sane     │
    │  ├ ▶ play Ants                ⧉3cdb85                                        │
    │  ├ ⚑ catch Ants_turn 3/118    ✎ "why does turn run 6× a beat?"               │
    │  ├ ⧉ Ants.g → 8ac31a  +1      ← code moved into place                        │
    │  └ ◐ now: Scent lit · 5 lines              ← the latest thing, live          │
    │ runners: e747… WorkshopStaple step 4 · busiest: Garden_bloom ×40             │
    └─────────────────────────────────────────────────────────────────────────────┘
    ```
     Each step of the trail is a row (a Waft: `What:journey` › one row per act, its verb, what it opened, a note) — the session as C: resume
      re-stands the trail to its latest point; ◉ marks a point called safe, and going back is re-standing to it.  Today's pieces that feed
       it: the slices (`%Slice` › `%Act` — the half-journal), `Land_session_of` (the verbs), the play bar's ⧉ code badge (`%TheACode` on the
        creation's A — **✓ built 2026-11-23**: a rebuilt .g shows as ⧉<new dige>+1 "new code", seen headless within ~1s of the compile).
    **✓ BUILT 2026-11-23 — the straight list** (owner: *"build the journey viewport, straight list first.  if it's at the top left of the
     screen it can squidge out atop or beside whatever else to provide the latest mode of overlaying meaning onto it"*).  How it stands:
     - **The rows** (`Ghost/L/LandPage.g` THE JOURNEY), on w:Land, in order — the journey IS these, the face only draws them:
       `%Step:<n>,verb` (a verb a hand applied; `err:1` if it answered an error) · `%Step:<n>,code:<Name>,dige` (⧉ a played creation's
        `%TheACode` dige changed under it — `Land_journey_code`, each think, ≤2s) · `%Step,verb:(resumed),resumed:<n>` (↻ the page came back)
         · `%Step,verb,went:<k>` (↶ went back to safe k) · `note:<text>` (✎) · `safe:1` + `%Back:<verb>` children (◉ the verbs that make the
          screen as it was when marked — `Land_session_of` then).  Wall clock rides `.c.t` only.  `LAND_JOURNEY_MAX` = 60 kept, safe ones always.
     - **Minting**: `Land_verb` (the one door every hole line and face button goes through) mints a step after `Verb_run` — not while
        `w.c.resuming` (resume, going back), not for `:journey` itself.
     - **Kept (resume as C, half way)**: `top.stashed.land = { verbs, journey, at }` — `Land_journey_of` flattens the rows (a safe step's
        `backs` beside its sc), `Land_journey_restore` re-mints them FIRST in `Land_session_resume`, so the verb replay after doesn't double them.
         The screen itself still comes back as verbs (item 1).
     - **The verb** `:journey safe|note <text>|back [k]|clear` (`Land_journey`): safe marks the LATEST step (only the latest — the screen now
        is what it remembers); note writes on the latest (`--at=k` for another; empty clears); back [k] = the latest safe if no k; clear forgets
         all but the safe.
     - **⚠ A verb's `run` executes INSIDE the House's think** (Verb_run enters an `e:Verb` elvis).  Awaiting another verb from it waits on the
        mutex that think holds — the first `back` hung silently.  So `Land_journey_back` (async: close all, replay the `%Back` verbs, mint ↶)
         is let go unawaited, as `Land_session_resume` is from `e_Land_grounded`.  Any future verb that replays verbs must do the same.
     - **The face** `src/lib/L/LandJourney.svelte`: `position: fixed` top-left (under the Mundo strip, z 40), over whatever is there, folds to
        its bar (`localStorage land.journey.folded` — a per-viewer convenience, guarded).  Each step: a glyph (▶ play · ✦ kind · 👁 see/find/
         calls/world · ⚑ catch · ⧉ code · ↻ resumed · ↶ went back · ◉ safe), the verb (click = into the hole, not run), ↶ on a safe step, ✎ note
          under it; ✗-struck if it erred.  Below: **◐ now** — what each pane holds, live off the view (▶ Ants ⏸ ✦Scent · calls … · Pond.g:1 👁)
           — and **runner: this tab · busiest** (the tap's top call, a playing creation's own first).  Tools: ◉ safe here · ✎ note · clear —
            each tip says its verb, what it does, and ⚠ if it closes things (the HackEd §2 tooltip standard, first use).
     - **Verified headless 2026-11-23** (persistent profile, three loads): play Ants → kind Scent → ◉ safe → ✎ note → close all → open Pond →
        a bad verb (✗) → ↶ back (the screen came back: ▶ Ants ✦Scent + calls) → reload (trail restored, ↻ step, 3 verbs replayed) → Ants.g
         recompiled mid-play (⧉ Ants.g → 31be1a within the 8s window) → reload again.  No Book covers the page (none stands under Land).
    **Owed, in order** (each a chunk on its own):
     a. **Branching** — half built.  ✓ every step minted after a ↶ carries `from:<k>` (copied off the latest step, so it survives a reload)
         and the face indents it, dashed (verified headless).  Open: a branch is shown only as indentation in time order, not as a tree under its
          safe step; going back to k twice makes two branches that read as one.  Then the slices and the journey are
          ONE trail: a slice = a run of steps between quiet gaps (LAND_SLICE_GAP_MS), its `%Doc` matter = the docs those steps held.  Fold
           `%Slice`/`%Act` into `%Step` (Land_slice_note becomes a `slice:k` on the step) and retire the slices row under the panes.
     b. **The screen as C, not verbs** (item 1) — `%Back` and `verbs` are still command lines; the rows they make (Pane, Play, Kind) could
         be kept and re-stood directly.  Do this AFTER a (the same rows carry both).
     c. **Runners and their obsessions** — today only THIS tab's tap.  A runner's: `:ask state` / `:ask catch` answers (Land_ask) as steps of
         their own (a ⚡ row: which runner, which Book at which step, its busiest), and a standing line per runner the page has asked lately.
     d. **A Story step as a step** — "some part of a Story and how to catch and circuit-bend it": `:ask run <Book>` lands a step; its Steps
         as children; a catch on its runner hangs under it.  Needs c.
     e. **Notes on any step** (not only the latest) from the face; a step's age (from `.c.t`; not snapped).
     f. **Five-tap / hover** — a step explodes into what it opened (the pane, the kinds, the code dige) — the HackEd §2 later suite.
     **The catch is a stub** (owner: *"isn't too interesting to me... a stub of a much more high-fidelity feature coming soon once we figure out
      how to lay out endlessly complex expanding foam"*).  A creation's methods are reached from the page's think, so "called by outside the
       tap — it held A:Volcano" is all a catch can say of them today.
0b. **CYTOSS — the cytoscape appliance (owner 2026-11-25: *"this new cyto appliance… Cytoss? while Cyto still exists, then we could rename
     later… makes a compound node out of the Post_* etc stemming of methods... then we should see systems as abdomins!  I'm thinking the data's
      current state needs dumped into Cytoss as well, then perhaps we could snapshot that canvas, and blend past versions of itself into the
       background, so it looks like it's a video looking at its own monitor with some delay over time... then we'd just need to have some warp
        manifolds pulling history away in shapely ways around the gleaming central graph of now..."*).**  ✓ BUILT the same day, headless-seen:
     - **WHERE THIS STANDS (2026-11-27 — expedition PARKED, owner: "call this expedition done and refocus").**  The data graph has four
        looks (▢ boxes · ⬡ cells · ▤ stack · ▦ tiles, the button in its bar, kept per viewer in localStorage `cytoss_look`), calm and legible
         (entries (a)–(i) below the 2026-11-26 owner quote "that's still making really bad use of screen real estate").  **Replaying the
          visual experiments**: every number quoted here was FILMED with `scripts/land_film.mjs` (Test_scripts_todo) — the same setup by hand
           is `/Desk?G=Land`, then `:pane close all` · `:pane play Post` · `:pane data Post` · `:pane arrange column` (or `row`), then the
            look button; film at 40ms after ~40s of play (a single screenshot hides motion; a young world's cards are still growing).
        **Next, the four directions (owner's own, in the order proposed):** (1) **the observer as a ghost** — the seen-facts (`cytoss_patch
         patch_saw`: kinds shown, kinds only found inside which, kinds never seen) reduced as particles (`%Kind,within:Office`) beside the
          census, so they outlive the tab and a Book can swear to them — small, testable, the bet's own move (view-state into C);
           **✓ (1) BUILT 2026-11-28 — the observer is a ghost** (LandPage.g THE OBSERVER; pure reductions `src/lib/L/land_kinds.ts`, gate
            `scripts/LandSee.spec.ts` "land_kinds"; **Book:LandKinds**, 5 steps, 5 oaths, green ×3 caveat 0).  Per world a pane shows (data,
             world, a creation playing), `A:Land/A:Kinds_<World>/w:Kinds` looks at most once a second: `%Of:<World>,looks` (its `%Learnt:<sentence>`
              under it, the newest 16) · `%Kind:<K>,n,most,since,top?,as,eg` › `%Key:<k>,as,eg` · `%Within:<Holder>` · `%Made|%Asked:<method>`
               (the code's word, off Atlas's %Map of Ghost/Play/<World>.g).  Facts only grow; only `n` moves; the rows are the truth (the
                kw.c cache is rebuilt from them).  **`:kinds [Name]`** answers the owner's three groups: SEEN (×n, most, inside what, its keys
                 typed num|word|text|flag), NEVER SEEN (the code makes it — Post: `Rain` by Post_weather, `DeadLetters` by e_Post_lost), and
                  SEEN BUT NO LINE SPELLS IT (Post: `Got` — minted from an object var; Garden: `Sprout`, `Flower` — `next[kind]`).  Seen live,
                   headless, on /Desk?G=Land with Post playing (16 looks: 9 kinds, the dog's `req` › `timesup` among them).  **The doc → world
                    map** came with it: `Land_world_for(doc)` — the standing world holding most of the kinds the doc's code MAKES, the basename
                     only on a tie — so the calls pane's matter for Ghost/L/LandPage.g is w:Land, not a missing w:LandPage.
                      Owed: Atlas counts `oa` as a probe but not a plain `.o({X` read, so "asked by" misses most askers (Post's `house.o({ Got: 1 })`);
                       ✓ the screen's facts now come FROM the ghost (Kinds_look feeds `patch_saw`; a data pane feeds it only where no observer watches) —
                        a calls pane alone draws "found inside" (headless: Letter › Office · Postie, no data pane open);
                        ✓ kept across a reload: an observer that learnt something is persisted (Theory `TheA_persist`) into `top.stashed.land_kinds`
                         and thawed on resume (`Land_kinds_thaw`) — headless with a persistent profile: 17 looks, reload, "thawed 1 observer", 19 looks.
           **✓ (2) first slice BUILT 2026-11-29 — `:pane tour [Name]`** (`src/lib/L/LandKinds.svelte`, a `%Pane,doc:(tour),tour:<Name>`, kept in
            the session): the observer's rows as cards, in the order the kinds first appeared — ×now / most with a fill bar, "stands on its own"
             or "only inside X", what it IS in a kid's words (a number, a word, some words, a marker), its keys as typed chips, and ✚ maker /
              ? asker buttons that open the method; a kind tapped lights its lines in a playing pane (`:pane kind`).  Below: the kinds the code
               speaks of and the world never showed (dashed), and ✦ "no line of the code spells it" on a seen kind with no maker.  Learnt sentences
                run along the top, newest first.  Seen headless on Post (26 looks: Rain moved from never-seen to seen at look 24 while filming).
                 ✓ A card's ×n/most opens it (the DIVE): the rows of that kind standing now, each with where it sits ("Letter from:Ada to:Bo
                  sent:29 re:11 — in Office:sorting"), up to 12 and a count of the rest — read off the live world.
                   ✓ (2026-11-29) A card whose kind is a J (a creature saying what it is — Meadow's snails) carries its creatures' DOORS as buttons
                    (🚪 Snail_1 · graze …) — the knock is `:poke` (Theory.g); a kind with only ears (the thrush) shows none.  Seen headless: a click
                     knocked Snail_1.  Next: the tour reading every
                   world, not one; a row in the dive opening as a pane of its own (its history, once the observer keeps one).
           (2) **a tour of the datatypes** — the kinds as a directory of the world's memory to dive into, indexed by (1);
            (3) **the data graph saying it comes from the running simulation** — liveness: the beat, what just changed, where a number came from;
             (4) **beyond one cytoscape per pane** — hand-drawn jacks and arrows, once (1)–(2) say what must be drawn.
        **Parked polish:** 2-up in a ROW the call graph sits under 0.3 (methods lose their words — lay it down the tall pane, or the rack
         below there); a level's rows as a real treemap inside its tile; a newcomer's tile growing in; the found-inside jack is small;
          tiles re-tile ~every 3s on a lively world (its shares really swing).
     - **The name**: `src/lib/L/Cytoss.svelte` — `git mv` of LandCalls.svelte (the calls pane is its first use).  Cyto (Cyto.svelte/Cytui) is
        untouched; one of them takes the other's name later.
     - **Abdomens** (`land_calls.ts call_segments`, tested in LandSee.spec): a stem's methods sit in one compound `abd:<stem>` (labelled 🐜 Ants);
        a next word ≥2 of them share is a segment `seg:<stem>_<word>` inside it (LandPage.g: Land › journey, session, slice, calls, play…);
         a node says only its leaf.  dagre lays compounds (cytoscape-dagre `compound: true`; it can't route edges ON a compound — ours join
          leaves only).
     - **The data's current state**: the calls compartment's reading carries two more strings — `touches` (`calls_touches`: Atlas %Map mint|probe
        rows by their `via`) and `matter` (`Land_calls_matter`: the doc's w:<basename> counted by first key) — and `Calls_woken` makes
         `%Touch:<method>,to,how` and `%Matter:<Kind>,n` rows beside %Method/%Flow; the Stuffica view lists all four.  Drawn as "🌍 the world,
          now": a circle per kind, sized by √(n/most), ×0 dashed (a kind never leaves once seen, so the shape holds while counts breathe);
           green → makes it, blue ⋯● asks after it.  ⚠ matter is found by the doc's BASENAME: Ghost/Play/Ants.g → w:Ants ✓, but
            Ghost/L/LandPage.g → no w:LandPage (its world is w:Land) — only the declared touches show there.  Owed: the doc→world map.
     - **The layout** (`lay()`): dagre on the code only, then the kinds dealt into a grid beneath it, as wide as the code; fit; minZoom 0.05
        (a 45-method doc needs < 0.2 to fit); a ResizeObserver re-measures when the pane settles.  Inlays hide below zoom 0.3 (LandPage.g).
     - **The past, pulled away**: a `<canvas class="trail">` under the graph.  Every 90ms: the history is drawn back into itself through the
        MANIFOLD (swirl: scale 1.028 + turn 0.011rad about the middle; wave: scale 1.022 with each 10px band slid along its own sine), at
         alpha .9 and a 0.6px blur; then this frame's cytoscape layer canvases laid in at .3.  The graph draws bright on top.  ≈ on the bar
          cycles swirl · wave · off.  Looks only — nothing kept.  Headless: a tunnel of gold frames behind the Ants abdomen.
     - **Then the same day — the trail moved to DATA** (owner: *"that effect is quite lovely. but expensive, and pointless there as the code graph
        doesn't change that much... I want it in a data-exploring graph... Stuffmush somehow stabilised, watching the past detail by twists in the
         streaks coming from the thing... presented as a wave in motion?  I'd like to see the %Letters and all sprouting|vanishing, the cluster
          painting itself out along time"* — *"I'd like another graph pane for data"*).  The trail is `src/lib/L/cytoss_trail.ts` (class Trail;
           modes drift · swirl · wave · off), **off by default on the call graph**, **drift by default on data**: no zoom, the past slides
            down-right while each 6px band twists on a sine whose phase travels — a vanished particle leaves a twisting streak.
     - **`:pane data [Name]`** (LandPage.g, a `%Pane,doc:(data),data:<Name>`; kept in the session like `world`) → `src/lib/L/CytossWorld.svelte`:
        every particle of w:<Name> a node (`src/lib/L/cytoss_world.ts`).  **Identity is what it IS** — `Letter:7`, not the object — so a letter
         carried Office → Postie (a drop and a mint) GLIDES; twins take `#2`.  **Stillness is a slot** (class Slots): a top row holds the lowest
          free slot in its kind's body for life, a child the lowest free slot on a sunflower spiral round its row — nothing reshuffles when
           something else comes or goes.  No layout engine: positions are placed (preset), only what moved animates; a new one sprouts (grows,
            white rim), a gone one shrinks and fades (the trail keeps its streak); re-fit only when it outgrows the pane.  Tap → the row's sc.
             Headless: Post (Town, Office, Postie with its letter, 3 Houses, Dog) and Ants (✚24 ✕14 in 25s — Food fading, Scent slots holding).
     - **Through the wall** (owner: *"it'd be nice if they could sense each other... the code graph knows what data is hooked up where, which
        goes down to a patch panel… which leads 'through the wall' of this 2-up pane layout across to the data graph… code nodes rotate 30deg,
         datatype nodes rotate -30deg, and a corresponding rack of them exists on the datagraph side"*).  `src/lib/L/cytoss_patch.ts`: each
          side files its RACK's jack screen positions (patch_put, per world name) on every draw and twice a second; LandFace runs one SVG
           cable per kind both racks hold (patch_cables: both fresh <2s, each end inside its pane), sagging, hue per kind (kind_hue, shared),
            dashes flowing code → data.  Each rack faces the other pane (patch_other).  Tilt = `tilted(w,h,deg)`: a turned rectangle as a
             cytoscape polygon (its bbox for the layout, its corners for the arrows); method inlays rotate their words +30° (the ⚑ tools stay
              level).  Headless: Ants calls ⟷ Ants data, 4 cables (Colony, Queen, Ant, Paused).
        ⚠ **cytoscape 3.33 bug**: a `shape: polygon` node whose border extends OUTSIDE its box crashes the bounds pass
         (`updateBoundsFromMiter` reads `nodeShapes['polygon']` — undefined → "reading 'hasMiterBounds'") and the whole batch dies.  Keep
          `'border-position': 'inside'` on every polygon node.
     - **Rounded down the same evening** (owner: *"it's positioning them as if the panes were left-right but they are top-bottom, so the
        cross-pane edges make a huge S-bend and everything's unreadable rotated! wind up the font size... the cross pane edges are way too
         cpu-intense, we gotta turn them off. I think I was thinking of a long skinny space, this is a spastic tumbly puddle... turn off the glow
          effect"*): **the cables are OFF** (`CABLES = false` in LandFace — the racks still file their jacks, cheaply, which is how each rack
           knows where the other pane is); **the tilt is 0** (`TILT` in Cytoss; `tilted()` still draws any angle); **the trail is off by default
            on both** and lost its blur (a canvas filter is its own full-pane pass); fonts up (method words 20px, counts 14, bodies 17–24, data
             rows 13/9); **racks face the real direction** (`patch_facing`: up|down|left|right — a top-bottom 2-up puts the code's rack along its
              bottom and the data's along its top, each jack over its own body); **both lie along the pane's long axis** (`wide()`: dagre LR in a
               wide pane; the data bodies in ONE row); the code graph **re-lays when its shape or the data pane's direction changes**
                (`relay_if_moved`, every 500ms and on resize).  Headless: arrange column → a strip of code over a strip of data.
     - **The layout question** (owner: *"we can set node positions like that huh? which get left still and constrained to on layout? or is it every
        node for themselves except those constraints like above|left|x-aligned etc?"*): both exist.  Today: dagre lays the code, then the rack is
         PLACED after (fixed x, stacked y) — dagre takes no constraints.  **fcose** (loaded already, cyto_lazy) takes exactly the second kind:
          `fixedNodeConstraint` (pin these at x,y), `alignmentConstraint` ({vertical: [[a,b,c]]} — x-aligned), `relativePlacementConstraint`
           ({left:a, right:b, gap} / {top, bottom}) — every other node for itself.  cola has similar (gaps, alignment).  The data side uses no
            engine at all (slots), which is why it stays still.
     - **Next shape, owner's word: LAYERS AS SUBTRACTIONS** (*"it seems to need more structure to suspend this changing data gracefully... more
        layers of cyto made of subtractions of the greater cyto"*).  Reading: ONE greater graph (code + racks + bodies + particles), and each
         layer a cytoscape (or canvas) drawing a SUBSET of it, stacked: the still skeleton (abdomens, bodies, racks — laid once, constrained),
          the slow layer (methods, counts), the fast layer (particles sprouting), the trail under all.  A change re-renders only its layer; the
           skeleton is what holds the moving matter up.  Today's pieces are already that split by accident (dagre code / placed rack / slotted
            particles / trail canvas) — owed: name it, one model, the layers as views of it (a Stuffica view per layer: the compartment idiom).
             The owner also: *"we're always moving towards a higher level of cyto and presentation layer... I don't know if the past examples are
              worth looking at now"* — Cyto/Cytui/Matstyle/Vyto are not the template; raid them later if at all.
     - **The data graph became Stuffmush, inlaid** (owner: *"we need to compress that data a little more, as it's bouncing around
        everywhere... what's the Cytoss pipeline look like now? any Seem at all? any code in a .g? ... is it layerable? see Cyto which has an
         animation frame factory that its client can politely wait for or hurry along... I think we need to inlay Stuffmush everywhere, it's
          not reading much like C** data yet"*).  Before: the code side rode a Seem (LandPage.g `Calls_woken` → the Stuffica view `graph`),
           the data side rode NOTHING — a raw 300ms walk of w in the .svelte, one dot per particle.  Now CytossWorld is three layers, each a
            subtraction of the one before: **world** (w:<Name>) → **view** (a Screen standing a deep, open-gated Seem `mush`, walked only when
             the world stirred; `Stuffmush_tree` groups it — Stuffica.g, so the data layer IS .g now) → **glass** (one cytoscape node per top
              group, sized to its inlaid card, in its Slot along the long axis; the rack on the facing side).  The card is
               `src/lib/O/ui/MushLevel.svelte` — Stuffmush's level, factored out so Stuffmush and CytossWorld draw with ONE renderer; a click
                in a card is an arrival on the view (open|pin), the card grows, the bodies after it slide.  ✚n/✕n flashes on a card whose rows
                 changed.  **Taking turns**: `src/lib/L/cytoss_frames.ts` (class Turns) — a frame offered mid-slide waits politely (only the
                  latest), a click hurries (jump running animations to their end, apply now); `idle()` for a fit|snapshot.  Gone: world_items,
                   the per-particle sprout|glide, the sunflower orbit.  Headless: Post = 7 cards (Town, Office:sorting, Postie, House ×3 Ada Bo Cy…),
                    Ants = 6 (Ant ×3 with its carrying spread, Food, Scent ×2…).  Owed: Cytoss (the code side) onto Turns; the jacks and the
                     card colours from one hue (MushLevel's ground vs kind_hue differ); Stuffmush's openness kept in the session.
     - **Ghosts, the potato, the shape across the wall** (owner, same evening: *"keep ghostly figures in the spaces where nodes were over time,
        such that returning nodes reappear in the same space and a scrolling series of nodes would look like it was scrolling... not have the
         MainKeys listed in a straight row, but a constellation whose shape can be reflected across the divide... a potato-like cluster of them
          sits in the bottom of the codegraph, reflecting the blown-up and filled-in same-shape thing in the datagraph! ...the first /* should
           be open"*).  `pack()` (cytoss_world.ts): bodies of any size round the middle — each where it was if it still fits (after trying a
            15% step inward, so holes close slowly), else the nearest free place on a sunflower spiral from there, striding wider than tall
             for a wide card.  A gone body is a **ghost** (dashed, faint, its kind said) for 30s, an obstacle to the packing, so a returner
              lands in its own place.  The data side files its shape (`patch_shape`: one rect per kind, its biggest group's); Cytoss's
               `rack()` draws the same constellation through `reflect()` — shrunk to ~80% of the code's width, ≤40% of its depth, MIRRORED
                across the wall (the data's near edge is the rack's near edge), each jack its body's size (never smaller than its words);
                 kinds the data doesn't show line up past it.  Re-placed, animated, when the shape moves; dagre isn't re-run.  Top rows that
                  hold something open the first time they're seen (a shut after is kept).  The data-side jack row is gone — its bodies are
                   the jacks.  Headless: Ants and Post, arrange column.
     - **ONE TECHNIQUE ALL THE WAY DOWN — Places** (owner: *"row level ghosts now... and node level? ideally it's one technique for a sort
        of Stuffmush|Cytoss hybrid, all the way down"* — then *"that 'all in one' thing is an idea to try and write up for having learned
         things here... how is it made? scalable enough?"*).
        **The idea.** Every list on the screen — the graph's bodies, a card's groups, a group's open rows, the values in one spread — is
         the same kind of thing: items that come and go.  Give every such list ONE keeper with one rule: *each item stands where it first
          stood; a newcomer joins at the end; a gone one stays in its place as a ghost (its last look, fading) for a while, and a returner
           takes its place back; when a ghost's time is up its place closes and what came after slides up.*  The rule makes three things at
            once that were three problems: **stillness** (nothing reshuffles when a neighbour comes or goes), **memory** (you see what just
             left, where it was), **motion that means something** (a series that moves on — letters 1–5, 2–6, 3–7 — reads as a procession
              scrolling, because closing places is the only thing that ever moves an item).
        **How it's made.** `class Places` in `src/lib/O/ui/MushLevel.svelte`'s module script (there, not its own .ts: a new module under
         Stuffmush's import graph full-reloads every tab).  `see(items, key, now)` → `[{key, item, ghost, age}]` in place order; `haunted()`
          says whether a tick is owed.  ~30 lines, no framework.  MushLevel keeps one Places per list per level (`placed(name, …)`), draws a
           ghost at `ghost_opacity(age)`, dashed and unpressable, and slides with `animate:flip` when places close.  CytossWorld keeps one
            for its bodies (20s), draws a ghost body's LAST card, and hands the ghosts' rects to `pack()` as obstacles — so the potato
             keeps the hole.  The potato only pulls inward on a frame where a place closed, so between closings nothing creeps.  The same
              keeper on the DOM and on the cytoscape glass: the hybrid is "a cytoscape node is just a list item with an x,y".
        **Verified.** Unit: the procession (`LandSee.spec.ts` places test).  Headless Ants: dropping %Queen by hand leaves its ghost card in
         place; restored, it returns to the same pixel (696,1186 before and after).  Two bugs found on the way, worth knowing: a returner's
          own ghost was still an obstacle (it was pushed out of its own place — clear the mark before packing); and the generic cytoscape
           `node { width: data(wd) }` warned on every compound every style pass (thousands a minute in the console — map data only under
            `node[wd]`).
        **Scalable enough?**  For a creation's world (tens of kinds, hundreds of rows), yes.  Where it stops:
         (a) **the clock** — every MushLevel instance runs its own 700ms check; a deep open tree is hundreds of timers.  One shared clock
          that ticks only while any ghost stands is the fix.  (b) **leaks** — a Places for a list that no longer exists (a group gone for
           good) is never dropped; prune lists not asked for in a render.  (c) **render** — a Seem commit re-renders a whole card, and flip
            measures every item; past ~1000 visible items it wants windowing (though Stuffmush's grouping already compresses: 120 letters are
             one row with a spread).  (d) **pack** is O(n² · spiral) — fine to ~100 bodies, then a grid index.  (e) **it isn't C** — ghosts
              live in the face (like .c), not in the Seem: not snapped, gone on reload, and two faces on one view keep two sets.  The C-native
               version is the next step and the real write-up: places and ghosts as Seem rows (Theory.g already has `%TheALimbo,keep` — gone
                points kept n walks — but keyed by walks, without place or order), so every face, glass or DOM, reads the SAME ghosts, and a
                 Book could swear to them.
     - **Owner's critique, and the debouncing it asked for** (*"it is very spastic... things start big and tween into place constantly, and
        isn't big enough to read anything in... I think it has to not be a plain cytoscape graph...? the data likes to be more like a cell,
         of Vyto or Voro... we definitely need humans critiquing what's going wrong with your visual builds... the datatype-only shape-copy
          ... seems to not be following the datagraph layout very much... esp %House which seems to think everything replaces... are you
           using Seem appropriately"*).  What was wrong, measured headless on a PLAYING Post (card centres every 2s):
        (1) the view re-fitted on overflow AND on smallness, and re-centred on the cluster's bounds — so every arrival moved every card, and
         every zoom rescaled them all.  Now model (0,0), the potato's middle, is pinned to the pane's middle; the zoom is 1 and steps OUT only
          (1 → .85 → .7), never back in by itself; the viewer's own wheel|drag holds until ⤢.  (2) a card breathing (a row in, a row out)
           re-packed its neighbours — now STICKY SIZES: a body's box grows at once, shrinks only after 4s smaller.  (3) %House: the world
            really does churn — each delivery adds a %Got and drops the oldest, and sent:/got:/took: are new numbers every time; I was
             GHOSTING each changed spread value.  Spread values now keep their order but leave no ghost (life 0); groups and rows still do.
              (4) the code rack re-placed on every 1px of the data's shape — now on a 24px cell.  After: 40s of Post, 2 card moves, each its
               own content resizing (before: every card, at every arrival).  The rack's jacks ARE static between those re-placings — children
                of the world box, which wraps them; it is MIRRORED (the data's top is the rack's bottom), which may read as "not following".
        The Seem is used as meant (walked only when the world stirred; points paired by key, so a row's place is its path); the bounce was
         the glass.  The deeper point stands and is the owner's: the data side has no edges any more, so cytoscape is only a pan|zoom box
          for cards — a CELL (Vyto's voronoi, Cello's bodies) is likely the right glass, and it needs a human eye on it, not my screenshots.
     - **"Nervous about springing into existence"** (owner, same day: *"the rows within House/House/Got,got etc are the same all the time but
        are tweening into place from half their width to the right"*).  Sampled every 0.1s: each changed row carried a running animation with a
         SCALE matrix (up to 2.4×) though its place in the card never changed.  Cause: svelte's `animate:flip` measures on the SCREEN
          (getBoundingClientRect) and scales by the width ratio — the card was centred on its body (`translate(-50%)`), so a card one digit
           wider shifted half that left, every row in it "moved", and flip slid each back in from the right, stretched.  2s sampling never
            saw it (the tween lasts 380ms).  Fixes: (1) MushLevel's own `slide` — a move measured in the card's own layout (offsetLeft|Top,
             taken in `$effect.pre`, no transform touches it), played as translate only; (2) a card is pinned to its body's TOP-LEFT, and a
              body that resizes keeps its top-left (its centre steps, unanimated) — growth runs right and down; (3) a value's room only grows
               (min-width in ch), so a count ticking 99→100 doesn't nudge what follows it.  After: 10s at 0.1s on a settled Post, 0 row
                animations, House and Office cards on the same pixel throughout (Office's width 91↔266 as its bag fills, top-left fixed).
                 The lesson for students: FLIP is a screen-space trick — inside anything that transforms (a zoomed, centred card) it lies.
     - **The rack's jacks "zooming around more than the nodes they're based on"** (2026-11-26).  Filmed at 0.1s then 0.04s: the big jacks
        were mid-slide 61 frames in 66 and changed size 18 times, all together.  `reflect` re-fitted the whole shape to its bounds on every
         re-rack, so one card growing over there, or a kind arriving at the potato's rim, rescaled and re-centred every jack.  Now: (1) the
          frame is HELD (`cytoss_patch` `Hold`): bounds only widen, scale only falls, the data's origin stays the middle — let go only when
           the code is laid again; (2) hysteresis — a jack moves or resizes only past STAY (60 model units), its words' room only grows; (3)
            a kind that leaves the data stays where it last stood (dashed), and a kind never shown takes a slot of its own in the line, so the
             line never re-spreads; (4) the overflow fit zooms out only.  After, filmed 15s at 0.04s: the potato's four jacks did not move at
              all; the motion left is a fresh page's first seconds (the frame widening as kinds arrive) and real moves.  A data row was never
               re-created while unchanged (each DOM element carried a serial).  Owed: a held ghost jack can come to overlap a newcomer; the
                owner's next step — draw the jacks and their arrows ourselves (fake nodes over the canvas), past what one cytoscape a pane gives.
        Then "a little too static... I move Dog in datagraph and it doesn't copy that move... they could all be pushed together a bit more":
         a drag (`dragfree`) now frames at once so the shape is re-filed; STAY fell to 32; the held frame LETS GO after the potato has stayed
          smaller for 8s (`LET_GO`), so the rack closes up again.  Measured: Postie's body dragged 300 → its jack moved (+49,−23, at the rack's
           scale).  A ghost body is no longer draggable (it isn't in the shape, so dragging it moved nothing across the wall).
     - **The CELL look** (toggle `▢ boxes | ⬡ cells` on the data pane's bar, kept per viewer).  Only the drawing differs — same bodies,
        same packing, same cards; the boxes become invisible handles and an SVG of cells sits behind the cards.  First try was Vyto's
         `power_cells`: a wide card's radius swallowed its small neighbours (Town ate Office's cell whole).  Now GAP CELLS: the wall between
          two bodies stands halfway across the gap between their BOXES along the line joining them, so a cell holds its own card however
           unequal the two.  The membrane is an ellipse round the potato.  Owed: the membrane should hug the potato (a hull, rounded), not
            an ellipse; a card that grew past its sticky box overflows its cell for up to a frame; a piece-fitting packer (the owner's word)
             would let cells share walls tightly — today the potato is a spiral pack of rects, and cells only dress it.
        Then (owner): *"the cell layout needs to totally replace the current layout algorithm (unrelated cytoscape nodes with inlays?) to take
         up the whole space. what's with this big curve at the top? and the %House cluster is off the side of the screen"*.  So in CELLS
          cytoscape is put away and the pane IS the layout: `cytoss_world` **Foam**, a Voronoi treemap — power cells (vyto_geometry) cut
           from the pane's rectangle, seeds relaxed to their centroids (Lloyd) and weights scaled toward each target area (the card's share),
            a few steps a frame until it settles, then still.  Made calm by: targets rounded to 15% steps and re-relaxed only when the set or
             a rounded area changed; the foam cut in a space squashed by the cards' typical aspect (unsquashed, a wide short pane gave tall
              strips and cards spilled); a card re-seated only when its cell's middle moved > 24px, sliding there; cards clamped inside the
               pane; ghosts shrink their target as they fade, so their cell closes.  A cell drags by its margin.  The shape for the rack is each
                kind's biggest cell.  Tests: Foam fills the pane to each share within 3%, holds still once settled, a newcomer only nudges.
                 Filmed at 0.04s: about 2 slides per card in 8s on a playing Post — each a body arriving or leaving, which in a space-filling
                  layout takes room from everyone.  Owed: weighting newcomers in gradually (grow a cell from nothing rather than a step).
        Then (owner): *"we have no idea what shape the cells are though, that should inform the shape of the innard somehow, and ideally the
         structure continues in every direction down into %House/Got etc (keep that in mind) — but how about another: cells|boxes|stack,
          where we might learn %House is the size of all the others and they can be stacked beside it. classic algorithm right?"*
         (a) **The cell shapes its innard** — first step only: a card is as wide as its cell is across its middle (`chord`, 24px steps), so
          its rows wrap to the cell.  The aim, KEPT IN MIND, not built: the same foam all the way down — %House's rows as cells inside
           %House's cell, %Got inside those — one technique at every depth, as Places already is for order.  That wants MushLevel to draw a
            level as a foam inside a given polygon, and the Foam to take any convex frame (power_cells already does; Foam fixes a rectangle).
         (b) **STACK** — yes, classic: `cytoss_world grow_pack`, the growing binary-tree bin packer (Jake Gordon's sprite-sheet packer):
          biggest first, each box into the first free room that fits (a used room splits into right and below), else the bin grows right or
           down toward the pane's aspect.  House lands at the corner, the rest beside it then below; re-packed only when the set or a
            24px-rounded size changes; cards slide; scale steps out only.  Test: no overlaps, House at the corner, the rest beside it on a
             wide pane.  Filmed: ~1.5 slides a card in 8s (arrivals), cells ~2.
        Then (owner, 2026-11-26): *"that's still making really bad use of screen real estate, the text is only just legible... on the stack
         mode, it's about the same... it breaks into three stack a bit prematurely can we buffer that... and keep is zoomed right up on the
          pane (also bufferdly to avoid jittering constantly)"* — and *"there's still some twitching, tween-from-half-their-width-from-the-right
           values in Stuffmush"*.  Filmed every 40ms after 40s of a playing Post (scripts aside: a throwaway playwright film; numbers per 15s):
         (a) **Zoom UP, buffered** (`buffered()`): cells|stack scale to fill — stack to the bin's fit, cells to cards ≈ 60% of the pane — taken
          only past 15% bigger, or when spilling (stack at once, cells past 10%), and then with 6% HEADROOM so the next rows don't step it again.
         (b) **Stack arrangement buffered**: several bin shapes tried, the one that zooms biggest wins only by > 10%; and the standing one is
          KEPT (`keep_pack`: everyone at their old top-left, biggest first; a card that now collides hops to the free corner that zooms best,
           so a growing card moves at most the smaller cards it ran into).  Stack's origin is held (a bin a card wider doesn't re-centre).
            Cards in a wide pane wrap wider (≤760px, by the pane's shape only).  Tiles hold their size 20s (`STICK_MS`) — Postie swung
             360↔600px every few seconds.  Stack: everything slid every ~2s → one whole-stack move (a zoom step) + one hop in 15s.
         (c) **Cells**: a ghost's area halves once (it used to shrink with its fade — every 15% step re-fitted the whole foam); a card is anchored
          TOP-LEFT in its cell (centred, a card growing a row moved up by half of it); SETTLE 36px; jacks from a cell's area-box about its middle
           (the bounding boxes overlapped, so jacks lay over each other).  139 card moves → ~5 episodes in 15s.  Still: cells mismatch their
            cards (a card that shrank keeps a big cell for 8s; a big card overhangs its cell) — the space-filling foam and fixed-size cards
             fight; see the TILES look (next) for the version where the cell IS the card.
         (d) **Stuffmush twitch** — two causes in MushLevel's slide: a level's reading of where its rows were went STALE when the card's rows
          above it opened (the level's own groups unchanged, so no re-read) — a nested Got slid in from 224px below; now a place is measured
           within its own list, and only a fresh reading animates.  And a spread's VALUES no longer slide at all, nor does any move along a
            line — words reflowing in a line are not motion; only a change of line slides.
         (e) **TILES** — a fourth look, the "entirely new layout scheme" (owner, same day): `cytoss_world strip_tiles`, an ORDERED strip
          treemap.  The pane is cut into strips across its long side, each body a tile of its share in first-seen order (Places), and the card
           FILLS its tile — its width the tile's, one shared scale (words ≈ 65% of their tile, buffered), a card that would still spill scaling
            itself down and back up only after 6s and three roomy frames.  The cell is the card: no gap between what's drawn and what it holds.
             The cut is the BEST one, not greedy (dynamic programming over the order: least worst tile; greedy left a sliver of a last strip);
              the last cut is KEPT while within 30% of the best.  A tile's share is its WORDS' area (its rows' own boxes — the card's box is the
               tile's width, so it said "the tile I was given" and a big tile kept itself big), to the 3/4 (an Office holding 2 letters or 30
                swings 5× in words, ~3× in room), re-taken only past ±50%, and a size-only re-cut waits 3s.  Filmed: a re-tile every ~3s — the
                 price of filling the pane: in a treemap a share changing moves every tile after it.  Tests: fills the frame exactly, each tile
                  its share, House at the corner; who sits beside whom survives a card growing.
         (f) **Boxes' view** — 2-up in a row (a tall pane), the potato ran off both sides with the top empty and sat at 0.6: the spiral's
          sideways stride now goes by the root of a card's shape; the view fits the potato's own extent about a HELD middle (moved only when
           it would spill or sits a sixth of the pane off); the zoom goes back UP, buffered like the others (cap 1.6).
         (g) **Tiles going on down — first step**: in the tiles look a group's open rows TILE inside its card (MushLevel `tiled`: they wrap into
          columns ~34ch wide, as many as the card's width takes) — House's five sub-houses stand 2-up, so House is wide and short and its
           tile's scale goes up.  Owed: the real thing — a level's rows as a treemap inside its tile, sized by their own words (strip_tiles
            nests: a tile is a frame); a newcomer's tile growing in rather than stepping.
         (h) **Kinds only found inside** (owner: *"there's a %Letter in the datatypes that doesn't appear in the datagraph"*): %Letter is never a
          body — it lives in Office, Postie, DeadLetters.  First cut put its jack inside its holder's; it hopped between all three, and the
           owner: *"I guess it was right making it separate... perhaps separate with relations about how it can appear in there? ...all those
            set-theory-structure facts... and another group of datatypes that never appeared anywhere yet... some observer of the game must
             reduce that information as it plays out."*  So: an OBSERVER (cytoss_patch `patch_saw`/`patch_seen`) keeps, per world for the run,
              every kind shown, the kinds ever a body, and which kind turned up INSIDE which — facts only grow; the data side tells it each
               frame (MushLevel `.grp[data-kind]` and its nearest holding group).  The code rack: past the potato, a line of kinds only ever
                found inside, each tied to its holders by dashed "┄● found inside" edges; further out, a line of kinds NEVER SEEN yet.  A cable
                 still reaches into the card where the kind is biggest.  Owed: the observer as a ghost reducing particles (`%Kind,within:Office`)
                  beside the census, so Books can swear to it and the facts outlive the tab; the Letter jack is small (words-sized, no mirror).
          Stack gaps went to 7px (≈0.5em) the same day.
         (i) **Jacks legible** (owner: *"the jacks all need to be 2x the size to be legible. probably 3x. the rest of the callgraph could be a
          little bigger"*): jack words 14px → 30px (JACK_PX; 38 zoomed the code under 0.3, where methods drop their words); under the code the
           rack is wide and shallow, beside it narrow and long; a jack outgrowing its mirror is PUSHED APART from its neighbours (a few rounds,
            the least way) — STAY taken before the push, or it swallowed the small pushes; dagre tighter (nodeSep 24, rankSep 46).  2-up in a
             column reads well; 2-up in a ROW the code still sits under 0.3 (it did before too) — owed: the call graph laid along the tall
              pane, or the rack below it there.
        **For the students** (owner: *"I think I'm going to be taking uni students into most of these problems"*) — the open problems, each
         small enough to hand over: ghosts at ROW level (inside a card: Stuffica's `%TheALimbo,keep` already holds a gone point n walks —
          draw it); a scrolling series reading as scrolling (a procession: slots that advance rather than refill); the potato's stability
           under growth (a growing body pushes neighbours by spiral today — a real overlap-removal, or fcose with the old positions fixed);
            the mirror's fidelity (a jack forced up to its words' width breaks the shape — scale the words instead, or a label outside);
             layers as subtractions (below); the trail's real delay and manifolds (Owed i–ii).
     **Owed**: (i) **real delay** — a ring of past frames (createImageBitmap every ~1s) blended at their ages, so the "monitor" lags rather than
       only smears; (ii) **shapely manifolds** — a displacement field (WebGL, or a mesh of drawImage tiles) that pulls history ALONG the
        call flows (out of busy edges) or away from the abdomens, not one affine for the whole screen; (iii) **several systems at once** —
         `:pane calls a b c` so Post, Land, Electrode lie as abdomens side by side, cross-doc calls between them; (iv) the doc→world map
          for matter (above); (v) a kind opened into its rows (the expanding foam — Stuffmush seated in the world body); (vi) the trail
           canvas costs a full-pane drawImage ×(1 + layers) per tick per pane — measure with three calls panes before making it default-on
            everywhere.
1. **Resume as C, not verbs.**  (The journey half is C now — item 0; the screen half is still verbs.)  Today `Land_session_of` keeps the screen as verb lines in `top.stashed.land` and replays them.  Owner:
    *"knowing the ultimate or most relevant subset of a Waft (attention spans) and resuming that, as C structures defining the project state,
     rather than these command-line-syntax as these verbs are (eventually)"* — the session as an attention span: a Waft subset (What › Doc ›
      Point) the panes are a view of, kept and resumed as rows.  Kin of LiesLang's journal (§1 the workbook).
2. **Snakes and ladders in CodeMirror** — callers (snakes) and calls (ladders) surfable from any line, *"to feel like we're amongst several
    files looking around, we might need to cluster them nicely"*.  The rows exist: Atlas `%Map` call/def per doc, Electrode's measured
     tally.  Today a → glyph follows one call; owed: the callers of a def (who reaches here), the panes clustered by the call neighbourhood.
3. **✓ Stuffmush in the world pane — not losing rows (measured 2026-11-23).**  Sampled every 0.7s against the census: the pile runs about
    one beat behind the world, then matches exactly; Food and Scent really do vanish (eaten, rained off), so a shot taken in the lag read as
     missing rows.  Found instead: a row minted WITHOUT a key its kin carry (a hatched Ant with no `age`) starts its own group at the end of
      the pile (Stuffmush_groups: keys differing by more than one) — the bump.  Ants/Pond now mint `age:'0'`; poll 300ms.  A creation should
       mint each kind with its full key set.
4. **The tooltip standard** (HackEd §2) — one helper every control's `title` goes through: tool name · a sentence · ⚠ danger.

## 1. Owed and understood (technical)

- **The workbook is a flock of Wafts, journaled.**  Owner: *"this whole workbook thing should be a flock of Wafts... and we should journal
   it... I think that was basically happening in LiesLang. then it can mirror places... we subscribe to each other's feeds of the science
    projects we're engaged in... the scientist is the client"*.  Read `LiesLang_todo.md` first; the slices (`%Slice` › `%Act`/`%Doc`) are the
     page's current half-journal.
- **What a catch can know.**  `:catch fn --when=<query>` (Electrode) fires when the CALL's arguments hold, within reach, a row matching the
   query — the C** in reach of its args.  It cannot say a particle was "touched": that needs the code's IO read statically (`IOexpr_todo §0`,
    `%ioing,input|output,mainkey,via`) — owner: *"I'm not sure we can know when it was touched, unless you're groking the code for i|o? it might
     be buried inside a helper function in a library... do we cover that?"*  Ghost methods ARE tapped wherever they live (eatfunc puts every
      .g method on the House); C methods (`o`/`i`/`drop`) and plain library functions are NOT — so a mint inside a helper shows as its
       caller's call, not as a touch.  Follow-one-ant waits on that.
- **Tours are editor-side** (HackEd §2, *"very much editor side rather than the live process entangle"*): `:tour Rock` = an A per attention
   span holding every place %Rock is minted, asked for, read across Everything (Atlas mint/probe + `kind_lines`), drawn sparsely by area.
- **The play heart** is `LAND_PLAY_MS` (100) — a creation steps at its own `STEP_MS` plus up to one heart; measured ≈815–890ms for 700.
- **A call left for later** arrives from the House's dispatch (outside the tap); `calls_graph` hands its count to the dashed arrow only when
   exactly one method in the doc leaves it.

## 2. What's built — as it landed (moved from Wordland_todo §0, 2026-11-23)

**◇ 2026-11-20 — the hacker room as a place you're let further into (owner, not built).**  *"what's the hacker room then, where I
 point kids to try read about this and maybe hack some code... I guess central control tower grants them escallating powers? and
  escallating consciousness... it should start a simple editor and we should progressively switch on more a more of the environment...
   and it needs to be able to look at how each line compiles, and the bunch of Sunpit IOing that happens. that's codemirror decorations
    or something."* — and: *"it should have a ferny feel. I'll pop a moss background in later."*
- **Today there are two rooms and no ladder:** /BigWordland (`Book:Hackarium`: docks, the cave, the Workshop's `:watch Garden` —
   `Ghost/Play/Garden.g` is already written for a newcomer) and /Desk?G=Land (read-only `:pane` CodeMirrors, `:tapes`, the censuses).
    Both are `role:hacker`: read everything, write nothing; the only writer is the editor.
- **The ladder** — rungs a tab is GRANTED (a `%Grant` from the control tower, the owner's editor terminal), each switching on more of
   the environment; the rung is also the room's awakeness (AtheoryNexus_todo §3.14, the Gardener's asleep · dozing · awake):
   1. **read** — a simple editor: one pane, one file, its prose; the decorations off.
   2. **see** — the decorations on: each line's compile, its IOing sites, a Point's oath.
   3. **play** — write and compile ONE creation of your own under `Ghost/Play/` (the Workshop's :make), on a scoped seat.
   4. **catch** — commission a runner (`:catch`, §3.14), `:tapes` other tabs.
   5. **garden** — keep the derived map canonically (the Gardener).
   6. **edit** — write anywhere; today's editor.
- **The decorations are CodeMirror marks off rows that already exist:** Atlas's `%Map` per doc carries `def call region controlflow
   elvisto mint proves` with lines, and `IOexpr_todo §0` rules one word for every IO site (`%ioing,input|output,mainkey,via`) — the
    Sunpit IOing a newcomer sees.  "How each line compiles" is a gutter beside the `.g` line showing its `.go` line (the compiler pads
     the script so offsets keep line numbers — check how far that holds per method before promising it).
- **The look: ferny.**  Fronds unrolling as a rung opens (more environment uncurls); the owner brings a moss background.  Kin of
   Stuffmush's rapid-growth tree, and of the Garden.
- **✓ Rung 2's first slice BUILT 2026-11-22 — `:pane see <n|all> [off]`** (or 👁 on a code pane).  LandPage.g `Land_see_read` takes the
   pane's doc's `%Map` rows off Atlas (mapping it now via `Atlas_map_one` if the census hasn't reached it) and, for a .g, its .go; the
    pure reading is `src/lib/L/land_see.ts` (gate `scripts/LandSee.spec.ts`) and rides `%Pane,see` → `.c.see`.  LandPane draws a
     gutter glyph per line (▶ a method begins · ✓ an oath · ✚ makes a particle · ? asks for one · ↷ a later call · ◁ news read · → a call
      · ◇ the program chooses) with every sentence on hover, a wash per kind, a legend, and — under each sugar line — what it becomes
       (`req%ok = 1` ⟶ `req.sc.ok = 1`).  "How each line compiles" needed no compiler change: inside a method the .go line sits at the
        same offset from the def (Gardener.g: 222 body lines, 0 off).  Seen headless on a folderless /Desk?G=Land (origin nav).
   **✓ Same day — the MEASURED half and FOLLOW.**  Arm the tap on the page itself (`:electrode arm`) and a seeing pane's lines light
    by how often they ran — a count column beside the glyph, a gold wash on a log scale (`see_heat`: a def line = every run of its
     method, a call line = that caller → callee only, off Electrode's lossless tally; polled 1s by the face, redrawn only on a change).
      Seen: `Land_tell` 196 runs, "● 14 lines ran".  House class methods (`top_House`) stay dark — not in the coated bag.  A call's glyph,
       clicked, FOLLOWS it (`:pane open <callee> --reuse --code`: this pane scrolls if the callee lives here, else one opens beside) — and
        each follow is an Act in the slice, so a walk through the program is kept as a trail.  Gate: LandSee.spec.ts (6).
   **✓ And THE CATCH on its line** (`see_caught`): `:catch Land_say --when=w:Land/Census:Atlas --k=2` on the page → `⚑2/30` on Land_say's def
    (kept of seen, live off the commission), each kept call on hover — who called it (the chain), at which step, the row that matched.
     "Stop the program when X", for a kid, on the code itself.  Gate: LandSee.spec.ts (7).
   **✓ PLAY — a creation that lights it all up (2026-11-22, owner: "generate some fun code this new feature set can really light up with").**
    `Ghost/Play/Ants.g`: a colony that finds food by SCENT (✚ scents, ? smelling, ↷ the queen's meal left for later, ▶ e_Ants_fed, ◇ choices,
     rain, an anteater to `:catch Ants_danger --when=w:Ants/Anteater`); tuned by simulation (immortal ants exploded past 500 by step ~150; OLD_AT
      30 + EATS 2 → 4–16 ants, the anteater ~every 25s).  Its state is ROWS, never w.c (owner): `%Colony,beat,born,scents,dontSnap`, an age in
       every ant/egg/scent's sc.  `:pane play <Name>` (LandPage.g) loads any Ghost/Play creation HERE, stands its world on the top House, opens
        it seeing, arms the tap and gives it a heart while a pane holds its `%Play` row.  The pane's bar says so: "● Ants running here, in this
         tab · beat N · what its world holds by kind" with ⏸/▶ · ⏭ step · ↺ counts.  ⚠ PAUSE IS A PARTICLE: the page's own thinks walk every world
          on the top House, so withholding the heart doesn't hold it — `%Paused,steps` in the creation's world does, read by the creation's first
           lines (a kid sees why it stopped); closing the pane leaves a %Paused so it rests.  Garden/Pond don't read %Paused yet (and still keep
            w.c) — the next sweep.  Seen headless: beat 20 → 20 paused, ⏭ → 21.  Same day: Pond → rows (`%Clock,beat,born,dontSnap`, ages in sc)
             + %Paused; Garden reads %Paused but keeps its w.c clock, because Book:WorkshopStaple drives it through `gw.c.last` (0 / Infinity) —
              convert the two together, with a re-record.  WorkshopStaple still green.
   **✓ THE CALL GRAPH — `:pane calls <Name|doc> [--every=ms]`** (owner: "a whole new version of Cyto … a graph of all the calls made by the Ants
    thing, with arrows"; then "in the image of Stuff and Seem … Stuffica … an explicit frequency that it dumps state from the in-tab-runner into
     itself").  The in-tab runner DUMPS into the pane's own rows at the row's explicit `every` (LandPage.g `Land_calls_dump` + its pump):
      `%Pane,calls:<doc>,every,dumps` › `%Method:<name>,ran,kind` › `%Flow,of:<callee>,n,declared,later` (Electrode's reduce shape), writing only
       what moved and committing the page once; `Cytoss.svelte` (was LandCalls) draws ONLY those rows, per commit — a fresh cytoscape (dagre, caller above
        callee), none of Cyto's machinery.  Declared (Atlas: defs, calls, elvisto → its e_ handler, dashed "later") + measured (the tally;
         a caller the tap can't see is "⟵ outside") on one graph (`land_calls.ts`, gated in LandSee.spec.ts).  A moved arrow flashes; a node
          tapped opens in the code.  Seen: Ants 146 ← outside → Ants_step 55 → Ants_turn 400 → follow 207 / wander 91 / home 102; e_Ants_fed ◆ 98;
           500ms → 59 dumps in 30s.
    **✓ Same day — now a SEEM VIEW ON THE SCHEDULER (owner: "make the dump a proper Seem view on the scheduler"), the /Radio arrival's shape.**
     Each calls pane stands `A:Land > A:Calls_<pane> / w:Calls` (A:Land holds it, `%TheAAttend:run`): the EDGE (`Land_calls_sense`, on a clock at
      the compartment's `%Every,ms` — the explicit frequency — or its `%Wake`) reads Atlas + the tally and TAPES it (`TheA_io` → `%TheAIO:tally` ›
       `%TheAHeard`, three strings: ran · flows · kinds) only when it changed, knocking the House; the run loop moves the compartment; the MOVE
        (`Calls_woken`, sync, its own rows only) rebuilds `%Method:<name>,ran,kind` + `%Flow:<caller>,to,n,declared,later` and the next `%Wake`;
         `TheA_edge` walks the Stuffica view (`%TheAView:graph`, kinds Method+Flow) and commits it if what it shows changed; Cytoss draws
          `Stuffica_points` only.  The bar: "⟳ read every 1s · 30 readings · 30 commits" — a quiet or paused program tapes nothing and commits
           nothing.  Not deep, on purpose: a deep Seem over its own compartment walks the points it's making (Theory TheA_seem_source, the 10-25
            freeze), so a Flow sits beside its Method.  `:pane play` opens the graph beside the code.  Seen headless: 30 readings in 30s at 1s.
             ⚠ The first clock re-armed on a stale `%Wake` (the move that answers a reading runs on the NEXT think) and read ~1.7×/s — a past
              Wake now falls back to `%Every`.
    **✓ Same day — STEMMED NAMES + INLAYS (owner: "the text in cyto to be stemmed already … a glyph to indicate the stemmed from Ants parts …
     the catch etc functions hooked up on the graph, with inlays for components on top of nodes").**  `call_stems` (land_calls.ts, gated in
      LandSee.spec.ts) says the creation once, as its glyph (`STEM_GLYPHS`: 🐜 Ants · 🐟 Pond · 🌱 Garden · 🌋 Volcano · 📮 Post; else `X·`), and the
       node keeps its own word — `🐜turn`, `🐜fed` (the e_ dropped; the diamond says event), `🐜think` for the bare name.  The canvas draws no labels:
        each node wears an HTML inlay seated on it every render frame (rAF-coalesced, Cytui's overlay idea without its machinery) — word · ran ·
         `⚑kept/seen` when a catch stands.  Tap a node → its inlay opens ⚑ catch (`:catch <fn> --k=3`, or ⚑✕ `:catch off <fn>`) · ▶ read · ⌖ align ·
          🔎 find, each a :verb through the hole.  Seen headless: 16 inlays, tap → 4 tools, ⚑ → `⚑3/58` on turn.  The look cell's `:pane calls`
           follows the creation on screen; the things-to-try cell wears its glyph.
     Then: a call LEFT FOR LATER that only one method here leaves takes its arrivals off "⟵ outside" onto that dashed arrow (the House's dispatch
      is outside the tap, but the sender is known) — Post: send ⇢ sorted 13, deliver ⇢ delivered 8; `lost` (left by two) stays from outside.
       The play heart went 300 → 100ms (`LAND_PLAY_MS`): at 300 a 700ms gate stepped every 900.  Seen live: Volcano erupted, cooled, grew.
    **✓ Same day — MATTER ↔ CODE: the world pane + lit kinds.**  `:pane world [Name]` (or 🌍 on the play bar) stands a pane holding the creation's
     world itself, live — a `Stuffing` of its rows (LandWorld.svelte; the app's own particle face, no new renderer).  Its kind chips, and the play
      bar's census words, run `:pane kind <Kind>`: a `%Kind` row on every playing pane (toggled; `kind off`), and the code lights every line naming
       that kind (`kind_lines`, land_see.ts — a query/mint key, the `%` sugar, a `.sc.<Kind>` read; gated in LandSee.spec.ts) and scrolls to the
        first.  ⚠ FOUND ON THE WAY: the "scroll to the row's line" effect re-ran on every parent rebuild (Svelte re-reads a prop off a rebuilt
         each-item object) — a playing creation's code pane threw the reader back to its line every second.  Now it scrolls only when line|at moved.

    **✓ Same day — THE SESSION RESUMES; THE LABEL IS THE NODE.**  The screen is kept as the verbs that would make it again (`Land_session_of`:
     play, pause, kinds, calls, world, find, open+see, arrange; `@<doc>` = that doc's pane, re-found at replay) in `top.stashed.land` whenever
      it changes, replayed once after `e_Land_grounded` if the page holds no panes (`Land_session_resume`).  Seen headless (persistent profile):
       4 panes + Ants playing + Scent lit came back on a second load, `🗺 Land resumes 5 verb(s)`.  The graph's node is now a box as wide as its
        words (14px, measured), the inlay inside it scaled with the zoom — arrows end at the words; counts on the edges ride a dark backing.

   **NEXT — the menu (posed 2026-11-22; ANSWERED 2026-11-23 — what was kept, parked or moved is HackEd §3 and §0 above).**  As posed:
    1. **Knobs** — the constants (RAIN_EVERY…) as sliders on the play bar; the kid's value a `%Knob,RAIN_EVERY,10` row in the creation's world that
        the creation reads (`this.knob(w,'RAIN_EVERY')` falling back to the const).  Change a number, watch the colony answer — "edit" without a file
         written, so the room stays read-only.  The header's knob tries become live controls.
    2. **Rewind** — the world's snap (Lines) each beat into a ring (`%Film` rows, dontSnap), a scrubber on the play bar; step back and the world pane
        shows that beat, a diff beside it ("Dot 4 dropped — eaten").  "What happened just before the anteater came?"
    3. **Follow one** — tap a row in the world (Ant Dot 4): its life as a thread, beat by beat, every method that touched it (a catch `--when=` that
        one row, kept unbounded).  The call graph lights only its path.
    4. **Quests** — the things-to-try become checked challenges: the creation swears oaths on its world (story_swear, as a Book does) and the cell
        ticks them ("rain every 10 beats — do the ants still eat?").  A kid's first Book, never called one.
    5. **Look over a shoulder** — my layout (panes, kinds lit, slices) as rows a friend can press to see what I see — the anarchic peer piece; rides
        the relay seat like the tapes.  ⚠ owner: what syncs, and is it ask-first?
    6. **Make one** — `:make Beetle` from a template into the kid's OWN space (OPFS, not the repo), played the same way.  ⚠ owner: the write rung —
        where a kid's code lives, and the %Grant from the control tower.
    7. **Two creations meet** — Ants and Garden in one world (ants carry the seeds the garden drops); a call graph spanning two docs.
    8. **Hear it** — each method a pitch, each call a note: the colony as sound (music is the bet's first pour).
    **The owner's turn (2026-11-22, unruled — the shape, in their words):** "name things on screen in some predictable way, almost machine-
     readably, so unfamiliar landscapes can still be addressed in language … some gesture brings up some extra dimension of that thing …
      how the graph is made AND what it is made of, as separable layers … a standard patch-panel-esque mediation of what is being explored …
       a tour of the entire %Rock lifecycle as it's sprinkled around the code … %Rock anywhere in Everything shown as little stars … gangs of
        colour … drawn multiple times, sparsely, with controls to tune in … posing lots of A in this Land — the tuple we generate in an
         attention span".  My reading, posed back: (A) an ADDRESS on every thing on screen in one grammar (`Ants_turn@calls:2`,
          `%Ant:Dot 4@world:3`, `Ghost/Play/Ants.g:84`), the gesture (hover | long-press) showing it with two layers — MADE HOW (the verb +
           compartment + rows that drew it) and MADE OF (the particles | lines it stands for) — and `:what <address>` answering the same in the
            hole, so a person, a peer or Claude can talk about any of it.  (B) `:tour Rock` stands an A per attention span (A:Land > A:Tour_Rock),
             whose rows are every place %Rock is made, asked for or read across Everything (Atlas mint/probe + kind_lines), drawn as stars by doc,
              coloured by area, flashing as the tally says that line ran; a patch panel picks which gangs show.  Tours are rows → they resume.
   **✓ THE CELLS (owner: "more of those buttons … in cells of grouping for a topic… some under the hood, some more looking").**  The hole's
    quick verbs are grouped: 🐜 <creation> — things to try (lifted from the creation's OWN header comments: any `:verb …` written there, the
     cave's `:watch X` read as `:pane play X`) · ▶ play (every Ghost/Play creation, off Atlas) · 👁 look · ⚑ catch & count · 🧭 the land ·
      ⚙ under the hood (folded).  A creation's author writes its buttons by writing its "things to try".
   **✓ FIND — Ctrl+Shift+F in a code pane** (the selection, else the word under the cursor) opens THE find pane (one per page; `:pane find <words>
    [--in=<doc>]`, LandFind.svelte): that doc's lines with the words lit, and ⤢ widens it to everywhere (Lagoon_seek — defs by name, mentions);
     a hit opens there.  Panes are wider (min 640px, 64vh).  Fixed: the seek said "no A:Lagoon standing yet" forever — an empty query asked at mount.
     ⚠ arrival_eye keeps only the first 3000 chars of page text — a pane below the first is invisible to its .txt (close or reorder to see it).
   **Next on the ladder:** (c) the rung as a row — the control tower's %Grant gating 👁, the tap and the catch (needs the owner's word on how
    a Grant reaches a hacker page); (e) the ✚/? IOing lines can't be counted by Electrode (C methods, not ghost methods) — a mint tap would be its own build.


**✓ 2026-11-23 — rounding out.**  The call graph's main word is 17px bold, count and ⚑ at 12px (node width measured per part); arrow
 thickness is its share of the busiest arrow, √-scaled, 1–12px; no cytoscape selection (its default colours read as a state change) — an
  open node gets a soft ring, a caught one a red border, and its popup says what a catch IS (*it watched N calls and kept notes on the first
   k*, each with who called and what was in reach).  The page spins (`%Starting,doing` on w:Land, dropped once resumed) while it stands and
    while it brings the session back.  The world pane draws with Stuffmush.
- **Stuffmush, seen deep (2026-11-23):** `:pane world <A>` takes any A standing on the top House with a same-named w — `Land` (Areas with
   spread columns, `/*106` into each, Slices › Acts), `Electrode`, `Atlas` (big), `Post` (Office › letters).  A `1` among numbers in a
    spread now reads `1`, not the key (it read "age").

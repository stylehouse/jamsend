# The land page — a guide

`/Desk?G=Land` — the code as a place you assemble views of.  This is the manual for what is BUILT (2026-11-22); the plans and
 rulings behind it are in `Wordland_todo.md` §0 ("ANSWERED", "THE WEAVE", and the 2026-11-20/22 hacker-room-ladder entries).  The
  code: `Ghost/L/LandPage.g` (the think, and every `pane`/`slice`/`ask` verb), `src/lib/L/LandFace.svelte` (the page, the hole, the
   cells).  Four kinds of pane: `LandMember.svelte` (a doc as its objects), `LandPane.svelte` (a doc as CodeMirror — plain, seeing,
    or playing), `LandFind.svelte` (a search), `Cytoss.svelte` (a call graph — systems as abdomens, the world beside, its past pulled away behind) — behind the last two, two pure readers,
     `src/lib/L/land_see.ts` and `src/lib/L/land_calls.ts`.  The creations you can play live under `Ghost/Play/` (`Ants.g`,
      `Garden.g`, `Pond.g`).

## 0. Before you start

- **A folder helps, but a tab no longer needs one.**  A tab with your repo folder granted (FSA) reads it directly, through
   Atlas's own nav.  A tab with none — no FSA granted, maybe not even on this box — now reads the SAME code from the server that
    served the page instead (`Atlas_origin_nav`, `Ghost/L/Atlas.g:238`; mounted once in the background, read-only; landed
     2026-11-18).  Either way Atlas ends up with a nav and the Atlas card fills in; only a server with no such route (a static
      host, no running dev server behind it) is left stuck at *"no A:Wormhole nav — grant FSA on this tab"*.  Grant a folder
       anyway if you have one: it reads the FRESHER tree — vite doesn't watch `wormhole/`, so the server-origin copy (like the
        shipped one) can lag a Ground toc until the dev server restarts.
- **Wait for the census.**  The Atlas card reads `mapped / docs`; panes and wires come from that map.  If it sits short of
   full, type `:atlas_refresh` in the command line.
- It is **read-only** (role hacker): nothing here writes your code.  It also forgets: panes and slices are rows on the page and
   are gone on reload (a private store is planned — §6).

## 1. The page, top to bottom

**The map** (the top two lines) is the system top down, and it is two front doors joined (`src/lib/L/land_map.ts`):
- **Waft:Everything** (`wormhole/Ghost/Everything`) is the CODE's front door: one What per area of the program, each pointing at
   its area Waft (which lists the area's ghosts, their main functions as Points, its specs and Books) and tagged with the
    **Ground** it loads as (`ground:Wire`…).
- **DocIndex** (`spec/DocIndex.md`) is the PROSE's front door: four sections (I metaphysics and the code · II the app foundation ·
   III jamsend · IV the visual end), a topic per row, each with its front-door doc.
- **The join is by doc**: an area Waft cites its specs, so a topic whose doc an area cites belongs to that area, and the area sits
   in the section most of its topics are in.  So the first line is the areas, in DocIndex's sections, each in its own hue — the
    hue every doc that area cites wears as the left edge of its pane.

| part | what it is |
|---|---|
| the area chips | press one: it opens OVER the page (nothing moves) — its desc, **⌂ aim at** its Ground, **open its ghosts** (its Ground's .g as members), its page (`/Desk?G=…` if it has a Main), **read** (its DocIndex topics — a spec opens as a member: its headings), **main functions** (its Points — press one to open it), **Books** (⇄ = weave by its kept Exercise) |
| **Ground** line | the Ground in view (`%Aim`, default Land) and what it stands on (`Land ← Glass ← Core`); its .g count; the **build** (plain, or the electrode flavour — and whether a measuring twin `Hacky/<Name>` exists); the **tap** (Electrode armed or not); the **census** (Atlas mapped/docs); the reader.  An area wearing a Ground in the chain is ringed; a pane whose doc that Ground loads shows **⌂** |
| **Exercise** | every Book whose run was measured and kept.  The name runs `lagoon join --book` (declared vs measured, as text); **⇄** weaves it into the wires (§3) |
| the command line | `:verb args`, Enter or **run**.  `:verbs` lists every verb this tab has |
| **the cells** | the hole's own quick buttons, grouped by what they're for — **👁 look** (see, graph, arrange), **⚑ catch & count** (arm the tap, catch, reset), **🧭 the land** (open the land's own methods, the oath, `:verbs`), **⚙ under the hood** (folded — a runner's tapes, Electrode's hangs/film, link rot), **▶ play** (one button per creation under `Ghost/Play/`), and — once a creation is open — its OWN **🐜 \<Name\> — things to try** cell (§2i) |
| the seek box | a method, a phrase, or `doc:Heist` — hits list as you type |
| **slices** | the record of your looking (§4) |
| the weave bar | which Book colours the wires, and the tally |
| the panes | the docs you hold, with wires between them |

The quickest view: **press an area** — its busiest docs open as members, its main functions in focus (bold; beads without one
 fold to a line — press to open) and each member scrolls to them.  Then **press a def**: its REACH shows over the member — who calls
  it and what it calls, by file; press a file or a method there to pull it in as a member aimed at it, or **{ } read** for the code.
   ✺ erupts a whole member's neighbourhood; ⇄ weaves a Book.  Or skip the typing entirely and **press a cell** — every button there
    is just a `:verb args` line, the same ones you'd type.

**The glyph** is the common frame of reference: a tiny Everything — sections, area cells in their hues, one tick per code file —
 with whatever is in question MAGNIFIED where it sits (methods stemmed), its cell stretching to hold it.  Above the panes it places the
  open panes (#n; press to scroll to one).  In a def's reach it places every caller (⟵) and callee (⟶) — press a method to pull it in.

## 2. Putting a view together — the recipe

1. **Get one doc in.**  Either type in the seek box and press a hit, or type `:pane open <method>` (Atlas finds where it is
    defined, a `.g` first) or `:pane open Ghost/L/Atlas.g` (a path; `:120` for a line).  Several at once:
     `:pane open Lagoon_join Atlas_nav Land_tell`.
2. **It arrives as a MEMBER** (pressing one of its defs shows that def's reach — §1) — the doc as a list of its objects, not its text: its `//#region` beads in file order, each bead's
    methods laid as a hive (names sharing a stem grouped — `Atlas` + `_plan`, `_nav`…).  The method you asked for is lit.
3. **Erupt to bring its neighbours.**  Press **✺** on the member's bar (or `:pane erupt <n>` / `:pane erupt <method>`): it opens
    the docs at the other ends of its calls — the ones it calls and the ones calling it — busiest first, three of them.  `.ts`
     files (the House's own `o`/`i`/`oai`) are skipped; `--all` includes them, `--k=5` takes more.
4. **The wires appear by themselves** — one curve per call the code declares from a method in one pane to a method in another,
    arrowhead at the callee, thicker for more call sites.  Hover a wire for `caller → callee · n call site(s)`.
5. **Weave a Book** (⇄ beside it in Exercise, or `:pane weave <Book>`): the wires take that run's word —
    **green** ran · **amber dashed** never ran (declared, not measured) · **pink** undeclared (measured, not declared) ·
     faint blue: no Book woven.  `:pane weave off` clears it.
6. **Read the code where it matters.**  Press a method in a member (or **{ }** on its bar, or `:pane code <n> <method>`): that
    pane becomes CodeMirror at it.  **▤** folds it back to the member.
7. **Arrange**: `:pane arrange grid|row|column`.  **Align** several CodeMirror panes on one method: `:pane align <method>` —
    each pane holding it scrolls it to the top.  Close with **×** or `:pane close <n>|all`.

A worked example: `:pane open Ghost/L/LandPage.g` → ✺ on pane 1 (LiesFunk, Atlas, Electrode arrive) → ⇄ beside AtlasStaple →
 read the wires → press `Atlas_nav` in the Atlas member to read it.

Once a code pane is open, four more things ride the same panes: **seeing** what each line does, **playing** a creation live,
 **finding** text, and the **call graph** — §2c through §2h.

## 2b. Where to start — patches the one kept Exercise points at

AtlasStaple's run (397 flows) is mostly NOT Atlas: it is a Book booting and standing its Ground.  The busiest cross-doc traffic:
 `LiesLies → LiesFunk` 4 · `Lies → LiesLies` 4 · `LiesLies → Peeroleum` 3 · `Stuffica → Theory` 3 · `Supervisor → Ground` 2 ·
  `Ground → Theory` 2 · `Auto → Supervisor` 2 · `Hovercraft → Text` 2.  Most-called docs: LiesLies 49, LiesFunk 44, Theory 38,
   Supervisor 36, Atlas 30, Hovercraft 28.  Three patches worth a view:
- **How a Book stands its Ground** — `:pane open Ghost/A/Ground.g Ghost/A/Theory.g Ghost/O/Supervisor.g`, ⇄ AtlasStaple.  The Atheory
   rows you built, and which of them a real run touched.
- **The Lies knot** — `:pane open src/lib/O/Lies.svelte src/lib/O/LiesLies.svelte src/lib/O/LiesFunk.svelte`, ✺ on LiesLies.  The
   biggest knot in the run (the include door, the channel, Peeroleum) — the machinery the Lies|Lang analysis decided not to carry.
- **The req machine under it all** — `:pane open src/lib/O/Hovercraft.svelte src/lib/O/Text.svelte`, ✺ on Hovercraft.

## 2c. Seeing a pane — what each line does (rung 2 of the hacker room's ladder)

Press **👁** on a code pane's bar, or type `:pane see <n|all> [off]` — `all` means every pane that isn't a find or calls pane.
 Atlas's `%Map` for that doc (mapped right then, if the census hasn't reached it yet) becomes a gutter glyph on each line, a wash
  on the line itself, and the full sentence on hover.  A trailing `off` (or the same 👁 again) turns it back to plain code.

| glyph | kind | means |
|---|---|---|
| ▶ | def | a method begins |
| ✓ | proves | an oath or a description |
| ✚ | mint | makes a particle |
| ? | probe | asks whether a particle is there |
| ↷ | elvisto | leaves a call for later |
| ◁ | o_elvis | reads news left for it |
| → | call | calls a method |
| ◇ | controlflow | the program chooses here — a branch or a loop |

A line can carry more than one mark; the gutter shows the first by this order, the tooltip all of them.  The legend under the
 pane's bar counts how many lines of each kind are on screen.

**Under a `.g` line, dim:** what it compiles to, wherever that differs from the sugar — `req%ok = 1` becomes `req.sc.ok = 1`.
 This needed no change to the compiler: inside a method, the `.go` line sits at the same offset from the `def` as the `.g` line
  does (measured on `Gardener.g`: 222 body lines, 0 offset) — so "what this line becomes" is just the `.go` line at that same
   offset.  Only a `.g` pane carries this row; `.svelte`/`.ts` show the glyphs with no "becomes" line.

## 2d. The tap, gold counts, and following a call

Arm the page's own tap — `:electrode arm`, or the ⚑ cell's first button — and a seeing pane starts lighting up: a gold column
 beside the glyph gutter counts how many times each line has run (a `def` line counts every run of its method; a `call` line
  counts only that one caller→callee pair), and the line itself washes gold on a log scale against the busiest line on screen,
   so a once-run line still shows.  The count is read off Electrode's lossless tally once a second and redrawn only when it
    moved.  House class methods (`top_House` and the like) stay dark — they're not in the coated bag.

Click a lit **→** (a call glyph) and the pane **follows** it to where the program goes — `:pane open <callee> --reuse --code`:
 the same pane scrolls there if the callee lives in it, a new one opens beside it if not.  Each follow joins the current slice
  as an Act, so a walk through the running program is kept as a trail you can come back to (§4).

`:electrode reset` zeroes the counts (the tap keeps counting from where it is); `:electrode disarm` stops it; `:electrode top`
 lists the hottest calls so far, whether or not anything is seeing.

## 2e. The catch — stop the program when X, on the code itself

`:catch <method> --when=<query> [--k=N]` keeps the first N calls to that method whose particle tree matches the query (the same
 shape as `o()` — a bare key is a presence wildcard; `w:Ants/Anteater` means "a `w:Ants` holding an `Anteater`").  On a seeing
  pane the method's `def` line carries a red **⚑kept/seen** instead of (or beside) its gold count; hover it for each kept
   occasion — who called it (the chain of callers, or "from outside the tap"), at what step, and which row of the query matched.

`:catch` alone lists what's standing and what each has kept so far; `:catch --off` (or `:catch <method> --off`) ends one or all
 of them — an ended catch's ⚑ stays on screen, dimmed, as its own history.

Worked example, on Ants (§2f): `:catch Ants_danger --when=w:Ants/Anteater --k=3` stops on the anteater's next three arrivals;
 `:catch e_Ants_fed --k=5` catches five meals and who brought each.

## 2f. Playing a creation

`:pane play <Name>` (or the ▶ cell, one button per file under `Ghost/Play/`) loads that creation if it isn't already
 (`Ghost/Play/<Name>.g`, compiled to `src/lib/gen/Play/<Name>.go`), stands its own world (`A:<Name>/w:<Name>`) on the top House,
  opens its doc seeing, arms the tap if it wasn't armed, and gives it a **heart** — a plain interval a few times a second that
   runs its think, independent of this page's own clock.  A call-graph pane (§2h) opens beside it too, unless one is open already.

The pane's own bar says so in one line — **"● \<Name\> running here, in this tab"**, its beat, and what its world holds right
 now by kind (`Fish ×12 · Egg ×2 …`), read live, once a second.  The controls:
- **⏸ / ▶** pauses and resumes it
- **⏭** steps it exactly one beat, pausing first
- **↺ counts** zeroes the gold counts (the tap keeps counting from now)

**Pause is a particle, not a withheld heartbeat.**  The page's own think walks every world standing on the top House, so simply
 not calling this one's think wouldn't stop it.  What actually holds a creation still is a `%Paused,steps` particle minted IN
  THE CREATION'S OWN WORLD — the creation reads it at the top of its own think (both Ants.g and Pond.g do; it's the first thing
   a newcomer reading the file sees).  Closing the pane rests the creation the same way: the heart notices no pane holds its
    `%Play` row any more, stands a `%Paused` if there wasn't one already, and stops its own interval.

**Runs in THIS tab, never a runner.**  A played creation has nothing to do with the relay or a Book — its world and its heart
 live on this page's own top House, and no other tab (runner or otherwise) ever sees it.  **It outlives a reload** (2026-11-29): every
  few seconds, when it changed, its whole A is kept in this browser's stash as text (Theory's `TheA_persist`), and playing it again thaws
   it where it was — Meadow's surviving snails come back by name and the next one born carries on the count.  `:pane play <Name> --fresh`
    starts it over.  Only what is ROWS comes back: anything a creation kept on `.c` (a timer handle, a cache) is gone, as the bet says.

Every creation keeps its clock on rows now: Garden's is `%Clock,beat,last,born` (`Garden_clock`, re-checked 2026-11-29 — its Book
 WorkshopStaple freezes it with `last:Infinity` and steps it by hand), Pond's `%Clock,beat` — so `%Paused` is the only thing
  that holds one still.

## 2g. Find — Ctrl+Shift+F, and ⤢ everywhere

Inside a code pane, select some text and press **Ctrl+Shift+F** — with nothing selected it takes the word under the cursor —
 to open **the find pane**; there's only one, like an editor's search panel.  It opens scoped to that doc (`:pane find <words>
  --in=<doc>` is the same, from the hole), listing every line that holds the words, case aside, with the words lit; press a hit
   to open the code there.

**⤢ everywhere** widens the search past that one file — the reader's seek (`Lagoon_seek`): every method by that name, then
 every mention — the same answer the seek box gives.  **⤡ just this file** narrows it back.  Panes grew wider (min 640px, 64vh)
  to give the hit list room.

Worth knowing if you hit it on an old build: the find pane used to answer *"no A:Lagoon standing yet"* forever when asked with
 an empty query at mount — fixed; an empty box now says nothing rather than complaining forever.

## 2h. The call graph — every call a creation (or any doc) makes, live

`:pane calls <Name|doc> [--every=ms]` opens one graph pane per doc — a bare `Name` means `Ghost/Play/<Name>.g` — and it also
 opens automatically beside a played creation (§2f) unless one is open already.  It's a fresh Cytoscape render (dagre layout,
  caller above callee), none of the old Cyto machinery.

- **Nodes** are methods — a diamond for one that answers an event (`e_…`); size and the number beside the name scale (log) with
   how often it has run.
- **Arrows** are calls, caller to callee, labelled with a count, thicker for more:
  - solid = declared (Atlas found the call in the code) and measured
  - **dotted "unrun"** = declared but never measured yet
  - **dashed purple "later"** = an `elvisto` — a call left for later, drawn to its `e_` handler
  - a just-moved arrow **flashes** gold for a moment
- **⟵ outside** is one grey node: calls into the doc the tap can't attribute to a caller — the page's own think, a dispatch —
   never invented, only "couldn't see".
- Tap a node to open its method in the code.

Nothing here is measured unless the tap is armed (`:electrode arm`) — unarmed, only the declared structure (nodes, and
 solid/dotted/dashed arrows all reading zero) shows.

**Under the hood, it's a Seem view on the scheduler, not a poll from the component** (owner: "make the dump a proper Seem view
 on the scheduler" — the `/Radio` arrival's shape).  Each calls pane stands its own small compartment under `A:Land`:

```
A:Land  %TheAAttend:run
  A:Calls_<pane> / w:Calls
    %Of:<doc>                  ← what it graphs
    %Every,ms:<n>               ← THE EXPLICIT FREQUENCY it reads this tab's runner at (--every=, min 100ms)
    %Wake,ms:<n>                 ← when the next reading is due
    %TheAIO:tally → %TheAHeard   ← each reading taken, as three plain strings (ran, flows, kinds)
    %Method:<name>,ran,kind      ← what the last reading's MOVE made of it
    %Flow:<caller>,to,n,declared,later
    %TheAView:graph              ← the Stuffica view Cytoss actually draws
```

Three parts, each doing exactly one thing: **the edge senses** (on the clock, at `%Every`) — reads Atlas's declared calls plus
 Electrode's tally, and tapes a reading only when it says something NEW (a quiet program tapes nothing); **the move decides**
  (sync, off the reading alone) — rebuilds the `%Method`/`%Flow` rows and sets the next `%Wake`; **the view commits** — walked
   because the run moved it, but committed only if what it SHOWS changed.  So the bar's own line — *"⟳ read every 1s · 30
    readings · 30 commits"* — can show more readings than commits (a reading that found nothing new to tape), and a paused or
     quiet creation stops climbing on both counts.

## 2i. Writing a creation's own buttons

Any file under `Ghost/Play/` gets its own cell of quick buttons (**🐜 \<Name\> — things to try**) for free, once it's opened on
 the page: LandFace reads every `:verb args…` phrase sitting in that file's OWN leading `//` comment block — the header, before
  the first blank line or line of code — and turns each into a button (`tries_of`, `src/lib/L/LandFace.svelte`).  A bare
   `:watch X`, the cave's own convention, is read as this page's `:pane play X`.  A line doesn't need to start with `:` at all —
    ordinary prose ("try changing OLD_AT and watch the colony explode") just stays prose, not a button.

So writing a creation's "things to try" IS writing its buttons.  `Ghost/Play/Ants.g`'s header is the model: a catch, a find, an
 align, a calls graph, `:electrode top`, each its own line — and the tuning constants listed as plain sentences underneath, not
  buttons.

## 2j. What the world has shown — `:kinds` and the tour

While a pane shows a world (a creation playing, `:pane world`, `:pane data` or `:pane tour`), an **observer** looks at it once a second
 and keeps what it learns as rows of its own, `A:Land/A:Kinds_<Name>/w:Kinds` (`Ghost/L/LandPage.g` THE OBSERVER).  Facts only grow; only
  each kind's count *now* moves.  It survives a reload (kept in the House's stash, thawed when the page resumes).

- **`:kinds <Name>`** answers in the hole, in three groups:
  - **seen** — each kind, ×now (most ever), whether it stands on its own or only inside something, and what each key holds
     (num · word · text · flag);
  - **never seen** — kinds the code makes (✚) or asks after (?) that the world hasn't shown yet: Post's `Rain` until it rains,
     `DeadLetters` until a letter is lost;
  - **no line spells it** — kinds the world holds that no line of the code names, because they're made from a name worked out while
     running (Garden's `Sprout` and `Flower`: `next[kind]`; Post's `Got`).
- **`:pane tour [Name]`** draws the same as cards, in the order the kinds first appeared, the newest things learnt along the top.
   On a card: tap the **kind** to light its lines in a playing pane (`:pane kind`); tap **✚ / ?** to open the method that makes or asks
    after it; tap **×n / most** to open the card onto the rows of that kind standing now, each with where it sits ("Letter from:Ada
     to:Bo — in Office:sorting").

**A creation made of Js** (`:pane play Meadow`): its creatures are As standing in its A, each saying what it is (`%TheAJ:Snail`); the observer looks
 inside them, so a snail's Leaf is "only inside Snail".  You reach one only through its doors: **`:poke`** lists every J and its doors, **`:poke Snail_2
 graze`** knocks on one — or press its 🚪 button on the Snail card in `:pane tour Meadow` (AtheoryNexus_todo §3.8b–f, the one-screen table §3.8e).
 The same card draws the kind's Sunpits as flows of passes with their gauges (`Light ×126 → Leaf ×39 → Belly ×9 💤118 …`) — how often each
  ran, how often it slept because nothing it watches moved, and 📣 where it speaks (§3.8g).
 And a creation that offers `:tune` shows its creatures' knobs there (🎛 regrow − 4 +): a press tunes every one of that kind, as news on its
  hand tape, so a `:rewind` replays it.

Where the "made by / asked by" comes from: Atlas's map of `Ghost/Play/<Name>.g`.  ⚠ It counts `oa` and the `i|oai %X` sugar, not a plain
 `.o({X` read — so most askers are missing (IOexpr_todo §0's one-word `%ioing` would fix it).

## 3. Reading the wires honestly

- A wire is drawn only **between panes** (a doc calling itself is not drawn yet) and only where Atlas recorded the call.
- **Only AtlasStaple has a kept Exercise** today.  Others need `runner_sweep --exercise <Book>` on a runner.
- **Missing wires are often the measure's limit, not the code's**: a Book's test code usually reaches a ghost through the Story
   machinery, so the Exercise records the call with no caller (`Flow,of:Atlas_pass`) and no wire can be drawn.  That gap is
    Electrode's queue (1), call-site ids.
- `.svelte` ghosts are measured, but lose their caller after an `await` (only compiled `.g` has the measuring build); plain `.ts`
   is never measured.  Inspection (members, declared wires) covers all of `src/lib`.

## 4. Slices — the record of your looking

- Every deliberate act (open, close, align, weave, erupt, see, play, find, calls) joins the **current slice**: its acts in
   order are the slice's *reason*, the docs it held are its *matter*.  Hover a slice chip for both.
- **✂ cut** — your next act begins a new slice.  A quiet of two minutes cuts one by itself, drawn **dashed**: a suggestion.
- **⊕** on a chip merges it into the slice before it (undoing a wrong cut).  The **✂ menu** on a chip splits it before one of
   its acts.
- **Press a chip** to go back: the panes become that slice's docs.  Acting from there starts a **branch** — the new chip shows
   **⑂k**.
- Verbs: `:slice cut` · `:slice merge <k>` · `:slice split <k> <i>` · `:slice go <k>`.

## 5. The verbs, in one table

| verb | does |
|---|---|
| `:pane open <path[:line]\|method> …` | add panes (members); `--code` opens as CodeMirror, `--reuse` moves the pane already on that doc |
| `:pane erupt <n\|method>` | open the docs at the other ends of its calls (`--all`, `--k=N`) |
| `:pane code <n> [method\|line]` / `:pane fold <n>` | member ⇄ CodeMirror |
| `:pane weave <Book>\|off` | colour the wires by that Book's Exercise |
| `:pane area <title>` | an area's busiest docs as members, its main functions in focus (`--k=N`) |
| `:pane aim <Ground>` · `:pane ghosts [Ground]` | the Ground in view · open a Ground's own .g as members |
| `:pane align <method>` · `:pane arrange grid\|row\|column` · `:pane close <n>\|all` | layout |
| `:pane see <n\|all> [off]` | §2c — what each line does, and what a `.g` line becomes |
| `:pane play <Name>` · `:pane pause [n]` · `:pane step [n]` | §2f — a creation under `Ghost/Play/`, living while a pane shows it |
| `:pane find <words> [--in=<doc>]` · `:pane widen` | §2g — Ctrl+Shift+F does the first for you; widen is ⤢ |
| `:pane calls <Name\|doc> [--every=ms]` | §2h — the call graph |
| `:pane world [Name]` · `:pane data [Name]` | a creation's world as rows (Stuffmush) · as the data graph (Cytoss) |
| `:kinds [Name]` · `:pane tour [Name]` | §2j — what the world has shown of itself, kept by the observer |
| `:poke [A] [door]` | §2j — knock on a J through one of its Sunpits; alone, list every J and its doors |
| `:slice cut\|merge\|split\|go` | §4 |
| `:electrode arm\|disarm\|reset\|top` | §2d — the tap |
| `:catch <method> --when=<query> [--k=N]` · `:catch` · `:catch --off` | §2e — keep, list, or end a catch |
| `:lagoon join --book=<Book>` · `:lagoon oath` · `:atlas_refresh` · `:verbs` | the reader, the census |
| `:tapes` · `:ask tapes --to=<pub> [--n=k] [--grep=Radio]` | THE CURSOR (Theory.g, 2026-11-19): every Atheory compartment on this tab, or on another (a runner; a music page once socklog-armed) — what arrived on each tape and what its move decided, drawn as rows, not JSON.  `runner_ask tapes --player=<pub>` is the same from a shell |

## 6. Not built yet

- **Keeping it beyond this browser**: the session (panes as verbs, the journey, the observers' rows) comes back on a
   reload from the House's stash — but that is Dexie, this browser only.  Planned: a hacker-private store,
    `wormhole/Hacker/<who>/<session>/Trail|Aside/…`, written through Atlas's nav (no seat needed).
- Wires inside one doc; a slice marking which docs are new vs carried; slices into commits / a slideshow.
- The far view: the methods and flows as a map on the glass (Vyto), panes as its scopes.
- Writing: needs the page to hold the write seat over a relay channel — the same channel that would let it drive a runner.
- **The rung as a row**: nothing here yet gates 👁 (see), the tap, or a catch behind a `%Grant` from a control tower — every
   hacker tab on this page can do all of it today; the ladder (Wordland_todo §0) is an owner concept, not a built gate.
- **A mint/probe tap**: Electrode counts GHOST method calls, not a particle mint or probe (those run as plain C methods) — so a
   `✚`/`?` glyph never gets a gold count, a catch, or a graph node.  Counting those would be its own tap, Wordland_todo §0 (e).

## 7. What's verified, what's owed

Actually watched run, not just read off the code: rung 2's gutter and legend, and the catch pinned to its line (gate
 `scripts/LandSee.spec.ts`, cases 6 and 7); a played creation's pause/step cycle (seen headless: beat 20 → paused at 20, ⏭ → 21);
  the call graph's declared+measured merge and its Seem-compartment cadence (seen headless: 30 readings in 30 seconds at a 1s
   `%Every`); and the find pane's mount-time empty-query fix.

Owed, or taken a little on faith, so you don't mistake either for settled:
- **The Ctrl+Shift+F keypress itself.**  What was proven is the verb it calls — `:pane find`, run directly and watched land.
   The actual key combination landing through CodeMirror's keymap, in a real browser, under a real selection, wasn't
    separately watched in the eye; it's reasoned from the keymap binding (`src/lib/L/LandPane.svelte`), not observed.
- **The rung and the mint tap** (§6) are owner concepts with no code behind them yet — don't go looking for a `%Grant` check
   or a C-method tally; there isn't one.

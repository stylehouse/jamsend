# J — creatures that say what they are, run by Sunpits

*Born 2026-11-29 out of one long day's play (owner: "yes to Y1-3 I suppose, although it kinda means nothing to me … perhaps experimenting and
 playing with it is required to discover what it wants to be").  The trail of how each piece was found is `AtheoryNexus_todo.md` §3.8b–h; this
  is the topic's own doc.  Not a spec — only the owner promotes a doc.*

## 0. What to get on with next

**The nine Jaya Books are recorded** (2026-11-30, runner e747, mode new, then 9/9 ✓ in two sweeps) under their new names (AthePondJ* →
 Jaya*); every oath swore (Doors 4 · Hear 3 · Makes 3 · Post 4 · Tank 2 · Host 3 · Breed 4 · Life 3 · Tape 3).  MeadowStaple kept its fixtures.

**One outside tape per world — BUILT 2026-11-30** (owner: "do the one outside tape per world").  The hand tape and its `after:` are gone:
 `%TheAOutside` on a holder's world takes every arrival below it — a fed door's (`TheA_io`) and a hand's (`TheA_knock`) — in one order, each
  with its take; `TheA_outside_replay` is the generic rewind; a tuning is a knock on the meadow's own `knob` door.  JayaTape + MeadowStaple
   re-recorded (all 10 oaths).  A compartment with no `%TheAOutside` above it keeps its own `%TheAIO` tape (the AthePond Books, untouched).
   The Journal's post `2026-11-30-one-tape-per-world` tells it.

**Next, each needs the owner:**
1. **/Radio's arrival as Js** — the plan source by source is `AtheoryNexus_todo.md` §3.8h; step 0 is standing the sources as As (most are rows or
    handles today).  It changes the live music page.
2. **Pile onto the runner** — `Pile_pass_Want` awaits a walk; the Atheory shape is the edge (a `%Walking` row, the page walks).  Owner opens
    `/Desk?G=Pile` first.
3. **The toy tank onto the runner** — proven equal (JayaTank); costs ~20 AthePond re-records (`ran`/`turns` counters appear).
4. **IOing as one word** (IOexpr_todo §0) — so the tour's "asked by" sees plain `.o({X` reads.

## 1. What a J is (for a programmer who hasn't seen any of this)

An **actor outside, an ECS inside**.  A J is an A (Atheory's unit of compartment) that says what it is (`%TheAJ:Snail`).  Its state is rows in its
 own world that nobody else reads or writes.  It is reached only through **doors** (a synapse naming a Sunpit, `pit:`), hears others through
  **ears** (a synapse with `from:` — a name, or `J:<kind>` for any of a kind), and speaks on **voices** (axons), never knowing who listens.  Behind
   each door is a **Sunpit**: passes in order, each one job over one kind of row.  Everything is data — order, knobs, kinds, even what came in from
    outside (a tape) — so a world can be stood again and replayed exactly.

## 2. The words (the one-screen table — kept in step with `AtheoryNexus_todo.md` §3.8e)

| word | what it is | in a snap |
|---|---|---|
| **row** | a thing in a world, named by what it is | `Leaf:3` · `Belly:full` |
| **pass** | one job over one kind of row | `TheAPass:Leaf,ran=3` |
| **Sunpit** | passes in order | `TheASunpit:graze,turns=4` |
| **watch** | a pass sleeps unless what it reads moved (change filter) | `TheAPass:Belly,watch:Leaf,slept` |
| **reads** | a pass's query — runs when any of these kinds is there | `TheAPass:Heron,reads:Fish Heron` |
| **always** | a pass that reads nothing runs every turn | `TheAPass:Turns,always` |
| **makes** | what a pass changes — checked; lags named; undeclared caught | `TheALag` · `TheAUndeclared` |
| **sends / when** | Theory says a pass's changed rows out loud; `when:` only as they turn to a value | `sends:full,when:full` |
| **culture** | how a pit takes rows: each pass, or once at the turn's start | `frontier:turn,gone:skip` |
| **J** | a creature that says what it is | `TheAJ:Snail` |
| **door** | a Sunpit you may knock on | `TheASynapse:graze,pit:graze` · `:poke Snail_2 graze` |
| **ear** | hears a name or a kind; nobody knocks on it | `from:J:Snail,pit:listen,as:Heard` |
| **inbox** | what's heard lands as rows a pass eats | `as:Heard` → `Heard:Snail_1` |
| **voice** | what it sends, to whoever listens | `TheAAxon:full` |
| **address** | a pulse for one A only — its own argument, never a payload key | `TheA_send(w, axon, sc, to)` |
| **kind** | what every one of a sort starts as — rows, copied at hosting | `TheAKind:Snail` · `TheA_host(bed, 'Snail', 'Snail_3')` |
| **breed** | a kind's code upgraded — every host takes it at the seam | `TheA_kind_push` → `variant:greedy` |
| **gone · reap** | a J ends itself; its holder clears it at the edge | `Gone:pecked` → `TheA_reap` |
| **edge** | the holder's own world, moved by the holder after its creatures run | Meadow's board |
| **tape · rewind** | ONE tape per world: everything from outside — a beat, a knock, a tuning — in order, each with the run that took it; replay = the same world | `TheAOutside` › `TheAHeard:7,take:5,at:Snail_2,door:graze,by:hand` · `TheAIO:outside` marks a fed door |
| **knob** | a constant as a row; a tuning is news | `Knob:regrow,to:4` · `:tune regrow 2` |

## 3. The rules it keeps

- Nobody reads another creature's rows — they hear what it says.  **One exception: an observer** (a Seem, Land's `Kinds_*`) reads, never writes,
   and runs at the edge.
- A creature speaks when what it shows CHANGED (`watch` + `sends`), so a quiet one costs nobody anything.
- Nobody ends anybody: a J writes its own `Gone`; its holder only reaps what said so.
- Rows are an instance's own life (copied at birth); code is its kind's (shared, upgradable).
- Everything from outside — a clock, a hand — is on the world's ONE tape (`%TheAOutside`, 2026-11-30); then the present is a function of
   that tape, and `TheA_outside_replay` plays it back for any world.
- Delivery keys (`to`, `from`, `sender`) never ride in a payload (`TheA_send` strips them and faults).

## 4. Where the code is

- `Ghost/A/Theory.g` region **"The Sunpit, run by Theory — and J"**: `TheA_sunpit_turn`, `TheA_pit_check`, `TheA_host`, `TheA_kind_push`,
   `TheA_reap`, `TheA_api`/`TheA_ears`/`TheA_poke_pit`, `TheA_poke_verb` (`:poke`), and the world's one tape: `TheA_outside`/`_hear`/`_took`/`_takes`/`_replay`, `TheA_knock`.  Ears by kind and inboxes live in
    `TheA_boundary` / `TheA_move`; the address in `TheA_send`.
- `Ghost/A/AtheFishTesting.g`: the toys — `Athe_Snail`, `Athe_Thrush`, `Athe_Hawk`, `Athe_PostJ`, `Athe_Sun`, the tank's passes.
- `Ghost/A/AtheTesting.g`: the Jaya Books.  `Ghost/L/WorkshopTesting.g`: MeadowStaple.
- **`Ghost/Play/Meadow.g` — read this first**: the whole ecology, written to be read; `:pane play Meadow`, `:pane tour Meadow` on `/Desk?G=Land`.
- `src/lib/L/LandKinds.svelte`: the tour cards — doors, Sunpit gauges, knobs.

## 5. The Books

| Book | proves |
|---|---|
| JayaDoors | a J's Sunpits are its API; poking one moves only it; a watching pass sleeps; one code hosted twice, two lives |
| JayaHear | an ear for a KIND; a pulse lands as a row a pass eats; a J speaks only on change |
| JayaMakes | lags named before running, order derived, undeclared makes caught, a lag is a turn late |
| JayaPost | the Postbox as a J behaves exactly as the hand one (every round identical) |
| JayaTank | Theory's runner IS the hand-written Sunpit, culture included (`differ:0` every turn, a heron both ways) |
| JayaHost | kinds as rows; hosts share nothing; a kind changed later changes only later hosts |
| JayaBreed | a kind's code upgraded reaches every host at the seam; a J of no kind keeps its own |
| JayaLife | a J ends itself; reaped at the edge; a newborn hosted; a pulse to the gone spills, saying why |
| JayaTape | a tape-fed door is not a hand's; the outside and a hand share one tape, in order, each arrival with its take |
| MeadowStaple | the ecology by hand; rewound from nothing = the same; a branch differs then converges (a conservation law) |

## 6. Ideas not built — kept, some of them wild

- **The shape of a loop, as culture** (owner 2026-11-30: "some loops can revisit subsets out of order, some can't … as if there were overall
   categories of code emerging").  Today culture is two keys on WHEN a pass takes its rows.  A pass could also declare its SHAPE — `map` (each
    row alone: any order, any subset, splittable), `fold` (order-free if it combines commutatively), `fixpoint` (re-run on what changed until
     nothing does — Datalog's semi-naive delta), `ordered` (in place, as written) — and the runner may reorder, re-enter or skip only what the
      shape licenses, the way an optimiser needs an effect declaration before it moves code.  `makes`/`reads` are already those declarations;
       a lag is a pipeline hazard by its proper name.  Check the declared shape like `makes` is checked (a `map` pass that reads a sibling row
        is caught).
- **A frontier of values, not of names.**  `frontier:turn` keeps the turn-start rows as REFERENCES: a dropped row is skipped (`gone:skip`) but
   a row changed in place shows its new value.  Honest only while passes replace rather than mutate (the toys do: drop + `i`).  Cheapest
    next step: fault a frontier row whose text changed under the same identity (`TheA_kinds_said` already says rows as text).  The full
     version reads the turn through a Seem's mark — the Seem already keeps each row's identity across a replace and rolls back to a mark.
   **The owner's turn on it (2026-11-30):** a Sunpit reads Seem-revealed data — rows that move through time the controlled way (identity kept
    across a replace, marks to stand on) — while plain IO reads data that does not.  Since nearly everything will have something watching it
     anyway (Story's watchers), the difference itself is a sensor: a compute anomaly is a row that changed outside the turn that was allowed to
      change it.  "The Sunpit–Seem mesh wants much more inventing and talking about" — unbuilt, undesigned.
- **A view IS a J of watching passes** — Meadow's board half-proves it; Stuffica's views could be rebuilt as Js whose points are the rows they make.
- **A req is the smallest J** — one row (itself), one pit (its `do_fn`), a lifetime; its `%timesup` a Letter in a Postbox J (JayaPost makes this
   plausible).  Test only when the worker itself runs on pulses.
- **The real program is all Suns** (§3.8h): seven compartments, all senses, no conversation.  /Radio first.
- **Js across the wire** — an ear `from:J:Friend` on another tab; the relay is a boundary.  Names across the wire are their own question
   (AtheoryNexus §0.00 "NOT spreading into").
- **A J you write on the Land page** — the hacker room is read-only; a creation is written on the editor.  A kid's first J could be a kind
   declared as rows in a creation and nothing else (the passes borrowed from a library of verbs).
- **Pass handlers as rows too** — today a pass's behaviour is a method by name.  Small passes (count, drop, copy-a-field, send) could be
   rows (`%TheADo:count,of:Light`) so a kind is entirely data, and only unusual passes need code.  Then a species could cross a wire as text.
- **Evolution** — `TheA_kind_push` with variants per lineage, a hawk's pressure selecting which variant hosts survive; the rows are all there.
- **Time scrubbing in the face** — `:rewind` as a slider on the play bar; each beat a replay (cheap at Meadow's size); a branch as a fork in a
   timeline drawn under the tour.
- **Conservation laws as oaths** — MeadowStaple found one by accident (knocks change when, not how much); a Book could hunt for invariants
   automatically by replaying with perturbed knocks on the tape.

# HackEd — the hacker room as an education

The **education-experience** half of the land's docs: what a newcomer — a kid learning the digital interior for the first time — meets,
 in what order, in what words.  Its twin is `HackTe_todo.md`, the **technical innards** (how each piece is built, what's owed).
  (Owner 2026-11-23: *"Land documentation emerging in education-experience and technical-innard flavours."*  Both grew out of
   `Wordland_todo.md §0`, which keeps Wordland — the search-first editor — and points here for the room.)

## 0. What to get on with next

The room is NOT the next big thing (owner 2026-11-23: *"this is starting to become childsplay! I need to get the big orchestrations and
 architectures… Land hasn't really solidified enough"*).  Round out what stands; park new toys.  Candidates, when it's this room's turn:
- **The quests list** (§3) — the things-to-try as checked challenges; a helper can write them.  They are also the push toward
   *universal intelligibility of labels* (§2): a quest has to name what it asks about.
- **The tooltip standard** (§2) — every control says the name of its tool and whether it is dangerous.  Small, everywhere, first.
- **The ladder's gate** — the rung as a `%Grant` from the control tower (needs the owner's word on how a Grant reaches a hacker page).

## 1. The arc — a ladder you are let further up

*"what's the hacker room then, where I point kids to try read about this and maybe hack some code... I guess central control tower grants
 them escallating powers? and escallating consciousness... it should start a simple editor and we should progressively switch on more a
  more of the environment..."* — *"it should have a ferny feel. I'll pop a moss background in later."* (owner 2026-11-20)

*"this can all be anarchy except for whatever they peer each other to do... they need to work on bits of the system, perhaps... but mostly
 lay out the system on their screen so they can see it how they want to (wrt what's relevant, we're usually looking at some strata, some
  subsystem... being trusted enough to run runners is separate"* (owner 2026-11-22)

Rungs a tab is granted, each switching on more of the environment:
1. **read** — one pane, one file, its prose.
2. **see** — what each line does (▶ ✓ ✚ ? ↷ ◁ → ◇), what it becomes compiled, how often it ran (gold), what a catch kept (⚑).  *Built.*
3. **play** — a creation runs in this tab, paused and stepped by hand; its call graph, its world beside its code.  *Built (Ants · Pond ·
    Garden · Volcano · Post under `Ghost/Play/`).*
4. **catch** — commission a runner, read other tabs' tapes.
5. **garden** — keep the derived map canonically.
6. **edit** — write anywhere.

What a newcomer does today on `/Desk?G=Land`: press **▶ play Ants** → the code opens seeing, the colony runs, the graph of who-calls-whom
 thickens beside it; 🌍 opens the colony's world; a kind tapped (Ant, Scent) lights every line naming it; ⏸ ⏭ walk it a beat at a time;
  the creation's own header lists *things to try*, each a button.  The page comes back as it was left.
 **And now the tour** (2026-11-28/29, `:pane tour Ants`): the kinds the world has shown, as cards in the order they first appeared — how many
  now and the most ever, what each is ("a number", "a word", "a marker"), the method that makes it a tap away; the ones the code speaks of
   but the world hasn't shown YET (a quest waiting to happen: *"make it rain in Post"*); and the ones no line spells (a riddle: *"where does
    a Sprout come from?"* — the answer is `next[kind]`).  Both groups are ready-made quest material for §3.

## 2. The ideals — in the owner's words (2026-11-22/23, unruled; the paradigm this room is for)

**Names you can speak.**  *"we need to take care to name things on screen in some predictable way, almost machine-readably, so that
 unfamiliar landscapes can still be addressed in language in order to discover more about them in dialectic! aha, that might be a
  breakthrough, an important trick to building out so much different UI..."*

**A gesture that opens another dimension.**  *"some kind of labelling scheme where some gesture (mouse hover and tooltip on desktop,
 perhaps five taps on mobile?) brings up some extra dimension of that thing... finding out from a part of the graph|artifact what is causing
  the graph comes from how the graph is made AND what it is made of, as separable layers..."*

**…but local, casual, cheap.**  *"we don't want big fat labels that one could look up in a distant (lexically, meaning-environmentally)
 `:what <address>`, it has to be casual and efficient inside the locale because that's what it's for. I guess we just make a five-tap thing
  that explodes the dimensions we can find out of some new UI suite capable of doing that without annoying people... it's just about ensuring
   some standard of tooltipping where people get told the name of the tool and if it's fantastically dangerous..."*
 → **The tooltip standard** (to build): every control's tip = *the tool's name* (the verb it runs, e.g. `:catch`) · *what it does, in a
  sentence* · *⚠ if it writes, stops, or reaches another tab*.  The five-tap/hover reveal is the later suite; the standard comes first.
   (My `thing@pane:n` address grammar was the wrong shape — owner: *"I'm not convinced you know how to address everything on screen"*.)

**A patch panel over what is being explored.**  *"I think we need a standard patch-panel-esque mediation of what is being explored..."*

**A tour of one kind of thing, everywhere.**  *"we're after a slightly more cognisant tour of the entire eg %Rock lifecycle as it's
 sprinkled around the code... and that should be able to employ most of the symbolic matter (all in a flux of efficient presentation) on the
  screen to position and give context to the %Rock... the %Rock anywhere in Everything would be shown as little stars, and they should glow
   and flash, all certain colour (gangs of), and there in the clustering of language, with far too many pipes like one of those big
    industrial plants. so we draw it multiple times, sparsely, with controls so one may tune in here and there... Viewabilities..."*
 *"perhaps we should be posing lots of A in this Land? that might be the tuple we generate in an attention span from examining all the
  %Rock"* — and: *"very much editor side rather than the live process entangle."*

**Snakes and ladders.**  *"I want the snakes (callers) and ladders (calls) to be more surfable in codemirror, to feel like we're amongst
 several files looking around, we might need to cluster them nicely"* (technical: HackTe §1).

**The scientist is the client.**  *"this whole workbook thing should be a flock of Wafts, I suppose, and we should journal it... I think
 that was basically happening in LiesLang. then it can mirror places... I guess we subscribe to each other's feeds of the science projects
  we're engaged in... makes sense, the scientist is the client, really."* (technical: HackTe §1)

## 3. TODO — the educational experience

- **Quests** — each creation's *things to try* become checked challenges: the creation swears oaths on its world (as a Book does) and
   the cell ticks them ("rain every 10 beats — do the ants still eat?").  A kid's first Book, never called one.  *Pushable onto a helper.*
- **Creations as Books with notes on the code** — owner: *"these are Books, but the newfangled Story_future sort of Book that has notes on
   the code included! perhaps as a separate Waft... `Story/<Book>/notes.snap`?"* — the namespace is weird (raised in a Lines_ doc by another
    session; not in the tree as of 2026-11-23).  Two creations meeting (Ants carry the seeds the Garden drops) = a third Book compositing them.
- **Parked** (owner 2026-11-23): knobs (*"it'll expand on its own"*), rewind (→ `Story_future.md`: *"various appliances on various
   tabs|nodejs, ie remote controls... the audience has controls for what it's getting blasted with"*), follow-one-ant (§HackTe — a particle
    isn't "touched" knowably without reading the code's IO), make-your-own, sound.

// AtheFishTesting.g — the TOY that Atheory's Books test: Athe_Tank, a small pond with its own turn clock (and its own code digest, which moves on every edit — EntropyArrest §11 mutes that).
//
//  Testing code (never loaded by real applications), kept apart from the test routines in AtheTesting.g so the toy's A
//   can say honestly which code it runs: `A:Athe_Tank`'s %TheACode names this file, and only this file.  The routines call
//    across into it (Athe_Tank_turn).  Pond's rules, from Ghost/Play/Pond.g, which stays the kids' creation.
//  Named Athe_Tank, not AtheTank, so it can't be taken for a Book name (Books match Athe[A-Za-z]+).

IMPORT()
    const HATCH_AT  = 3           // turns an egg takes to hatch
    const GROWN_AT  = 4           // a fish this old can lay eggs
    const LAY_EVERY = 3           // a grown fish lays an egg every this-many turns
    const OLD_AT    = 18          // a fish this old swims away for good
    const HERON_AT  = 9           // the heron comes when there are at least this many fish
    const LEAVES_AT = 3           // the heron leaves when the fish are fewer than this
    const EATS      = 2           // fish the heron eats each turn
    const CROWDED   = 26          // the tank holds no more than this many eggs and fish
    const NAMES = ['minnow', 'perch', 'carp', 'trout', 'roach', 'bream', 'tench', 'dace', 'chub', 'rudd']
// (TheC comes with every compiled .go's header — importing it again here redeclares it and the module fails to load)

//#region the toy — Athe_Tank: Pond's rules on the tank's own clock

// the tank world's own tick: nothing.  The Run House ticks every world it holds; this one moves only when turned.
Athe_Tank(A, w):
    return

// a pond: an A that tanks stand in (A**).  Its world holds what it serves them — %Weather:warm|cold — and it never moves
Athe_Pond(A, w):
    return

// the weather a tank is in: the nearest %Weather walking out through the As it stands in (Theory.g TheA_seek_out).  A tank
//  standing in no pond has none, and lays as it always has; in a cold pond fish don't lay
Athe_Tank_weather(w):
    return this.TheA_seek_out(this.TheA_A(w), { Weather: 1 })?.sc.Weather

// one turn of the tank.  Time is the tank's own: Turns,count is how many turns it has taken, and every egg and fish
//  carries the turn it was born, so its age is a sum anyone can do — never a hidden counter
Athe_Tank_turn(w):
    let turn = (w.o({ Turns: 1 })[0]?.sc.count || 0) + 1
    w.oai({ Turns: 1 }, { count: turn })
    let pit = this.Athe_Tank_pit(w)
    let fish_before = w.o({ Fish: 1 }).length
    if (!w.o({ Egg: 1 }).length && !w.o({ Fish: 1 }).length) {
        // an empty tank starts with two eggs
        w.i({ Egg: this.Athe_Tank_name(w), born: turn })
        w.i({ Egg: this.Athe_Tank_name(w), born: turn })
        return
    }
    // the frontier: by default each pass takes its rows as they stand when the pass starts.  A tank declaring
    //  frontier:turn takes every pass's rows once, as they stood when the turn started, and gone:skip passes over any
    //   of those that have left the tank since (an egg hatched, a fish eaten)
    let at_start = pit.sc.frontier === 'turn' ? { Egg: w.o({ Egg: 1 }), Fish: w.o({ Fish: 1 }) } : {}
    for (const pass of pit.o({ TheAPass: 1 })) {
        let kind = pass.sc.TheAPass
        this.Athe_Tank_pass(w, kind, turn, at_start[kind] || w.o({ [kind]: 1 }), pit.sc.gone === 'skip')
    }
    // the fish changed this turn: the tank tells itself, on every one of its synapses that listens for it (only a turn sends
    //  these — a wake never does, or a heron eating would wake itself).  Sent, so it lands at the boundary, not this move
    let fish_after = w.o({ Fish: 1 }).length
    if (fish_after !== fish_before) {
        for (const synapse of w.o({ TheASynapse: 1 })) {
            if (synapse.sc.on === 'Fish') this.TheA_send(w, synapse.sc.TheASynapse, { turn, fish: fish_after })
        }
    }

// how a turn goes, declared on the tank — a Sunpit written by hand (Atheory_todo §0.2 loop item 3).  Each %TheAPass is
//  "this handler over all of these, before the next"; keys on the %TheASunpit line are its culture (frontier, gone).
//   The tank declares eggs, fish, heron unless whoever stood it declared first.  Plain o() and i(), no rule engine:
//    what a Sunpit would do, made visible
Athe_Tank_pit(w):
    let pit = w.o({ TheASunpit: 'turn' })[0]
    if (!pit) {
        pit = w.i({ TheASunpit: 'turn' })
        for (const kind of ['Egg', 'Fish', 'Heron']) pit.i({ TheAPass: kind })
    }
    return pit

// one pass: its handler over the rows it was given.  Named here, called by name — the order is data, the code that
//  runs for each kind is not
Athe_Tank_pass(w, kind, turn, rows, skip_gone):
    if (kind === 'Egg') {
        for (const egg of rows) {
            if (skip_gone && !w.o().includes(egg)) continue
            this.Athe_Tank_egg(w, egg, turn)
        }
    } else if (kind === 'Fish') {
        for (const fish of rows) {
            if (skip_gone && !w.o().includes(fish)) continue
            this.Athe_Tank_fish(w, fish, turn)
        }
    } else if (kind === 'Heron') {
        this.Athe_Tank_heron(w)
    } else {
        w.oai({ log: 'a pass this tank has no handler for: ' + kind })
    }

// an egg hatches into a fish with the same name, born this turn
Athe_Tank_egg(w, egg, turn):
    if (turn - egg.sc.born >= HATCH_AT) {
        let name = egg.sc.Egg
        w.drop(egg)
        w.i({ Fish: name, born: turn })
    }

// a fish lays eggs once grown, and swims away when old — for good, or, from a tank with a stream axon (%TheAAxon:stream),
//  down the stream: sent with its name and its age, heard by any tank joined from this one (Theory's boundary finds them)
Athe_Tank_fish(w, fish, turn):
    let age = turn - fish.sc.born
    if (age >= OLD_AT) {
        w.drop(fish)
        if (w.o({ TheAAxon: 'stream' }).length) this.TheA_send(w, 'stream', { swims: fish.sc.Fish, age })
    } else if (age >= GROWN_AT && age % LAY_EVERY === 0 && this.Athe_Tank_count(w) < CROWDED && this.Athe_Tank_weather(w) !== 'cold') {
        w.i({ Egg: this.Athe_Tank_name(w), born: turn })
    }

// the heron comes when the tank is full of fish, eats the oldest (the earliest born), and leaves when it is thin
Athe_Tank_heron(w):
    let heron = w.o({ Heron: 1 })[0]
    let fish = w.o({ Fish: 1 })
    if (!heron) {
        if (fish.length >= HERON_AT) w.i({ Heron: 'grey' })
        return
    }
    if (fish.length < LEAVES_AT) {
        w.drop(heron)
        return
    }
    for (let k = 0; k < EATS && fish.length; k++) {
        let oldest = fish.reduce((a, b) => (b.sc.born < a.sc.born ? b : a))
        heron.i({ Ate: oldest.sc.Fish })
        w.drop(oldest)
        fish = fish.filter(f => f !== oldest)
    }
    let meals = heron.o({ Ate: 1 })
    while (meals.length > 5) {
        heron.drop(meals[0])
        meals = heron.o({ Ate: 1 })
    }

// synapses — the tank's inlets (Theory.g, "Moves and the boundary").  A %TheASynapse on the tank is a standing pathway: what it
//  wakes, and how the pulses waiting on it sum.  sum:count runs the wake once per pulse (three clock pulses are three turns);
//   sum:latest runs it once for however many piled up (three "the fish changed" mean one reconsideration).
//  The tank only moves when woken; without synapses it moves only when turned by hand, as before

// one batch of one tank: its move, then the boundary (what it sent lands — on its own synapses too, for the next wake)
Athe_Tank_wake(w):
    this.TheA_move(w, 'Athe_Tank_woken')
    this.TheA_boundary([this.TheA_A(w)].filter(A => A))

// a batch of tanks (A names): each one's move, in the order given — which can't matter — then the boundary
Athe_Tanks_wake(names):
    for (const name of names) {
        let t = this.Athe_Tank_of(name)
        if (t) this.TheA_move(t, 'Athe_Tank_woken')
    }
    this.TheA_boundary(names)

// one tank's move alone, the boundary left for later (Theory's TheA_boundary(names)) — so Story can pause between the moves
//  of a batch (AthePondSynapseOrder)
Athe_Tank_move(name):
    let t = this.Athe_Tank_of(name)
    if (t) this.TheA_move(t, 'Athe_Tank_woken')

// the tank world of an A, by its name — wherever it stands (a tank may stand in a pond, A**)
Athe_Tank_of(name):
    return this.TheA_all(this).find(A => A.sc.A === name)?.o({ w: 'Athe_Tank' })[0]

// what a synapse wakes, named here and called by name — the wiring is data, the code that runs is not
Athe_Tank_woken(w, synapse, pulse):
    let wake = synapse.sc.wake
    if (wake === 'turn') {
        this.Athe_Tank_turn(w)
    } else if (wake === 'heron') {
        this.Athe_Tank_heron(w)
    } else if (wake === 'arrive') {
        this.Athe_Tank_arrive(w, synapse, pulse)
    } else if (wake === 'ask') {
        this.Athe_Tank_ask(w, synapse, pulse)
    } else if (wake === 'eat') {
        this.Athe_Tank_eat(w, synapse, pulse)
    } else if (wake === 'timesup') {
        this.Athe_Tank_timesup(w, synapse, pulse)
    } else {
        w.oai({ log: 'a synapse wakes something this tank has no handler for: ' + wake })
    }

// a fish arriving down a stream.  Time is each tank's own, so what crosses is the fish's AGE, never its born — it's
//  born again on this tank's clock, as old as it was when it left (a tank whose clock is behind gets a fish born before
//   its first turn).  came: says which tank it swam from
Athe_Tank_arrive(w, synapse, pulse):
    let turn = w.o({ Turns: 1 })[0]?.sc.count || 0
    w.i({ Fish: pulse.sc.swims, born: turn - pulse.sc.age, came: synapse.sc.from })

Athe_Tank_count(w):
    return w.o({ Egg: 1 }).length + w.o({ Fish: 1 }).length

// a fresh name for a new egg: a fish's name and a number, so no two are ever confused.  How many names the tank has
//  handed out is a fact it holds (EggsNamed,count), never a key twiddled onto the world line, never .c.  A tank holding
//   %NamesAs:<tag> puts its tag first ("P minnow 1"), so fish that cross between tanks keep names nobody else has.
//  A tank holding %NamesFrom:<A name> reaches into that tank's count instead — the one thing the boundary forbids: it reads and
//   writes another compartment in the middle of a batch, so which woke first shows (AthePondWakeOrder keeps it as the sabotage)
Athe_Tank_name(w):
    let from = w.o({ NamesFrom: 1 })[0]?.sc.NamesFrom
    let namer = (from && this.Athe_Tank_of(from)) || w
    let n = (namer.o({ EggsNamed: 1 })[0]?.sc.count || 0) + 1
    namer.oai({ EggsNamed: 1 }, { count: n })
    let tag = w.o({ NamesAs: 1 })[0]?.sc.NamesAs
    return (tag ? tag + ' ' : '') + NAMES[(n - 1) % NAMES.length] + ' ' + n

// a clock: a compartment whose only move is to tick (Theory.g TheA_run).  Each poke waiting on its synapse is one tick — it
//  counts it (Ticks,count) and sends it on its axon (%TheAAxon:clock), heard by every clock synapse joined from it.  Nothing
//   about time is ambient: a clock nobody pokes never ticks, and nothing joined to it ever moves
Athe_Clock(A, w):
    return

Athe_Clock_woken(w, synapse, pulse):
    let n = (w.o({ Ticks: 1 })[0]?.sc.count || 0) + 1
    w.oai({ Ticks: 1 }, { count: n })
    this.TheA_send(w, 'clock', { tick: n })

// a host: the compartment time comes in by (Theory.g TheA_io).  The outside — a page's timer — says how long it has been
//  (ms) on the host's IO synapse; the host owes that to its beat (%Beat,ms, whoever stood it says; 1000 if not), sends one
//   %TheAAxon:beat per whole beat, and keeps the rest as %Spare,ms for next time — so a timer that fires late or early loses
//    nothing.  The ms are the only thing in the pond that came from outside, and they are on the tape
Athe_Host(A, w):
    return

Athe_Host_woken(w, synapse, pulse):
    let beat = w.o({ Beat: 1 })[0]?.sc.ms || 1000
    let spare = (w.o({ Spare: 1 })[0]?.sc.ms || 0) + (pulse.sc.ms ?? beat)
    let beats = Math.floor(spare / beat)
    spare -= beats * beat
    if (spare) {
        w.oai({ Spare: 1 }, { ms: spare })
    } else {
        for (const old of w.o({ Spare: 1 })) w.drop(old)
    }
    for (let k = 0; k < beats; k++) {
        let n = (w.o({ Beats: 1 })[0]?.sc.count || 0) + 1
        w.oai({ Beats: 1 }, { count: n })
        this.TheA_send(w, 'beat', { beat: n })
    }

// a tank that asks: hungry (a pulse on its hunger synapse), it asks the feeder for food (Theory.g TheA_ask) and holds a wait
//  until the food comes.  It is visited when it gets hungry and when it is fed — never in between
Athe_Tank_ask(w, synapse, pulse):
    this.TheA_ask(w, 'ask', { food: pulse.sc.food || 'worms' }, pulse.sc.within)

// a deadline came back from the Postbox (Theory.g TheA_Postbox): if the wait was still owed, the tank gives up on that food — its
//  decision, counted; a deadline for a wait already answered never comes (the answer revoked it), and one that came anyway is late
Athe_Tank_timesup(w, synapse, pulse):
    if (!pulse.c.owed) return
    let n = (w.o({ GaveUp: pulse.sc.food })[0]?.sc.count || 0) + 1
    w.oai({ GaveUp: pulse.sc.food }, { count: n })

Athe_Tank_eat(w, synapse, pulse):
    let fed = (w.o({ Fed: pulse.sc.food })[0]?.sc.count || 0) + 1
    w.oai({ Fed: pulse.sc.food }, { count: fed })

// a feeder: takes orders on its ask synapse and serves each one a few ticks of its clock later (%Order,due), answering on its
//  fed axon with the asker's wait id — the feeder neither knows nor cares who waits
Athe_Feeder(A, w):
    return

Athe_Feeder_woken(w, synapse, pulse):
    let ticks = w.o({ Ticks: 1 })[0]?.sc.count || 0
    if (synapse.sc.wake === 'order') {
        // a feeder holding %Addressed keeps who asked, and answers them alone (Theory.g TheA_answer)
        let addressed = w.o({ Addressed: 1 }).length && pulse.sc.by
        w.i({ Order: pulse.sc.food, wait: pulse.sc.wait, ...(addressed ? { by: pulse.sc.by } : {}), due: ticks + (w.o({ Slow: 1 })[0]?.sc.ticks || 2) })
    } else if (synapse.sc.wake === 'serve') {
        ticks++
        w.oai({ Ticks: 1 }, { count: ticks })
        for (const order of w.o({ Order: 1 })) {
            if (order.sc.due > ticks) continue
            if (order.sc.by) {
                this.TheA_answer(w, 'fed', order.sc, { food: order.sc.Order })
            } else {
                this.TheA_send(w, 'fed', { food: order.sc.Order, wait: order.sc.wait })
            }
            w.drop(order)
        }
    } else {
        w.oai({ log: 'a synapse wakes something this feeder has no handler for: ' + synapse.sc.wake })
    }
//#endregion

//#region the snail — a J (Theory.g "The Sunpit, run by Theory — and J"; Book AthePondJ)
// a snail grazes: its world holds %Leaf rows and a %Belly; its one Sunpit, graze, passes over Leaf (eats one) and then Belly (how full —
//  watching Leaf, so a turn with no leaf eaten never re-says the belly).  It has no wake of its own: only its Sunpit is reachable
Athe_Snail(A, w):
    return

Athe_Snail_woken(w, synapse, pulse):
    w.oai({ log: 'a snail is reached only through its Sunpits — this synapse names none: ' + synapse.sc.TheASynapse })

Athe_Snail_pass_Leaf(w, rows, pass):
    w.drop(rows[0])
    let n = (w.o({ Eaten: 1 })[0]?.sc.count || 0) + 1
    w.oai({ Eaten: 1 }, { count: n })

Athe_Snail_pass_Belly(w, rows, pass):
    let eaten = w.o({ Eaten: 1 })[0]?.sc.count || 0
    let said = eaten >= 3 ? 'full' : eaten ? 'peckish' : 'empty'
    if (rows[0].sc.Belly !== said) {
        w.drop(rows[0])
        w.i({ Belly: said })
        // a J publishes by axon (it is reached only through its API — what it wants known, it SENDS): a snail that has just got full says so
        if (said === 'full' && w.o({ TheAAxon: 'full' }).length) this.TheA_send(w, 'full', { eaten })
    }

// stand a snail (a J) in holder: its code, its mark, a few leaves, and the Sunpit that is its API
Athe_Snail_stand(holder, name, leaves):
    let A = this.TheA_stand(holder, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Snail')
    A.oai({ TheAJ: 'Snail' })
    let w = A.i({ w: 'Athe_Snail' })
    for (let k = 1; k <= leaves; k++) w.i({ Leaf: String(k) })
    w.i({ Belly: 'empty' })
    let pit = w.i({ TheASunpit: 'graze' })
    pit.i({ TheAPass: 'Leaf' })
    pit.i({ TheAPass: 'Belly', watch: 'Leaf' })
    w.i({ TheASynapse: 'graze', pit: 'graze', sum: 'count' })
    return A

// a thrush — a J that LISTENS for a kind of J: its synapse hears any %TheAJ:Snail (from:J:Snail), each pulse landing as a %Heard row
//  (as:Heard) that its one Sunpit, listen, eats — and sings how many full snails it has heard
Athe_Thrush(A, w):
    return

Athe_Thrush_woken(w, synapse, pulse):
    w.oai({ log: 'a thrush is reached only through its Sunpits — this synapse names none: ' + synapse.sc.TheASynapse })

Athe_Thrush_pass_Heard(w, rows, pass):
    let heard = w.o({ Song: 1 })[0]
    let names = new Set(String(heard?.sc.of || '').split(' ').filter((x) => x))
    for (const r of rows) {
        names.add(String(r.sc.Heard))
        w.drop(r)
    }
    if (heard) w.drop(heard)
    w.i({ Song: names.size + ' full', of: [...names].sort().join(' ') })

Athe_Thrush_stand(holder, name):
    let A = this.TheA_stand(holder, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Thrush')
    A.oai({ TheAJ: 'Thrush' })
    let w = A.i({ w: 'Athe_Thrush' })
    w.i({ TheASunpit: 'listen' }).i({ TheAPass: 'Heard' })
    w.i({ TheASynapse: 'full', from: 'J:Snail', pit: 'listen', as: 'Heard' })
    return A

// the Postbox again, as a J (Theory.g TheA_Postbox is the same job written as one hand handler).  Two inboxes land as rows — letters
//  (as:Letter, from whoever posts) and ticks (as:Tick, from its clock) — and one Sunpit, mail, does the rest in two passes: Letter (a revoke
//   takes back the letter it names; a new letter waits, its `left` set from `in`) then Tick (each tick counts every waiting letter down;
//    one that reaches nought goes back on the due axon, timesup:1).  No dispatch by wake: the rows say what happened, the passes say what to do
Athe_PostJ(A, w):
    return

Athe_PostJ_woken(w, synapse, pulse):
    return

Athe_PostJ_pass_Letter(w, rows, pass):
    for (const r of rows) {
        if (r.sc.revoke) {
            for (const x of w.o({ Letter: 1 })) if (x.sc.wait === r.sc.revoke) w.drop(x)
            w.drop(r)
        } else if (r.sc.left == null) {
            r.sc.left = Number(r.sc.in || 1)
        }
    }

Athe_PostJ_pass_Tick(w, rows, pass):
    let n = rows.length
    for (const r of rows) w.drop(r)
    let ticks = (w.o({ Ticks: 1 })[0]?.sc.count || 0) + n
    w.oai({ Ticks: 1 }, { count: ticks })
    for (const x of w.o({ Letter: 1 })) {
        if (x.sc.left == null) continue
        x.sc.left = Number(x.sc.left) - n
        if (x.sc.left > 0) continue
        let { Letter: _l, left: _f, in: _i, from: _r, wait, ...rest } = x.sc
        this.TheA_send(w, 'due', { wait, timesup: 1, ...rest })
        w.drop(x)
    }

// the tank's turn as passes Theory runs (TheA_sunpit_turn) — the same handlers as Athe_Tank_turn's, one per kind, so a tank can be turned
//  either way and the two compared (Book AthePondJTank).  Turns is the prologue (the clock, and the first two eggs); Heron runs ALWAYS — it
//   is the pass that brings the first heron
Athe_Tank_pass_Turns(w, rows, pass):
    let turn = (w.o({ Turns: 1 })[0]?.sc.count || 0) + 1
    w.oai({ Turns: 1 }, { count: turn })
    if (!w.o({ Egg: 1 }).length && !w.o({ Fish: 1 }).length) {
        w.i({ Egg: this.Athe_Tank_name(w), born: turn })
        w.i({ Egg: this.Athe_Tank_name(w), born: turn })
    }

Athe_Tank_pass_Egg(w, rows, pass):
    let turn = w.o({ Turns: 1 })[0]?.sc.count || 0
    for (const egg of rows) this.Athe_Tank_egg(w, egg, turn)

Athe_Tank_pass_Fish(w, rows, pass):
    let turn = w.o({ Turns: 1 })[0]?.sc.count || 0
    for (const fish of rows) this.Athe_Tank_fish(w, fish, turn)

Athe_Tank_pass_Heron(w, rows, pass):
    this.Athe_Tank_heron(w)

// a hawk — a J that hears any full snail (from:J:Snail, as:Heard) and pecks it: an ADDRESSED pulse (to:<the snail>) on its peck axon.  It
//  never reaches into a snail; whether a peck ends it is the snail's own pass (Athe_Snail_pass_Peck)
Athe_Hawk(A, w):
    return

Athe_Hawk_woken(w, synapse, pulse):
    return

Athe_Hawk_pass_Heard(w, rows, pass):
    for (const r of rows) {
        this.TheA_send(w, 'peck', {}, String(r.sc.Heard))
        let n = (w.o({ Pecked: 1 })[0]?.sc.count || 0) + 1
        w.oai({ Pecked: 1 }, { count: n })
        w.drop(r)
    }

// a snail pecked: it says it is gone — a row in its own world.  Its holder reaps it (Theory.g TheA_reap), at its edge
Athe_Snail_pass_Peck(w, rows, pass):
    for (const r of rows) w.drop(r)
    if (!w.o({ Gone: 1 }).length) w.i({ Gone: 'pecked' })

// a sun — a J whose only way in is a tape (%TheAIO:outside, Theory.g TheA_io): each beat the outside says lands as a %Ray its pass counts.
//  Its door is the outside's: Theory never offers it to a hand (TheA_api)
Athe_Sun(A, w):
    return

Athe_Sun_woken(w, synapse, pulse):
    return

Athe_Sun_pass_Ray(w, rows, pass):
    for (const r of rows) w.drop(r)
    let n = (w.o({ Beats: 1 })[0]?.sc.count || 0) + rows.length
    w.oai({ Beats: 1 }, { count: n })
//#endregion

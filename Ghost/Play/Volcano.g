// Volcano.g — an island that a volcano builds, and burns, and builds again.  Watch it on the land page: type  :pane play Volcano  into the hole.
//
//  Deep under the island the MAGMA pushes harder every step.  When it pushes hard enough the volcano ERUPTS: lava pours out,
//   the birds fly off, and the fire burns some of the plants.  But lava that cools turns into ROCK — new land — so every
//    eruption makes the island bigger.  Seeds blow onto the bare rock and grow; when there are plants, birds come to live,
//     and birds drop more seeds.  The sea, meanwhile, washes the oldest bare rock away.  Fire, rock, green, birds, sea —
//      five rules pushing on each other, and nobody wrote "go round and round".
//
//  Read it with 👁 on (or :pane see) and every line tells you what it does: ✚ makes a particle, ? asks whether one is there,
//   ↷ leaves a call for later, ▶ a method begins, ◇ the program chooses.  The gold numbers are how many times a line has run.
//    Click a → and you follow the program to the method it calls.
//
//  ⏸ on the pane stands a %Paused particle in the island's world, and the first lines of Volcano() read it — that is all a pause is.
//
//  Things to try:
//   · catch the volcano while it is erupting — three steps of fire:   :catch Volcano_burn --when=w:Volcano/Eruption --k=3
//     (each time it is caught, hover the red ⚑ to see who called it and what it found)
//   · catch lava turning into new land — five rocks, and which eruption made each:   :catch e_Volcano_cooled --k=5
//   · every line that talks about lava:   :pane find Lava --in=Ghost/Play/Volcano.g
//   · go to where lava becomes rock — a call that was left for later arrives here:   :pane align e_Volcano_cooled
//   · the busiest methods on the island so far:   :electrode top
//   · the whole island as a graph — who calls whom, and how often:   :pane calls Volcano
//   · BLOW_AT — a stronger mountain that holds more pressure: are the eruptions rarer, or bigger?
//   · LAVA_MORE — a volcano that pours out much more lava: how big does the island get before the sea catches up?
//   · ERODE_CHANCE — a calm sea (try 0): the island grows until MAX_LAND, where the sea gets fierce
//   · BURNS — a fire that burns everything (try 30): do the birds ever come back?
//  (these numbers were tuned so an eruption comes every 26 to 37 steps — about half a minute on the page — the island breathes
//    between 6 and 26 rocks,
//    and the plants and birds come back after every fire — up to five birds)
//   · a lighthouse, a turtle that lays eggs on the beach, a second volcano — the island is yours.

IMPORT()
    const STEP_MS       = 700     // one step of the island, in milliseconds
    const PRESSURE_RISE = 4       // the magma pushes 1 to this-many harder every step
    const BLOW_AT       = 80      // the volcano erupts when the pressure reaches this
    const ERUPTS_FOR    = 4       // steps an eruption lasts
    const LAVA_MIN      = 3       // an eruption pours out at least this many lava flows…
    const LAVA_MORE     = 4       // …and up to this-many more
    const COOLS_AT      = 5       // steps a lava flow takes to cool into rock
    const BURNS         = 2       // plants the fire burns each step of an eruption
    const SEED_CHANCE   = 0.06    // how likely a seed blows onto a bare rock each step
    const BIRD_SEEDS    = 0.04    // …and how much more likely for every bird on the island
    const PLANT_OLD_AT  = 40      // steps a plant lives
    const BIRDS_AT      = 4       // birds come when there are at least this many plants…
    const BIRD_CHANCE   = 0.25    // …one at a time, this likely each step
    const MAX_BIRDS     = 5       // the island has room for this many birds
    const SHORE         = 12      // the sea starts washing rock away when the island is bigger than this…
    const ERODE_CHANCE  = 0.15    // …this likely each step
    const MAX_LAND      = 24      // …and every step, when it is bigger than this
    const ROCKS  = ['black', 'grey', 'red', 'glassy', 'bumpy', 'smooth', 'sharp', 'warm']
    const PLANTS = ['fern', 'moss', 'grass', 'palm', 'vine', 'shrub', 'lichen', 'reed']
    const BIRDS  = ['gull', 'tern', 'puffin', 'booby', 'petrel', 'frigate', 'gannet', 'shag']

// every beat: if it is time for a step, take one.  The island keeps its clock and its counts on one row you can see —
//  %Island — rather than hidden away; dontSnap because it changes every step and no test needs its exact numbers
Volcano(A, w):
    let island = this.Volcano_island(w)
    let now = Date.now()
    if (island.sc.last && now - Number(island.sc.last) < STEP_MS) {
        return
    }
    // A PAUSE IS A PARTICLE: while %Paused stands in the world the island holds still — unless it was given steps to take (⏭)
    let paused = w.o({ Paused: 1 })[0]
    if (paused) {
        let steps = Number(paused.sc.steps || 0)
        if (steps <= 0) return
        paused.sc.steps = '' + (steps - 1)
    }
    island.sc.last = '' + now
    island.sc.beat = '' + (Number(island.sc.beat || 0) + 1)
    this.Volcano_step(w)

// the island's own row: its clock (beat, last) and its counters (born, eruptions)
Volcano_island(w):
    let island = w.o({ Island: 1 })[0]
    if (!island) island = w.i({ Island: 1, beat: '0', dontSnap: 1 })
    return island

// one step older — every rock, plant, lava flow and eruption carries its age where you can read it
Volcano_older(x):
    let age = Number(x.sc.age || 0) + 1
    x.sc.age = '' + age
    return age

// one step of the island: the magma pushes, lava cools, the fire burns, green grows, birds come and go, the sea washes
Volcano_step(w):
    w oai %Crater:smoking
    if (!w.o({ Rock: 1 }).length) {
        // a new island starts as three rocks poking out of the sea
        w.i({ Rock: this.Volcano_name(w, ROCKS), age: '0' })
        w.i({ Rock: this.Volcano_name(w, ROCKS), age: '0' })
        w.i({ Rock: this.Volcano_name(w, ROCKS), age: '0' })
    }
    this.Volcano_magma(w)
    this.Volcano_cool(w)
    this.Volcano_burn(w)
    this.Volcano_grow(w)
    this.Volcano_birds(w)
    this.Volcano_sea(w)

// the magma deep down pushes a little harder every step — and when it is hard enough, the volcano erupts
Volcano_magma(w):
    w oai %Magma:deep
    let magma = w.o({ Magma: 'deep' })[0]
    let pressure = Number(magma.sc.pressure || 0) + 1 + Math.floor(Math.random() * PRESSURE_RISE)
    if (pressure >= BLOW_AT && !w.oa({ Eruption: 1 })) {
        magma.sc.pressure = '0'
        this.Volcano_erupt(w)
    } else {
        magma.sc.pressure = '' + pressure
    }

// BOOM: an eruption stands, lava pours out, and every bird flies away
Volcano_erupt(w):
    let island = this.Volcano_island(w)
    let n = Number(island.sc.eruptions || 0) + 1
    island.sc.eruptions = '' + n
    let name = 'eruption ' + n
    w.i({ Eruption: name, age: '0' })
    let flows = LAVA_MIN + Math.floor(Math.random() * LAVA_MORE)
    for (let k = 0; k < flows; k++) {
        w.i({ Lava: this.Volcano_name(w, ROCKS), from: name, age: '0' })
    }
    for (const bird of w.o({ Bird: 1 })) w.drop(bird)

// lava cools as it gets older; cold lava leaves a call for later, and the new rock appears when that call arrives
Volcano_cool(w):
    for (const lava of w.o({ Lava: 1 })) {
        if (this.Volcano_older(lava) >= COOLS_AT) {
            let rock = lava.sc.Lava
            let from = lava.sc.from
            w.drop(lava)
            this.i_elvisto(w, 'Volcano_cooled', { lava: rock, from: from })
        }
    }

// the lava has cooled (a call left for later, so it arrives as an event): it is ROCK now — the island is bigger
e_Volcano_cooled(A, w, e):
    let name = String(e.sc.lava)
    if (w.oa({ Rock: name })) return
    w.i({ Rock: name, age: '0', from: String(e.sc.from) })

// while the volcano erupts its fire burns plants; then the eruption is over
Volcano_burn(w):
    let eruption = w.o({ Eruption: 1 })[0]
    if (!eruption) return
    for (let k = 0; k < BURNS; k++) {
        let plants = w.o({ Plant: 1 })
        if (!plants.length) break
        let burnt = plants[Math.floor(Math.random() * plants.length)]
        eruption.sc.burnt = String(burnt.sc.Plant)
        w.drop(burnt)
    }
    if (this.Volcano_older(eruption) >= ERUPTS_FOR) {
        w.drop(eruption)
    }

// seeds blow onto bare rock and grow — more of them when birds are here to drop them; old plants die
Volcano_grow(w):
    let chance = SEED_CHANCE + BIRD_SEEDS * w.o({ Bird: 1 }).length
    for (const rock of w.o({ Rock: 1 })) {
        this.Volcano_older(rock)
        if (!this.Volcano_green(w, rock) && Math.random() < chance) {
            w.i({ Plant: this.Volcano_name(w, PLANTS), on: String(rock.sc.Rock), age: '0' })
        }
    }
    for (const plant of w.o({ Plant: 1 })) {
        if (this.Volcano_older(plant) >= PLANT_OLD_AT) w.drop(plant)
    }

// the plant growing on a rock, if there is one
Volcano_green(w, rock):
    return w.o({ Plant: 1 }).find((p) => p.sc.on === rock.sc.Rock)

// birds come to a green island one at a time, never during an eruption, and leave when the green is nearly gone
Volcano_birds(w):
    let plants = w.o({ Plant: 1 }).length
    let birds = w.o({ Bird: 1 })
    if (!w.oa({ Eruption: 1 }) && plants >= BIRDS_AT && birds.length < MAX_BIRDS && Math.random() < BIRD_CHANCE) {
        w.i({ Bird: this.Volcano_name(w, BIRDS) })
    }
    if (plants < BIRDS_AT / 2 && birds.length) {
        w.drop(birds[0])
    }

// the sea washes the oldest bare rock away — now and then on a big island, every step on a huge one
Volcano_sea(w):
    let rocks = w.o({ Rock: 1 })
    if (rocks.length <= SHORE) return
    if (rocks.length <= MAX_LAND && Math.random() >= ERODE_CHANCE) return
    let bare = rocks.filter((r) => !this.Volcano_green(w, r))
    let pick = bare.length ? bare : rocks
    let oldest = pick.reduce((a, b) => (Number(b.sc.age || 0) > Number(a.sc.age || 0) ? b : a))
    let plant = this.Volcano_green(w, oldest)
    if (plant) w.drop(plant)
    w.drop(oldest)
    w oai %see:'the sea took a rock'

// a name for a new rock, lava flow, plant or bird: a word and a number, so no two are ever confused
Volcano_name(w, words):
    let island = this.Volcano_island(w)
    let n = Number(island.sc.born || 0) + 1
    island.sc.born = '' + n
    return words[(n - 1) % words.length] + ' ' + n

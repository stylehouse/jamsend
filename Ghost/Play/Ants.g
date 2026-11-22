// Ants.g — a colony that finds its way by smell.  Watch it on the land page: type  :pane play Ants  into the hole.
//
//  The Garden grew; the Pond had two rules pushing on each other.  An ant colony has something new: ants TELL each other.
//   A scout that finds food walks home leaving a SCENT, and the other ants, smelling it, go straight to the food instead of
//    wandering.  Nobody tells the colony where the food is — the scent does.  Rain washes the scents away, and the colony has
//     to find its food all over again.
//
//  Read it with 👁 on (or :pane see) and every line tells you what it does: ✚ makes a particle, ? asks whether one is there,
//   ↷ leaves a call for later, ▶ a method begins, ◇ the program chooses.  The gold numbers are how many times a line has run.
//    Click a → and you follow the program to the method it calls.
//
//  ⏸ on the pane stands a %Paused particle in the colony's world, and the first lines of Ants() read it — that is all a pause is.
//
//  Things to try:
//   · catch the anteater arriving:   :catch Ants_danger --when=w:Ants/Anteater --k=3
//     (each time it is caught, hover the red ⚑ to see who called it and what it found)
//   · catch the queen being fed — five meals, and who brought each:   :catch e_Ants_fed --k=5
//   · every line that talks about scent:   :pane find Scent --in=Ghost/Play/Ants.g
//   · go to where the queen eats — a call that was left for later arrives here:   :pane align e_Ants_fed
//   · the busiest methods in the colony so far:   :electrode top
//   · the whole colony as a graph — who calls whom, and how often:   :pane calls Ants
//   · RAIN_EVERY — make it rain more often: do the ants still find their food?
//   · SCENT_LASTS — a scent that lasts forever: what happens when a food pile runs out?
//   · EGGS_PER_MEAL — a hungrier queen: does the anteater come sooner?
//   · OLD_AT — ants that live forever: watch the colony explode (try it — then put it back)
//  (these numbers were tuned so the colony rises and falls and the anteater comes about every twenty-five seconds)
//   · a second queen, or a beetle that steals food from the carriers — the colony is yours.

IMPORT()
    const STEP_MS       = 600     // one step of the colony, in milliseconds
    const SCENT_LASTS   = 12      // steps a scent stays before it fades
    const RAIN_EVERY    = 40      // every this-many steps it rains and washes every scent away
    const FIND_CHANCE   = 0.15    // how likely a wandering scout is to stumble on food each step
    const EGGS_PER_MEAL = 4       // meals the queen needs before she lays an egg
    const OLD_AT        = 30      // steps an ant lives before it wanders off for good
    const HATCH_AT      = 4       // steps an egg takes to hatch
    const CROWDED_AT    = 14      // the anteater smells a colony this big
    const LEAVES_AT     = 6       // …and wanders off when it is smaller than this
    const EATS          = 2       // ants the anteater eats each step
    const FOODS = ['apple', 'seed', 'crumb', 'berry', 'honeydew', 'sugar', 'beetle wing', 'pear']
    const NAMES = ['Ada', 'Bo', 'Cy', 'Dot', 'Eli', 'Fen', 'Gus', 'Hal', 'Ivy', 'Jo', 'Kit', 'Lu']

// every beat: if it is time for a step, take one.  The colony keeps its clock and its counts on one row you can see —
//  %Colony — rather than hidden away; dontSnap because it changes every step and no test needs its exact numbers
Ants(A, w):
    let colony = this.Ants_colony(w)
    let now = Date.now()
    if (colony.sc.last && now - Number(colony.sc.last) < STEP_MS) {
        return
    }
    // A PAUSE IS A PARTICLE: while %Paused stands in the world the colony holds still — unless it was given steps to take (⏭)
    let paused = w.o({ Paused: 1 })[0]
    if (paused) {
        let steps = Number(paused.sc.steps || 0)
        if (steps <= 0) return
        paused.sc.steps = '' + (steps - 1)
    }
    colony.sc.last = '' + now
    colony.sc.beat = '' + (Number(colony.sc.beat || 0) + 1)
    this.Ants_step(w)

// the colony's own row: its clock (beat, last) and its counters (born, scents)
Ants_colony(w):
    let colony = w.o({ Colony: 1 })[0]
    if (!colony) colony = w.i({ Colony: 1, beat: '0', dontSnap: 1 })
    return colony

// one step older — every ant, egg and scent carries its age where you can read it
Ants_older(x):
    let age = Number(x.sc.age || 0) + 1
    x.sc.age = '' + age
    return age

// one step of the colony: the queen is there, every ant takes a turn, eggs grow, the weather happens, danger looks in
Ants_step(w):
    w oai %Queen:Ma
    if (!w.o({ Ant: 1 }).length) {
        // a new colony starts with three scouts
        this.Ants_born(w)
        this.Ants_born(w)
        this.Ants_born(w)
    }
    for (const ant of w.o({ Ant: 1 })) {
        if (this.Ants_older(ant) >= OLD_AT) {
            w.drop(ant)
        } else {
            this.Ants_turn(w, ant)
        }
    }
    this.Ants_hatch(w)
    this.Ants_weather(w)
    this.Ants_danger(w)

// one ant's turn — it chooses by what it is doing and what it can smell
Ants_turn(w, ant):
    if (ant.sc.carrying) {
        this.Ants_home(w, ant)
    } else if (w.oa({ Scent: 1 })) {
        this.Ants_follow(w, ant)
    } else {
        this.Ants_wander(w, ant)
    }

// no scent anywhere: wander, and now and then stumble on a pile of food
Ants_wander(w, ant):
    if (Math.random() > FIND_CHANCE) return
    let food = FOODS[Math.floor(Math.random() * FOODS.length)]
    w.oai({ Food: food }).sc.left = '' + (5 + Math.floor(Math.random() * 6))
    this.Ants_take(w, ant, food)

// a scent leads to food — follow the freshest one there
Ants_follow(w, ant):
    let freshest = w.o({ Scent: 1 }).reduce((a, b) => (Number(b.sc.age || 0) < Number(a.sc.age || 0) ? b : a))
    let food = String(freshest.sc.to)
    if (!w.oa({ Food: food })) {
        // the pile is gone — the scent leads nowhere now, so it is wiped
        w.drop(freshest)
        return
    }
    this.Ants_take(w, ant, food)

// pick up one bite and leave a scent on the way home, so the others can find this food too
Ants_take(w, ant, food):
    let pile = w.o({ Food: food })[0]
    let left = Number(pile.sc.left || 0) - 1
    if (left <= 0) {
        w.drop(pile)
    } else {
        pile.sc.left = '' + left
    }
    ant.sc.carrying = food
    let colony = this.Ants_colony(w)
    colony.sc.scents = '' + (Number(colony.sc.scents || 0) + 1)
    w.i({ Scent: colony.sc.scents, to: food, age: '0' })

// home with a bite: drop it, and leave the queen her meal — she eats it on her own turn, a moment later
Ants_home(w, ant):
    let food = ant.sc.carrying
    delete ant.sc.carrying
    this.i_elvisto(w, 'Ants_fed', { food: food, by: ant.sc.Ant })

// the queen's turn to eat (a call left for later, so it arrives as an event); enough meals and she lays an egg
e_Ants_fed(A, w, e):
    let queen = w.o({ Queen: 1 })[0]
    if (!queen) return
    let meals = Number(queen.sc.meals || 0) + 1
    queen.sc.meals = '' + meals
    queen.sc.ate = String(e.sc.food)
    if (meals % EGGS_PER_MEAL === 0) {
        w.i({ Egg: this.Ants_name(w), age: '0' })
    }

// eggs grow up into ants; scents fade with age
Ants_hatch(w):
    for (const egg of w.o({ Egg: 1 })) {
        if (this.Ants_older(egg) >= HATCH_AT) {
            let name = egg.sc.Egg
            w.drop(egg)
            w.i({ Ant: name, age: '0' })
        }
    }
    for (const s of w.o({ Scent: 1 })) {
        if (this.Ants_older(s) >= SCENT_LASTS) w.drop(s)
    }

// now and then it rains, and every trail is washed away
Ants_weather(w):
    if (Number(this.Ants_colony(w).sc.beat) % RAIN_EVERY !== 0) return
    for (const s of w.o({ Scent: 1 })) w.drop(s)
    w oai %see:'it rained — every scent washed away'

// the anteater: comes when the colony is crowded, eats an ant each step, leaves when it is thin
Ants_danger(w):
    let ants = w.o({ Ant: 1 })
    let eater = w.o({ Anteater: 1 })[0]
    if (!eater) {
        if (ants.length >= CROWDED_AT) w.i({ Anteater: 'hungry' })
        return
    }
    if (ants.length < LEAVES_AT) {
        w.drop(eater)
        return
    }
    // the ants furthest from home are the ones it catches — ones carrying food first
    for (let k = 0; k < EATS && ants.length; k++) {
        let victim = ants.find((a) => a.sc.carrying) || ants[ants.length - 1]
        eater.sc.ate = String(victim.sc.Ant)
        w.drop(victim)
        ants = ants.filter((a) => a !== victim)
    }

// a fresh ant — born with its age, so it joins its kin in the world pane
Ants_born(w):
    w.i({ Ant: this.Ants_name(w), age: '0' })

// a name for a new ant or egg: a name and a number, so no two are ever confused
Ants_name(w):
    let colony = this.Ants_colony(w)
    let n = Number(colony.sc.born || 0) + 1
    colony.sc.born = '' + n
    return NAMES[(n - 1) % NAMES.length] + ' ' + n

// AtheTesting.g — Atheory's proof (Ghost/A/Theory.g; spec/Atheory_todo.md §0.2 "The first Atheory tests").
//
//  The test ROUTINES: Book AthePondCode stands the toy (Ghost/A/AtheFishTesting.g) as an A, turns it by hand, and swears
//   what its tree says.
//  Theory.g and AtheFishTesting.g must already be loaded (the runner ghost_loads both beside this file); the Book never loads code itself.

IMPORT()
// (TheC comes with every compiled .go's header — importing it again here redeclares it and the module fails to load)

//#region the test routine — Book AthePondCode

AthePondCode(A,w):
    w oai %req:wrangle,eternal
        await &AthePondCode_drive,w,req
        req%ok = 1

// step 2 stands the toy (with its code) and takes its first turn; steps 3–5 take one turn each, so the snaps show the
//  tank's time passing: two eggs on turn 1, still eggs on 2 and 3, two fish on turn 4
async AthePondCode_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondCode_stand(w)
        if (n >= 3 && n <= 5) this.AthePondCode_turn(w)
    }
    this.AthePondCode_witness(w)

// the toy's A and its world, on this Run House
AthePondCode_A(w):
    return this.o({ A: 'Athe_Tank' })[0] ?? null

AthePondCode_tank(w):
    return this.AthePondCode_A(w)?.o({ w: 'Athe_Tank' })[0] ?? null

AthePondCode_stand(w):
    i %desc:'stand the toy as an A with the code it runs — and take its first turn'
    let old = this.AthePondCode_A(w)
    if (old) this.drop(old)
    let A = this.TheA_stand(this, 'Athe_Tank', ['Ghost/A/AtheFishTesting.g'])
    this.Athe_Tank_turn(A.i({ w: 'Athe_Tank' }))

AthePondCode_turn(w):
    i %desc:'the toy takes one more turn'
    let tank = this.AthePondCode_tank(w)
    if (tank) this.Athe_Tank_turn(tank)

AthePondCode_at(w, n):
    let run = this.c.run
    return (run?.c.step_n ?? 0) >= n

// the witness reads the tree the steps wrote — the tank, its clock, and the A's code rows — never a .c copy
AthePondCode_witness(w):
    let code = this.AthePondCode_A(w)?.o({ TheACode: 'Athe_Tank' })[0]
    let layer = code?.o({ TheALayer: 'Ghost/A/AtheFishTesting.g' })[0]
    let live = this.Lies_ghost_get('Ghost/A/AtheFishTesting.g')
    if (layer && live && layer.sc.dige === live && code.sc.dige === this.TheA_digest(live) && this.AthePondCode_at(w, 2)) {
        this.story_swear(w, 'an A arrives with the digest of the code loaded for it — read off the tree')
    }
    let tank = this.AthePondCode_tank(w)
    let turns = tank?.o({ Turns: 1 })[0]?.sc.count
    let eggs = tank ? tank.o({ Egg: 1 }) : []
    if (turns === 1 && eggs.length === 2 && eggs.every(e => e.sc.born === 1) && this.AthePondCode_at(w, 2)) {
        this.story_swear(w, 'an empty tank plants two eggs on its first turn')
    }
    let fish = tank ? tank.o({ Fish: 1 }) : []
    if (turns === 4 && fish.length === 2 && fish.every(f => f.sc.born === 4) && !tank.o({ Egg: 1 }).length && this.AthePondCode_at(w, 5)) {
        this.story_swear(w, 'the eggs hatch into two fish on the fourth turn')
    }
//#endregion

//#region the test routine — Book AthePondSunpitPassOrder

// three tanks with the same code, each turning in the order it declares (%TheASunpit:turn / %TheAPass, the toy's
//  Sunpit by hand).  Eggs-then-fish and fish-then-eggs come out the same; a heron that looks before the hatch comes a turn
//   late.  The tanks are turned together: step 2 stands them and takes turn 1, step 3 takes turns 2–21, step 4 turn 22
//    (the heron comes to two tanks), step 5 turn 23 (it comes to the third)
AthePondSunpitPassOrder(A,w):
    w oai %req:wrangle,eternal
        await &AthePondSunpitPassOrder_drive,w,req
        req%ok = 1

async AthePondSunpitPassOrder_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondSunpitPassOrder_stand(w)
        if (n === 3) this.AthePondSunpitPassOrder_turns(w, 21)
        if (n === 4) this.AthePondSunpitPassOrder_turns(w, 22)
        if (n === 5) this.AthePondSunpitPassOrder_turns(w, 23)
    }
    this.AthePondSunpitPassOrder_witness(w)

// each tank's A name, and the order it is stood with (null = the order the tank declares for itself)
AthePondSunpitPassOrder_tanks():
    return [
        { name: 'Athe_Tank', order: null },
        { name: 'Athe_Tank_FishFirst', order: ['Fish', 'Egg', 'Heron'] },
        { name: 'Athe_Tank_HeronFirst', order: ['Heron', 'Egg', 'Fish'] },
    ]

AthePondSunpitPassOrder_tank(name):
    return this.o({ A: name })[0]?.o({ w: 'Athe_Tank' })[0] ?? null

AthePondSunpitPassOrder_stand(w):
    i %desc:'stand three tanks with the same code — two of them declaring another order — and take turn one'
    for (const t of this.AthePondSunpitPassOrder_tanks()) this.AthePond_tank_stand(t)

// one tank for a Sunpit Book: its own A running the toy's code, its world, the turn's Sunpit if the Book declares one
//  (t.order, and t.culture for keys on the %TheASunpit line), its synapses if it has any (t.synapses), and its first turn —
//   by hand, or for a joined tank one clock pulse woken
AthePond_tank_stand(t):
    let old = this.o({ A: t.name })[0]
    if (old) this.drop(old)
    let A = this.TheA_stand(this, t.name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank')
    let tank = A.i({ w: 'Athe_Tank' })
    if (t.order) {
        let pit = tank.i({ TheASunpit: 'turn', ...(t.culture || {}) })
        for (const kind of t.order) pit.i({ TheAPass: kind })
    }
    for (const synapse of (t.synapses || [])) tank.i(synapse)
    if (t.synapses) {
        this.AthePond_clock(tank, 1)
        this.Athe_Tank_wake(tank)
    } else {
        this.Athe_Tank_turn(tank)
    }

// the clock, by hand: n pulses on the tank's clock synapse, left waiting until something wakes the tank
AthePond_clock(tank, n):
    let clock = tank.o({ TheASynapse: 'clock' })[0]
    for (let k = 0; k < n; k++) clock?.i({ TheAPulse: 1 })

// turn each named tank until it has taken `upto` turns
AthePond_turns(tanks, upto):
    for (const t of tanks) {
        let tank = this.AthePondSunpitPassOrder_tank(t.name)
        while (tank && (tank.o({ Turns: 1 })[0]?.sc.count || 0) < upto) this.Athe_Tank_turn(tank)
    }

AthePondSunpitPassOrder_turns(w, upto):
    i %desc:'turn every tank up to the turn this step names'
    this.AthePond_turns(this.AthePondSunpitPassOrder_tanks(), upto)

// what a tank holds, one line per row (a heron's line carries its meals), sorted — so two tanks that hold the same things
//  compare equal whatever order their rows were minted in.  Everything but the declared order itself
AthePondSunpitPassOrder_rows(tank):
    let out = []
    for (const c of tank.o()) {
        if (c.sc.TheASunpit) continue
        out.push(JSON.stringify(c.sc) + c.o({ Ate: 1 }).map(meal => ' ate ' + meal.sc.Ate).join(''))
    }
    return out.sort().join('\n')

AthePondSunpitPassOrder_at(n):
    return (this.c.run?.c.step_n ?? 0) >= n

// the witness reads the three tanks' trees, and nothing else
AthePondSunpitPassOrder_witness(w):
    let plain = this.AthePondSunpitPassOrder_tank('Athe_Tank')
    let fishfirst = this.AthePondSunpitPassOrder_tank('Athe_Tank_FishFirst')
    let heronfirst = this.AthePondSunpitPassOrder_tank('Athe_Tank_HeronFirst')
    if (!plain || !fishfirst || !heronfirst) return
    let turns = (tank) => tank.o({ Turns: 1 })[0]?.sc.count
    let declared = plain.o({ TheASunpit: 'turn' })[0]?.o({ TheAPass: 1 }).map(p => p.sc.TheAPass).join(' ')
    if (declared === 'Egg Fish Heron' && this.AthePondSunpitPassOrder_at(2)) {
        this.story_swear(w, 'a tank declares the order its turn takes — eggs then fish then the heron unless told otherwise')
    }
    if (turns(plain) === 22 && turns(heronfirst) === 22 && plain.o({ Heron: 1 }).length && !heronfirst.o({ Heron: 1 }).length && this.AthePondSunpitPassOrder_at(4)) {
        this.story_swear(w, 'a heron that looks before the hatch stays away the turn the hatch calls it — the declared order changes the outcome')
    }
    if (turns(plain) === 23 && turns(fishfirst) === 23 && this.AthePondSunpitPassOrder_rows(plain) === this.AthePondSunpitPassOrder_rows(fishfirst) && heronfirst.o({ Heron: 1 }).length && this.AthePondSunpitPassOrder_at(5)) {
        this.story_swear(w, 'swapping the egg and fish passes changes nothing — a fish hatched this turn is too young to act')
    }
//#endregion

//#region the test routine — Book AthePondSunpitFrontier

// three heron-first tanks that differ only in their frontier — when each pass takes its rows.  Taken at the pass's start
//  (the default) the fish pass never meets a fish the heron just ate.  Taken once at the turn's start, it does: on turn 25
//   the roach and bream the heron ate still lay two eggs.  Taken at the turn's start but skipping what has left (gone:skip),
//    it comes out the same as the default.  Step 2 stands them and takes turn 1, step 3 turns 2–24, step 4 turn 25
AthePondSunpitFrontier(A,w):
    w oai %req:wrangle,eternal
        await &AthePondSunpitFrontier_drive,w,req
        req%ok = 1

async AthePondSunpitFrontier_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondSunpitFrontier_stand(w)
        if (n === 3) this.AthePondSunpitFrontier_turns(w, 24)
        if (n === 4) this.AthePondSunpitFrontier_turns(w, 25)
    }
    this.AthePondSunpitFrontier_witness(w)

AthePondSunpitFrontier_tanks():
    let order = ['Heron', 'Egg', 'Fish']
    return [
        { name: 'Athe_Tank_PassFrontier', order },
        { name: 'Athe_Tank_TurnFrontier', order, culture: { frontier: 'turn' } },
        { name: 'Athe_Tank_TurnFrontierSkipGone', order, culture: { frontier: 'turn', gone: 'skip' } },
    ]

AthePondSunpitFrontier_stand(w):
    i %desc:'stand three heron-first tanks that differ only in when a pass takes its rows — and take turn one'
    for (const t of this.AthePondSunpitFrontier_tanks()) this.AthePond_tank_stand(t)

AthePondSunpitFrontier_turns(w, upto):
    i %desc:'turn every tank up to the turn this step names'
    this.AthePond_turns(this.AthePondSunpitFrontier_tanks(), upto)

// the witness reads the three tanks' trees, and nothing else
AthePondSunpitFrontier_witness(w):
    let pass = this.AthePondSunpitPassOrder_tank('Athe_Tank_PassFrontier')
    let turn = this.AthePondSunpitPassOrder_tank('Athe_Tank_TurnFrontier')
    let skip = this.AthePondSunpitPassOrder_tank('Athe_Tank_TurnFrontierSkipGone')
    if (!pass || !turn || !skip) return
    let turns = (tank) => tank.o({ Turns: 1 })[0]?.sc.count
    if (!(turns(pass) === 25 && turns(turn) === 25 && turns(skip) === 25 && (this.c.run?.c.step_n ?? 0) >= 4)) return
    let ate = (tank) => (tank.o({ Heron: 1 })[0]?.o({ Ate: 1 }) || []).map(meal => meal.sc.Ate)
    let eggs = (tank) => tank.o({ Egg: 1 }).length
    // both herons ate the same four, roach and bream last; the turn-start tank holds two more eggs than the pass-start one
    //  and nothing else differs — those two were laid by the eaten pair (no egg names here: the simulation named them wrong)
    let same_meals = ate(turn).join(' ') === ate(pass).join(' ') && ate(turn).includes('roach 5') && ate(turn).includes('bream 6')
    let named = (tank) => tank.o({ EggsNamed: 1 })[0]?.sc.count || 0
    let fish = (tank) => tank.o({ Fish: 1 }).map(f => f.sc.Fish).sort().join(' ')
    if (same_meals && eggs(turn) === eggs(pass) + 2 && named(turn) === named(pass) + 2 && fish(turn) === fish(pass)) {
        this.story_swear(w, 'a frontier taken at the start of the turn still holds the fish the heron just ate — the eaten roach and bream lay two eggs')
    }
    if (this.AthePondSunpitPassOrder_rows(skip) === this.AthePondSunpitPassOrder_rows(pass)) {
        this.story_swear(w, 'a turn-start frontier that passes over what has left comes out the same as one taken at the start of each pass')
    }
//#endregion

//#region the test routine — Book AthePondCodePush

// CodePush (Theory.g): the toy's file arrives again mid-run and is pushed to the A that holds it.  Story mediates: the push
//  waits on the tank as a %TheACodePush row until the next step lets it through, then arrives as one elvis that stands the
//   code again and thinks once.  A bystander A holding other code (Theory.g) hears nothing.  The same file arriving again
//    stands the same rows — a real version change waits for a way to deliver one inside a Book.
//  Step 2 stands both and takes turn 1; 3 the file arrives; 4 Story lets it through (and the tank turns); 5 it arrives
//   twice; 6 Story lets the two through as one
AthePondCodePush(A,w):
    w oai %req:wrangle,eternal
        await &AthePondCodePush_drive,w,req
        req%ok = 1

// the witness runs before the step's work as well as after: an elvis lands on the tank alone, so what it did is read at
//  the start of the step after
async AthePondCodePush_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    this.AthePondCodePush_witness(w)
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondCodePush_stand(w)
        if (n === 3) this.AthePondCodePush_arrive(w, 1)
        if (n === 4) this.AthePondCodePush_turn(w)
        if (n === 5) this.AthePondCodePush_arrive(w, 2)
        if (n === 6) this.AthePondCodePush_turn(w)
    }
    this.AthePondCodePush_witness(w)

AthePondCodePush_stand(w):
    i %desc:'stand the tank and a bystander holding other code — and take turn one'
    for (const name of ['Athe_Tank', 'Athe_Bystander']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    this.AthePond_tank_stand({ name: 'Athe_Tank' })
    let by = this.TheA_stand(this, 'Athe_Bystander', ['Ghost/A/Theory.g'])
    by.i({ w: 'Athe_Bystander' })

// the toy's file arrives, as Housing.ghostsHaunt would announce it — `times` arrivals before Story lets any through
AthePondCodePush_arrive(w, times):
    let said = times === 1 ? 'once' : times + ' times'
    i %desc:`the toy file arrives ${said} — the push waits on the tank`
    let meta = this.Lang_ghostmeta_name('Ghost/A/AtheFishTesting.g')
    for (let k = 0; k < times; k++) this.TheA_code_push(meta)

AthePondCodePush_turn(w):
    i %desc:'Story lets the push through — and the tank takes one more turn'
    let tank = this.AthePondSunpitPassOrder_tank('Athe_Tank')
    if (tank) this.Athe_Tank_turn(tank)

// the witness reads the two As' trees: what waits on each, what each has taken in, and the tank's code row
AthePondCodePush_witness(w):
    let tank = this.o({ A: 'Athe_Tank' })[0]
    let by = this.o({ A: 'Athe_Bystander' })[0]
    if (!tank || !by) return
    let n = this.c.run?.c.step_n ?? 0
    let waiting = (A) => A.o({ TheACodePush: 1 }).map(p => p.sc.TheACodePush).join(' ')
    let taken = (A) => A.o({ TheACodeTaken: 1 })[0]?.sc.count || 0
    let code = tank.o({ TheACode: 'Athe_Tank' })[0]
    let live = this.Lies_ghost_get('Ghost/A/AtheFishTesting.g')
    let same = !!live && code?.sc.dige === this.TheA_digest(live) && code?.o({ TheALayer: 'Ghost/A/AtheFishTesting.g' })[0]?.sc.dige === live
    if (n === 3 && waiting(tank) === 'Ghost/A/AtheFishTesting.g' && taken(tank) === 0 && !waiting(by) && !taken(by)) {
        this.story_swear(w, 'a pushed file waits on the A that holds it until Story lets it through — an A holding other code hears nothing')
    }
    if (n >= 4 && n <= 5 && !waiting(tank) && taken(tank) === 1 && same && !taken(by)) {
        this.story_swear(w, 'Story lets the push through at the next step — the A takes it in once and the same file stands the same code')
    }
    if (n === 5 && waiting(tank) === 'Ghost/A/AtheFishTesting.g' && taken(tank) === 1) {
        this.story_swear(w, 'a file that arrives twice before Story lets it through waits as one push')
    }
    if (n >= 6 && !waiting(tank) && taken(tank) === 2 && same && !taken(by)) {
        this.story_swear(w, 'two arrivals let through together are taken in once')
    }
//#endregion

//#region the test routine — Book AthePondSynapseSum
// two tanks wired the same but for how their fish synapse sums: a clock synapse wakes a turn once per pulse (sum:count); a fish
//  synapse wakes the heron — once for however many piled up (sum:latest) in one tank, once per pulse (sum:count) in the other.
//   Neither tank has a heron pass in its turn.  A turn whose fish change SENDS on the fish synapse, so the pulse lands at the
//    boundary and wakes the heron at the tank's next move, never inside the move that sent it.
//  Step 2 stands them and wakes one clock pulse (turn 1); step 3 leaves three clock pulses waiting; step 4 wakes them (turn 4:
//   the eggs hatch, one fish pulse lands); step 5 eighteen more and a wake (turn 22: the waiting pulse wakes the heron, and
//    more land); step 6 a wake with nothing on the clock (the piled-up pulses wake the heron, once or once each)
AthePondSynapseSum(A,w):
    w oai %req:wrangle,eternal
        await &AthePondSynapseSum_drive,w,req
        req%ok = 1

async AthePondSynapseSum_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondSynapseSum_stand(w)
        if (n === 3) this.AthePondSynapseSum_pulse(w, 3)
        if (n === 4) this.AthePondSynapseSum_wake(w)
        if (n === 5) this.AthePondSynapseSum_pulse_wake(w, 18)
        if (n === 6) this.AthePondSynapseSum_wake(w)
    }
    this.AthePondSynapseSum_witness(w)

AthePondSynapseSum_tanks():
    let synapses = (sum) => [
        { TheASynapse: 'clock', wake: 'turn', sum: 'count' },
        { TheASynapse: 'fish', on: 'Fish', wake: 'heron', sum },
    ]
    return [
        { name: 'Athe_Tank_Latest', order: ['Egg', 'Fish'], synapses: synapses('latest') },
        { name: 'Athe_Tank_Counted', order: ['Egg', 'Fish'], synapses: synapses('count') },
    ]

AthePondSynapseSum_stand(w):
    i %desc:'stand two joined tanks that differ only in how their fish synapse sums — and wake one clock pulse'
    for (const t of this.AthePondSynapseSum_tanks()) this.AthePond_tank_stand(t)

AthePondSynapseSum_each(fn):
    for (const t of this.AthePondSynapseSum_tanks()) {
        let tank = this.AthePondSunpitPassOrder_tank(t.name)
        if (tank) fn(tank)
    }

AthePondSynapseSum_pulse(w, n):
    i %desc:`${n} clock pulses wait on each tank`
    this.AthePondSynapseSum_each(tank => this.AthePond_clock(tank, n))

AthePondSynapseSum_wake(w):
    i %desc:'wake both tanks'
    this.AthePondSynapseSum_each(tank => this.Athe_Tank_wake(tank))

AthePondSynapseSum_pulse_wake(w, n):
    i %desc:`${n} more clock pulses — and wake both tanks`
    this.AthePondSynapseSum_each(tank => {
        this.AthePond_clock(tank, n)
        this.Athe_Tank_wake(tank)
    })

// the witness reads the tanks' trees: their clocks, what waits on each synapse, what each synapse has woken, the heron
AthePondSynapseSum_witness(w):
    let latest = this.AthePondSunpitPassOrder_tank('Athe_Tank_Latest')
    let counted = this.AthePondSunpitPassOrder_tank('Athe_Tank_Counted')
    if (!latest || !counted) return
    let n = this.c.run?.c.step_n ?? 0
    let turns = (tank) => tank.o({ Turns: 1 })[0]?.sc.count || 0
    let synapse = (tank, name) => tank.o({ TheASynapse: name })[0]
    let waiting = (tank, name) => synapse(tank, name)?.o({ TheAPulse: 1 }).length || 0
    let woke = (tank, name) => synapse(tank, name)?.o({ TheAWoke: 1 })[0]?.sc || {}
    let both = (fn) => fn(latest) && fn(counted)
    if (n === 3 && both(t => turns(t) === 1 && waiting(t, 'clock') === 3)) {
        this.story_swear(w, 'clock pulses wait on the synapse until the tank is woken — they turn nothing by themselves')
    }
    if (n === 4 && both(t => turns(t) === 4 && !waiting(t, 'clock') && woke(t, 'clock').count === 4)) {
        this.story_swear(w, 'three clock pulses woken together make three turns — a synapse summed by count runs once per pulse')
    }
    if (n === 4 && both(t => waiting(t, 'fish') === 1 && !t.o({ Heron: 1 }).length && !woke(t, 'fish').count)) {
        this.story_swear(w, 'a turn that changes the fish sends a pulse — it lands on the fish synapse at the boundary and waits for the next move')
    }
    let l = woke(latest, 'fish')
    let c = woke(counted, 'fish')
    if (n === 6 && l.pulses > 2 && l.pulses === c.pulses && l.count === 2 && c.count === c.pulses) {
        this.story_swear(w, 'pulses piled up on the fish synapse wake a heron summed to the latest once — and one summed by count once per pulse')
    }
//#endregion

//#region the test routine — Book AthePondWakeOrder

// order doesn't leak (Atheory_todo "The first Atheory tests", candidate 3): two tanks with nothing between them come out the
//  same whichever is woken first.  And the sabotage that proves the witness bites: two tanks that name their eggs from one
//   counter (%NamesFrom), with no synapse between them to say so, come out different depending on which woke first.
//  Four pairs, each a P and a Q on a clock synapse: pair 1 wakes P then Q, pair 2 Q then P; pairs 3 and 4 the same, but each Q
//   names from its P.  Step 2 stands them in waking order (each takes turn 1); step 3 wakes eight more clock pulses (turn 9)
AthePondWakeOrder(A,w):
    w oai %req:wrangle,eternal
        await &AthePondWakeOrder_drive,w,req
        req%ok = 1

async AthePondWakeOrder_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondWakeOrder_stand(w)
        if (n === 3) this.AthePondWakeOrder_wake(w, 8)
    }
    this.AthePondWakeOrder_witness(w)

// each pair's tanks, in the order they're woken
AthePondWakeOrder_pairs():
    let tank = (name, from) => ({ name, synapses: [{ TheASynapse: 'clock', wake: 'turn', sum: 'count' }], from })
    return [
        [tank('Athe_Tank_P1'), tank('Athe_Tank_Q1')],
        [tank('Athe_Tank_Q2'), tank('Athe_Tank_P2')],
        [tank('Athe_Tank_P3'), tank('Athe_Tank_Q3', 'Athe_Tank_P3')],
        [tank('Athe_Tank_Q4', 'Athe_Tank_P4'), tank('Athe_Tank_P4')],
    ]

// stand every tank first (a Q that names from its P must find it), then wake them pair by pair in waking order
AthePondWakeOrder_stand(w):
    i %desc:'stand four pairs of tanks — two pairs sharing a name counter — and wake each in its pair order'
    for (const pair of this.AthePondWakeOrder_pairs()) {
        for (const t of pair) {
            let old = this.o({ A: t.name })[0]
            if (old) this.drop(old)
            let A = this.TheA_stand(this, t.name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank')
            let tank = A.i({ w: 'Athe_Tank' })
            for (const synapse of t.synapses) tank.i(synapse)
            if (t.from) tank.i({ NamesFrom: t.from })
        }
    }
    this.AthePondWakeOrder_wake(w, 1)

AthePondWakeOrder_wake(w, n):
    if (n > 1) {
        i %desc:`${n} more clock pulses — each pair woken in its order`
    }
    for (const pair of this.AthePondWakeOrder_pairs()) {
        for (const t of pair) {
            let tank = this.AthePondSunpitPassOrder_tank(t.name)
            if (!tank) continue
            this.AthePond_clock(tank, n)
            this.Athe_Tank_wake(tank)
        }
    }

// the witness compares each P and Q with its twin in the other waking order, row by row (a tank's %NamesFrom says which
//  tank it names from, so it's left out of the comparison)
AthePondWakeOrder_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    if (n !== 3) return
    let tank = (name) => this.AthePondSunpitPassOrder_tank(name)
    let names = ['P1', 'Q1', 'P2', 'Q2', 'P3', 'Q3', 'P4', 'Q4']
    let tanks = {}
    for (const k of names) tanks[k] = tank('Athe_Tank_' + k)
    if (names.some(k => !tanks[k] || tanks[k].o({ Turns: 1 })[0]?.sc.count !== 9)) return
    let rows = (k) => this.AthePondSunpitPassOrder_rows(tanks[k]).split('\n').filter(l => !l.includes('NamesFrom')).join('\n')
    if (rows('P1') === rows('P2') && rows('Q1') === rows('Q2')) {
        this.story_swear(w, 'two tanks with nothing between them come out the same whichever is woken first')
    }
    if (rows('P3') !== rows('P4') && rows('Q3') !== rows('Q4')) {
        this.story_swear(w, 'two tanks sharing a name counter with no synapse to say so leak which woke first — their eggs swap names')
    }
//#endregion

//#region the test routine — Book AthePondSynapseOrder
// stopping between moves changes nothing.  A batch is moves then the boundary; a move sees only its own rows and its inbox,
//  and what it sends waits in its outbox until the boundary.  So Story may pause between the moves of a batch for as long as
//   it likes.  Two pairs, each P streaming into Q (P stood nine turns ahead, tagged names): pair 5 is woken whole every step;
//    pair 6's crossing batch is taken one move per Story step — P moves (step 3), Q moves (step 4: P's two old fish sit in P's
//     outbox), the boundary (step 5).  Step 6 wakes both pairs whole once more, in opposite orders, and the fish arrive
AthePondSynapseOrder(A,w):
    w oai %req:wrangle,eternal
        await &AthePondSynapseOrder_drive,w,req
        req%ok = 1

async AthePondSynapseOrder_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondSynapseOrder_stand(w)
        if (n === 3) this.AthePondSynapseOrder_three(w)
        if (n === 4) this.AthePondSynapseOrder_four(w)
        if (n === 5) this.AthePondSynapseOrder_five(w)
        if (n === 6) this.AthePondSynapseOrder_six(w)
    }
    this.AthePondSynapseOrder_witness(w)

// a P streaming into a Q: P nine turns ahead, both on clocks, names tagged so a fish that crosses keeps a name nobody else has
AthePond_stream_pair(P_name, Q_name, back, holder):
    let H = holder || this
    for (const name of [P_name, Q_name]) {
        let old = H.o({ A: name })[0]
        if (old) H.drop(old)
    }
    let P = this.TheA_stand(H, P_name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    P.i({ TheASynapse: 'clock', wake: 'turn', sum: 'count' })
    P.i({ TheAAxon: 'stream' })
    P.i({ NamesAs: 'P' })
    if (back) P.i({ TheASynapse: 'stream', from: Q_name, wake: 'arrive', sum: 'count' })
    this.AthePond_clock(P, 9)
    this.Athe_Tank_wake(P)
    let Q = this.TheA_stand(H, Q_name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    Q.i({ TheASynapse: 'clock', wake: 'turn', sum: 'count' })
    Q.i({ TheASynapse: 'stream', from: P_name, wake: 'arrive', sum: 'count' })
    Q.i({ NamesAs: 'Q' })
    if (back) Q.i({ TheAAxon: 'stream' })

// n clock pulses on each of these tanks
AthePond_clocks(names, n):
    for (const name of names) this.AthePond_clock(this.Athe_Tank_of(name), n)

AthePondSynapseOrder_stand(w):
    i %desc:'stand two pairs — P streaming into Q nine turns behind — and wake each pair whole'
    for (const k of ['5', '6']) {
        this.AthePond_stream_pair('Athe_Tank_P' + k, 'Athe_Tank_Q' + k)
        this.AthePond_clocks(['Athe_Tank_P' + k, 'Athe_Tank_Q' + k], 1)
        this.Athe_Tanks_wake(['Athe_Tank_P' + k, 'Athe_Tank_Q' + k])
    }

AthePondSynapseOrder_three(w):
    i %desc:'12 clock pulses each — pair 5 woken whole and in pair 6 only P moves'
    this.AthePond_clocks(['Athe_Tank_P5', 'Athe_Tank_Q5', 'Athe_Tank_P6', 'Athe_Tank_Q6'], 12)
    this.Athe_Tanks_wake(['Athe_Tank_P5', 'Athe_Tank_Q5'])
    this.Athe_Tank_move('Athe_Tank_P6')

AthePondSynapseOrder_four(w):
    i %desc:'pair 6 — Q moves while what P sent waits in its outbox'
    this.Athe_Tank_move('Athe_Tank_Q6')

AthePondSynapseOrder_five(w):
    i %desc:'pair 6 — the boundary'
    this.TheA_boundary(['Athe_Tank_P6', 'Athe_Tank_Q6'])

AthePondSynapseOrder_six(w):
    i %desc:'one clock pulse each — pair 5 woken Q first and pair 6 P first'
    this.AthePond_clocks(['Athe_Tank_P5', 'Athe_Tank_Q5', 'Athe_Tank_P6', 'Athe_Tank_Q6'], 1)
    this.Athe_Tanks_wake(['Athe_Tank_Q5', 'Athe_Tank_P5'])
    this.Athe_Tanks_wake(['Athe_Tank_P6', 'Athe_Tank_Q6'])

// one tank as rows, its pair's names written plain, so the two pairs compare
AthePond_pair_rows(name, pair):
    let rows = this.AthePondSunpitPassOrder_rows(this.Athe_Tank_of(name))
    for (const [from, to] of pair) rows = rows.split(from).join(to)
    return rows

AthePondSynapseOrder_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let P6 = this.Athe_Tank_of('Athe_Tank_P6')
    let Q6 = this.Athe_Tank_of('Athe_Tank_Q6')
    if (!P6 || !Q6) return
    let came = (t) => t.o({ Fish: 1 }).filter(f => f.sc.came).length
    if (n === 4 && this.TheA_outbox(P6).length === 2 && !Q6.o({ TheASynapse: 'stream' })[0]?.o({ TheAPulse: 1 }).length && !came(Q6)) {
        this.story_swear(w, 'between moves what a tank sent waits in its own outbox — nobody hears it before the boundary')
    }
    let same = () => {
        let five = [['Athe_Tank_P5', 'P'], ['Athe_Tank_Q5', 'Q']]
        let six = [['Athe_Tank_P6', 'P'], ['Athe_Tank_Q6', 'Q']]
        return this.AthePond_pair_rows('Athe_Tank_P5', five) === this.AthePond_pair_rows('Athe_Tank_P6', six)
            && this.AthePond_pair_rows('Athe_Tank_Q5', five) === this.AthePond_pair_rows('Athe_Tank_Q6', six)
    }
    if (n === 5 && same()) {
        this.story_swear(w, 'a batch taken one move at a time — Story pausing between the moves — comes out the same as one taken whole')
    }
    if (n === 6 && same() && came(Q6) === 2) {
        this.story_swear(w, 'woken in opposite orders the two pairs still come out the same — the fish arrive in both')
    }
//#endregion

//#region the test routine — Book AthePondStream
// a pulse that carries something: P has a stream axon and Q a synapse from it.  A fish too old for P is sent down it with its
//  name and its age, lands on Q's synapse at the boundary, and arrives at Q's next move.  The tanks keep their own clocks — P is
//   stood nine turns ahead — so what crosses is the fish's age, and it is born again on Q's clock (Athe_Tank_arrive).
//  Step 2 stands the pair (P 10, Q 1); step 3 eleven pulses (P 21, Q 12: nothing has crossed); step 4 one (P 22: its first two
//   fish are eighteen, sent, waiting on Q's synapse); step 5 one (Q 13 then they arrive); step 6 one (Q 14: they are nineteen by
//    Q's clock and leave it, though Q's own first fish are ten)
AthePondStream(A,w):
    w oai %req:wrangle,eternal
        await &AthePondStream_drive,w,req
        req%ok = 1

async AthePondStream_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondStream_stand(w)
        if (n === 3) this.AthePondStream_wake(w, 11)
        if (n >= 4) this.AthePondStream_wake(w, 1)
    }
    this.AthePondStream_witness(w)

AthePondStream_stand(w):
    i %desc:'stand P nine turns ahead with Q downstream of it — and wake both'
    this.AthePond_stream_pair('Athe_Tank_P', 'Athe_Tank_Q')
    this.AthePondStream_wake(w, 1)

// n clock pulses on each tank, then one batch, asked Q first (it can't matter)
AthePondStream_wake(w, n):
    if (n > 1) {
        i %desc:`${n} clock pulses each — one batch`
    } else if (this.c.run?.c.step_n > 2) {
        i %desc:'one clock pulse each — one batch'
    }
    this.AthePond_clocks(['Athe_Tank_Q', 'Athe_Tank_P'], n)
    this.Athe_Tanks_wake(['Athe_Tank_Q', 'Athe_Tank_P'])

AthePondStream_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let P = this.Athe_Tank_of('Athe_Tank_P')
    let Q = this.Athe_Tank_of('Athe_Tank_Q')
    if (!P || !Q) return
    let turns = (t) => t.o({ Turns: 1 })[0]?.sc.count || 0
    let came = Q.o({ Fish: 1 }).filter(f => f.sc.came === 'Athe_Tank_P')
    let stream = Q.o({ TheASynapse: 'stream' })[0]
    let waiting = stream?.o({ TheAPulse: 1 }) || []
    let first = ['P minnow 1', 'P perch 2']
    if (n === 3 && turns(P) === 21 && turns(Q) === 12 && !waiting.length && !stream?.o({ TheAWoke: 1 }).length && !came.length) {
        this.story_swear(w, 'a stream carries nothing while the fish upstream are young — the tank downstream holds only its own')
    }
    if (n === 4 && turns(P) === 22 && waiting.length === 2 && waiting.every(p => first.includes(p.sc.swims) && p.sc.age === 18)
        && first.every(name => !P.o({ Fish: name }).length) && !came.length) {
        this.story_swear(w, 'a fish too old for one tank is sent down the stream — gone from the first and waiting on the synapse into the next')
    }
    if (n === 5 && turns(Q) === 14 && came.length === 2 && came.every(f => turns(Q) - f.sc.born === 18 && f.sc.born < 0)) {
        this.story_swear(w, 'a fish keeps its age crossing to a tank on another clock — born on that clock before its first turn')
    }
    if (n === 6 && turns(Q) === 15 && !came.length && stream?.o({ TheAWoke: 1 })[0]?.sc.pulses === 2) {
        let own = Q.o({ Fish: 1 }).map(f => turns(Q) - f.sc.born)
        if (own.length && Math.max(...own) < 18) {
            this.story_swear(w, 'the old fish leave the tank downstream on its next turn — while its own oldest are far younger')
        }
    }
//#endregion

//#region the test routine — Book AthePondLoop
// a loop of synapses: each tank streams into the other.  With the boundary there's nothing to order — no move sees another move
//  of its batch — so a loop is simply two batches round.  Pair 7 is woken P first, pair 8 Q first, every batch; P stood nine
//   turns ahead of Q, names tagged.  Step 2 stands them (P 10, Q 1); step 3 twelve pulses (P 22: its first two fish are old
//    and go down to Q); step 4 eight more (P 30 — they have been round)
AthePondLoop(A,w):
    w oai %req:wrangle,eternal
        await &AthePondLoop_drive,w,req
        req%ok = 1

async AthePondLoop_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondLoop_stand(w)
        if (n === 3) this.AthePondLoop_wake(w, 12)
        if (n === 4) this.AthePondLoop_wake(w, 8)
    }
    this.AthePondLoop_witness(w)

AthePondLoop_pairs():
    return [
        { pair: '7', P: 'Athe_Tank_P7', Q: 'Athe_Tank_Q7', asked: ['Athe_Tank_P7', 'Athe_Tank_Q7'] },
        { pair: '8', P: 'Athe_Tank_P8', Q: 'Athe_Tank_Q8', asked: ['Athe_Tank_Q8', 'Athe_Tank_P8'] },
    ]

AthePondLoop_stand(w):
    i %desc:'stand two looped pairs with P nine turns ahead of Q — and wake each in its own order'
    for (const p of this.AthePondLoop_pairs()) this.AthePond_stream_pair(p.P, p.Q, true)
    this.AthePondLoop_wake(w, 1)

// n clock pulses on each tank, then each pair's batch in its asked order
AthePondLoop_wake(w, n):
    if (n > 1) {
        i %desc:`${n} clock pulses each — each pair woken in its own order`
    }
    for (const p of this.AthePondLoop_pairs()) {
        this.AthePond_clocks(p.asked, n)
        this.Athe_Tanks_wake(p.asked)
    }

// where P7's first two fish are now: in a tank (age by that tank's clock) or on a stream synapse (the age it left with)
AthePondLoop_where(p, name):
    for (const k of ['P', 'Q']) {
        let t = this.Athe_Tank_of(p[k])
        let turns = t.o({ Turns: 1 })[0]?.sc.count || 0
        let fish = t.o({ Fish: name })[0]
        if (fish) return { at: k, age: turns - fish.sc.born }
        let pulse = t.o({ TheASynapse: 'stream' })[0]?.o({ TheAPulse: 1 }).find(pl => pl.sc.swims === name)
        if (pulse) return { at: 'synapse into ' + k, age: pulse.sc.age }
    }
    return null

AthePondLoop_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    if (n !== 4) return
    let [seven, eight] = this.AthePondLoop_pairs()
    if ([seven, eight].some(p => this.Athe_Tank_of(p.P)?.o({ Turns: 1 })[0]?.sc.count !== 30)) return
    let plain = (p) => [[p.P, 'P'], [p.Q, 'Q']]
    if (this.AthePond_pair_rows(seven.P, plain(seven)) === this.AthePond_pair_rows(eight.P, plain(eight))
        && this.AthePond_pair_rows(seven.Q, plain(seven)) === this.AthePond_pair_rows(eight.Q, plain(eight))) {
        this.story_swear(w, 'a loop of synapses needs no order — asked either way the two pairs come out the same')
    }
    let found = ['P minnow 1', 'P perch 2'].map(name => this.AthePondLoop_where(seven, name))
    if (found.every(f => f && f.age >= 18)) {
        w.oai({ FirstFish: '7' }, { at: found.map(f => f.at).join(' and '), age: found.map(f => f.age).join(' ') })
        this.story_swear(w, 'the first two fish go round the loop and are never lost — always in a tank or on the synapse between — still old')
    }
//#endregion

//#region the test routine — Book AthePondTurns

// the Turn, by hand: a tank holding %TheAWas,keep:3 commits one %TheATurn each time a synapse wakes it — which synapse, how
//  many pulses, the code it ran under, and what changed across it (%TheANeu, %TheAGoner).  Step 2 stands it and wakes one
//   clock pulse (the two eggs); step 3 three (the eggs hatch: one Turn, three pond turns); step 4 nine (two eggs are laid
//    and hatch inside the wake, so they show only as fish); steps 5 and 6 one each (nothing changes, still a Turn — and
//     the first two Turns drop)
AthePondTurns(A,w):
    w oai %req:wrangle,eternal
        await &AthePondTurns_drive,w,req
        req%ok = 1

async AthePondTurns_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondTurns_stand(w)
        if (n === 3) this.AthePondTurns_wake(w, 3)
        if (n === 4) this.AthePondTurns_wake(w, 9)
        if (n === 5) this.AthePondTurns_wake(w, 1)
        if (n === 6) this.AthePondTurns_wake(w, 1)
    }
    this.AthePondTurns_witness(w)

AthePondTurns_stand(w):
    i %desc:'stand a tank that keeps its last three Turns — and wake one clock pulse'
    let old = this.o({ A: 'Athe_Tank_Was' })[0]
    if (old) this.drop(old)
    let tank = this.TheA_stand(this, 'Athe_Tank_Was', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    tank.i({ TheASynapse: 'clock', wake: 'turn', sum: 'count' })
    tank.i({ TheAWas: 1, keep: 3 })
    this.AthePond_clock(tank, 1)
    this.Athe_Tank_wake(tank)

AthePondTurns_wake(w, n):
    if (n > 1) {
        i %desc:`${n} clock pulses — woken together`
    } else {
        i %desc:'one clock pulse'
    }
    let tank = this.AthePondSunpitPassOrder_tank('Athe_Tank_Was')
    this.AthePond_clock(tank, n)
    this.Athe_Tank_wake(tank)

AthePondTurns_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let tank = this.AthePondSunpitPassOrder_tank('Athe_Tank_Was')
    let was = tank?.o({ TheAWas: 1 })[0]
    if (!was) return
    let turns = was.o({ TheATurn: 1 })
    let last = turns[turns.length - 1]
    let rows = (turn, kind) => turn.o({ [kind]: 1 }).map(r => r.sc[kind] + ' ' + r.sc.of).sort().join(', ')
    let clock = tank.o({ Turns: 1 })[0]?.sc.count
    if (n === 3 && was.sc.made === 2 && last?.sc.pulses === 3 && clock === 4) {
        this.story_swear(w, 'three clock pulses woken together make one Turn — while the pond clock moves three')
    }
    if (n === 3 && rows(last, 'TheAGoner') === 'Egg minnow 1, Egg perch 2' && rows(last, 'TheANeu') === 'Fish minnow 1, Fish perch 2') {
        this.story_swear(w, 'a Turn says what changed across it — the two eggs gone and the two fish they hatched into')
    }
    let code = this.o({ A: 'Athe_Tank_Was' })[0]?.o({ TheACode: 1 })[0]?.sc.dige
    if (n === 3 && code && turns.every(turn => turn.sc.code_dige === code)) {
        this.story_swear(w, 'every Turn names the code it ran under — the digest its A holds')
    }
    if (n === 4 && last?.sc.pulses === 9) {
        let neu = rows(last, 'TheANeu')
        let laid_and_hatched = ['carp 3', 'trout 4'].every(name => neu.includes('Fish ' + name) && !neu.includes('Egg ' + name))
        if (laid_and_hatched && !rows(last, 'TheAGoner')) {
            this.story_swear(w, 'eggs laid and hatched inside one wake show only as the fish they became — a Turn is what changed across it')
        }
    }
    if (n === 6 && was.sc.made === 5 && turns.map(turn => turn.sc.TheATurn).join() === '3,4,5' && !last.o().length) {
        this.story_swear(w, 'a Turn that changes nothing is still a Turn — and only the last three are kept')
    }
//#endregion

//#region the test routine — Book AthePondTurnReaders

// readers behind the history: "Turns drop when no reader is behind them".  The tank keeps two Turns (keep:2) and has two
//  readers — eye reads every step, slow reads once at the end.  Until slow catches up, every Turn it hasn't read stays,
//   whatever keep says; once it has, all but the last drop.  The routine notes what each reader got (%ReadBy).
//  Step 2 stands it and wakes one pulse (Turn 1); step 3 three pulses (Turn 2); step 4 nine (Turn 3); step 5 slow reads
AthePondTurnReaders(A,w):
    w oai %req:wrangle,eternal
        await &AthePondTurnReaders_drive,w,req
        req%ok = 1

async AthePondTurnReaders_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondTurnReaders_stand(w)
        if (n === 3) this.AthePondTurnReaders_wake(w, 3)
        if (n === 4) this.AthePondTurnReaders_wake(w, 9)
        if (n === 5) this.AthePondTurnReaders_slow(w)
    }
    this.AthePondTurnReaders_witness(w)

AthePondTurnReaders_tank():
    return this.AthePondSunpitPassOrder_tank('Athe_Tank_Read')

AthePondTurnReaders_stand(w):
    i %desc:'stand a tank that keeps two Turns with two readers — eye reads every step and slow waits — and wake one pulse'
    let old = this.o({ A: 'Athe_Tank_Read' })[0]
    if (old) this.drop(old)
    let tank = this.TheA_stand(this, 'Athe_Tank_Read', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    tank.i({ TheASynapse: 'clock', wake: 'turn', sum: 'count' })
    let was = tank.i({ TheAWas: 1, keep: 2 })
    was.i({ TheAReader: 'eye' })
    was.i({ TheAReader: 'slow' })
    this.AthePond_clock(tank, 1)
    this.Athe_Tank_wake(tank)
    this.AthePondTurnReaders_read(w, 'eye')

// n clock pulses woken together, then eye reads
AthePondTurnReaders_wake(w, n):
    i %desc:`${n} clock pulses woken together — eye reads`
    let tank = this.AthePondTurnReaders_tank()
    this.AthePond_clock(tank, n)
    this.Athe_Tank_wake(tank)
    this.AthePondTurnReaders_read(w, 'eye')

AthePondTurnReaders_slow(w):
    i %desc:'slow reads at last'
    this.AthePondTurnReaders_read(w, 'slow')

// one reader reads; what it got is noted on the routine's world
AthePondTurnReaders_read(w, name):
    let got = this.TheA_read(this.AthePondTurnReaders_tank(), name)
    w.oai({ ReadBy: name }, { turns: got.map(turn => turn.sc.TheATurn).join(' ') || 'none' })

AthePondTurnReaders_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let was = this.AthePondTurnReaders_tank()?.o({ TheAWas: 1 })[0]
    if (!was) return
    let kept = was.o({ TheATurn: 1 }).map(turn => turn.sc.TheATurn).join(' ')
    let at = (name) => was.o({ TheAReader: name })[0]?.sc.at
    if (n === 4 && was.sc.keep === 2 && kept === '1 2 3' && at('eye') === '3' && !at('slow')) {
        this.story_swear(w, 'a Turn a reader has not read stays — though the history keeps only two')
    }
    if (n === 5 && w.o({ ReadBy: 'slow' })[0]?.sc.turns === '1 2 3' && kept === '2 3') {
        this.story_swear(w, 'the slowest reader holds the history — when it catches up it reads all three and all but the last two drop')
    }
//#endregion
//#region the test routine — Book AthePondTendril

// tendrils — consistent eventing (Theory.g TENDRILS, Atheory_todo "Tendrils").  A House holding %TheATendrils traces its events:
//  every pulse carries from: (the Turn that sent it, or the Heard that brought it in) and every Turn keeps an %TheAAte per pulse
//   it ate.  The pond: Host hears the outside (IO) and beats Clock_A, which ticks K_P (sum:count) and K_Q (sum:latest) — a
//    fan-out of two.  Every compartment keeps Turns; Host and the clock keep only two.
//  Step 2 the outside says 2300 ms — four beats — and runs from Host: the chain is followed forward from the Heard and back from
//   K_Q.  Step 3 the outside says 500 ms four times, a run each, so Host's and the clock's first Turns trim — and the tanks'
//    first Turns still say where they came from.  Step 4 turns timing on (%TheATiming) and says 2300 ms again: every run, round,
//     Turn and Ate group says when (relative to the run's start) and for how long, as a %TheATime child the toc's Entcase drops
//      from the snap — the numbers differ every run — and the routine swears the nesting from the exact .c times
AthePondTendril(A,w):
    w oai %req:wrangle,eternal
        await &AthePondTendril_drive,w,req
        req%ok = 1

async AthePondTendril_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondTendril_stand(w)
        if (n === 3) this.AthePondTendril_trim(w)
        if (n === 4) this.AthePondTendril_time(w)
    }
    this.AthePondTendril_witness(w)

AthePondTendril_stand(w):
    w.i({ desc: 'stand Host beating Clock_A which ticks K_P by count and K_Q by latest — tendrils on — the outside says 2300 ms' })
    for (const name of ['Host', 'Clock_A', 'K_P', 'K_Q']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    this.oai({ TheATendrils: 1 })
    let h = this.TheA_stand(this, 'Host', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Host').i({ w: 'Athe_Host' })
    h.i({ Beat: 1, ms: 500 })
    h.i({ TheAIO: 'outside' })
    h.i({ TheASynapse: 'outside', wake: 'hear', sum: 'count' })
    h.i({ TheAAxon: 'beat' })
    h.i({ TheAWas: 1, keep: 2 })
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'beat', from: 'Host', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    c.i({ TheAWas: 1, keep: 2 })
    for (const [name, sum] of [['K_P', 'count'], ['K_Q', 'latest']]) {
        let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum })
        t.i({ TheAWas: 1, keep: 9 })
    }
    this.TheA_io('Host', 'outside', { ms: 2300 })
    this.TheA_run(w, null, ['Host'])
    w.oai({ Chain: 'forward' }, { path: this.AthePondTendril_forward('Host/Athe_Host/Heard1') })
    w.oai({ Chain: 'back' }, { path: this.AthePondTendril_back('K_Q/Athe_Tank/Turn1') })

AthePondTendril_trim(w):
    w.i({ desc: 'the outside says 500 ms four times — a run each — Host and the clock keep only two Turns' })
    for (let k = 0; k < 4; k++) {
        this.TheA_io('Host', 'outside', { ms: 500 })
        this.TheA_run(w, null, ['Host'])
    }
    w.oai({ Chain: 'back' }, { path: this.AthePondTendril_back('K_Q/Athe_Tank/Turn1') })

AthePondTendril_time(w):
    w.i({ desc: 'timing on — the outside says 2300 ms — every run round Turn and Ate says when and how long' })
    this.oai({ TheATiming: 1 })
    this.TheA_io('Host', 'outside', { ms: 2300 })
    let run = this.TheA_run(w, null, ['Host'])
    // the nesting, from the exact times on .c: each Turn this run inside the round it says it moved in, each round inside the
    //  run, each Ate group sent inside the Turn that sent it (when that Turn is still kept)
    let rounds = run.o({ TheARound: 1 })
    let inside = (a, b) => a.c.t0 >= b.c.t0 && a.c.t1 <= b.c.t1
    let bad = []
    let turns = 0
    let ates = 0
    for (const r of rounds) {
        if (!inside(r, run)) bad.push('round ' + r.sc.TheARound)
    }
    for (const name of ['Host', 'Clock_A', 'K_P', 'K_Q']) {
        let tw = this.o({ A: name })[0]?.o({ w: 1 })[0]
        let last = tw?.o({ TheAWas: 1 })[0]?.o({ TheATurn: 1 }).filter(t => t.c.t0 >= run.c.t0) || []
        for (const turn of last) {
            turns++
            let r = rounds.find(r => String(r.sc.TheARound) === String(turn.sc.round))
            if (!r || !inside(turn, r)) bad.push(name + ' Turn' + turn.sc.TheATurn)
            for (const ate of turn.o({ TheAAte: 1 })) {
                let sender = ate.sc.from ? this.TheA_at(ate.sc.from) : null
                if (!sender?.sc.TheATurn) continue
                ates++
                if (!(ate.c.first >= sender.c.t0 && ate.c.last <= sender.c.t1)) bad.push(name + ' Ate from ' + ate.sc.from)
            }
        }
    }
    let said = [run, ...rounds].every(C => C.o({ TheATime: 1 }).length === 1)
    w.oai({ Nesting: 'time' }, { rounds: rounds.length, turns, ates, ...(bad.length ? { bad: bad.join(' · ') } : {}), ...(said ? { said: 1 } : {}) })

// forward from an address: each step every Turn it led to, a step per line segment
AthePondTendril_forward(addr):
    let steps = [addr]
    let at = [addr]
    for (let k = 0; k < 6 && at.length; k++) {
        at = [...new Set(at.flatMap(a => this.TheA_led_to(a)))]
        if (at.length) steps.push(at.join(' · '))
    }
    return steps.join(' → ')

// back from a Turn: the first thing it ate from, and so on, until the trail leaves the House or runs out
AthePondTendril_back(addr):
    let steps = [addr]
    let here = addr
    for (let k = 0; k < 6; k++) {
        let thing = this.TheA_at(here)
        if (!thing) {
            steps.push('(gone)')
            break
        }
        let from = this.TheA_came_from(thing)[0]
        if (!from) break
        steps.push(from)
        here = from
    }
    return steps.join(' ← ')

AthePondTendril_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let turn = (addr) => this.TheA_at(addr)
    let forward = w.o({ Chain: 'forward' })[0]?.sc.path
    let back = w.o({ Chain: 'back' })[0]?.sc.path
    if (n === 2 && forward === 'Host/Athe_Host/Heard1 → Host/Athe_Host/Turn1 → Clock_A/Athe_Clock/Turn1 → K_P/Athe_Tank/Turn1 · K_Q/Athe_Tank/Turn1') {
        this.story_swear(w, 'a pulse from outside is followed forward from its Heard — through the host and the clock — to a Turn in each tank')
    }
    if (n === 2 && back === 'K_Q/Athe_Tank/Turn1 ← Clock_A/Athe_Clock/Turn1 ← Host/Athe_Host/Turn1 ← Host/Athe_Host/Heard1' && turn('Host/Athe_Host/Heard1')?.sc.ms === 2300) {
        this.story_swear(w, 'back from a tank the tendrils reach the Heard that started it — what the outside said')
    }
    let kq = turn('K_Q/Athe_Tank/Turn1')
    let kq_turns = this.Athe_Tank_of('K_Q')?.o({ Turns: 1 })[0]?.sc.count
    let kp_turns = this.Athe_Tank_of('K_P')?.o({ Turns: 1 })[0]?.sc.count
    let kq_ate = this.TheA_ate(kq)
    if (n === 2 && kq?.sc.pulses === 4 && kq_ate.length === 1 && kq_ate[0].n === 4 && kq_turns === 1 && kp_turns === 4) {
        this.story_swear(w, 'a sum:latest Turn counts every pulse it ate — one Ate from the clock with n:4 though the tank turned once')
    }
    if (n === 2 && this.TheA_led_to('Clock_A/Athe_Clock/Turn1').length === 2) {
        this.story_swear(w, 'one Turn of the clock led to two Turns — one in each tank it ticks')
    }
    if (n === 3 && kq && !turn('Clock_A/Athe_Clock/Turn1') && this.TheA_came_from(kq)[0] === 'Clock_A/Athe_Clock/Turn1' && back === 'K_Q/Athe_Tank/Turn1 ← Clock_A/Athe_Clock/Turn1 ← (gone)') {
        this.story_swear(w, 'a trimmed Turn leaves the from: that named it as text — following it says gone rather than breaking')
    }
    let nest = w.o({ Nesting: 'time' })[0]
    if (n === 4 && nest && !nest.sc.bad && nest.sc.said && nest.sc.rounds === 3 && nest.sc.turns === 4 && nest.sc.ates === 3) {
        this.story_swear(w, 'with timing on every Turn sits inside the round it moved in and every round inside its run — and each Ate was sent inside the Turn that sent it')
    }
//#endregion
//#region A** helpers — a second version of the toy, and turning a tank as its own A

// the twins version of the toy: the loaded AtheFishTesting.g with one method swapped, kept by its own dige beside the loaded
//  one (Theory.g TheA_version_keep) and never merged flat — so only an A that is pushed it runs it.  Returns its dige
AthePond_twins_version():
    let path = 'Ghost/A/AtheFishTesting.g'
    let live = this.Lies_ghost_get(path)
    let v1 = live ? this.TheA_version_of(path, live) : null
    if (!v1) return null
    let dige = this.TheA_digest(live + ' twins') + '~twins'
    let meta = this.Lang_ghostmeta_name(path)
    let v2 = { ...v1, Athe_Tank_egg: this.AthePond_twin_egg }
    v2[meta] = () => dige
    return this.TheA_version_keep(path, dige, v2)

// the twins version's Athe_Tank_egg: an egg old enough hatches into two fish, the second named "<name> twin".  (3 is the
//  toy's HATCH_AT; this method lives here, in the routines, and reaches a tank only through the version it's kept in)
AthePond_twin_egg(w, egg, turn):
    if (turn - egg.sc.born >= 3) {
        let name = egg.sc.Egg
        w.drop(egg)
        w.i({ Fish: name, born: turn })
        w.i({ Fish: name + ' twin', born: turn })
    }

// turn a tank, speaking as its own A (Theory.g TheA_as), until it has taken `upto` turns
AthePond_turn_as(name, upto):
    let A = this.TheA_all(this).find(A => A.sc.A === name)
    let tank = A?.o({ w: 'Athe_Tank' })[0]
    if (!tank) return
    let me = this.TheA_as(A)
    while ((tank.o({ Turns: 1 })[0]?.sc.count || 0) < upto) me.Athe_Tank_turn(tank)

// how many of a tank's fish are twins, and how many it holds
AthePond_twins(name):
    let tank = this.Athe_Tank_of(name)
    let fish = tank ? tank.o({ Fish: 1 }) : []
    return { fish: fish.length, twins: fish.filter(f => / twin$/.test(String(f.sc.Fish))).length, eggs: tank ? tank.o({ Egg: 1 }).length : 0 }
//#endregion

//#region the test routine — Book AthePondVersions
// two versions of one file in one heap.  V_P and V_Q both run the toy.  Step 2 stands them (turn 1).  Step 3 keeps a second
//  version of the toy (its eggs hatch twins), pushes it to V_Q alone, and turns both to turn 4 in the same step — the push
//   waits for Story, so both hatch singles.  Step 4: Story lets it through at the seam (an elvis on V_Q's world, so it's
//    read at the step after).  Step 5: both turn to 13 — V_Q's eggs hatch twins, V_P's don't, and the House's own
//     Athe_Tank_egg is still the loaded one.
AthePondVersions(A,w):
    w oai %req:wrangle,eternal
        await &AthePondVersions_drive,w,req
        req%ok = 1

async AthePondVersions_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    this.AthePondVersions_witness(w)
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondVersions_stand(w)
        if (n === 3) this.AthePondVersions_push(w)
        if (n === 4) this.AthePondVersions_let(w)
        if (n === 5) this.AthePondVersions_turn(w)
    }
    this.AthePondVersions_witness(w)

AthePondVersions_stand(w):
    i %desc:'stand two tanks on the one loaded version of the toy — and take turn one'
    for (const name of ['V_P', 'V_Q']) this.AthePond_tank_stand({ name })

AthePondVersions_push(w):
    i %desc:'keep a second version of the toy whose eggs hatch twins — push it to V_Q alone — and turn both to turn 4 in the same step'
    let dige = this.AthePond_twins_version()
    let Q = this.o({ A: 'V_Q' })[0]
    if (!dige || !Q) {
        w.i({ log: 'no loaded version of the toy to make a second from' })
        return
    }
    this.TheA_code_push_to(this, Q, 'Ghost/A/AtheFishTesting.g', dige, 'twins')
    for (const name of ['V_P', 'V_Q']) this.AthePond_turn_as(name, 4)

AthePondVersions_let(w):
    i %desc:'Story lets the push through at the seam'

AthePondVersions_turn(w):
    i %desc:'both tanks turn to turn 13 — and read the two code rows'
    for (const name of ['V_P', 'V_Q']) this.AthePond_turn_as(name, 13)

AthePondVersions_witness(w):
    let P = this.o({ A: 'V_P' })[0]
    let Q = this.o({ A: 'V_Q' })[0]
    if (!P || !Q) return
    let n = this.c.run?.c.step_n ?? 0
    let path = 'Ghost/A/AtheFishTesting.g'
    let p = this.AthePond_twins('V_P')
    let q = this.AthePond_twins('V_Q')
    let waiting = Q.o({ TheACodePush: path }).length
    let pc = P.o({ TheACode: 1 })[0]
    let qc = Q.o({ TheACode: 1 })[0]
    let live = this.Lies_ghost_get(path)
    let v1 = live ? this.TheA_version_of(path, live) : null
    if (n === 3 && waiting && q.fish === 2 && !q.twins && p.fish === 2) {
        this.story_swear(w, 'a version pushed in the middle of a step waits — V_Q hatched singles like V_P while it waited')
    }
    if (n >= 5 && !waiting && q.twins > 0 && !p.twins && p.fish > 2) {
        this.story_swear(w, 'after the seam V_Q runs the version it was pushed — its eggs hatch twins and V_P’s never do — one method name and two versions in one heap')
    }
    if (n >= 5 && v1 && this.Athe_Tank_egg === v1.Athe_Tank_egg && this.TheA_as(P).Athe_Tank_egg === v1.Athe_Tank_egg && this.TheA_as(Q).Athe_Tank_egg !== v1.Athe_Tank_egg) {
        this.story_swear(w, 'the twins version lives only on V_Q — the House and V_P still run the loaded file')
    }
    if (n >= 5 && qc?.sc.variant === 'twins' && pc?.sc.variant === 'plain' && qc.sc.dige && pc.sc.dige && qc.sc.dige !== pc.sc.dige) {
        this.story_swear(w, 'V_Q’s code row says which version it runs — variant twins and a digest of its own')
    }
//#endregion

//#region the test routine — Book AthePondNest
// As standing in As.  Two ponds, each an A holding the toy's code and a world with its %Weather; one tank stands in each,
//  with no code of its own.  Step 2 stands them (turn 1).  Step 3 turns both to 13: a tank asks for the weather and gets its
//   own pond's — the warm pond's fish lay, the cold pond's don't.  Step 4 reads the code rows: a tank runs its pond's code.
//    Step 5 pushes the twins version to the warm pond alone (it waits); step 6 lets it through and turns both to 19 — the
//     warm tank hatches twins, the cold tank's code doesn't move
AthePondNest(A,w):
    w oai %req:wrangle,eternal
        await &AthePondNest_drive,w,req
        req%ok = 1

async AthePondNest_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    this.AthePondNest_witness(w)
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondNest_stand(w)
        if (n === 3) this.AthePondNest_turns(w, 13, 'turn both tanks to turn 13 — each asks its pond for the weather')
        if (n === 4) this.AthePondNest_read(w)
        if (n === 5) this.AthePondNest_push(w)
        if (n === 6) this.AthePondNest_turns(w, 19, 'Story lets the push through at the seam — both tanks turn to turn 19')
    }
    this.AthePondNest_witness(w)

AthePondNest_stand(w):
    i %desc:'stand a warm pond and a cold pond — each an A with the toy’s code — and one tank in each with no code of its own — turn one'
    for (const [pond, weather, tank] of [['Pond_Warm', 'warm', 'Warm_P'], ['Pond_Cold', 'cold', 'Cold_P']]) {
        let old = this.o({ A: pond })[0]
        if (old) this.drop(old)
        let P = this.TheA_stand(this, pond, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
        P.i({ w: 'Athe_Pond' }).i({ Weather: weather })
        let T = this.TheA_stand(P, tank, [], null, 'Athe_Tank')
        T.i({ w: 'Athe_Tank' })
        this.AthePond_turn_as(tank, 1)
    }

AthePondNest_turns(w, upto, desc):
    w.i({ desc })
    for (const name of ['Warm_P', 'Cold_P']) this.AthePond_turn_as(name, upto)

AthePondNest_read(w):
    i %desc:'read the code rows — the ponds’ and the tanks’'

AthePondNest_push(w):
    i %desc:'push the twins version to the warm pond alone — it waits for Story'
    let dige = this.AthePond_twins_version()
    let P = this.o({ A: 'Pond_Warm' })[0]
    if (!dige || !P) {
        w.i({ log: 'no loaded version of the toy to make a second from' })
        return
    }
    this.TheA_code_push_to(this, P, 'Ghost/A/AtheFishTesting.g', dige, 'twins')

AthePondNest_witness(w):
    let PW = this.o({ A: 'Pond_Warm' })[0]
    let PC = this.o({ A: 'Pond_Cold' })[0]
    let TW = PW?.o({ A: 'Warm_P' })[0]
    let TC = PC?.o({ A: 'Cold_P' })[0]
    if (!TW || !TC) return
    let n = this.c.run?.c.step_n ?? 0
    let path = 'Ghost/A/AtheFishTesting.g'
    let warm = this.AthePond_twins('Warm_P')
    let cold = this.AthePond_twins('Cold_P')
    let code = (A) => A.o({ TheACode: 1 })[0]
    let live = this.Lies_ghost_get(path)
    let v1 = live ? this.TheA_version_of(path, live) : null
    if (n === 3 && warm.eggs + warm.fish > 2 && cold.fish === 2 && !cold.eggs && this.TheA_seek_out(TW, { Weather: 1 })?.sc.Weather === 'warm' && this.TheA_seek_out(TC, { Weather: 1 })?.sc.Weather === 'cold') {
        this.story_swear(w, 'a tank is served the weather of the pond it stands in — the warm pond’s fish lay and the cold pond’s never do')
    }
    if (n === 4 && !code(TW)?.o({ TheALayer: 1 }).length && code(TW)?.sc.dige === this.TheA_digest(code(PW)?.sc.dige) && v1 && this.TheA_as(TW).Athe_Tank_egg === v1.Athe_Tank_egg) {
        this.story_swear(w, 'a tank with no code of its own runs its pond’s — its chain digest is its pond’s one link down')
    }
    if (n === 5 && PW.o({ TheACodePush: path }).length && !warm.twins) {
        this.story_swear(w, 'a version pushed to a pond waits on the pond until Story lets it through')
    }
    if (n >= 6 && !PW.o({ TheACodePush: path }).length && warm.twins > 0 && !cold.twins && code(TW)?.sc.dige === this.TheA_digest(code(PW)?.sc.dige) && code(TC)?.sc.dige === this.TheA_digest(code(PC)?.sc.dige) && code(TW)?.sc.dige !== code(TC)?.sc.dige) {
        this.story_swear(w, 'a version pushed to a pond reaches the tank standing in it and no other — the warm tank hatches twins — the cold tank’s code never moves')
    }
//#endregion
//#region the test routine — Book AthePondSeem
// spheres over one tank (Theory.g "Seem"; Atheory_todo §0.5).  A Seem holds the tank's rows as Trace points; the Book's eye
//  is another organ, and its Regard of each point (the walk it first saw it on) hangs on the point.  Step 2 stands the tank
//   and its Seem (turn 1).  Step 3 turns to 4: the eggs hatch, and are the same points.  Step 4 turns to 20, marks, turns on
//    to 24: the heron eats four fish.  Step 5 rolls back to the mark.  Step 6 turns to 24 again.  Each turning step ends
//     with a walk and the eye looking
AthePondSeem(A,w):
    w oai %req:wrangle,eternal
        await &AthePondSeem_drive,w,req
        req%ok = 1

async AthePondSeem_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondSeem_stand(w)
        if (n === 3) await this.AthePondSeem_turn(w, 4, 'turn to turn 4 — the eggs hatch')
        if (n === 4) await this.AthePondSeem_mark(w)
        if (n === 5) await this.AthePondSeem_rollback(w)
        if (n === 6) await this.AthePondSeem_turn(w, 24, 'turn on from the mark to turn 24 again')
    }
    this.AthePondSeem_witness(w)

AthePondSeem_tank():
    return this.Athe_Tank_of('S_P')

AthePondSeem_seem():
    return this.AthePondSeem_tank()?.o({ TheASeem: 'rows' })[0]

async AthePondSeem_stand(w):
    i %desc:'stand a tank with a Seem over its rows and the eye’s sphere declared — turn one — walk and look'
    this.AthePond_tank_stand({ name: 'S_P' })
    let seem = this.TheA_seem(this.AthePondSeem_tank(), 'rows', ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron'])
    this.TheA_sphere(seem, 'eye', 'Regard')
    await this.AthePondSeem_look()

// one walk of the Seem, then the eye: each egg or fish point it hasn't seen gets the walk it was first seen on
async AthePondSeem_look():
    let tank = this.AthePondSeem_tank()
    let seem = this.AthePondSeem_seem()
    if (!seem) return
    await this.TheA_seem_walk(tank, 'rows')
    for (const point of seem.o({ TheATrace: 1 })) {
        if (point.sc.TheATrace !== 'Egg' && point.sc.TheATrace !== 'Fish') continue
        if (!this.TheA_regard_of(seem, point, 'eye')) this.TheA_regard(seem, point, 'eye', { seen: seem.sc.walks })
    }

async AthePondSeem_turn(w, upto, desc):
    w.i({ desc })
    this.AthePond_turn_as('S_P', upto)
    await this.AthePondSeem_look()

// to turn 20, mark, on to 24 — what the tank held at each is noted on the routine's world, to compare after
async AthePondSeem_mark(w):
    i %desc:'turn to 20 and mark — turn on to 24 — the heron eats four fish'
    this.AthePond_turn_as('S_P', 20)
    await this.AthePondSeem_look()
    this.TheA_seem_mark(this.AthePondSeem_tank(), 'rows', 20)
    w.oai({ Saw: 'mark' }, { rows: this.AthePondSeem_rows(), walk: this.AthePondSeem_seem().sc.walks })
    this.AthePond_turn_as('S_P', 24)
    await this.AthePondSeem_look()
    w.oai({ Saw: 'late' }, { rows: this.AthePondSeem_rows() })

async AthePondSeem_rollback(w):
    i %desc:'roll the tank back to the mark — walk and look'
    this.TheA_seem_rollback(this.AthePondSeem_tank(), 'rows', 20)
    await this.AthePondSeem_look()

// what the tank holds, said plainly: every row of the Seem's kinds, sorted, one line
AthePondSeem_rows():
    let tank = this.AthePondSeem_tank()
    if (!tank) return ''
    let say = (row) => {
        let kids = row.o().map(kid => say(kid))
        return Object.entries(row.sc).map(([k, v]) => k + '=' + v).join(',') + (kids.length ? '[' + kids.join(' ') + ']' : '')
    }
    let kinds = ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron']
    return tank.o().filter(row => kinds.includes(Object.keys(row.sc)[0])).map(row => say(row)).sort().join(' ; ')

AthePondSeem_witness(w):
    let seem = this.AthePondSeem_seem()
    if (!seem) return
    let n = this.c.run?.c.step_n ?? 0
    let walk = seem.o({ TheAWalk: 1 })[0]
    let points = seem.o({ TheATrace: 1 })
    let point = (of) => this.TheA_seem_point(seem, of)
    let eye = (of) => (point(of) ? this.TheA_regard_of(seem, point(of), 'eye')?.sc.seen : undefined)
    let marked = w.o({ Saw: 'mark' })[0]
    let late = w.o({ Saw: 'late' })[0]
    let eaten = ['carp 3', 'trout 4', 'roach 5', 'bream 6']
    if (n === 3) {
        let became = walk ? walk.o({ TheABecame: 'Fish' }).map(b => b.sc.was === 'Egg' && b.sc.of) : []
        if (became.length === 2 && ['minnow 1', 'perch 2'].every(of => became.includes(of) && point(of)?.sc.TheATrace === 'Fish' && eye(of) === 1)) {
            this.story_swear(w, 'an egg that hatches is the same point, now a fish — the eye’s regard of the egg is still on it')
        }
    }
    let regards = this.TheA_regards(seem, 'eye')
    let watched = points.filter(p => p.sc.TheATrace === 'Egg' || p.sc.TheATrace === 'Fish')
    if (n === 4 && eaten.every(of => !point(of) && walk?.o({ TheAGoner: 'Fish', of }).length) && regards.length === watched.length && watched.every(p => this.TheA_regard_of(seem, p, 'eye'))) {
        this.story_swear(w, 'a fish the heron eats takes the eye’s regard with it — nobody tidied')
    }
    let mark_walk = marked?.sc.walk
    if (n === 5 && marked && this.AthePondSeem_rows() === marked.sc.rows && point('chub 9')?.sc.TheATrace === 'Egg' && walk?.o({ TheABecame: 'Egg', of: 'chub 9' }).length && eye('chub 9') <= mark_walk && eaten.every(of => point(of) && eye(of) > mark_walk)) {
        this.story_swear(w, 'rolled back to the mark the tank holds just what it held then — an egg that had hatched is an egg again, the same point, still regarded — the eaten fish come back as new points, seen afresh')
    }
    if (n === 6 && late && this.AthePondSeem_rows() === late.sc.rows) {
        this.story_swear(w, 'turned on from the mark the tank comes out as it did the first time — the heron eats the same four fish')
    }
//#endregion
//#region the test routine — Book AthePondMerge
// a merge with a base (Theory.g TheA_seem_fork / TheA_seem_merge; Atheory_todo §0.5).  Step 2 stands M, turns it to 10,
//  marks it "fork" and forks N from the mark.  Step 3 turns both to 13 (the same machine on the same rows, so they agree), then
//   hands: one catches perch 2 from N, and each side gives carp 3 a different birth.  Step 4 merges N into M.  Step 5 merges again
AthePondMerge(A,w):
    w oai %req:wrangle,eternal
        await &AthePondMerge_drive,w,req
        req%ok = 1

async AthePondMerge_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondMerge_stand(w)
        if (n === 3) this.AthePondMerge_diverge(w)
        if (n === 4) await this.AthePondMerge_merge(w, 'merge N into M')
        if (n === 5) await this.AthePondMerge_merge(w, 'merge N into M again')
    }
    this.AthePondMerge_witness(w)

async AthePondMerge_stand(w):
    i %desc:'stand M — turn it to 10 — mark it fork — and fork N from the mark'
    this.AthePond_tank_stand({ name: 'M_P' })
    this.AthePond_turn_as('M_P', 10)
    let M = this.Athe_Tank_of('M_P')
    this.TheA_seem(M, 'rows', ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron'])
    await this.TheA_seem_walk(M, 'rows')
    this.TheA_seem_mark(M, 'rows', 'fork')
    let old = this.o({ A: 'N_P' })[0]
    if (old) this.drop(old)
    let N = this.TheA_stand(this, 'N_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    await this.TheA_seem_fork(M, 'rows', 'fork', N)

AthePondMerge_diverge(w):
    i %desc:'both turn to 13 — then hands — perch 2 is caught from N — carp 3 is said born 11 in M and 12 in N'
    for (const name of ['M_P', 'N_P']) this.AthePond_turn_as(name, 13)
    let M = this.Athe_Tank_of('M_P')
    let N = this.Athe_Tank_of('N_P')
    let perch = N.o({ Fish: 'perch 2' })[0]
    if (perch) N.drop(perch)
    for (const [tank, born] of [[M, 11], [N, 12]]) {
        let carp = tank.o({ Fish: 'carp 3' })[0]
        if (carp) {
            tank.drop(carp)
            tank.i({ Fish: 'carp 3', born })
        }
    }

async AthePondMerge_merge(w, desc):
    w.i({ desc })
    await this.TheA_seem_merge(this.Athe_Tank_of('M_P'), this.Athe_Tank_of('N_P'), 'rows', 'fork')
    w.oai({ Saw: desc }, { rows: this.AthePondMerge_rows('M_P') })

// what a tank holds, said plainly, sorted, one line
AthePondMerge_rows(name):
    let tank = this.Athe_Tank_of(name)
    if (!tank) return ''
    let kinds = ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron']
    return tank.o().filter(row => kinds.includes(Object.keys(row.sc)[0])).map(row => Object.entries(row.sc).map(([k, v]) => k + '=' + v).join(',')).sort().join(' ; ')

AthePondMerge_witness(w):
    let M = this.Athe_Tank_of('M_P')
    let merge = M?.o({ TheASeem: 'rows' })[0]?.o({ TheAMerge: 1 })[0]
    if (!merge) return
    let n = this.c.run?.c.step_n ?? 0
    let took = merge.o({ TheATook: 1 })
    let refused = merge.o({ TheARefused: 1 })
    let carp = M.o({ Fish: 'carp 3' })
    if (n === 4 && !M.o({ Fish: 'perch 2' }).length && took.length === 1 && took[0].sc.TheATook === 'gone' && took[0].sc.of === 'perch 2') {
        this.story_swear(w, 'what only N changed comes across — the perch caught from N is gone from M')
    }
    if (n === 4 && carp.length === 1 && carp[0].sc.born === 11 && refused.length === 1 && refused[0].sc.of === 'carp 3' && refused[0].sc.ours === 'Fish,born=11' && refused[0].sc.theirs === 'Fish,born=12') {
        this.story_swear(w, 'what both changed differently is refused with both sides said — M keeps its own carp')
    }
    if (n === 4 && M.o({ Fish: 'trout 4' }).length === 1 && M.o({ Egg: 'roach 5' }).length === 1 && M.o({ Egg: 'bream 6' }).length === 1 && M.o({ Turns: 1 }).length === 1) {
        this.story_swear(w, 'what both did alike is kept once — the eggs both hatched and laid are not doubled')
    }
    let first = w.o({ Saw: 'merge N into M' })[0]?.sc.rows
    let again = w.o({ Saw: 'merge N into M again' })[0]?.sc.rows
    if (n === 5 && first && first === again && !took.length && refused.length === 1) {
        this.story_swear(w, 'merging again changes nothing — only the refusal is said again')
    }
//#endregion
//#region the test routine — Book AthePondMoves
// atoms that move in the structure (Theory.g TheA_seem_limbo; Atheory_todo §0.5).  A pond stands with two tanks in it, P nine
//  turns ahead and streaming into Q (AthePondStream's pair); a Seem on the pond's world walks the tanks in it (%TheAOver), keeps
//   what goes in limbo for two walks, and the eye regards every egg and fish.  Step 3 takes eleven batches (P's first two
//    fish grow old).  Step 4: they swim — in neither tank.  Step 5: they arrive in Q — moved, the eye's regard with them.
//     Step 6: they leave Q for good.  Steps 7 and 8: one batch each — two walks on, limbo lets them go.  The oaths follow P's
//      first two fish; the heron's meals pass through limbo too
AthePondMoves(A,w):
    w oai %req:wrangle,eternal
        await &AthePondMoves_drive,w,req
        req%ok = 1

async AthePondMoves_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 8
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondMoves_stand(w)
        if (n === 3) await this.AthePondMoves_wake(w, 11)
        if (n >= 4) await this.AthePondMoves_wake(w, 1)
    }
    this.AthePondMoves_witness(w)

AthePondMoves_pond():
    return this.o({ A: 'Pond_S' })[0]?.o({ w: 'Athe_Pond' })[0]

AthePondMoves_seem():
    return this.AthePondMoves_pond()?.o({ TheASeem: 'stream' })[0]

async AthePondMoves_stand(w):
    i %desc:'stand a pond with P nine turns ahead streaming into Q inside it — a Seem over the tanks — one batch — walk and look'
    let old = this.o({ A: 'Pond_S' })[0]
    if (old) this.drop(old)
    let pond = this.TheA_stand(this, 'Pond_S', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
    let pw = pond.i({ w: 'Athe_Pond' })
    this.AthePond_stream_pair('S_P', 'S_Q', false, pond)
    let seem = this.TheA_seem(pw, 'stream', ['Egg', 'Fish'])
    seem.oai({ TheAOver: 'As' })
    seem.oai({ TheALimbo: 1 }, { keep: 2 })
    this.TheA_sphere(seem, 'eye', 'Regard')
    await this.AthePondMoves_wake(w, 1)

// n clock pulses on each tank, one batch, then a walk and the eye: every egg and fish point it hasn't seen gets the walk it was first seen on
async AthePondMoves_wake(w, n):
    if (n > 1) {
        i %desc:`${n} clock pulses each — one batch — walk and look`
    } else if (this.c.run?.c.step_n > 2) {
        i %desc:'one clock pulse each — one batch — walk and look'
    }
    this.AthePond_clocks(['S_Q', 'S_P'], n)
    this.Athe_Tanks_wake(['S_Q', 'S_P'])
    let seem = this.AthePondMoves_seem()
    if (!seem) return
    await this.TheA_seem_walk(this.AthePondMoves_pond(), 'stream')
    for (const tank of seem.o({ TheATrace: 'A' })) {
        for (const point of tank.o({ TheATrace: 1 })) {
            if (!this.TheA_regard_of(seem, point, 'eye')) this.TheA_regard(seem, point, 'eye', { seen: seem.sc.walks })
        }
    }
    if (this.c.run?.c.step_n === 7) w.oai({ Saw: 'limbo' }, { held: this.AthePondMoves_limbo().filter(p => ['P minnow 1', 'P perch 2'].includes(p.sc.of)).length })

AthePondMoves_limbo():
    return this.AthePondMoves_seem()?.o({ TheALimbo: 1 })[0]?.o({ TheATrace: 1 }) || []

AthePondMoves_witness(w):
    let seem = this.AthePondMoves_seem()
    if (!seem) return
    let n = this.c.run?.c.step_n ?? 0
    let first = ['P minnow 1', 'P perch 2']
    let tank = (name) => seem.o({ TheATrace: 'A', of: name })[0]
    let in_tank = (name, of) => tank(name)?.o({ TheATrace: 1 }).find(p => p.sc.of === of)
    let limbo = this.AthePondMoves_limbo()
    let walk = seem.o({ TheAWalk: 1 })[0]
    let seen = (p) => p?.o({ TheARegard: 'eye' })[0]?.sc.seen
    if (n === 4 && first.every(of => !in_tank('S_P', of) && !in_tank('S_Q', of) && limbo.some(p => p.sc.of === of && p.sc.from === 'A:S_P' && seen(p) === 1))) {
        this.story_swear(w, 'a fish swimming between tanks is in neither — the Seem keeps it in limbo with what the eye thought of it')
    }
    let moved = walk ? walk.o({ TheAMoved: 'Fish' }) : []
    if (n === 5 && first.every(of => !limbo.some(p => p.sc.of === of) && seen(in_tank('S_Q', of)) === 1 && moved.some(m => m.sc.of === of && m.sc.from === 'A:S_P' && m.sc.to === 'A:S_Q'))) {
        this.story_swear(w, 'a fish that swims from P to Q is one point that moved — the eye’s regard went with it')
    }
    if (n === 8 && !limbo.some(p => first.includes(p.sc.of)) && w.o({ Saw: 'limbo' })[0]?.sc.held === 2 && first.every(of => !in_tank('S_P', of) && !in_tank('S_Q', of))) {
        this.story_swear(w, 'what never comes back drops out of limbo two walks on — gone for good')
    }
//#endregion
//#region the test routine — Book AthePondReload
// what outlives a reload (Theory.g TheA_persist / TheA_thaw; Atheory_todo §0.5).  Step 2 stands a tank with a Seem and the eye,
//  turns it to 10, and marks it.  Step 3 reloads it: the A is said as text, dropped, and stood again from the text — every .c
//   is gone.  Step 4 turns to 13 (two eggs hatch).  Step 5 tries to roll back to the mark, which didn't persist
AthePondReload(A,w):
    w oai %req:wrangle,eternal
        await &AthePondReload_drive,w,req
        req%ok = 1

async AthePondReload_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondReload_stand(w)
        if (n === 3) await this.AthePondReload_reload(w)
        if (n === 4) await this.AthePondReload_turn(w)
        if (n === 5) this.AthePondReload_rollback(w)
    }
    this.AthePondReload_witness(w)

AthePondReload_seem():
    return this.Athe_Tank_of('R_P')?.o({ TheASeem: 'rows' })[0]

// a walk, then the eye on every egg and fish it hasn't seen
async AthePondReload_look():
    let seem = this.AthePondReload_seem()
    if (!seem) return
    await this.TheA_seem_walk(this.Athe_Tank_of('R_P'), 'rows')
    for (const point of seem.o({ TheATrace: 1 })) {
        if (point.sc.TheATrace !== 'Egg' && point.sc.TheATrace !== 'Fish') continue
        if (!this.TheA_regard_of(seem, point, 'eye')) this.TheA_regard(seem, point, 'eye', { seen: seem.sc.walks })
    }

// the eye's regards, said plainly: name=seen for every point, sorted
AthePondReload_regards():
    let seem = this.AthePondReload_seem()
    if (!seem) return ''
    return seem.o({ TheATrace: 1 }).map(p => p.sc.of + '=' + (this.TheA_regard_of(seem, p, 'eye')?.sc.seen ?? '-')).sort().join(' ; ')

async AthePondReload_stand(w):
    i %desc:'stand a tank with a Seem and the eye — turn to 10 — walk and look — mark it'
    this.AthePond_tank_stand({ name: 'R_P' })
    this.AthePond_turn_as('R_P', 10)
    let seem = this.TheA_seem(this.Athe_Tank_of('R_P'), 'rows', ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron'])
    this.TheA_sphere(seem, 'eye', 'Regard')
    await this.AthePondReload_look()
    this.TheA_seem_mark(this.Athe_Tank_of('R_P'), 'rows', 10)

async AthePondReload_reload(w):
    i %desc:'reload the tank — said as text — dropped — stood again from the text — walk'
    let A = this.o({ A: 'R_P' })[0]
    if (!A) return
    w.oai({ Saw: 'before' }, { regards: this.AthePondReload_regards(), points: this.AthePondReload_seem().o({ TheATrace: 1 }).length })
    let snap = await this.TheA_persist(A)
    if (!snap) {
        w.i({ log: 'the tank would not say itself as text' })
        return
    }
    this.drop(A)
    this.TheA_thaw(this, snap)
    w.oai({ Saw: 'thawed' }, { fresh: this.AthePondReload_seem()?.c.Se ? 0 : 1 })
    await this.AthePondReload_look()

async AthePondReload_turn(w):
    i %desc:'turn to 13 — two eggs hatch — walk and look'
    this.AthePond_turn_as('R_P', 13)
    await this.AthePondReload_look()

AthePondReload_rollback(w):
    i %desc:'roll back to the mark'
    let tank = this.Athe_Tank_of('R_P')
    w.oai({ Saw: 'rollback' }, { done: this.TheA_seem_rollback(tank, 'rows', 10) ? 1 : 0, turns: tank?.o({ Turns: 1 })[0]?.sc.count })

AthePondReload_witness(w):
    let seem = this.AthePondReload_seem()
    if (!seem) return
    let n = this.c.run?.c.step_n ?? 0
    let walk = seem.o({ TheAWalk: 1 })[0]
    let before = w.o({ Saw: 'before' })[0]
    let mark = this.TheA_mark_of(this.Athe_Tank_of('R_P'), 10)
    if (n === 3 && before && w.o({ Saw: 'thawed' })[0]?.sc.fresh === 1 && this.AthePondReload_regards() === before.sc.regards && walk && !walk.o({ TheANeu: 1 }).length && !walk.o({ TheAGoner: 1 }).length) {
        this.story_swear(w, 'a tank stood again from its own text has every point and the eye’s regard — the first walk after finds nothing new — only .c was lost')
    }
    if (n === 3 && mark?.sc.folded && !mark.o().length) {
        this.story_swear(w, 'a mark that does not persist comes back as its line alone — saying it was folded')
    }
    let became = walk ? walk.o({ TheABecame: 'Fish' }).map(b => b.sc.of) : []
    if (n === 4 && ['carp 3', 'trout 4'].every(of => became.includes(of) && this.TheA_regard_of(seem, this.TheA_seem_point(seem, of), 'eye')?.sc.seen === 1)) {
        this.story_swear(w, 'after the reload an egg that hatches is still the same point — the eye’s regard from before the reload on it')
    }
    let rb = w.o({ Saw: 'rollback' })[0]
    if (n === 5 && rb && rb.sc.done === 0 && rb.sc.turns === 13 && seem.o({ TheARefused: 'rollback' })[0]?.sc.why) {
        this.story_swear(w, 'rolling back to a mark that was not kept is refused with its reason — the tank is untouched')
    }
//#endregion
//#region the test routine — Book AthePondMergeHatch
// a merge across a change of kind (Theory.g TheA_pair; Atheory_todo §0.5).  Step 2 stands M at turn 10 (carp 3 and trout 4
//  are eggs), marks it "fork" and forks N.  Step 3: N turns to 13 (both eggs hatch, two more are laid); a hand says M's carp 3
//   egg was laid at 9.  Step 4 merges N into M: trout 4 hatched on one side only, so it comes across as the same thing, now a
//    fish; carp 3 hatched on one side and was changed on the other, so it is refused — and never both an egg and a fish
AthePondMergeHatch(A,w):
    w oai %req:wrangle,eternal
        await &AthePondMergeHatch_drive,w,req
        req%ok = 1

async AthePondMergeHatch_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondMergeHatch_stand(w)
        if (n === 3) this.AthePondMergeHatch_diverge(w)
        if (n === 4) await this.AthePondMergeHatch_merge(w)
    }
    this.AthePondMergeHatch_witness(w)

async AthePondMergeHatch_stand(w):
    i %desc:'stand M — turn it to 10 — mark it fork — and fork N from the mark'
    this.AthePond_tank_stand({ name: 'MH_P' })
    this.AthePond_turn_as('MH_P', 10)
    let M = this.Athe_Tank_of('MH_P')
    this.TheA_seem(M, 'rows', ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron'])
    await this.TheA_seem_walk(M, 'rows')
    this.TheA_seem_mark(M, 'rows', 'fork')
    let old = this.o({ A: 'NH_P' })[0]
    if (old) this.drop(old)
    let N = this.TheA_stand(this, 'NH_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    await this.TheA_seem_fork(M, 'rows', 'fork', N)

AthePondMergeHatch_diverge(w):
    i %desc:'N turns to 13 — its eggs hatch — a hand says M’s carp 3 egg was laid at 9'
    this.AthePond_turn_as('NH_P', 13)
    let M = this.Athe_Tank_of('MH_P')
    let carp = M.o({ Egg: 'carp 3' })[0]
    if (carp) {
        M.drop(carp)
        M.i({ Egg: 'carp 3', born: 9 })
    }

async AthePondMergeHatch_merge(w):
    i %desc:'merge N into M'
    await this.TheA_seem_merge(this.Athe_Tank_of('MH_P'), this.Athe_Tank_of('NH_P'), 'rows', 'fork')

AthePondMergeHatch_witness(w):
    let M = this.Athe_Tank_of('MH_P')
    let merge = M?.o({ TheASeem: 'rows' })[0]?.o({ TheAMerge: 1 })[0]
    if (!merge || (this.c.run?.c.step_n ?? 0) !== 4) return
    let took = (of) => merge.o({ TheATook: 1 }).filter(t => t.sc.of === of)
    let refused = merge.o({ TheARefused: 1 }).filter(r => r.sc.of === 'carp 3')
    if (M.o({ Fish: 'trout 4' }).length === 1 && !M.o({ Egg: 'trout 4' }).length && took('trout 4').length === 1 && took('trout 4')[0].sc.TheATook === 'changed') {
        this.story_swear(w, 'an egg that hatched on one side comes across as the same thing, now a fish — one change, never an egg gone and a fish new')
    }
    if (M.o({ Egg: 'carp 3' })[0]?.sc.born === 9 && !M.o({ Fish: 'carp 3' }).length && refused.length === 1 && refused[0].sc.ours === 'Egg,born=9' && refused[0].sc.theirs === 'Fish,born=13') {
        this.story_swear(w, 'a hatch on one side against a change on the other is refused — M keeps its egg, and no fish of that name appears beside it')
    }
//#endregion
//#region the test routine — Book AthePondStampMerge
// the heard mirror, as a cartoon on the toy (Theory.g TheA_merge_policy; Atheory_todo §0.5).  Fish carry a stamp (fed_at, on
//  the tanks' shared clock — they forked from one) and a rider (food) that travels only with its stamp.  Step 2 stands M at 13,
//   declares the Fish policy, marks it "fork" and forks N (the policy goes with the fork).  Step 3: hands feed both sides —
//    carp 3 newer in N, trout 4 newer in M, and perch 2 given food in N with no stamp at all.  Step 4 merges N into M; step 5
//     merges M into N
AthePondStampMerge(A,w):
    w oai %req:wrangle,eternal
        await &AthePondStampMerge_drive,w,req
        req%ok = 1

async AthePondStampMerge_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondStampMerge_stand(w)
        if (n === 3) this.AthePondStampMerge_feed(w)
        if (n === 4) await this.AthePondStampMerge_merge(w, 'SM_P', 'SN_P', 'merge N into M')
        if (n === 5) await this.AthePondStampMerge_merge(w, 'SN_P', 'SM_P', 'merge M into N')
    }
    this.AthePondStampMerge_witness(w)

async AthePondStampMerge_stand(w):
    i %desc:'stand M at 13 — declare how Fish merge — mark it fork — fork N'
    this.AthePond_tank_stand({ name: 'SM_P' })
    this.AthePond_turn_as('SM_P', 13)
    let M = this.Athe_Tank_of('SM_P')
    let seem = this.TheA_seem(M, 'rows', ['Turns', 'EggsNamed', 'Egg', 'Fish', 'Heron'])
    let policy = seem.oai({ TheAPolicy: 'Fish' })
    policy.oai({ TheAStamp: 'fed_at' })
    policy.oai({ TheARides: 'food', on: 'fed_at' })
    await this.TheA_seem_walk(M, 'rows')
    this.TheA_seem_mark(M, 'rows', 'fork')
    let old = this.o({ A: 'SN_P' })[0]
    if (old) this.drop(old)
    let N = this.TheA_stand(this, 'SN_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    await this.TheA_seem_fork(M, 'rows', 'fork', N)

// a hand on one fish: the row said again with these keys
AthePondStampMerge_hand(name, fish, sc):
    let tank = this.Athe_Tank_of(name)
    let row = tank?.o({ Fish: fish })[0]
    if (!row) return
    tank.drop(row)
    tank.i({ ...row.sc, ...sc })

AthePondStampMerge_feed(w):
    i %desc:'hands feed — carp 3 at 14 in M and 15 in N — trout 4 at 16 in M and 12 in N — perch 2 given food in N with no stamp'
    this.AthePondStampMerge_hand('SM_P', 'carp 3', { fed_at: 14, food: 'worm' })
    this.AthePondStampMerge_hand('SN_P', 'carp 3', { fed_at: 15, food: 'fly' })
    this.AthePondStampMerge_hand('SM_P', 'trout 4', { fed_at: 16, food: 'worm' })
    this.AthePondStampMerge_hand('SN_P', 'trout 4', { fed_at: 12, food: 'fly' })
    this.AthePondStampMerge_hand('SN_P', 'perch 2', { food: 'snail' })

async AthePondStampMerge_merge(w, ours, theirs, desc):
    w.i({ desc })
    await this.TheA_seem_merge(this.Athe_Tank_of(ours), this.Athe_Tank_of(theirs), 'rows', 'fork')
    w.oai({ Saw: desc }, { carp: this.AthePondStampMerge_say(ours, 'carp 3'), trout: this.AthePondStampMerge_say(ours, 'trout 4') })

AthePondStampMerge_say(name, fish):
    let row = this.Athe_Tank_of(name)?.o({ Fish: fish })[0]
    return row ? this.TheA_row_say(row) : 'gone'

AthePondStampMerge_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let M = this.Athe_Tank_of('SM_P')
    let fish = (f) => M?.o({ Fish: f })[0]?.sc || {}
    let merge = M?.o({ TheASeem: 'rows' })[0]?.o({ TheAMerge: 1 })[0]
    if (n === 4 && merge) {
        if (fish('carp 3').fed_at === 15 && fish('carp 3').food === 'fly') {
            this.story_swear(w, 'the newer feeding wins — carp 3 takes N’s fly with N’s stamp')
        }
        if (fish('trout 4').fed_at === 16 && fish('trout 4').food === 'worm') {
            this.story_swear(w, 'an older stamp carries nothing across — trout 4 keeps M’s worm')
        }
        if (fish('perch 2').food == null && this.Athe_Tank_of('SN_P')?.o({ Fish: 'perch 2' })[0]?.sc.food === 'snail') {
            this.story_swear(w, 'a rider never travels on its own — perch 2’s snail with no stamp stays in N')
        }
        if (!merge.o({ TheARefused: 1 }).length && merge.o({ TheATook: 'by policy' }).length === 1) {
            this.story_swear(w, 'where a policy speaks nothing is refused — both sides fed carp 3 and the stamp decided')
        }
    }
    let a = w.o({ Saw: 'merge N into M' })[0]
    let b = w.o({ Saw: 'merge M into N' })[0]
    if (n === 5 && a && b && a.sc.carp === b.sc.carp && a.sc.trout === b.sc.trout && a.sc.carp.includes('fed_at=15')) {
        this.story_swear(w, 'merged the other way N comes out as M did — stamps don’t care which side merges')
    }
//#endregion
//#region the test routine — Book AthePondRounds
// the scheduler, by hand (Theory.g TheA_run).  Step 2 stands P nine turns ahead streaming into Q (AthePondStream's pair), and R, a
//  tank with a clock and nothing on it.  Step 3 puts thirteen pulses (P to turn 22) on P's clock and runs: P moves (its first two fish grow old
//   and swim), the boundary readies Q, Q moves, and nothing is left — the run goes quiet by itself.  R is never visited.
//    Step 4 runs again with nothing poked
AthePondRounds(A,w):
    w oai %req:wrangle,eternal
        await &AthePondRounds_drive,w,req
        req%ok = 1

async AthePondRounds_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondRounds_stand(w)
        if (n === 3) this.AthePondRounds_poke(w)
        if (n === 4) this.AthePondRounds_idle(w)
    }
    this.AthePondRounds_witness(w)

AthePondRounds_stand(w):
    i %desc:'stand P nine turns ahead streaming into Q — and R with a clock and nothing on it'
    this.AthePond_stream_pair('RP_P', 'RP_Q')
    this.AthePond_tank_stand({ name: 'RP_R', synapses: [{ TheASynapse: 'clock', wake: 'turn', sum: 'count' }] })

AthePondRounds_poke(w):
    i %desc:'thirteen pulses on P’s clock — run until quiet'
    this.AthePond_clock(this.Athe_Tank_of('RP_P'), 13)
    this.TheA_run(w, 'Athe_Tank_woken', ['RP_P'])
    w.oai({ Saw: 'R' }, { turns: this.Athe_Tank_of('RP_R')?.o({ Turns: 1 })[0]?.sc.count })

AthePondRounds_idle(w):
    i %desc:'run again with nothing poked'
    this.TheA_run(w, 'Athe_Tank_woken', [])

AthePondRounds_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    if (!run) return
    let rounds = run.o({ TheARound: 1 })
    let went = (round) => round.o({ TheAWent: 1 }).map(x => x.sc.TheAWent).join(' ')
    let R = this.Athe_Tank_of('RP_R')
    let Q = this.Athe_Tank_of('RP_Q')
    if (n === 3) {
        let anyR = rounds.some(round => went(round).includes('RP_R'))
        if (!anyR && R?.o({ Turns: 1 })[0]?.sc.count === 1 && R.o({ TheASynapse: 'clock' })[0]?.o({ TheAWoke: 1 })[0]?.sc.count === 1) {
            this.story_swear(w, 'only what has a pulse waiting moves — R with a clock and nothing on it is never visited')
        }
        let came = Q ? Q.o({ Fish: 1 }).filter(f => f.sc.came === 'RP_P').length : 0
        if (rounds.length === 2 && went(rounds[0]) === 'RP_P' && went(rounds[1]) === 'RP_Q' && rounds[0].sc.landed === 2 && came === 2) {
            this.story_swear(w, 'a pulse sent in one round readies its receiver for the next — P moves then Q and the two old fish land')
        }
        if (run.sc.quiet && run.sc.rounds === 2 && !run.sc.cut) {
            this.story_swear(w, 'with nothing waiting the run goes quiet by itself — two rounds of the fifty it was allowed')
        }
    }
    if (n === 4 && run.sc.quiet && !run.sc.rounds && !rounds.length) {
        this.story_swear(w, 'a run with nothing poked takes no rounds at all')
    }
//#endregion
//#region the test routine — Book AthePondClock
// a clock is a compartment (AtheFishTesting.g Athe_Clock; Theory.g TheA_run).  Clock_A ticks into K_P and K_Q; Clock_B ticks into
//  K_R.  Nothing is ambient: the Book pokes a clock (the one elvis from outside) and runs until quiet.  Step 2 pokes Clock_A once;
//   step 3 three times; step 4 pokes Clock_B once
AthePondClock(A,w):
    w oai %req:wrangle,eternal
        await &AthePondClock_drive,w,req
        req%ok = 1

async AthePondClock_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondClock_stand(w)
        if (n === 3) this.AthePondClock_poke(w, 'Clock_A', 3, 'poke Clock_A three times — run until quiet')
        if (n === 4) this.AthePondClock_poke(w, 'Clock_B', 1, 'poke Clock_B once — run until quiet')
    }
    this.AthePondClock_witness(w)

AthePondClock_stand(w):
    i %desc:'stand two clocks and three tanks — K_P and K_Q hear Clock_A — K_R hears Clock_B — poke Clock_A once and run'
    for (const name of ['Clock_A', 'Clock_B', 'K_P', 'K_Q', 'K_R']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    for (const name of ['Clock_A', 'Clock_B']) {
        let c = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
        c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
        c.i({ TheAAxon: 'clock' })
    }
    for (const [name, clock] of [['K_P', 'Clock_A'], ['K_Q', 'Clock_A'], ['K_R', 'Clock_B']]) {
        let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: clock, wake: 'turn', sum: 'count' })
    }
    this.AthePondClock_poke(w, 'Clock_A', 1)

// n pokes on a clock's synapse, then a run from that clock alone
AthePondClock_poke(w, clock, n, desc):
    if (desc) w.i({ desc })
    let c = this.o({ A: clock })[0]?.o({ w: 'Athe_Clock' })[0]
    let poke = c?.o({ TheASynapse: 'poke' })[0]
    for (let k = 0; k < n; k++) poke?.i({ TheAPulse: 1 })
    this.TheA_run(w, null, [clock])

AthePondClock_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    if (!run) return
    let went = run.o({ TheARound: 1 }).map(round => round.o({ TheAWent: 1 }).map(x => x.sc.TheAWent).join(' '))
    let turns = (name) => this.Athe_Tank_of(name)?.o({ Turns: 1 })[0]?.sc.count || 0
    let ticks = (name) => this.o({ A: name })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ Ticks: 1 })[0]?.sc.count || 0
    let two = run.sc.quiet && went.length === 2
    if (n === 2 && two && went[0] === 'Clock_A' && went[1] === 'K_P K_Q' && turns('K_P') === 1 && turns('K_Q') === 1 && ticks('Clock_A') === 1) {
        this.story_swear(w, 'a clock is a compartment like any other — poked it ticks and the tanks joined to it move a round later')
    }
    if (n === 3 && two && went[1] === 'K_P K_Q' && turns('K_P') === 4 && turns('K_Q') === 4 && ticks('Clock_A') === 4) {
        this.story_swear(w, 'three pokes are three ticks — each tank takes its three turns in one move')
    }
    if (n === 3 && !ticks('Clock_B') && !turns('K_R') && !this.Athe_Tank_of('K_R')?.o({ TheASynapse: 'clock' })[0]?.o({ TheAWoke: 1 }).length) {
        this.story_swear(w, 'a clock nobody pokes never ticks — the tank joined to it is never visited')
    }
    if (n === 4 && two && went[0] === 'Clock_B' && went[1] === 'K_R' && turns('K_R') === 1 && turns('K_P') === 4 && turns('K_Q') === 4) {
        this.story_swear(w, 'poke the other clock and only its tank moves — K_P and K_Q stay where they were')
    }
//#endregion
//#region the test routine — Book AthePondEra
// code lands between eras (Theory.g TheA_run's era seam).  Clock_A ticks into K_P and K_Q.  Step 2 pokes once and runs.  Step 3
//  pushes the toy to K_P alone in the middle of the step — it waits as a row — then pokes and runs: the run takes it before round
//   one, and K_P moves in round one with nothing asked, then again with the tick.  Step 4 pokes and runs again: nothing arrives
AthePondEra(A,w):
    w oai %req:wrangle,eternal
        await &AthePondEra_drive,w,req
        req%ok = 1

async AthePondEra_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondEra_stand(w)
        if (n === 3) this.AthePondEra_push(w)
        if (n === 4) this.AthePondEra_poke(w, 'poke Clock_A once more — run until quiet')
    }
    this.AthePondEra_witness(w)

AthePondEra_stand(w):
    w.i({ desc: 'stand Clock_A and two tanks that hear it — K_P and K_Q — poke once and run' })
    for (const name of ['Clock_A', 'K_P', 'K_Q']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    for (const name of ['K_P', 'K_Q']) {
        let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum: 'count' })
    }
    this.AthePondEra_poke(w)

// the toy pushed to K_P alone, the version it already runs (a push names a file; what changes is when it is taken)
AthePondEra_push(w):
    w.i({ desc: 'push the toy to K_P mid-step — it waits — then poke and run' })
    let P = this.o({ A: 'K_P' })[0]
    let layer = P?.o({ TheACode: 1 })[0]?.o({ TheALayer: 1 })[0]
    if (!layer) return
    this.TheA_code_push_to(this, P, layer.sc.TheALayer, layer.sc.dige)
    if (P.o({ TheACodePush: 1 }).length && !P.o({ TheACodeTaken: 1 }).length) {
        this.story_swear(w, 'code pushed in the middle of a step waits on the A as a row — nothing takes it until a run starts')
    }
    this.AthePondEra_poke(w)

AthePondEra_poke(w, desc):
    if (desc) w.i({ desc })
    let poke = this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]
    poke?.i({ TheAPulse: 1 })
    this.TheA_run(w, null, ['Clock_A'])

AthePondEra_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    if (!run) return
    let went = run.o({ TheARound: 1 }).map(round => round.o({ TheAWent: 1 }).map(x => x.sc.TheAWent).join(' '))
    let arrived = run.o({ TheAArrived: 1 }).map(x => x.sc.TheAArrived).join(' ')
    let turns = (name) => this.Athe_Tank_of(name)?.o({ Turns: 1 })[0]?.sc.count || 0
    let taken = (name) => this.o({ A: name })[0]?.o({ TheACodeTaken: 1 })[0]?.sc.count || 0
    let waiting = (name) => this.o({ A: name })[0]?.o({ TheACodePush: 1 }).length || 0
    if (n === 3 && run.sc.quiet && arrived === 'K_P' && went[0] === 'Clock_A K_P' && went[1] === 'K_P K_Q' && taken('K_P') === 1 && !waiting('K_P') && !taken('K_Q') && turns('K_P') === 2) {
        this.story_swear(w, 'a run takes waiting code before round one — that A moves in round one with nothing asked and again with the tick')
    }
    if (n === 4 && run.sc.quiet && !arrived && went.length === 2 && went[0] === 'Clock_A' && went[1] === 'K_P K_Q' && taken('K_P') === 1 && turns('K_P') === 3) {
        this.story_swear(w, 'an era lasts until code arrives — the next run takes nothing and moves only what the clock wakes')
    }
//#endregion
//#region the test routine — Book AthePondTape
// time is IO (Theory.g TheA_io; AtheFishTesting.g Athe_Host).  The outside — here the Book, playing a page's timer — says how
//  many ms have gone by to Host, the one compartment it may speak to; Host turns them into beats for Clock_A, which ticks K_P and
//   K_Q.  Step 2 says 1000 and runs.  Step 3 says 400 and 900 and runs, then 2300 and runs.  Step 4 keeps the tape, stands the
//    pond again from nothing and plays the tape into the new Host: the runs come out the same, round for round
AthePondTape(A,w):
    w oai %req:wrangle,eternal
        await &AthePondTape_drive,w,req
        req%ok = 1

async AthePondTape_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondTape_start(w)
        if (n === 3) this.AthePondTape_jitter(w)
        if (n === 4) this.AthePondTape_replay(w)
    }
    this.AthePondTape_witness(w)

AthePondTape_start(w):
    w.i({ desc: 'stand a host that time comes in by — Clock_A hears its beat — K_P and K_Q hear the clock — the outside says 1000 ms and runs' })
    this.AthePondTape_pond()
    this.AthePondTape_say(w, [1000])

AthePondTape_jitter(w):
    w.i({ desc: 'the timer runs early then late — the outside says 400 and 900 and runs — then 2300 and runs' })
    this.AthePondTape_say(w, [400, 900])
    this.AthePondTape_say(w, [2300])

AthePondTape_replay(w):
    w.i({ desc: 'keep the tape — stand the pond again from nothing — play the tape into the new host' })
    let takes = this.TheA_tape('Host', 'outside')
    takes.forEach((heard, k) => w.i({ Tape: String(k + 1), ms: heard.map(h => h.ms).join(' ') }))
    for (const name of ['K_P', 'K_Q']) w.i({ Ended: name, rows: this.AthePondTape_rows(name) })
    this.AthePondTape_pond()
    this.TheA_replay(w, 'Host', 'outside', takes, (run, k) => w.i({ Replayed: String(k), rounds: this.AthePondTape_rounds(run) }))
    for (const name of ['K_P', 'K_Q']) w.i({ EndedAgain: name, rows: this.AthePondTape_rows(name) })

// the pond, from nothing: Host (beat 1000 ms, its IO synapse outside), Clock_A hearing Host's beat, K_P and K_Q hearing the clock
AthePondTape_pond():
    for (const name of ['Host', 'Clock_A', 'K_P', 'K_Q']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let h = this.TheA_stand(this, 'Host', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Host').i({ w: 'Athe_Host' })
    h.i({ Beat: 1, ms: 1000 })
    h.i({ TheAIO: 'outside' })
    h.i({ TheASynapse: 'outside', wake: 'hear', sum: 'count' })
    h.i({ TheAAxon: 'beat' })
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'beat', from: 'Host', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    for (const name of ['K_P', 'K_Q']) {
        let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum: 'count' })
    }

// the outside says each of these ms to Host, then runs from Host — and the Book keeps how that run went, as %Ran
AthePondTape_say(w, ms_list):
    for (const ms of ms_list) this.TheA_io('Host', 'outside', { ms })
    let run = this.TheA_run(w, null, ['Host'])
    w.i({ Ran: String(w.o({ Ran: 1 }).length + 1), rounds: this.AthePondTape_rounds(run) })

// how a run went, as one line: each round's movers, and how many pulses landed after it
AthePondTape_rounds(run):
    return run.o({ TheARound: 1 }).map(round => round.o({ TheAWent: 1 }).map(x => x.sc.TheAWent).join(' ') + (round.sc.landed ? ' +' + round.sc.landed : '')).join(' / ')

// what a tank holds, as one line — its own rows (the kinds its Sunpit passes over), not Atheory's furniture
AthePondTape_rows(name):
    let t = this.Athe_Tank_of(name)
    return t ? this.TheA_rows(t, t.o()).map(row => Object.entries(row.sc).map(([k, v]) => k + '=' + v).join(' ')).join(' / ') : ''

AthePondTape_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    if (!run) return
    let host = this.o({ A: 'Host' })[0]?.o({ w: 'Athe_Host' })[0]
    let io = host?.o({ TheAIO: 'outside' })[0]
    let heard = io?.o({ TheAHeard: 1 }) || []
    let turns = (name) => this.Athe_Tank_of(name)?.o({ Turns: 1 })[0]?.sc.count || 0
    let ticks = this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ Ticks: 1 })[0]?.sc.count || 0
    let ran = (k) => w.o({ Ran: String(k) })[0]?.sc.rounds
    if (n === 2 && run.sc.quiet && heard.length === 1 && heard[0].sc.ms === 1000 && ran(1) === 'Host +1 / Clock_A +2 / K_P K_Q' && turns('K_P') === 1 && turns('K_Q') === 1) {
        this.story_swear(w, 'time comes in only through the host — what the outside said is on its tape and a beat reaches the tanks two rounds later')
    }
    if (n === 3 && host?.o({ Beats: 1 })[0]?.sc.count === 4 && host?.o({ Spare: 1 })[0]?.sc.ms === 600 && ticks === 4 && turns('K_P') === 4 && ran(2) === 'Host +1 / Clock_A +2 / K_P K_Q' && ran(3) === 'Host +2 / Clock_A +4 / K_P K_Q') {
        this.story_swear(w, 'the host turns the outside’s ms into whole beats — what is left over waits as spare so an early or late timer loses nothing')
    }
    if (n !== 4) return
    let tape = w.o({ Tape: 1 })
    let replayed = w.o({ Replayed: 1 })
    if (tape.length === 3 && replayed.length === w.o({ Ran: 1 }).length && replayed.every(r => r.sc.rounds === ran(r.sc.Replayed))) {
        this.story_swear(w, 'replaying the tape runs as the outside ran — run for run and round for round')
    }
    let ended = w.o({ Ended: 1 })
    if (ended.length === 2 && ended.every(e => e.sc.rows && w.o({ EndedAgain: e.sc.Ended })[0]?.sc.rows === e.sc.rows)) {
        this.story_swear(w, 'the replayed tanks end as the live ones did — every egg and fish and turn')
    }
    let again = this.TheA_tape('Host', 'outside')
    if (tape.length && again.length === tape.length && again.every((heard, k) => tape[k].sc.ms === heard.map(h => h.ms).join(' '))) {
        this.story_swear(w, 'a replay hears exactly the tape it played — the tape is the whole outside')
    }
//#endregion
//#region the test routine — Book AthePondAsk
// a hold is a pulse not yet delivered (Theory.g TheA_ask, %TheAWait).  K_P asks the Feeder for food; the Feeder serves two ticks
//  of Clock_A later.  Step 2 makes K_P hungry and runs: it asks, and the run goes quiet owing an answer.  Step 3 ticks the clock
//   once: only the Feeder moves.  Step 4 ticks again: the food lands, K_P eats, the wait ends and the run is settled
AthePondAsk(A,w):
    w oai %req:wrangle,eternal
        await &AthePondAsk_drive,w,req
        req%ok = 1

async AthePondAsk_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondAsk_stand(w)
        if (n === 3) this.AthePondAsk_tick(w, 'tick the clock once — run until quiet')
        if (n === 4) this.AthePondAsk_tick(w, 'tick the clock again — run until quiet')
    }
    this.AthePondAsk_witness(w)

AthePondAsk_stand(w):
    w.i({ desc: 'stand Clock_A — a Feeder that serves two ticks after an order — K_P who asks it — K_P gets hungry and runs' })
    for (const name of ['Clock_A', 'Feeder', 'K_P']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    let f = this.TheA_stand(this, 'Feeder', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Feeder').i({ w: 'Athe_Feeder' })
    f.i({ TheASynapse: 'ask', from: 'K_P', wake: 'order', sum: 'count' })
    f.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'serve', sum: 'count' })
    f.i({ TheAAxon: 'fed' })
    let t = this.TheA_stand(this, 'K_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    t.i({ TheASynapse: 'hunger', wake: 'ask', sum: 'count' })
    t.i({ TheASynapse: 'fed', from: 'Feeder', wake: 'eat', sum: 'count' })
    t.i({ TheAAxon: 'ask' })
    t.o({ TheASynapse: 'hunger' })[0].i({ TheAPulse: 1, food: 'worms' })
    this.AthePondAsk_run(w, ['K_P'])

AthePondAsk_tick(w, desc):
    w.i({ desc })
    this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]?.i({ TheAPulse: 1 })
    this.AthePondAsk_run(w, ['Clock_A'])

// a run, and how it went as one line (%Ran — the AthePondTape shape)
AthePondAsk_run(w, ready):
    let run = this.TheA_run(w, null, ready)
    w.i({ Ran: String(w.o({ Ran: 1 }).length + 1), rounds: this.AthePondTape_rounds(run) })

AthePondAsk_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    if (!run) return
    let P = this.Athe_Tank_of('K_P')
    let ran = w.o({ Ran: String(n - 1) })[0]?.sc.rounds
    let waits = P?.o({ TheAWait: 1 }) || []
    let woke = (syn) => P?.o({ TheASynapse: syn })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0
    let fed = P?.o({ Fed: 'worms' })[0]?.sc.count || 0
    if (n === 2 && run.sc.quiet && run.sc.waiting === 1 && !this.TheA_settled(run) && ran === 'K_P +1 / Feeder' && waits.length === 1 && waits[0].sc.food === 'worms') {
        this.story_swear(w, 'an ask holds a wait on the asker — the run goes quiet but is not settled while an answer is owed')
    }
    if (n === 3 && run.sc.quiet && run.sc.waiting === 1 && ran === 'Clock_A +1 / Feeder' && woke('hunger') === 1 && !woke('fed') && !fed) {
        this.story_swear(w, 'a waiting asker is never visited — the clock ticks and only the feeder moves')
    }
    if (n === 4 && this.TheA_settled(run) && ran === 'Clock_A +1 / Feeder +1 / K_P' && !waits.length && fed === 1 && woke('fed') === 1 && !this.TheA_waits()) {
        this.story_swear(w, 'the answer lands and ends the wait — the asker moves once more and the run is settled')
    }
//#endregion
//#region the test routine — Book AthePondDeadline
// a wait with a deadline — the postdated letter (Theory.g TheA_ask's within, TheA_Postbox; AtheoryNexus_todo F's fourth motion, in the
//  toy).  K_P asks a slow Feeder for worms, two ticks of Clock_A to wait; a Postbox hearing the same clock keeps the letter.  Step 3 the
//   deadline comes first: K_P gives up.  Step 4 the worms arrive anyway: late, kept as a row.  Step 5 a fast Feeder answers first: the
//    answer revokes the letter and the deadline never visits K_P
AthePondDeadline(A,w):
    w oai %req:wrangle,eternal
        await &AthePondDeadline_drive,w,req
        req%ok = 1

async AthePondDeadline_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondDeadline_stand(w)
        if (n === 3) this.AthePondDeadline_ticks(w, 2, 'tick the clock twice — the deadline comes before the worms')
        if (n === 4) this.AthePondDeadline_ticks(w, 2, 'tick twice more — the slow feeder serves the worms after K_P gave up')
        if (n === 5) this.AthePondDeadline_fast(w)
    }
    this.AthePondDeadline_witness(w)

AthePondDeadline_stand(w):
    w.i({ desc: 'stand Clock_A — a slow Feeder — a Postbox on the same clock — K_P who asks for worms within two ticks' })
    for (const name of ['Clock_A', 'Feeder', 'Postbox', 'K_P']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    let f = this.TheA_stand(this, 'Feeder', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Feeder').i({ w: 'Athe_Feeder' })
    f.i({ TheASynapse: 'ask', from: 'K_P', wake: 'order', sum: 'count' })
    f.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'serve', sum: 'count' })
    f.i({ TheAAxon: 'fed' })
    f.i({ Slow: 1, ticks: 4 })
    let b = this.TheA_stand(this, 'Postbox', ['Ghost/A/Theory.g'], null, 'TheA_Postbox').i({ w: 'TheA_Postbox' })
    b.i({ TheASynapse: 'post', from: 'K_P', wake: 'post', sum: 'count' })
    b.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'tick', sum: 'count' })
    b.i({ TheAAxon: 'due' })
    let t = this.TheA_stand(this, 'K_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    t.i({ TheASynapse: 'hunger', wake: 'ask', sum: 'count' })
    t.i({ TheASynapse: 'fed', from: 'Feeder', wake: 'eat', sum: 'count' })
    t.i({ TheASynapse: 'due', from: 'Postbox', wake: 'timesup', sum: 'count' })   // heard by name: the Postbox's due axon
    t.i({ TheAAxon: 'ask' })
    t.i({ TheAAxon: 'post' })
    t.o({ TheASynapse: 'hunger' })[0].i({ TheAPulse: 1, food: 'worms', within: 2 })
    this.AthePondAsk_run(w, ['K_P'])

AthePondDeadline_ticks(w, k, desc):
    w.i({ desc })
    let poke = this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]
    for (let i = 0; i < k; i++) {
        poke?.i({ TheAPulse: 1 })
        this.AthePondAsk_run(w, ['Clock_A'])
    }

// step 5: the feeder is fast now (one tick); K_P asks for snails within three — one tick serves them, three more pass
AthePondDeadline_fast(w):
    w.i({ desc: 'a fast feeder — K_P asks for snails within three ticks — the answer comes first and revokes the deadline' })
    let f = this.o({ A: 'Feeder' })[0]?.o({ w: 'Athe_Feeder' })[0]
    f?.oai({ Slow: 1 }, { ticks: 1 })
    this.Athe_Tank_of('K_P')?.o({ TheASynapse: 'hunger' })[0]?.i({ TheAPulse: 1, food: 'snails', within: 3 })
    this.AthePondAsk_run(w, ['K_P'])
    let poke = this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]
    for (let i = 0; i < 4; i++) {
        poke?.i({ TheAPulse: 1 })
        this.AthePondAsk_run(w, ['Clock_A'])
    }

AthePondDeadline_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let P = this.Athe_Tank_of('K_P')
    let box = this.o({ A: 'Postbox' })[0]?.o({ w: 'TheA_Postbox' })[0]
    if (!P || !box) return
    let waits = P.o({ TheAWait: 1 })
    let letters = box.o({ TheAPostdated: 1 })
    let woke = (syn) => P.o({ TheASynapse: syn })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0
    let count = (k, v) => P.o({ [k]: v })[0]?.sc.count || 0
    if (n === 2 && waits.length === 1 && waits[0].sc.within === 2 && letters.length === 1 && letters[0].sc.TheAPostdated === waits[0].sc.TheAWait && letters[0].sc.due === 2) {
        this.story_swear(w, 'an ask with a deadline posts a letter to its own future — the postbox holds it due two ticks on')
    }
    if (n === 3 && count('GaveUp', 'worms') === 1 && !waits.length && woke('due') === 1 && !count('Fed', 'worms') && !letters.length) {
        this.story_swear(w, 'the deadline comes first — the asker is visited once and gives up — its wait is ended')
    }
    let late = P.o({ TheALate: 1 })
    if (n === 4 && count('Fed', 'worms') === 1 && late.length === 1 && late[0].sc.what === 'answer' && count('GaveUp', 'worms') === 1) {
        this.story_swear(w, 'an answer after the deadline is late — kept as a row and never eaten silently')
    }
    if (n === 5 && count('Fed', 'snails') === 1 && !count('GaveUp', 'snails') && woke('due') === 1 && !letters.length && late.length === 1 && !waits.length) {
        this.story_swear(w, 'an answer before the deadline revokes its letter — the deadline never visits the asker')
    }
//#endregion
//#region the test routine — Book AthePondAddressed
// an answer addressed to its asker (Theory.g TheA_answer; the boundary's to:).  Two tanks hear one Feeder.  Step 2: K_P asks, the Feeder
//  answers plainly — both tanks are visited, K_Q for nothing.  Step 3: the Feeder now keeps who asked (%Addressed); K_Q asks — only K_Q is
//   visited.  Step 4: an answer addressed to a name nobody near wears spills, heard by no one
AthePondAddressed(A,w):
    w oai %req:wrangle,eternal
        await &AthePondAddressed_drive,w,req
        req%ok = 1

async AthePondAddressed_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondAddressed_stand(w)
        if (n === 3) this.AthePondAddressed_addressed(w)
        if (n === 4) this.AthePondAddressed_nobody(w)
    }
    this.AthePondAddressed_witness(w)

AthePondAddressed_tank(name):
    let old = this.o({ A: name })[0]
    if (old) this.drop(old)
    let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    t.i({ TheASynapse: 'hunger', wake: 'ask', sum: 'count' })
    t.i({ TheASynapse: 'fed', from: 'Feeder', wake: 'eat', sum: 'count' })
    t.i({ TheAAxon: 'ask' })
    return t

AthePondAddressed_tick(w):
    this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]?.i({ TheAPulse: 1 })
    this.AthePondAsk_run(w, ['Clock_A'])

AthePondAddressed_stand(w):
    w.i({ desc: 'two tanks hear one fast Feeder — K_P asks and the answer goes to every hearer — K_Q is visited for nothing' })
    for (const name of ['Clock_A', 'Feeder']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    let f = this.TheA_stand(this, 'Feeder', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Feeder').i({ w: 'Athe_Feeder' })
    // one inlet per asker — a synapse hears one sender (from:), so two askers are two ask synapses
    f.i({ TheASynapse: 'ask', from: 'K_P', wake: 'order', sum: 'count' })
    f.i({ TheASynapse: 'ask', from: 'K_Q', wake: 'order', sum: 'count' })
    f.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'serve', sum: 'count' })
    f.i({ TheAAxon: 'fed' })
    f.i({ Slow: 1, ticks: 1 })
    let P = this.AthePondAddressed_tank('K_P')
    this.AthePondAddressed_tank('K_Q')
    P.o({ TheASynapse: 'hunger' })[0].i({ TheAPulse: 1, food: 'worms' })
    this.AthePondAsk_run(w, ['K_P'])
    this.AthePondAddressed_tick(w)

AthePondAddressed_addressed(w):
    w.i({ desc: 'the Feeder keeps who asked — K_Q asks — only K_Q is visited by its answer' })
    this.o({ A: 'Feeder' })[0]?.o({ w: 'Athe_Feeder' })[0]?.oai({ Addressed: 1 })
    this.Athe_Tank_of('K_Q')?.o({ TheASynapse: 'hunger' })[0]?.i({ TheAPulse: 1, food: 'snails' })
    this.AthePondAsk_run(w, ['K_Q'])
    this.AthePondAddressed_tick(w)

// a pulse sent by hand from the Feeder, addressed to an A that stands nowhere — nobody hears it, and the Feeder counts the spill
AthePondAddressed_nobody(w):
    w.i({ desc: 'an answer addressed to a name nobody wears is heard by no one — it spills' })
    let f = this.o({ A: 'Feeder' })[0]?.o({ w: 'Athe_Feeder' })[0]
    if (!f) return
    this.TheA_answer(f, 'fed', { wait: 'K_R#1', by: 'K_R' }, { food: 'crumbs' })
    this.TheA_boundary(['Feeder'])

AthePondAddressed_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let P = this.Athe_Tank_of('K_P')
    let Q = this.Athe_Tank_of('K_Q')
    if (!P || !Q) return
    let woke = (T, syn) => T.o({ TheASynapse: syn })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0
    let fed = (T, food) => T.o({ Fed: food })[0]?.sc.count || 0
    let ran = (k) => w.o({ Ran: String(k) })[0]?.sc.rounds
    if (n === 2 && ran(2) === 'Clock_A +1 / Feeder +2 / K_P K_Q' && fed(P, 'worms') === 1 && fed(Q, 'worms') === 1 && woke(Q, 'fed') === 1 && !P.o({ TheAWait: 1 }).length) {
        this.story_swear(w, 'an answer sent plainly visits every hearer — the tank that never asked is visited too')
    }
    if (n === 3 && ran(4) === 'Clock_A +1 / Feeder +1 / K_Q' && fed(Q, 'snails') === 1 && !fed(P, 'snails') && woke(P, 'fed') === 1 && !Q.o({ TheAWait: 1 }).length) {
        this.story_swear(w, 'an addressed answer visits only its asker — the other tank is never woken')
    }
    let f = this.o({ A: 'Feeder' })[0]?.o({ w: 'Athe_Feeder' })[0]
    if (n === 4 && f?.o({ TheASpilled: 'fed' })[0] && woke(P, 'fed') === 1 && woke(Q, 'fed') === 2) {
        this.story_swear(w, 'an answer addressed to nobody standing is heard by no one — it spills')
    }
//#endregion
//#region the test routine — Book AthePondJ
// J and the Sunpit (Theory.g "The Sunpit, run by Theory — and J"; AtheoryNexus_todo §3.8b).  A bed (an A) holds two snails — two As wearing
//  %TheAJ:Snail, one code — each grazing through its one Sunpit, graze (Leaf, then Belly watching Leaf).  Poke one: only it moves.  Poke it
//   past its last leaf: the Belly pass sleeps.  Poke the other: its life is its own
AthePondJ(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJ_drive,w,req
        req%ok = 1

async AthePondJ_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJ_stand(w)
        if (n === 3) this.AthePondJ_poke(w, 'Snail_1', 1, 'poke Snail_1 through its API — graze once — only Snail_1 moves')
        if (n === 4) this.AthePondJ_poke(w, 'Snail_1', 3, 'poke Snail_1 three times in one run — two leaves left — the third turn finds none and the Belly sleeps')
        if (n === 5) this.AthePondJ_poke(w, 'Snail_2', 1, 'poke Snail_2 once — the same code hosted twice keeps two lives')
    }
    this.AthePondJ_witness(w)

AthePondJ_stand(w):
    w.i({ desc: 'a bed holding two snails — two As wearing %TheAJ:Snail — each with three leaves and one Sunpit as its API' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    this.Athe_Snail_stand(bed, 'Snail_1', 3)
    this.Athe_Snail_stand(bed, 'Snail_2', 3)
    w.i({ Api: this.TheA_js('Snail').map((A) => A.sc.A + ':' + this.TheA_api(A).join('|')).join(' ') })

AthePondJ_poke(w, name, k, desc):
    w.i({ desc })
    let A = this.TheA_js('Snail').find((x) => x.sc.A === name)
    for (let i = 0; i < k; i++) this.TheA_poke_pit(A, 'graze')
    this.AthePondAsk_run(w, [name])

AthePondJ_snail(name):
    let A = this.TheA_js('Snail').find((x) => x.sc.A === name)
    let sw = A?.o({ w: 'Athe_Snail' })[0]
    if (!sw) return null
    let pit = sw.o({ TheASunpit: 'graze' })[0]
    return {
        leaves: sw.o({ Leaf: 1 }).length, eaten: sw.o({ Eaten: 1 })[0]?.sc.count || 0, belly: sw.o({ Belly: 1 })[0]?.sc.Belly,
        turns: pit?.sc.turns || 0, belly_ran: pit?.o({ TheAPass: 'Belly' })[0]?.sc.ran || 0, belly_slept: pit?.o({ TheAPass: 'Belly' })[0]?.sc.slept || 0,
    }

AthePondJ_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let a = this.AthePondJ_snail('Snail_1')
    let b = this.AthePondJ_snail('Snail_2')
    if (!a || !b) return
    let ran = (k) => w.o({ Ran: String(k) })[0]?.sc.rounds
    if (n === 2 && w.o({ Api: 'Snail_1:graze Snail_2:graze' }).length && !a.turns && !b.turns) {
        this.story_swear(w, 'a J says what it is and its Sunpits are its API — two snails of one code each offer graze')
    }
    if (n === 3 && ran(1) === 'Snail_1' && a.leaves === 2 && a.belly === 'peckish' && a.turns === 1 && b.leaves === 3 && !b.turns) {
        this.story_swear(w, 'poking one J through its API moves only that J — the other snail is never visited')
    }
    if (n === 4 && a.leaves === 0 && a.eaten === 3 && a.belly === 'full' && a.turns === 4 && a.belly_ran === 3 && a.belly_slept === 1) {
        this.story_swear(w, 'a watching pass sleeps when what it watches did not move — the turn with no leaf left never re-says the belly')
    }
    if (n === 5 && b.leaves === 2 && b.turns === 1 && a.turns === 4 && a.leaves === 0) {
        this.story_swear(w, 'the same code hosted twice keeps two separate lives')
    }
//#endregion
//#region the test routine — Book AthePondJHear
// a J that publishes, and a J that hears a KIND (Theory.g: from:J:<what>, as:<Kind>).  Two snails now say when they get full (an axon);
//  a thrush's one synapse hears any %TheAJ:Snail and lands each pulse as a %Heard row its Sunpit eats, singing how many full snails it knows
AthePondJHear(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJHear_drive,w,req
        req%ok = 1

async AthePondJHear_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJHear_stand(w)
        if (n === 3) this.AthePondJ_poke(w, 'Snail_1', 3, 'Snail_1 grazes three times and gets full — it says so — the thrush hears a snail')
        if (n === 4) this.AthePondJ_poke(w, 'Snail_2', 3, 'Snail_2 gets full too — the thrush hears the second snail on the same synapse')
        if (n === 5) this.AthePondJ_poke(w, 'Snail_1', 1, 'poke the full Snail_1 again — nothing new to say — the thrush is not visited')
    }
    this.AthePondJHear_witness(w)

AthePondJHear_stand(w):
    w.i({ desc: 'a bed — two snails that say when they get full — a thrush whose synapse hears any snail' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    for (const name of ['Snail_1', 'Snail_2']) this.Athe_Snail_stand(bed, name, 3).o({ w: 'Athe_Snail' })[0].i({ TheAAxon: 'full' })
    this.Athe_Thrush_stand(bed, 'Thrush')

AthePondJHear_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let T = this.TheA_js('Thrush')[0]?.o({ w: 'Athe_Thrush' })[0]
    if (!T) return
    let song = T.o({ Song: 1 })[0]?.sc
    let heard = T.o({ Heard: 1 }).length
    let ran = (k) => w.o({ Ran: String(k) })[0]?.sc.rounds
    if (n === 3 && ran(1) === 'Snail_1 +1 / Thrush' && song?.Song === '1 full' && song?.of === 'Snail_1' && !heard) {
        this.story_swear(w, 'a synapse can hear a kind of J — the thrush hears any snail and knows which one spoke')
    }
    if (n === 4 && ran(2) === 'Snail_2 +1 / Thrush' && song?.Song === '2 full' && song?.of === 'Snail_1 Snail_2' && !heard) {
        this.story_swear(w, 'a pulse into a Sunpit lands as a row its pass eats — two snails heard and no Heard row left')
    }
    if (n === 5 && ran(3) === 'Snail_1' && song?.Song === '2 full') {
        this.story_swear(w, 'a J says what it learnt only when it changes — a full snail poked again sends nothing and the thrush is not visited')
    }
//#endregion
//#region the test routine — Book AthePondJMakes
// a pit as dataflow (Theory.g TheA_pit_check, makes:).  Snail_1's passes say what they make, in an order that works.  Snail_2's pit was
//  written Belly-first, and its Leaf pass forgot it makes Eaten: the check names the lag before anything runs, derives the order that has none,
//   and the run catches the undeclared make in the act — and shows what a lag DOES: Snail_2's belly is a turn behind
AthePondJMakes(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJMakes_drive,w,req
        req%ok = 1

async AthePondJMakes_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJMakes_stand(w)
        if (n === 3) this.AthePondJMakes_poke(w, 'both snails graze once — Snail_2 feels it a turn late — and its Leaf pass is caught making Eaten')
        if (n === 4) this.AthePondJMakes_poke(w, 'both graze again — Snail_2 catches up to where Snail_1 was a turn ago')
    }
    this.AthePondJMakes_witness(w)

AthePondJMakes_pit(name):
    return this.TheA_js('Snail').find((x) => x.sc.A === name)?.o({ w: 'Athe_Snail' })[0]?.o({ TheASunpit: 'graze' })[0]

AthePondJMakes_stand(w):
    w.i({ desc: 'two snails whose passes say what they make — Snail_2 written Belly-first and forgetting Eaten — the pits checked before they run' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    this.Athe_Snail_stand(bed, 'Snail_1', 3)
    this.Athe_Snail_stand(bed, 'Snail_2', 3)
    let p1 = this.AthePondJMakes_pit('Snail_1')
    p1.o({ TheAPass: 'Leaf' })[0].sc.makes = 'Leaf Eaten'
    p1.o({ TheAPass: 'Belly' })[0].sc.makes = 'Belly'
    let p2 = this.AthePondJMakes_pit('Snail_2')
    for (const pass of p2.o({ TheAPass: 1 })) p2.drop(pass)
    p2.i({ TheAPass: 'Belly', watch: 'Leaf', makes: 'Belly' })
    p2.i({ TheAPass: 'Leaf', makes: 'Leaf' })
    for (const name of ['Snail_1', 'Snail_2']) {
        let order = this.TheA_pit_check(this.AthePondJMakes_pit(name))
        w.i({ Order: name, would: (order || []).join(' ') })
    }

AthePondJMakes_poke(w, desc):
    w.i({ desc })
    for (const name of ['Snail_1', 'Snail_2']) this.TheA_poke_pit(this.TheA_js('Snail').find((x) => x.sc.A === name), 'graze')
    this.AthePondAsk_run(w, ['Snail_1', 'Snail_2'])
    let belly = (name) => this.TheA_js('Snail').find((x) => x.sc.A === name)?.o({ w: 'Athe_Snail' })[0]?.o({ Belly: 1 })[0]?.sc.Belly
    w.i({ Bellies: (w.o({ Bellies: 1 }).length + 1) + '', of: 'Snail_1 ' + belly('Snail_1') + ' / Snail_2 ' + belly('Snail_2') })

AthePondJMakes_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let p1 = this.AthePondJMakes_pit('Snail_1')
    let p2 = this.AthePondJMakes_pit('Snail_2')
    if (!p1 || !p2) return
    let order = (name) => w.o({ Order: name })[0]?.sc.would
    let lag = p2.o({ TheALag: 'Leaf' })[0]?.sc
    if (n === 2 && !p1.o({ TheALag: 1 }).length && lag?.reader === 'Belly' && lag?.maker === 'Leaf' && order('Snail_1') === 'Leaf Belly' && order('Snail_2') === 'Leaf Belly') {
        this.story_swear(w, 'a pass that reads what a later pass makes is named a lag before anything runs — and the order without one is derived')
    }
    let bellies = (k) => w.o({ Bellies: String(k) })[0]?.sc.of
    if (n === 3 && bellies(1) === 'Snail_1 peckish / Snail_2 empty' && p2.o({ TheAUndeclared: 'Eaten', pass: 'Leaf' }).length && !p1.o({ TheAUndeclared: 1 }).length) {
        this.story_swear(w, 'a pass that makes a kind it never declared is caught in the act — and a lagging pass sees the last turn')
    }
    if (n === 4 && bellies(2) === 'Snail_1 peckish / Snail_2 peckish') {
        this.story_swear(w, 'a lag is a turn late, not wrong — the lagging snail catches up to where the other was')
    }
//#endregion
//#region the test routine — Book AthePondPostJ
// AthePondDeadline again, with the Postbox written as a J (AtheFishTesting.g Athe_PostJ: two inboxes, one Sunpit, two passes) — the same four
//  outcomes must come out: the deadline first and K_P gives up; the late worms kept as late; a fast answer revoking the letter.  If they do, a
//   postdated letter is nothing special — it is rows in a J that a clock pulses (AtheoryNexus_todo §3.8d "what a req is")
AthePondPostJ(A,w):
    w oai %req:wrangle,eternal
        await &AthePondPostJ_drive,w,req
        req%ok = 1

async AthePondPostJ_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondPostJ_stand(w)
        if (n === 3) this.AthePondDeadline_ticks(w, 2, 'tick twice — the J postbox sends the deadline before the worms')
        if (n === 4) this.AthePondDeadline_ticks(w, 2, 'tick twice more — the slow feeder serves the worms after K_P gave up')
        if (n === 5) this.AthePondDeadline_fast(w)
    }
    this.AthePondPostJ_witness(w)

AthePondPostJ_stand(w):
    w.i({ desc: 'the deadline pond — its Postbox a J — letters and ticks land as rows its Sunpit mail eats' })
    for (const name of ['Clock_A', 'Feeder', 'Postbox', 'K_P']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let c = this.TheA_stand(this, 'Clock_A', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })
    let f = this.TheA_stand(this, 'Feeder', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Feeder').i({ w: 'Athe_Feeder' })
    f.i({ TheASynapse: 'ask', from: 'K_P', wake: 'order', sum: 'count' })
    f.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'serve', sum: 'count' })
    f.i({ TheAAxon: 'fed' })
    f.i({ Slow: 1, ticks: 4 })
    let PA = this.TheA_stand(this, 'Postbox', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_PostJ')
    PA.i({ TheAJ: 'Postbox' })
    let b = PA.i({ w: 'Athe_PostJ' })
    let pit = b.i({ TheASunpit: 'mail' })
    pit.i({ TheAPass: 'Letter', makes: 'Letter' })
    pit.i({ TheAPass: 'Tick', makes: 'Tick Ticks Letter' })
    b.i({ TheASynapse: 'post', from: 'K_P', pit: 'mail', as: 'Letter', sum: 'count' })
    b.i({ TheASynapse: 'clock', from: 'Clock_A', pit: 'mail', as: 'Tick', sum: 'count' })
    b.i({ TheAAxon: 'due' })
    let t = this.TheA_stand(this, 'K_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    t.i({ TheASynapse: 'hunger', wake: 'ask', sum: 'count' })
    t.i({ TheASynapse: 'fed', from: 'Feeder', wake: 'eat', sum: 'count' })
    t.i({ TheASynapse: 'due', from: 'Postbox', wake: 'timesup', sum: 'count' })
    t.i({ TheAAxon: 'ask' })
    t.i({ TheAAxon: 'post' })
    t.o({ TheASynapse: 'hunger' })[0].i({ TheAPulse: 1, food: 'worms', within: 2 })
    this.AthePondAsk_run(w, ['K_P'])

AthePondPostJ_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let P = this.Athe_Tank_of('K_P')
    let box = this.o({ A: 'Postbox' })[0]?.o({ w: 'Athe_PostJ' })[0]
    if (!P || !box) return
    let waits = P.o({ TheAWait: 1 })
    let letters = box.o({ Letter: 1 })
    let woke = (syn) => P.o({ TheASynapse: syn })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0
    let count = (k, v) => P.o({ [k]: v })[0]?.sc.count || 0
    let late = P.o({ TheALate: 1 })
    if (n === 2 && waits.length === 1 && letters.length === 1 && letters[0].sc.wait === waits[0].sc.TheAWait && letters[0].sc.left === 2) {
        this.story_swear(w, 'a postdated letter is a row in a J — the postbox holds it with two ticks left')
    }
    if (n === 3 && count('GaveUp', 'worms') === 1 && !waits.length && woke('due') === 1 && !count('Fed', 'worms') && !letters.length) {
        this.story_swear(w, 'counted down by its clock the letter comes back first — the asker gives up — as the hand postbox did')
    }
    if (n === 4 && count('Fed', 'worms') === 1 && late.length === 1 && late[0].sc.what === 'answer') {
        this.story_swear(w, 'the worms after the deadline are late — the same row the hand postbox left')
    }
    if (n === 5 && count('Fed', 'snails') === 1 && woke('due') === 1 && !letters.length && !box.o({ Letter: 1 }).length && !waits.length) {
        this.story_swear(w, 'an answer first revokes the letter by a row the postbox eats — the deadline never visits the asker')
    }
//#endregion
//#region the test routine — Book AthePondJTank
// the toy tank turned two ways, side by side: by its own hand turn (Athe_Tank_turn — the first Sunpit, written by hand) and by Theory's runner
//  (TheA_sunpit_turn over a pit of passes: Turns, Egg, Fish, Heron always).  Each way twice — the default frontier, and frontier:turn,gone:skip.
//   If every pond comes out row for row the same, the runner IS the hand Sunpit, culture included
AthePondJTank(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJTank_drive,w,req
        req%ok = 1

async AthePondJTank_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJTank_stand(w)
        if (n === 3) this.AthePondJTank_turns(w, 12, 'twelve turns each way — eggs hatch, fish grow and lay')
        if (n === 4) this.AthePondJTank_stock(w)
    }
    this.AthePondJTank_witness(w)

AthePondJTank_names():
    return ['T_hand', 'T_pit', 'F_hand', 'F_pit']

AthePondJTank_stand(w):
    w.i({ desc: 'four tanks — turned by hand and by the runner — with the default frontier and with frontier:turn,gone:skip' })
    for (const name of this.AthePondJTank_names()) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
        let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        let pit = t.i({ TheASunpit: 'turn', ...(name[0] === 'F' ? { frontier: 'turn', gone: 'skip' } : {}) })
        if (name.indexOf('_pit') > 0) pit.i({ TheAPass: 'Turns', always: 1 })
        // the heron's pass reads Fish and Heron — its query, not its own kind alone (it comes when there are fish, leaves when there are none)
        for (const kind of ['Egg', 'Fish', 'Heron']) pit.i({ TheAPass: kind, ...(kind === 'Heron' && name.indexOf('_pit') > 0 ? { reads: 'Fish Heron' } : {}) })
    }

// step 4: the same six fish put in every tank by hand (this pond settles below the heron's nine), then thirty turns each way
AthePondJTank_stock(w):
    for (const name of this.AthePondJTank_names()) {
        let t = this.Athe_Tank_of(name)
        let turn = t.o({ Turns: 1 })[0]?.sc.count || 0
        for (let k = 1; k <= 6; k++) t.i({ Fish: 'stock ' + k, born: turn - 5 })
    }
    this.AthePondJTank_turns(w, 30, 'six fish put in every tank — thirty turns — the pond crowds and the heron comes and eats')

// a tank's matter as one string — what the two ways must agree on
AthePondJTank_said(name):
    let t = this.Athe_Tank_of(name)
    if (!t) return ''
    let say = (r) => JSON.stringify(r.sc) + r.o().map(say).join('')
    return ['Turns', 'Egg', 'Fish', 'Heron'].map((k) => t.o({ [k]: 1 }).map(say).join(' ')).join(' | ')

AthePondJTank_turns(w, k, desc):
    w.i({ desc })
    let differ = { T: 0, F: 0 }
    for (let i = 0; i < k; i++) {
        for (const v of ['T', 'F']) {
            let hand = this.Athe_Tank_of(v + '_hand')
            let pt = this.Athe_Tank_of(v + '_pit')
            this.Athe_Tank_turn(hand)
            this.TheA_sunpit_turn(pt, pt.o({ TheASunpit: 'turn' })[0])
            if (this.AthePondJTank_said(v + '_hand') !== this.AthePondJTank_said(v + '_pit')) differ[v]++
        }
    }
    for (const v of ['T', 'F']) {
        let t = this.Athe_Tank_of(v + '_pit')
        w.i({ Same: v === 'T' ? 'default' : 'frontier', turns: '' + k, differ: '' + differ[v], fish: '' + t.o({ Fish: 1 }).length, ate: '' + t.o({ Heron: 1 }).map((h) => h.o({ Ate: 1 }).length).reduce((a, b) => a + b, 0) })
    }

AthePondJTank_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let same = (v, turns) => w.o({ Same: v }).find((x) => x.sc.turns === turns)?.sc
    let a = same('default', '12')
    let b = same('frontier', '12')
    if (n === 3 && a && b && a.differ === '0' && b.differ === '0' && Number(a.fish) > 0) {
        this.story_swear(w, 'Theory runs a tank turn for turn as its hand-written Sunpit does — with either frontier')
    }
    let c = same('default', '30')
    let d = same('frontier', '30')
    let heron_came = (name) => this.Athe_Tank_of(name)?.o({ Heron: 1 }).length || [...w.o({ Same: 1 })].some((x) => Number(x.sc.ate) > 0)
    if (n === 4 && c && d && c.differ === '0' && d.differ === '0' && heron_came('T_pit')) {
        this.story_swear(w, 'a pass runs on what it reads — the heron reads Fish and comes the same both ways')
    }
//#endregion
//#region the test routine — Book AthePondJHost
// a J's kind declared once, as rows, and hosted (Theory.g TheA_host): a Snail kind in the bed's world; two snails hosted from it, each with
//  its own copy; one poked; the kind changed, and a third hosted from the new kind — the first two untouched
AthePondJHost(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJHost_drive,w,req
        req%ok = 1

async AthePondJHost_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJHost_stand(w)
        if (n === 3) this.AthePondJ_poke(w, 'Snail_1', 1, 'poke Snail_1 — it eats from its own leaves — the kind and Snail_2 keep theirs')
        if (n === 4) this.AthePondJHost_change(w)
    }
    this.AthePondJHost_witness(w)

AthePondJHost_stand(w):
    w.i({ desc: 'a Snail kind declared once as rows in the bed — two snails hosted from it' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    let bw = bed.i({ w: 'Bed' })
    let sw = bw.i({ TheAKind: 'Snail' }).i({ w: 'Athe_Snail' })
    sw.i({ Leaf: '1' })
    sw.i({ Leaf: '2' })
    sw.i({ Belly: 'empty' })
    let pit = sw.i({ TheASunpit: 'graze' })
    pit.i({ TheAPass: 'Leaf' })
    pit.i({ TheAPass: 'Belly', watch: 'Leaf' })
    sw.i({ TheASynapse: 'graze', pit: 'graze', sum: 'count' })
    this.TheA_host(bed, 'Snail', 'Snail_1')
    this.TheA_host(bed, 'Snail', 'Snail_2')

AthePondJHost_change(w):
    w.i({ desc: 'the kind gains a leaf — Snail_3 hosted after has three — Snail_1 and Snail_2 keep what they had' })
    let bed = this.o({ A: 'Bed' })[0]
    this.TheA_kind(bed, 'Snail')?.o({ w: 'Athe_Snail' })[0]?.i({ Leaf: '3' })
    this.TheA_host(bed, 'Snail', 'Snail_3')

AthePondJHost_leaves(name):
    let bed = this.o({ A: 'Bed' })[0]
    if (name === 'kind') return this.TheA_kind(bed, 'Snail')?.o({ w: 'Athe_Snail' })[0]?.o({ Leaf: 1 }).length ?? -1
    return bed?.o({ A: name })[0]?.o({ w: 'Athe_Snail' })[0]?.o({ Leaf: 1 }).length ?? -1

AthePondJHost_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let L = (x) => this.AthePondJHost_leaves(x)
    let js = this.TheA_js('Snail').map((A) => A.sc.A).join(' ')
    if (n === 2 && js === 'Snail_1 Snail_2' && L('Snail_1') === 2 && L('Snail_2') === 2 && L('kind') === 2) {
        this.story_swear(w, 'a J kind is declared once as rows — hosting stands a J with its own copy of them')
    }
    if (n === 3 && L('Snail_1') === 1 && L('Snail_2') === 2 && L('kind') === 2) {
        this.story_swear(w, 'a hosted J shares no rows — not with its kind and not with its kin')
    }
    if (n === 4 && L('Snail_3') === 3 && L('Snail_2') === 2 && L('Snail_1') === 1 && L('kind') === 3) {
        this.story_swear(w, 'a kind changed later changes only what is hosted after')
    }
//#endregion
//#region the test routine — Book AthePondJBreed
// a species upgraded (Theory.g TheA_kind_push): the Snail kind names its code; two snails hosted from it, and a wild snail of no kind.  A
//  greedy version of the snail's code (its Leaf pass eats two) is given to the KIND: it reaches the two hosted at the seam, a third hosted
//   after is born greedy, and the wild one keeps eating one leaf at a time
AthePondJBreed(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJBreed_drive,w,req
        req%ok = 1

async AthePondJBreed_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJBreed_stand(w)
        if (n === 3) this.AthePondJBreed_breed(w)
        if (n === 4) this.AthePondJBreed_graze(w, 'every snail grazes once — the kind ones greedy now, the wild one not')
    }
    this.AthePondJBreed_witness(w)

AthePondJBreed_stand(w):
    w.i({ desc: 'a Snail kind that names its code — two snails hosted from it — a wild snail of no kind — each grazes once' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    let kind = bed.i({ w: 'Bed' }).i({ TheAKind: 'Snail', code: 'Athe_Snail' })
    kind.i({ TheALayer: 'Ghost/A/AtheFishTesting.g' })
    let sw = kind.i({ w: 'Athe_Snail' })
    for (let k = 1; k <= 6; k++) sw.i({ Leaf: String(k) })
    sw.i({ Belly: 'empty' })
    let pit = sw.i({ TheASunpit: 'graze' })
    pit.i({ TheAPass: 'Leaf' })
    pit.i({ TheAPass: 'Belly', watch: 'Leaf' })
    sw.i({ TheASynapse: 'graze', pit: 'graze', sum: 'count' })
    this.TheA_host(bed, 'Snail', 'Snail_1')
    this.TheA_host(bed, 'Snail', 'Snail_2')
    // the wild one: the same snail code, stood by hand, wearing another kind — so a push to the Snail kind is not for it
    let wild = this.Athe_Snail_stand(bed, 'Wild', 6)
    for (const j of wild.o({ TheAJ: 1 })) wild.drop(j)
    wild.i({ TheAJ: 'Wildsnail' })
    this.AthePondJBreed_graze(w)

// the greedy version: the toy's code with a Leaf pass that eats two (kept by its dige, never merged flat — A**, §1.11)
AthePondJBreed_version():
    let path = 'Ghost/A/AtheFishTesting.g'
    let live = this.Lies_ghost_get(path)
    let v1 = live ? this.TheA_version_of(path, live) : null
    if (!v1) return null
    let dige = this.TheA_digest(live + ' greedy') + '~greedy'
    let v2 = { ...v1, Athe_Snail_pass_Leaf: this.AthePondJBreed_greedy_leaf }
    v2[this.Lang_ghostmeta_name(path)] = () => dige
    return this.TheA_version_keep(path, dige, v2)

AthePondJBreed_greedy_leaf(w, rows, pass):
    for (const r of rows.slice(0, 2)) w.drop(r)
    let n = (w.o({ Eaten: 1 })[0]?.sc.count || 0) + Math.min(2, rows.length)
    w.oai({ Eaten: 1 }, { count: n })

AthePondJBreed_breed(w):
    w.i({ desc: 'the KIND takes a greedy version — pushed to every snail hosted from it (it waits for the seam) — and Snail_3 is hosted after' })
    let bed = this.o({ A: 'Bed' })[0]
    let dige = this.AthePondJBreed_version()
    if (!bed || !dige) {
        w.i({ log: 'no loaded version of the toy to breed from' })
        return
    }
    w.i({ Bred: 'Snail', pushed: '' + this.TheA_kind_push(bed, 'Snail', 'Ghost/A/AtheFishTesting.g', dige, 'greedy') })
    this.TheA_host(bed, 'Snail', 'Snail_3')

AthePondJBreed_graze(w, desc):
    if (desc) w.i({ desc })
    let names = this.o({ A: 'Bed' })[0]?.o({ A: 1 }).map((x) => x.sc.A) || []
    for (const name of names) this.TheA_poke_pit(this.o({ A: 'Bed' })[0].o({ A: name })[0], 'graze')
    this.AthePondAsk_run(w, names)

AthePondJBreed_leaves(name):
    return this.o({ A: 'Bed' })[0]?.o({ A: name })[0]?.o({ w: 'Athe_Snail' })[0]?.o({ Leaf: 1 }).length ?? -1

AthePondJBreed_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let L = (x) => this.AthePondJBreed_leaves(x)
    let bed = this.o({ A: 'Bed' })[0]
    let variant = (x) => bed?.o({ A: x })[0]?.o({ TheACode: 1 })[0]?.sc.variant
    if (n === 2 && L('Snail_1') === 5 && L('Snail_2') === 5 && L('Wild') === 5 && variant('Snail_1') === 'plain') {
        this.story_swear(w, 'a kind that names its code stands each J hosted from it on that code')
    }
    if (n === 4 && L('Snail_1') === 3 && L('Snail_2') === 3 && variant('Snail_1') === 'greedy') {
        this.story_swear(w, 'a new version given to a kind reaches every J hosted from it at the seam')
    }
    if (n === 4 && L('Snail_3') === 4 && variant('Snail_3') === 'greedy') {
        this.story_swear(w, 'a J hosted after is born on its kind\'s new version')
    }
    if (n === 4 && L('Wild') === 4 && variant('Wild') !== 'greedy') {
        this.story_swear(w, 'a J of no kind keeps its own code — the upgrade does not leak')
    }
//#endregion
//#region the test routine — Book AthePondJLife
// a life, as rows (Theory.g TheA_reap).  Snails hosted from a kind; a hawk hears any full snail and pecks it (an addressed pulse); the snail's
//  own pass says it is gone; the bed reaps it at its edge and hosts a newborn from the kind.  Then a peck sent to the reaped snail spills
AthePondJLife(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJLife_drive,w,req
        req%ok = 1

async AthePondJLife_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJLife_stand(w)
        if (n === 3) this.AthePondJLife_feast(w)
        if (n === 4) this.AthePondJLife_late(w)
    }
    this.AthePondJLife_witness(w)

AthePondJLife_stand(w):
    w.i({ desc: 'a Snail kind with a fate door — two snails hosted — a hawk that hears any full snail' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    let sw = bed.i({ w: 'Bed' }).i({ TheAKind: 'Snail' }).i({ w: 'Athe_Snail' })
    for (let k = 1; k <= 3; k++) sw.i({ Leaf: String(k) })
    sw.i({ Belly: 'empty' })
    let graze = sw.i({ TheASunpit: 'graze' })
    graze.i({ TheAPass: 'Leaf' })
    graze.i({ TheAPass: 'Belly', watch: 'Leaf' })
    sw.i({ TheASunpit: 'fate' }).i({ TheAPass: 'Peck' })
    sw.i({ TheASynapse: 'graze', pit: 'graze', sum: 'count' })
    sw.i({ TheASynapse: 'peck', from: 'J:Hawk', pit: 'fate', as: 'Peck' })
    sw.i({ TheAAxon: 'full' })
    this.TheA_host(bed, 'Snail', 'Snail_1')
    this.TheA_host(bed, 'Snail', 'Snail_2')
    let H = bed.i({ A: 'Hawk' })
    H.i({ TheAJ: 'Hawk' })
    let hw = H.i({ w: 'Athe_Hawk' })
    hw.i({ TheASunpit: 'hunt' }).i({ TheAPass: 'Heard' })
    hw.i({ TheASynapse: 'full', from: 'J:Snail', pit: 'hunt', as: 'Heard' })
    hw.i({ TheAAxon: 'peck' })

// Snail_1 grazes three times, gets full, says so — the hawk pecks it — it says it is gone — the bed reaps and hosts a newborn
AthePondJLife_feast(w):
    w.i({ desc: 'Snail_1 grazes until full — the hawk hears and pecks it — it ends itself — the bed reaps it and hosts Snail_3 from the kind' })
    let bed = this.o({ A: 'Bed' })[0]
    for (let k = 0; k < 3; k++) this.TheA_poke_pit(bed.o({ A: 'Snail_1' })[0], 'graze')
    this.AthePondAsk_run(w, ['Snail_1'])
    for (const r of this.TheA_reap(bed)) {
        w.i({ Reaped: r.name, why: r.why, kind: r.kind })
        this.TheA_host(bed, r.kind, 'Snail_3')
    }

AthePondJLife_late(w):
    w.i({ desc: 'a peck sent to the reaped Snail_1 — nobody wears that name now — it spills' })
    let hw = this.o({ A: 'Bed' })[0]?.o({ A: 'Hawk' })[0]?.o({ w: 'Athe_Hawk' })[0]
    if (!hw) return
    this.TheA_send(hw, 'peck', {}, 'Snail_1')
    this.TheA_boundary(['Hawk'])

AthePondJLife_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let bed = this.o({ A: 'Bed' })[0]
    if (!bed) return
    let names = bed.o({ A: 1 }).map((x) => x.sc.A).join(' ')
    let ran = (k) => w.o({ Ran: String(k) })[0]?.sc.rounds
    let reaped = w.o({ Reaped: 'Snail_1' })[0]?.sc
    if (n === 3 && reaped?.why === 'pecked' && ran(1) === 'Snail_1 +1 / Hawk +1 / Snail_1' && names.indexOf('Snail_1') < 0) {
        this.story_swear(w, 'a J ends itself — its own pass says it is gone — and its holder reaps it at the edge')
    }
    let s3 = bed.o({ A: 'Snail_3' })[0]?.o({ w: 'Athe_Snail' })[0]
    if (n === 3 && s3 && s3.o({ Leaf: 1 }).length === 3 && !s3.o({ Gone: 1 }).length) {
        this.story_swear(w, 'the kind hosts a newborn in its place — fresh from the kind and not the one that died')
    }
    let spilled = bed.o({ A: 'Hawk' })[0]?.o({ w: 'Athe_Hawk' })[0]?.o({ TheASpilled: 'peck' })[0]
    if (n === 4 && spilled) {
        this.story_swear(w, 'a pulse addressed to a J that is gone is heard by no one — it spills')
    }
//#endregion
//#region the test routine — Book AthePondJTape
// a hand is outside too (Theory.g TheA_hand_note; TheA_api).  A bed keeps a hand tape that names the sun's tape; the sun is reached only by its
//  tape; snails hosted from a kind.  The outside says two beats; a hand pokes Snail_1 — written on the bed's hand tape with how far the sun had
//   got.  A hand trying the sun's door is told it has none
AthePondJTape(A,w):
    w oai %req:wrangle,eternal
        await &AthePondJTape_drive,w,req
        req%ok = 1

async AthePondJTape_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondJTape_stand(w)
        if (n === 3) this.AthePondJTape_beats(w)
        if (n === 4) this.AthePondJTape_sun_door(w)
    }
    this.AthePondJTape_witness(w)

AthePondJTape_stand(w):
    w.i({ desc: 'a bed with a hand tape naming the sun tape — a sun reached only by its tape — two snails hosted from a kind' })
    let old = this.o({ A: 'Bed' })[0]
    if (old) this.drop(old)
    let bed = this.i({ A: 'Bed' })
    let bw = bed.i({ w: 'Bed' })
    bw.i({ TheAIO: 'hand', after: 'Sun/outside' })
    let sw = bw.i({ TheAKind: 'Snail' }).i({ w: 'Athe_Snail' })
    for (let k = 1; k <= 3; k++) sw.i({ Leaf: String(k) })
    sw.i({ Belly: 'empty' })
    let pit = sw.i({ TheASunpit: 'graze' })
    pit.i({ TheAPass: 'Leaf' })
    pit.i({ TheAPass: 'Belly', watch: 'Leaf' })
    sw.i({ TheASynapse: 'graze', pit: 'graze', sum: 'count' })
    this.TheA_host(bed, 'Snail', 'Snail_1')
    this.TheA_host(bed, 'Snail', 'Snail_2')
    let S = bed.i({ A: 'Sun' })
    S.i({ TheAJ: 'Sun' })
    let su = S.i({ w: 'Athe_Sun' })
    su.i({ TheAIO: 'outside' })
    su.i({ TheASunpit: 'shine' }).i({ TheAPass: 'Ray' })
    su.i({ TheASynapse: 'outside', pit: 'shine', as: 'Ray' })
    let api = (x) => this.TheA_api(bed.o({ A: x })[0]).join(' ') || '—'
    w.i({ Doors: 'Sun ' + api('Sun') + ' / Snail_1 ' + api('Snail_1') })

AthePondJTape_beats(w):
    w.i({ desc: 'the outside says two beats on the sun tape — then a hand pokes Snail_1' })
    for (let b = 1; b <= 2; b++) {
        this.TheA_io('Sun', 'outside', { beat: String(b) })
        this.AthePondAsk_run(w, ['Sun'])
    }
    w.i({ Poked: JSON.stringify(this.TheA_poke_verb({ verb: 'Snail_1', args: ['Snail_1', 'graze'] })).replace(/[",{}]/g, ' ').trim() })
    this.AthePondAsk_run(w, ['Snail_1'])

AthePondJTape_sun_door(w):
    w.i({ desc: 'a hand tries the sun — it has no door a hand may knock' })
    w.i({ Refused: String(this.TheA_poke_verb({ verb: 'Sun' }).error || 'not refused') })

AthePondJTape_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let bed = this.o({ A: 'Bed' })[0]
    if (!bed) return
    if (n === 2 && w.o({ Doors: 'Sun — / Snail_1 graze' }).length) {
        this.story_swear(w, 'a door fed by a tape is the outside\'s — it is not offered to a hand')
    }
    let note = bed.o({ w: 'Bed' })[0]?.o({ TheAIO: 'hand' })[0]?.o({ TheAHeard: 1 })[0]?.sc
    let leaves = bed.o({ A: 'Snail_1' })[0]?.o({ w: 'Athe_Snail' })[0]?.o({ Leaf: 1 }).length
    if (n === 3 && note?.who === 'Snail_1' && note?.door === 'graze' && note?.after === '2' && leaves === 2) {
        this.story_swear(w, 'every knock a hand makes is written on the nearest hand tape — who and which door and how far the outside had got')
    }
    let refused = String(w.o({ Refused: 1 })[0]?.sc.Refused || '')
    if (n === 4 && refused.indexOf('no doors') >= 0) {
        this.story_swear(w, 'a hand cannot knock on the outside\'s door')
    }
//#endregion
//#region the test routine — Book AthePondView
// a view is a Seem the screen holds (Stuffica.g).  Clock_A ticks K_P and K_Q; K_R hears Clock_B, which nobody pokes.  Each tank
//  wears a view of its eggs, fish and food, with a handle that counts commits as a page's $state would.  Step 2 pokes once: both
//   tanks lay, both views commit.  Step 3 pokes once: the tanks turn but nothing they show changes.  Step 4 pokes twice: two
//    turns and a hatch, one commit.  Step 5 the hand feeds K_P — IO, like time — and runs from K_P alone
AthePondView(A,w):
    w oai %req:wrangle,eternal
        await &AthePondView_drive,w,req
        req%ok = 1

async AthePondView_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondView_stand(w)
        if (n === 3) await this.AthePondView_poke(w, 1, 'poke Clock_A once — the tanks turn and nothing they show changes')
        if (n === 4) await this.AthePondView_poke(w, 2, 'poke Clock_A twice — two turns and the eggs hatch in one run')
        if (n === 5) await this.AthePondView_feed(w)
    }
    this.AthePondView_witness(w)

async AthePondView_stand(w):
    w.i({ desc: 'stand Clock_A ticking K_P and K_Q — K_R hearing Clock_B which nobody pokes — a view on each tank — poke once' })
    for (const name of ['Clock_A', 'Clock_B', 'K_P', 'K_Q', 'K_R']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    for (const name of ['Clock_A', 'Clock_B']) {
        let c = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
        c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
        c.i({ TheAAxon: 'clock' })
    }
    for (const [name, clock] of [['K_P', 'Clock_A'], ['K_Q', 'Clock_A'], ['K_R', 'Clock_B']]) {
        let t = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: clock, wake: 'turn', sum: 'count' })
        t.i({ TheAIO: 'hand' })
        t.i({ TheASynapse: 'hand', wake: 'eat', sum: 'count' })
        // the handle a page would hang here is a $state counter; this one keeps a tally the witness reads
        this.Stuffica_view(t, 'fig', ['Egg', 'Fish', 'Fed'], { bumps: 0, commit() { this.bumps++ } })
    }
    await this.AthePondView_poke(w, 1)

async AthePondView_poke(w, n, desc):
    if (desc) w.i({ desc })
    let poke = this.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]
    for (let k = 0; k < n; k++) poke?.i({ TheAPulse: 1 })
    await this.Stuffica_commit(this.TheA_run(w, null, ['Clock_A']))

async AthePondView_feed(w):
    w.i({ desc: 'the hand feeds K_P — a click is IO on its tape — run from K_P alone' })
    this.TheA_io('K_P', 'hand', { food: 'flakes' })
    await this.Stuffica_commit(this.TheA_run(w, null, ['K_P']))

AthePondView_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let tank = (name) => this.Athe_Tank_of(name)
    let view = (name) => tank(name)?.o({ TheAView: 'fig' })[0]
    let commits = (name) => view(name)?.sc.commits || 0
    let bumps = (name) => view(name)?.c.ui?.bumps || 0
    let walks = (name) => tank(name)?.o({ TheASeem: 'fig' })[0]?.sc.walks || 0
    let shows = (name, kind) => this.Stuffica_points(tank(name), 'fig').filter(p => p.sc.TheATrace === kind).length
    if (!view('K_P')) return
    let even = ['K_P', 'K_Q', 'K_R'].every(name => commits(name) === bumps(name))
    if (n === 2 && even && commits('K_P') === 1 && commits('K_Q') === 1 && walks('K_P') === 1 && shows('K_P', 'Egg') === 2 && !walks('K_R') && !commits('K_R')) {
        this.story_swear(w, 'a view is walked only when what it shows moved — it commits once at the end of the run — K_R is never read')
    }
    if (n === 3 && even && walks('K_P') === 2 && walks('K_Q') === 2 && commits('K_P') === 1 && commits('K_Q') === 1) {
        this.story_swear(w, 'plain equivalence stops the wire — a tank that moved without changing what its view shows commits nothing')
    }
    if (n === 4 && even && walks('K_P') === 3 && commits('K_P') === 2 && commits('K_Q') === 2 && shows('K_P', 'Fish') === 2 && !shows('K_P', 'Egg')) {
        this.story_swear(w, 'two turns and a hatch in one run are one commit — the screen never sees the middle of a run')
    }
    let keys = this.Stuffica_points(tank('K_P'), 'fig').filter(p => p.sc.TheATrace === 'Fish').map(p => this.Stuffica_key(p)).sort().join(' ')
    let seed = tank('K_P')?.o({ TheASeem: 'fig' })[0]?.o({ Dip: 'seem' })[0]
    if (n === 4 && keys === 'fig_1 fig_2' && seed?.sc.i === 2) {
        this.story_swear(w, 'a point keeps its name through a hatch — the fish is drawn under the egg’s key and no new name was claimed')
    }
    let tape = tank('K_P')?.o({ TheAIO: 'hand' })[0]?.o({ TheAHeard: 1 }) || []
    if (n === 5 && even && tape.length === 1 && tape[0].sc.food === 'flakes' && shows('K_P', 'Fed') === 1 && commits('K_P') === 3 && walks('K_P') === 4 && commits('K_Q') === 2 && walks('K_Q') === 3 && !walks('K_R')) {
        this.story_swear(w, 'what the hand does is IO — the click is on the tank’s tape and only that tank’s view is walked and commits')
    }
//#endregion
//#region the test routine — Book AthePondGlass
// a view of rows held elsewhere, keeping only what it says (Theory.g TheA_seem_source + %TheASay; Stuffica_view's opts).  A screen
//  keeps its views in its own compartment — here w:Athe_Glass, in the Book's world, which no run moves — reading a tank's rows.
//   Two views of K_P's food: the menu says only what was fed, the tally says how much.  Step 2 feeds flakes; step 3 flakes again
//    (only the count changes); step 4 worms; step 5 points the menu at nothing.  Storica (Storui on Stuffica) stands on this
AthePondGlass(A,w):
    w oai %req:wrangle,eternal
        await &AthePondGlass_drive,w,req
        req%ok = 1

async AthePondGlass_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondGlass_stand(w)
        if (n === 3) await this.AthePondGlass_feed(w, 'flakes', 'feed flakes again — only the count changes')
        if (n === 4) await this.AthePondGlass_feed(w, 'worms', 'feed worms — a new food')
        if (n === 5) await this.AthePondGlass_blind(w)
    }
    this.AthePondGlass_witness(w)

async AthePondGlass_stand(w):
    w.i({ desc: 'stand K_P with a hand — a glass in the Book’s world with two views of K_P’s food — feed flakes' })
    let old = this.o({ A: 'K_P' })[0]
    if (old) this.drop(old)
    let t = this.TheA_stand(this, 'K_P', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
    t.i({ TheAIO: 'hand' })
    t.i({ TheASynapse: 'hand', wake: 'eat', sum: 'count' })
    let glass = w.oai({ w: 'Athe_Glass' })
    this.Stuffica_view(glass, 'menu', ['Fed'], { bumps: 0, commit() { this.bumps++ } }, { from: t, says: [] })
    this.Stuffica_view(glass, 'tally', ['Fed'], { bumps: 0, commit() { this.bumps++ } }, { from: t, says: ['count'] })
    await this.AthePondGlass_feed(w, 'flakes')

async AthePondGlass_feed(w, food, desc):
    if (desc) w.i({ desc })
    this.TheA_io('K_P', 'hand', { food })
    this.TheA_run(w, null, ['K_P'])
    await this.Stuffica_refresh(w.o({ w: 'Athe_Glass' })[0])

async AthePondGlass_blind(w):
    w.i({ desc: 'point the menu at nothing' })
    let glass = w.o({ w: 'Athe_Glass' })[0]
    this.Stuffica_from(glass, 'menu', null)
    await this.Stuffica_refresh(glass, ['menu'])

AthePondGlass_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    let view = (name) => glass.o({ TheAView: name })[0]
    let commits = (name) => view(name)?.sc.commits || 0
    let bumps = (name) => view(name)?.c.ui?.bumps || 0
    let walks = (name) => glass.o({ TheASeem: name })[0]?.sc.walks || 0
    let points = (name) => this.Stuffica_points(glass, name)
    let foods = (name) => points(name).map(p => p.sc.of).sort().join(' ')
    let even = ['menu', 'tally'].every(name => commits(name) === bumps(name))
    if (n === 2 && even && foods('menu') === 'flakes' && !glass.o({ Fed: 1 }).length && commits('menu') === 1 && commits('tally') === 1) {
        this.story_swear(w, 'a view reads rows held elsewhere — the glass shows K_P’s food and holds none of it')
    }
    let menu_keys = points('menu')[0] ? Object.keys(points('menu')[0].sc).join(',') : ''
    if (n === 2 && menu_keys === 'TheATrace,of' && points('tally')[0]?.sc.count === 1) {
        this.story_swear(w, 'a point keeps only what its view says — the menu’s flakes carry no count, the tally’s do')
    }
    if (n === 3 && even && walks('menu') === 2 && commits('menu') === 1 && commits('tally') === 2 && points('tally')[0]?.sc.count === 2) {
        this.story_swear(w, 'a change to a key the view doesn’t say commits nothing — the tally commits and the menu does not')
    }
    if (n === 4 && even && foods('menu') === 'flakes worms' && commits('menu') === 2 && commits('tally') === 3) {
        this.story_swear(w, 'a new row reaches every view of it — both commit once')
    }
    if (n === 5 && even && !points('menu').length && commits('menu') === 3 && walks('tally') === 3 && commits('tally') === 3) {
        this.story_swear(w, 'pointed at nothing, a view lets every point go — one commit — and its neighbour is not walked')
    }
//#endregion
//#region the test routine — Book AthePondMush
// Stuffmush (Stuffica.g): a deep view that walks below a point only when its gate opens it (%TheADeep,open: a kind that opens by
//  itself, or the screen asking by path), and the door a screen's clicks arrive at (Stuffica_arrive → one take).  A pond held on the
//   glass: two Tanks of fish (the chub has fins) and a Heron; Tanks open by themselves.  Step 2 stands the view — the Tanks are open,
//    the chub shut says it has 2 fins; step 3 three clicks (open the chub, shut Q, pin the Heron) are one take; step 4 shuts P while
//     a tench lands in it — P's fish go, P says 4; step 5 opens P again — the chub is still open, its fins back
AthePondMush(A,w):
    w oai %req:wrangle,eternal
        await &AthePondMush_drive,w,req
        req%ok = 1

async AthePondMush_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondMush_stand(w)
        if (n === 3) await this.AthePondMush_click(w, 'three clicks — open the chub, shut Q, pin the Heron — one take', [{ open: 'Tank:P/Fish:chub' }, { shut: 'Tank:Q' }, { pin: 'Heron:grey' }])
        if (n === 4) await this.AthePondMush_click(w, 'shut P while a tench lands in it', [{ shut: 'Tank:P' }], 'tench')
        if (n === 5) await this.AthePondMush_click(w, 'open P again', [{ open: 'Tank:P' }])
    }
    this.AthePondMush_witness(w)

async AthePondMush_stand(w):
    w.i({ desc: 'a glass with an open-gated deep view of a pond held on the glass — Tanks open by themselves' })
    let glass = w.oai({ w: 'Athe_Glass' })
    let text = ['Snap:H', '  Tank:P', '    Fish:chub,age=2', '      Fin:left', '      Fin:right', '    Fish:roach,age=1', '    Weed', '  Tank:Q', '    Fish:dace,age=3', '  Heron:grey'].join('\n')
    glass.c.pond = this.decode_wh_lines(text).C
    this.Stuffica_view(glass, 'mush', ['*'], { bumps: 0, commit() { this.bumps++ } }, { from: glass.c.pond, deep: 1, open: 1, auto: ['Tank'] })
    await this.Stuffica_refresh(glass)

async AthePondMush_click(w, desc, clicks, fish):
    w.i({ desc })
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    if (fish) glass.c.pond.o({ Tank: 'P' })[0]?.i({ Fish: fish, age: 1 })
    for (const click of clicks) this.Stuffica_arrive(glass, { view: 'mush', ...click })
    await this.Stuffica_take(glass)

AthePondMush_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    let view = glass.o({ TheAView: 'mush' })[0]
    let commits = view?.sc.commits || 0
    let even = commits === (view?.c.ui?.bumps || 0)
    let tops = this.Stuffica_points(glass, 'mush')
    let top = (of) => tops.find(p => p.sc.of === of)
    let kids = (point) => point?.o({ TheATrace: 1 }).length || 0
    let chub = top('P')?.o({ TheATrace: 1 }).find(p => p.sc.of === 'chub')
    let tape = glass.o({ TheAIO: 'screen' })[0]
    let heard = tape?.o({ TheAHeard: 1 }) || []
    let tree = this.Stuffmush_tree(glass, 'mush')
    let tanks = tree.find(g => g.kind === 'Tank')
    if (n === 2 && even && commits === 1 && tops.length === 3 && kids(top('P')) === 3 && kids(top('Q')) === 1 && !kids(chub) && chub?.c.kids === 2) {
        this.story_swear(w, 'a kind told to open opens by itself — the Tanks hold their fish — a shut chub says it has 2 fins')
    }
    if (n === 2 && tree.length === 2 && tanks?.rows.length === 2 && tanks.columns[0]?.values.length === 2 && !tanks.columns[0].fact) {
        this.story_swear(w, 'Stuffmush groups rows as Stuffing did — the two Tanks are one group and their names a spread')
    }
    if (n === 3 && even && commits === 2 && tape?.sc.takes === 1 && heard.length === 3 && heard.every(h => h.sc.take === 1) && kids(chub) === 2 && !kids(top('Q')) && top('Q')?.c.kids === 1) {
        this.story_swear(w, 'three clicks arrive as one take — on the tape — one walk opens the chub and shuts Q though Tanks open by themselves')
    }
    if (n === 3 && tree.find(g => g.kind === 'Heron')?.rows[0]?.pin) {
        this.story_swear(w, 'a pin is said on the tree by path — the Heron lit')
    }
    if (n === 4 && even && commits === 3 && !kids(top('P')) && top('P')?.c.kids === 4) {
        this.story_swear(w, 'shut a row and its points go — it says it now holds 4')
    }
    if (n === 5 && even && commits === 4 && kids(top('P')) === 4 && kids(chub) === 2) {
        this.story_swear(w, 'opened again a row shows what was open inside it — the chub still shows its fins')
    }
//#endregion
//#region the test routine — Book AthePondReseat
// a view of a whole tree, re-seated on another (Theory.g %TheADeep; Stuffica_view's deep).  Storica's open step is this: the
//  recorded snap, decoded to C, seen whole; when the live run's snap of that step arrives the same view is pointed at it, and
//   it holds still — each point pairs with the one it was, what fits stays put (a screen glows it), what changed shifts in place.
//    The trees are held elsewhere (on the glass's .c, as Story holds The); only the view's points are in the world.  Step 2
//     seats the recorded pond; step 3 re-seats on an equal tree; step 4 on a changed one (chub older, a roach, no weather);
//      step 5 refreshes with nothing moved
AthePondReseat(A,w):
    w oai %req:wrangle,eternal
        await &AthePondReseat_drive,w,req
        req%ok = 1

async AthePondReseat_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondReseat_stand(w)
        if (n === 3) await this.AthePondReseat_seat(w, 'equal', 'point the view at the live tree — equal to the recorded one')
        if (n === 4) await this.AthePondReseat_seat(w, 'changed', 'point the view at a live tree that changed — the chub older, a roach come, the weather gone')
        if (n === 5) await this.AthePondReseat_refresh(w)
    }
    this.AthePondReseat_witness(w)

// the pond as snaps say it: recorded, an equal live one, a changed live one
AthePondReseat_snap(which):
    let chub = which === 'changed' ? '    Fish:chub 2,born=5' : '    Fish:chub 2,born=4'
    let tail = which === 'changed' ? ['    Fish:roach 3,born=6'] : ['    Weather:warm']
    return ['Snap:H', '  w:Pond', '    Fish:minnow 1,born=1', '      Fin:left', '      Fin:right', chub, ...tail].join('\n')

AthePondReseat_tree(which):
    return this.decode_wh_lines(this.AthePondReseat_snap(which)).C

async AthePondReseat_stand(w):
    w.i({ desc: 'a glass with a deep view of the recorded pond — a snap decoded to C, held on the glass, not in the world' })
    let glass = w.oai({ w: 'Athe_Glass' })
    glass.c.trees = { recorded: this.AthePondReseat_tree('recorded') }
    this.Stuffica_view(glass, 'pond', ['*'], { bumps: 0, commit() { this.bumps++ } }, { from: glass.c.trees.recorded, deep: 1 })
    await this.Stuffica_refresh(glass)
    glass.c.names = this.AthePondReseat_names(glass)

async AthePondReseat_seat(w, which, desc):
    w.i({ desc })
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    glass.c.trees[which] = this.AthePondReseat_tree(which)
    this.Stuffica_from(glass, 'pond', glass.c.trees[which])
    await this.Stuffica_refresh(glass)

async AthePondReseat_refresh(w):
    w.i({ desc: 'refresh the view with nothing moved' })
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (glass) await this.Stuffica_refresh(glass)

// every point, depth first, as of:name — what the screen keys by
AthePondReseat_names(glass):
    let out = {}
    let visit = (point) => {
        out[point.sc.of] = this.Stuffica_key(point)
        for (const kid of point.o({ TheATrace: 1 })) visit(kid)
    }
    for (const point of this.Stuffica_points(glass, 'pond')) visit(point)
    return out

AthePondReseat_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    let view = glass.o({ TheAView: 'pond' })[0]
    let commits = view?.sc.commits || 0
    let even = commits === (view?.c.ui?.bumps || 0)
    let seem = glass.o({ TheASeem: 'pond' })[0]
    let walk = seem?.o({ TheAWalk: 1 })[0]?.sc || {}
    let names = this.AthePondReseat_names(glass)
    let first = glass.c.names || {}
    let held = (keys) => keys.every(k => names[k] && names[k] === first[k])
    let pond = this.Stuffica_points(glass, 'pond')[0]
    let fins = pond?.o({ TheATrace: 1 }).find(p => p.sc.of === 'minnow 1')?.o({ TheATrace: 1 }).length
    if (n === 2 && even && commits === 1 && walk.neu === 6 && pond?.sc.of === 'Pond' && fins === 2 && !glass.o({ Fish: 1 }).length) {
        this.story_swear(w, 'a deep view seats a whole tree — every line a point, nested as the snap is, and the tree held elsewhere')
    }
    if (n === 3 && even && commits === 2 && walk.reseat && walk.fit === 6 && !walk.neu && !walk.shift && !walk.gone && held(Object.keys(first))) {
        this.story_swear(w, 're-seated on an equal tree every point fits and keeps its name — one commit, though the sheet says the same')
    }
    let how = (of) => {
        let found = null
        let visit = (point) => {
            if (point.sc.of === of) found = point.c.how
            for (const kid of point.o({ TheATrace: 1 })) visit(kid)
        }
        if (pond) visit(pond)
        return found
    }
    if (n === 4 && even && commits === 3 && walk.reseat && walk.fit === 4 && walk.shift === 1 && walk.neu === 1 && walk.gone === 1 && held(['Pond', 'minnow 1', 'left', 'right', 'chub 2']) && how('chub 2') === 'shift' && how('roach 3') === 'neu' && !names.warm) {
        this.story_swear(w, 'a line that changed shifts in place — the same name — a new line comes in and a lost one goes')
    }
    if (n === 5 && even && commits === 3 && !walk.reseat && walk.fit === 6 && seem?.sc.walks === 4) {
        this.story_swear(w, 'walked again with nothing moved, a seated view commits nothing — and nothing glows')
    }
//#endregion
//#region the test routine — Book AthePondGround
// what an A stands on (Ghost/A/Ground.g; spec/Aprac_todo.md §0.5).  A Ground is a list of .g derived from the Ground tags on
//  Waft:Everything; Ground_stand says it on an A — a %GroundUsed and a %TheACode:Ground/<Name> for each Ground in the closure.
//   It stands real Grounds a pond runner already holds, so nothing is fetched: step 2 Core alone, step 3 CoreTesting (which pulls
//    Core in beneath it), step 4 the same plus a name no area wears, step 5 nothing at all.  Green only on a runner that loaded
//     Ghost/A/Ground.g beside Theory, Stuffica and this file
AthePondGround(A,w):
    w oai %req:wrangle,eternal
        await &AthePondGround_drive,w,req
        req%ok = 1

async AthePondGround_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondGround_stand(w, ['Core'], 'stand an A on Ground/Core — the base — and nothing else')
        if (n === 3) this.AthePondGround_stand(w, ['CoreTesting'], 'ask for Ground/CoreTesting instead — it stands on Core')
        if (n === 4) this.AthePondGround_stand(w, ['CoreTesting', 'Nope'], 'ask for a Ground no area wears beside it')
        if (n === 5) this.AthePondGround_stand(w, [], 'name no Ground at all')
    }
    this.AthePondGround_witness(w)

AthePondGround_A(w):
    return this.o({ A: 'Athe_Grounded' })[0] ?? null

AthePondGround_stand(w, names, desc):
    w.i({ desc })
    let A = this.AthePondGround_A(w) || this.i({ A: 'Athe_Grounded' })
    w.c.firm = this.Ground_stand(A, names)

// a Ground's code, said right: every .g of it a layer carrying the digest loaded here, and the chain digest over them
AthePondGround_whole(A, name):
    let code = A?.o({ TheACode: 'Ground/' + name })[0]
    if (!code) return false
    let paths = this.Ground_loads(name)
    let layers = code.o({ TheALayer: 1 })
    if (layers.length !== paths.length) return false
    let diges = paths.map(p => this.Lies_ghost_get(p))
    if (!diges.every((d, k) => d && layers[k].sc.TheALayer === paths[k] && layers[k].sc.dige === d)) return false
    return code.sc.dige === this.TheA_digest(diges.join(' '))

AthePondGround_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let A = this.AthePondGround_A(w)
    if (!A) return
    let used = A.o({ GroundUsed: 1 }).map(u => u.sc.GroundUsed + (u.sc.via ? '<' + u.sc.via : '')).sort().join(' ')
    let codes = A.o({ TheACode: 1 }).map(c => c.sc.TheACode).sort().join(' ')
    let refused = A.o({ GroundRefused: 1 }).map(r => r.sc.GroundRefused + ':' + r.sc.why).join(' ')
    if (n === 2 && used === 'Core' && codes === 'Ground/Core' && this.AthePondGround_whole(A, 'Core') && w.c.firm && this.Ground_firm(A)) {
        this.story_swear(w, 'an A stands on Ground/Core — its three .g as layers — each with the digest loaded here — and it is Firm')
    }
    if (n === 3 && used === 'Core<CoreTesting CoreTesting' && codes === 'Ground/Core Ground/CoreTesting' && this.AthePondGround_whole(A, 'Core') && this.AthePondGround_whole(A, 'CoreTesting') && w.c.firm && !refused) {
        this.story_swear(w, 'asked for a Ground the A stands on it and on Core beneath — Core said as pulled in — not asked')
    }
    if (n === 4 && used === 'Core<CoreTesting CoreTesting' && refused === 'Nope:unknown' && w.c.firm) {
        this.story_swear(w, 'a Ground no area wears is refused by name — and what could stand still stands')
    }
    if (n === 5 && !used && !codes && !refused && !w.c.firm && typeof this.Ground_stand === 'function') {
        this.story_swear(w, 'named nothing the A lets its Grounds go — the rows go and the code stays on the House')
    }
//#endregion
//#region the test routine — Book AthePondAside
// code kept aside (Housing.ghost_aside; spec/AtheoryStory_todo.md §1 "One tab") — the first step to two Storys in one tab.  A file
//  loaded aside has its methods kept as a version and Theory told, but no House gets them; only an A holding it runs it, through
//  TheA_as.  Step 2 loads Ghost/A/AtheAside.g (a toy in no Ground) aside; step 3 lets it land; step 4 stands A:Athe_Aside holding
//    it — at the kept digest, and no House has its method; step 5 the A runs it; step 6 gives the A a w:Athe_Aside, which the
//     House's own think can reach only through the A (Housing do_fn_for → Theory TheA_dispatches), and whose named req the House's
//      req pump finds the same way (Stuff _req_do_one passes the req's A; Housing _req_named) — sworn at step 7, since the w
//       makes the req when it is thought and the pump reaches it after this Book's witness has run.  The A is stood only once the toy is surely
//     loaded, so a cold tab and one that kept it aside on an earlier run snap the same (the kept dige lives on the top House and
//      outlives a run — standing the A at step 2 gave it its digest at step 2 on a warm tab, step 4 on a cold one).  Green only on a
//     runner that ghost_loaded Theory.g beside this file, and never loaded AtheAside.g flat
AthePondAside(A,w):
    w oai %req:wrangle,eternal
        await &AthePondAside_drive,w,req
        req%ok = 1

async AthePondAside_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 7
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 6) this.AthePondAside_w(w)
        if (n === 7) w.i({ desc: 'the House has pumped the req the toy’s w made — look where it was found' })
        if (n === 2) this.AthePondAside_load(w)
        if (n === 3) w.i({ desc: 'let the toy land — kept as a version and on no House' })
        if (n === 4) this.AthePondAside_stand(w)
        if (n === 5) this.AthePondAside_run(w)
    }
    this.AthePondAside_witness(w)

AthePondAside_path():
    return 'Ghost/A/AtheAside.g'

AthePondAside_A(w):
    return this.o({ A: 'Athe_Aside' })[0] ?? null

AthePondAside_load(w):
    w.i({ desc: 'load a toy kept aside — no A holds it yet' })
    this.top_House().Lies_ghost_include?.(this.AthePondAside_path(), { aside: 1 })

AthePondAside_stand(w):
    w.i({ desc: 'stand an A holding the toy — it takes the digest kept aside' })
    if (typeof this.TheA_stand === 'function') this.TheA_stand(this, 'Athe_Aside', [this.AthePondAside_path()])

AthePondAside_run(w):
    w.i({ desc: 'run the toy through its A' })
    let A = this.AthePondAside_A(w)
    let me = A ? this.TheA_as(A) : null
    if (me && typeof me.Athe_Aside_hello === 'function') me.Athe_Aside_hello(w)

AthePondAside_w(w):
    w.i({ desc: 'give the A a w of the toy — the House thinks it, and only the A has its method' })
    let A = this.AthePondAside_A(w)
    if (A) A.oai({ w: 'Athe_Aside' })

// the toy's method is on no House: not on this one, not in the ghosts every House is given, not said to come from anywhere
AthePondAside_absent():
    let top = this.top_House()
    return typeof this.Athe_Aside_hello !== 'function' && !top.ghosts?.Athe_Aside_hello && !top.ghost_origin?.Athe_Aside_hello

AthePondAside_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let A = this.AthePondAside_A(w)
    if (!A) return
    let path = this.AthePondAside_path()
    let kept = this.top_House().ghost_aside_dige?.[this.TheA_meta(path)]
    let layer = A.o({ TheACode: 1 })[0]?.o({ TheALayer: path })[0]
    if (n === 4 && kept && layer?.sc.dige === kept && this.AthePondAside_absent()) {
        this.story_swear(w, 'kept aside — the A holds the toy at the digest kept and no House has its method')
    }
    let said = w.o({ AsideSaid: 'hello' })[0]
    if (n === 5 && said?.sc.by === 'its A' && this.AthePondAside_absent()) {
        this.story_swear(w, 'through its A the toy runs — and still no House has it')
    }
    let tw = A.o({ w: 'Athe_Aside' })[0]
    let thought = tw?.o({ AsideThought: 1 })[0]
    if (n === 6 && thought?.sc.by === 'its A' && this.AthePondAside_absent() && typeof this.Athe_Aside !== 'function') {
        this.story_swear(w, 'the House thinks the toy’s w through its A — the w’s method is on no House')
    }
    let asked = tw?.o({ AsideAsked: 1 })[0]
    if (n === 7 && asked?.sc.by === 'its A' && typeof this.req_Athe_Aside_ask !== 'function') {
        this.story_swear(w, 'the House pumps the toy’s req by name through its A — req_Athe_Aside_ask is on no House')
    }
//#endregion
//#region the test routine — Book AtheStoryInStory
// a Story in a Story (spec/AtheoryStory_todo.md): this Book — run by the page's Story (Story.svelte) — stands a Desk holding the
//  new Story (Ground/Story, StoryFu kept aside, Ground.g Desk_story) and gives it a Book to run, AthePondRounds; then looks at
//   the inner Story from outside.  The Desk is its own House (H:Desk, its own clock).  Step 2 stands the Desk, gives it the Book
//    and HOLDS until the inner Story says it finished (a gate req with a ttlilt — the only hold Story's step poll reads; the first
//     probe showed the outer Book done ~4s before the inner one began) — all in one step, so no snap catches the Desk's code half
//      landed (cold, warm and fresh tabs each caught it differently when standing was a step of its own); step 3 looks.  Green only on a runner that ghost_loaded Theory, Stuffica, Ground,
//      AtheFishTesting and AtheTesting (AthePondRounds runs on them), and never loaded StoryFu.g flat.
//  THE LEASH (spec/AtheoryStory_todo.md §5): the inner Story is walked stop by stop — step 2 stands it leashed at ready, steps
//   3–6 let it through one of its 4 steps each, step 7 unleashes it to finish.  Each outer step moves the leash and holds until
//    the inner says it stands there (%StoryAt), so each snap catches the inner standing still, never mid-step
AtheStoryInStory(A,w):
    w oai %req:wrangle,eternal
        await &AtheStoryInStory_drive,w,req
        req%ok = 1

async AtheStoryInStory_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 7
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) w.i({ desc: 'stand a Desk holding the new Story — kept aside — give it a Book — AthePondRounds — leashed — and wait till it stands ready' })
        if (n >= 3 && n <= 6) w.i({ desc: `let the inner Story through its step ${n - 2} — and wait till it stands there` })
        if (n === 7) w.i({ desc: 'unleash it — and wait for it to finish' })
        let stale = w.o({ req: 'inner_run' })[0]
        if (stale) w.drop(stale)
    }
    if (n >= 2 && n <= 7 && typeof this.Desk_leash === 'function') {
        if (n === 2) {
            this.Desk_leash(this, 'ready')
        }
        else if (n <= 6) {
            this.Desk_leash(this, 'step', n - 2)
        }
        else {
            this.Desk_leash(this)
        }
        if (n === 2) this.Desk_story(this, 'AthePondRounds')
        let want = n === 2 ? 'ready' : n <= 6 ? 'step' : 'finished'
        let k = n >= 3 && n <= 6 ? n - 2 : undefined
        this.AtheStoryInStory_hold(w, (sw) => this.AtheStoryInStory_stands(sw, want, k))
    }
    this.AtheStoryInStory_witness(w)

// the Desk's House, and the inner Story's w on it
AtheStoryInStory_desk():
    return this.o({ H: 'Desk' })[0] ?? null

AtheStoryInStory_inner(w):
    return this.AtheStoryInStory_desk()?.o({ A: 'Desk' })[0]?.o({ A: 'Story' })[0]?.o({ w: 'Story' })[0] ?? null

// does the inner Story stand at this stop?  (%StoryAt — StoryFu's Story_at)
AtheStoryInStory_stands(sw, at, n):
    let row = sw?.o({ StoryAt: 1 })[0]
    return !!row && row.sc.StoryAt === at && (n == null || row.sc.n === n)

// hold a step until the inner Story says it finished (or, given done, until done(inner w)): a one-shot gate, its ttlilt the hold
//  (90s a bound, never a wait).  Checked only by the gate's own body: a pass pumps wrangle (this drive) before it, so the body
//   sees the drive's latest; finishing it from the drive instead threw "do req%finished" (the pump had already listed it).
//    The body reads the current done off the gate (req.c.done): doai wires a body once, so a done closed over by it was the
//     FIRST step's done for ever (probe 2 of the leash).  Once done the gate finishes and drops — no footprint
AtheStoryInStory_hold(w, done):
    done = done || ((sw) => !!sw?.o({ StoryFinished: 1 })[0])
    w.doai({ req: 'inner_run' })?.((req) => {
        if (this.AtheStoryInStory_gate(w, req)) return
        req.sc.ok = 1
    })
    let held = w.o({ req: 'inner_run' })[0]
    if (!held || held.sc.finished) return
    held.c.done = done
    if (!held.c.held) {
        held.c.held = 1
        this.i_req_ttlilt(held, 90)
    }

// the gate's check: when its done holds, finish and drop it (true)
AtheStoryInStory_gate(w, gate):
    if (!gate || gate.sc.finished || !gate.c.done) return false
    if (!gate.c.done(this.AtheStoryInStory_inner(w))) return false
    w.finish(gate)
    w.drop(gate)
    return true

// the inner Story shows as it is — its w's own rows (its run line, where it stands, its leash, its oaths, its finish) and its
//  plan (The: the inner Book's toc — its steps, digests, oaths, Entcases) — but what grows or races stays out of this Book's snap:
//   The's TimeSpool (samples every run), This (every step's got_snap, whole), the off-pump queue (wh), the run's House.  Each
//    folded by .c (the line stays, its subtree goes, no mark printed) — owner 2026-10-30: "we've muted snap too suddenly - we want
//     to see its representation of how it is".  So a re-record of the inner Book reds this one: its digests are printed here
AtheStoryInStory_fold(w, sw, fin, steps, book):
    if (!sw) return
    book = book || 'AthePondRounds'
    let The = sw.o({ The: 1 })[0]
    for (const bulk of [The?.o({ TimeSpool: 1 })[0], sw.o({ This: 1 })[0], sw.o({ wh: 1 })[0]]) {
        if (bulk && !bulk.c.dontSnap) bulk.c.dontSnap = 1
    }
    // the inner's Run House: folded by .c (the inner snaps it as its own root, so a mark on its line would show there)
    let desk = this.AtheStoryInStory_desk()
    let inner = desk?.o({ H: book })[0]
    if (inner && !inner.c.dontSnap) inner.c.dontSnap = 1
    // …and the inner Story's channels on the Desk's House (its ave: This with every step's got_snap, its analysis, its oaths;
    //  its action buttons and their status label) — the inner's own bookkeeping, timed by its disk checks, not the outer's
    //   (they leaked into a leashed run's snaps and reddened replays).  Folded the same way: the line stays, the rest goes
    for (const ch of ['ave', 'actions']) {
        let wc = desk?.o({ watched: ch })[0]
        if (wc && !wc.c.dontSnap) wc.c.dontSnap = 1
    }
    if (fin) w.oai({ InnerRun: book }, { steps: steps.length, ok: steps.filter(s => s.sc.ok && !s.sc.caveat).length })

AtheStoryInStory_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    // the Story stands in the Desk and runs the Desk's code (A in A): the code is on A:Desk, the dispatch is A:Story's
    let AD = this.AtheStoryInStory_desk()?.o({ A: 'Desk' })[0]
    let A = AD?.o({ A: 'Story' })[0]
    if (!A) return
    let code = AD.o({ TheACode: 'Ground/Story' })[0]
    if (n >= 2 && code?.sc.dige && AD.o({ GroundAside: 1 }).length && !A.o({ TheACode: 1 }).length && !this.Ghostmeta_Ghost_O_StoryFu && this.TheA_dispatches(A)) {
        this.story_swear(w, 'a Desk stands the new Story kept aside — its code on the A — on no House')
    }
    let sw = this.AtheStoryInStory_inner(w)
    if (n >= 2 && sw?.o({ run: 'AthePondRounds' })[0]) {
        this.story_swear(w, 'the inner Story planned its run — the House thought it through the A')
    }
    let fin = sw?.o({ StoryFinished: 'AthePondRounds' })[0]
    let steps = sw?.c.This?.o({ Step: 1 }) ?? []
    let green = steps.filter(s => s.sc.ok && !s.sc.caveat).length
    this.AtheStoryInStory_fold(w, sw, null, steps)
    this.AtheStoryInStory_where(w, sw, green)
    if (n === 2 && this.AtheStoryInStory_stands(sw, 'ready') && !steps.some(s => s.sc.ok) && (sw?.c.The?.o({ step: 1 }).length ?? 0) === 4) {
        this.story_swear(w, 'the inner Story stands ready — its 4 steps known — none run — held by the leash')
    }
    if (n >= 3 && n <= 6 && this.AtheStoryInStory_stands(sw, 'step', n - 2) && green === n - 2 && !steps.some(s => s.sc.Step > n - 2 && s.sc.ok)) {
        this.story_swear(w, `the inner Story stands after its step ${n - 2} — green so far — and goes no further`)
    }
    if (n >= 7 && fin && steps.length && steps.every(s => s.sc.ok && !s.sc.caveat)) {
        this.story_swear(w, 'the inner Story ran its Book green — and told its own w it finished — not the page')
    }

// where the inner Story stands, on this Book's w: one %InnerRun row (replaced as it moves) — so each snap says the stop it caught,
//  and the leash beside it (both halves of the handshake)
AtheStoryInStory_where(w, sw, green):
    let at = sw?.o({ StoryAt: 1 })[0]
    if (!at) return
    let want = { InnerRun: 'AthePondRounds', at: at.sc.StoryAt }
    if (at.sc.n != null) want.n = at.sc.n
    let leash = sw.o({ StoryLeash: 1 })[0]
    want.leash = leash ? (leash.sc.n != null ? `${leash.sc.StoryLeash} ${leash.sc.n}` : leash.sc.StoryLeash) : 'none'
    let steps = sw.c.This?.o({ Step: 1 }) ?? []
    want.steps = steps.length
    want.ok = green
    let caveat = steps.filter(s => s.sc.ok && s.sc.caveat).length
    let red = steps.filter(s => s.sc.dige && !s.sc.ok).length
    if (caveat) want.caveat = caveat
    if (red) want.red = red
    this.AtheStoryInStory_says_why(sw, steps)
    let row = w.o({ InnerRun: 1 })[0]
    if (row && JSON.stringify(row.sc) === JSON.stringify(want)) return
    if (row) w.drop(row)
    w.i(want)

// an inner step that isn't green says why on the console, once: its lines that differ from its fixture (INNERDIFF) — the
//  outer snap holds only the count, and the inner's own snaps are folded out of it
AtheStoryInStory_says_why(sw, steps):
    sw.c.said_why = sw.c.said_why || {}
    for (const s of steps) {
        let n = s.sc.Step
        if (!s.sc.dige || (s.sc.ok && !s.sc.caveat) || sw.c.said_why[n]) continue
        sw.c.said_why[n] = 1
        let got = String(s.sc.got_snap ?? '').split('\n')
        let exp = String(sw.c.exp_snaps?.[n] ?? s.sc.exp_snap ?? '').split('\n')
        let gs = new Set(got), es = new Set(exp)
        let lines = [...exp.filter(l => !gs.has(l)).map(l => '- ' + l), ...got.filter(l => !es.has(l)).map(l => '+ ' + l)]
        console.log(`INNERDIFF step=${n} ok=${s.sc.ok ? 1 : 0} caveat=${s.sc.caveat ? 1 : 0} got=${got.length} exp=${exp.length}\n` + lines.slice(0, 40).map(l => l.slice(0, 240)).join('\n'))
    }

//#endregion
//#region the test routine — Book AthePondFocus
// a FOCUS on a deep view (Stuffica_focus; spec/AtheoryStory_todo.md §3 — the step explorer's lens): after a re-seat, what moved,
//  with its parents, and the rest folded to counts; a pinned point (by its Dip name) shown whole wherever it goes.  The pond is
//   AthePondReseat's.  Step 2 seats the recorded pond; step 3 re-seats on the changed one (chub older, a roach, no weather) and
//    focuses; step 4 pins the minnow; step 5 walks again with nothing moved
AthePondFocus(A,w):
    w oai %req:wrangle,eternal
        await &AthePondFocus_drive,w,req
        req%ok = 1

async AthePondFocus_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondFocus_seat(w, 'recorded', 'seat a deep view on the recorded pond')
        if (n === 3) await this.AthePondFocus_seat(w, 'changed', 're-seat it on the changed pond and focus — what moved, in context')
        if (n === 4) this.AthePondFocus_pin(w)
        if (n === 5) await this.AthePondFocus_seat(w, 'changed', 'walk again with nothing moved')
        this.AthePondFocus_say(w)
    }
    this.AthePondFocus_witness(w)

async AthePondFocus_seat(w, which, desc):
    w.i({ desc })
    let glass = w.oai({ w: 'Athe_Glass' })
    if (!glass.o({ TheAView: 'pond' }).length) this.Stuffica_view(glass, 'pond', ['*'], null, { deep: 1 })
    glass.c.trees = glass.c.trees || {}
    glass.c.trees[which] = glass.c.trees[which] || this.AthePondReseat_tree(which)
    this.Stuffica_from(glass, 'pond', glass.c.trees[which])
    await this.Stuffica_refresh(glass)

AthePondFocus_pin(w):
    w.i({ desc: 'pin the minnow — by its name — and focus again' })
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    let key = this.AthePondReseat_names(glass)['minnow 1']
    if (key) glass.c.pins = { [key]: 1 }

// the focus, said on the glass — unpinned, and with the pins if there are any
AthePondFocus_say(w):
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass || typeof this.Stuffica_focus !== 'function') return
    glass.oai({ Focus: 'moved' }, { said: this.Stuffica_focus_said(this.Stuffica_focus(glass, 'pond')) })
    if (glass.c.pins) glass.oai({ Focus: 'pinned' }, { said: this.Stuffica_focus_said(this.Stuffica_focus(glass, 'pond', { pins: glass.c.pins })) })

AthePondFocus_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let glass = w.o({ w: 'Athe_Glass' })[0]
    if (!glass) return
    let moved = glass.o({ Focus: 'moved' })[0]?.sc.said
    let pinned = glass.o({ Focus: 'pinned' })[0]?.sc.said
    if (n === 3 && moved === '0Pond | 1…1 | 1chub 2[shift] | 1roach 3[neu] | 1-Weather:warm') {
        this.story_swear(w, 'focused after a re-seat the eye lands on what moved — changed — new — gone — under its parent — the rest folds to a count')
    }
    if (n === 4 && pinned === '0Pond | 1minnow 1 | 2left | 2right | 1chub 2[shift] | 1roach 3[neu] | 1-Weather:warm') {
        this.story_swear(w, 'a pinned point shows whole — by its name — beside what moved')
    }
    if (n === 5 && moved === '0…1' && pinned === '0Pond | 1minnow 1 | 2left | 2right | 1…2') {
        this.story_swear(w, 'when nothing moved the focus folds to one row — and a pin still shows its point')
    }
//#endregion
//#region the test routine — Book AtheStoryShow
// THE WAY IN to see the new Story (owner 2026-10-29: "a Book that just loads this latest thing I'm after in the inner H, so I can
//  see it").  Stands a Desk whose new Story (StoryFu, kept aside) runs AthePondFocus — the step explorer's own Book — and leaves it
//   standing.  On the runner tab, find the House called Desk: its Storica is the inner Story's — the step strip, the snap panel,
//    and the focus / since prev / pin controls (spec/AtheoryStory_todo.md §3).  Step 2 stands it and waits for the inner run; step 3
//     is where you look.  Needs the same ghost_loads as AtheStoryInStory
AtheStoryShow(A,w):
    w oai %req:wrangle,eternal
        await &AtheStoryShow_drive,w,req
        req%ok = 1

async AtheStoryShow_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) w.i({ desc: 'stand a Desk whose new Story runs AthePondFocus — and wait for it' })
        if (n === 3) w.i({ desc: 'look — on the runner tab the House called Desk shows the inner Story in Storica' })
    }
    if (n === 2 && typeof this.Desk_story === 'function') {
        this.Desk_story(this, 'AthePondFocus')
        this.AtheStoryInStory_hold(w)
    }
    let sw = this.AtheStoryInStory_inner(w)
    let fin = sw?.o({ StoryFinished: 'AthePondFocus' })[0]
    let steps = sw?.c.This?.o({ Step: 1 }) ?? []
    this.AtheStoryInStory_fold(w, sw, fin, steps, 'AthePondFocus')
    if (n >= 3 && fin && steps.length && steps.every(s => s.sc.ok && !s.sc.caveat)) {
        this.story_swear(w, 'the inner Story ran the step explorer’s Book green — and stands there to be looked at')
    }
//#endregion
//#region the test routine — Book AtheStoryWalk
// THE WAY IN to the debugger (spec/AtheoryStory_todo.md §6 item 1: a human holds the leash).  Stands a Desk whose new Story is
//  held at ready on AthePondRounds, and leaves it held.  On the runner tab, the House called Desk: Storica's head says ⏸ ready, and
//   step · to red · continue move the leash (Desk_leash_on); each stop opens the step it stopped after.  Needs the same ghost_loads
//    as AtheStoryInStory
AtheStoryWalk(A,w):
    w oai %req:wrangle,eternal
        await &AtheStoryWalk_drive,w,req
        req%ok = 1

async AtheStoryWalk_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 2
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) {
            w.i({ desc: 'stand a Desk whose new Story is held at ready — and leave it there for a hand' })
            this.Desk_leash(this, 'ready')
            this.Desk_story(this, 'AthePondRounds')
        }
    }
    if (n === 2) this.AtheStoryInStory_hold(w, sw => this.AtheStoryInStory_stands(sw, 'ready'))
    let sw = this.AtheStoryInStory_inner(w)
    this.AtheStoryInStory_fold(w, sw, null, [])
    let steps = sw?.c.This?.o({ Step: 1 }) ?? []
    if (n >= 2 && this.AtheStoryInStory_stands(sw, 'ready') && !steps.some(s => s.sc.ok)) {
        this.story_swear(w, 'the inner Story stands ready and held — waiting for a hand on its leash')
    }
//#endregion
//#region the test routine — Book AtheStorySabotage
// EVERY OATH PROVES IT BITES (spec/AtheoryStory_todo.md §6 item 2).  Before this, each oath was sabotaged once by hand: edit the
//  real method, run the Books, put it back by checksum (Atheory_design §1.10, S1–S27).  Here a Book does it.  The guarded Book
//   (AthePondRounds) declares a %Sabotage in its toc — beside the oaths it bites — naming the real method (of, method), the
//    variant standing in for it (with: a method of this test ghost), the step it shows at, and the oath slugs it must fell:
//      Sabotage:boundary_readies_nobody,of:Ghost/A/Theory.g,method:TheA_boundary,with:AtheSabotage_…,at:3,bites:a b
//    (at:, never step: — The finds its steps by presence, o({step:1}), so a row carrying step: is taken for a step and merged onto
//     it: the first run folded this row onto step=3, its mainkey lost, and nothing found it)
//   — so the edge between a test variant and the real code is a particle Credence can see (which methods which oaths guard;
//    which oaths never bit).  (The owner placed it on the test ghost's Ground; Ground tocs are derived by wafts_keep.js from the hand-kept Wafts,
//     so it sits in the Book's toc until the Ground's recipe is kept by hand.)
//  Step 2 stands the inner Story held at ready and reads the declaration off its The.  Step 3 pushes the variant onto the
//   INNER RUN'S HOUSE only (a House's methods are its own properties — Housing.ghostsHaunt assigns them — so one House can run a
//    variant while the tab runs the real one) and leashes it to red: it should stop at its first red, the declared step, with
//     exactly the declared oaths fallen.  Step 4 pulls the variant, resets the inner, and lets it run free: green again
AtheStorySabotage(A,w):
    w oai %req:wrangle,eternal
        await &AtheStorySabotage_drive,w,req
        req%ok = 1

async AtheStorySabotage_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        let stale = w.o({ req: 'inner_run' })[0]
        if (stale) w.drop(stale)
        if (n === 2) {
            w.i({ desc: 'stand a Desk whose new Story runs AthePondRounds — held at ready — and read the sabotage its toc declares' })
            this.Desk_leash(this, 'ready')
            this.Desk_story(this, 'AthePondRounds')
        }
        if (n === 3) {
            w.i({ desc: 'push the variant onto the inner run’s House and let it run to its first red' })
            this.Desk_leash(this, 'red')
        }
        if (n === 4) {
            w.i({ desc: 'pull the variant — reset the inner Story — and let it run free' })
            this.AtheStorySabotage_pull(w)
            this.Desk_leash(this)
            let D = this.AtheStoryInStory_desk()
            if (D) this.Desk_reset(D)
        }
    }
    if (n === 3) this.AtheStorySabotage_push(w)
    if (n === 2) this.AtheStoryInStory_hold(w, sw => this.AtheStoryInStory_stands(sw, 'ready'))
    if (n === 3) this.AtheStoryInStory_hold(w, sw => this.AtheStoryInStory_stands(sw, 'step') || this.AtheStoryInStory_stands(sw, 'finished'))
    if (n === 4) this.AtheStoryInStory_hold(w)
    this.AtheStorySabotage_witness(w)

// the declaration, off the inner Story's The (its Book's toc)
AtheStorySabotage_declared(w):
    return this.AtheStoryInStory_inner(w)?.c.The?.o({ Sabotage: 1 })[0] ?? null

// the inner run's House — where the variant goes, and only there
AtheStorySabotage_house(w):
    let sw = this.AtheStoryInStory_inner(w)
    return sw ? this.AtheStoryInStory_desk()?.o({ H: sw.sc.Book })[0] ?? null : null

// push: the run's House answers method with the variant.  Idempotent; asked every pass of step 3 until the House stands
AtheStorySabotage_push(w):
    let sab = this.AtheStorySabotage_declared(w)
    let R = this.AtheStorySabotage_house(w)
    if (!sab || !R || R.c.sabotaged) return
    let method = String(sab.sc.method)
    let variant = R[String(sab.sc.with)]
    if (typeof variant !== 'function' || typeof R[method] !== 'function') return
    R[method] = variant
    R.c.sabotaged = sab.sc.Sabotage
    w.oai({ Sabotaged: sab.sc.Sabotage }, { method })

// pull: the run's House answers method with what the tab merged (its ghosts table) again
AtheStorySabotage_pull(w):
    let sab = this.AtheStorySabotage_declared(w)
    let R = this.AtheStorySabotage_house(w)
    if (!sab || !R?.c.sabotaged) return
    let method = String(sab.sc.method)
    R[method] = R.ghosts[method]
    delete R.c.sabotaged
    w.oai({ Sabotaged: sab.sc.Sabotage }, { method, pulled: 1 })

// what fell: the oaths the inner declared at the sabotage's step, split by whether its shelf has them sworn
AtheStorySabotage_fell(sw, sab):
    let at = Number(sab.sc.at)
    let step = sw.c.The?.o({ step: 1 }).find(s => Number(s.sc.step) === at || (at === 1 && s.sc.step === 1 && !s.sc.desc))
    let declared = step?.o({ Assertion: 1 }) ?? []
    let shelf = sw.c.ave?.o({ Assertioning: 1, Story: sw.sc.Book })[0]
    let fell = []
    let held = []
    for (const a of declared) {
        if (shelf?.o({ sworn: a.sc.sentence }).length) {
            held.push(String(a.sc.Assertion))
        }
        else {
            fell.push(String(a.sc.Assertion))
        }
    }
    return { fell, held }

AtheStorySabotage_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let sw = this.AtheStoryInStory_inner(w)
    let steps = sw?.c.This?.o({ Step: 1 }) ?? []
    let green = steps.filter(s => s.sc.ok && !s.sc.caveat).length
    this.AtheStoryInStory_fold(w, sw, null, steps)
    this.AtheStoryInStory_where(w, sw, green)
    let sab = this.AtheStorySabotage_declared(w)
    if (!sab) return
    let bites = String(sab.sc.bites || '').split(' ').filter(Boolean)
    if (n === 2 && this.AtheStoryInStory_stands(sw, 'ready') && sab.sc.method === 'TheA_boundary' && bites.length === 2) {
        this.story_swear(w, 'the inner Book declares a sabotage — Theory’s TheA_boundary stood in for — biting two of its oaths')
    }
    let at = Number(sab.sc.at)
    if (n === 3 && this.AtheStoryInStory_stands(sw, 'step', at)) {
        let s_at = steps.find(s => s.sc.Step == at)
        if (s_at && !s_at.sc.ok && green === at - 1) {
            this.story_swear(w, 'under the sabotage the inner stopped at its first red — the declared step — the to-red leash held it')
        }
        let { fell, held } = this.AtheStorySabotage_fell(sw, sab)
        if (!w.o({ Fell: 1 }).length) w.i({ Fell: fell.join(' ') || 'none', held: held.join(' ') || 'none' })
        if (fell.length && fell.slice().sort().join(' ') === bites.slice().sort().join(' ') && held.length) {
            this.story_swear(w, 'each oath the sabotage aims at fell — and the one it doesn’t still swore')
        }
    }
    let fin = sw?.o({ StoryFinished: sw.sc.Book })[0]
    let R = this.AtheStorySabotage_house(w)
    if (n === 4 && fin && steps.length && steps.every(s => s.sc.ok && !s.sc.caveat) && R && !R.c.sabotaged && R[String(sab.sc.method)] === R.ghosts[String(sab.sc.method)]) {
        this.story_swear(w, 'the variant pulled — the inner Story ran its Book green again')
    }

// S15 as a variant (Atheory_design §1.13): the boundary delivers every pulse but readies nobody, so no receiver moves the round
//  after.  Declared by Book AthePondRounds's toc (%Sabotage), pushed onto one run's House by Book AtheStorySabotage — never flat
AtheSabotage_boundary_readies_nobody(names, ready):
    return this.ghosts.TheA_boundary.call(this, names, new Set())
//#endregion
//#region the test routine — Book AtheStoryCode
// Story on TheACode (spec/Aprac_todo.md §0 item 1).  Story.svelte was ported to Ghost/O/StoryFu.g by scripts/ghost_svelte_to_g.mjs
//  and proved member by member; a runner that has ghost_loaded it runs Story from the .g — every method of it laid over the
//   .svelte's by ghostsHaunt, which says where each came from (House.ghost_origin).  This Book stands an A that holds Story's
//    code, as Theory stands the toy's, and swears both: the A holds the loaded .g, and the House runs it.  It loads nothing itself
//     — green only on a runner that loaded Ghost/O/StoryFu.g first
AtheStoryCode(A,w):
    w oai %req:wrangle,eternal
        await &AtheStoryCode_drive,w,req
        req%ok = 1

async AtheStoryCode_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 2
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AtheStoryCode_stand(w)
    }
    this.AtheStoryCode_witness(w)

AtheStoryCode_stand(w):
    w.i({ desc: 'stand an A holding Story’s code — Ghost/O/StoryFu.g — and ask the House where Story’s methods came from' })
    let old = this.o({ A: 'Story_code' })[0]
    if (old) this.drop(old)
    this.TheA_stand(this, 'Story_code', ['Ghost/O/StoryFu.g'], null, 'Story')
    // where a handful of Story's methods came from — the run's own drive, its save, its snap, its plan, its toc codec
    let top = this.top_House()
    for (const name of ['story_drive', 'story_save', 'snap_H', 'Story_plan', 'decode_toc_snap', 'story_matching']) {
        w.i({ Came: name, from: top.ghost_origin?.[name] || 'nowhere — a hand-written ghost' })
    }

AtheStoryCode_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    if (n !== 2) return
    let A = this.o({ A: 'Story_code' })[0]
    let layer = A?.o({ TheACode: 1 })[0]?.o({ TheALayer: 'Ghost/O/StoryFu.g' })[0]
    let came = w.o({ Came: 1 })
    if (layer?.sc.dige && A.o({ TheACode: 1 })[0]?.sc.dige) {
        this.story_swear(w, 'an A holds Story’s code — its layer is Ghost/O/StoryFu.g with the digest of the version loaded')
    }
    if (came.length === 6 && came.every(c => c.sc.from === 'Ghostmeta_Ghost_O_StoryFu') && typeof this.story_matching === 'function') {
        this.story_swear(w, 'this House runs Story from its .g — every method asked about came from Ghost/O/StoryFu.g')
    }
//#endregion

//#region the test routine — Book AthePondGuards
// the guards (Theory.g GUARDS + SPILL; Atheory_design §3 "The guards, made right", IOexpr_todo §5).  A move is one sync batch, so
//  each way a wake handler can break it is a counting row, not a crash.  Step 2 stands four bare guards, each with a poke waiting.
//   Step 3 runs G_Async with an async wake: it is never called (its first line would write %Said).  Step 4 runs G_Throw with a
//    wake that throws, then pokes it again and runs a plain wake — the run after a throw still runs.  Step 5 runs G_Nest with a
//     wake that asks for a run inside the move: refused.  Step 6 runs G_Hole, which sends on a synapse nobody hears: it spills
AthePondGuards(A,w):
    w oai %req:wrangle,eternal
        await &AthePondGuards_drive,w,req
        req%ok = 1

async AthePondGuards_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondGuards_stand(w)
        if (n === 3) this.AthePondGuards_async(w)
        if (n === 4) this.AthePondGuards_throw(w)
        if (n === 5) this.AthePondGuards_nest(w)
        if (n === 6) this.AthePondGuards_hole(w)
    }
    this.AthePondGuards_witness(w)

AthePondGuards_names():
    return ['G_Async', 'G_Throw', 'G_Nest', 'G_Hole']

AthePondGuards_of(name):
    return this.TheA_all(this).find(A => A.sc.A === name)?.o({ w: 'Athe_Guard' })[0]

AthePondGuards_poke(name):
    this.AthePondGuards_of(name)?.o({ TheASynapse: 'poke' })[0]?.i({ TheAPulse: 1 })

AthePondGuards_stand(w):
    i %desc:'stand four bare guards — each with a poke waiting'
    if (typeof this.TheA_fault !== 'function') {
        w.i({ log: 'Theory.g has no guards — ghost_load the new Theory.g beside AtheTesting.g' })
        return
    }
    for (const name of this.AthePondGuards_names()) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
        let A = this.TheA_stand(this, name, [], null, 'Athe_Guard')
        A.i({ w: 'Athe_Guard' }).i({ TheASynapse: 'poke' })
        this.AthePondGuards_poke(name)
    }

AthePondGuards_async(w):
    i %desc:'run G_Async with an async wake — refused, never called'
    let guard_async = async (v) => { v.i({ Said: 'async' }) }
    this.TheA_run(w, guard_async, ['G_Async'])

AthePondGuards_throw(w):
    i %desc:'run G_Throw with a wake that throws — then poke it and run a plain wake'
    let guard_throw = (v) => { throw new Error('the guard throws on purpose') }
    this.TheA_run(w, guard_throw, ['G_Throw'])
    this.AthePondGuards_poke('G_Throw')
    let guard_plain = (v) => { v.i({ Said: 'after' }) }
    this.TheA_run(w, guard_plain, ['G_Throw'])
    w.oai({ Saw: 'throw' }, { clear: this.c.run_t0 == null ? 'yes' : 'no' })

AthePondGuards_nest(w):
    i %desc:'run G_Nest with a wake that asks for a run inside the move — refused'
    let guard_nest = (v) => {
        let inner = this.TheA_run(w, (u) => {}, ['G_Hole'])
        v.i({ Said: inner ? 'ran' : 'refused' })
    }
    this.TheA_run(w, guard_nest, ['G_Nest'])

AthePondGuards_hole(w):
    i %desc:'run G_Hole — it sends on a synapse nobody hears'
    let guard_hole = (v) => { this.TheA_send(v, 'nowhere', { says: 'hello' }) }
    this.TheA_run(w, guard_hole, ['G_Hole'])

AthePondGuards_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    let g = (name) => this.AthePondGuards_of(name)
    if (n === 3) {
        let a = g('G_Async')
        let f = a?.o({ TheAFault: 'async_wake' })[0]
        if (f?.sc.wake === 'guard_async' && f.sc.n === 1 && !a.o({ Said: 1 }).length && run?.sc.quiet) {
            this.story_swear(w, 'an async wake handler is refused — never called — and a fault row on the compartment says so')
        }
    }
    if (n === 4) {
        let t = g('G_Throw')
        let f = t?.o({ TheAFault: 'threw' })[0]
        if (f?.sc.err === 'the guard throws on purpose' && t.o({ Said: 'after' }).length && run?.sc.quiet && w.o({ Saw: 'throw' })[0]?.sc.clear === 'yes') {
            this.story_swear(w, 'a wake handler that throws is a fault row not a crash — and the next run still runs')
        }
    }
    if (n === 5) {
        let s = g('G_Nest')
        if (s?.o({ Said: 'refused' }).length && w.o({ TheAFault: 'nested_run' })[0]?.sc.n === 1 && run?.sc.quiet && run.sc.rounds === 1) {
            this.story_swear(w, 'a run asked for inside a move is refused — the outer run goes on and finishes')
        }
    }
    if (n === 6) {
        let h = g('G_Hole')
        if (h?.o({ TheASpilled: 'nowhere' })[0]?.sc.n === 1 && run?.sc.quiet && !run.sc.landed) {
            this.story_swear(w, 'a pulse nobody hears spills — counted on its sender, not dropped silently')
        }
    }
//#endregion
//#region the test routine — Book AthePondNear
// a name is found by NEARNESS (spec/Atheory_design.md §1.15 "Addressing"; Housing _A_near): two As share a name — A:Athe_Near
//  on a sub-House (H:Athe_Far) and A:Athe_Near standing in A:Athe_Hold (which believes it) on another (H:Athe_Hold).  Asked by
//   name from inside the Hold, the one standing there answers; asked from above, the shallower; sent to by its handle, that w and
//    no other.  Before _A_near a name climbed to the first House whose subtree had the A at its top — the Hold's ask reached
//     H:Athe_Far (the 2026-10-30 Storica bug, in miniature).  Step 2 stands both; step 3 sends three pokes and holds till all land
AthePondNear(A,w):
    w oai %req:wrangle,eternal
        await &AthePondNear_drive,w,req
        req%ok = 1

async AthePondNear_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.AthePondNear_stand(w)
        if (n === 3) this.AthePondNear_poke(w)
    }
    // the witness runs in the gate's own check: the pokes land on other Houses, and the pass that sees them all is the gate's,
    //  which then ends the step (probe 1: the drive's witness had looked one pass earlier, and nothing was sworn)
    if (n === 3) this.AtheStoryInStory_hold(w, () => {
        if (this.AthePondNear_landed() < 3) return false
        this.AthePondNear_witness(w)
        return true
    })
    this.AthePondNear_witness(w)

// the two As called Athe_Near: on H:Athe_Far at its top, and standing in A:Athe_Hold on H:Athe_Hold
AthePondNear_stand(w):
    w.i({ desc: 'stand two As of one name — one at the top of a House — one standing in an A on another' })
    let far = this.subHouse('Athe_Far')
    far.oai({ A: 'Athe_Near' }).oai({ w: 'Athe_Near' }).oai({ NearIs: 'far' })
    far.main()
    let hold = this.subHouse('Athe_Hold')
    let HA = hold.oai({ A: 'Athe_Hold' })
    if (!HA.o({ TheABelieves: 1 }).length) HA.i({ TheABelieves: 1 })
    HA.oai({ w: 'Athe_Hold' })
    HA.oai({ A: 'Athe_Near' }).oai({ w: 'Athe_Near' }).oai({ NearIs: 'near' })
    hold.main()

AthePondNear_w(which):
    let far = this.o({ H: 'Athe_Far' })[0]?.o({ A: 'Athe_Near' })[0]?.o({ w: 'Athe_Near' })[0]
    let HA = this.o({ H: 'Athe_Hold' })[0]?.o({ A: 'Athe_Hold' })[0]
    let near = HA?.o({ A: 'Athe_Near' })[0]?.o({ w: 'Athe_Near' })[0]
    return which === 'far' ? far : near

AthePondNear_poke(w):
    w.i({ desc: 'poke by name from inside the Hold — by name from above — and by handle' })
    let hold = this.o({ H: 'Athe_Hold' })[0]
    hold?.i_elvisto('Athe_Near/Athe_Near', 'AthePondNear_poke', { by: 'name from the Hold' })
    this.i_elvisto('Athe_Near/Athe_Near', 'AthePondNear_poke', { by: 'name from above' })
    let near = this.AthePondNear_w('near')
    if (near) this.i_elvisto(near, 'AthePondNear_poke', { by: 'handle' })

// a poke landing: the w it reached says who sent it
//  and wakes the Book's House (both sub-Houses stand right under it): its held step checks again only on its own pass — a ttlilt
//   bounds a hold, it doesn't wake one (probe 2: the pokes landed and the gate sat till the bound).  feebly_ponder, not main(): a
//    run's House is no_ambient, so main() does nothing there (probe 3)
e_AthePondNear_poke(A, w, e):
    w.oai({ Poked: e.sc.by })
    this.up?.feebly_ponder?.()

AthePondNear_pokes(which):
    return (this.AthePondNear_w(which)?.o({ Poked: 1 }) ?? []).map(p => p.sc.Poked).sort().join(' + ')

AthePondNear_landed():
    return this.AthePondNear_pokes('far').split(' + ').filter(Boolean).length + this.AthePondNear_pokes('near').split(' + ').filter(Boolean).length

AthePondNear_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    if (n !== 3 || this.AthePondNear_landed() < 3) return
    let near = this.AthePondNear_pokes('near')
    let far = this.AthePondNear_pokes('far')
    if (near.includes('name from the Hold') && !far.includes('name from the Hold')) {
        this.story_swear(w, 'asked by name from inside the Hold — the A standing there answers — not the one at the top of another House')
    }
    if (far.includes('name from above') && !near.includes('name from above')) {
        this.story_swear(w, 'asked by name from above — the shallower answers — nearness counts both ways')
    }
    if (near.includes('handle') && !far.includes('handle')) {
        this.story_swear(w, 'sent to by its handle — that w and no other — whatever it is named')
    }
    let HA = this.o({ H: 'Athe_Hold' })[0]?.o({ A: 'Athe_Hold' })[0]
    let NA = HA?.o({ A: 'Athe_Near' })[0]
    if (NA && this.TheA_up(NA) === HA && NA.c.up === HA) {
        this.story_swear(w, 'an A in an A knows its holder — its c.up is the A it stands in')
    }
    if (!w.o({ NearSaid: 1 }).length) w.i({ NearSaid: 1, near, far })
//#endregion
//#region the test routine — Book AthePondTwoClocks
// from: by nearness (Theory.g TheA_boundary; Atheory_design §1.15 R3).  Two ponds, A:Pond_P and A:Pond_Q, each holding a Clock_A
//  and a Tank that hears from:Clock_A — the same names twice.  Step 2 pokes P's clock and runs from it; step 3 pokes Q's twice
//   and runs from it.  Each tank hears only the clock in its own pond: by name the two were one to the scheduler
AthePondTwoClocks(A,w):
    w oai %req:wrangle,eternal
        await &AthePondTwoClocks_drive,w,req
        req%ok = 1

async AthePondTwoClocks_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) {
            w.i({ desc: 'stand two ponds — each a Clock_A and a Tank hearing from:Clock_A — poke P’s clock once and run from it' })
            this.AthePondTwoClocks_stand()
            this.AthePondTwoClocks_poke(w, 'Pond_P', 1)
        }
        if (n === 3) {
            w.i({ desc: 'poke Q’s clock twice and run from it' })
            this.AthePondTwoClocks_poke(w, 'Pond_Q', 2)
        }
    }
    this.AthePondTwoClocks_witness(w)

AthePondTwoClocks_stand():
    for (const name of ['Pond_P', 'Pond_Q']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
        // the pond carries the toy's code (A**); what stands in it runs that
        let pond = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
        let c = this.TheA_stand(pond, 'Clock_A', [], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
        c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
        c.i({ TheAAxon: 'clock' })
        let t = this.TheA_stand(pond, 'Tank', [], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum: 'count' })
    }

// the pond's own Clock_A, poked k times, then a run readied by that A — a ref, not a name, since the name is twice
AthePondTwoClocks_poke(w, pond, k):
    let clock = this.o({ A: pond })[0]?.o({ A: 'Clock_A' })[0]
    let poke = clock?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]
    if (!poke) return
    for (let i = 0; i < k; i++) poke.i({ TheAPulse: 1 })
    this.TheA_run(w, null, [clock])

AthePondTwoClocks_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let run = w.o({ TheARun: 1 })[0]
    if (!run) return
    let in_pond = (pond, A, ww) => this.o({ A: pond })[0]?.o({ A })[0]?.o({ w: ww })[0]
    let turns = (pond) => in_pond(pond, 'Tank', 'Athe_Tank')?.o({ Turns: 1 })[0]?.sc.count || 0
    let ticks = (pond) => in_pond(pond, 'Clock_A', 'Athe_Clock')?.o({ Ticks: 1 })[0]?.sc.count || 0
    let went = run.o({ TheARound: 1 }).map(round => round.o({ TheAWent: 1 }).map(x => x.sc.TheAWent).join(' '))
    if (n === 2 && run.sc.quiet && ticks('Pond_P') === 1 && !ticks('Pond_Q') && turns('Pond_P') === 1 && !turns('Pond_Q') && went.join('|') === 'Clock_A|Tank') {
        this.story_swear(w, 'a synapse hears the Clock_A nearest it — P’s clock ticks and turns P’s tank — the tank in Q is not visited')
    }
    if (n === 3 && run.sc.quiet && ticks('Pond_Q') === 2 && ticks('Pond_P') === 1 && turns('Pond_Q') === 2 && turns('Pond_P') === 1) {
        this.story_swear(w, 'each pond’s tank hears only its own clock — two ticks in Q turn Q’s tank twice and P’s not at all')
    }
//#endregion
//#region the test routine — Book AthePondAttend
// the run loop in beliefs (Theory.g TheA_attend_runs; AtheoryNexus_todo §3.5 step 2).  A:Athe_Desk believes its As, as the Desk
//  does; in it A:Pond_Run carries %TheAAttend:run and holds a Clock_A and a Tank.  A:Pond_Still, beside the Desk, holds the same
//   without the mark.  The Book only pokes (TheA_poke) — it never calls TheA_run: the House's own think runs what is marked.
//    Step 2 pokes both clocks once; step 3 pokes Pond_Run's clock twice before the House thinks
AthePondAttend(A,w):
    w oai %req:wrangle,eternal
        await &AthePondAttend_drive,w,req
        req%ok = 1

async AthePondAttend_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) {
            w.i({ desc: 'a Desk believing a pond marked to attend the run loop — and a pond beside it unmarked — poke both clocks once' })
            this.AthePondAttend_stand()
            this.TheA_poke(this.AthePondAttend_poke_of('Pond_Run'))
            this.TheA_poke(this.AthePondAttend_poke_of('Pond_Still'))
        }
        if (n === 3) {
            w.i({ desc: 'poke the marked pond’s clock twice before the House thinks' })
            let poke = this.AthePondAttend_poke_of('Pond_Run')
            this.TheA_poke(poke)
            this.TheA_poke(poke)
        }
        let want = n === 2 ? 1 : n === 3 ? 3 : 0
        if (want) this.AtheStoryInStory_hold(w, () => {
            if (this.AthePondAttend_count('Pond_Run', 'Tank', 'Athe_Tank', 'Turns') < want) return false
            this.AthePondAttend_witness(w, n)
            return true
        })
    }

AthePondAttend_stand():
    for (const name of ['Athe_Desk', 'Pond_Still']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let desk = this.TheA_stand(this, 'Athe_Desk', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
    desk.i({ TheABelieves: 1 })
    let marked = this.TheA_stand(desk, 'Pond_Run', [], null, 'Athe_Pond')
    marked.i({ TheAAttend: 'run' })
    let still = this.TheA_stand(this, 'Pond_Still', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
    for (const pond of [marked, still]) {
        let c = this.TheA_stand(pond, 'Clock_A', [], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
        c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
        c.i({ TheAAxon: 'clock' })
        let t = this.TheA_stand(pond, 'Tank', [], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum: 'count' })
    }

AthePondAttend_pond(name):
    return name === 'Pond_Run' ? this.o({ A: 'Athe_Desk' })[0]?.o({ A: 'Pond_Run' })[0] : this.o({ A: name })[0]

AthePondAttend_poke_of(pond):
    return this.AthePondAttend_pond(pond)?.o({ A: 'Clock_A' })[0]?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0]

AthePondAttend_count(pond, A, ww, key):
    return this.AthePondAttend_pond(pond)?.o({ A })[0]?.o({ w: ww })[0]?.o({ [key]: 1 })[0]?.sc.count || 0

AthePondAttend_witness(w, n):
    let P = this.AthePondAttend_pond('Pond_Run')
    let run = P?.o({ TheARun: 1 })[0]
    let went = run ? run.o({ TheARound: 1 }).map(round => round.o({ TheAWent: 1 }).map(x => x.sc.TheAWent).join(' ')) : []
    let ticks = (pond) => this.AthePondAttend_count(pond, 'Clock_A', 'Athe_Clock', 'Ticks')
    let turns = (pond) => this.AthePondAttend_count(pond, 'Tank', 'Athe_Tank', 'Turns')
    let waiting = this.AthePondAttend_poke_of('Pond_Still')?.o({ TheAPulse: 1 }).length || 0
    if (n === 2 && run?.sc.quiet && went.join('|') === 'Clock_A|Tank' && ticks('Pond_Run') === 1 && turns('Pond_Run') === 1) {
        this.story_swear(w, 'a pulse poked into a pond marked to attend the run loop moves it on the House’s own think — nobody called a run')
    }
    if (n === 2 && !ticks('Pond_Still') && !turns('Pond_Still') && waiting === 1 && !this.AthePondAttend_pond('Pond_Still')?.o({ TheARun: 1 }).length) {
        this.story_swear(w, 'a pond without the mark is not run — its pulse waits on the synapse')
    }
    if (n === 3 && run?.sc.quiet && went.join('|') === 'Clock_A|Tank' && ticks('Pond_Run') === 3 && turns('Pond_Run') === 3 && waiting === 1) {
        this.story_swear(w, 'two pokes before the House thinks are one run — the clock moves once and ticks twice — the tank turns twice')
    }
//#endregion
//#region the test routine — Book AthePondIdentity
// an A is its object (Selection.svelte.ts Se_veto_A_H; AtheoryNexus_todo §3.10).  The House's beliefs walk (its Se) keeps a D per
//  A it walks, continued walk after walk.  Two As stand: Twin_Keep and Twin_Swap.  Step 3 drops Twin_Swap and stands one exactly
//   like it: to the walk it is a new A — its D starts with no history — while Twin_Keep's D goes on.  Step 4 does the same with the
//    veto off (Se.c.resolve_veto = false): the lookalike takes the old D, as resemblance always did — so the Book can tell
AthePondIdentity(A,w):
    w oai %req:wrangle,eternal
        await &AthePondIdentity_drive,w,req
        req%ok = 1

async AthePondIdentity_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 4
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) {
            w.i({ desc: 'stand two As — Twin_Keep and Twin_Swap — and let the House walk them' })
            for (const name of ['Twin_Keep', 'Twin_Swap']) {
                let old = this.o({ A: name })[0]
                if (old) this.drop(old)
                this.i({ A: name }).i({ w: 'Athe_Twin' }).i({ Twin: 'same' })
            }
        }
        if (n === 3) {
            w.i({ desc: 'drop Twin_Swap and stand one exactly like it' })
            this.AthePondIdentity_swap(w)
        }
        if (n === 4) {
            w.i({ desc: 'with the walk’s veto off — swap Twin_Swap again for one exactly like it' })
            this.Se.c.resolve_veto = false
            this.AthePondIdentity_swap(w)
        }
        this.feebly_ponder()
        // held from step 2, when the twins stand — at step 1 there is nothing to wait for, and the hold ran out its whole 90s
        //  ttlilt every run (Step%timeout's first catch, 2026-11-02)
        if (n >= 2) this.AtheStoryInStory_hold(w, () => {
            let keep = this.o({ A: 'Twin_Keep' })[0]
            let swap = this.o({ A: 'Twin_Swap' })[0]
            if (!this.AthePondIdentity_D(keep) || !this.AthePondIdentity_D(swap)) return false
            if (n >= 3 && !this.AthePondIdentity_D(swap)?.c.T) return false
            this.AthePondIdentity_witness(w, n)
            return true
        })
    }

// the old Twin_Swap kept on .c so the witness can ask which object a D last traced
AthePondIdentity_swap(w):
    let old = this.o({ A: 'Twin_Swap' })[0]
    w.c.was_swap = old
    if (old) this.drop(old)
    this.i({ A: 'Twin_Swap' }).i({ w: 'Athe_Twin' }).i({ Twin: 'same' })

// the House's beliefs-walk D tracing this very object, or nothing
AthePondIdentity_D(n):
    if (!n) return null
    let find = (D, depth) => {
        if (depth > 6) return null
        for (const d of D.o()) {
            if (d.c.T?.sc.n === n) return d
            let r = find(d, depth + 1)
            if (r) return r
        }
        return null
    }
    let top = this.Se.sc.topD
    return top ? find(top, 0) : null

// what a D continued from: the object the D before it traced (bD, set when resolve() paired them), or nothing for a new D
AthePondIdentity_came(D):
    return D?.c.T?.sc.bD?.c.T?.sc.n || null

AthePondIdentity_witness(w, n):
    let keep = this.o({ A: 'Twin_Keep' })[0]
    let swap = this.o({ A: 'Twin_Swap' })[0]
    let kD = this.AthePondIdentity_D(keep)
    let sD = this.AthePondIdentity_D(swap)
    if (n === 3 && this.AthePondIdentity_came(kD) === keep && !this.AthePondIdentity_came(sD)) {
        this.story_swear(w, 'an A dropped and stood again looking the same is a new A to the walk — its D starts with no history — the one left standing goes on')
    }
    if (n === 4 && w.c.was_swap && this.AthePondIdentity_came(sD) === w.c.was_swap) {
        this.story_swear(w, 'with the veto off the lookalike takes the old one’s D — resemblance is what the veto stops')
    }
//#endregion
//#region the test routine — Book AthePondAip
// every standing thing has an id of its own (Housing.Aip_claim, Theory.g TheA_tree; AtheoryNexus_todo §3.10).  Two ponds each
//  hold a Clock_A and a Tank — the same names twice.  Step 2: every A and compartment has an Aip, all different, each its holder's
//   id and then a slot, and an Aip finds exactly its own A where the name finds only the nearest.  Step 3 drops Q's clock and
//    stands one exactly like it: the new clock gets a new id, the old id finds nothing, and nothing else's id moved.  The ids
//     are .c only, so the snap never shows them — the oaths compare them
AthePondAip(A,w):
    w oai %req:wrangle,eternal
        await &AthePondAip_drive,w,req
        req%ok = 1

async AthePondAip_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) {
            w.i({ desc: 'stand two ponds — each a Clock_A and a Tank — and give every standing thing its id' })
            this.AthePondAip_stand()
        }
        if (n === 3) {
            w.i({ desc: 'drop Q’s Clock_A and stand one exactly like it' })
            this.AthePondAip_swap(w)
        }
        this.AthePondAip_witness(w, n)
    }

AthePondAip_clock(pond):
    let c = this.TheA_stand(pond, 'Clock_A', [], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
    c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
    c.i({ TheAAxon: 'clock' })

AthePondAip_stand():
    for (const name of ['Aip_P', 'Aip_Q']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
        let pond = this.TheA_stand(this, name, ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
        this.AthePondAip_clock(pond)
        let t = this.TheA_stand(pond, 'Tank', [], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum: 'count' })
    }
    this.TheA_tree()

// the old clock's id and every id there was, kept on .c, so step 3 can say a slot was never given out twice
AthePondAip_swap(w):
    let Q = this.o({ A: 'Aip_Q' })[0]
    let old = Q?.o({ A: 'Clock_A' })[0]
    if (!old) return
    w.c.was = { clock: old.c.Aip, all: this.AthePondAip_ids().map(x => x.n.c.Aip) }
    Q.drop(old)
    this.AthePondAip_clock(Q)
    this.TheA_tree()

// every A and compartment the two ponds stand, with its holder
AthePondAip_ids():
    let out = []
    for (const name of ['Aip_P', 'Aip_Q']) {
        let pond = this.o({ A: name })[0]
        if (!pond) continue
        out.push({ n: pond, up: this })
        for (const A of pond.o({ A: 1 })) {
            out.push({ n: A, up: pond })
            for (const ww of A.o({ w: 1 })) out.push({ n: ww, up: A })
        }
    }
    return out

AthePondAip_witness(w, n):
    let ids = this.AthePondAip_ids()
    let aips = ids.map(x => x.n.c.Aip)
    let all_have = ids.length === 10 && aips.every(a => this.TheA_is_aip(a))
    let distinct = new Set(aips).size === aips.length
    let nested = ids.every(x => x.n.c.Aip?.startsWith((x.up.c.Aip || '') + '.') && !x.n.c.Aip.slice(x.up.c.Aip.length + 1).includes('.'))
    let P = this.o({ A: 'Aip_P' })[0]
    let Q = this.o({ A: 'Aip_Q' })[0]
    let cP = P?.o({ A: 'Clock_A' })[0]
    let cQ = Q?.o({ A: 'Clock_A' })[0]
    if (n === 2 && all_have && distinct && nested) {
        this.story_swear(w, 'every A and compartment standing has an id — all different — each its holder’s id and then one slot')
    }
    if (n === 2 && cP && cQ && this.TheA_by(cQ.c.Aip) === cQ && this.TheA_by(cP.c.Aip) === cP
        && this.TheA_at(cQ.c.Aip + '/Athe_Clock') === cQ.o({ w: 'Athe_Clock' })[0]) {
        this.story_swear(w, 'an id finds exactly its own A — Q’s Clock_A by its id — where the name Clock_A finds only one of the two')
    }
    let was = w.c.was
    if (n === 3 && was && cQ && distinct && cQ.c.Aip !== was.clock && !this.TheA_by(was.clock)
        && !was.all.includes(cQ.c.Aip) && aips.filter(a => !was.all.includes(a)).length === 2) {
        this.story_swear(w, 'a clock dropped and stood again alike gets a new id never given out before — the old id finds nothing — no other id moved')
    }
//#endregion
//#region the test routine — Book AthePondAttendMark
// one attention mark (Housing attends(); AtheoryNexus_todo §3.2).  A holder says which loop its As attend: %TheAAttend:think
//  (what %TheABelieves always meant) — thought, pumped, findable, watched — or %TheAAttend:run — findable and watched only, moved
//   by pulse.  A:Mark_Desk carries think and holds A:Mark_Note (a w with a %watched channel) and A:Mark_Run, which carries run and
//    holds a Clock_A and a Tank (the clock's w with a %watched channel too).  A:Mark_Still beside the Desk holds the same, unmarked.
//     Step 2 stands it all and pokes Mark_Run's clock; the oaths read the House's own walk, its finder and its watch list
AthePondAttendMark(A,w):
    w oai %req:wrangle,eternal
        await &AthePondAttendMark_drive,w,req
        req%ok = 1

async AthePondAttendMark_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 2
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) {
            w.i({ desc: 'a Desk attending think holds a Note and a pond attending run — an unmarked pond beside — poke the run pond’s clock' })
            this.AthePondAttendMark_stand()
            this.enroll_watched()
            this.TheA_poke(this.AthePondAttendMark_clock('run')?.o({ w: 'Athe_Clock' })[0]?.o({ TheASynapse: 'poke' })[0])
            this.AtheStoryInStory_hold(w, () => {
                let turns = this.AthePondAttendMark_clock('run', 'Tank')?.o({ w: 'Athe_Tank' })[0]?.o({ Turns: 1 })[0]?.sc.count || 0
                if (turns < 1 || !this.AthePondIdentity_D(this.AthePondAttendMark_note())) return false
                this.AthePondAttendMark_witness(w)
                return true
            })
        }
    }

AthePondAttendMark_stand():
    for (const name of ['Mark_Desk', 'Mark_Still']) {
        let old = this.o({ A: name })[0]
        if (old) this.drop(old)
    }
    let desk = this.TheA_stand(this, 'Mark_Desk', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
    desk.i({ TheAAttend: 'think' })
    this.TheA_stand(desk, 'Mark_Note', [], null, 'Athe_Pond').i({ w: 'Mark_Note' }).i({ watched: 'mark_note' })
    let marked = this.TheA_stand(desk, 'Mark_Run', [], null, 'Athe_Pond')
    marked.i({ TheAAttend: 'run' })
    let still = this.TheA_stand(this, 'Mark_Still', ['Ghost/A/AtheFishTesting.g'], null, 'Athe_Pond')
    for (const pond of [marked, still]) {
        let c = this.TheA_stand(pond, 'Clock_A', [], null, 'Athe_Clock').i({ w: 'Athe_Clock' })
        c.i({ TheASynapse: 'poke', wake: 'tick', sum: 'count' })
        c.i({ TheAAxon: 'clock' })
        c.i({ watched: 'mark_clock' })
        let t = this.TheA_stand(pond, 'Tank', [], null, 'Athe_Tank').i({ w: 'Athe_Tank' })
        t.i({ TheASynapse: 'clock', from: 'Clock_A', wake: 'turn', sum: 'count' })
    }

AthePondAttendMark_note():
    return this.o({ A: 'Mark_Desk' })[0]?.o({ A: 'Mark_Note' })[0]

// an A in the run pond ('run') or the unmarked one ('still')
AthePondAttendMark_clock(which, name):
    let pond = which === 'run' ? this.o({ A: 'Mark_Desk' })[0]?.o({ A: 'Mark_Run' })[0] : this.o({ A: 'Mark_Still' })[0]
    return pond?.o({ A: name || 'Clock_A' })[0]

AthePondAttendMark_watched(A, ww):
    let C = A?.o({ w: ww })[0]?.o({ watched: 1 })[0]
    return !!C && this.watched.some(x => x.C === C)

AthePondAttendMark_witness(w):
    let note = this.AthePondAttendMark_note()
    let rc = this.AthePondAttendMark_clock('run')
    let sc = this.AthePondAttendMark_clock('still')
    let found = this._A_near(this, 'Clock_A', { house: this })?.A
    if (this.AthePondIdentity_D(note) && this.AthePondAttendMark_watched(note, 'Mark_Note')) {
        this.story_swear(w, 'an A held by a holder attending think is thought and watched — the beliefs walk reaches it and its channel is enrolled')
    }
    if (found === rc && this.AthePondAttendMark_watched(rc, 'Athe_Clock') && !this.AthePondAttendMark_watched(sc, 'Athe_Clock')) {
        this.story_swear(w, 'an A in a pond attending run is findable and watched — a name from the House reaches it — the unmarked pond’s is neither')
    }
    if (rc && !this.AthePondIdentity_D(rc) && (rc.o({ w: 'Athe_Clock' })[0]?.o({ Ticks: 1 })[0]?.sc.count || 0) === 1) {
        this.story_swear(w, 'an A in a pond attending run is not thought — the beliefs walk never reaches it — it moved once by its pulse')
    }
//#endregion
//#region the test routine — Book AtheStoryPick
// a click as an arrival (Ground.g Desk_pick; AtheoryNexus_todo §0 item 3, §3.13 "Pockets").  Storica's click on a step pokes the
//  Desk's step-strip pocket — A:Desk/A:Hand (%TheAAttend:run)/A:Strip — and the House's own think moves it; the move tells the
//   inner Story story_sel by ref.  Step 2 stands a Desk whose Story runs AthePondRounds, held at ready.  Step 3 clicks step 1 and
//    then step 2 before the House thinks: one move, the latest wins, and the inner Story opens step 2
AtheStoryPick(A,w):
    w oai %req:wrangle,eternal
        await &AtheStoryPick_drive,w,req
        req%ok = 1

async AtheStoryPick_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 3
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        let stale = w.o({ req: 'inner_run' })[0]
        if (stale) w.drop(stale)
        if (n === 2) {
            w.i({ desc: 'stand a Desk whose new Story runs AthePondRounds — held at ready' })
            this.Desk_leash(this, 'ready')
            this.Desk_story(this, 'AthePondRounds')
        }
        if (n === 3) {
            w.i({ desc: 'click step 1 then step 2 on the strip — before the House thinks' })
            let D = this.AtheStoryInStory_desk()
            this.Desk_pick(D, 1)
            this.Desk_pick(D, 2)
        }
    }
    if (n === 2) this.AtheStoryInStory_hold(w, sw => this.AtheStoryInStory_stands(sw, 'ready'))
    // the witness also rides the gate's own check: the strip moves on the Desk's think, after this drive's pass, so the pass that
    //  finds it moved is the gate's.  (A Storui showing the Desk re-asserted its pick into the Story from an $effect, giving it a
    //   second story_sel and a pass this step never asked for; that re-assert now keeps to the Story it was picked on, 2026-11-03)
    if (n === 3) this.AtheStoryInStory_hold(w, sw => {
        this.AtheStoryPick_witness(w, sw)
        return sw?.o({ run: 1 })[0]?.sc.open_at === 2
    })
    let sw = this.AtheStoryInStory_inner(w)
    this.AtheStoryInStory_fold(w, sw, null, [])
    if (n === 3) this.AtheStoryPick_witness(w, sw)

AtheStoryPick_strip():
    return this.AtheStoryInStory_desk()?.o({ A: 'Desk' })[0]?.o({ A: 'Hand' })[0]?.o({ A: 'Strip' })[0]?.o({ w: 'Desk_Strip' })[0]

AtheStoryPick_witness(w, sw):
    let tw = this.AtheStoryPick_strip()
    let woke = tw?.o({ TheASynapse: 'pick' })[0]?.o({ TheAWoke: 1 })[0]
    if (woke?.sc.count === 1 && woke?.sc.pulses === 2 && tw.o({ Picked: 2 }).length && tw.o({ Picked: 1 }).length === 1) {
        this.story_swear(w, 'two clicks before a think are one move of the strip — it ate both and kept the latest — Picked 2')
    }
    if (sw?.o({ run: 1 })[0]?.sc.open_at === 2) {
        this.story_swear(w, 'the strip’s move tells the inner Story — it opens step 2 — the click never wrote the Story itself')
    }
//#endregion
//#region the test routine — Book AthePondFog
// the shrouded landscape (SoundPooling_todo §0.a.7 build order 1): a HOLDER with a paged Mag that starts empty, two READERS with
//  cursors into it.  A beat: each reader's `ahead` island (AthePondFog_ahead, pure) says how likely each page ahead is — pace^d,
//   d pages along — and its horizon is every page over the line; its WANTS are the horizon minus what is here.  The holder sums
//    the readers' wants (max per page — AthePondFog_sum) and generates ahead of the furthest, two pages a beat (a transcode queue
//     has a pace too).  What is born and wanted is mirrored to the reader.  The reader's map is the holder's outline read as
//      %Page rows — born pages and the fog beyond them — under a Seem whose points wear a fog Regard: unborn | far | near | here.
//  Step 2 stands it all and beats.  Step 3: R1 moves on a page and says it heard page 1.  Step 4: both move.  Step 5: the holder
//   culls — its pages re-form, every row a new particle — and the readers re-read the outline.  The oaths: nothing wanted beyond a
//    horizon; a page is here before the cursor arrives; overlapping horizons cost one generation; a re-seat keeps every Regard
AthePondFog(A,w):
    w oai %req:wrangle,eternal
        await &AthePondFog_drive,w,req
        req%ok = 1

async AthePondFog_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) await this.AthePondFog_stand(w)
        if (n === 3) await this.AthePondFog_move(w, { R1: 2 }, 'R1 moves on to page 2 and says it heard page 1 — beat')
        if (n === 4) await this.AthePondFog_move(w, { R1: 3, R2: 2 }, 'R1 moves on to page 3 and R2 to page 2 — beat')
        if (n === 5) await this.AthePondFog_cull(w)
    }
    this.AthePondFog_witness(w)

AthePondFog_line():
    return 0.3

AthePondFog_holder(w):
    return w.o({ Holder: 'H' })[0]

AthePondFog_readers(w):
    return w.o({ Reader: 1 })

AthePondFog_seem(reader):
    return reader ? reader.o({ TheASeem: 'fog' })[0] : null

async AthePondFog_stand(w):
    w.i({ desc: 'a holder with an empty paged Mag and two readers at page 1 — R1 sure-footed, R2 a wanderer — beat' })
    let holder = w.oai({ Holder: 'H' })
    holder.oai({ Mag: 'Pooling' }, { born: 0 })
    for (const [name, pace] of [['R1', 0.8], ['R2', 0.6]]) {
        let reader = w.oai({ Reader: name }, { pace })
        reader.oai({ Cursor: 1 }, { page: 1 })
        let seem = this.TheA_seem(reader, 'fog', ['Page'])
        this.TheA_sphere(seem, 'fog', 'Regard')
        this.TheA_sphere(seem, 'ahead', 'Regard')
        this.TheA_sphere(seem, 'heard', 'Regard')
    }
    await this.AthePondFog_beat(w)

async AthePondFog_move(w, to, desc):
    w.i({ desc })
    for (const reader of this.AthePondFog_readers(w)) {
        let was = reader.o({ Cursor: 1 })[0].sc.page
        // what was here before the cursor arrives — the oath reads it after the beat
        if (to[reader.sc.Reader]) {
            let page = to[reader.sc.Reader]
            w.oai({ Saw: 'arrive', of: reader.sc.Reader }, { page, was_here: reader.o({ Here: String(page) }).length ? 1 : 0 })
            reader.oai({ Cursor: 1 }, { page })
            if (reader.sc.Reader === 'R1' && page === 2) {
                let seem = this.AthePondFog_seem(reader)
                let one = this.TheA_seem_point(seem, '1')
                if (one) this.TheA_regard(seem, one, 'heard', { at: was })
            }
        }
    }
    await this.AthePondFog_beat(w)

// the holder culls: every page re-formed as a new particle (a card moves from page 2 to page 3), and every reader re-reads the
//  outline into new %Page rows — the points must pair by name and keep what hangs on them
async AthePondFog_cull(w):
    w.i({ desc: 'the holder culls — its pages re-form as new particles — the readers re-read the outline — walk' })
    let holder = this.AthePondFog_holder(w)
    let mag = holder.o({ Mag: 'Pooling' })[0]
    let pages = mag.o({ Cloud: 1 }).map(pg => ({ page: pg.sc.page, cards: pg.o({ Card: 1 }).map(c => c.sc.Card) }))
    for (const pg of mag.o({ Cloud: 1 })) mag.drop(pg)
    let moved = pages.find(p => p.page === '2')?.cards.pop()
    if (moved) pages.find(p => p.page === '3')?.cards.push(moved)
    for (const p of pages) {
        let pg = mag.i({ Cloud: 1, page: p.page })
        for (const c of p.cards) pg.i({ Card: c })
    }
    let before = {}
    for (const reader of this.AthePondFog_readers(w)) {
        let seem = this.AthePondFog_seem(reader)
        before[reader.sc.Reader] = this.AthePondFog_regards_said(seem)
        for (const row of reader.o({ Page: 1 })) reader.drop(row)
        this.AthePondFog_map(w, reader, true)
        await this.TheA_seem_walk(reader, 'fog')
        w.oai({ Saw: 'cull', of: reader.sc.Reader }, { before: before[reader.sc.Reader] })
    }

// AthePondFog_ahead — PURE: the pages ahead of a cursor and how likely each is next, pace^d, until the likelihood falls under the
//  line.  [{page, d, p}].  The live island will read pace off how the cursor has moved (sequential vs jumping, skips, pages a
//   minute); the cartoon declares it
AthePondFog_ahead(cursor, pace, line):
    let out = []
    for (let d = 0; d < 50; d++) {
        let p = Math.round(Math.pow(pace, d) * 100) / 100
        if (p < line) break
        out.push({ page: cursor + d, d, p })
    }
    return out

// AthePondFog_sum — PURE: the holder hears every reader's wants as pulses on one synapse, summed by max: how far it must generate
AthePondFog_sum(wants):
    let upto = 0
    for (const page of wants) upto = Math.max(upto, page)
    return upto

// one beat: aheads → wants → the holder generates (two a beat) → mirror → each reader's map re-read and walked → fog regards
async AthePondFog_beat(w):
    let holder = this.AthePondFog_holder(w)
    let mag = holder.o({ Mag: 'Pooling' })[0]
    let line = this.AthePondFog_line()
    let all = []
    for (const reader of this.AthePondFog_readers(w)) {
        let cursor = Number(reader.o({ Cursor: 1 })[0].sc.page)
        let ahead = this.AthePondFog_ahead(cursor, Number(reader.sc.pace), line)
        reader.c.ahead = ahead
        for (const want of reader.o({ Want: 1 })) reader.drop(want)
        for (const a of ahead) {
            if (!reader.o({ Here: String(a.page) }).length) {
                reader.i({ Want: String(a.page) })
                all.push(a.page)
            }
        }
    }
    let upto = this.AthePondFog_sum(all)
    let born = Number(mag.sc.born || 0)
    let made = 0
    while (born < upto && made < 2) {
        born = born + 1
        made = made + 1
        let pg = mag.i({ Cloud: 1, page: String(born) })
        for (const k of ['a', 'b', 'c']) pg.i({ Card: 't' + born + k })
        let gen = holder.o({ Gen: String(born) })[0]
        holder.oai({ Gen: String(born) }, { n: gen ? Number(gen.sc.n) + 1 : 1 })
    }
    holder.oai({ Mag: 'Pooling' }, { born })
    for (const reader of this.AthePondFog_readers(w)) {
        for (const want of reader.o({ Want: 1 }).slice()) {
            let page = Number(want.sc.Want)
            if (page > born) continue
            let pg = mag.o({ Cloud: 1, page: String(page) })[0]
            reader.i({ Here: String(page), cards: pg.o({ Card: 1 }).length })
            reader.drop(want)
        }
        this.AthePondFog_map(w, reader, false)
        await this.TheA_seem_walk(reader, 'fog')
        this.AthePondFog_fog(reader, born)
    }

// a reader's map: the holder's outline read as %Page rows — every born page, and the fog past it as far as this reader can see
AthePondFog_map(w, reader, fresh):
    let mag = this.AthePondFog_holder(w).o({ Mag: 'Pooling' })[0]
    let born = Number(mag.sc.born || 0)
    let reach = (reader.c.ahead || []).reduce((m, a) => Math.max(m, a.page), 0)
    let last = Math.max(born, reach) + 1
    for (let page = 1; page <= last; page++) {
        if (fresh || !reader.o({ Page: String(page) }).length) reader.i({ Page: String(page) })
    }

// the fog regard and the ahead regard on every point — the same organ writing both, each beat
AthePondFog_fog(reader, born):
    let seem = this.AthePondFog_seem(reader)
    let ahead = {}
    for (const a of (reader.c.ahead || [])) ahead[a.page] = a
    for (const point of seem.o({ TheATrace: 1 })) {
        let page = Number(point.sc.of)
        let state = reader.o({ Here: String(page) }).length ? 'here' : reader.o({ Want: String(page) }).length ? 'near' : page <= born ? 'far' : 'unborn'
        this.TheA_regard(seem, point, 'fog', { state })
        let a = ahead[page]
        if (a) {
            this.TheA_regard(seem, point, 'ahead', { d: a.d, p: a.p })
        } else {
            let old = this.TheA_regard_of(seem, point, 'ahead')
            if (old) point.drop(old)
        }
    }

// every regard on a seem, said plainly — of:sphere=…, sorted
AthePondFog_regards_said(seem):
    if (!seem) return ''
    let out = []
    for (const point of seem.o({ TheATrace: 1 })) {
        for (const r of point.o({ TheARegard: 1 })) out.push(point.sc.of + ':' + Object.entries(r.sc).map(([k, v]) => k + '=' + v).join(','))
    }
    return out.sort().join(' ; ')

AthePondFog_witness(w):
    let holder = this.AthePondFog_holder(w)
    if (!holder) return
    let n = this.c.run?.c.step_n ?? 0
    let readers = this.AthePondFog_readers(w)
    let line = this.AthePondFog_line()
    let wanted_ok = readers.length === 2 && readers.every(reader => {
        let seem = this.AthePondFog_seem(reader)
        return reader.o({ Want: 1 }).every(want => {
            let point = this.TheA_seem_point(seem, want.sc.Want)
            let a = point && this.TheA_regard_of(seem, point, 'ahead')
            return a && a.sc.p >= line
        })
    })
    let fogs = (reader) => {
        let seem = this.AthePondFog_seem(reader)
        return seem ? seem.o({ TheATrace: 1 }).map(p => this.TheA_regard_of(seem, p, 'fog')?.sc.state) : []
    }
    if (n === 2 && wanted_ok && readers.every(r => r.o({ Want: 1 }).length) && readers.every(r => fogs(r).includes('unborn') && fogs(r).includes('here'))) {
        this.story_swear(w, 'nothing is wanted beyond a horizon — the whole landscape stands as points at once — what is not born yet is fog')
    }
    let arrived = w.o({ Saw: 'arrive' })
    if ((n === 3 || n === 4) && arrived.length && arrived.every(s => s.sc.was_here === 1)) {
        this.story_swear(w, 'a page inside the horizon is here before the cursor arrives')
    }
    let gens = holder.o({ Gen: 1 })
    let born = Number(holder.o({ Mag: 'Pooling' })[0]?.sc.born || 0)
    if (n === 4 && gens.length === born && gens.every(g => g.sc.n === 1) && readers.every(r => r.o({ Here: '1' }).length && r.o({ Here: '2' }).length)) {
        this.story_swear(w, 'two overlapping horizons cost one generation — every page the holder made, it made once')
    }
    let culls = w.o({ Saw: 'cull' })
    if (n === 5 && culls.length === 2 && culls.every(s => {
        let reader = w.o({ Reader: s.sc.of })[0]
        let seem = this.AthePondFog_seem(reader)
        let walk = seem?.o({ TheAWalk: 1 })[0]
        return s.sc.before && this.AthePondFog_regards_said(seem) === s.sc.before && walk && !walk.o({ TheANeu: 'Page' }).length && !walk.o({ TheAGoner: 'Page' }).length
    }) && this.TheA_regard_of(this.AthePondFog_seem(w.o({ Reader: 'R1' })[0]), this.TheA_seem_point(this.AthePondFog_seem(w.o({ Reader: 'R1' })[0]), '1'), 'heard')) {
        this.story_swear(w, 'a re-seat after a cull keeps every Regard — the pages re-formed as new particles and every point paired by name — R1 still heard page 1')
    }
//#endregion
//#region the test routine — Book AtheCodePin
// what a tab runs, and when it may change — as an Atheory compartment (AtheoryNexus_todo §0.00 step 3; LiesLies Code_*).  An arrival
//  (Code_heard: "code moved") is taped and POKES A:Code's synapse; the House's own run loop (Theory TheA_attend_runs) moves it, and the
//   move (Code_woken) decides — %Take:<gen>,dige for each held build whose newest Heard is not what runs (%Built), none while a Story
//    run pins the code (%TheAPin).  The runner's sweep then does what the Takes say; here nothing is imported — this Book stands its OWN
//     A:Code on its Run House with made-up builds, so each step acts, holds until the move has happened, and reads the Takes.
AtheCodePin(A,w):
    w oai %req:wrangle,eternal
        await &AtheCodePin_drive,w,req
        req%ok = 1

// the Takes the move wrote, as text — and how many times it has moved
AtheCodePin_takes(cw):
    return cw.o({ Take: 1 }).map((t) => t.sc.Take + "@" + t.sc.dige).join(" ")
AtheCodePin_moves(cw):
    return cw.o({ TheASynapse: "moved" })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0

async AtheCodePin_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === "new") run.sc.total = 5
    let n = run?.c.step_n
    if (n == null || n === req.c.did_step) return
    req.c.did_step = n
    let cw = this.Code_w()
    if (n === 2) {
        w.i({ desc: "the tab runs two builds — then the server says one of them moved, and a build it does not hold moved too" })
        this.Code_built(cw, "gen/Toy/Pond.go", "p1")
        this.Code_built(cw, "gen/Toy/Heron.go", "h1")
        this.Code_heard({ moved: [{ gen: "gen/Toy/Pond.go", dige: "p2" }, { gen: "gen/Toy/Elsewhere.go", dige: "e2" }] })
    }
    if (n === 3) {
        w.i({ desc: "a run pins the code — then the other build moves too" })
        this.Code_pin(cw, "run-1", "AtheCodePin")
        this.Code_heard({ moved: [{ gen: "gen/Toy/Heron.go", dige: "h2" }] })
    }
    if (n === 4) {
        w.i({ desc: "the run ends — unpinned — and the tab takes the pond" })
        this.Code_unpin(cw)
    }
    if (n === 5) {
        w.i({ desc: "the heron build goes away on the server" })
        this.Code_heard({ moved: [{ gen: "gen/Toy/Heron.go", dige: "" }] })
    }
    if (n >= 2) this.AtheStoryInStory_hold(w, () => {
        if (this.AtheCodePin_moves(cw) < n - 1) return false
        this.AtheCodePin_witness(w, cw, n)
        return true
    })

AtheCodePin_witness(w, cw, n):
    let takes = this.AtheCodePin_takes(cw)
    if (n === 2 && takes === "gen/Toy/Pond.go@p2") {
        this.story_swear(w, "an arrival moves the compartment — it takes a held build whose newest heard dige is not what runs — only that one — a build this tab does not hold never")
    }
    if (n === 3 && takes === "" && cw.o({ TheAIO: "moved" })[0]?.o({ TheAHeard: 1 }).length === 3) {
        this.story_swear(w, "while a run pins the code the move takes nothing — what moved waits on the tape")
    }
    if (n === 4 && takes === "gen/Toy/Pond.go@p2 gen/Toy/Heron.go@h2" && !w.c.took_pond) {
        w.c.took_pond = 1
        this.Code_built(cw, "gen/Toy/Pond.go", "p2")
        if (this.AtheCodePin_takes(cw) === "gen/Toy/Heron.go@h2") {
            this.story_swear(w, "unpinning moves it again — both waiting builds are taken — doing one leaves the other")
        }
    }
    if (n === 5 && takes === "" && cw.o({ Built: "gen/Toy/Heron.go" })[0]?.sc.dige === "h1") {
        this.story_swear(w, "a build that went away is not taken — the tab keeps running what it has")
    }
//#endregion
//#region the test routine — Book AtheRadioArrive
// the /Radio page's arrival as an Atheory compartment (AtheoryArrive_todo §7; RadioPage.g "THE ARRIVAL ON ROWS").  The page's edge reads
//  the world and tapes a reading only when it changed; the move (Arrive_woken) decides the splash's notches, when it next wants a reading
//   (%Wake), and what the radio should do (%Take:press|cross); the holder's edge (Radio_ran) acts.  Here no radio stands: each step stands
//    its own holder with made-up readings, holds until the move has happened, and reads what was decided — a holder with no w:Radio has
//     nothing to act on, so the Takes stay to be read.
AtheRadioArrive(A,w):
    w oai %req:wrangle,eternal
        await &AtheRadioArrive_drive,w,req
        req%ok = 1

// one holder's compartment, and what it decided, as text
AtheRadioArrive_aw(name):
    let P = this.o({ A: name })[0]
    if (!P) {
        P = this.oai({ A: name })
        P.oai({ TheAAttend: 'run' })
    }
    return this.RadioPage_aw(P)
AtheRadioArrive_moves(aw):
    return aw.o({ TheASynapse: "sense" })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0
AtheRadioArrive_said(aw):
    let arrived = aw.o({ Arrived: 1 }).map((r) => r.sc.Arrived + (r.sc.moot ? "~" + r.sc.moot : "")).join(" ")
    let takes = aw.o({ Take: 1 }).map((t) => t.sc.Take + (t.sc.why ? "~" + t.sc.why : "")).join(" ")
    let wake = aw.o({ Wake: 1 })[0]?.sc.ms || ""
    return arrived + " | " + takes + " | " + wake
AtheRadioArrive_read(aw, sc):
    this.TheA_io(aw.c.A || this.TheA_A(aw), "sense", sc)
    this.knock?.("sense", "AtheRadioArrive")

async AtheRadioArrive_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === "new") run.sc.total = 6
    let n = run?.c.step_n
    if (n == null || n === req.c.did_step) return
    req.c.did_step = n
    let page = { stock: 3, resting: 1, radio: 1, state: "off", humdinger: 1, stood: 1 }
    let aw = null
    let want = 1
    if (n === 2) {
        w.i({ desc: "a stranger — music on the shelf, the station up, no friends" })
        aw = this.AtheRadioArrive_aw("Lone")
        this.AtheRadioArrive_read(aw, { ms: 1000, ...page, piers: 0, online: 0 })
    }
    if (n === 3) {
        w.i({ desc: "a friend online but their catalog not here yet — and nothing of mine on the shelf" })
        aw = this.AtheRadioArrive_aw("Waiting")
        this.AtheRadioArrive_read(aw, { ms: 1000, ...page, stock: 0, piers: 2, online: 1, expected: 1, relay: 1 })
    }
    if (n === 4) {
        w.i({ desc: "their catalog lands and a track is ready" })
        aw = this.AtheRadioArrive_aw("Waiting")
        want = 2
        this.AtheRadioArrive_read(aw, { ms: 6000, ...page, stock: 0, piers: 2, online: 1, expected: 1, relay: 1, known: 1, playable: 1, ready: 1 })
    }
    if (n === 5) {
        w.i({ desc: "a friend heard a minute ago is not online — then nothing changes until the wait runs out" })
        aw = this.AtheRadioArrive_aw("Late")
        want = 2
        this.AtheRadioArrive_read(aw, { ms: 1000, ...page, piers: 1, online: 0, expected: 1, relay: 1 })
    }
    if (n === 6) {
        w.i({ desc: "playing my own music as a stopgap — and a friend's track becomes ready" })
        aw = this.AtheRadioArrive_aw("Stopgap")
        this.AtheRadioArrive_read(aw, { ms: 500, ...page, state: "playing", solo: 1, played: 1, piers: 1, online: 1, expected: 1, relay: 1, known: 1, ready: 1 })
    }
    if (!aw) return
    this.AtheStoryInStory_hold(w, () => {
        let moves = this.AtheRadioArrive_moves(aw)
        // the late friend: once the first reading is in, the same facts again at the deadline the move asked for
        if (n === 5 && moves === 1 && !w.c.late_again) {
            let wake = +(aw.o({ Wake: 1 })[0]?.sc.ms || 0)
            if (!wake) return false
            w.c.late_again = 1
            this.AtheRadioArrive_read(aw, { ms: wake, ...page, piers: 1, online: 0, expected: 1, relay: 1 })
            return false
        }
        if (moves < want) return false
        this.AtheRadioArrive_witness(w, aw, n)
        return true
    })

AtheRadioArrive_witness(w, aw, n):
    let said = this.AtheRadioArrive_said(aw)
    w.i({ Decided: said })
    if (n === 2 && said === "shelf radio relay~no friends yet friend~no friends yet catalog~no friends yet music~no friends yet | press~arrived | ") {
        this.story_swear(w, "a stranger with no friends goes straight in — every notch still open is moot with the same why — and the radio is pressed")
    }
    if (n === 3 && said === "shelf~no music found to stock radio relay friend |  | 21001" && aw.o({ Alone: 1 }).length) {
        this.story_swear(w, "a friend online is waited for — the notches met so far are rows — the next reading is asked for by a Wake at 20s — nothing is pressed yet")
    }
    if (n === 4 && said === "shelf~no music found to stock radio relay friend catalog music | press~the latest friend | ") {
        this.story_swear(w, "their track ready settles the music notch met and presses the radio on that friend")
    }
    if (n === 5 && said === "shelf radio relay friend~their music is still on its way catalog~their music is still on its way music~their music is still on its way | press~arrived | ") {
        this.story_swear(w, "an expected friend who never shows is given up on at the deadline the move asked for — not by a timer")
    }
    if (n === 6 && said === "shelf radio relay friend catalog music | cross | ") {
        this.story_swear(w, "playing a stopgap the radio crosses to a friend the moment their track is ready")
    }
//#endregion
//#region the test routine — Book AtheRadioDial
// where to listen from, chosen — as an Atheory compartment (AtheoryArrive_todo §7 rung 3; Radio.g "THE DIAL ON ROWS").  A press on the
//  source chooser is taped with the radio's choice as it stood; the move (Dial_woken → Dial_decide) writes the Takes in order — the
//   one-control law (own · a friend · the pool), and a changed source heard at once (a skip, or a go when nothing has started).  No
//    radio here: a holder with made-up readings, each step holding until the move happened, then reading what it decided.
AtheRadioDial(A,w):
    w oai %req:wrangle,eternal
        await &AtheRadioDial_drive,w,req
        req%ok = 1

AtheRadioDial_moves(dw):
    return dw.o({ TheASynapse: "press" })[0]?.o({ TheAWoke: 1 })[0]?.sc.count || 0
AtheRadioDial_said(dw):
    return dw.o({ Take: 1 }).map((t) => t.sc.Take + (t.sc.pub ? "~" + t.sc.pub : "") + (t.sc.any ? "~any" : "") + (t.sc.on ? "~on" : "") + (t.sc.off ? "~off" : "")).join(" ")

async AtheRadioDial_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === "new") run.sc.total = 7
    let n = run?.c.step_n
    if (n == null || n === req.c.did_step) return
    req.c.did_step = n
    let P = this.o({ A: "Chooser" })[0]
    if (!P) {
        P = this.oai({ A: "Chooser" })
        P.oai({ TheAAttend: "run" })
    }
    let dw = this.Dial_aw(P)
    let B = P.o({ A: "Dial" })[0]
    // each step reads only what it decided: the Takes before it were done (dropped) by an edge this Book plays by hand
    for (const t of dw.o({ Take: 1 })) dw.drop(t)
    let press = (sc) => {
        this.TheA_io(B, "press", sc)
        this.knock?.("press", "AtheRadioDial")
    }
    if (n === 2) {
        w.i({ desc: "playing with any friend — Grav is chosen" })
        press({ press: "aim", pub: "grav", state: "playing", gat: 1 })
    }
    if (n === 3) {
        w.i({ desc: "Grav chosen again" })
        press({ press: "aim", pub: "grav", state: "playing", gat: 1, aim: "grav" })
    }
    if (n === 4) {
        w.i({ desc: "my own records, while with Grav" })
        press({ press: "own", state: "playing", gat: 1, aim: "grav" })
    }
    if (n === 5) {
        w.i({ desc: "the radio never started — SoundPool is chosen, then chosen again before anything moved" })
        press({ press: "pool", state: "off" })
        press({ press: "pool", state: "off", pool: 1 })
    }
    if (n === 6) {
        w.i({ desc: "on my own records — any friend" })
        press({ press: "any", state: "playing", gat: 1, own: 1 })
    }
    if (n === 7) {
        w.i({ desc: "a screen shows the dial's Takes — then Inko is chosen" })
        // a commit lands after the run (UItime), outside any think: it is news to this step's hold, so it knocks
        let H = this
        let ui = { n: 0, commit() { this.n = this.n + 1; H.knock?.("commit", "AtheRadioDial") } }
        w.c.dial_ui = ui
        this.Stuffica_view(dw, "takes", ["Take"], ui, { says: ["pub", "any", "on", "off"] })
        press({ press: "aim", pub: "inko", state: "playing", gat: 1, aim: "grav" })
    }
    if (n < 2) return
    let want = n >= 5 ? n : n - 1
    this.AtheStoryInStory_hold(w, () => {
        if (this.AtheRadioDial_moves(dw) < want) return false
        if (n === 7 && !(w.c.dial_ui && w.c.dial_ui.n >= 1)) return false
        this.AtheRadioDial_witness(w, dw, n)
        return true
    })

AtheRadioDial_witness(w, dw, n):
    let said = this.AtheRadioDial_said(dw)
    w.i({ Decided: said || "nothing" })
    if (n === 2 && said === "aim~grav skip") {
        this.story_swear(w, "choosing a friend is heard at once — the aim then a skip")
    }
    if (n === 3 && said === "aim~grav") {
        this.story_swear(w, "choosing the friend already chosen re-aims and skips nothing")
    }
    if (n === 4 && said === "own~on skip") {
        this.story_swear(w, "choosing my own records while with a friend — own on then a skip")
    }
    if (n === 5 && said === "flip go") {
        this.story_swear(w, "a choice made before the radio started starts it — a go not a skip — and the same choice again decides nothing")
    }
    if (n === 6 && said === "own~off aim~any skip") {
        this.story_swear(w, "any friend from my own records — own off then the aim cleared then a skip — in that order")
    }
    if (n === 7) {
        let shown = this.Stuffica_points(dw, "takes").map((pt) => pt.sc.TheATrace + ":" + pt.sc.of + (pt.sc.pub ? "~" + pt.sc.pub : "")).join(" ")
        w.i({ Shown: shown || "nothing", commits: w.c.dial_ui.n })
        if (said === "aim~inko skip" && shown === "Take:aim~inko Take:skip") {
            this.story_swear(w, "a view standing on the dial is walked and committed by the run that moved it — nobody asked it to refresh")
        }
    }
//#endregion
//#region the test routine — Book AtheTimesup
// a req's wait as a letter to its own future (Hovercraft i_req_timesup; spec/AtheoryNexus_todo.md F).  A timesup HOLDS the step like a
//  ttlilt, and when it comes due its METHOD decides — never Story's clock.  Step 2: nobody answers, the method gives up.  Step 3: the
//   work lands first, the timesup is revoked, its method never runs.  Step 4: armed twice, it is one letter and fires once.  Step 5: the
//    method re-arms its own timesup — three tries — and the step waits for all three.  Step 6: TheA_watch looks for a truth by letters
//     (no sleeping loop) and a bell another timesup rings makes it true.  Step 7: a truth that never comes — the watch's deadline
//      method gives up.  None of these steps may end ⏱ by timeout.
AtheTimesup(A,w):
    w oai %req:wrangle,eternal
        await &AtheTimesup_drive,w,req
        req%ok = 1

async AtheTimesup_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 7
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 6) this.AtheTimesup_bell(w)
        if (n === 7) this.AtheTimesup_never(w)
        if (n === 2) this.AtheTimesup_nobody(w)
        if (n === 3) this.AtheTimesup_answered(w)
        if (n === 4) this.AtheTimesup_twice(w)
        if (n === 5) this.AtheTimesup_tries(w)
    }
    this.AtheTimesup_witness(w)

// a held-open req on w — only a timesup's method (or a finish) settles it
AtheTimesup_wait(w, name):
    let r = w.oai({ req: name })
    r.c.do_fn = () => {}
    return r

AtheTimesup_nobody(w):
    w.i({ desc: 'wait on something nobody answers — a timesup in 0.3s whose method gives up' })
    this.i_req_timesup(this.AtheTimesup_wait(w, 'nobody'), 0.3, 'AtheTimesup_gaveup')

AtheTimesup_answered(w):
    w.i({ desc: 'expect work that lands at once — a timesup in 3s that should never fire' })
    this.expecting(w, 'answered', 3, async () => { w.c.answered = 1 }, 'AtheTimesup_gaveup')

AtheTimesup_twice(w):
    w.i({ desc: 'arm a timesup then arm it again — one letter — it fires once' })
    let r = this.AtheTimesup_wait(w, 'twice')
    this.i_req_timesup(r, 0.2, 'AtheTimesup_gaveup')
    this.i_req_timesup(r, 0.4, 'AtheTimesup_gaveup')
    if (r.o({ timesup: 1 }).length === 1) {
        this.story_swear(w, 'arming a timesup again replaces it — one letter with a fresh deadline')
    }

AtheTimesup_tries(w):
    w.i({ desc: 'a method that re-arms its own timesup — three tries then done' })
    this.i_req_timesup(this.AtheTimesup_wait(w, 'tries'), 0.2, 'AtheTimesup_retry')

AtheTimesup_bell(w):
    w.i({ desc: 'watch for a bell — TheA_watch looks every 0.1s by letter — a timesup rings the bell in 0.5s' })
    this.i_req_timesup(this.AtheTimesup_wait(w, 'bell'), 0.5, 'AtheTimesup_ring')
    this.TheA_watch(w, 'hear', 4, () => !!w.c.rang, 'AtheTimesup_gaveup', 0.1)

AtheTimesup_never(w):
    w.i({ desc: 'watch for something that never comes — its deadline in 0.6s gives up' })
    this.TheA_watch(w, 'never', 0.6, () => false, 'AtheTimesup_gaveup', 0.1)

AtheTimesup_ring(req, row):
    let w = req.c.up
    w.c.rang = 1
    w.i({ Rang: req.sc.req })
    w.drop(req)

// the deciders — each called as Method(req, row) in its letter's turn
AtheTimesup_gaveup(req, row):
    let w = req.c.up
    let had = w.o({ Gaveup: req.sc.req })[0]
    if (had) {
        had.sc.n = Number(had.sc.n) + 1
    }
    else {
        w.i({ Gaveup: req.sc.req, n: 1, after: row.sc.fire_in })
    }
    w.drop(req)

AtheTimesup_retry(req, row):
    let w = req.c.up
    let k = (req.c.tries = (req.c.tries || 0) + 1)
    w.i({ Try: k })
    if (k < 3) {
        this.i_req_timesup(req, 0.2, 'AtheTimesup_retry')
    }
    else {
        w.i({ Done: req.sc.req })
        w.drop(req)
    }

AtheTimesup_witness(w):
    let n = this.c.run?.c.step_n ?? 0
    let gave = (name) => w.o({ Gaveup: name })[0]
    if (n === 2 && gave('nobody')?.sc.n === 1 && !w.o({ req: 'nobody' })[0]) {
        this.story_swear(w, 'nobody answered — the timesup held the step until its method gave up — and the step ended on that decision')
    }
    let ans = w.o({ req: 'answered' })[0]
    if (n === 3 && w.c.answered && ans?.sc.finished && !ans.o({ timesup: 1 }).length && !gave('answered')) {
        this.story_swear(w, 'the work landed first — its timesup was revoked and its method never ran')
    }
    if (n === 4 && gave('twice')?.sc.n === 1) {
        this.story_swear(w, 'the replaced timesup fired once — not once per arming')
    }
    if (n === 5 && w.o({ Try: 1 }).length === 3 && w.o({ Done: 'tries' })[0]) {
        this.story_swear(w, 'a method can re-arm its own timesup — three tries — and the step waits for all of them')
    }
    let hear = w.o({ req: 'hear' })[0]
    if (n === 6 && w.o({ Rang: 'bell' })[0] && hear?.sc.finished && !hear.o({ timesup: 1 }).length && !gave('hear')) {
        this.story_swear(w, 'a watch looks by letter not by sleeping — the bell rang and the watch finished before its deadline')
    }
    if (n === 7 && gave('never')?.sc.n === 1 && !w.o({ req: 'never' })[0]) {
        this.story_swear(w, 'a truth that never comes — the watch stopped looking and its deadline method gave up')
    }
//#endregion

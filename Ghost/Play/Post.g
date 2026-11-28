// Post.g — a little town's post office, where every letter is a message LEFT FOR LATER.  Type  :pane play Post  into the hole.
//
//  The Ants told each other things with scent.  The town tells each other things with LETTERS — and a letter is never read the
//   moment it is written.  A house writes one and posts it; it goes to the sorting office; it waits in the tray until the postie
//    comes back to collect; then it rides in his bag down the street until he reaches the right door.  Sometimes the house that
//     gets it writes back.  When it rains, letters blow away; when the dog is out, the postie runs and drops one.
//
//  The machine has letters too.  `this.i_elvisto(w, 'Post_sorted', {...})` does not call anything now — it LEAVES A CALL FOR
//   LATER, and on the town's next turn it arrives at `e_Post_sorted(A, w, e)` as an EVENT, carrying what was written (e.sc.from …).
//    Four kinds of letter go round here: Post_sorted, Post_delivered, Post_lost, Post_chased.  Every letter keeps the beat it was
//     sent on and the beat it arrived (sent, got, took) — so you can SEE how long "later" was.  And one letter goes to the FUTURE:
//      when the dog gets out it posts itself a %timesup — "go home in 7 seconds" — and Post_dog_home decides when it arrives.
//
//  Read it with 👁 on (or :pane see) and every line tells you what it does: ✚ makes a particle, ? asks whether one is there,
//   ↷ leaves a call for later, ▶ a method begins, ◇ the program chooses.  The gold numbers are how many times a line has run.
//    In the call graph, a DASHED purple arrow is a call left for later — follow one from the house that writes to the office that sorts.
//
//  ⏸ on the pane stands a %Paused particle in the town's world, and the first lines of Post() read it — that is all a pause is.
//   (A letter already left for later still arrives while paused — it was posted before you pressed ⏸.)
//
//  Things to try:
//   · catch five letters arriving, and see who wrote each:   :catch e_Post_delivered --k=5
//   · catch the postie walking his round while the dog is out:   :catch Post_round --when=w:Post/Dog --k=3
//   · catch a round in the rain — letters blow away here:   :catch Post_round --when=w:Post/Rain --k=3
//   · catch the dog chasing the postie:   :catch e_Post_chased --k=3
//   · every line that talks about letters:   :pane find Letter --in=Ghost/Play/Post.g
//   · go to the sorting office — a letter left for later arrives here:   :pane align e_Post_sorted
//   · go to where a house reads its letter, and maybe writes back:   :pane align e_Post_delivered
//   · the whole town as a graph — the dashed arrows are the letters:   :pane calls Post
//   · the busiest methods in town so far:   :electrode top
//   · WRITE_CHANCE — a chattier town: what happens when the post office fills up (IN_POST_MAX)?
//   · REPLY_CHANCE — 1 means every letter gets an answer: does the town ever go quiet?
//   · LOST_IN_RAIN, DOG_CHASES — a wetter town, a crosser dog: count the dead letters
//   · the dog's letter to its future:   :pane data Post  — then find %req:dog_home and its %timesup counting down.   :letters  lists it
//   · catch the dog deciding to go home:   :catch Post_dog_home --k=3   (pause the town first: it re-arms instead)
//   · a second postie, a parcel that takes two rounds, a letter to a house that moved away — the town is yours.
//  (these numbers were tuned by simulation, 400 steps × 6 seeds: about one letter every two beats, a letter takes about 7 beats to
//    arrive (up to 15), a third of them get a reply, rain every 35 beats loses a few, the dog chases the postie about every 30 beats,
//     and the post office never holds more than 12)

IMPORT()
    const STEP_MS       = 700     // one step of the town, in milliseconds
    const WRITE_CHANCE  = 0.07    // how likely each house is to write a letter each step
    const REPLY_CHANCE  = 0.35    // how likely a house is to write back when a letter arrives
    const IN_POST_MAX   = 12      // the post office holds no more letters than this — a house waits to post
    const RAIN_EVERY    = 35      // every this-many steps it starts to rain…
    const RAIN_LASTS    = 6       // …for this many steps
    const LOST_IN_RAIN  = 0.3     // how likely a letter is to blow away when delivered in the rain
    const DOG_OUT       = 0.06    // how likely the dog is to get out each step
    const DOG_HOME_S    = 7       // seconds the dog is out before it goes home (about ten steps)
    const DOG_CHASES    = 0.6     // how likely the dog is to chase the postie when he comes to its door
    const HIDES         = 2       // steps the postie hides behind a hedge after a chase
    const MOVE_IN_EVERY = 20      // every this-many steps a new family moves in…
    const MAX_HOUSES    = 6       // …until the street is full
    const KEEPS         = 3       // letters a house keeps on its mantelpiece
    const NAMES = ['Ada', 'Bo', 'Cy', 'Dot', 'Eli', 'Fen']

// every beat: if it is time for a step, take one.  The town keeps its clock and its counts on one row you can see —
//  %Town — rather than hidden away; dontSnap because it changes every step and no test needs its exact numbers
Post(A, w):
    let town = this.Post_town(w)
    let now = Date.now()
    if (town.sc.last && now - Number(town.sc.last) < STEP_MS) {
        return
    }
    // A PAUSE IS A PARTICLE: while %Paused stands in the world the town holds still — unless it was given steps to take (⏭)
    let paused = w.o({ Paused: 1 })[0]
    if (paused) {
        let steps = Number(paused.sc.steps || 0)
        if (steps <= 0) return
        paused.sc.steps = '' + (steps - 1)
    }
    town.sc.last = '' + now
    town.sc.beat = '' + (Number(town.sc.beat || 0) + 1)
    this.Post_step(w)

// the town's own row: its clock (beat, last) and its counters (posted, delivered, lost, replies, chases)
Post_town(w):
    let town = w.o({ Town: 1 })[0]
    if (!town) town = w.i({ Town: 1, beat: '0', dontSnap: 1 })
    return town

// add one to a counter on the town's row
Post_count(w, key):
    let town = this.Post_town(w)
    town.sc[key] = '' + (Number(town.sc[key] || 0) + 1)

// the beat it is now, as a number
Post_beat(w):
    return Number(this.Post_town(w).sc.beat || 0)

// letters somewhere between being written and being read: posted, minus the ones that arrived or were lost
Post_in_post(w):
    let town = this.Post_town(w)
    return Number(town.sc.posted || 0) - Number(town.sc.delivered || 0) - Number(town.sc.lost || 0)

// one step of the town: families move in, houses write, the weather and the dog happen, and the postie walks one stop
Post_step(w):
    w oai %Office:sorting
    w oai %Postie:Pat
    this.Post_move_in(w)
    for (const house of w.o({ House: 1 })) {
        if (Math.random() < WRITE_CHANCE) this.Post_write(w, house)
    }
    this.Post_weather(w)
    this.Post_dog(w)
    this.Post_round(w)

// a new family moves in now and then — the street starts with three houses
Post_move_in(w):
    let houses = w.o({ House: 1 })
    if (houses.length >= MAX_HOUSES) return
    if (houses.length < 3 || this.Post_beat(w) % MOVE_IN_EVERY === 0) {
        w.i({ House: NAMES[houses.length] })
    }

// a house writes to another house and posts it — the letter is LEFT FOR LATER: the sorting office gets it on its next turn
Post_write(w, house):
    if (this.Post_in_post(w) >= IN_POST_MAX) {
        // the post office is full: this house will have to wait
        house.sc.waiting = 1
        return
    }
    delete house.sc.waiting
    let others = w.o({ House: 1 }).filter((h) => h !== house)
    if (!others.length) return
    let to = others[Math.floor(Math.random() * others.length)]
    this.Post_send(w, String(house.sc.House), String(to.sc.House), '')

// put a letter in the post — a number so no two are confused, and the beat it was sent
Post_send(w, from, to, re):
    this.Post_count(w, 'posted')
    let n = String(this.Post_town(w).sc.posted)
    let letter = { n: n, from: from, to: to, sent: '' + this.Post_beat(w) }
    if (re) {
        letter.re = re
        this.Post_count(w, 'replies')
    }
    this.i_elvisto(w, 'Post_sorted', letter)

// the sorting office (a call left for later, so it arrives as an event): the letter goes in the tray to wait for the postie
e_Post_sorted(A, w, e):
    let office = w.o({ Office: 1 })[0]
    if (!office) return
    let row = { Letter: String(e.sc.n), from: String(e.sc.from), to: String(e.sc.to), sent: String(e.sc.sent) }
    if (e.sc.re) row.re = String(e.sc.re)
    office.i(row)

// the postie walks one stop each step: the office (where he fills his bag from the tray), then every house in turn
Post_round(w):
    let postie = w.o({ Postie: 1 })[0]
    let hiding = Number(postie.sc.hiding || 0)
    if (hiding > 0) {
        // still hiding behind a hedge from the dog
        if (hiding > 1) {
            postie.sc.hiding = '' + (hiding - 1)
        } else {
            delete postie.sc.hiding
        }
        return
    }
    let stops = ['office'].concat(w.o({ House: 1 }).map((h) => String(h.sc.House)))
    let stop = (Number(postie.sc.stop || 0) + 1) % stops.length
    postie.sc.stop = '' + stop
    postie.sc.at = stops[stop]
    if (stop === 0) {
        this.Post_collect(w, postie)
    } else {
        this.Post_deliver(w, postie, stops[stop])
    }

// at the office: every letter in the tray goes into the postie's bag
Post_collect(w, postie):
    let office = w.o({ Office: 1 })[0]
    for (const letter of office.o({ Letter: 1 })) {
        office.drop(letter)
        postie.i({ ...letter.sc })
    }

// at a door: every letter in the bag for this house goes through the letterbox — unless the rain takes it.  Either way, the
//  news is left for later; and if the dog lives here and is out, it may chase him
Post_deliver(w, postie, at):
    let rain = w.oa({ Rain: 1 })
    for (const letter of postie.o({ Letter: 1 })) {
        if (letter.sc.to !== at) continue
        postie.drop(letter)
        if (rain && Math.random() < LOST_IN_RAIN) {
            this.i_elvisto(w, 'Post_lost', this.Post_news(letter, 'blown away in the rain'))
        } else {
            this.i_elvisto(w, 'Post_delivered', this.Post_news(letter, ''))
        }
    }
    let dog = w.o({ Dog: 1 })[0]
    if (dog && dog.sc.at === at && Math.random() < DOG_CHASES) {
        this.i_elvisto(w, 'Post_chased', { dog: String(dog.sc.Dog), at: at })
    }

// what a letter row says, written out to travel with a call left for later (its number rides as n)
Post_news(letter, why):
    let news = { n: String(letter.sc.Letter), from: String(letter.sc.from), to: String(letter.sc.to), sent: String(letter.sc.sent) }
    if (letter.sc.re) news.re = String(letter.sc.re)
    if (why) news.why = why
    return news

// a house reads its letter (an event — it arrived later).  It goes on the mantelpiece with when it was sent and when it came,
//  and sometimes the house writes back — another letter left for later
e_Post_delivered(A, w, e):
    let house = w.o({ House: String(e.sc.to) })[0]
    if (!house) return
    this.Post_count(w, 'delivered')
    let got = this.Post_beat(w)
    let sent = Number(e.sc.sent || 0)
    let row = { Got: String(e.sc.n), from: String(e.sc.from), sent: '' + sent, got: '' + got, took: '' + (got - sent) }
    if (e.sc.re) row.re = String(e.sc.re)
    house.i(row)
    let kept = house.o({ Got: 1 })
    while (kept.length > KEEPS) {
        house.drop(kept[0])
        kept = house.o({ Got: 1 })
    }
    if (Math.random() < REPLY_CHANCE && this.Post_in_post(w) < IN_POST_MAX) {
        this.Post_send(w, String(e.sc.to), String(e.sc.from), String(e.sc.n))
    }

// a letter that never arrived goes to the dead letter office (it keeps the last four, and why)
e_Post_lost(A, w, e):
    this.Post_count(w, 'lost')
    w oai %DeadLetters:office
    let dead = w.o({ DeadLetters: 1 })[0]
    dead.i({ Letter: String(e.sc.n), from: String(e.sc.from), to: String(e.sc.to), sent: String(e.sc.sent), why: String(e.sc.why) })
    let kept = dead.o({ Letter: 1 })
    while (kept.length > 4) {
        dead.drop(kept[0])
        kept = dead.o({ Letter: 1 })
    }

// the dog's bark reaches the postie: he runs, hides for a while, and drops a letter as he goes — which is lost too, later
e_Post_chased(A, w, e):
    let postie = w.o({ Postie: 1 })[0]
    if (!postie) return
    this.Post_count(w, 'chases')
    postie.sc.hiding = '' + HIDES
    postie.sc.chased_by = String(e.sc.dog)
    let dropped = postie.o({ Letter: 1 })[0]
    if (dropped) {
        postie.drop(dropped)
        this.i_elvisto(w, 'Post_lost', this.Post_news(dropped, 'dropped running from ' + e.sc.dog))
    }

// now and then it rains for a while
Post_weather(w):
    let rain = w.o({ Rain: 1 })[0]
    if (rain) {
        let left = Number(rain.sc.left || 0) - 1
        if (left <= 0) {
            w.drop(rain)
        } else {
            rain.sc.left = '' + left
        }
    } else if (this.Post_beat(w) % RAIN_EVERY === 0) {
        w.i({ Rain: 'pouring', left: '' + RAIN_LASTS })
    }

// the dog gets out now and then and sits at one house's gate.  Going home is a letter the dog posts to its own FUTURE: a
//  %req:dog_home holding a %timesup — look for it in the data graph, counting down.  When it comes due, Post_dog_home DECIDES.
//   (A letter left for later arrives on the town's next turn; a timesup arrives when its time is up — even while the town is paused.)
Post_dog(w):
    if (w.o({ Dog: 1 })[0]) return
    if (Math.random() >= DOG_OUT) return
    let houses = w.o({ House: 1 })
    if (!houses.length) return
    let gate = houses[Math.floor(Math.random() * houses.length)]
    w.i({ Dog: 'Rex', at: String(gate.sc.House) })
    let home = w.oai({ req: 'dog_home' })
    home.c.do_fn = () => {}
    this.i_req_timesup(home, DOG_HOME_S, 'Post_dog_home')

// the dog's timesup came due: it goes home — unless the town is paused, when it waits one more step and asks again (a re-armed
//  timesup: watch it spring back in the graph while ⏸ is on)
Post_dog_home(req, row):
    let w = req.c.up
    if (w.o({ Paused: 1 })[0]) {
        this.i_req_timesup(req, STEP_MS / 1000, 'Post_dog_home')
        return
    }
    let dog = w.o({ Dog: 1 })[0]
    if (dog) w.drop(dog)
    w.drop(req)

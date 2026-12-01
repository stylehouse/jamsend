// Meadow.g — a meadow of little creatures that each say WHAT THEY ARE.  Type  :pane play Meadow  into the hole.
//
//  The other creations are one big world where everything happens in one think.  Here every snail and the thrush is its own small
//   thing — an A with its own world — and you can only reach one by POKING it through a door it names.  A snail has one door,
//    `graze`: poke it and the snail eats a leaf, then checks its belly.  When its belly gets full it SAYS so, out loud; the thrush is
//     listening for ANY snail, and sings about every full snail it hears.  Nobody tells the thrush which snail — snails say what they
//      are (%TheAJ:Snail) and the thrush listens for that kind.
//
//  What you are looking at is called a SUNPIT: a list of passes, in order — "eat a leaf, then check the belly" — each pass one job over
//   one kind of row.  The belly pass WATCHES the leaves: if no leaf was eaten, it doesn't bother checking.  Every pass counts how many
//    times it ran (ran) and how many times it slept (slept), so you can see the little machine working.
//
//  Every step the sun shines (and that beat goes on its TAPE): a lit snail grazes, and now and then grows a leaf.  ⏸ stands a %Paused and the
//   sun stops.  :rewind 20 stands the meadow again and plays the tape back to beat 20 — time travel, because everything it is was rows.
//
//  Things to try:
//   · who lives here, and their doors:   :poke     — then knock on a snail yourself, even while paused:   :poke Snail_1 graze  (names change as snails are born)
//   · every kind of thing the meadow has shown, as cards:   :pane tour Meadow
//   · the meadow's rows as a living graph:   :pane data Meadow
//   · what the meadow has learnt about itself:   :kinds Meadow
//   · the methods and who calls whom:   :pane calls Meadow
//   · change SNAILS to 5 and compile — the thrush hears five kinds of... no, ONE kind, five times.  why is that the same synapse?
//   · give the thrush a second door (a Sunpit called `nap`) and poke it
//   · the hawk takes every HAWK_EVERY-th full snail — the meadow reaps it and hosts a newborn (Snail_4, Snail_5 …): try HAWK_EVERY 1
//   · knock on a snail — the meadow's ONE tape keeps every knock (:poke, :knock, 🚪) between the beats, so a rewind knocks again there:   :knock Snail_1
//   · the snails starve for leaves — make the sun kinder, live:   :tune regrow 2     (then a knock matters again)
//   · go back in time:   :rewind 10
//   · nobody ends anybody: find Meadow_Snail_pass_Peck — the snail says it is gone; the meadow only clears what said so
//   · the kinds are rows: find %TheAKind:Snail in the meadow's world — change LEAVES, compile, and only snails hosted after differ
//  (a snail's door and the thrush's ears are rows: look for TheASynapse with pit: and from:J:Snail in the data)

IMPORT()
    const STEP_MS  = 900          // one step of the meadow, in milliseconds
    const SNAILS   = 3            // how many snails live here
    const FULL_AT  = 3            // leaves eaten before a snail is full
    const REGROW   = 4            // a snail gets a new leaf every this-many steps
    const LEAVES   = 3            // leaves each snail starts with
    const HAWK_EVERY = 5          // the hawk pecks every this-many full snails it hears (3 is a hungry hawk: the whole meadow turns over in a minute)

// every beat: if it is time for a step, take one
Meadow(A, w):
    this.Meadow_stand(A, w)
    let now = Date.now()
    let clock = this.Meadow_clock(w)
    if (clock.sc.last && now - Number(clock.sc.last) < STEP_MS) {
        this.Meadow_run(A, w)       // a hand poke (:poke) still lands between steps
        return
    }
    clock.sc.last = '' + now
    let paused = w.o({ Paused: 1 })[0]
    if (paused) {
        let steps = Number(paused.sc.steps || 0)
        if (steps <= 0) {
            this.Meadow_run(A, w)
            return
        }
        paused.sc.steps = '' + (steps - 1)
    }
    this.Meadow_beat(A, w)

// one beat, by anyone — the heart above, or a Book stepping it by hand (WorkshopTesting.g MeadowStaple): the clock moves, the sun is told, all run
Meadow_beat(A, w):
    let clock = this.Meadow_clock(w)
    clock.sc.beat = '' + (Number(clock.sc.beat || 0) + 1)
    this.Meadow_step(A, w, Number(clock.sc.beat))
    this.Meadow_run(A, w)

// the meadow on THIS House (a Book's Run House stands its own), else the one playing on the page
Meadow_A():
    return this.o({ A: 'Meadow' })[0] || this.top_House().o({ A: 'Meadow' })[0]

Meadow_clock(w):
    let clock = w.o({ Clock: 1 })[0]
    if (!clock) clock = w.i({ Clock: 1, beat: '0', dontSnap: 1 })
    return clock

// the creatures, once.  Each KIND is declared once, as rows in the meadow's own world (%TheAKind:Snail — what every snail starts with:
//  its leaves, its belly, its Sunpit, its door and its voice), and each creature is HOSTED from its kind (Theory.g TheA_host): an A wearing
//   %TheAJ:<kind>, its world a copy.  Change a kind's rows and the creatures hosted after are different; the ones already here keep theirs
Meadow_stand(A, w):
    if (A.o({ A: 1 }).length) return
    // the meadow says what it is — so its creatures can listen for it (a tuning comes from J:Meadow)
    A.oai({ TheAJ: 'Meadow' })
    let sw = w.i({ TheAKind: 'Snail' }).i({ w: 'Meadow_Snail' })
    for (let n = 1; n <= LEAVES; n++) sw.i({ Leaf: String(n) })
    sw.i({ Belly: 'empty' })
    sw.i({ Sign: 'quiet' })
    // ITS KNOB — how many lights to a new leaf.  The snail's own row, so its own pass reads it; a tuning arrives as news (tune, below)
    sw.i({ Knob: 'regrow', to: '' + REGROW })
    let pit = sw.i({ TheASunpit: 'graze' })
    // sunlight first: a snail lit by the sun grows a leaf now and then (every REGROW lights) — its OWN pass; the sun never touches a leaf
    pit.i({ TheAPass: 'Light', makes: 'Light Lit Grown Leaf' })
    pit.i({ TheAPass: 'Leaf', makes: 'Leaf Eaten' })
    // full? said out loud by Theory the moment the belly TURNS full (sends:full, when:full) — the handler only decides how full
    pit.i({ TheAPass: 'Belly', watch: 'Leaf', makes: 'Belly Eaten', sends: 'full', when: 'full' })
    // its SIGN — what it shows the meadow — re-said only when what it watches moved, and spoken (sends:) only when it changed
    pit.i({ TheAPass: 'Sign', watch: 'Leaf Belly', makes: 'Sign', sends: 'sign' })
    // its FATE: an ear for the hawk — a peck lands as a %Peck row, and the snail's own pass says it is gone
    sw.i({ TheASunpit: 'fate' }).i({ TheAPass: 'Peck', makes: 'Peck Gone' })
    sw.i({ TheASynapse: 'graze', pit: 'graze', sum: 'count' })
    sw.i({ TheASynapse: 'peck', from: 'J:Hawk', pit: 'fate', as: 'Peck' })
    sw.i({ TheASynapse: 'light', from: 'J:Sun', pit: 'graze', as: 'Light' })
    // tuning: the meadow says a knob's new value; each snail sets its own (nobody reaches in — not even the meadow)
    sw.i({ TheASunpit: 'tune' }).i({ TheAPass: 'Tune', makes: 'Tune Knob' })
    //  (heard by KIND, J:Meadow — the meadow says what it is)
    sw.i({ TheASynapse: 'tune', from: 'J:Meadow', pit: 'tune', as: 'Tune' })
    sw.i({ TheAAxon: 'full' })
    sw.i({ TheAAxon: 'sign' })
    let tw = w.i({ TheAKind: 'Thrush' }).i({ w: 'Meadow_Thrush' })
    let tp = tw.i({ TheASunpit: 'listen' })
    tp.i({ TheAPass: 'Heard', makes: 'Heard Song' })
    tp.i({ TheAPass: 'Sign', watch: 'Song', makes: 'Sign', sends: 'sign' })
    tw.i({ Sign: 'quiet' })
    tw.i({ TheASynapse: 'full', from: 'J:Snail', pit: 'listen', as: 'Heard' })
    tw.i({ TheAAxon: 'sign' })
    // the hawk: it hears any full snail too, and every HAWK_EVERY-th one it pecks — an addressed pulse to that snail alone
    let hw = w.i({ TheAKind: 'Hawk' }).i({ w: 'Meadow_Hawk' })
    hw.i({ TheASunpit: 'hunt' }).i({ TheAPass: 'Heard', makes: 'Heard Hunger' })
    hw.i({ TheASynapse: 'full', from: 'J:Snail', pit: 'hunt', as: 'Heard' })
    hw.i({ TheAAxon: 'peck' })
    // THE SUN — time, as a creature: its only way in is the outside's door (%TheAIO:outside — Theory.g TheA_io): each step the outside says
    //  "a beat", and the meadow's tape keeps it.  It shines on any snail (light, from:J:Sun).  Because everything from outside is on the tape, the meadow can be
    //   stood again and the tape played back — :rewind <beat>
    let sun = w.i({ TheAKind: 'Sun' }).i({ w: 'Meadow_Sun' })
    sun.i({ TheAIO: 'outside' })
    sun.i({ TheASunpit: 'shine' }).i({ TheAPass: 'Ray', makes: 'Ray' })
    sun.i({ TheASynapse: 'outside', pit: 'shine', as: 'Ray' })
    sun.i({ TheAAxon: 'light' })
    this.TheA_host(A, 'Sun', 'Sun')
    for (let k = 1; k <= SNAILS; k++) this.TheA_host(A, 'Snail', 'Snail_' + k)
    w.oai({ Born: 1 }, { count: SNAILS })
    this.TheA_host(A, 'Thrush', 'Thrush')
    this.TheA_host(A, 'Hawk', 'Hawk')
    // THE BOARD — the meadow's own world as a view made of the same parts: it hears any creature's sign (one synapse per kind) and keeps
    //  one %Says row per creature.  No loop reads the creatures to draw them: they send when what they show changed
    // THE MEADOW'S ONE TAPE (Theory.g "THE OUTSIDE TAPE"): everything that comes in from outside to anything living here — the sun's beats,
    //  a hand's knocks (:poke, :knock, 🚪 on the tour), a tuning — in the order it came, each with the run that took it.  :rewind plays it back
    w.i({ TheAOutside: 1, keep: '600' })
    // the meadow's own door: a tuning is a knock on it (knob, set) — the meadow says it as news, and only the snails' ears hear it
    w.i({ TheASunpit: 'knob' }).i({ TheAPass: 'Tuning', makes: 'Tuning' })
    w.i({ TheASynapse: 'knob', pit: 'knob', as: 'Tuning' })
    let board = w.i({ TheASunpit: 'board' })
    board.i({ TheAPass: 'Sign', makes: 'Sign Says' })
    w.i({ TheASynapse: 'sign', from: 'J:Snail', pit: 'board', as: 'Sign' })
    w.i({ TheASynapse: 'sign', from: 'J:Thrush', pit: 'board', as: 'Sign' })

// one step: the outside tells the sun a beat — on its tape (Theory.g TheA_io), so it can be played back
Meadow_step(A, w, beat):
    this.TheA_io('Sun', 'outside', { beat: '' + beat })

// whoever has a poke waiting moves — the meadow runs its creatures as Theory runs any compartments (TheA_run); what each shows arrives on
//  the meadow's board as a sign it SENT (the observer also looks inside the creatures themselves: a snail's Leaf is found inside Snail)
Meadow_run(A, w):
    // a knock on the meadow's own door (a tuning) moves the meadow first, and what it said reaches the snails' ears before they run
    if (w.o({ TheASynapse: 'knob' })[0]?.o({ TheAPulse: 1 }).length) {
        this.TheA_move(w, 'Meadow_woken')
        this.TheA_boundary(['Meadow'])
    }
    let ready = A.o({ A: 1 }).filter((S) => S.o({ w: 1 }).some((sw) => sw.o({ TheASynapse: 1 }).some((s) => s.o({ TheAPulse: 1 }).length)))
    if (ready.length) {
        this.TheA_run(w, null, ready, 20, A)
        this.Meadow_edge(A, w)
    }
    // whatever came in from outside since the last run went in this one — the tape's take (a rewind runs once per take, as here)
    this.TheA_outside_took(w)

// THE EDGE: after the creatures run, the meadow moves its own world — its board hears the signs, and the dead are reaped
Meadow_edge(A, w):
    // the creatures' signs landed on the meadow's own board (the run moves only the As standing IN the meadow) — the meadow moves itself
    if (w.o({ TheASynapse: 'sign' }).some((s) => s.o({ TheAPulse: 1 }).length)) this.TheA_move(w, 'Meadow_woken')
    // THE EDGE, too: a snail that said it is gone is reaped (Theory.g TheA_reap), its sign taken off the board, and a newborn hosted from
    //  the kind in its place — a new name, fresh leaves.  The meadow never ends anyone; it clears what said so
    for (const r of this.TheA_reap(A)) {
        let said = w.o({ Says: r.name })[0]
        if (said) w.drop(said)
        let born = Number(w.o({ Born: 1 })[0]?.sc.count || 0) + 1
        w.oai({ Born: 1 }, { count: born })
        let dead = Number(w.o({ Died: 1 })[0]?.sc.count || 0) + 1
        w.oai({ Died: 1 }, { count: dead, last: r.name + ' ' + r.why })
        if (r.kind) this.TheA_host(A, r.kind, r.kind + '_' + born)
    }

Meadow_woken(w, synapse, pulse):
    return

// the meadow's own door: each tuning knocked on it is said as news (the value rides as set: — never to:, which is the ADDRESS key: a pulse
//  carrying to:1 went looking for an A called 1, and spilled)
Meadow_pass_Tuning(w, rows, pass):
    for (const r of rows) {
        if (r.sc.knob && r.sc.set) this.TheA_send(w, 'tune', { knob: String(r.sc.knob), set: String(r.sc.set) })
        w.drop(r)
    }

// :rewind <beat> — TIME TRAVEL, made of rows: copy the sun's tape, stand the meadow again from its kinds (everything it is was rows), and play
//  the tape back up to that beat — each beat a run, then the edge, as it went live.  It comes out paused there; ▶ goes on from it (a new
//   future: the tape now holds the replayed past).  The hand is on the same tape, so a meadow you poked replays exactly
verbs_Meadow():
    let H = this
    return [
        { name: 'knock', where: 'terminal', writes: 0, args: '<Snail_n>',
          desc: 'knock on a snail\'s door (it grazes) — written on the meadow\'s tape between the beats, so a rewind knocks again exactly there',
          run: (w, a) => H.Meadow_knock(a) },
        { name: 'look', where: 'terminal', writes: 0, args: '',
          desc: 'every creature\'s rows and the board\'s signs, said plainly — what a rewind must reproduce',
          run: (w, a) => H.Meadow_look() },
        { name: 'tune', where: 'terminal', writes: 0, args: '<knob> <value>',
          desc: 'tune every snail live — regrow 2 grows a leaf every 2 lights — a knock on the meadow\'s own door, said as news (each snail sets its own) — on the tape like any knock',
          run: (w, a) => H.Meadow_tune(a) },
        { name: 'rewind', where: 'terminal', writes: 0, args: '<beat>',
          desc: 'stand the meadow again from its kinds and play the sun\'s tape back to that beat — paused there',
          run: (w, a) => H.Meadow_rewind(a) },
    ]

// everything the meadow IS right now, as text: each creature's own rows (not Atheory's furniture), and the board — no clocks, no counters
Meadow_look():
    let A = this.Meadow_A()
    let w = A?.o({ w: 'Meadow' })[0]
    if (!w) return { error: 'no Meadow is playing' }
    let row = (r) => Object.entries(r.sc).map(([k, v]) => k + '=' + v).join(',')
    let out = {}
    for (const S of A.o({ A: 1 })) {
        let sw = S.o({ w: 1 })[0]
        out[S.sc.A] = (sw ? sw.o() : []).filter((r) => !Object.keys(r.sc)[0].startsWith('TheA')).map(row).sort().join(' ')
    }
    out.board = w.o({ Says: 1 }).map(row).sort().join(' ')
    out.beat = this.Meadow_clock(w).sc.beat
    return out

// :knock is :poke on a snail's graze door — Theory tapes it on the meadow's tape (kept as a name a kid can guess)
Meadow_knock(a):
    return this.TheA_poke_verb({ verb: String(a.verb || a.name || '').trim(), args: [String(a.verb || a.name || '').trim(), 'graze'] })

// :tune <knob> <value> — a knock on the meadow's own door (knob), taped like any knock; the meadow says it to every snail, and only the
//  snails' ears hear it.  A rewind replays it where it was made
Meadow_tune(a):
    let A = this.Meadow_A()
    let w = A?.o({ w: 'Meadow' })[0]
    let knob = String(a.verb || (a.args && a.args[0]) || a.name || '').trim()
    // the value is the verb's second word — a.args[1] from a caller, a.name from the hole
    let to = String(a.args && a.args[1] != null ? a.args[1] : a.name ?? '').trim()
    if (!w || !knob || !(Number(to) > 0)) return { error: 'tune a knob to a number — :tune regrow 2' }
    let n = this.TheA_knock(A, 'knob', { knob, set: to })
    this.Meadow_run(A, w)
    return { tuned: knob, to, taped: n }

Meadow_rewind(a):
    let A = this.Meadow_A()
    let w = A?.o({ w: 'Meadow' })[0]
    if (!w) return { error: 'no Meadow is playing — :pane play Meadow' }
    let to = Number(a.verb || a.name)
    let takes = this.TheA_outside_takes(w)
    // a take's beat: the sun's, if the outside said one in it (a take of only knocks has none)
    let beat_of = (t) => Math.max(0, ...t.heard.map((h) => Number(h.sc.beat) || 0))
    let beats = takes.map(beat_of).filter((b) => b > 0)
    if (!beats.length) return { error: 'the meadow\'s tape holds no beat yet' }
    // every take up to the one holding that beat, and the knocks after it until the next beat — as it went
    let upto = []
    for (const t of takes) {
        if (beat_of(t) > to) break
        upto.push(t)
    }
    if (!(to > 0) || beats.indexOf(to) < 0) return { error: 'rewind to a beat the tape holds — ' + beats[0] + ' to ' + beats[beats.length - 1] }
    for (const S of A.o({ A: 1 })) A.drop(S)
    for (const r of w.o()) if (!r.sc.Clock) w.drop(r)
    w.i({ Paused: 1 })
    this.Meadow_stand(A, w)
    let r = this.TheA_outside_replay(A, upto, () => this.Meadow_run(A, w))
    this.Meadow_clock(w).sc.beat = '' + to
    let hand = upto.reduce((n, t) => n + t.heard.filter((h) => h.by === 'hand').length, 0)
    return { rewound: to, beats: beats.filter((b) => b <= to).length, knocks: hand, ...(r.missed.length ? { missed: r.missed.join(' ') } : {}), alive: A.o({ A: 1 }).map((x) => x.sc.A).join(' ') }

// the board: each sign becomes (or replaces) that creature's %Says row
Meadow_pass_Sign(w, rows, pass):
    for (const r of rows) {
        let who = String(r.sc.Sign)
        let had = w.o({ Says: who })[0]
        if (had) w.drop(had)
        w.i({ Says: who, is: String(r.sc.says || '') })
        w.drop(r)
    }

// a creature's sign — said again only when what it watches moved (watch:), and spoken by Theory only when the words changed (sends:sign)
Meadow_sign(w, rows, says):
    if (rows[0].sc.Sign !== says) rows[0].sc.Sign = says

// ── the snail's passes (Theory.g TheA_sunpit_turn calls <its world>_pass_<Kind>) ──
Meadow_Snail_pass_Sign(w, rows, pass):
    this.Meadow_sign(w, rows, w.o({ Leaf: 1 }).length + ' leaves · ' + w.o({ Belly: 1 })[0]?.sc.Belly)

Meadow_Snail_woken(w, synapse, pulse):
    return

// sunlight: every REGROW lights it has seen, a new leaf
Meadow_Snail_pass_Light(w, rows, pass):
    for (const r of rows) {
        w.drop(r)
        let lit = Number(w.o({ Lit: 1 })[0]?.sc.count || 0) + 1
        w.oai({ Lit: 1 }, { count: lit })
        if (lit % Number(w.o({ Knob: 'regrow' })[0]?.sc.to || REGROW) === 0) {
            let n = Number(w.o({ Grown: 1 })[0]?.sc.count || LEAVES) + 1
            w.oai({ Grown: 1 }, { count: n })
            w.i({ Leaf: String(n) })
        }
    }

// the sun shines on any snail listening, once per beat it was told
Meadow_Sun_woken(w, synapse, pulse):
    return

Meadow_Sun_pass_Ray(w, rows, pass):
    for (const r of rows) {
        this.TheA_send(w, 'light', { beat: String(r.sc.beat || '') })
        w.drop(r)
    }

// a tuning heard: set my own knob
Meadow_Snail_pass_Tune(w, rows, pass):
    for (const r of rows) {
        let knob = w.o({ Knob: String(r.sc.knob) })[0]
        if (knob && r.sc.set != null) knob.sc.to = String(r.sc.set)
        w.drop(r)
    }

// eat one leaf
Meadow_Snail_pass_Leaf(w, rows, pass):
    w.drop(rows[0])
    let n = (w.o({ Eaten: 1 })[0]?.sc.count || 0) + 1
    w.oai({ Eaten: 1 }, { count: n })

// how full — only when a leaf was eaten (watch:Leaf).  Full: start digesting (Theory says it out loud: sends:full, when:full)
Meadow_Snail_pass_Belly(w, rows, pass):
    let eaten = w.o({ Eaten: 1 })[0]?.sc.count || 0
    let said = eaten >= FULL_AT ? 'full' : eaten ? 'peckish' : 'empty'
    if (said === 'full') w.oai({ Eaten: 1 }, { count: 0 })
    if (rows[0].sc.Belly !== said) {
        w.drop(rows[0])
        w.i({ Belly: said })
    }

// a snail pecked: it says it is gone (the meadow reaps it at its edge)
Meadow_Snail_pass_Peck(w, rows, pass):
    for (const r of rows) w.drop(r)
    if (!w.o({ Gone: 1 }).length) w.i({ Gone: 'pecked by the hawk' })

// ── the hawk's pass: every HAWK_EVERY-th full snail it hears, it pecks — addressed to that snail alone ──
Meadow_Hawk_woken(w, synapse, pulse):
    return

Meadow_Hawk_pass_Heard(w, rows, pass):
    for (const r of rows) {
        let n = Number(w.o({ Hunger: 1 })[0]?.sc.count || 0) + 1
        w.oai({ Hunger: 1 }, { count: n })
        if (n % HAWK_EVERY === 0) this.TheA_send(w, 'peck', {}, String(r.sc.Heard))
        w.drop(r)
    }

// ── the thrush's pass ──
Meadow_Thrush_woken(w, synapse, pulse):
    return

// every snail it heard, a song — and how many full snails it has sung about
Meadow_Thrush_pass_Heard(w, rows, pass):
    let song = w.o({ Song: 1 })[0]
    let n = Number(song?.sc.Song || 0)
    let last = ''
    for (const r of rows) {
        n = n + 1
        last = String(r.sc.Heard)
        w.drop(r)
    }
    if (!song) song = w.i({ Song: '0' })
    song.sc.Song = '' + n
    song.sc.last = last

Meadow_Thrush_pass_Sign(w, rows, pass):
    let song = w.o({ Song: 1 })[0]
    if (song) this.Meadow_sign(w, rows, 'sang of ' + song.sc.Song + ' full snails — last ' + song.sc.last)

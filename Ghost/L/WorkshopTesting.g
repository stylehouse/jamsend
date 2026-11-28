// WorkshopTesting.g — the Workshop's proof (Ghost/L/Workshop.g; spec/Verbs_todo.md §5).  Book: WorkshopStaple.
//
//  The Workshop is MAKE · SEE · PROVE in one room; this is the PROVE half, and it doubles as the pattern a kid's own
//   creation Book would copy: stand the creation, step it by hand (deterministic — its own clock is skipped), and swear
//    in plain sentences what happened.  The starter, Ghost/Play/Garden.g, is the creation sworn about.
//  A Book steps the garden ITSELF rather than waiting on the Workshop's heart: the heart only beats while the cave is
//   watching (a Book has no cave), and a Story step must never ride a wall-clock (CLAUDE.md).  Beat 5 swears that too.

IMPORT()
    import { kinds_declared } from "$lib/L/land_kinds"

WorkshopStaple(A,w):
    w oai %req:wrangle,eternal
        await &WorkshopStaple_drive,w,req
        req%ok = 1

async WorkshopStaple_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 6
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.WorkshopStaple_stand(w)
        if (n === 3) this.WorkshopStaple_grow(w)
        if (n === 4) this.WorkshopStaple_cycle(w)
        if (n === 5) this.WorkshopStaple_heart(w)
        if (n === 6) this.WorkshopStaple_list(w)
    }
    this.WorkshopStaple_witness(w)

// the garden's world, on this Run House
WorkshopStaple_gw(w):
    return this.o({ A: 'Garden' })[0]?.o({ w: 'Garden' })[0] ?? null

// one garden step, by hand: open the creation's own clock for exactly one step, then FREEZE it again.  The Run House ticks
//  every world it holds, Garden included, so a garden left on its own clock takes steps between beats — the first recording
//   caught exactly that (one stray step shifted every snapshot: a petal at step 7 the rules never grow).  Frozen (last = ∞),
//    Garden's own gate returns on every tick, and only these hand steps move it.
WorkshopStaple_step(gw):
    this.Garden_clock(gw).sc.last = '0'
    this.Garden(null, gw)
    this.Garden_clock(gw).sc.last = 'Infinity'

// what the garden holds, said plainly: Kind:name[petals] in order
WorkshopStaple_say(gw):
    let bits = []
    for (const p of gw.o()) {
        let mk = Object.keys(p.sc)[0]
        if (mk === 'self' || mk === 'see' || mk === 'req' || mk === 'Clock') continue
        let petals = p.o({ Petal: 1 }).length
        bits.push(mk + ':' + p.sc[mk] + (petals ? '[' + petals + ']' : ''))
    }
    return bits.join(' ')

// quiet: another Book's beat says its own desc (a step keeps the first it is told)
WorkshopStaple_stand(w, quiet):
    if (!quiet) {
        i %desc:'load the Workshop and the Garden — stand the garden on this run'
    }
    this.expecting(w, 'stand_wait', 20, async () => {
        let top = this.top_House()
        if (typeof top.verbs_Workshop !== 'function') {
            await top.Lies_ghost_set('Ghost/L/Workshop.g')
            await this.TheA_until(w, 'workshop_loaded', 12, () => typeof top.verbs_Workshop === 'function')
        }
        if (typeof top.Garden !== 'function') {
            await top.Lies_ghost_set('Ghost/Play/Garden.g')
            await this.TheA_until(w, 'garden_loaded', 12, () => typeof top.Garden === 'function')
        }
        let old = this.o({ A: 'Garden' })[0]
        if (old) this.drop(old)
        let gw = this.i({ A: 'Garden' }).i({ w: 'Garden' })
        this.Garden_clock(gw).sc.last = 'Infinity'
        w.c.stood = typeof this.Garden === 'function' && !!this.WorkshopStaple_gw(w) ? 1 : 0
    })

WorkshopStaple_grow(w):
    i %desc:'step the garden — a seed is planted then sprouts then flowers with five petals'
    let gw = this.WorkshopStaple_gw(w)
    if (!gw) return
    let seen = []
    // the rules, traced: planted at step 1, sprouts at 4 (SPROUT_AT 3), flowers at 7 (BLOOM_AT 3), a petal a step from 8 to
    //  12, drops a seed at 13 (age 6)
    for (let k = 1; k <= 13; k++) {
        this.WorkshopStaple_step(gw)
        if (k === 1 || k === 4 || k === 7 || k === 13) seen.push(this.WorkshopStaple_say(gw))
    }
    w.c.grow = seen
    w.i({ saw: 'garden', steps: '13', at: seen.join(' / ') })

WorkshopStaple_cycle(w):
    i %desc:'keep stepping — the flower drops a new seed and in its time wilts away'
    let gw = this.WorkshopStaple_gw(w)
    if (!gw) return
    // the rose wilts at age 14 (step 20); the tulip has flowered by 19 and grown its petals by 24
    for (let k = 14; k <= 24; k++) this.WorkshopStaple_step(gw)
    w.c.cycle = this.WorkshopStaple_say(gw)
    w.i({ saw: 'garden', steps: '24', now: w.c.cycle })

WorkshopStaple_heart(w):
    i %desc:'a creation nobody watches gets no heart — it stops itself'
    this.expecting(w, 'heart_wait', 10, async () => {
        let gw = this.WorkshopStaple_gw(w)
        if (!gw) return
        this.Workshop_heart('Garden', this, gw)
        let armed = gw.c.heart ? 1 : 0
        await new Promise(res => setTimeout(res, 900))
        w.c.heart_armed = armed
        w.c.heart_stopped = gw.c.heart ? 0 : 1
    })

WorkshopStaple_list(w):
    i %desc:'the Workshop lists its creations — the Garden among them'
    let r = this.Workshop_play(w, {})
    w.c.listed = (r.creations || []).map(c => c.name).join(' ')
    w.i({ saw: 'play', creations: w.c.listed })

WorkshopStaple_at(w, n):
    let run = this.c.run
    return (run?.c.step_n ?? 0) >= n

WorkshopStaple_witness(w):
    if (w.c.stood && this.WorkshopStaple_at(w, 2)) {
        this.story_swear(w, 'a creation is a ghost with one world — the Workshop loads it and stands its world')
    }
    let g = w.c.grow || []
    if (g[0] === 'Seed:rose 1' && this.WorkshopStaple_at(w, 3)) {
        this.story_swear(w, 'an empty garden plants its first seed')
    }
    if (g[1] === 'Sprout:rose 1' && g[2] === 'Flower:rose 1' && this.WorkshopStaple_at(w, 3)) {
        this.story_swear(w, 'a seed sprouts and a sprout flowers — the same plant by name')
    }
    if (String(g[3] || '').indexOf('Flower:rose 1[5]') === 0 && String(g[3] || '').indexOf('tulip 2') > 0 && this.WorkshopStaple_at(w, 3)) {
        this.story_swear(w, 'a flower grows five petals and drops a new seed')
    }
    if (w.c.cycle && String(w.c.cycle).indexOf('rose 1') < 0 && this.WorkshopStaple_at(w, 4)) {
        this.story_swear(w, 'a flower wilts away in its time and the garden goes on without it')
    }
    if (w.c.heart_armed && w.c.heart_stopped && this.WorkshopStaple_at(w, 5)) {
        this.story_swear(w, 'a creation gets a heart only while it is watched — unwatched it stops itself')
    }
    if (String(w.c.listed || '').split(' ').indexOf('Garden') >= 0 && this.WorkshopStaple_at(w, 6)) {
        this.story_swear(w, 'the Workshop lists its creations — the Garden among them')
    }

// ── Book: LandKinds — THE OBSERVER (LandPage.g THE OBSERVER, src/lib/L/land_kinds.ts; HackTe_todo §0 0b direction 1) ──────────────
//  The garden again, stepped by hand as WorkshopStaple does, with an observer beside it: A:Kinds_Garden / w:Kinds on this run, looking
//   after every step.  What it must come to know, by itself, from the world alone (and the code's word, off Atlas's map of Garden.g):
//    the kinds as they first appear · Petal only ever inside a Flower · Sprout and Flower made under no name a line spells (`next[kind]`)
//     · the most that stood at once surviving the wilt · nothing new learnt when the rows are read back from text (a reload).
LandKinds(A,w):
    w oai %req:wrangle,eternal
        await &LandKinds_drive,w,req
        req%ok = 1

async LandKinds_drive(w, req):
    let run = this.c.run
    if (run && run.sc && run.sc.mode === 'new') run.sc.total = 5
    let n = run?.c.step_n
    if (n != null && n !== req.c.did_step) {
        req.c.did_step = n
        if (n === 2) this.LandKinds_stand(w)
        if (n === 3) this.LandKinds_grow(w)
        if (n === 4) this.LandKinds_cycle(w)
        if (n === 5) this.LandKinds_reread(w)
    }
    this.LandKinds_witness(w)

LandKinds_kw(w):
    return this.o({ A: 'Kinds_Garden' })[0]?.o({ w: 'Kinds' })[0] ?? null

// beat 2 — the garden stood (WorkshopStaple's way), the observer beside it, and the code's word read: Garden.g mapped by Atlas into a
//  free C (reachable from nothing, so never snapped — ~100 map rows are not this Book's subject), its kinds kept on the observer's rows
LandKinds_stand(w):
    i %desc:'stand the garden and an observer beside it — the observer reads what Garden.g says it makes before anything is seen'
    this.WorkshopStaple_stand(w, 1)
    this.expecting(w, 'declare_wait', 20, async () => {
        let top = this.top_House()
        await this.TheA_until(w, 'garden_stood', 15, () => !!this.WorkshopStaple_gw(w))
        if (typeof top.Atlas_map_one !== 'function') {
            await top.Lies_ghost_set('Ghost/L/Atlas.g')
            await this.TheA_until(w, 'atlas_loaded', 12, () => typeof top.Atlas_map_one === 'function')
        }
        let doc = new TheC({ c: {}, sc: { Doc: 'Ghost/Play/Garden.g' } })
        let nav = top.Atlas_nav()
        if (nav) await top.Atlas_map_one(null, nav, doc)
        let map = doc.o({ Map: 1 })[0]
        w.c.declared = map ? kinds_declared(map.o({}).map((r) => r.sc)) : undefined
        let old = this.o({ A: 'Kinds_Garden' })[0]
        if (old) this.drop(old)
        let kw = this.Kinds_stand(this, 'Garden')
        this.Kinds_look(kw, this.WorkshopStaple_gw(w), w.c.declared)
        w.c.looked = 1
    })

// beat 3 — the garden's first thirteen steps, a look after each: planted, sprouted, flowered, five petals, a new seed
LandKinds_grow(w):
    i %desc:'step the garden thirteen times — the observer looks after every step and learns each kind as it first stands'
    let gw = this.WorkshopStaple_gw(w)
    let kw = this.LandKinds_kw(w)
    if (!gw || !kw) return
    let learnt = []
    for (let k = 1; k <= 13; k++) {
        this.WorkshopStaple_step(gw)
        for (const s of this.Kinds_look(kw, gw, w.c.declared)) learnt.push(k + ': ' + s)
    }
    w.c.grow_learnt = learnt
    w.i({ saw: 'learnt', steps: '13', at: learnt.join(' / ') })

// beat 4 — on to step 24: the rose wilts, the tulip flowers — nothing NEW of its kind, but the count now moves and the most stays
LandKinds_cycle(w):
    i %desc:'keep stepping to 24 — the rose wilts and the tulip flowers — the count now moves and the most ever stays'
    let gw = this.WorkshopStaple_gw(w)
    let kw = this.LandKinds_kw(w)
    if (!gw || !kw) return
    let learnt = []
    for (let k = 14; k <= 24; k++) {
        this.WorkshopStaple_step(gw)
        for (const s of this.Kinds_look(kw, gw, w.c.declared)) learnt.push(k + ': ' + s)
    }
    w.c.cycle_learnt = learnt
    w.i({ saw: 'learnt', steps: '24', at: learnt.join(' / ') || '(nothing new)' })

// beat 5 — forget the cache (as a reload does) and look again: the facts come back from the rows, and the same garden teaches nothing
LandKinds_reread(w):
    i %desc:'forget what the observer holds in memory and look again — the rows are the facts — nothing new is learnt'
    let gw = this.WorkshopStaple_gw(w)
    let kw = this.LandKinds_kw(w)
    if (!gw || !kw) return
    kw.c.facts = null
    w.c.reread_learnt = this.Kinds_look(kw, gw, w.c.declared)
    w.i({ saw: 'reread', learnt: '' + w.c.reread_learnt.length })

LandKinds_witness(w):
    let kw = this.LandKinds_kw(w)
    if (!kw) return
    let K = (name) => kw.o({ Kind: name })[0]
    if (w.c.looked && this.WorkshopStaple_at(w, 2) && w.c.declared && K('Seed')?.o({ Made: 1 }).length && !K('Seed').sc.since) {
        this.story_swear(w, 'the observer knows what the code makes before it is seen — Seed is made by name and not yet seen')
    }
    if (this.WorkshopStaple_at(w, 3) && K('Petal')?.sc.since && !K('Petal').sc.top && K('Petal').o({ Within: 'Flower' })[0]) {
        this.story_swear(w, 'a Petal is only ever found inside a Flower')
    }
    if (this.WorkshopStaple_at(w, 3) && K('Sprout')?.sc.since && !K('Sprout').o({ Made: 1 }).length && !K('Sprout').o({ Asked: 1 }).length) {
        this.story_swear(w, 'a Sprout is seen though no line of the code spells one — the observer catches what reading misses')
    }
    if (this.WorkshopStaple_at(w, 4) && w.c.cycle_learnt && K('Flower') && Number(K('Flower').sc.most) >= Number(K('Flower').sc.n || 0) && Number(K('Flower').sc.most) >= 1) {
        this.story_swear(w, 'the count of a kind now moves and the most that ever stood stays')
    }
    if (this.WorkshopStaple_at(w, 5) && w.c.reread_learnt && w.c.reread_learnt.length === 0) {
        this.story_swear(w, 'the rows are the facts — read back after a forgetting the same garden teaches nothing new')
    }

// LandSee — the gate for rung 2 of the hacker room, "see" (src/lib/L/land_see.ts; Wordland_todo §0): what each line DOES, read off
//  Atlas's %Map rows, and what a .g line BECOMES, read off its .go at the same offset from the method's def.
//  Hand-made texts, not the corpus — a ghost changing must not red this.  The .go below is shaped as the compiler writes one: a
//   header, each def gaining `{`, each method a `},` after.
import { describe, it, expect } from 'vitest'
import { land_see, see_compiled, see_heat, see_caught, kind_lines } from '../src/lib/L/land_see'

const G = [
    '// Fish.g — a pond',              // 1
    '',                                // 2
    'Fish(A, w):',                     // 3
    '    i %Fish:minnow',              // 4
    '    let n = 1',                   // 5
    '    req%ok = 1',                  // 6
    '',                                // 7
    '// …the second',                  // 8
    'async Fish_swim(w):',             // 9
    '    // a comment stays plain',    // 10
    '    oai %Ripple',                 // 11
    '    return w',                    // 12
].join('\n')
const GO = [
    '<script lang="ts">',
    '    // GENERATED',
    '    onMount(async () => {',
    '    await H.eatfunc({',
    'Fish(A, w) {',
    '    w.i({Fish: "minnow"})',
    '    let n = 1',
    '    req.sc.ok = 1',
    '',
    '},',
    'async Fish_swim(w) {',
    '    // a comment stays plain',
    '    w.oai({Ripple: 1})',
    '    return w',
    '},',
].join('\n')

describe('land_see', () => {
    it('a .g line becomes the .go line at its offset from the def — only where they differ', () => {
        const c = see_compiled(G, GO)
        expect(c).toEqual({ 4: 'w.i({Fish: "minnow"})', 6: 'req.sc.ok = 1', 11: 'w.oai({Ripple: 1})' })
    })
    it('a method the .go lacks says nothing rather than something wrong', () => {
        const c = see_compiled(G, GO.replace('async Fish_swim(w) {', '// gone'))
        expect(Object.keys(c)).toEqual(['4', '6'])
    })
    it('marks per line, most telling first, in words', () => {
        const s = land_see([
            { def: 1, method: 'Fish', kind: 'w', line: '3' },
            { mint: 1, mainkey: 'Fish', sugar: 1, line: '4' },
            { call: 1, method: 'Fish_swim', line: '4' },
            { proves: 1, sworn: 1, sentence: 'a minnow swims', line: '12' },
            { controlflow: 1, line: '5' },
            { region: 1, line: '2' },
        ], G, GO)
        expect(s.marks[3][0]).toMatchObject({ g: '▶', k: 'def' })
        expect(s.marks[3][0].say).toContain("world's think")
        expect(s.marks[4].map((x) => x.k)).toEqual(['mint', 'call'])
        expect(s.marks[4][0].say).toBe('makes a %Fish particle (the i/oai sugar)')
        expect(s.marks[12][0].say).toBe('swears: “a minnow swims”')
        expect(s.marks[2]).toBeUndefined()           // a region is not something a line does
        expect(s.count).toEqual({ def: 1, mint: 1, call: 1, proves: 1, controlflow: 1 })
        expect(Object.keys(s.compiled)).toEqual(['4', '6', '11'])
    })
    it('the same mark twice on a line is said once', () => {
        const s = land_see([{ probe: 1, mainkey: 'Ripple', line: '11' }, { probe: 1, mainkey: 'Ripple', line: '11' }])
        expect(s.marks[11]).toHaveLength(1)
        expect(s.compiled).toEqual({})
    })
})

describe('see_heat — the measured half', () => {
    const s = land_see([
        { def: 1, method: 'Fish', line: '3' },
        { call: 1, method: 'Fish_swim', via: 'Fish', line: '4' },
        { def: 1, method: 'Fish_swim', line: '9' },
        { call: 1, method: 'Fish_rest', via: 'Fish_swim', line: '11' },
    ])
    it('a def counts every run of its method; a call only its own caller → callee', () => {
        const h = see_heat(s.sites, [
            { from: 'Fish', to: 'Fish_swim', n: 5 },
            { from: 'Pond_think', to: 'Fish_swim', n: 2 },
            { from: null, to: 'Fish', n: 3 },
        ])
        expect(h).toEqual({ 3: 3, 4: 5, 9: 7 })     // line 11 never ran — absent, not 0
    })
    it('an empty tally says nothing ran', () => {
        expect(see_heat(s.sites, [])).toEqual({})
    })
})

describe('see_caught — a catch pinned to its def line', () => {
    const s = land_see([{ def: 1, method: 'Fish_swim', line: '9' }, { call: 1, method: 'Fish_swim', via: 'Fish', line: '4' }])
    it('the def line says kept of seen, and each occasion in words', () => {
        const c = see_caught(s.sites, [
            { fn: 'Fish_swim', when: 'w:Pond/Ripple', kept: 1, seen: 5, occ: [{ n: 1, chain: ['Fish', 'Pond_think'], matched: 'Ripple:big', step: '3' }] },
            { fn: 'Nowhere', kept: 0, seen: 0, occ: [] },
        ])
        expect(Object.keys(c)).toEqual(['9'])
        expect(c[9]).toMatchObject({ fn: 'Fish_swim', kept: 1, seen: 5, ended: false })
        expect(c[9].say).toContain('kept 1 of 5 calls')
        expect(c[9].say).toContain('#1 at step 3 — called by Fish ← Pond_think — matched Ripple:big')
    })
})

import { calls_graph, call_stems, call_segments, calls_touches, OUTSIDE } from '../src/lib/L/land_calls'
describe('calls_graph — declared and measured on one graph', () => {
    const rows = [
        { def: 1, method: 'Pond', line: '3' },
        { def: 1, method: 'Pond_step', line: '9' },
        { def: 1, method: 'e_Pond_fed', kind: 'e', line: '20' },
        { def: 1, method: 'Pond_rest', line: '30' },
        { call: 1, method: 'Pond_step', via: 'Pond', line: '5' },
        { call: 1, method: 'Pond_rest', via: 'Pond_step', line: '11' },
        { call: 1, method: 'top_House', via: 'Pond', line: '4' },          // not in this doc — no arrow
        { elvisto: 1, method: 'Pond_fed', via: 'Pond_step', line: '12' },
    ]
    it('declares every def and every call between them; an elvisto is a dashed arrow to its e_ handler', () => {
        const g = calls_graph(rows, [])
        expect(g.nodes.map((x) => x.id)).toEqual(['Pond', 'Pond_step', 'e_Pond_fed', 'Pond_rest'])
        expect(g.edges.map((e) => [e.id, e.n, e.later])).toEqual([['Pond>Pond_step', 0, false], ['Pond_step>Pond_rest', 0, false], ['Pond_step>e_Pond_fed', 0, true]])
    })
    it('measured calls thicken their arrows; a caller the tap cannot see is OUTSIDE', () => {
        const g = calls_graph(rows, [
            { from: null, to: 'Pond', n: 10 }, { from: 'Pond', to: 'Pond_step', n: 4 },
            { from: null, to: 'e_Pond_fed', n: 2 }, { from: 'Elsewhere_x', to: 'Pond_rest', n: 1 }, { from: 'Pond', to: 'top_House', n: 9 },
        ])
        expect(g.nodes.find((x) => x.id === 'Pond')?.ran).toBe(10)
        expect(g.nodes.find((x) => x.id === OUTSIDE)).toBeTruthy()
        const by = Object.fromEntries(g.edges.map((e) => [e.id, e.n]))
        expect(by['Pond>Pond_step']).toBe(4)
        expect(by[OUTSIDE + '>Pond']).toBe(10)
        expect(by[OUTSIDE + '>e_Pond_fed']).toBeUndefined()             // a call left for later by ONE method here is that method's…
        expect(by['Pond_step>e_Pond_fed']).toBe(2)                      // …so its arrivals ride the dashed arrow
        expect(by[OUTSIDE + '>Pond_rest']).toBe(1)
        expect(g.ran).toBe(17)                                          // top_House is not this doc's
    })
    it('a call left for later by two methods stays from outside — which one left it is not known', () => {
        const two = [...rows, { def: 1, method: 'Pond_other', line: '40' }, { elvisto: 1, method: 'Pond_fed', via: 'Pond_other', line: '41' }]
        const by = Object.fromEntries(calls_graph(two, [{ from: null, to: 'e_Pond_fed', n: 3 }]).edges.map((e) => [e.id, e.n]))
        expect(by[OUTSIDE + '>e_Pond_fed']).toBe(3)
        expect(by['Pond_step>e_Pond_fed']).toBe(0)
    })
})

describe('call_stems — the creation said once, as its glyph', () => {
    it('strips the doc stem and an event\'s e_, keeps a lone word whole', () => {
        const s = call_stems(['Ants', 'Ants_turn', 'e_Ants_fed', 'helper', OUTSIDE], 'Ghost/Play/Ants.g')
        expect(s.get('Ants_turn')).toEqual({ stem: 'Ants', glyph: '🐜', rest: 'turn', event: false })
        expect(s.get('e_Ants_fed')).toEqual({ stem: 'Ants', glyph: '🐜', rest: 'fed', event: true })
        expect(s.get('Ants')!.rest).toBe('think')
        expect(s.get('helper')).toEqual({ stem: '', glyph: '', rest: 'helper', event: false })
        expect(s.get(OUTSIDE)!.stem).toBe('')
    })
    it('a first word two methods share is a stem even off the doc', () => {
        const s = call_stems(['Atlas_nav', 'Atlas_map_one', 'Land_tell'], 'Ghost/L/LandPage.g')
        expect(s.get('Atlas_map_one')!.rest).toBe('map_one')
        expect(s.get('Land_tell')).toMatchObject({ stem: '', rest: 'Land_tell' })    // one Land_ alone, and the doc is LandPage: kept whole
    })
})

describe('kind_lines — the lines that name a kind of particle', () => {
    it('finds queries, mints, the sugar and a read of the key; not a word in a comment or a longer name', () => {
        const text = [
            '// every Ant in the colony',                   // 1 a comment
            '    for (const ant of w.o({ Ant: 1 })) {',     // 2 a query
            '    w.i({ Ant: name })',                        // 3 a mint
            '    w oai %Queen:Ma',                            // 4 the sugar
            '    let name = egg.sc.Egg',                      // 5 a read of the key
            '    w.o({ Anteater: 1 })',                       // 6 a longer name
            '    let x = { a: 1, Ant: 2 }',                   // 7 a later key
        ].join('\n')
        expect(kind_lines(text, ['Ant'])).toEqual({ 2: 'Ant', 3: 'Ant', 7: 'Ant' })
        expect(kind_lines(text, ['Queen', 'Egg'])).toEqual({ 4: 'Queen', 5: 'Egg' })
        expect(kind_lines(text, [])).toEqual({})
    })
})

describe('Cytoss — abdomens and the body\'s matter', () => {
    it('a stem is an abdomen; a next word two methods share is a segment; the rest is the leaf', () => {
        const ids = ['Land', 'Land_journey', 'Land_journey_mint', 'Land_journey_back', 'Land_say', 'e_Land_grounded', 'helper']
        const seg = call_segments(call_stems(ids, 'Ghost/L/LandPage.g'))
        expect(seg.get('Land_journey_mint')).toEqual({ abdomen: 'Land', segment: 'journey', leaf: 'mint' })
        expect(seg.get('Land_journey')).toEqual({ abdomen: 'Land', segment: 'journey', leaf: 'journey' })
        expect(seg.get('Land_say')).toEqual({ abdomen: 'Land', segment: '', leaf: 'say' })
        expect(seg.get('Land')).toEqual({ abdomen: 'Land', segment: '', leaf: 'think' })
        expect(seg.get('e_Land_grounded')).toEqual({ abdomen: 'Land', segment: '', leaf: 'grounded' })
        expect(seg.get('helper')).toEqual({ abdomen: '', segment: '', leaf: 'helper' })
    })
    it('a method that makes or asks after a kind touches it — a maker said once, unknown methods left out', () => {
        const rows = [
            { mint: 1, mainkey: 'Ant', via: 'Ants_born' },
            { probe: 1, mainkey: 'Scent', via: 'Ants_turn' },
            { probe: 1, mainkey: 'Ant', via: 'Ants_born' },
            { mint: 1, mainkey: 'Egg', via: 'elsewhere' },
            { call: 1, method: 'x', via: 'Ants_turn' },
        ]
        expect(calls_touches(rows, ['Ants_born', 'Ants_turn'])).toEqual([
            { from: 'Ants_born', to: 'Ant', how: 'mint' },
            { from: 'Ants_turn', to: 'Scent', how: 'probe' },
        ])
    })
})

import { pack } from '../src/lib/L/cytoss_world'
import { Places } from '../src/lib/O/ui/MushLevel.svelte'
import { Turns } from '../src/lib/L/cytoss_frames'
import { tilted, patch_put, patch_cables, patch_drop, reflect } from '../src/lib/L/cytoss_patch'
describe('CytossWorld — stillness and taking turns', () => {
    it('the potato: nothing overlaps; a body keeps its place; a ghost holds a place nobody else takes', () => {
        const items = [{ id: 'a', w: 200, h: 60 }, { id: 'b', w: 80, h: 40 }, { id: 'c', w: 120, h: 90 }, { id: 'd', w: 60, h: 30 }]
        const one = pack(items, new Map(), [], 20)
        const rs = [...one.values()]
        for (const r of rs) for (const q of rs) if (r !== q) expect(Math.abs(r.x - q.x) * 2 >= r.w + q.w + 40 || Math.abs(r.y - q.y) * 2 >= r.h + q.h + 40).toBe(true)
        const was = new Map([...one].map(([id, r]) => [id, { x: r.x, y: r.y }]))
        const two = pack(items, was, [], 20)
        for (const [id, r] of two) expect([r.x, r.y]).toEqual([was.get(id)!.x, was.get(id)!.y])
        const ghost = { ...one.get('a')! }
        const three = pack([{ id: 'e', w: 50, h: 20 }], new Map(), [ghost], 20)
        const e = three.get('e')!
        expect(Math.abs(e.x - ghost.x) * 2 >= e.w + ghost.w + 40 || Math.abs(e.y - ghost.y) * 2 >= e.h + ghost.h + 40).toBe(true)
    })
    it("across the wall: the data side's top is the code side's bottom, shrunk to the span", () => {
        const shape = [{ kind: 'Top', x: 0, y: 0, w: 100, h: 20 }, { kind: 'Low', x: 0, y: 200, w: 100, h: 20 }]
        const r = reflect(shape, 'down', { x1: 0, y1: 0, x2: 400, y2: 300 }, 50, 90)
        const top = r.find((x) => x.kind === 'Top')!, low = r.find((x) => x.kind === 'Low')!
        expect(top.y).toBeGreaterThan(low.y)
        expect(low.y).toBeGreaterThan(300)
        expect([top.w, top.x]).toEqual([50, 200])
    })
    it('a frame offered mid-animation waits politely, only the latest kept; hurry ends the animation and applies now', async () => {
        const ran: string[] = []
        let hurried = 0
        const t = new Turns(() => hurried++)
        t.offer(() => { ran.push('a'); return 40 })
        t.offer(() => { ran.push('b'); return 0 })
        t.offer(() => { ran.push('c'); return 0 })
        expect(ran).toEqual(['a'])
        expect(t.idle()).toBe(false)
        await new Promise((r) => setTimeout(r, 70))
        expect(ran).toEqual(['a', 'c'])
        t.offer(() => { ran.push('d'); return 1000 })
        t.offer(() => { ran.push('e'); return 0 }, 'hurry')
        expect([ran.slice(-2), hurried]).toEqual([['d', 'e'], 1])
        t.stop()
    })
    it('places: first-seen order; a gone one is a ghost in its place; a returner takes it back; past its time the place closes (it scrolls)', () => {
        const p = new Places<string>(1000), k = (x: string) => x
        const see = (xs: string[], t: number) => p.see(xs, k, t).map((e) => e.key + (e.ghost ? '~' : ''))
        expect(see(['1', '2', '3'], 0)).toEqual(['1', '2', '3'])
        expect(see(['2', '3', '4'], 100)).toEqual(['1~', '2', '3', '4'])
        expect(see(['1', '3', '4'], 200)).toEqual(['1', '2~', '3', '4'])
        expect(see(['3', '4', '5'], 400)).toEqual(['1~', '2~', '3', '4', '5'])
        expect(see(['3', '4', '5'], 1500)).toEqual(['3', '4', '5'])
        expect(p.haunted()).toBe(false)
    })

})
describe('cytoss_patch — tilted boxes and cables through the wall', () => {
    it('a box turned 90° swaps its sides; its corners stay in the -1..1 frame', () => {
        const t = tilted(100, 20, 90)
        expect([t.bw, t.bh]).toEqual([20, 100])
        for (const v of t.points.split(' ').map(Number)) expect(Math.abs(v)).toBeLessThanOrEqual(1.001)
    })
    it('a cable runs for a kind on both racks, each end inside its own pane', () => {
        const r = (left: number, right: number) => ({ left, top: 0, right, bottom: 100 } as DOMRect)
        patch_put('W', 'code', [{ kind: 'Ant', x: 50, y: 50 }, { kind: 'Egg', x: 60, y: 50 }, { kind: 'Far', x: 500, y: 50 }], r(0, 100))
        patch_put('W', 'data', [{ kind: 'Ant', x: 150, y: 40 }, { kind: 'Far', x: 160, y: 40 }], r(100, 200))
        expect(patch_cables().filter((c) => c.world === 'W').map((c) => c.kind)).toEqual(['Ant'])
        patch_drop('W', 'data')
        expect(patch_cables().filter((c) => c.world === 'W')).toEqual([])
    })
})

import { Foam } from '../src/lib/L/cytoss_world'
import { poly_area } from '../src/lib/O/vyto_geometry'
describe('Foam — the cell layout fills the pane, each cell its share, and then holds still', () => {
    const items = [{ id: 'a', area: 1 }, { id: 'b', area: 2 }, { id: 'c', area: 3 }, { id: 'd', area: 4 }]
    it('converges to the areas over the whole pane', () => {
        const f = new Foam(); f.size(400, 300)
        for (let k = 0; k < 60; k++) f.relax(items, 4, 0)
        const total = [...f.polys.values()].reduce((a, p) => a + poly_area(p), 0)
        expect(total).toBeGreaterThan(400 * 300 * 0.98)
        const share = (id: string) => poly_area(f.polys.get(id)!) / (400 * 300)
        for (const it of items) expect(Math.abs(share(it.id) - it.area / 10)).toBeLessThan(0.03)
    })
    it('settled, it stays put; a newcomer only nudges it', () => {
        const f = new Foam(); f.size(400, 300)
        for (let k = 0; k < 60; k++) f.relax(items, 4, 0)
        expect(f.relax(items, 4, 0).moved).toBeLessThan(0.5)
        const before = new Map([...f.seeds].map(([k, s]) => [k, { ...s }]))
        f.relax([...items, { id: 'e', area: 1 }], 1, 0)
        for (const [k, s] of before) expect(Math.hypot(f.seeds.get(k)!.x - s.x, f.seeds.get(k)!.y - s.y)).toBeLessThan(60)
    })
})

import { grow_pack } from '../src/lib/L/cytoss_world'
describe('grow_pack — the big one first, the rest stacked beside it', () => {
    const items = [{ id: 'house', w: 380, h: 270 }, { id: 'town', w: 380, h: 50 }, { id: 'dog', w: 180, h: 30 }, { id: 'office', w: 300, h: 80 }, { id: 'postie', w: 360, h: 70 }]
    it('places every box without overlap, House at the corner, the others beside it on a wide pane', () => {
        const { at, w, h } = grow_pack(items, 3, 16)
        expect(at.size).toBe(items.length)
        expect(at.get('house')).toEqual({ x: 0, y: 0 })
        const R = items.map((i) => ({ ...i, ...at.get(i.id)! }))
        for (const a of R) for (const b of R) if (a !== b) expect(a.x + a.w <= b.x || b.x + b.w <= a.x || a.y + a.h <= b.y || b.y + b.h <= a.y).toBe(true)
        expect(w).toBeGreaterThan(h)
        expect(R.filter((r) => r.id !== 'house').some((r) => r.x >= 380)).toBe(true)
    })
})

import { keep_pack } from '../src/lib/L/cytoss_world'
describe('keep_pack — the last stack carried on while it holds', () => {
    const items = [{ id: 'house', w: 380, h: 270 }, { id: 'town', w: 380, h: 50 }, { id: 'dog', w: 180, h: 30 }, { id: 'office', w: 300, h: 80 }]
    const fit = (w: number, h: number) => Math.min(1200 / w, 400 / h)
    const first = grow_pack(items, 3, 16)
    it('a card growing a little moves nobody', () => {
        const k = keep_pack(first.at, items.map((i) => i.id === 'dog' ? { ...i, h: 40 } : i), fit, 16)
        for (const i of items) expect(k.at.get(i.id)).toEqual(first.at.get(i.id))
    })
    it('a newcomer takes a free corner and the rest stay', () => {
        const k = keep_pack(first.at, [...items, { id: 'postie', w: 200, h: 40 }], fit, 16)
        for (const i of items) expect(k.at.get(i.id)).toEqual(first.at.get(i.id))
        const p = k.at.get('postie')!
        for (const i of items) { const a = k.at.get(i.id)!; expect(p.x >= a.x + i.w + 16 || a.x >= p.x + 200 + 16 || p.y >= a.y + i.h + 16 || a.y >= p.y + 40 + 16).toBe(true) }
    })
    it('a grown card keeps its place and only the smaller cards it ran into hop', () => {
        const grown = items.map((i) => i.id === 'house' ? { ...i, w: 600 } : i)
        const k = keep_pack(first.at, grown, fit, 16)
        expect(k.at.get('house')).toEqual(first.at.get('house'))
        const R = grown.map((i) => ({ ...i, ...k.at.get(i.id)! }))
        for (const a of R) for (const b of R) if (a !== b) expect(a.x + a.w <= b.x || b.x + b.w <= a.x || a.y + a.h <= b.y || b.y + b.h <= a.y).toBe(true)
        // the biggest of the others (town) is never the one that hops while a smaller one is in the way
        const dog = keep_pack(first.at, items.map((i) => i.id === 'dog' ? { ...i, w: 420 } : i), fit, 16)
        for (const id of ['house', 'town']) expect(dog.at.get(id)).toEqual(first.at.get(id))
    })
})

import { strip_tiles } from '../src/lib/L/cytoss_world'
describe('strip_tiles — the cell IS the card', () => {
    const items = [{ id: 'house', a: 400 * 300 }, { id: 'town', a: 400 * 60 }, { id: 'office', a: 300 * 80 }, { id: 'postie', a: 360 * 70 }, { id: 'dog', a: 180 * 30 }]
    it('fills the frame exactly, no overlaps, each tile its share, in order', () => {
        const { rects } = strip_tiles(items, 1300, 420, 2.5)
        const S = items.reduce((t, i) => t + i.a, 0)
        let area = 0
        for (const i of items) { const r = rects.get(i.id)!; area += r.w * r.h; expect(r.w * r.h / (1300 * 420)).toBeCloseTo(i.a / S, 5) }
        expect(area).toBeCloseTo(1300 * 420, 3)
        const R = [...rects.values()]
        for (const a of R) for (const b of R) if (a !== b) expect(a.x + a.w <= b.x + 1e-6 || b.x + b.w <= a.x + 1e-6 || a.y + a.h <= b.y + 1e-6 || b.y + b.h <= a.y + 1e-6).toBe(true)
        expect(rects.get('house')).toMatchObject({ x: 0, y: 0 })
    })
    it('keeps who sits beside whom when a card grows a little', () => {
        const a = strip_tiles(items, 1300, 420, 2.5)
        const b = strip_tiles(items.map((i) => i.id === 'office' ? { ...i, a: i.a * 1.3 } : i), 1300, 420, 2.5, a.starts)
        expect(b.starts).toEqual(a.starts)
    })
})

import { kinds_census, kinds_declared, kinds_fold, facts_new, kinds_seen, kinds_unseen, kinds_undeclared, value_type, as_said, world_for } from '../src/lib/L/land_kinds'
// a plain stand-in for a C: sc + o({}) over its children
const row = (sc: Record<string, any>, kids: any[] = []) => ({ sc, o: () => kids })
const garden = (rows: any[]) => row({ w: 'Garden' }, rows)

describe('land_kinds — the observer', () => {
    it('says what a value is in a word', () => {
        expect([value_type('3'), value_type(4), value_type('rose'), value_type('rose 1'), value_type(1), value_type('')])
            .toEqual(['num', 'num', 'word', 'text', 'flag', 'empty'])
    })
    it('one look: counts each kind, where it stood, what it carried — machinery left out', () => {
        const now = kinds_census(garden([
            row({ Clock: 1, beat: '3', dontSnap: 1 }),
            row({ Flower: 'rose 1', age: '4' }, [row({ Petal: '1' }), row({ Petal: '2' })]),
            row({ Seed: 'lily 2', age: '0' }),
            row({ TheASeem: 'rows' }),
        ]))
        expect([...now.keys()]).toEqual(['Clock', 'Flower', 'Petal', 'Seed'])
        const p = now.get('Petal')!
        expect([p.n, p.top, [...p.within], [...p.as]]).toEqual([2, false, ['Flower'], ['num']])
        expect(now.get('Flower')!.keys.get('age')).toEqual({ as: new Set(['num']), eg: '4' })
        expect(now.get('Clock')!.keys.get('dontSnap')!.as).toEqual(new Set(['flag']))
    })
    it('the code speaks of what it makes and asks after', () => {
        const d = kinds_declared([
            { mint: 1, mainkey: 'Seed', via: 'Garden_grow' },
            { mint: 1, mainkey: 'Seed', via: 'Garden_bloom' },
            { probe: 1, mainkey: 'Paused', via: 'Garden' },
            { mint: 1, mainkey: 'TheAWas', via: 'x' },
            { call: 1, method: 'y', via: 'Garden' },
        ])
        expect([...d.keys()]).toEqual(['Seed', 'Paused'])
        expect([...d.get('Seed')!.made]).toEqual(['Garden_grow', 'Garden_bloom'])
    })
    it('folds look by look — facts only grow, only the count now moves, each new fact said once', () => {
        const f = facts_new()
        const decl = kinds_declared([{ mint: 1, mainkey: 'Seed', via: 'Garden_grow' }, { probe: 1, mainkey: 'Paused', via: 'Garden' }])
        expect(kinds_fold(f, kinds_census(garden([row({ Seed: 'rose 1', age: '0' })])), decl))
            .toEqual(['the code speaks of Seed', 'the code speaks of Paused', 'Seed seen'])
        // the seed became a sprout (a kind no line spells), and the sprout a flower with a petal
        expect(kinds_fold(f, kinds_census(garden([row({ Sprout: 'rose 1', age: '0' })])), decl)).toEqual(['Sprout seen'])
        expect(kinds_fold(f, kinds_census(garden([row({ Flower: 'rose 1', age: '0' }, [row({ Petal: '1' })])])), decl))
            .toEqual(['Flower seen', 'Petal seen', 'Petal found inside Flower'])
        expect(kinds_fold(f, kinds_census(garden([row({ Flower: 'rose 1', age: '1', wilting: 1 }, [row({ Petal: '1' }), row({ Petal: '2' })])])), decl))
            .toEqual(['Flower carries wilting'])
        const seed = f.kinds.get('Seed')!
        expect([seed.n, seed.most, seed.since, seed.top]).toEqual([0, 1, 1, true])
        expect([f.kinds.get('Petal')!.n, f.kinds.get('Petal')!.most, [...f.kinds.get('Petal')!.within]]).toEqual([2, 2, ['Flower']])
        expect(kinds_seen(f)).toEqual(['Seed', 'Sprout', 'Flower', 'Petal'])
        expect(kinds_unseen(f)).toEqual(['Paused'])
        expect(kinds_undeclared(f)).toEqual(['Sprout', 'Flower', 'Petal'])
        // the same look again learns nothing
        expect(kinds_fold(f, kinds_census(garden([row({ Flower: 'rose 1', age: '1', wilting: 1 }, [row({ Petal: '1' }), row({ Petal: '2' })])])), decl)).toEqual([])
    })
    it('says a set of types as one word', () => {
        expect(as_said(new Set(['word', 'num']))).toBe('num|word')
        expect(as_said(new Set(['empty', 'num']))).toBe('num')
        expect(as_said(new Set(['empty']))).toBe('empty')
    })
    it('maps a doc to the world it keeps — by what it makes, the basename only to break a tie', () => {
        const worlds = [
            { name: 'Land', kinds: ['Pane', 'Step', 'Census'] },
            { name: 'Atlas', kinds: ['Doc'] },
            { name: 'Ants', kinds: ['Ant', 'Scent'] },
        ]
        expect(world_for(['Pane', 'Step', 'Back'], worlds, 'LandPage')).toBe('Land')
        expect(world_for([], worlds, 'Ants')).toBe('Ants')
        expect(world_for(['Ant'], worlds, 'Ants')).toBe('Ants')
        expect(world_for([], worlds, 'Nowhere')).toBe(null)
    })
})

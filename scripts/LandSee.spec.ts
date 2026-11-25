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

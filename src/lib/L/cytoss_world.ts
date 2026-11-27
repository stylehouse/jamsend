// cytoss_world — where CytossWorld's bodies stand: the potato (pack).  Pure.  The bodies' ORDER and their ghosts are MushLevel's Places
//  (one keeper for bodies and the rows inside them alike — owner 2026-11-25: "one technique ... all the way down"); the first cut's
//   per-particle items and Slots went when the data graph became Stuffmush inlaid.

// THE POTATO (owner 2026-11-25: "not have the MainKeys listed in a straight row, but a constellation whose shape can be reflected across the
//  divide... the larger datatypes in terms of datagraph screen real estate can be reflected as such").  Bodies of any size packed round the
//   middle, each where it was if it still fits there, else at the nearest free place on a sunflower spiral out from there — so a body
//    stays put while others come and go, and a new one settles on the rim.  With `pull` (CytossWorld passes it only on a frame where a
//     ghost's place closed) each first tries a step toward the middle, so the cluster closes over the hole instead of jumping.  `fixed` rects are obstacles — the GHOSTS of bodies gone, holding their
//      place so a returner comes back to the same spot.  `aspect` stretches the spiral (>1 wider) to suit the pane.
import { power_cells, poly_area, poly_centroid, type Pt } from '../O/vyto_geometry'
export type Rect = { x: number, y: number, w: number, h: number }
export const ORBIT_ANGLE = Math.PI * (3 - Math.sqrt(5))
const overlaps = (a: Rect, b: Rect, gap: number) => Math.abs(a.x - b.x) * 2 < a.w + b.w + 2 * gap && Math.abs(a.y - b.y) * 2 < a.h + b.h + 2 * gap
export function pack(items: { id: string, w: number, h: number }[], was: Map<string, { x: number, y: number }>, fixed: Rect[] = [], gap = 24, aspect = 1, pull = 0): Map<string, Rect> {
    const placed: Rect[] = [...fixed], out = new Map<string, Rect>()
    const free = (r: Rect) => !placed.some((p) => overlaps(r, p, gap))
    for (const it of items) {
        const home = was.get(it.id)
        let got: Rect | null = null
        if (home) {
            const nearer = { x: home.x * (1 - pull), y: home.y * (1 - pull), w: it.w, h: it.h }
            if (pull && free(nearer)) got = nearer
            else if (free({ ...home, w: it.w, h: it.h })) got = { ...home, w: it.w, h: it.h }
        }
        const c = home ?? { x: 0, y: 0 }
        // the spiral strides wider than tall for a wide body (a card is a line of words) — else every wide card clears its neighbours
        //  soonest by stepping DOWN, and the potato stands as a tower in a wide pane
        //  — but only by the root of its shape: by all of it, a pane of wide cards in a TALL pane spread sideways off both edges while the
        //   top stood empty (filmed 2026-11-26, 2-up in a row)
        const kx = aspect * Math.sqrt(Math.min(4, Math.max(1, it.w / Math.max(1, it.h))))
        for (let i = 1; !got && i < 4000; i++) {
            const a = i * ORBIT_ANGLE, d = 9 * Math.sqrt(i)
            const r = { x: c.x + Math.cos(a) * d * kx, y: c.y + Math.sin(a) * d, w: it.w, h: it.h }
            if (free(r)) got = r
        }
        got ??= { x: c.x, y: c.y, w: it.w, h: it.h }
        placed.push(got)
        out.set(it.id, got)
    }
    return out
}

// FOAM — the CELL layout (owner 2026-11-26: "the cell layout needs to totally replace the current layout algorithm (unrelated cytoscape
//  nodes with inlays?) to take up the whole space").  A Voronoi TREEMAP: the pane is cut into one cell per body, each cell's area its
//   share of the room (by its card's size), by a power diagram (vyto_geometry power_cells) whose seeds and weights are RELAXED a few
//    steps per frame — each seed moves to its cell's centroid (Lloyd), each weight scales by how far its area is from its target.  The
//     seeds persist, so the foam settles and then holds still; a body arriving, leaving or growing only nudges it.  A newcomer is seeded
//      in the biggest cell (beside its centroid, toward the middle), a gone one's target shrinks as it fades — its cell closes as the
//       neighbours take the room, which is how a ghost reads here.
export type Seed = { x: number, y: number, r: number }
export type FoamItem = { id: string, area: number }
export class Foam {
    seeds = new Map<string, Seed>()
    polys = new Map<string, Pt[]>()
    W = 0
    H = 0
    // fit the seeds to a new pane size, proportionally
    size(W: number, H: number) {
        if (this.W && this.H && (W !== this.W || H !== this.H)) {
            const kx = W / this.W, ky = H / this.H, kr = Math.sqrt(kx * ky)
            for (const s of this.seeds.values()) { s.x *= kx; s.y *= ky; s.r *= kr }
            for (const [id, p] of this.polys) this.polys.set(id, p.map((q) => ({ x: q.x * kx, y: q.y * ky })))
        }
        this.W = W; this.H = H
    }
    // relax `iters` steps toward the items' areas (any units — shares of the pane).  Returns how far the seeds moved at most, and the area error
    relax(items: FoamItem[], iters = 4, gap = 3): { moved: number, err: number } {
        const { W, H } = this
        if (!W || !H || !items.length) { this.seeds.clear(); this.polys.clear(); return { moved: 0, err: 0 } }
        const ids = new Set(items.map((i) => i.id))
        for (const id of [...this.seeds.keys()]) if (!ids.has(id)) { this.seeds.delete(id); this.polys.delete(id) }
        const sum = items.reduce((a, i) => a + Math.max(1e-6, i.area), 0)
        const target = new Map(items.map((i) => [i.id, (W * H * Math.max(1e-6, i.area)) / sum]))
        // newcomers: in the biggest cell, a step from its centroid toward the middle (the first one: the middle)
        for (const it of items) {
            if (this.seeds.has(it.id)) continue
            let best: Pt[] | null = null, ba = 0
            for (const p of this.polys.values()) { const a = poly_area(p); if (a > ba) { ba = a; best = p } }
            const c = best ? poly_centroid(best) : { x: W / 2, y: H / 2 }
            // several arriving at once spread on the golden angle (a hash of their names put a,b,c,d a tenth of a pixel apart)
            const n = this.seeds.size, d = 12 + 8 * Math.sqrt(n)
            this.seeds.set(it.id, { x: c.x + d * Math.cos(n * ORBIT_ANGLE), y: c.y + d * Math.sin(n * ORBIT_ANGLE), r: 1 })
        }
        const frame: Pt[] = [{ x: 0, y: 0 }, { x: W, y: 0 }, { x: W, y: H }, { x: 0, y: H }]
        const order = items.map((i) => i.id)
        let moved = 0, err = 0
        for (let k = 0; k < iters; k++) {
            const ss = order.map((id) => this.seeds.get(id)!)
            const polys = power_cells(frame, ss, ss.map((s) => s.r), 0)
            moved = 0; err = 0
            ss.forEach((s, i) => {
                const p = polys[i], T = target.get(order[i])!
                if (!p) {
                    // crowded out: shrink its weight, step toward the middle
                    s.r *= 0.5; s.x += (W / 2 - s.x) * 0.1; s.y += (H / 2 - s.y) * 0.1; moved = Math.max(moved, 5); err += T
                    return
                }
                const A = Math.max(1, poly_area(p)), c = poly_centroid(p)
                moved = Math.max(moved, Math.hypot(c.x - s.x, c.y - s.y))
                s.x = c.x; s.y = c.y
                s.r = Math.max(1, s.r * Math.pow(T / A, 0.35))
                err += Math.abs(A - T)
            })
            // a weight never reaches past its nearest neighbour (or that neighbour's cell vanishes)
            ss.forEach((s, i) => {
                let near = Infinity
                ss.forEach((o, j) => { if (j !== i) near = Math.min(near, Math.hypot(o.x - s.x, o.y - s.y)) })
                if (near < Infinity) s.r = Math.min(s.r, 0.9 * near)
            })
        }
        const ss = order.map((id) => this.seeds.get(id)!)
        power_cells(frame, ss, ss.map((s) => s.r), gap).forEach((p, i) => { if (p) this.polys.set(order[i], p); else this.polys.delete(order[i]) })
        return { moved, err: err / (W * H) }
    }
}

// STACK — the growing packer (owner 2026-11-26: "cells|boxes|stack, where we might learn %House is the size of all the others and they can
//  be stacked beside it. classic algorithm right?").  It is: the binary-tree bin packer that grows its own bin (Jake Gordon's, after the
//   sprite-sheet packers) — biggest first; each box takes the first free space that fits (a used space splits into the room to its right
//    and the room below), and when none fits the bin grows right or down, whichever keeps it nearer the pane's ASPECT.  So the big one
//     stands first and the rest stack beside it, then below.  Pure: rects in, places out (top-left corners), and the bin's size.
type Room = { x: number, y: number, w: number, h: number, used?: boolean, right?: Room, down?: Room }
export function grow_pack(items: { id: string, w: number, h: number }[], aspect = 1, gap = 16): { at: Map<string, { x: number, y: number }>, w: number, h: number } {
    const at = new Map<string, { x: number, y: number }>()
    if (!items.length) return { at, w: 0, h: 0 }
    const bs = items.map((i) => ({ id: i.id, w: i.w + gap, h: i.h + gap }))
        .sort((a, b) => Math.max(b.w, b.h) - Math.max(a.w, a.h) || b.w * b.h - a.w * a.h || (a.id < b.id ? -1 : 1))
    let root: Room = { x: 0, y: 0, w: bs[0].w, h: bs[0].h }
    const find = (r: Room, w: number, h: number): Room | null =>
        r.used ? find(r.right!, w, h) || find(r.down!, w, h) : w <= r.w && h <= r.h ? r : null
    const split = (r: Room, w: number, h: number) => {
        r.used = true
        r.down = { x: r.x, y: r.y + h, w: r.w, h: r.h - h }
        r.right = { x: r.x + w, y: r.y, w: r.w - w, h }
        return r
    }
    const grow_right = (w: number, h: number) => {
        root = { used: true, x: 0, y: 0, w: root.w + w, h: root.h, down: root, right: { x: root.w, y: 0, w, h: root.h } }
        const n = find(root, w, h)
        return n ? split(n, w, h) : null
    }
    const grow_down = (w: number, h: number) => {
        root = { used: true, x: 0, y: 0, w: root.w, h: root.h + h, right: root, down: { x: 0, y: root.h, w: root.w, h } }
        const n = find(root, w, h)
        return n ? split(n, w, h) : null
    }
    for (const b of bs) {
        let n = find(root, b.w, b.h)
        if (n) n = split(n, b.w, b.h)
        else {
            const can_down = b.w <= root.w, can_right = b.h <= root.h
            // toward the pane's shape: grow right while the bin is narrower than the pane's aspect would have it
            const want_right = can_right && root.h * aspect >= root.w + b.w
            const want_down = can_down && root.w >= (root.h + b.h) * aspect
            n = want_right ? grow_right(b.w, b.h) : want_down ? grow_down(b.w, b.h) : can_right ? grow_right(b.w, b.h) : can_down ? grow_down(b.w, b.h)
                // too big both ways: widen to it first
                : (root = { used: true, x: 0, y: 0, w: Math.max(root.w, b.w), h: root.h, down: root, right: { x: root.w, y: 0, w: Math.max(0, b.w - root.w), h: root.h } }, grow_down(b.w, b.h))
        }
        if (n) at.set(b.id, { x: n.x, y: n.y })
    }
    return { at, w: root.w - gap, h: root.h - gap }
}

// KEEP A PACK — the last arrangement carried on while it still holds (owner 2026-11-26: the stack "breaks into three stack a bit prematurely
//  can we buffer that").  Every item keeps its old top-left, the biggest first; a changed size is fine while it overlaps nothing; one that
//   now would (it, or a bigger neighbour, grew) hops — like a newcomer it takes the free corner (right of, or below, something standing)
//    that leaves the bin zooming biggest; a gone one leaves its hole.  So a card growing moves at most the smaller cards it ran into, never
//     the whole stack.  `fit` scores a bin (w, h) as the zoom it would get; the caller still repacks when a fresh pack beats it well.
export function keep_pack(prev: Map<string, { x: number, y: number }>, items: { id: string, w: number, h: number }[], fit: (w: number, h: number) => number, gap = 16) {
    const put: { id: string, x: number, y: number, w: number, h: number }[] = []
    const clear = (r: { x: number, y: number, w: number, h: number }) =>
        put.every((q) => r.x >= q.x + q.w + gap || q.x >= r.x + r.w + gap || r.y >= q.y + q.h + gap || q.y >= r.y + r.h + gap)
    const bin = () => ({ w: Math.max(0, ...put.map((q) => q.x + q.w)), h: Math.max(0, ...put.map((q) => q.y + q.h)) })
    const fresh: typeof items = []
    for (const i of [...items].sort((a, b) => b.w * b.h - a.w * a.h || (a.id < b.id ? -1 : 1))) {
        const p = prev.get(i.id)
        const r = p && { id: i.id, x: p.x, y: p.y, w: i.w, h: i.h }
        if (r && clear(r)) put.push(r); else fresh.push(i)
    }
    for (const i of fresh) {
        let best: (typeof put)[number] | null = null, score = -1
        const xs = [0, ...put.map((q) => q.x + q.w + gap)], ys = [0, ...put.map((q) => q.y + q.h + gap)]
        for (const x of xs) for (const y of ys) {
            const r = { id: i.id, x, y, w: i.w, h: i.h }
            if (!clear(r)) continue
            put.push(r); const b = bin(); put.pop()
            const s = fit(b.w, b.h) - (x + y) * 1e-6
            if (s > score) { score = s; best = r }
        }
        if (!best) best = { id: i.id, x: Math.max(0, ...put.map((q) => q.x + q.w + gap)), y: 0, w: i.w, h: i.h }
        put.push(best)
    }
    // pulled back to 0,0 when the left|top items left
    const x0 = Math.min(...put.map((q) => q.x)), y0 = Math.min(...put.map((q) => q.y))
    const at = new Map(put.map((q) => [q.id, { x: q.x - x0, y: q.y - y0 }]))
    const b = bin()
    return { at, w: b.w - x0, h: b.h - y0 }
}

// TILES — an ORDERED STRIP TREEMAP: the frame cut into strips across its long side (columns in a wide frame, rows in a tall one), each item a
//  tile of its area's share, in the given order (first come, first tile — Places), so a tile's neighbours are always the same neighbours.
//   The cut is the BEST one (each tile near `aspect`, w/h — cards are wide text): every way to break the order into strips weighed, the
//    one whose worst tile is least (a greedy cut left a sliver of a last strip, its cards unreadably small).  The cell
//    IS the card: no gap between what is drawn and what it holds.  `prev` (the strips' first ids, from the last call) is KEPT while its
//     worst tile is within SWITCH of a fresh cut's — a card growing a row changes the tiles' sizes, not who sits beside whom.
export type Tile = { x: number, y: number, w: number, h: number }
export function strip_tiles(items: { id: string, a: number }[], W: number, H: number, aspect = 2.5, prev: string[] = [], SWITCH = 1.3) {
    const rects = new Map<string, Tile>()
    if (!items.length || W <= 0 || H <= 0) return { rects, starts: [] as string[], worst: 1 }
    const cols = W >= H                                  // strips are columns in a wide frame
    const L = cols ? H : W, S = items.reduce((t, i) => t + Math.max(1, i.a), 0), k = (W * H) / S
    // a tile's badness: how far from the aspect it wants (either way)
    const bad = (run: typeof items) => {
        const sum = run.reduce((t, i) => t + Math.max(1, i.a) * k, 0), thick = sum / L
        let worst = 1
        for (const i of run) {
            const len = (Math.max(1, i.a) * k) / thick, r = cols ? thick / len : len / thick
            worst = Math.max(worst, r / aspect, aspect / r)
        }
        return worst
    }
    const cut = (starts: Set<string>) => {
        const runs: (typeof items)[] = []
        for (const i of items) { if (!runs.length || starts.has(i.id)) runs.push([]); runs[runs.length - 1].push(i) }
        return runs
    }
    // the best cut: best[j] = the least worst-tile for items[0..j), over where its last strip begins (n is a screenful of bodies)
    const n = items.length, best = new Array(n + 1).fill(Infinity), from = new Array(n + 1).fill(0)
    best[0] = 1
    for (let j = 1; j <= n; j++) for (let i = 0; i < j; i++) {
        const w = Math.max(best[i], bad(items.slice(i, j)))
        if (w < best[j] - 1e-9) { best[j] = w; from[j] = i }
    }
    const fresh: (typeof items)[] = []
    for (let j = n; j > 0; j = from[j]) fresh.unshift(items.slice(from[j], j))
    const worst_of = (runs: (typeof items)[]) => Math.max(...runs.map(bad))
    let runs = fresh
    if (prev.length) {
        const kept = cut(new Set(prev))
        if (worst_of(kept) <= worst_of(fresh) * SWITCH) runs = kept
    }
    let at = 0
    for (const run of runs) {
        const sum = run.reduce((t, i) => t + Math.max(1, i.a) * k, 0), thick = sum / L
        let along = 0
        for (const i of run) {
            const len = (Math.max(1, i.a) * k) / thick
            rects.set(i.id, cols ? { x: at, y: along, w: thick, h: len } : { x: along, y: at, w: len, h: thick })
            along += len
        }
        at += thick
    }
    return { rects, starts: runs.map((r) => r[0].id), worst: worst_of(runs) }
}

// cytoss_patch — THROUGH THE WALL: the code graph and the data graph sense each other (owner 2026-11-25: "the code graph knows what data is
//  hooked up where, which goes down to a patch panel like it does there now, which leads 'through the wall' of this 2-up pane layout across
//   to the data graph").  Each side keeps a RACK — one jack per kind of particle, tilted -30° (the code's methods lean +30°) — and says
//    where its jacks are on the screen, here, every frame it draws; the land page's overlay (LandFace) reads both racks and runs one cable
//     per kind from the code side's jack to the data side's.  Screen positions only — looks, never state; a side that stops saying goes stale.

export type Jack = { kind: string, x: number, y: number }
export type Side = { jacks: Jack[], rect: { left: number, top: number, right: number, bottom: number }, at: number }
const sides = new Map<string, { code?: Side, data?: Side }>()

export function patch_put(world: string, side: 'code' | 'data', jacks: Jack[], rect: DOMRect) {
    if (!world) return
    const s = sides.get(world) ?? {}
    s[side] = { jacks, rect: { left: rect.left, top: rect.top, right: rect.right, bottom: rect.bottom }, at: performance.now() }
    sides.set(world, s)
}
export function patch_drop(world: string, side: 'code' | 'data') { const s = sides.get(world); if (s) delete s[side] }
// the other side's pane, if it is saying where it is — so a rack can face it
export function patch_other(world: string, side: 'code' | 'data'): Side | null {
    const o = sides.get(world)?.[side === 'code' ? 'data' : 'code']
    return o && performance.now() - o.at < 2000 ? o : null
}
// every cable to draw now: both sides fresh, the kind on both racks, each end inside its own pane
export type Cable = { world: string, kind: string, a: Jack, b: Jack }
export function patch_cables(): Cable[] {
    const now = performance.now(), out: Cable[] = []
    const inside = (j: Jack, r: Side['rect']) => j.x >= r.left && j.x <= r.right && j.y >= r.top && j.y <= r.bottom
    for (const [world, s] of sides) {
        if (!s.code || !s.data || now - s.code.at > 2000 || now - s.data.at > 2000) continue
        for (const a of s.code.jacks) {
            const b = s.data.jacks.find((x) => x.kind === a.kind)
            if (b && inside(a, s.code.rect) && inside(b, s.data.rect)) out.push({ world, kind: a.kind, a, b })
        }
    }
    return out
}

// one hue per kind, the same on both sides and on the cable: the name hashed, spread by the golden angle
export const kind_hue = (k: string) => { let h = 0; for (const c of k) h = (h * 31 + c.charCodeAt(0)) >>> 0; return Math.round((h % 97) * 137.508) % 360 }

// A TILTED BOX as a cytoscape polygon: a w×h rectangle turned `deg` (clockwise on screen) fills a box of bw×bh; its corners, in that box's
//  -1..1 frame, are the node's `shape-polygon-points` — so an arrow ends on the tilted edge, and the layout spaces the box it needs
export function tilted(w: number, h: number, deg: number) {
    const t = deg * Math.PI / 180, c = Math.cos(t), s = Math.sin(t)
    const bw = Math.abs(w * c) + Math.abs(h * s), bh = Math.abs(w * s) + Math.abs(h * c)
    const pts = [[-w / 2, -h / 2], [w / 2, -h / 2], [w / 2, h / 2], [-w / 2, h / 2]]
        .map(([x, y]) => [(x * c - y * s) / (bw / 2), (x * s + y * c) / (bh / 2)])
    return { bw: Math.ceil(bw - 1e-6), bh: Math.ceil(bh - 1e-6), points: pts.map(([x, y]) => x.toFixed(3) + ' ' + y.toFixed(3)).join(' ') }
}

// which way the other side's pane lies from this one — panes are often TOP-BOTTOM (owner 2026-11-25: "it's positioning them as if the panes
//  were left-right but they are top-bottom"), so a rack faces up|down as readily as left|right; '' when the other side isn't saying
export type Facing = 'left' | 'right' | 'up' | 'down' | ''
export function patch_facing(world: string, side: 'code' | 'data', me: DOMRect): Facing {
    const o = patch_other(world, side)?.rect
    if (!o) return ''
    if (o.top >= me.bottom - 4) return 'down'
    if (o.bottom <= me.top + 4) return 'up'
    if (o.left >= me.right - 4) return 'right'
    if (o.right <= me.left + 4) return 'left'
    return ''
}
// the long axis of a pane — a graph lays itself along it, a long skinny space rather than a tumbly puddle
export const wide = (el: HTMLElement) => el.clientWidth > 1.3 * el.clientHeight

// THE SHAPE ACROSS THE DIVIDE: the data side files its bodies' rects (model space, one per kind — its biggest group's), and the code side
//  draws its rack as the same constellation, shrunk and MIRRORED across the wall between the panes — what lies nearest the divide on one
//   side lies nearest it on the other, and a kind that fills the data pane is a big jack in the code pane (owner 2026-11-25: "a potato-like
//    cluster of them sits in the bottom of the codegraph, reflecting the blown-up and filled-in same-shape thing in the datagraph!")
export type Shape = { kind: string, x: number, y: number, w: number, h: number }[]
const shapes = new Map<string, { shape: Shape, at: number }>()
export function patch_shape(world: string, shape: Shape) { if (world) shapes.set(world, { shape, at: performance.now() }) }
export function patch_shape_of(world: string): Shape | null {
    const s = shapes.get(world)
    return s && performance.now() - s.at < 4000 ? s.shape : null
}
// a shape seated against an edge of `box` on the `face` side (the side toward the other pane), `width` wide (or tall, for left|right),
//  and at most `depth` deep (away from the box), mirrored so the data side's near edge is this side's near edge; `gap` from the box
// HOLD — a reflection that keeps its frame between calls (owner 2026-11-26: the jacks "zooming around constantly, even more than the
//  codegraph nodes they're based on").  Fitted to the shape's bounds every time, a kind arriving at the potato's rim rescaled and
//   re-centred EVERY jack.  Held, the frame only widens: its bounds grow (never shrink back) and its scale only falls, and the data's
//    own origin — pinned to the data pane's middle — stays the middle along the divide.  So a jack moves only when its own body moved,
//     or when the potato outgrew everything seen before.
//  But not for ever (owner 2026-11-26: "now it's a little too static... they could all be pushed together a bit more"): once the potato has
//   stayed smaller than the held frame for LET_GO ms, the frame takes the potato as it is — the rack closes up, like a sticky size.
export type Hold = { x1: number, y1: number, x2: number, y2: number, s: number, since: number }
const LET_GO = 8000
export function reflect(shape: Shape, face: Facing, box: { x1: number, y1: number, x2: number, y2: number }, span: number, gap = 90, depth = Infinity, hold?: Partial<Hold>): Shape {
    if (!shape.length) return []
    let x1 = Math.min(...shape.map((r) => r.x - r.w / 2)), x2 = Math.max(...shape.map((r) => r.x + r.w / 2))
    let y1 = Math.min(...shape.map((r) => r.y - r.h / 2)), y2 = Math.max(...shape.map((r) => r.y + r.h / 2))
    const across = face === 'left' || face === 'right'
    if (hold && hold.x1 !== undefined) {
        const now = performance.now()
        const inside = x1 > hold.x1! + 24 || x2 < hold.x2! - 24 || y1 > hold.y1! + 24 || y2 < hold.y2! - 24
        if (!inside) hold.since = 0
        else if (!hold.since) hold.since = now
        else if (now - hold.since > LET_GO) { for (const k of ['x1', 'x2', 'y1', 'y2', 's', 'since'] as const) delete hold[k] }
    }
    if (hold) {
        // grown, never shrunk back
        x1 = Math.min(x1, hold.x1 ?? x1); x2 = Math.max(x2, hold.x2 ?? x2); y1 = Math.min(y1, hold.y1 ?? y1); y2 = Math.max(y2, hold.y2 ?? y2)
        // along the divide, about the origin: as far each way as the furthest side, so the middle stays 0
        if (across) { const m = Math.max(-y1, y2); y1 = -m; y2 = m } else { const m = Math.max(-x1, x2); x1 = -m; x2 = m }
        Object.assign(hold, { x1, x2, y1, y2 })
    }
    let s = Math.min(1, span / Math.max(1, across ? y2 - y1 : x2 - x1), depth / Math.max(1, across ? x2 - x1 : y2 - y1))
    if (hold) { s = Math.min(s, hold.s ?? s); hold.s = s }
    const mid = across ? (box.y1 + box.y2) / 2 : (box.x1 + box.x2) / 2
    return shape.map((r) => {
        const w = r.w * s, h = r.h * s
        // along the divide: centred on the box; across it: mirrored, the data's near edge (its top when it lies below) against this side's
        if (face === 'down') return { kind: r.kind, w, h, x: mid + (r.x - (x1 + x2) / 2) * s, y: box.y2 + gap + (y2 - y1 - (r.y - y1)) * s }
        if (face === 'up') return { kind: r.kind, w, h, x: mid + (r.x - (x1 + x2) / 2) * s, y: box.y1 - gap - (r.y - y1) * s }
        if (face === 'right') return { kind: r.kind, w, h, y: mid + (r.y - (y1 + y2) / 2) * s, x: box.x2 + gap + (x2 - x1 - (r.x - x1)) * s }
        return { kind: r.kind, w, h, y: mid + (r.y - (y1 + y2) / 2) * s, x: box.x1 - gap - (r.x - x1) * s }
    })
}

// THE OBSERVER — what the data side has SEEN of each kind, reduced as the game plays (owner 2026-11-26: "%Letter... perhaps separate with
//  relations about how it can appear in there? ...all those set-theory-structure facts... and another group of datatypes that never appeared
//   anywhere yet... some observer of the game must reduce that information as it plays out").  Kept for the run, per world: every kind
//    ever shown (as a body, or inside one), the kinds ever a body, and for each kind the kinds it has turned up INSIDE.  Facts only grow.
//     Fed since 2026-11-28 by the ghost (LandPage.g THE OBSERVER, whose rows `%Kind`/`%Within` are the truth); a data pane still feeds it
//      itself only where no observer watches its world.
export type Seen = { shown: Set<string>, top: Set<string>, within: Map<string, Set<string>>, n: number }
const seens = new Map<string, Seen>()
export function patch_saw(world: string, top: string[], inside: [string, string][]) {
    if (!world) return
    let s = seens.get(world)
    if (!s) seens.set(world, s = { shown: new Set(), top: new Set(), within: new Map(), n: 0 })
    for (const k of top) if (!s.top.has(k)) { s.top.add(k); s.shown.add(k); s.n++ }
    for (const [k, holder] of inside) {
        if (k === holder) continue
        s.shown.has(k) || (s.shown.add(k), s.n++)
        const w = s.within.get(k) ?? new Set<string>()
        if (!w.has(holder)) { w.add(holder); s.within.set(k, w); s.n++ }
    }
}
export const patch_seen = (world: string): Seen | null => seens.get(world) ?? null

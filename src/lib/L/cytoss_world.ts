// cytoss_world — the slots that keep CytossWorld's bodies still.  Pure.
//  STILLNESS IS A SLOT: every body holds the lowest free slot in its group for as long as it lives, so one going doesn't reshuffle the
//   others — owner 2026-11-25: "Stuffmush somehow stabilised".  (The first cut's per-particle items — world_items, the sunflower orbit —
//    went when the data graph became Stuffmush inlaid, owner 2026-11-25: "compress that data a little more".)

// the slots: group → (id → slot).  take() keeps an id's slot, or gives it the lowest free one (moving it out of any other group first);
//  keep_only() frees every slot whose id is not alive
export class Slots {
    private groups = new Map<string, Map<string, number>>()
    private home = new Map<string, string>()
    take(group: string, id: string): number {
        const was = this.home.get(id)
        if (was !== undefined && was !== group) this.groups.get(was)?.delete(id)
        let g = this.groups.get(group)
        if (!g) { g = new Map(); this.groups.set(group, g) }
        this.home.set(id, group)
        const have = g.get(id)
        if (have !== undefined) return have
        const used = new Set(g.values())
        let s = 0
        while (used.has(s)) s++
        g.set(id, s)
        return s
    }
    keep_only(alive: Set<string>) {
        for (const [id, group] of this.home) {
            if (alive.has(id)) continue
            this.groups.get(group)?.delete(id)
            this.home.delete(id)
        }
    }
    // how many slots a group spans (its highest slot + 1) — the size its box must keep
    span(group: string): number {
        let m = -1
        for (const s of this.groups.get(group)?.values() ?? []) m = Math.max(m, s)
        return m + 1
    }
}

// THE POTATO (owner 2026-11-25: "not have the MainKeys listed in a straight row, but a constellation whose shape can be reflected across the
//  divide... the larger datatypes in terms of datagraph screen real estate can be reflected as such").  Bodies of any size packed round the
//   middle, each where it was if it still fits there, else at the nearest free place on a sunflower spiral out from there — so a body
//    stays put while others come and go, and a new one settles on the rim.  Each also tries a step toward the middle first (pull), so the
//     cluster closes over the holes slowly instead of jumping.  `fixed` rects are obstacles — the GHOSTS of bodies gone, holding their
//      place so a returner comes back to the same spot.  `aspect` stretches the spiral (>1 wider) to suit the pane.
export type Rect = { x: number, y: number, w: number, h: number }
export const ORBIT_ANGLE = Math.PI * (3 - Math.sqrt(5))
const overlaps = (a: Rect, b: Rect, gap: number) => Math.abs(a.x - b.x) * 2 < a.w + b.w + 2 * gap && Math.abs(a.y - b.y) * 2 < a.h + b.h + 2 * gap
export function pack(items: { id: string, w: number, h: number }[], was: Map<string, { x: number, y: number }>, fixed: Rect[] = [], gap = 24, aspect = 1, pull = 0.15): Map<string, Rect> {
    const placed: Rect[] = [...fixed], out = new Map<string, Rect>()
    const free = (r: Rect) => !placed.some((p) => overlaps(r, p, gap))
    for (const it of items) {
        const home = was.get(it.id)
        let got: Rect | null = null
        if (home) {
            const nearer = { x: home.x * (1 - pull), y: home.y * (1 - pull), w: it.w, h: it.h }
            if (free(nearer)) got = nearer
            else if (free({ ...home, w: it.w, h: it.h })) got = { ...home, w: it.w, h: it.h }
        }
        const c = home ?? { x: 0, y: 0 }
        // the spiral strides wider than tall for a wide body (a card is a line of words) — else every wide card clears its neighbours
        //  soonest by stepping DOWN, and the potato stands as a tower in a wide pane
        const kx = aspect * Math.min(4, Math.max(1, it.w / Math.max(1, it.h)))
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

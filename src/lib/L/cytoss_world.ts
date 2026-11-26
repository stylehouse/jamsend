// cytoss_world — where CytossWorld's bodies stand: the potato (pack).  Pure.  The bodies' ORDER and their ghosts are MushLevel's Places
//  (one keeper for bodies and the rows inside them alike — owner 2026-11-25: "one technique ... all the way down"); the first cut's
//   per-particle items and Slots went when the data graph became Stuffmush inlaid.

// THE POTATO (owner 2026-11-25: "not have the MainKeys listed in a straight row, but a constellation whose shape can be reflected across the
//  divide... the larger datatypes in terms of datagraph screen real estate can be reflected as such").  Bodies of any size packed round the
//   middle, each where it was if it still fits there, else at the nearest free place on a sunflower spiral out from there — so a body
//    stays put while others come and go, and a new one settles on the rim.  With `pull` (CytossWorld passes it only on a frame where a
//     ghost's place closed) each first tries a step toward the middle, so the cluster closes over the hole instead of jumping.  `fixed` rects are obstacles — the GHOSTS of bodies gone, holding their
//      place so a returner comes back to the same spot.  `aspect` stretches the spiral (>1 wider) to suit the pane.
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

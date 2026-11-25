// cytoss_frames — TAKING TURNS with the animation (owner 2026-11-25: "see Cyto which has an animation frame factory that its client can
//  politely wait for or hurry along if it flushes another result before animations finish").  Cyto's is the e_Cyto_animation_request /
//   Cyto_animation_done handshake (Cyto.svelte "takeTurns", floored at a dwell, ceilinged so a stuck render never wedges the Run) and
//    Cytui's rush_animations.  This is the same courtesy for a graph a face owns itself:
//
//      const turns = new Turns(() => cy.elements().stop(true, true))      ← how to hurry: jump every running animation to its end
//      turns.offer(() => { …move things…; return 450 })                   ← a frame: apply it, say how long its animation runs
//
//  A frame offered while the last one still animates is POLITE by default: it waits for the end, and only the LATEST waiting frame is kept
//   (a newer result outdates an older one — no queue of stale frames).  `hurry` ends the running animation at once and applies now —
//    what a burst of results wants (a click, a re-play), so the graph is never more than one animation behind the data.
//  `idle()` — nothing animating, nothing owed: when a caller may measure, fit or snapshot without catching a frame half-moved.
export type Frame = () => number

export class Turns {
    private until = 0
    private owed: Frame | null = null
    private timer: any = 0
    constructor(private hurry_up: () => void) {}

    offer(frame: Frame, how: 'polite' | 'hurry' = 'polite') {
        const now = performance.now()
        if (now >= this.until) return this.run(frame)
        if (how === 'hurry') {
            this.drop_owed()
            this.hurry_up()
            return this.run(frame)
        }
        this.owed = frame
        if (!this.timer) this.timer = setTimeout(() => { this.timer = 0; const f = this.owed; this.owed = null; if (f) this.run(f) }, this.until - now)
    }

    idle() { return !this.owed && performance.now() >= this.until }

    stop() { this.drop_owed() }

    private run(frame: Frame) {
        const ms = Math.max(0, frame() || 0)
        this.until = performance.now() + ms
    }
    private drop_owed() {
        this.owed = null
        if (this.timer) { clearTimeout(this.timer); this.timer = 0 }
    }
}

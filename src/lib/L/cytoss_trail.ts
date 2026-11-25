// cytoss_trail — THE PAST, PULLED AWAY: a feedback canvas under a Cytoss graph (owner 2026-11-25: "snapshot that canvas, and blend past
//  versions of itself into the background, so it looks like it's a video looking at its own monitor with some delay over time... warp
//   manifolds pulling history away in shapely ways around the gleaming central graph of now").  Each tick the history is drawn back into
//    itself through a MANIFOLD, fainter, and the graph's frame of now laid in faintly; the graph draws bright on top.
//  Looks only — nothing is kept.  Shared by Cytoss (the call graph: "expensive, and pointless there as the code graph doesn't change that
//   much") and CytossWorld (the data graph: "the cluster painting itself out along time").  OFF BY DEFAULT on both — ≈ on the bar turns it
//    on (owner 2026-11-25: "turn off the glow effect and I can see it at a decent fps").
//
//  swirl — bigger about the middle and turned: a tunnel.
//  wave  — bigger about the middle, each band slid along its own sine.
//  drift — A WAVE IN MOTION: the past slides away down-right, each band twisted by a sine whose phase TRAVELS with time — so a particle that
//          sprouted or vanished leaves a streak, and the streaks twist as they go.  No zoom: the now stays where it is.
export const TRAILS = ['drift', 'swirl', 'wave', 'off'] as const
export type TrailMode = typeof TRAILS[number]

export class Trail {
    private buf: HTMLCanvasElement | null = null
    constructor(private hist: HTMLCanvasElement, private stage: HTMLElement, private sources: () => Iterable<HTMLCanvasElement>) {}

    clear() { this.hist.getContext('2d')?.clearRect(0, 0, this.hist.width, this.hist.height) }

    tick(mode: TrailMode) {
        const { hist, stage } = this
        if (mode === 'off' || document.hidden || !stage.isConnected) return
        const dpr = window.devicePixelRatio || 1
        const bw = Math.max(1, Math.round(stage.clientWidth * dpr)), bh = Math.max(1, Math.round(stage.clientHeight * dpr))
        const buf = (this.buf ??= document.createElement('canvas'))
        if (hist.width !== bw || hist.height !== bh) { hist.width = bw; hist.height = bh; buf.width = bw; buf.height = bh }
        const b = buf.getContext('2d'), h = hist.getContext('2d')
        if (!b || !h) return
        b.setTransform(1, 0, 0, 1, 0, 0)
        b.clearRect(0, 0, bw, bh)
        const cx = bw / 2, cy = bh / 2, t = performance.now() / 1000
        // (no blur: a canvas filter is a full-pane pass of its own — the trail softens by fading alone)
        if (mode === 'swirl') {
            b.globalAlpha = 0.9
            b.translate(cx, cy); b.rotate(0.011); b.scale(1.028, 1.028); b.translate(-cx, -cy)
            b.drawImage(hist, 0, 0)
        } else if (mode === 'wave') {
            b.globalAlpha = 0.9
            const s = 1.022, band = Math.max(4, Math.round(10 * dpr))
            for (let y = 0; y < bh; y += band) {
                const dx = Math.sin(y / (70 * dpr) + t * 1.3) * 3 * dpr
                b.setTransform(s, 0, 0, s, cx - cx * s + dx, cy - cy * s)
                b.drawImage(hist, 0, y, bw, band, 0, y, bw, band)
            }
        } else {
            // drift: a slow fall to the right, the bands twisting on a wave that travels down the screen
            b.globalAlpha = 0.93
            const band = Math.max(3, Math.round(6 * dpr))
            for (let y = 0; y < bh; y += band) {
                const twist = Math.sin(y / (46 * dpr) - t * 2.1) * 1.6 * dpr
                b.drawImage(hist, 0, y, bw, band, 1.3 * dpr + twist, y + 0.9 * dpr, bw, band)
            }
        }
        b.setTransform(1, 0, 0, 1, 0, 0)
        b.globalAlpha = mode === 'drift' ? 0.38 : 0.3
        for (const c of this.sources()) b.drawImage(c, 0, 0, bw, bh)
        b.globalAlpha = 1
        h.globalCompositeOperation = 'copy'
        h.drawImage(buf, 0, 0)
        h.globalCompositeOperation = 'source-over'
    }
}

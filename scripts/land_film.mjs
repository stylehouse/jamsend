// land_film — FILM a look on a PLAYING world: a headless chromium opens /Desk?G=Land, plays a world, opens its code + data panes, waits,
//  then samples every 40ms — each data card's position (counting move EPISODES), each code-side jack, the code graph's nodes, every
//   MushLevel slide|fade animation, the cards' coverage of the pane and their scale — and screenshots both panes.  The replay for the
//    visual experiments in spec/HackTe_todo.md §0 0b (a single screenshot hides motion; sample at 40ms, after the world has run a while).
//  node scripts/land_film.mjs <out-prefix> [look=cells|boxes|stack|tiles] [secs=8] [world=Post] [arrange=column|row] [vw=1400] [vh=1100]
//   WAIT=ms before filming (default 12000; 40000 for a settled world).  Writes <out>.data.png, <out>.code.png; prints JSON + a PAIR line
//    (each card's kind and middle beside each jack's — check the mirror).  Needs ~/chromelibs (see memory: runner-eye-headless-chromium).
//   Against the live dev server (:9091 via 172.17.0.1); it reloads nothing.  Never edit the land files mid-film: HMR reloads the page.
import { chromium } from 'playwright'
import os from 'os'; import net from 'net'
if (process.argv.slice(2).includes('--help') || process.argv.slice(2).includes('-h')) {
    console.log(`land_film — FILM a look on a PLAYING world: a headless chromium opens /Desk?G=Land, plays a
world, opens its code + data panes, waits, then samples every 40ms and screenshots both panes.

Usage: node scripts/land_film.mjs <out-prefix> [look=cells|boxes|stack|tiles] [secs=8] [world=Post] [arrange=column|row] [vw=1400] [vh=1100]
  WAIT=ms   before filming (default 12000; 40000 for a settled world)

Writes <out>.data.png, <out>.code.png; prints JSON + a PAIR line.
Against the live dev server (:9091 via 172.17.0.1); reloads nothing. Needs ~/chromelibs.`)
    process.exit(0)
}
const libs = os.homedir() + '/chromelibs/root'
process.env.LD_LIBRARY_PATH = [libs + '/usr/lib/x86_64-linux-gnu', libs + '/lib/x86_64-linux-gnu'].join(':'); process.env.FONTCONFIG_FILE = os.homedir() + '/chromelibs/fonts.conf'
const [out, look = 'cells', secs = '8', name = 'Post', arrange = 'column', vw = '1400', vh = '1100'] = process.argv.slice(2)
const proxy = net.createServer(c => { const up = net.connect(9091, '172.17.0.1'); c.pipe(up); up.pipe(c); c.on('error', () => up.destroy()); up.on('error', () => c.destroy()) })
await new Promise(r => proxy.listen(0, '127.0.0.1', r))
const b = await chromium.launch()
const p = await b.newPage({ viewport: { width: +vw, height: +vh } })
await p.addInitScript((l) => { try { localStorage.setItem('cytoss_look', l) } catch {} }, look)
p.on('pageerror', (e) => console.log('PAGEERROR', e.message))
await p.goto(`http://localhost:${proxy.address().port}/Desk?G=Land`)
await p.waitForSelector('form input:not(.seek)', { timeout: 60000 }); await p.waitForTimeout(3000)
const hole = async (q) => { await p.fill('form input:not(.seek)', q); await p.press('form input:not(.seek)', 'Enter'); await p.waitForTimeout(2500) }
await hole(':pane close all'); await hole(':pane play ' + name); await hole(':pane data ' + name); await hole(':pane arrange ' + arrange)
await p.waitForTimeout(+(process.env.WAIT ?? 12000))
const film = await p.evaluate(async ({ secs }) => {
  const ser = new WeakMap(); let nser = 0; const sid = (e) => { if (!ser.has(e)) ser.set(e, ++nser); return ser.get(e) }
  const cw = document.querySelector('.cw'), stage = cw.querySelector('.stage'), S = stage.getBoundingClientRect()
  const code = [...document.querySelectorAll('.calls div')].map(d => d._cyreg?.cy).find(Boolean)
  const frames = [], anims = new Map(), cardpos = new Map(), jackpos = new Map(), codepos = new Map()
  const eps = []; let cardmoves = 0, jackmoves = 0, codemoves = 0, maxcov = 0, mincov = 1, zs = new Set()
  const t0 = performance.now()
  while (performance.now() - t0 < secs * 1000) {
    const t = Math.round(performance.now() - t0)
    let cov = 0
    for (const c of cw.querySelectorAll('.card')) {
      const r = c.getBoundingClientRect(), key = c.querySelector('.grp')?.textContent?.slice(0, 14) + '#' + sid(c)
      if (r.x < -5000) continue
      cov += r.width * r.height
      const m = getComputedStyle(c).transform; zs.add(m.split(',')[0].replace('matrix(', '').slice(0, 5))
      const was = cardpos.get(key), mv = was && Math.hypot(was.x - r.x, was.y - r.y) > 1
      if (mv) { cardmoves++; if (!was.moving) eps.push(t + ':' + key.slice(0, 10)) }
      cardpos.set(key, { x: r.x, y: r.y, moving: mv })
    }
    cov /= S.width * S.height; maxcov = Math.max(maxcov, cov); mincov = Math.min(mincov, cov)
    for (const e of cw.querySelectorAll('.grp, .val, .sub')) for (const a of e.getAnimations()) {
      if (!anims.has(a)) { const kf = a.effect?.getKeyframes?.() ?? []; anims.set(a, { t, cls: e.className.split(' ')[0], txt: e.textContent.trim().slice(0, 24), kf: (kf[0]?.transform ?? kf[0]?.opacity ?? '') + '' }) }
    }
    if (code) {
      code.nodes('.kind').forEach(n => { const q = n.renderedPosition(), was = jackpos.get(n.id()); if (was && Math.hypot(was.x - q.x, was.y - q.y) > 1) jackmoves++; jackpos.set(n.id(), q) })
      code.nodes().not('.kind').forEach(n => { const q = n.renderedPosition(), was = codepos.get(n.id()); if (was && Math.hypot(was.x - q.x, was.y - q.y) > 1) codemoves++; codepos.set(n.id(), q) })
    }
    await new Promise(r => setTimeout(r, 40))
  }
  const alist = [...anims.values()]
  return { eps: eps.join(' '), cards: cardpos.size, cardmoves, jacks: jackpos.size, jackmoves, codemoves, cov: [mincov.toFixed(2), maxcov.toFixed(2)], zs: [...zs], nanims: alist.length, anims: alist.slice(0, 12), stage: [S.width, S.height] }
}, { secs: +secs })
console.log(JSON.stringify(film, null, 1));
const pair = await p.evaluate(() => {
  const code = [...document.querySelectorAll('.calls div')].map(d => d._cyreg?.cy).find(Boolean)
  const cw = document.querySelector('.cw'), out = []
  const cards = [...cw.querySelectorAll('.card')].map(c => { const r = c.getBoundingClientRect(); return { k: (c.querySelector('.kind')?.textContent || '').trim(), x: Math.round(r.x + r.width / 2), y: Math.round(r.y + r.height / 2) } })
  const R = code?.container().getBoundingClientRect()
  code?.nodes('.kind').forEach(n => { const q = n.renderedPosition(); out.push({ k: n.id().slice(5), x: Math.round(R.x + q.x), y: Math.round(R.y + q.y), w: Math.round(n.renderedWidth()), h: Math.round(n.renderedHeight()) }) })
  return { cards, jacks: out }
})
await p.locator('.cw').first().screenshot({ path: `${out}.data.png` }); await p.locator('.calls').first().screenshot({ path: `${out}.code.png` }).catch(e => console.log('nocode', e.message))
await b.close(); proxy.close()

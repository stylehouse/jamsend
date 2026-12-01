// JournalWaft — does every Journal post survive the real codec?  A post (wormhole/Journal/<key>/toc.snap) is written by
//  journal_emit, but the editor may re-save it through enWaft; WAFT_PROTOCOL's Post|Slide|Note|Ill rule must keep its
//   prose as block scalars, byte for byte.
//   SVELTEKIT_OUTDIR=.svelte-kit-vitest node_modules/.bin/vitest run -c scripts/Story_cli.vitest.config.mjs scripts/JournalWaft.spec.ts
import { test, expect, beforeAll } from 'vitest'
import { mount } from 'svelte'
import { readdirSync, readFileSync } from 'node:fs'
import Story_cli from './Story_cli.svelte'

const sleep = (ms: number) => new Promise(r => setTimeout(r, ms))
let H: any

beforeAll(async () => {
    mount(Story_cli, { target: document.body, props: { onhouse: (h: any) => { H = h } } })
    for (let i = 0; i < 80 && !H?.started; i++) await sleep(50)
    expect(H, 'Story_cli gave us a House').toBeTruthy()
}, 30_000)

const DIR = 'wormhole/Journal'
const posts = readdirSync(DIR).filter((k) => /^\d{4}-/.test(k))

test('there are posts', () => expect(posts.length).toBeGreaterThan(0))

for (const k of posts) {
    test(`${k} round-trips through deWaft → enWaft`, async () => {
        const text = readFileSync(`${DIR}/${k}/toc.snap`, 'utf8')
        const { Waft, errors } = H.deWaft(text, `Journal/${k}`)
        expect(errors).toEqual([])
        const { snap, errors: en } = await H.enWaft(Waft)
        expect(en).toEqual([])
        // a blank line inside a body: the codec indents it, a hand-written toc may not — the same value either way
        const norm = (t: string) => t.trimEnd().split("\n").map((l) => l.trim() ? l : "").join("\n")
        expect(norm(snap)).toBe(norm(text))
    })
}

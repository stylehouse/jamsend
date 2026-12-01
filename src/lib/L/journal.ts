// journal.ts — THE JOURNAL: dated posts about what is changing, kept as Wafts, read as slides on the land page (LandJournal.svelte).
//  Owner 2026-11-30: "some kind of magazine about all this, that you could write ongoingly to fill me in on what's changing, with easy
//   hyperlinkage to code and runner instances … like blog posts but stored in Waft as a bunch of properties being slides, illustrations,
//    notes, references (which should include 5-20 words of framing) … datestamped and named.  we need to start doing some kind of publication."
//
//  ONE POST, ONE TOC: wormhole/Journal/<date>-<slug>/toc.snap.  Prose rides as block scalars (`key: |` one space deeper than its row, the
//   body two deeper — Text.svelte's BQ form), so commas and paragraphs are free; every other value is a plain snap line (no commas).
//
//      Waft:Journal/2026-11-30-meet-a-and-j,desc:<one line>
//        Post:Meet A and J,date:2026-11-30,by:Claude,series:J,n:1
//         lede: |
//           A paragraph or two — what this post is for.
//          Ref:spec:J_todo.md,frame:<5–20 words: why you would follow it>
//        Slide:What an A is
//         text: |
//           Paragraphs.  `code`, **bold**, *em*, and "- " bullets.
//          Ill:the shape of one A
//           art: |                      ← monospace drawing (or svg: | — an <svg> drawn as is)
//             A:Snail_1 / w:Athe_Snail …
//           caption: |
//             what to see in it
//          Note
//           text: |
//             the aside — the speaker's notes (n toggles them)
//          Ref:Ghost/A/Theory.g:1490,frame:where a Sunpit's turn runs — each pass in its order
//
//  A REF names what it points at by its shape — the land page turns each into the verb that opens it:
//    path[:line]           a file (Ghost/… src/… scripts/… wormhole/…)       → :pane open <path:line>
//    Method_name           a method the code defines                        → :pane open <method> --code
//    Book:<Name>           a Story Book (its routine is a method of the name) → :pane open <Name> --code
//    spec:<File.md>        a design doc under src/lib/O/spec/              → :pane open src/lib/O/spec/<File.md>
//    runner:<id>           a runner tab on the relay                       → its page, /Desk?I=<id>&G=Runner
//    verb:<:verb args>     anything the hole can do                        → runs it
//    post:<key>            another post                                    → turns to it
//    http(s)://…           elsewhere                                        → a link
//  Pure: the caller fetches the text; scripts/journal_check.mjs validates every post with the same parse.

export type JournalRefKind = 'code' | 'method' | 'book' | 'spec' | 'runner' | 'verb' | 'post' | 'url'
export type JournalRef = { to: string, kind: JournalRefKind, frame: string }
export type JournalIll = { title: string, art: string, svg: string, caption: string }
export type JournalSlide = { title: string, text: string, ills: JournalIll[], notes: string[], refs: JournalRef[] }
export type JournalPost = {
    key: string, title: string, date: string, by: string, series: string, n: string, desc: string,
    lede: string, refs: JournalRef[], slides: JournalSlide[], problems: string[]
}

export const JOURNAL_DIR = 'wormhole/Journal'
export const FRAME_WORDS = [5, 20]

type Node = { d: number, sc: Record<string, any>, kids: Node[] }

// one snap line's own keys: JSON when it starts with {, else the comma form (first : or = splits a field; k=N is a number)
function line_sc(s: string): Record<string, any> {
    if (s.startsWith('{')) return JSON.parse(s)
    const c: Record<string, any> = {}
    for (const part of s.split(',')) {
        const hi = part.indexOf(':'), ni = part.indexOf('=')
        if (hi >= 0 && (ni < 0 || hi <= ni)) {
            const k = part.slice(0, hi)
            if (k) c[k] = part.slice(hi + 1)
        } else if (ni >= 0) {
            const k = part.slice(0, ni)
            if (k) c[k] = Number(part.slice(ni + 1))
        } else if (part) {
            c[part] = 1
        }
    }
    return c
}

// the toc as a tree, block scalars folded into the row they belong to (Text.svelte's decode_wh_lines, minus the C)
export function snap_tree(text: string): Node[] {
    const lines = String(text ?? '').replace(/\r/g, '').split('\n')
    const top: Node[] = []
    const stack: Node[] = []
    let i = 0
    while (i < lines.length) {
        const raw = lines[i]
        if (!raw.trim()) { i++; continue }
        const sp = raw.match(/^ */)![0].length
        const bq = /^ *([A-Za-z_][\w]*): \|\s*$/.exec(raw)
        if (sp % 2 === 1 && bq) {
            // a block scalar: the row at depth (sp-1)/2 takes it; its body is every line two deeper, until one that is not
            const owner = stack[(sp - 1) / 2]
            const body: string[] = []
            i++
            while (i < lines.length) {
                const l = lines[i]
                // Text.svelte's consume_bq_keys: the body is every line at least two deeper than the key; a child row (one deeper) ends it
                if (l.trim() && l.match(/^ */)![0].length < sp + 2) break
                body.push(l.slice(sp + 2))
                i++
            }
            while (body.length && !body[body.length - 1].trim()) body.pop()
            if (owner) owner.sc[bq[1]] = body.join('\n') + '\n'
            continue
        }
        const d = Math.floor(sp / 2)
        const node: Node = { d, sc: line_sc(raw.slice(sp)), kids: [] }
        stack.length = d
        stack[d] = node
        if (d === 0) top.push(node)
        else stack[d - 1]?.kids.push(node)
        i++
    }
    return top
}

const mainkey = (n: Node) => Object.keys(n.sc)[0]
const str = (v: any) => v == null || v === 1 ? '' : String(v)
const words = (s: string) => s.trim().split(/\s+/).filter(Boolean).length

export function ref_kind(to: string): JournalRefKind {
    if (/^https?:\/\//.test(to)) return 'url'
    if (to.startsWith('Book:')) return 'book'
    if (to.startsWith('spec:')) return 'spec'
    if (to.startsWith('runner:')) return 'runner'
    if (to.startsWith('verb:')) return 'verb'
    if (to.startsWith('post:')) return 'post'
    if (/[/.]/.test(to)) return 'code'
    return 'method'
}

function ref_of(n: Node, problems: string[], where: string): JournalRef {
    const to = str(n.sc.Ref)
    const frame = str(n.sc.frame)
    const w = words(frame)
    if (!to) problems.push(`${where}: a Ref names nothing`)
    if (w < FRAME_WORDS[0] || w > FRAME_WORDS[1]) problems.push(`${where}: Ref ${to} — its frame is ${w} words (wants ${FRAME_WORDS[0]}–${FRAME_WORDS[1]})`)
    return { to, kind: ref_kind(to), frame }
}

// one post's toc → a post (problems say what a writer got wrong; the page still shows what it can)
export function journal_parse(key: string, text: string): JournalPost {
    const problems: string[] = []
    const post: JournalPost = { key, title: key, date: '', by: '', series: '', n: '', desc: '', lede: '', refs: [], slides: [], problems }
    let tree: Node[] = []
    try {
        tree = snap_tree(text)
    } catch (er: any) {
        problems.push('the toc does not parse — ' + String(er?.message ?? er))
        return post
    }
    const waft = tree.find((n) => mainkey(n) === 'Waft')
    if (!waft) { problems.push('no Waft line'); return post }
    post.desc = str(waft.sc.desc)
    for (const n of waft.kids) {
        const k = mainkey(n)
        if (k === 'Post') {
            post.title = str(n.sc.Post) || key
            post.date = str(n.sc.date)
            post.by = str(n.sc.by)
            post.series = str(n.sc.series)
            post.n = str(n.sc.n)
            post.lede = str(n.sc.lede)
            for (const r of n.kids) if (mainkey(r) === 'Ref') post.refs.push(ref_of(r, problems, 'the post'))
        } else if (k === 'Slide') {
            const slide: JournalSlide = { title: str(n.sc.Slide), text: str(n.sc.text), ills: [], notes: [], refs: [] }
            const where = `slide ${post.slides.length + 1} (${slide.title})`
            for (const c of n.kids) {
                const ck = mainkey(c)
                if (ck === 'Ill') {
                    slide.ills.push({ title: str(c.sc.Ill), art: str(c.sc.art), svg: str(c.sc.svg), caption: str(c.sc.caption) })
                    if (!c.sc.art && !c.sc.svg) problems.push(`${where}: an Ill with no art and no svg`)
                } else if (ck === 'Note') {
                    slide.notes.push(str(c.sc.text) || str(c.sc.Note))
                } else if (ck === 'Ref') {
                    slide.refs.push(ref_of(c, problems, where))
                } else {
                    problems.push(`${where}: ${ck} is not a part of a slide (Ill Note Ref)`)
                }
            }
            if (!slide.title) problems.push(`${where}: a Slide with no title`)
            post.slides.push(slide)
        } else {
            problems.push(`${k} is not a part of a post (Post Slide)`)
        }
    }
    if (!/^\d{4}-\d{2}-\d{2}$/.test(post.date)) problems.push(`the Post line wants date:YYYY-MM-DD (has "${post.date}")`)
    if (!key.startsWith(post.date)) problems.push(`the folder ${key} should start with its date ${post.date}`)
    if (!post.slides.length) problems.push('a post with no slides')
    return post
}

// the posts' keys out of a wormhole tree listing (/__wormhole/tree), newest first
export function journal_keys(files: string[]): string[] {
    const re = new RegExp('^' + JOURNAL_DIR + '/([^/]+)/toc\\.snap$')
    return files.map((f) => re.exec(f)?.[1]).filter((x): x is string => !!x).sort().reverse()
}

// what the land page does with a ref: a verb for the hole, or an href, or a post to turn to
export function ref_act(r: JournalRef): { verb?: string, href?: string, post?: string } {
    switch (r.kind) {
        case 'url': return { href: r.to }
        case 'runner': return { href: '/Desk?I=' + r.to.slice(7) + '&G=Runner' }
        case 'verb': return { verb: r.to.slice(5) }
        case 'post': return { post: r.to.slice(5) }
        // prose opens as text (--code): a member view lists a file's code objects, and a doc has none — it opened empty
        case 'spec': return { verb: ':pane open src/lib/O/spec/' + r.to.slice(5).replace(/\s*§.*$/, '') + ' --reuse --code' }
        case 'book': return { verb: ':pane open ' + r.to.slice(5) + ' --reuse --code' }
        case 'method': return { verb: ':pane open ' + r.to + ' --reuse --code' }
        // a reference is followed to READ it: always as text, at its line (the member view is for browsing, a step away by :pane fold)
        default: return { verb: ':pane open ' + r.to + ' --reuse --code' }
    }
}

// a slide's prose as blocks: paragraphs and bullet lists (the inline marks are the face's)
export function prose_blocks(text: string): ({ p: string } | { ul: string[] } | { pre: string })[] {
    const out: ({ p: string } | { ul: string[] } | { pre: string })[] = []
    for (const chunk of String(text ?? '').split(/\n\s*\n/)) {
        const lines = chunk.split('\n').filter((l) => l.trim())
        if (!lines.length) continue
        if (lines.every((l) => /^\s{4}/.test(l))) out.push({ pre: lines.map((l) => l.slice(4)).join('\n') })
        else if (lines.every((l) => /^\s*- /.test(l) || /^\s{2,}\S/.test(l))) {
            const items: string[] = []
            for (const l of lines) {
                if (/^\s*- /.test(l)) items.push(l.replace(/^\s*- /, ''))
                else items[items.length - 1] += ' ' + l.trim()
            }
            out.push({ ul: items })
        } else out.push({ p: lines.map((l) => l.trim()).join(' ') })
    }
    return out
}

// inline marks → html: `code` **bold** *em* — escaped first, so a post cannot inject markup
export function inline_html(s: string): string {
    const esc = String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
    return esc
        .replace(/`([^`]+)`/g, '<code>$1</code>')
        .replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>')
        .replace(/(^|[^*])\*([^*\s][^*]*)\*/g, '$1<i>$2</i>')
}

// the shelf's order: newest day first, and within a day by key (write keys as <date>-<n>-<name> to order a day's posts)
export function journal_sort(posts: JournalPost[]): JournalPost[] {
    return [...posts].sort((a, b) => a.date !== b.date ? (a.date < b.date ? 1 : -1) : (a.key < b.key ? -1 : 1))
}

// ── writing a post: a plain object → its toc (the inverse of journal_parse; scripts/journal_post.mjs uses it) ──────────────────────
export type JournalDraft = {
    key: string, title: string, date: string, by?: string, series?: string, n?: string | number, desc: string, lede: string,
    refs?: [string, string][],
    slides: { title: string, text: string, ills?: { title: string, art?: string, svg?: string, caption?: string }[], notes?: string[], refs?: [string, string][] }[]
}

// an inline value may not hold a comma or a newline (it would split the line); prose goes in a block instead
function inline(k: string, v: any): string {
    const s = String(v ?? '')
    if (/[,\n\t]/.test(s)) throw new Error(`${k}: "${s.slice(0, 40)}…" holds a comma or a newline — reword it (an em-dash reads well) or make it prose`)
    return s
}
function block(out: string[], d: number, k: string, text: string) {
    if (!String(text ?? '').trim()) return
    out.push(' '.repeat(2 * d + 1) + k + ': |')
    for (const l of String(text).replace(/\s+$/, '').split('\n')) out.push(l.trim() ? ' '.repeat(2 * d + 3) + l : '')
}
export function journal_emit(p: JournalDraft): string {
    const out: string[] = []
    out.push(`Waft:Journal/${inline('key', p.key)},desc:${inline('desc', p.desc)}`)
    const head = [`Post:${inline('title', p.title)}`, `date:${inline('date', p.date)}`]
    if (p.by) head.push('by:' + inline('by', p.by))
    if (p.series) head.push('series:' + inline('series', p.series))
    if (p.n != null && p.n !== '') head.push('n:' + inline('n', p.n))
    out.push('  ' + head.join(','))
    block(out, 1, 'lede', p.lede)
    for (const [to, frame] of p.refs ?? []) out.push(`    Ref:${inline('ref', to)},frame:${inline('frame', frame)}`)
    for (const s of p.slides) {
        out.push(`  Slide:${inline('slide', s.title)}`)
        block(out, 1, 'text', s.text)
        for (const ill of s.ills ?? []) {
            out.push(`    Ill:${inline('ill', ill.title)}`)
            if (ill.art) block(out, 2, 'art', ill.art)
            if (ill.svg) block(out, 2, 'svg', ill.svg)
            if (ill.caption) block(out, 2, 'caption', ill.caption)
        }
        for (const n of s.notes ?? []) {
            out.push('    Note')
            block(out, 2, 'text', n)
        }
        for (const [to, frame] of s.refs ?? []) out.push(`    Ref:${inline('ref', to)},frame:${inline('frame', frame)}`)
    }
    return out.join('\n') + '\n'
}

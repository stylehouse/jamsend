<script lang="ts">
    import { page_nav } from "$lib/O/ui/page_nav"
    import "$lib/O/ui/yay_fly"
    // RadioFace — the radio's face in the glass: mounted by Cytui on a %Radio particle wearing
    //  sc.face:'Radio' (glass_kinds.ts).  Reads the particle's sc each H.version bump; the
    //   buttons call the Radio ghost's verbs straight on H (ghost methods mix onto the House).
    //  Pointer events: the overlay div is pointer-events:none (the glass must stay pannable),
    //   so ONLY the buttons re-arm them — a drag anywhere else falls through to the graph.
    let { n, H } = $props()

    // the second-hand: sc.at is written WITHOUT a version bump (a bump/sec would re-tessellate
    //  the glass), so the face polls its own clock — H.version still folds in real changes.
    let tick = $state(0)

    // HEART-SETTINGS (owner 2026-09-05: "long-press the heart to open heart-settings" — and before that,
    //  "the fact that ♥ can lead to Pooling or Heisting at your Cave is odd… needs explaining in one sentence").
    //   The sheet IS the explanation: one sentence, then the roads a ♥ can take on THIS device, each a line.
    //    It opens itself ONCE, after the first ♥ ever (Heard_tipped on the heard Mag — durable, stashed, never
    //     re-asked), and long-press is the way back forever.  The road switch (Heard_hand_set) and the tip are
    //      scalars on the Mag; the sheet holds no state of its own beyond open/closed.
    // the press also SAYS where it happened (a window event), so /Radio's glass can fly a ♥ from here into the Yay cell
    //  (ui/yay_fly.ts, imported above — / and /Radio alike).
    const like = (e?: MouseEvent) => {
        ;(H as any)?.Radio_like?.(n)
        try {
            const r = (e?.currentTarget as HTMLElement | null)?.getBoundingClientRect?.()
            if (r) window.dispatchEvent(new CustomEvent('jam-yay', { detail: { x: r.left + r.width / 2, y: r.top + r.height / 2 } }))
        } catch {}
    }
    // THE NAY FUSE (owner 2026-11-12: "a Nay should 2s fade in a solid background colour on the Nay button, THEN actually become a
    //  Nay, so it can be cancelled. then it flies off to be a Nay in minicell:Yay… then it goes the next track"): a press arms it, a
    //   second press (or the track changing under it) disarms; on burn-down it nays, throws the same `jam-yay` flight with a 👎, and skips.
    let nay_armed = $state(false)
    let nay_timer: any = null
    let nay_for = ''
    const nay_cancel = () => { if (nay_timer) clearTimeout(nay_timer); nay_timer = null; nay_armed = false }
    const nay = (e?: MouseEvent) => {
        if (nay_armed) { nay_cancel(); return }
        const el = e?.currentTarget as HTMLElement | null
        nay_for = String(n?.c?.rec?.sc?.id ?? '')
        nay_armed = true
        nay_timer = setTimeout(() => {
            nay_timer = null; nay_armed = false
            if (String(n?.c?.rec?.sc?.id ?? '') !== nay_for) return
            if (!(H as any)?.Radio_nay?.(n)) return
            try {
                const r = el?.getBoundingClientRect?.()
                if (r) window.dispatchEvent(new CustomEvent('jam-yay', { detail: { x: r.left + r.width / 2, y: r.top + r.height / 2, glyph: '👎' } }))
            } catch {}
            ;(H as any)?.Radio_skip?.(n)
        }, 2000)
    }
    $effect(() => {
        const id = String(n?.c?.rec?.sc?.id ?? '')
        if (nay_armed && id !== nay_for) nay_cancel()
    })
    $effect(() => () => { if (nay_timer) clearTimeout(nay_timer) })
    let roads = $derived.by(() => {
        void H?.version
        try {
            const w = n?.c?.w; const me = (H as any)?.Radio_pub?.(w) || 'me'
            const ident = (H as any)?.Swarm_live_self?.()
            const targets = ident ? ((H as any)?.Heard_trove_siblings?.(ident) ?? []) : []
            return {
                copy: !!(w && (H as any)?.Pool_consent?.(w)),
                folder: !!((H as any)?.Crate_nav?.()),
                hand: !!(w && (H as any)?.Heard_hand_on?.(w, me)),
                to: targets.length ? String(targets[0].name) : '',
                // is the heart actually held? — gates the retire line, so the sheet never offers to
                //  undo nothing.  Reads the LEDGER (the durable fact) under the same `by || me` pub
                //   the press writes with, exactly as likedThis does.
                taken: !!(n?.c?.rec?.sc?.id && (H as any)?.Heard_taken?.(w, me, n?.sc?.by || me, n.c.rec.sc.id)),
            }
        } catch { return { copy: false, folder: false, hand: true, to: '', taken: false } }
    })
    const road_title = () => {
        const where = roads.folder ? 'the real file lands in your music folder'
            : roads.copy ? 'a copy this phone can play lands in your pool'
            : roads.hand ? ('your linked device fetches it' + (roads.to ? ' — ' + roads.to : ''))
            : 'nowhere yet — no folder, no pool, no linked device. The heart is kept; no bytes move.'
        return '♥ keeps it · ' + where + '  (tap to change)'
    }
    $effect(() => {
        const iv = setInterval(() => { tick++ }, 1000)
        return () => clearInterval(iv)
    })

    // consent + want, read live (Pool_consent / Radio_pool_wanted) so the source chip can say "needs setup"
    let pool_ok = $derived.by(() => { void H?.version; try { const w = n?.c?.w; return !!(w && (H as any)?.Pool_consent?.(w)) } catch { return false } })
    // READY vs CARDS (owner 2026-09-05: "SoundPooling claims to have four but it says empty when I click next").
    //  A booked want mints its card at once; the bytes land later or never.  The dial plays only `ready`, so that
    //   is the number every surface here shows — `cards` rides beside it so "4 asked, 0 here yet" is sayable.
    let pool_c = $derived.by(() => { void H?.version; try { const w = n?.c?.w; const pub = (H as any)?.Radio_pub?.(w) || 'me'; return (H as any)?.Pool_census?.(w, pub) ?? { cards: 0, ready: 0 } } catch { return { cards: 0, ready: 0 } } })
    let pool_n = $derived(pool_c.ready)
    let pool_wanted = $derived.by(() => { void H?.version; try { const w = n?.c?.w; return !!(w && (H as any)?.Radio_pool_wanted?.(w, null)) } catch { return false } })

    // THE SOURCE CHOOSER (owner 2026-09-05: *"when multiple Pier are online we should make the Grink in
    //  'from Grink' a dropdown (but upwards) chooser!"*).  `Radio_sources` is the model's answer — one row
    //   per %Theirs mirror that actually holds playable tracks, live-first — so the face lists what the
    //    dial can really reach rather than the friends list, which includes everyone with nothing to give.
    //  NOT ON `tick`.  This walks every mirror through `Ra_recs`; on the 1s clock that is a per-second
    //   crate walk for a menu nobody has opened.  `H.version` already folds in every real change to a
    //    mirror, which is the only thing that can move a row.
    let sources = $derived.by(() => { void H?.version; try { return (H as any)?.Radio_sources?.(n?.c?.w, n) ?? [] } catch { return [] } })
    // THE FRIEND NOW PLAYING, as a source row (Radio_sources): pool_only = every track they offer is a pool copy (owner 2026-11-28 —
    //  "the source pip should say when it's only coming from their Pooling, and having a '?' button that explains").
    let by_row = $derived.by(() => {
        const b = String(n?.sc?.by || '')
        return b ? sources.find((x: any) => !x.own && x.pub && (x.pub.startsWith(b) || b.startsWith(x.pub))) : null
    })
    let pool_why = $state(false)
    // a friend's bodies online, worded small: "laptop ♪ · phone ◌" (♪ holds music, ◌ only a pool)
    const body_line = (bs: any[]) => bs.map((b) => (b.name || b.post || String(b.pub).slice(0, 6)) + (b.records ? ' ♪' : b.pocket ? ' ◌' : '')).join(' · ')
    let aimed_by = $derived.by(() => { void H?.version; return (n?.sc?.aim ? String(n?.sc?.aim_by || '') : '') })
    // A BROKEN PUCK SAYS SO (owner 2026-10-04: "it's failing to get the right stuff... a broken bit of the source puck?").
    //  The chip read "⦿ Grav" while this body held nothing of Grav's (its seat had been lent away) and the dial played
    //   another holder.  The aim is pinned now (Radio.g — a chosen source never hands the radio on), so a dry pin is a
    //    real state to SHOW: the aimed holder is missing from the sources, has nothing playable, or needs the Captain.
    let aim_dry = $derived.by(() => {
        if (!n?.sc?.aim) return ''
        const a = String(n.sc.aim)
        const row = sources.find((x: any) => !x.own && x.pub && (x.pub.startsWith(a) || a.startsWith(x.pub)))
        if (!row) return 'nothing from them on this device — not a source here (their seat may be lent to another of your crew)'
        if (row.needs_captain) return 'your Captain needs to come online to reach them'
        if (!row.tracks && !row.borrow) return 'nothing playable from them yet'
        return ''
    })
    let menu = $state(false)
    let srcwrap: HTMLDivElement | undefined = $state()
    // A CHOSEN SOURCE SHOULD BE HEARD (owner 2026-09-22: "when I change the source it should hit the next track button for me,
    //  so the sounds transition"), and A CHOICE IS AN ARRIVAL (2026-11-19, AtheoryArrive_todo §7 rung 3): the face says the press
    //   once (Radio_press) and Dial.g decides it — Dial_decide reads whether the choice changed anything BEFORE anything mutates,
    //    then sets the aim and skips with ⏭'s own crossfade.  The face no longer carries its own copy of those rules (the fallback
    //     for a tab whose Radio.go predated Dial_decide went 2026-11-22: a page loads its face and its ghosts from one server).
    const press = (p: Record<string, string>) => {
        try { (H as any)?.Radio_press?.(n, p); H?.bump_version?.() } catch {}
        menu = false
    }
    const aim_to = (pub: string) => press({ press: 'aim', pub })
    const aim_pool = () => press({ press: 'pool' })
    // your own shelf, as a row (owner 2026-09-06: "LOCAL isn't in the source list")
    const aim_own = () => press({ press: 'own' })
    // ROAMING IS A CHOICE TOO (the menu row below)
    const aim_any = () => press({ press: 'any' })
    // CLICK ANYWHERE ELSE CLOSES THE MENU (owner 2026-09-22).  window-level so it also catches a click
    //  on another chip, the graph behind the glass, or anywhere outside this face — `srcwrap.contains`
    //   is the one check that keeps a click ON the chooser (a row, the chip itself) from closing it out
    //    from under the press that just opened or is using it.
    const outside_close = (e: MouseEvent) => { if (menu && srcwrap && !srcwrap.contains(e.target as Node)) menu = false }
    // more than one place to listen from ⇒ the press is a chooser; else it stays the old flip.
    let chooser = $derived(sources.length + (pool_ok ? 1 : 0) > 1)
    const chip_press = () => { if (chooser) { menu = !menu } else press({ press: 'flip' }) }
    // THE DIG CHIP WAITS 2s (owner 2026-11-12: *"every time I hit next-track, the 'looking for a friend to play...' briefly
    //  spuriously appears"*) — a Next passes through 'digging' for the moment it takes to dial; only a dig that LASTS is news.
    //   A plain variable (not state): the 1s `tick` re-derives it.
    let dig_since = 0
    let dig_long = $derived.by(() => {
        void tick
        if (face.state !== 'digging') { dig_since = 0; return false }
        if (!dig_since) dig_since = Date.now()
        return Date.now() - dig_since >= 2000
    })
    // the folder trail is a per-viewer toggle (a click on the artist), remembered in this browser
    let show_dirs = $state(false)
    try { show_dirs = typeof localStorage !== 'undefined' && localStorage.getItem('radio_dirs') === '1' } catch {}
    const toggle_dirs = () => { show_dirs = !show_dirs; try { localStorage.setItem('radio_dirs', show_dirs ? '1' : '0') } catch {} }
    let face = $derived.by(() => {
        void H?.version
        void tick
        const sc = n?.sc ?? {}
        // the first-time read: never played, nothing dialed — teach what ▶ will do, using the
        //  stoker's census (stock standing = the preheat already dug) so the promise is honest.
        const stock = +((n?.c?.w?.o?.({ Stoker: 1 })?.[0]?.sc?.stock) ?? 0)
        // the POOL: friend tracks standing in the %Theirs mirrors (the live share fill) —
        //  the radio dials across them too, and the face says so only when it's true.
        let pool = 0
        for (const home of (n?.c?.w?.o?.({ Theirs: 1 }) ?? [])) {
            // a friend's mirror is PAGED (%Mag:shuffle › %Cloud › %Record), not flat — so count via the
            //  shape-agnostic Ra_recs census (what Radio_dial_pool / Radio_lineup_fill / CrateFace all use),
            //   NOT a flat stock.o({Record}) which reads 0 on every real peer and hid the whole friend pool.
            const stock = home?.o?.({ stock: 1 })?.[0]
            pool += ((H as any)?.Ra_recs ? (H as any).Ra_recs(stock) : (stock?.o?.({ Record: 1 }) ?? [])).length
        }
        // FRIENDS SEALED (the newcomer walk, 2026-09-11): with nothing on any shelf the chip used to stop
        //  at "nothing on the shelf yet" — a dead end beside the one cell that leads anywhere.  The count
        //   splits the two honest next lines: no friend yet ⇒ the Door; friends but no music yet ⇒ wait.
        let friends = 0
        try { for (const p of ((H as any)?.Swarm_live_self?.()?.o?.({ Peering: 1 })?.[0]?.o?.({ Pier: 1 }) ?? [])) { if (p?.o?.({ Grant: 'Music' })?.[0]) friends++ } } catch {}
        return {
            pool,
            friends,
            state:  (sc.Radio as string) ?? 'off',
            title:  sc.title as string | undefined,
            artist: sc.artist as string | undefined,
            // THE FOLDERS IT CAME FROM, AND THE FILE (owner 2026-11-26): the playing %Record's path — every card carries its
            //  path, a friend's too (Repli sends the Record's sc whole).  [] when there is none (a pool card can lack one).
            dirs:   String(n?.c?.rec?.sc?.path ?? '').split('/').filter(Boolean),
            at:     +(sc.at ?? 0),
            of:     +(sc.of ?? 0),
            // the head the offer skipped past (Ra_preview_offset): a friend's track opens 30–70% in, and
            //  until 2026-08-08 the clock silently pretended the track BEGAN there.  sc.skip is absent on
            //   a from-the-start cut, so this stays 0 for local records and every Book.
            skip:   +(sc.skip ?? 0),
            played: +(sc.played ?? 0),
            drops:  +(sc.drops ?? 0),
            note:   sc.note as string | undefined,
            by:     sc.by as string | undefined,
            byName: (sc.by_name as string) ?? '',
            own:    !!sc.own,   // the source switch: true = playing MY records, false = friends' (default)
            source: (sc.source as string) ?? '',   // SoundPooling §2.6: '' | 'pool' — what the dial obeys
            // solo — the DIAL fell to its last rung: no friend was reachable so we are playing your own
            //  shelf rather than sitting silent (Radio_dial, 2026-08-08).  Distinct from `own`, which is
            //   the listener CHOOSING their own records; solo is the radio saying nobody else was there.
            //    Cleared in Radio_open the moment a friend's track actually opens.
            solo:   (sc.solo as string) ?? '',
            soloBy: (sc.solo_by as string) ?? '',
            first:  ((sc.Radio ?? 'off') === 'off') && !sc.title && !+(sc.played ?? 0),
            stock,
            // the heist gesture's ✓ tell (the human 2026-07-28 "keep what you're hearing"): Radio_keep
            //  stamps n.c.kept[seed] (runtime, never snapped) so the ⇊ reads back as kept for this track.
            keptThis: !!(n?.c?.kept && n?.c?.rec?.sc?.id && n.c.kept[n.c.rec.sc.id]),
            // THE ♥ READS THE LEDGER, not a runtime mirror (2026-09-04).  `n.c.liked` dies with the process,
            //  so after a reload the heart went hollow while the ask it stood for was still standing — the
            //   button saying the opposite of the durable truth.  The mirror stays as the instant tell on
            //    the press itself (the ledger probe is a walk; the mirror is already in hand).
            // ⚠ THE PROBE MUST USE THE PUB THE WRITE USED (2026-09-10 — "they should be lovable").
            //  `Radio_like` records the take as `by = n.sc.by || me`, so a track with no `by` — a POOL
            //   item, or anything of one's own, where there is no friend to name — lands in the ledger
            //    under ME.  This probe used to be GATED on `n.sc.by`, so for exactly those tracks it
            //     never ran: the heart lit from `n.c.liked` alone, which dies with the process, and the
            //      love went hollow on the next reload while the durable take sat in the ledger
            //       unread.  Mirror the write (`by || me`) instead of requiring `by`.
            likedThis: !!(
                (n?.c?.liked && n?.c?.rec?.sc?.id && n.c.liked[n.c.rec.sc.id]) ||
                (n?.c?.rec?.sc?.id && (H as any)?.Heard_taken?.(
                    n?.c?.w,
                    (H as any)?.Radio_pub?.(n?.c?.w),
                    (H as any)?.Heard_take_pub ? (H as any).Heard_take_pub(n.c.rec, n?.sc?.by || (H as any)?.Radio_pub?.(n?.c?.w)) : (n?.sc?.by || (H as any)?.Radio_pub?.(n?.c?.w)),
                    (H as any)?.Heard_take_id ? (H as any).Heard_take_id(n.c.rec) : n.c.rec.sc.id))
            ),
        }
    })

    const mmss = (s: number) => {
        const m = Math.floor(s / 60), r = Math.floor(s % 60)
        return `${m}:${r < 10 ? '0' : ''}${r}`
    }
    const ICON: Record<string, string> = { off: '📻', digging: '⛏', playing: '♪', paused: '⏸', starved: '…' }
    // the three ways to be playing your own music, which want three different sentences.  `gathering` is
    //  the one that matters: a friend IS there and their bytes are in flight, so the honest line is a
    //   promise, not a lament — and saying "nobody online" here is a flat lie the listener can disprove
    //    by looking at their friends list.
    const soloWhy = (f: { solo: string, soloBy: string }) =>
        f.solo === 'gathering' ? `waiting on ${f.soloBy || 'a friend'}’s music` :
        f.solo === 'offline'   ? 'your friends are offline' :
        f.solo === 'norelay'   ? 'cannot reach the relay — your pocket' :
                                 'nobody online yet'
    // the progress RING (the bitsy player, 2026-08-09) on the r=26 circle.  The ring replaces the bar — a round cell wants round furniture.
    // AS DOTS (owner 2026-11-26: "made of dots that quickly fade in, rather than continuous line that crawls along").  RING_DOTS
    //  around the same r=26 circle, from 12 o'clock (the svg's -90° turn); each dot is skipped-head, heard, or still to come, and
    //   a dot turning lit fades in (.rf-dot transition) instead of a stroke creeping.
    const RING_DOTS = 36
    const ring_dots = Array.from({ length: RING_DOTS }, (_, i) => {
        const a = (i + 0.5) / RING_DOTS * 2 * Math.PI
        return { i, x: (30 + 26 * Math.cos(a)).toFixed(2), y: (30 + 26 * Math.sin(a)).toFixed(2) }
    })
    const dot_state = (i: number, skip: number, at: number, of: number) => {
        const whole = skip + of
        if (!(whole > 0)) return ''
        const p = (i + 0.5) / RING_DOTS
        if (p < skip / whole) return 'skip'
        return p < (skip + Math.min(at, of)) / whole ? 'lit' : ''
    }
    // ── THE POSE (2026-08-10, the owner: *"the radio should display as a play button (like Door
    //  becomes only a Door icon)"*).  Same `.c.pose` seam DoorFace reads: the commissioner stamps
    //   `small` on a bud and `big` on the belly, and a bud renders ONE GLYPH — not a folded player,
    //    not a player with its chips hidden.  Defaults to `big`, so any glass that does not pose its
    //     cells gets exactly the face it got before this existed.
    let pose = $derived.by(() => { void H?.version; void tick; return String(n?.c?.pose ?? 'big') })
    let small = $derived(pose === 'small')
    // ── PEERLESS: put the invite forward, right here (the owner 2026-08-28: *"in this case of being new
    //  and peerless they have the invite button put forward, on the Radio UI even? next to the local
    //   playing origin sayer"*).  We removed the fullscreen beg-to-share, so a new listener lands straight
    //    in the app playing their own shelf — and the one thing they still need, a way to bring a friend, now
    //     sits beside the ♪ LOCAL badge instead of greeting them at the door.  `door_friends === 0` is a
    //      COUNTED zero (stamped by standup, same read the Butler used) — `=== 0`, never `!x`, so it stays
    //       dark until the ghost has actually counted, rather than flashing on every boot's pre-count.  The
    //        button navigates to the Door cell (Sounditron_focus, world-resolved) where the QR + paste live.
    let peerless = $derived.by(() => { void H?.version; void tick; return (H?.c as any)?.door_friends === 0 })
</script>

<svelte:window onclick={outside_close} />

<!-- SMALL IS THE WHOLE FACE, not a folded player (DoorFace's discipline, same reason): one early
     return, so a bud does not mount the transport, the ring, the friend-pool census or the 1s clock —
     and a single branch is the only way to be sure of that by reading it.  The glyph reports STATE:
     ▶ when it is playing (press the cell to come back to it), ▷ when it is not. -->
{#if small}
    <div class="rf rf-bud" class:on={face.state === 'playing'}
         title={face.state === 'playing' ? 'the player — press to come back to it' : 'the player'}>{face.state === 'playing' ? '▶' : '▷'}</div>
{:else}
<div class="rf" class:on={face.state === 'playing'}>
    <!-- THE BITSY PLAYER (the owner 2026-08-09: "pop the player visual for something more
         individual bitsy and layoutable").  The old face was a left-aligned text column — the
         worst shape for a round room.  Now every piece is its OWN small object: the title a
         pill, the artist a pill, each stat a chip — and the transport is a round cluster with
         the PROGRESS RING around the skip button (a round cell wants round furniture; the bar
         is retired).  Composed centre-out, so the foam seat's inscribed box fills gracefully. -->
    <!-- no glyph on the title (the owner 2026-08-11): the state already reads off the transport
         button (⏸/▶) and the ring, so a ♪ in front of the track name was furniture competing with
         the one thing the pill is for.  ICON is kept — the bud pose and any future chip may want it. -->
    <div class="rf-title chip">{face.title ?? 'the radio'}</div>
    {#if face.artist}<button class="rf-artist chip" onclick={toggle_dirs}
        title={show_dirs ? 'hide the folders it came from' : 'show the folders it came from'}>{face.artist}</button>{/if}
    <!-- the folders, stepped in one level each; shown anyway when there is no artist to click -->
    {#if face.dirs.length && (show_dirs || !face.artist)}
        <div class="rf-dirs">
            {#each face.dirs as d, i (i)}<div class="rf-dir" class:rf-file={i === face.dirs.length - 1} style:padding-left={(i * 0.7) + "em"}>{d}</div>{/each}
        </div>
    {/if}
    <!-- WEIGHTED BY WHAT YOU REACH FOR (the human 2026-08-07: "pause should be small, next big, star not
         at all ... and heist big").  SKIP is the heart of the cluster wearing the ring; pause is a small
         satellite left, KEEP a satellite right (friend tracks only — your own you already hold; ⇊ mints
         a %Keep, ✓ is the tell it took, n.c.kept runtime). -->
    <div class="rf-transport">
        <button class="rf-btn rf-small" onclick={() => (H as any)?.Radio_toggle?.(n)}
            title={face.state === 'playing' ? 'pause' : 'play'}>
            {face.state === 'playing' || face.state === 'digging' || face.state === 'starved' ? '⏸' : '▶'}
        </button>
        <div class="rf-hub">
            {#if face.of > 0}
                <!-- the ring tells the same story the bar did: a dim leading arc for the skipped
                     head (Ra_preview_offset), gold for what's been heard, all fractions of the
                     FULL track (skip + of).  Starts at 12 o'clock (the -90° rotation). -->
                <svg class="rf-ring" viewBox="0 0 60 60" aria-hidden="true">
                    {#each ring_dots as d (d.i)}
                        {@const st = dot_state(d.i, face.skip, face.at, face.of)}
                        <circle class="rf-dot" class:skip={st === 'skip'} class:lit={st === 'lit'} cx={d.x} cy={d.y} r="1.9"></circle>
                    {/each}
                </svg>
            {/if}
            <button class="rf-btn rf-heart" onclick={() => (H as any)?.Radio_skip?.(n)} title="next">⏭</button>
        </div>
        {#if face.by || n?.c?.rec?.sc?.of || (H as any)?.Ra_rec_pooled?.(n?.c?.rec)}
            <!-- REACTIONS (owner 2026-09-15): ♥ always loves (no unlove, no long-press, no sheet — the Pooling
                 cell appears after the first ♥ and explains the roads there); 👎 is Nay — out of the pool and
                 never drawn again, a heisted file untouched. A pooled track gets both — sc.of, or a whole-kept card
                 with no of (Ra_rec_pooled, 2026-11-11: those had lost both buttons). -->
            <button class="rf-btn rf-like" class:liked={face.likedThis} onclick={like}
                title={road_title()}>{face.likedThis ? '♥' : '♡'}</button>
            <button class="rf-btn rf-nay" class:armed={nay_armed} onclick={nay}
                title={nay_armed ? 'press again to cancel' : 'nay — not in my pool, never drawn again (2s to change your mind), then next'}>👎</button>

        {/if}
    </div>
    <!-- provenance badge, unmistakably (the human 2026-08-07: "the UI in the player should be clear its
         remote, or local") — its own object like everything else here. -->
    <!-- THE SOURCE CHIP (Siphon_todo P2): the provenance badge is also the source selector —
         pressing it cycles friends-first ⇄ SoundPool via Radio_source_next, which stamps
         sc.source on the %Radio particle; the dial obeys it (Radio_dial's pool rung). -->
    <!-- ONE CHOOSER OVER EVERY CHIP (owner 2026-09-05: "not every sourcechangebutton click opens that menu").
         The first cut hung the menu on the from-a-friend chip only, so on ♪ SOUNDPOOL or ♪ LOCAL a press still
         did the old blind flip.  Now the wrapper + menu sit OUTSIDE the variant fork: whatever the chip says,
         a press opens the chooser whenever there is more than one place to listen from (friends + the pool),
         and only a one-source tab keeps the flip.  UPWARDS because the chip sits at the foot of the face. -->
    {#if face.source === 'pool' || face.by || (face.title && face.state !== 'off' && face.state !== 'digging')}
        <div class="rf-srcwrap" bind:this={srcwrap}>
            {#if menu}
                <div class="rf-menu">
                    <!-- CREW, THEN FRIENDS — each group under its own small label (owner 2026-10-04), a label only when
                         both kinds are present (one group needs no heading). -->
                    {#each sources.filter((x: any) => !x.own) as s, i}
                        {#if sources.some((x: any) => x.crew) && sources.some((x: any) => !x.own && !x.crew)}
                            {#if i === 0 && s.crew}<div class="rf-menu-label">crew</div>{/if}
                            {#if !s.crew && (i === 0 || sources.filter((x: any) => !x.own)[i - 1]?.crew)}<div class="rf-menu-label">friends</div>{/if}
                        {/if}
                        <button class="rf-menu-row" class:rf-menu-on={s.aimed && face.source !== 'pool' && !face.own} onclick={() => aim_to(s.pub)}
                            title={s.needs_captain ? 'borrowed through your Captain — your Captain needs to come online to reach them' : s.borrow ? 'borrowed through your Captain — choosing takes the one seat, logging out anyone else in your crew listening to them' : s.live ? 'online now' : 'not heard from lately — the dial will pass over them'}>
                            <span class="rf-menu-dot" class:rf-menu-live={s.live}>●</span><span class="rf-menu-name">{s.name || s.pub.slice(0, 8)}{#if s.pool_only}<span class="rf-menu-pool"> · pool</span>{/if}</span><span class="rf-menu-n">{s.tracks}</span>
                        </button>
                        {#if s.bodies?.length > 1}<div class="rf-menu-bodies" title="their devices online now — ♪ holds their music, ◌ only a pool">{body_line(s.bodies)}</div>{/if}
                    {/each}
                    <!-- ROAMING IS A CHOICE TOO, and it is the default the pin overrides — so it is a row,
                         not the absence of one.  Without it a listener who pinned Grink has no way back. -->
                    <button class="rf-menu-row rf-menu-any" class:rf-menu-on={!aimed_by && face.source !== 'pool' && !face.own} onclick={aim_any}>any friend</button>
                    <!-- YOUR OWN RECORDS, as a row (owner 2026-09-06: "LOCAL isn't in the source list — only friends and
                         any friend and soundpool").  Radio_sources adds it last with own:1 when the shelf has something
                         playable; it wires to Radio_own_set (a setter) rather than an aim. -->
                    {#each sources.filter((x: any) => x.own) as s}
                        <button class="rf-menu-row rf-menu-any" class:rf-menu-on={!!face.own && face.source !== 'pool'} onclick={aim_own} title={s.tracks + ' of your own records playable'}>
                            <span class="rf-menu-name">♪ LOCAL</span><span class="rf-menu-n">{s.tracks}</span></button>
                    {/each}
                    <!-- ♪ SOUNDPOOL is a row again (2026-11-11, the owner: *"claims to have 11 tracks but doesn't appear as a possible
                         source"*).  It left on 2026-10-04 because a pooled track could only play through previews encoded onto the
                         phone; the file road (Radio_file_road) plays the pooled file itself, so a row stands whenever any do. -->
                    {#if pool_ok && pool_n}
                        <button class="rf-menu-row rf-menu-any" class:rf-menu-on={face.source === 'pool'} onclick={aim_pool} title={pool_n + ' pooled tracks playable on this device'}>
                            <span class="rf-menu-name">♪ SOUNDPOOL</span><span class="rf-menu-n">{pool_n}</span></button>
                    {/if}
                </div>
            {/if}
            {#if face.source === 'pool'}
                <button class="rf-src rf-src-local rf-src-pool" onclick={chip_press} title={chooser ? 'press to choose where to listen from' : 'press to flip to friends'}>♪ SOUNDPOOL</button>
                {#if !pool_ok}<button class="rf-src-sub rf-invite-link" onclick={() => page_nav(H, 'focus', 'Pooling')} title="open SoundPool">setup</button>
                {:else if !pool_n}<div class="rf-src-sub">{pool_c.cards ? pool_c.cards + ' pooled · none playable yet' : 'empty'}</div>{/if}
            {:else if face.by}
                <button class="rf-src rf-src-remote" class:rf-src-aimed={aimed_by} class:rf-src-dry={aim_dry} onclick={chip_press}
                    title={aim_dry ? '⚠ pinned to ' + aimed_by + ' — ' + aim_dry + ' — press to choose someone else' : chooser
                        ? (aimed_by ? 'pinned to ' + aimed_by + ' — press to choose someone else' : 'the source — press to choose who you are listening to')
                        : 'the source — press to flip friends | SoundPool'}
                    >{aim_dry ? '⚠ ' : aimed_by ? '' : 'from '}{aimed_by || face.byName || 'a friend'}</button>
                {#if by_row?.pool_only}
                    <div class="rf-src-sub rf-poolonly">only their pool <button class="rf-q" onclick={() => (pool_why = !pool_why)} title="what does that mean?">?</button></div>
                    {#if pool_why}<div class="rf-why">Copies they keep, not their own music — none of their sharing devices is online. A ♥ still counts: it lands in your pool now, and the original comes when one of theirs is back.</div>{/if}
                {/if}
            {:else if face.solo}
                <button class="rf-src rf-src-local" onclick={chip_press} title={chooser ? 'press to choose where to listen from' : 'the source — press to flip friends | SoundPool'}>♪ LOCAL · {soloWhy(face)}</button>
            {:else}
                <button class="rf-src rf-src-local" onclick={chip_press} title={chooser ? 'press to choose where to listen from' : 'the source — press to flip friends | SoundPool'}>♪ LOCAL — your music</button>
            {/if}
        </div>
    {/if}
    {#if !pool_ok && pool_wanted && face.source !== 'pool'}
        <button class="rf-src-sub rf-invite-link" onclick={() => page_nav(H, 'focus', 'Pooling')} title="open SoundPool">SOUNDPOOL setup</button>
    {/if}
    <!-- THE INVITE, PUT FORWARD FOR A PEERLESS LISTENER — sits right under the ♪ LOCAL sayer, because
         "playing your own record, alone" is the exact moment bringing a friend is the obvious next move.
         Shows only on a counted-zero friend count, and only while something local is actually saying so
         (the same visibility as the local badge above), so it never nags a tab that has friends or a
         player sitting off.  Press → the Door cell, where the invite QR + paste already live.
         WORDED AS A FACT WITH A DOOR IN IT (the owner 2026-08-28: "have the thing by LOCAL say
          'no peers ever, [invite some]' where invite some is a link to the Door"). -->
    {#if peerless && face.by == null && face.title && face.state !== 'off' && face.state !== 'digging'}
        <div class="rf-src rf-src-local">no peers ever, <button class="rf-invite-link" onclick={() => page_nav(H, 'focus', 'Door')}
            title="bring a friend in to listen together (opens the Door, where the invite QR lives)">invite some</button></div>
    {/if}
    {#if face.note}<div class="rf-note">{face.note}</div>{/if}
    <!-- terse on purpose (the owner 2026-08-21: "I'd like this message to just be '!tape'") — the
         endgame advance in Radio_pump_tick means a starve you actually SEE is now the rare mid-track
         kind, and a two-character bang reads faster than a sentence ever did. -->
    {#if face.state === 'starved'}<div class="rf-note">!tape</div>{/if}
    <!-- the small facts, each its own chip: the moving clock, then drops.  "N played" and
         "⚯ N on the dial" are GONE (the owner 2026-08-09: *"remove the '9 played' and '24 on the
          dial' from the %Radio cell, I don't care"*) — bookkeeping the listener never asked for.
         `face.played`/`face.pool` stay computed: `first` still forks on played, and the first-time
         chip still says how many tracks are ready — that one is an INVITATION, not a ledger. -->
    <div class="rf-chips">
        {#if face.of > 0}
            <!-- THE CLOCK IS HIDDEN (the owner 2026-08-11, quoting what it rendered: "0:00 + 0:00 /
                 1:00").  Numbers-as-time is the least round thing in a round room, and the ring
                 already says how far through we are.  Commented, not deleted — `mmss`, `face.at`,
                 `face.skip` and `.rf-clock`/`.rf-skiptime` all stay, so putting it back is
                 uncommenting this one span.
            <span class="rf-chip rf-clock">
                {#if face.skip > 0}<span class="rf-skiptime">{mmss(face.skip)} +</span> {mmss(face.at)} / {mmss(face.skip + face.of)}{:else}{mmss(face.at)} / {mmss(face.of)}{/if}
            </span>
            -->
            <!-- AND THE DROPS CHIP IS GONE TOO (the owner 2026-08-11: *"I don't need the Radio to say
                 '5 drops'"*) — the third and last of the ledger chips, going the same way as "N played"
                  and "⚯ N on the dial" for the same reason: a count of lost packets is something the
                   listener can neither act on nor want, and the audio itself already reports a drop
                    better than a number can.  `face.drops` stays computed (it is a real fact, and the
                     diagnostics still read it); only the chip left.
            {#if face.drops > 0}<span class="rf-chip">{face.drops} drops</span>{/if}
            -->
        {:else if face.state === 'digging' && !face.note && dig_long}
            <!-- 'digging' also spans the decode of a track already picked (a pool lofi after quick Nexts) — that is loading, not looking -->
            <span class="rf-chip">{face.title ? 'loading…' : face.own ? 'digging your crates…' : 'looking for a friend to play…'}</span>
        {:else if face.first}
            <!-- OWN-RADIO FIRST (the owner 2026-08-28: "should just get on with your own Radio ASAP") —
                 a stocked shelf is an invitation to press play NOW, never a waiting room for a friend. -->
            <span class="rf-chip">{face.pool > 0 ? `▶ plays your friends' music — ${face.pool} ${face.pool === 1 ? 'track' : 'tracks'} ready` : face.stock > 0 ? `▶ your own records — ${face.stock} ready to play` : face.friends > 0 ? `nothing on the shelf yet — ${face.friends === 1 ? 'your friend\'s' : 'your friends\''} music is on its way` : 'nothing on the shelf yet — the Door invites a friend, or opens a folder of your own'}</span>
        {/if}
    </div>
</div>
{/if}

<style>
    /* SMALL — THE PLAY BUTTON, and nothing else.  Intrinsic box on BOTH axes (no height:100%, which
       would measure the mold this face is sitting in and hand the layout an aspect that is not a fact
       about anything — see DoorFace's note, where that was a bug you could see). */
    .rf.rf-bud { font-size: 30px; line-height: 1; padding: 2px; color: #8d8da8; }
    .rf.rf-bud.on { color: #cfe8c0; }
    /* THE BITSY LAYOUT — a centred column of individual objects, sized for a round room. */
    .rf {
        pointer-events: none;
        width: max-content;
        max-width: 240px;
        padding: 6px 8px;
        font-family: ui-rounded, 'Trebuchet MS', sans-serif;
        color: #e8dcc0;
        text-align: center;
        display: flex; flex-direction: column; align-items: center; gap: 3px;
    }
    /* every piece is its own small object */
    .chip {
        background: rgba(16, 28, 36, 0.78);
        border: 1px solid rgba(217, 160, 38, 0.28);
        border-radius: 999px;
        padding: 2px 10px;
    }
    .rf-title { font-size: 12px; font-weight: 700; overflow-wrap: anywhere; max-width: 100%; }
    .rf-artist { font-size: 10px; opacity: 0.85; padding: 1px 8px; cursor: pointer; font: inherit; font-size: 10px; color: inherit;
                 pointer-events: auto; }   /* opts back in through the .rf overlay's pointer-events:none, like every control here */
    /* selectable: opts back in through the overlay (pointer-events) and past any inherited user-select:none */
    .rf-dirs { font-size: 9px; opacity: 0.7; text-align: left; max-width: 100%; line-height: 1.35;
               pointer-events: auto; user-select: text; -webkit-user-select: text; cursor: text; }
    .rf-dir { overflow-wrap: anywhere; }
    .rf-dir::before { content: '📁 '; opacity: .6; }
    .rf-dir.rf-file::before { content: '♪ '; }
    .rf-dir.rf-file { opacity: .85; }
    .rf-transport { display: flex; align-items: center; gap: 10px; margin: 3px 0 1px; }
    .rf-btn {
        pointer-events: auto;
        cursor: pointer;
        background: #1a2f38;
        color: #e8dcc0;
        border: 1px solid #d9a026;
        border-radius: 50%;
        width: 34px;
        height: 34px;
        font-size: 14px;
        line-height: 1;
        flex: none;
    }
    .rf-btn:hover { background: #d9a026; color: #04202a; }
    /* the hub: the constant verb wears the progress ring */
    .rf-hub { position: relative; width: 56px; height: 56px; flex: none; }
    .rf-heart { position: absolute; inset: 8px; width: 40px; height: 40px; font-size: 17px; }
    .rf-ring { position: absolute; inset: 0; width: 100%; height: 100%; transform: rotate(-90deg); pointer-events: none; }
    .rf-dot { fill: #1a2f38; transition: fill 220ms ease-out, opacity 220ms ease-out; }
    .rf-dot.skip { fill: #3a4a52; }
    .rf-dot.lit { fill: #d9a026; }
    .rf-small { width: 24px; height: 24px; font-size: 10px; opacity: 0.8; }
    .rf-small:hover { opacity: 1; }
    .rf-src-sub { display: block; margin-top: -2px; font-size: .78em; opacity: .75; letter-spacing: .3px; }
    .rf-keep { width: 30px; height: 30px; font-size: 12px; }
    .rf-like { width: 30px; height: 30px; font-size: 14px; }
    /* smaller than ♡ beside it (owner 2026-11-12: "make the Nay button smaller") — a refusal, not the main gesture */
    .rf-nay { opacity: .55; font-size: .7em; width: 24px; height: 24px; align-self: center; }
    .rf-nay:hover { opacity: 1; }
    .rf-nay { transition: background-color .25s linear, opacity .25s; border-radius: 6px; }
    .rf-nay.armed { opacity: 1; background-color: #b8484a; transition: background-color 2s linear, opacity .25s; }
    .rf-like.liked { background: #6b2e3a; border-color: #c75777; color: #ffeaf0; }
    .rf-keep.kept { background: #2e6b3a; border-color: #57c777; color: #eafff0; }
    .rf-keep.kept:hover { background: #57c777; color: #04202a; }
    .rf-note { font-size: 9px; opacity: 0.6; font-style: italic; }
    .rf-src {
        display: inline-block; padding: 1px 7px; border-radius: 999px;
        font-size: 0.72em; letter-spacing: 0.04em; font-weight: 600;
    }
    /* the badge is now ALSO a button (the source chip) — keep its badge look, add the hand */
    button.rf-src { pointer-events: auto; cursor: pointer; font-family: inherit; }
    button.rf-src:hover { filter: brightness(1.25); }
    .rf-src-remote { background: rgba(127, 200, 232, 0.16); color: #8fd0ee; border: 1px solid rgba(127, 200, 232, 0.4); }
    /* PINNED reads as a filled chip, not a differently-worded one: "⦿ Grink" and "from Grink" must be
       distinguishable at a glance from across the room, which is the whole point of a badge. */
    .rf-menu-label { font-size: 8px; letter-spacing: 0.12em; text-transform: uppercase; opacity: 0.5; padding: 4px 8px 1px; }
    .rf-src-aimed { background: rgba(127, 200, 232, 0.34); color: #d8f0ff; border-color: rgba(127, 200, 232, 0.75); }
    .rf-src-dry { background: rgba(224, 150, 94, 0.18); color: #f0c8a8; border-style: dashed; border-color: rgba(224, 150, 94, 0.7); }
    /* the upward chooser.  `position:absolute; bottom:100%` is the "but upwards" — anchored to the chip so
       it tracks wherever the glass puts the face, and pointer-events re-armed because the .rf overlay is
       pointer-events:none (the glass must stay pannable; only controls opt back in). */
    .rf-srcwrap { position: relative; display: inline-block; pointer-events: auto; }
    .rf-menu {
        position: absolute; bottom: 100%; left: 0; margin-bottom: 5px; z-index: 5;
        display: flex; flex-direction: column; gap: 1px; min-width: 132px;
        padding: 3px; border-radius: 8px;
        background: rgba(6, 24, 32, 0.96); border: 1px solid rgba(127, 200, 232, 0.4);
        box-shadow: 0 6px 18px rgba(0, 0, 0, 0.55);
    }
    .rf-menu-row {
        pointer-events: auto; cursor: pointer; font-family: inherit;
        display: flex; align-items: center; gap: 5px; width: 100%;
        padding: 3px 6px; border: none; border-radius: 5px;
        background: none; color: #8fd0ee; font-size: 0.72em; font-weight: 600;
        letter-spacing: 0.04em; text-align: left; white-space: nowrap;
    }
    .rf-menu-row:hover { background: rgba(127, 200, 232, 0.18); color: #d8f0ff; }
    .rf-menu-on { background: rgba(127, 200, 232, 0.26); color: #d8f0ff; }
    .rf-menu-name { flex: 1; }
    .rf-menu-pool { opacity: .6; font-weight: 400; }
    .rf-menu-bodies { font-size: .72em; opacity: .6; padding: 0 10px 4px 24px; text-align: left; }
    .rf-poolonly { pointer-events: auto; }
    .rf-q { pointer-events: auto; font: inherit; font-size: .95em; line-height: 1; padding: 0 5px; margin-left: 3px; border-radius: 50%;
        border: 1px solid currentColor; background: none; color: inherit; cursor: pointer; opacity: .85; }
    .rf-why { pointer-events: auto; user-select: text; font-size: .74em; line-height: 1.35; max-width: 22em; margin: 3px auto 0; opacity: .85; }
    /* the dot is presence and nothing else — a dim dot is "not heard from lately", which is a real row
       worth showing (their tracks are still mirrored) rather than one worth hiding. */
    .rf-menu-dot { font-size: 0.7em; opacity: 0.28; line-height: 1; }
    .rf-menu-live { opacity: 1; color: #7fd8a0; }
    .rf-menu-n { opacity: 0.55; font-weight: 400; }
    .rf-menu-any { color: #b6c9a8; }
    .rf-menu-any:hover { background: rgba(182, 201, 168, 0.18); color: #e6f0dd; }
    .rf-src-local  { background: rgba(182, 201, 168, 0.13); color: #b6c9a8; border: 1px solid rgba(182, 201, 168, 0.32); }
    /* the peerless invite nudge — a plain sentence with a warm link in it ("no peers ever, invite some"),
       the link a real button that opts pointer-events back in through the .rf overlay's
       pointer-events:none shield.  Sits just under the ♪ LOCAL badge, quiet enough not to fight the
       player but present enough to be the obvious next move. */
    .rf-invite-link {
        pointer-events: auto; cursor: pointer;
        display: inline; padding: 0 2px; margin: 0;
        font-size: inherit; font-weight: 600;
        background: none; border: none;
        color: #e9b84e; text-decoration: underline; text-underline-offset: 2px;
    }
    .rf-invite-link:hover { color: #ffd76e; }
    /* the small facts file in a wrapping row of chips, each its own object */
    .rf-chips { display: flex; flex-wrap: wrap; justify-content: center; gap: 3px; max-width: 100%; }
    .rf-chip {
        font-size: 9px; opacity: 0.85; white-space: normal; text-align: center; max-width: 30em;   /* a long teaching line wraps rather than spilling off the page */
        background: rgba(16, 28, 36, 0.6); border: 1px solid rgba(217, 160, 38, 0.16);
        border-radius: 999px; padding: 1px 7px;
    }
    /* pairs with the hidden clock chip above — uncomment both together, or svelte-check
       correctly calls this an unused selector.
    .rf-skiptime { opacity: 0.55; } */
    .on .rf-title { color: #ffd869; }
</style>

<script lang="ts">
    import { page_nav } from "$lib/O/ui/page_nav"
    import { calm_watch } from "./calm"
    calm_watch()   // measure the fps once; under ~40 the glow below is switched off (calm.ts)
    import { lifewatch } from './micro/lifetell'   // DIAGNOSTIC — strip with the rest of the remount probes
    import InvitePanel from './InvitePanel.svelte'
    import { folder_capable, open_folder_again } from './boot_gate.svelte.ts'
    import { invite_pending, invite_pending_clear } from '$lib/boot'
    import { concap_drop, socklog_armed } from '$lib/O/sockcap'
    import { pier_marks } from './pier_marks'
    import DeleteX from './micro/DeleteX.svelte'   // the confirmey delete (arm → "forget?" → confirm)
    // DoorFace — WHO AM I and WHO'S WITH ME, floating in the glass: the identity + front-door
    //  arc as the prioritised, for-the-user's-eyes face (the human's ?Iz ask, 2026-07-19).
    //   Mounted by Cytui on the %Door particle (glass_kinds.ts).  Everything here reads LIVE
    //    House state — the particle is only the cell anchor:
    //     · the self: Swarm_live_self (nick · prepub8 · born, with a ✨ badge on born-today)
    //     · the door: H.c.door — InvitePanel's landing beacon (a scanned ?Iz verifying,
    //        auto-joining, sealed) — runtime .c, never snapped
    //     · the friends: sealed %Piers with their Music grant, records boast, and the pulse
    //        liveness dot (pier.c.heard_at — green within 12s, dim beyond: a reloaded tab
    //         goes dim HERE, in the other client's glass)
    let { n, H } = $props()

    // DIAGNOSTIC (2026-08-04, the KeepFace remount hunt — strip with the rest of the probes): the
    //  second CONTROL rung, a face whose source particle the DOWNLOAD never touches.  If Door's
    //   serial climbs too, nothing about the churn is Repli-data-driven — it's the glass rebuilding.
    lifewatch(H, 'face:Door', () => 'door')

    let tick = $state(0)
    $effect(() => {
        const iv = setInterval(() => { tick++ }, 1000)
        return () => clearInterval(iv)
    })

    // THE SELF IS LATCHED (2026-11-12, owner: "the Invite cell vanishes after 1s! … the one with the QRcode").  Swarm_live_self()
    //  can throw or return null for a moment mid-Atime (every `🪪 account mirrored` save, ~1.5s apart on b8bc) — and a null self here
    //   means no prepub, so `{#if face.prepub}` unmounted InvitePanel and its freshly-minted QR with it, then remounted it empty.  The
    //    identity never un-exists, so the last real one stands in for a blip (InvitePanel's own latch, same reason).  Plain let, not
    //     $state: a derive may write it, and nothing should re-run off it.
    let self_latch: any = null
    let face = $derived.by(() => {
        void H?.version
        void tick
        let self: any = null
        try { self = typeof H?.Swarm_live_self === 'function' ? H.Swarm_live_self() : null } catch { self = null }
        if (self) { self_latch = self } else { self = self_latch }
        const today = new Date().toISOString().slice(0, 10)
        const door = (H?.c?.door ?? {}) as any
        let friends: any[] = []
        try {
            if (self && typeof H?.Swarm_peering === 'function') {
                // FAMILY SUPERSEDES FRIENDSHIP (owner 2026-08-31: both tabs listed "you" / "captain
                //  Grav you" among the piers — each body seeing its own family, husk included, dressed
                //   as friends).  A pier whose key matches a roster %Body — or my own soul (the redeem
                //    husk) — is a ceremony RAIL: its grants still ground the Posts, but the Door shows
                //     those people in the family box, never the pier list.  Prefix-compare, the
                //      prepub-vs-full-pub law.
                const fam_pubs = ((typeof H?.Swarm_body_roster === 'function' ? H.Swarm_body_roster(self) : []) as any[])
                    .map((b: any) => String(b?.sc?.pub ?? '')).filter(Boolean)
                fam_pubs.push(String(self?.sc?.prepub ?? ''))
                const kin = (p: any) => {
                    const keys = [String(p?.sc?.pub ?? ''), String(p?.o({ Peering: 1 })?.[0]?.sc?.pub ?? '')].filter(Boolean)
                    return keys.some(k => fam_pubs.some(fp => fp && (k.startsWith(fp) || fp.startsWith(k))))
                }
                friends = ((H.Swarm_peering(self)?.o({ Pier: 1 }) ?? []) as any[]).filter((p: any) => !kin(p)).map((p: any) => {
                    // presence in three honest rungs off heard_at (their pulse heartbeat, ~5s):
                    //  here (<15s ≈ 2 missed pulses) · fading (<45s) · away.  The old 12s window
                    //   flickered on one dropped pulse — "doesn't seem reliable", the human.
                    const ago = p.c?.heard_at ? Math.round((Date.now() - p.c.heard_at) / 1000) : null
                    const rung = ago == null ? 'away' : ago < 15 ? 'here' : ago < 45 ? 'fading' : 'away'
                    // SEAL COMPLETENESS — the half-seal, made visible (Radio_todo §0.9, 2026-08-06).
                    //  A whole %Pier holds BOTH grants: one signed by them, one signed by me.  Hold
                    //   only one and the link SILENTLY half-works — asks leave, answers die on the
                    //    doorstep ("🛰☠ deliver: no Pier"), and both ends read as merely SLOW.  That
                    //     cost a live evening, and `runner_ask world` could see it in one line while
                    //      the glass could not.  So the glass says it too: "sealing — 1 of 2".
                    //  Matched by PREFIX because `by` rides as a prepub here and a full pub elsewhere
                    //   (the grant mint form-matches whichever the beacon carried) — a prefix compare
                    //    is true for both and cannot false-positive across two different keys.
                    const my_pre = String(self?.sc?.prepub ?? '')
                    const their_pre = String(p.sc.pub ?? '')
                    const grants = (p.o({ Grant: 1 }) as any[])
                    const has = (who: string) => !!who && grants.some(g => {
                        const by = String(g.sc.by ?? '')
                        return by.startsWith(who) || who.startsWith(by)
                    })
                    const mine_ok = has(my_pre), theirs_ok = has(their_pre)
                    const seal = (mine_ok && theirs_ok) ? 2 : (mine_ok || theirs_ok) ? 1 : 0
                    return {
                        seal,
                        seal_missing: seal === 1 ? (mine_ok ? 'they never granted back' : 'we never granted back') : null,
                        pub: String(p.sc.pub),
                        name: String(p.sc.friendly || String(p.sc.pub).slice(0, 8)),
                        // split so the row can show "Gwop eed831f1" — friendly prominent, prepub small (owner
                        //  2026-08-31).  friendly '' when unnamed (then only the pub8 shows, once).
                        friendly: p.sc.friendly ? String(p.sc.friendly) : '',
                        pub8: String(p.sc.pub).slice(0, 8),
                        // a MyCave pier is your OWN device (a Cave), not a friend — quietly marked 🔗 so it
                        //  doesn't read as a stranger.  The adopt ceremony itself lives in the Link cell now.
                        cave: !!p.o({ Grant: 'MyCave' })[0],
                        music: !!p.o({ Grant: 'Music' })[0],
                        records: p.o({ IveGot: 1, by: 'records' })[0]?.sc?.count,
                        // THEIR DEVICES ONLINE (owner 2026-11-28 — the crew view on their boast, Swarm_crew_live): a friend is
                        //  a crew too; each body heard lately, ♪ when it holds music, ◌ when only a pool.
                        devices: ((H as any).Swarm_crew_live?.(null, p) ?? []).map((b: any) => (b.name || b.post || String(b.pub).slice(0, 6)) + (b.records ? ' ♪' : b.pocket ? ' ◌' : '')),
                        rung,
                        ago,
                        // RETIRED = every feature NotGrant-revoked (Swarm_pier_forget).  The Pier row stays in
                        //  the ledger as history, but the Door stops SHOWING it — "we don't need too much in
                        //   there" (owner 2026-08-29, six dead Incognito link-test piers cluttering the list).
                        // STATED ONCE (2026-09-07, Social_demarcation §2.0): this face used to carry its own
                        //  definition, and it was NARROWER than the truth in two ways that HID LIVE ROWS —
                        //   it tested only Music|MyCave, so a **MyCaptain** link rail (the Cave that adopted a
                        //    Captain) and a **Crew**-granted pier with no Music both read as retired and
                        //     vanished from the Door.  `Swarm_pier_retired` is the one definition: positive
                        //      evidence only (a %NotGrant stands, or a link stamp was unlinked) AND nothing
                        //       still live across Music|Crew|linklive — so a nascent pier mid-seal shows too,
                        //        which is right: it is a friendship becoming, not one that ended.
                        retired: (H as any).Swarm_pier_retired
                            ? !!(H as any).Swarm_pier_retired(p)
                            : !((H as any).Swarm_pier_live?.(p, 'Music') || (H as any).Swarm_pier_live?.(p, 'MyCave')),
                    }
                }).filter((f: any) => !f.retired)
            }
        } catch { friends = [] }
        // SORTED BY TIER THEN STABLE PUB (2026-08-29, fix for the thrash bug).  The original sort
        //  used raw `ago` (seconds since last pulse), which changed every tick for every connected
        //   peer — the comparator produced a new ordering each second and the list shuffled constantly.
        //  The fix: bucket into tiers (here=0 · fading=1 · away=2) from the ALREADY-COMPUTED `rung`
        //   and sort by tier first, then by `pub` (stable string) within a tier.  Peers move between
        //    tiers only when the rung thresholds (15s / 45s) are crossed — a coarser, deliberate
        //     reorder — and within a tier the list never jumps.  The owner's intent (most-recent-first)
        //      is preserved at the tier level.
        const tier = (f: any) => f.rung === 'here' ? 0 : f.rung === 'fading' ? 1 : 2
        friends.sort((a, b) => {
            const dt = tier(a) - tier(b)
            if (dt !== 0) return dt
            return String(a.pub) < String(b.pub) ? -1 : String(a.pub) > String(b.pub) ? 1 : 0
        })
        // MY OWN TIME-ALIVE, folded in beside the peers (the human's §0.9 trim, 2026-08-06: "move
        //  the time-alive/uptime readout INTO the list of Piers — it is networky, it belongs beside
        //   the peers rather than owning a cell").  It reads the SAME `.c.since` the retired
        //    UptimeFace read, off the %Uptime row in the radio world; `.c` so it resets on reload,
        //     which is exactly the point — a near-zero reading right after a reload is the "did my
        //      reload land?" tell, and it now sits next to the friends' own here/fading/away rungs
        //       so the whole liveness picture is ONE reading instead of two cells.
        let up: { label: string, fresh: boolean } | null = null
        try {
            const since = +((H as any)?.c?.radio_w?.o?.({ Uptime: 1 })?.[0]?.c?.since ?? 0)
            if (since) {
                const secs = Math.max(0, Math.round((Date.now() - since) / 1000))
                const h = Math.floor(secs / 3600), m = Math.floor((secs % 3600) / 60), s = secs % 60
                up = { label: h ? `${h}h ${m}m` : (m ? `${m}m ${s < 10 ? '0' : ''}${s}s` : `${s}s`), fresh: secs < 10 }
            }
        } catch { up = null }
        // THE FAMILY ROSTER (facet D — "Captain Grav and Cave Guw"): the soul's %Body rows, each an
        //  INSTANCE (role × name) of the one soul.  Read-only walk (Swarm_body_roster never mints);
        //   Swarm_body_mine marks which row is THIS body (computed off the body key, never a stored
        //    flag).  Shown only once a real division exists (≥2 rows) — a lone body says nothing.
        //     The name is the instance's own (name-gate name), the address its family seat.
        let family: any[] = []
        let flows: any[] = []   // the Plot's Mag-flows (standing %Reach rows), from → to
        // THIS body's own instance (facet D): its role + name-gate name, shown as a title badge so the
        //  header says WHO THIS DEVICE IS ("· CAVE Guw") beside the SOUL name (what friends see + edit).
        //   Null for a lone/undivided body — nothing to distinguish.
        let instance: any = null
        try {
            const roster = (typeof H?.Swarm_body_roster === 'function' ? H.Swarm_body_roster(self) : []) as any[]
            const mineRow = (typeof H?.Swarm_body_mine === 'function' ? H.Swarm_body_mine(self) : null) as any
            const minePub = mineRow?.sc?.pub ? String(mineRow.sc.pub) : ''
            const organsize = (row: any, kind: string) => {
                try { const o = (H as any)?.Swarm_organ_of?.(row, kind); return o ? +(o.sc?.tracks || 0) : null } catch { return null }
            }
            // THE CREW SHELF IS THE LEDGER (Crew_todo §3, live 2026-09-03: the %Body roster listed two
            //  "Captain Grav"s, a "Captain Grewp" that was the Cave's pre-merge self, and three dead Caves —
            //   grow-only gossip union, never a membership).  Once /Crew stands, the Door reads IT: one row
            //    per mate, role off the row, name + presence resolved by Swarm_crew_view; the roster only
            //     lends its organ sizes.  A pre-migration account (no /Crew) keeps the roster view below.
            const crewv = (typeof (H as any)?.Swarm_crew_view === 'function' ? (H as any).Swarm_crew_view(self) : []) as any[]
            const samek = (a: string, b: string) => !!(a && b && (a.startsWith(b) || b.startsWith(a)))
            if (crewv.length) {
                const meRow = crewv.find((m: any) => m.mine)
                if (meRow) instance = { role: meRow.role, name: meRow.name, prepub: meRow.prepub }
                family = crewv.filter((m: any) => !m.mine).map((m: any) => {
                    const brow = roster.find((b: any) => samek(String(b?.sc?.pub || ''), m.prepub) || (m.pub && samek(String(b?.sc?.pub || ''), m.pub)))
                    return {
                        role: m.role, name: m.name, pub: m.pub || m.prepub, prepub: m.prepub, pub8: m.pub8, addr: '', mine: false,
                        ago: m.ago, rung: m.rung, cert: !!m.cert, fresh: !!m.fresh,
                        pocket: brow ? organsize(brow, 'pocket') : null,
                        trove: brow ? organsize(brow, 'trove') : null,
                    }
                })
            } else {
            // UNGATED to a lone ROLED row (the owner's ruling): a Post is only ever conferred by a
            //  ceremony, so "CAVE Guw" deserves its badge even while the sibling's row hasn't arrived
            //   — a Cave that can't see its Captain yet should still know WHAT IT IS.  A truly
            //    undivided body has no %Body row at all and shows nothing, as before.
            if (mineRow && (roster.length >= 2 || mineRow.sc?.post)) {
                instance = { role: String(mineRow.sc?.post || 'body'), name: String(mineRow.sc?.name || '') }
            }
            if (roster.length >= 2) {
                // THE OTHERS ONLY (owner 2026-08-31: a greenlit "you" row is noise — the badge already
                //  says who I am).  Each sibling wears a presence rung off %Body `heard` — the standing
                //   particle the sibling pulse stamps — so "can the two of them see each other" has a
                //    visible answer: their dot is green because their pulse is landing HERE.
                const now_s = Math.floor(Date.now() / 1000)
                // THE PLOT (owner 2026-09-01: "the Plot is that box with all the semantics filled in"):
                //  each body a lane carrying its organ sizes (pocket/trove), read straight off the %Body
                //   row it describes.  organ replication (Swarm_organ_absorb) lands a sibling's sizes here,
                //    so the phone lane shows the laptop's trove.
                family = roster
                    .filter((b: any) => !(!!minePub && String(b?.sc?.pub || '') === minePub))
                    .map((b: any) => {
                        const heard = +(b?.sc?.heard || 0)
                        const ago = heard ? now_s - heard : null
                        return {
                            role: String(b?.sc?.post || 'body'),
                            name: String(b?.sc?.name || ''),
                            pub: String(b?.sc?.pub || ''),
                            pub8: String(b?.sc?.pub || '').slice(0, 8),
                            addr: String(b?.sc?.address || ''),
                            mine: false,
                            ago,
                            rung: ago == null ? 'away' : ago < 15 ? 'here' : ago < 45 ? 'fading' : 'away',
                            pocket: organsize(b, 'pocket'),
                            trove: organsize(b, 'trove'),
                        }
                    })
                // primary (bare seat) first, then by role then pub — stable, no per-tick shuffle
                family.sort((a, b) => (a.addr.includes('_') ? 1 : 0) - (b.addr.includes('_') ? 1 : 0)
                    || (a.role < b.role ? -1 : a.role > b.role ? 1 : (a.pub8 < b.pub8 ? -1 : 1)))
            }
            }
            // MY lane's organ (facet D badge grows into the Plot's own-lane sizes)
            if (instance && mineRow) {
                instance.pocket = organsize(mineRow, 'pocket')
                instance.trove = organsize(mineRow, 'trove')
            }
            // THE MAG-FLOWS (the Plot's arrows): the standing %Reach rows read straight off the peering —
            //  each a flow between bodies (from `by` → `to`), carrying its Mag (`of`) and live state.
            //   booked ⋯ / dispatched ⋯ / serving ↯ / arrived ✓ / refused ⚠.  Read-only walk.
            const glyph: Record<string, string> = { booked: '⋯', dispatched: '⋯', serving: '↯', arrived: '✓', refused: '⚠' }
            const nameFor = (key: string) => {
                if (!key) return ''
                const k = String(key)
                const hit = [...family, ...(instance ? [{ ...instance, addr: '', pub: minePub }] : [])]
                    .find((m: any) => (m.pub && (m.pub.startsWith(k) || k.startsWith(m.pub))) || m.role === k || m.addr === k)
                return hit ? (hit.name || hit.role || String(k).slice(0, 6)) : String(k).slice(0, 6)
            }
            const now_r = Math.floor(Date.now() / 1000)
            flows = ((H.Swarm_peering(self)?.o({ Reach: 1 }) ?? []) as any[]).map((r: any) => {
                const st = String(r?.sc?.state || 'booked')
                return {
                    of: String(r?.sc?.of || ''),
                    forv: String(r?.sc?.for || ''),
                    fromName: nameFor(String(r?.sc?.by || '')),
                    toName: nameFor(String(r?.sc?.to || '')),
                    state: st,
                    glyph: glyph[st] || '·',
                    ago: r?.sc?.at ? now_r - (+r.sc.at) : null,
                }
            })
        } catch { family = []; flows = [] }
        // THE 🧲 — where my hearts land (RemoteHeist_todo §4.2).  Shown only when there is a CHOICE (two or more
        //  bodies that can take originals: my Caves, and me if I hold a folder); the row wearing it is the big pile.
        let magnet = { show: false, at: '', can: [] as string[], lofi: false }
        try {
            const cands = ((H as any)?.Heard_magnet_candidates?.() ?? []) as any[]
            // lofi = how my hearts ARRIVE there (owner 2026-10-04): my own remembered heist default, stamped on each heart
            //  at the press and honoured by whichever body hauls it (Heard_take / Heard_haul_beat)
            const lofi = !!((H as any)?.Heist_defaults_get?.() ?? {}).lofi
            if (cands.length >= 2) magnet = { show: true, at: String((H as any)?.Heard_magnet?.((H as any)?.top_House?.()?.c?.radio_w) || ''), can: cands.map((r: any) => String(r.prepub)), lofi }
        } catch {}
        return {
            magnet,
            name: (self?.sc?.friendly || self?.sc?.nick) as string | undefined,
            named: !!self?.sc?.friendly,
            family,
            flows,
            instance,
            prepub: self?.sc?.prepub ? String(self.sc.prepub).slice(0, 8) : undefined,
            born: self?.sc?.born as string | undefined,
            newborn: !!self?.sc?.born && self.sc.born === today,
            // 🎧 LISTENING-ONLY (MobilenoFSA_todo §0 #3): this browser can't open a folder, so it's a
            //  radio terminal — and its identity is mortal (Dexie only) until Linked Devices travels
            //   it.  Read live off H.c.listen_only (set in Housing's boot-role branch); the badge is
            //    the one honest place that whisper lives.
            listen_only: !!((H as any)?.c?.listen_only || (H as any)?.top_House?.()?.c?.listen_only),
            door,
            friends,
            up,
        }
    })

    // ── THE PERSISTENCE ACK (Persistence_todo §5.3) — "an Invite should not be half-done and get
    //  lost": one glyph that says whether everything settled is actually ON DISK.  Reads the health
    //   card (Swarm_persist_diag), re-derived on the 1s tick so "settling…" resolves before your
    //    eyes.  Null (no glyph at all) when there's nothing to say: no identity yet, or a borrowed
    //     body that doesn't own the write (mirror_muted — the bare-name holder answers for disk).
    let settle = $derived.by(() => {
        void tick
        try {
            const d = (H as any)?.Swarm_persist_diag?.()
            if (!d) return null
            // THE "two of you" BADGE IS GONE (owner 2026-09-20: "pure noise all the time").  `d.stolen`
            //  fires off a REAL received frame (Swarm_note_theft, gated on pier_hello|swarm_hi|pulse) so
            //   it's never literally stale by the time it fires — but it can be minutes old by the time a
            //    human reads the badge, and Swarm_note_theft is separately known structurally blind to a
            //     genuine theft (Crew_todo §7.4h — any rostered sibling is trusted, full stop), so what's
            //      left is a banner that fires on ordinary multi-device presence and rarely means what it
            //       says. Swarm_stolen/Swarm_note_theft + the console line stay (real diagnostic signal,
            //        read via `runner_ask console`) — only the Door's own UI surface for it is removed.
            //  d.stolen is intentionally unread here now, so a stolen tick falls through to whatever the
            //   real settle state underneath actually is (settling/owed/settled), never masking it.
            if (d.mirror_muted) return null
            if (d.mirror_owed) return { state: 'owed' as const, why: d.settle_why }
            if (d.settle_owed || d.stash_saving) return { state: 'settling' as const, why: d.settle_why }
            const at = Math.max(+d.mirror_at || 0, +d.stash_durable_at || 0)
            if (at) return { state: 'settled' as const, at, why: d.settle_why }
            return null
        } catch { return null }
    })

    // ── THE BODIES LINE (Portability_todo §9) — which bodies of this soul stand where.  Three
    //  sources, all live and all soft: the cohort card (`top_House().c.cohort` — the boot census's
    //   one consumer contract: {primary, vessel, taken, lockless, at}; absent = no cohort ran,
    //    which is every Book and any API-less browser), the session address (`Swarm_address` —
    //     bare <prepub> or a <prepub>_N suffix after a Steal Back / non-primary standup), and the
    //      %Sibling roster on the identity's %Peering (cooperative co-holders — family, the thing
    //       that keeps the 👥 alarm honest).  Null unless there is ANOTHER body — a sibling tab or a
    //        division (≥2 %Body rows).  A LONE body is the unremarkable default whatever its address or
    //         primacy, and the Door spends no line on it ("there is no other yet").
    let bodies = $derived.by(() => {
        void H?.version
        void tick
        try {
            const ident = typeof H?.Swarm_live_self === 'function' ? H.Swarm_live_self() : null
            if (!ident) return null
            const coh = (H?.top_House?.()?.c?.cohort ?? null) as any
            const bare = String(ident.sc?.prepub ?? '')
            const addr = String(H?.Swarm_address?.(ident) ?? bare)
            const suffix = addr !== bare && addr.startsWith(bare + '_') ? addr.slice(bare.length) : ''
            const sibs = ((H?.Swarm_peering?.(ident)?.o({ Sibling: 1 }) ?? []) as any[]).map((s: any) => ({
                place: String(s.sc?.Sibling ?? ''),
                address: s.sc?.address ? String(s.sc.address) : '',
                role: s.sc?.duty ? String(s.sc.duty) : '',
            }))
            // NOTHING TO SAY UNTIL THERE IS ANOTHER BODY (the owner: *"there is no other yet"*).  "Which
            //  bodies stand where" is only news when MORE THAN ONE stands — a sibling tab, or a division
            //   (≥2 %Body rows).  A lone body says nothing even if it ran a cohort census, sits at a
            //    suffix, or holds the primary lock: those are its own private standup, not a multiplicity.
            const div = ((typeof H?.Swarm_body_roster === 'function' ? H.Swarm_body_roster(ident) : []) as any[]).length
            if (!sibs.length && div < 2) return null
            return {
                bare,
                addr,
                suffix,
                // PRIMACY IS THE SEAT, NOT THE LOCAL CENSUS (owner 2026-08-31: both tabs read
                //  "primary" — each machine's cohort census is alone in its own browser profile, so
                //   it can only ever crown itself).  The address IS the arbitrated truth: the relay
                //    granted exactly one body the bare name.  Bare seat → primary; a suffix → not.
                primary: addr === bare,
                lockless: !!coh?.lockless,
                vessel: coh?.vessel ? String(coh.vessel) : '',
                sibs,
            }
        } catch { return null }
    })
    // ── THE OTHER TABS OF YOU (2026-11-15, the owner: "manifest some info about Door / YOU being multiple").  Same identity,
    //  same browser: one tab holds your name (the bare seat — it shares your music and saves your account), the others stand
    //   at `…_N`, listen along, and save nothing; when the holder closes, one of them takes over (Swarm_cohort_heir).  Live off
    //    top.c.cohort_seen — the cohort channel's 10s beats (Swarm_cohort_stand); a beat older than 25s is a tab gone unheard.
    //     Null for the common case, a lone tab.
    let twins = $derived.by(() => {
        void tick
        try {
            const top = (H as any)?.top_House?.()
            const seen = (top?.c?.cohort_seen ?? {}) as Record<string, { addr: string, primary: number, at: number }>
            const now = Date.now()
            const live = Object.values(seen).filter(s => now - (+s.at || 0) < 25000)
            if (!live.length) return null
            const ident = typeof H?.Swarm_live_self === 'function' ? H.Swarm_live_self() : null
            const bare = String(ident?.sc?.prepub ?? '')
            const addr = String(H?.Swarm_address?.(ident) ?? bare)
            return { n: live.length + 1, holder: !!bare && addr === bare, addr: short_addr(addr, bare) }
        } catch { return null }
    })
    // an address, shortened for a tag: bare reads as the prepub8, a suffixed body as …_N —
    //  the suffix is the news, the prepub is already on the title line.
    function short_addr(a: string, bare: string) {
        if (!a) return ''
        if (a === bare) return a.slice(0, 8)
        if (bare && a.startsWith(bare + '_')) return '…' + a.slice(bare.length)
        return a.slice(0, 8)
    }

    // ── THE %Invite ROWS (Portability_todo §7/§9) — a landed invite is a visible THING.  The
    //  vivified %Invite particles live on the station world (Swarm_invite_note homes them there:
    //   export-blind, Book-blind), sc {Invite:<serial>, prepub, to, n, state}, state walking
    //    arrived → redeeming → (sealed|refused land later).  Read with a PURE o()[0] walk, never
    //     `Swarm_station_world()` — that verb is an oai and a probe on a 1s tick must not MINT the
    //      world it is asking about (the Swarm_probe_station ruling: "a probe that collects").
    let invites = $derived.by(() => {
        void H?.version
        void tick
        try {
            const A = H?.top_House?.()?.o?.({ A: 'Clustation' })?.[0]
            const w = A?.o?.({ w: 'Swarm' })?.[0]
            return ((w?.o?.({ Invite: 1 }) ?? []) as any[]).map((inv: any) => ({
                serial: String(inv.sc?.Invite ?? ''),
                prepub: inv.sc?.prepub ? String(inv.sc.prepub).slice(0, 8) : '',
                to: inv.sc?.to ? String(inv.sc.to) : '',
                n: inv.sc?.n ? String(inv.sc.n) : '',
                state: String(inv.sc?.state ?? 'arrived'),
                why: inv.sc?.why ? String(inv.sc.why) : '',
                waited: inv.c?.redeem_at ? Math.round((Date.now() - inv.c.redeem_at) / 1000) : 0,
            // a MyCave invite IS the device-link ceremony — that lives whole in the Link cell now, so its
            //  worker row here is a fossil of the earlier course (owner 2026-08-30: "`✉ #65 MyCave …
            //   redeeming` — this line in Door should have been tidied away").  Friend invites still show.
            })).filter((inv: any) => inv.to !== 'MyCave')
        } catch { return [] }
    })

    function invite_cancel(serial: string) {
        try { (H as any)?.Swarm_invite_cancel?.(serial) } catch {}
        // …and stop keeping it for the next reload (boot.ts invite_pending) — the ✕ is the person concluding it
        try { const p = invite_pending(); if (p && String((H as any)?.Swarm_token_parse?.(p.iz)?.serial) === String(serial)) invite_pending_clear(p.iz) } catch {}
        try { (H as any)?.top_House?.()?.bump_version?.() } catch {}
    }
    // the Door's "open a folder" (boot_gate.open_folder_again): the picker starts inside this click, a grant reloads
    const can_folder = folder_capable()
    let folder_err = $state('')
    function folder_again() {
        folder_err = ''
        open_folder_again(H).then((er) => { folder_err = er }).catch((e) => { folder_err = String(e) })
    }
    function invite_retry(serial: string) {
        try { void (H as any)?.Swarm_invite_retry?.(serial) } catch {}
    }
    // the 🧲 moves: it only sets the default for the NEXT heart (a heart already pressed keeps its 'to').
    function magnet_to(prepub: string) {
        try { (H as any)?.Heard_magnet_set?.(prepub) } catch {}
        try { (H as any)?.top_House?.()?.bump_version?.() } catch {}
    }
    // LOFI beside the lit 🧲: flips my remembered heist default, which every NEXT heart carries to whoever hauls it
    //  (a heart already pressed keeps what it was pressed with; pressing it again re-stamps).
    // the ♥ heist defaults, read on the Door's own tick.  `ask` reads ON until someone answers "for every ♥" —
    //  Heist_take_asks is the one rule, shared with the ghost that decides whether to show the form.
    let heistab = $derived.by(() => {
        void H?.version
        void tick
        try {
            const d = ((H as any)?.Heist_defaults_get?.() ?? {}) as any
            return { ask: !!(H as any)?.Heist_take_asks?.(), lofi: !!d.lofi }
        } catch { return { ask: true, lofi: false } }
    })
    function heistab_ask() {
        try { (H as any)?.Heist_defaults_set?.({ ask: heistab.ask ? '0' : '1' }) } catch {}
        try { (H as any)?.top_House?.()?.bump_version?.() } catch {}
    }
    function magnet_lofi() {
        try {
            const on = !((H as any)?.Heist_defaults_get?.() ?? {}).lofi
            ;(H as any)?.Heist_defaults_set?.({ lofi: on ? '1' : '' })
        } catch {}
        try { (H as any)?.top_House?.()?.bump_version?.() } catch {}
    }
    // ── NAME YOURSELF — the first-time move: the chosen name (friendly) is what invites carry
    //  and what friends see; the auto-nick is only a stand-in.  Persists via Clustation_friendly.
    let naming = $state(false)
    let name_draft = $state('')
    let name_err = $state('')
    function name_open() {
        name_draft = face.named && face.name ? face.name : ''
        name_err = ''
        naming = true
    }
    async function name_save() {
        // the save can REFUSE (identity mid-standup) or THROW (persistence hiccup) — both must
        //  say so here, not strand an open box: the silent-reject was exactly the never-closing
        //   name box of 2026-07-19.
        name_err = ''
        try {
            const ok = await (H as any)?.Clustation_friendly?.(name_draft)
            if (ok) naming = false
            else name_err = 'not saved — try again in a moment'
        } catch (e) { name_err = 'not saved — ' + String(e).slice(0, 50) }
    }

    // (The grantor adopt-confirm + its SAS used to live here — moved to the Link cell 2026-08-28, owner:
    //  "should be on its own in the Link cell. both should be. it's a huge deal copying your account".)

    // ── INVITE MANAGEMENT, IN THE GLASS (2026-08-09, the owner: fullscreen Vyto "with Invite
    //  management in there").  This cell was already WHO AM I and WHO'S WITH ME; the one missing
    //   verb was HOW ANYONE ELSE GETS HERE, and it was parked in a strip above the page — so the
    //    glass could never be the whole app.  InvitePanel comes in whole, in its `inglass` dress:
    //     one implementation, the one Book SwarmInvite proves, not a second copy of the arc.
    //  ALWAYS OPEN (2026-08-11 — this said "FOLDED BY DEFAULT", on the argument that cells are the
    //   scarce resource and the QR only matters in the minute you are inviting someone).  The
    //    scarcity is real and the conclusion was still wrong: the fold hid the cell's own reason for
    //     existing behind a control, and the room it saved was room this cell did not need saving.
    //      Drawing the panel grows the face, which grows the cell's measured need, and the sizing
    //       machinery gives it the space — which is the same mechanism the fold was leaning on,
    //        just without a click in front of it.
    // ── THE POSE (2026-08-10, the owner: *"there are cell positions|poses: Stretched (when Heist is
    //  forming), Big, Small.  Small has only name, maybe the door icon, that's nice"*).  The
    //   commissioner stamps `.c.pose` on the source particle — `big` for the belly, `small` for a
    //    bud — and the face decides how much of itself to draw.  Read live (H.version + the 1s tick
    //     already drive this component), defaulting to `big` so any glass that does not pose its
    //      cells gets exactly today's face.
    let pose = $derived.by(() => { void H?.version; void tick; return String(n?.c?.pose ?? 'big') })
    // A LINK IN FLIGHT — the Door's "🔗 Link Device" becomes the way BACK to it (owner 2026-09-29: "it's hard to get
    //  back to Link from Door, it should be more like '[Link] in progress'").  Read-only probes, ticked like pose.
    // SEND LOG (2026-11-20, a friend's phone played nothing and left nothing to read) — the always-on console ring, POSTed
    //  to the server that sent the page; it lands as wormhole/_trace/drop-<pub8>-<time>.txt (server/log_drop.ts).
    //   ARMED TABS ONLY (owner 2026-11-25): a tab opened with &socklog drops on its own (Lies_drop_console); this is "now".
    const log_armed = socklog_armed()
    let log_sent = $state('')
    async function log_send() {
        log_sent = 'sending…'
        try { log_sent = await concap_drop({ name: face.name, pub: face.prepub }) }
        catch (e: any) { log_sent = '✗ ' + (e?.message || e) }
    }
    // this browser has no folder picker (Safari, a phone) — it can listen, never share its own music
    const no_fsa = typeof window !== 'undefined' && !('showDirectoryPicker' in window)
    let link_live = $derived.by(() => {
        void H?.version; void tick
        try {
            const w = H?.Swarm_station_world?.() ?? null
            if (!w) return false
            if (H?.Swarm_ferry_pending?.(w)) return true
            // a RECEIPT is not "in progress" (2026-10-03, Inko's Door after the link was made): link_active counts
            //  the got|received|ended|… phases too, because they hold the Link cell up for its own ✓ — the Door only
            //   offers the way back while something is still to happen.
            const done = ['got', 'received', 'ended', 'cancelled', 'declined']
            const busy = (r: any) => !!(r && !r.sc?.finished && r.sc?.phase && !done.includes(String(r.sc.phase)))
            return busy(H?.Swarm_ferry_role?.('soul')) || busy(H?.Swarm_ferry_role?.('cave'))
        } catch { return false }
    })
    let small = $derived(pose === 'small')
    // THE INVITE PANEL'S OPEN STATE IS GONE (2026-08-11) — `c.inviting`, `invite_set()` and the
    //  auto-open latch all went with the fold.  Worth its headstone because the flag was carefully
    //   built: it lived on the PARTICLE rather than in component `$state` precisely so the model
    //    could put the panel away (`Sounditron.g`'s `onunmain`) when the Door stopped being the
    //     subject and came back as a bud with its QR still unfolded.  That problem is now solved one
    //      level up — a bud renders the `small` branch and never reaches the panel at all — so the
    //       mechanism has nothing left to protect.
    //  ⚠ `Sounditron.g:278` still deletes `s.c.inviting` in that `onunmain`; it is now a write to a
    //   key nobody reads. Harmless, but it should go on the next compile of that ghost.
    // the pier-list cap ("yay many") — five rows before the +N more toggle takes over.
    const PIERS_SHOWN = 12   // several per line now (the grid), so the fold comes later — was 5 in the single column
    let piers_all = $state(false)
    // THE OUR-BOX SPLIT (owner 2026-08-30: "ourselves and all our Piers that are Linked in a box of
    //  their own … the box is a box").  A 🔗 cave pier is OUR OTHER DEVICE — it belongs beside the
    //   me-row and the Link Device door, not scattered among friends.  Both lists honour the
    //    optimistic-forget set; the cap applies to FRIENDS only (our own devices are few and always shown).
    let cave_piers   = $derived(((face?.friends ?? []) as any[]).filter((f: any) => f.cave && !forgotten.has(f.pub)))
    // ── THE BOXES HANGING OFF THE DOTS (owner 2026-10-14) — your own green dot opens YOUR controls (the ♥ heist toggles,
    //  more to come); a friend's dot opens THEIR box (☆ star · a note · ban).  One open at a time: `'me'` or a pier's pub.
    // PIER MARKS — my private marks on a friend (star, note), in the House stash (`stashed.Pier_marks[pub]`, which persists
    //  itself on any change).  Deliberately NOT on the %Pier: those are account/ledger rows whose stash keeps only page +
    //   grants, and a star is taste, not membership.  Never leaves this browser.
    let marks = $derived.by(() => { void H?.version; void tick; return pier_marks(H) })
    // a friend's dot opens THEIR CELL (owner 2026-10-14: "a whole new Cell that disappears when exited")
    function pier_open(pub: string) { try { page_nav(H, 'pier_open', pub) } catch {} }
    // starred friends first (stable otherwise)
    let friend_piers = $derived(((face?.friends ?? []) as any[]).filter((f: any) => !f.cave && !forgotten.has(f.pub))
        .map((f: any, i: number) => ({ f, i })).sort((a: any, b: any) => (marks[b.f.pub]?.star ? 1 : 0) - (marks[a.f.pub]?.star ? 1 : 0) || a.i - b.i).map((x: any) => x.f))
    // OPTIMISTIC FORGET (owner 2026-08-30: "a 'forget…' button lingers for quite a while when I click
    //  delete").  Swarm_pier_forget mints a signed %NotGrant + UnInvites; the retired-filter then drops
    //   the row — but that rides a commission, so the DeleteX sat in its 15s `fired` "forget…" state
    //    meanwhile.  Hide the row LOCALLY the instant it's confirmed so the button unmounts at once; the
    //     real forget proceeds underneath, and the retired filter keeps it gone on the next derive.
    let forgotten = $state(new Set<string>())
</script>

<!-- SMALL IS THE WHOLE FACE, not a folded version of it (*"Small has only name, maybe the door icon,
     that's nice"*).  One early return rather than `{#if !small}` sprinkled down the body: a bud must
     not merely LOOK quiet, it must not mount the friends walk, the QR panel or the 1s work at all —
     and a single branch is the only way to be sure of that by reading it. -->
{#if small}
    <div class="df df-small" title="the front door — press to open it">🚪</div>
{:else if face.prepub && !face.named}
    <!-- THE NAME-GATE (owner 2026-08-30: *"Door should insist you name yourself before partaking
         either end of any Grant-like thing"*).  Until this identity carries a `friendly`, the Door
         shows ONLY this prompt — no InvitePanel (mint / open share), no friends list, no Link Device,
         no suggest/forget.  Every Grant-like initiation, on BOTH ends (the person offering AND the
         person accepting), rides through one of those surfaces, and each is gated by requiring a
         name here first.  The name rides the QR and the seal, so a friend never meets an anon prepub.
         Guarded like the rest of the face: `face.prepub` proves the identity stood up, so this can
         never white-screen before Auto has minted a self (it falls through to the normal branch's
         `standing you up…`).  Once saved (Clustation_friendly bumps the identity), `face.named`
         flips and the ordinary Door returns on the next tick — never nagged again, because the name
         persists to disk under both the prepub and role homes. -->
    <div class="df df-gate">
        <div class="df-gate-title">🚪 welcome</div>
        <div class="df-gate-say">name yourself to begin — your name rides your invites, and it is what friends will see</div>
        <div class="df-naming">
            <input class="df-input" bind:value={name_draft} autocomplete="off" placeholder="what do friends call you?"
                onkeydown={(e) => { if (e.key === 'Enter') name_save() }} />
            <button class="df-edit" onclick={name_save} title="save your name and open the door">✓</button>
        </div>
        {#if name_err}<div class="df-note">⚠ {name_err}</div>{/if}
        {#if face.prepub}<span class="df-pub">{face.prepub}</span>{/if}
    </div>
{:else}
<div class="df">
    <!-- the NAME moved into the crew box under its "you" label (owner 2026-10-14); the title keeps only the tags, and
         goes entirely when there are none -->
    {#if !face.prepub || face.listen_only || settle?.state === 'owed'}
    <div class="df-title">{#if !face.prepub}🚪 standing you up…{/if}

        {#if face.listen_only}<span class="df-listen"
            title="listening only — this browser can't open a music folder, so you're a radio terminal. Your identity lives only in this browser: clearing site data forgets you (linked devices will fix that).">🎧 listening only</span>{/if}
        <!-- OPEN A FOLDER AFTER ALL (Arrival_todo 2026-10-25 F) — only where the browser CAN: a listen-only life on a
             capable browser was a choice ("listen without a folder", or a cancelled picker), and this undoes it. -->
        {#if face.listen_only && can_folder}<button class="df-folder" onclick={folder_again}
            title="open a music folder on this computer — your music and account then live on your own disk, and survive clearing site data">📁 open a folder</button>{/if}
        {#if folder_err}<span class="df-note">⚠ {folder_err}</span>{/if}
        <!-- "settling…" is gone from the face (owner 2026-10-03: "unsettling") — every save flashed it; the save
             logs `🪪 account mirrored` in the console.  Only the real worry stays: a write with nowhere to go. -->
        <!-- the "up 3m" uptime tag is gone (owner 2026-10-07: "pointless") -->
        {#if settle?.state === 'owed'}<span class="df-settle owed"
            title="your ledger changed but no share folder is open to write it to — it lives only in this tab until you open one.">⛁ write owed</span>{/if}
    </div>
    {/if}
    <!-- INVITE SITS ABOVE THE PIER LIST (the owner 2026-08-10) — it was at the bottom, under a list
         that grows, so the one verb a newcomer needs was the one thing that walked off the cell as
         friends arrived.
         NO FOLD AT ALL ANY MORE (the owner 2026-08-11: *"we don't need a `<details>` like situation
          anymore, just have the invite button and hole"*).  This went through the whole argument in
           one sitting and landed past it: first the shut state had no affordance, then a rotating ▸
            marker was the fix, then — correctly — the fold itself was the thing to delete.  The Door
             cell IS the invite door; there was never anything behind the disclosure except the reason
              the cell exists, so every version of the toggle was chrome guarding an empty secret.
         The panel's own two controls (`invite a friend`, and the paste field) are the buttons and the
          hole; nothing needs to be opened to reach them.  A bud is unaffected — the `small` branch
           above returns 🚪 and never reaches this. -->
    {#if face.prepub}
        <div class="df-panel"><InvitePanel {H} inglass /></div>
    {/if}
    <!-- (the "📨 invite from X" line is gone — the panel's landing card above already says it, owner 2026-10-14) -->
    {#if face.door?.note}
        <div class="df-note">{face.door.note}</div>
    {/if}
    <!-- the %Invite rows — each vivified invite is a thing with a lifecycle, shown as one small
         line: which offer (serial + what it grants), whose (prepub8), and where its state walk
         stands.  arrived|redeeming are the live states today; sealed|refused wear their colours
         for when the walk grows those legs. -->
    {#each invites as inv (inv.serial + inv.prepub)}
        <div class="df-invrow" class:sealed={inv.state === 'sealed'} class:refused={inv.state === 'refused'} class:unreachable={inv.state === 'unreachable' || inv.state === 'silent'}
            title={`invite #${inv.serial} from ${inv.prepub}${inv.to ? ` — grants ${inv.to}` : ''}${inv.n ? ` (n ${inv.n})` : ''} — ${inv.state}`}>
            <span>✉ #{inv.serial}{inv.to ? ` ${inv.to}` : ''} from {inv.prepub}</span>
            <span class="df-invstate">{inv.state}</span>
            {#if inv.state !== 'sealed'}
                <button class="df-invretry df-invx" onclick={() => invite_cancel(inv.serial)}
                    title="cancel — open the invite link again to retry">✕</button>
            {/if}
            {#if inv.state === 'redeeming' && inv.waited >= 20}
                <!-- SILENCE IS THE ONLY NO A STRANGER GETS: an issuer never answers a hello it cannot verify, so the
                     clock is all the invitee has.  Say what the silence usually means, and offer the hello again. -->
                <span class="df-invwhy">no answer for {inv.waited}s — they may be offline, or this invite came from another of their devices
                    <button class="df-invretry" onclick={() => invite_retry(inv.serial)}>↻ again</button></span>
            {:else if inv.why}
                <span class="df-invwhy">{inv.why}
                    {#if inv.state === 'silent' || inv.state === 'unreachable'}<button class="df-invretry" onclick={() => invite_retry(inv.serial)}>↻ again</button>{/if}</span>
            {/if}
        </div>
    {/each}
    <!-- THE OUR-BOX (owner 2026-08-30: "we should have ourselves and all our Piers that are Linked in
         a box of their own: OurPier, Link Device, LinkPier, they could be inliney… but the box is a
         box").  US, bounded: this body's me-row, every 🔗 linked-device pier, and the Link Device
         door — inline chips inside one bordered box.  Friends flow OUTSIDE it (inline too, unboxed):
         the border marks ownership, not rank.  The bodies line rides the box's full width — it is
         the same "where this soul stands" reading, one level deeper. -->
    {#if face.up || face.prepub || cave_piers.length || face.family.length}
        <div class="df-ourbox">
            <!-- the box's name, floating off its top-left corner (owner 2026-10-14) -->
            <span class="df-legend">you</span>
            <!-- ROW ONE, nowrap: me + uptime + the Link Device door.  THIS row sets the box's width
                 (owner: "that first row is the nowrap inline one, so it sets the width") — the caves
                 below wrap inside it rather than stretching the Door into tinytext. -->
            <div class="df-ourrow">
                <!-- ME — one liveness reading, styled DOWN from a friend row (this is context).
                     ALWAYS present: the uptime tag is a detail riding on this row, not its existence
                     condition (owner 2026-08-30: "why can't it see itself" — incognito has no %Uptime
                     row in its radio world, and the whole self-row used to vanish with it). -->
                <div class="df-me" class:fresh={!!face.up?.fresh}
                    title="this tab">
                    <span class="df-dot here">●</span>
                    <!-- the device's own role rides the "you" row (owner 2026-10-03: the title is just the name) —
                         and its 🧲, beside the others' -->
                    <!-- a crew of ONE has no Captain worth naming (owner 2026-10-14: "don't say Crew role CAPTAIN if it's the only one in
                         the Crew") — the role appears once there is a second body (a Cave) for it to be distinguished from -->
                    <span class="df-name">{face.name ?? 'you'}</span>
                    {#if face.prepub && !naming}<button class="df-edit" onclick={name_open} title="name yourself — friends see this">✎</button>{/if}
                    <!-- the prepub: one day the identity switcher (owner 2026-10-14), a plain tag for now -->
                    {#if face.prepub}<span class="df-pub" title="your identity · {face.prepub}">{String(face.prepub).slice(0, 8)}</span>{/if}
                    <!-- THE PLUG (owner 2026-11-25: "up on the name+prepub line") — the folders this browser holds, in a cell of their own -->
                    <button class="df-edit" onclick={() => page_nav(H, 'plug_open')}
                        title="🔌 Plug — the folders this browser can reach: re-open an expired one, switch, or forget it">🔌</button>
                    {#if face.instance && (face.instance.role !== 'Captain' || face.family.length || cave_piers.length)}<span class="df-role"> · {face.instance.role}{#if face.instance.name && face.instance.name !== face.name} {face.instance.name}{/if}</span>{/if}
                    {#if face.magnet.show && face.instance?.prepub && face.magnet.can.includes(face.instance.prepub)}
                        <button class="df-mag" class:on={face.magnet.at === face.instance.prepub} onclick={() => magnet_to(face.instance.prepub)}
                            title={face.magnet.at === face.instance.prepub ? 'Heists land HERE — this folder is your big pile' : 'land Heists here instead'}>🧲</button>
                    {/if}
                </div>
            </div>
            {#if naming}
                <div class="df-naming">
                    <input class="df-input" bind:value={name_draft} autocomplete="off" placeholder="what do friends call you?"
                        onkeydown={(e) => { if (e.key === 'Enter') name_save(); if (e.key === 'Escape') naming = false }} />
                    <button class="df-edit" onclick={name_save}>✓</button>
                </div>
                {#if name_err}<div class="df-note">⚠ {name_err}</div>{/if}
            {:else if face.prepub && !face.named}
                <div class="df-note">✎ name yourself — the name rides your invites</div>
            {/if}
            <!-- ROW TWO: ask · lofi · Link Device (owner 2026-10-14: "a similar 'ask lofi LinkDevice' three things in a row on
                 the second row of the you in the Crew").  HEISTABILITY: ask = open Cell:Heist on each ♥ · lofi = hearts arrive as
                 small ogg copies.  Link Device opens the Link cell. -->
            <div class="df-ourrow df-ourrow2">
                <button class="df-lofi" class:on={heistab.ask} onclick={heistab_ask} role="checkbox" aria-checked={heistab.ask}
                    title={heistab.ask ? 'ask ticked — each ♥ shows the Heist setup first · untick to heist straight away' : 'ask unticked — each ♥ heists the album straight away · tick to see the Heist setup first'}><span class="df-tick">{heistab.ask ? '☑' : '☐'}</span>ask</button>
                <button class="df-lofi" class:on={heistab.lofi} onclick={magnet_lofi} role="checkbox" aria-checked={heistab.lofi}
                    title={heistab.lofi ? 'LOFI ticked — Heists arrive as small ogg copies · untick for originals' : 'LOFI unticked — Heists arrive as the full files · tick for small ogg copies'}><span class="df-tick">{heistab.lofi ? '☑' : '☐'}</span>lofi</button>
                {#if face.prepub}
                    <!-- LINK A DEVICE — opens the Link ceremony as a BELLY CELL (owner 2026-08-29: "I want a
                         Cell").  Sounditron_link_open focuses %Link directly; you leave it by "no". -->
                    {#if link_live}
                        <button class="df-linkdev live" onclick={() => page_nav(H, 'link_open')}
                            title="a device link is in progress — go back to the Link cell">
                            <span class="df-linkdev-chip">🔗 Link</span> in progress
                        </button>
                    {:else}
                        <button class="df-linkdev" onclick={() => page_nav(H, 'link_open')}
                            title="carry this account to another device — opens the Link Device cell, which you dismiss with “no”">
                            🔗 Link Device
                        </button>
                    {/if}
                {/if}

            </div>
            {#if log_armed}<div class="df-ourrow"><button class="df-linkdev df-bg" onclick={log_send} disabled={log_sent === 'sending…'}
                title="send this tab's console log to the server now (an armed tab also sends it every few minutes)">📤 send log</button>{#if log_sent}<span class="df-note">{log_sent}</span>{/if}</div>{/if}
            <!-- NO FOLDER HERE (owner 2026-11-19: the warning "should be inside YOU") — said beside the Link Device that answers it -->
            {#if no_fsa}<div class="df-note">⚠ this browser can’t open a music folder — to share your own music, 🔗 Link Device to a computer running Chrome</div>{/if}
            {#if face.family.length}
                <!-- THE FAMILY — this soul's bodies by instance name (facet D: "Captain Grav and Cave
                     Guw").  One soul, many bodies; the NAME belongs to each instance (its own name-gate
                     name).  Friends see the one soul; this list is the family's own address book. -->
                <!-- rows are THE OTHERS only (the badge says who I am); the dot is their sibling
                     pulse landing here — the honest "we can see each other". -->
                <div class="df-family">
                    {#each face.family as b (b.pub8)}
                        <div class="df-friend df-body" class:fresh={!!b.fresh}
                            title={`${b.role}${b.name ? ' ' + b.name : ''} — ${b.role === 'Captain' ? 'the Captain of your crew' : 'a Cave in your crew'}${b.cert ? ' · holds the Captain\'s Grant:Crew' : ''}${b.addr ? ' · seat ' + b.addr.slice(0, 12) : ''}`
                                + (b.ago == null ? ' · not heard this session (closed or away)' : ` · heard ${b.ago}s ago`)}>
                            <span class="df-dot" class:here={b.rung === 'here'} class:fading={b.rung === 'fading'}>●</span>
                            <span class="df-name"><span class="df-role">{b.role}</span> {#if b.name}{b.name}{:else}<span class="df-fpub df-fpub-solo">{b.pub8}</span>{/if}</span>
                            {#if face.magnet.show && b.prepub && face.magnet.can.includes(b.prepub)}
                                <button class="df-mag" class:on={face.magnet.at === b.prepub} onclick={() => magnet_to(b.prepub)}
                                    title={face.magnet.at === b.prepub ? 'Heists land on ' + (b.name || b.role) + ' — its folder is your big pile' : 'land Heists on ' + (b.name || b.role) + ' instead'}>🧲</button>
                            {/if}
                            {#if true}
                                <!-- EJECT A CREWMATE (owner 2026-09-03: "dropping Piers with the ✕ button as we
                                     do now should eject them from the Crew").  Swarm_pier_forget now runs
                                     Swarm_crew_eject first: a soul-signed NotGrant:Crew stands on the ledger,
                                     the mate's row + Key + cert go, and the ledger gossips — every other mate
                                     drops it, the ejected body leaves the crew, and friends of the soul shut
                                     their doors on it.  Offered for a LIVE mate too now (it is a deliberate,
                                     confirmed act), not only a dead one. -->
                                <DeleteX inline ondelete={() => {
                                    const kin_self = (H as any)?.Swarm_live_self?.()
                                    const kin_piers = ((H as any)?.Swarm_peering?.(kin_self)?.o({ Pier: 1 }) ?? []) as any[]
                                    const kp = kin_piers.find((p: any) => [String(p?.sc?.pub ?? ''), String(p?.o({ Peering: 1 })?.[0]?.sc?.pub ?? '')]
                                        .some(k => k && b.pub && (k.startsWith(b.pub) || b.pub.startsWith(k))))
                                    if (kp) (H as any)?.Swarm_pier_forget?.(null, String(kp.sc.pub))
                                }} confirm="forget?" glyph="✕"
                                    title="eject {b.role} {b.name || b.pub8} from your crew — a signed ejection travels to every crewmate and to friends of your soul; it keeps its own key and can be re-linked later" />
                            {/if}
                        </div>
                    {/each}
                </div>
            {/if}
            <!-- (a "Mag-flows" arrow list of standing %Reach rows lived here 2026-09-01→03 — removed on the
                 owner's call: "this div.df-flows is total hallucination".  The %Reach rows are real; the framing was not.) -->
            {#if cave_piers.length}
                <div class="df-caves">
                    {#each cave_piers as f (f.pub)}
                        <div class="df-friend df-cave">
                            <span class="df-dot" class:here={f.rung === 'here'} class:fading={f.rung === 'fading'} class:half={f.seal === 1 && f.rung !== 'away'}
                                title={(f.ago == null ? `${f.name} — not heard this session (their tab is closed or away)` : `${f.name} — heard ${f.ago}s ago`)
                                    + ' · 🔗 your Cave (a device of yours)'
                                    + (f.seal === 1 ? ` · ⚠ sealing 1 of 2 — ${f.seal_missing}; should heal itself, say so if it sits` : '')}>●</span>
                            <span class="df-name">🔗 {#if f.friendly}{f.friendly}<span class="df-fpub">{f.pub8}</span>{:else}<span class="df-fpub df-fpub-solo">{f.pub8}</span>{/if}</span>
                            {#if f.rung === 'away'}
                                <DeleteX inline ondelete={() => { forgotten.add(f.pub); forgotten = new Set(forgotten); (H as any)?.Swarm_pier_forget?.(null, f.pub) }}
                                    confirm="forget?" glyph="✕"
                                    title="forget {f.name} — retires this device link (it can be re-linked later)" />
                            {/if}
                        </div>
                    {/each}
                </div>
            {/if}
            <!-- the 🧬 this-body line is RETIRED (owner 2026-08-31: "I don't think we'll care in the
                 UI this body etc") — the instance badge (· CAPTAIN Grav / · CAVE Gabo) plus the
                 family rows carry everything it said, in family language instead of plumbing
                 language.  The `bodies` derivation stays for its title facts and diagnostics. -->
            {#if twins}
                <div class="df-bodies">
                    {#if twins.holder}
                        <span class="df-tag dim" title="you are open in {twins.n} tabs of this browser. This tab holds your name: it shares your music and saves your account. The other tab{twins.n > 2 ? 's' : ''} listen along and save nothing — close {twins.n > 2 ? 'them' : 'it'} any time.">👥 open in {twins.n} tabs — this one holds your name</span>
                    {:else}
                        <span class="df-tag dim" title="you are open in {twins.n} tabs of this browser. Another tab holds your name: it shares your music and saves your account. This tab ({twins.addr}) listens along and saves nothing; if that tab closes, this one takes over.">👥 open in {twins.n} tabs — a spare; the other tab holds your name</span>
                    {/if}
                </div>
            {/if}
            {#if bodies && bodies.lockless}
                <div class="df-bodies">
                    <span class="df-tag dim" title="no Web Locks in this browser — primacy assumed, never arbitrated">🧬 lockless</span>
                </div>
            {/if}
        </div>
    {/if}
    <!-- A PIER ROW IS THE LIGHT AND THE NAME, in that order (the owner 2026-08-09: *"other Piers
         should just say their name and the online light, the online first"*).  Everything the row
         used to SAY — ♪ granted, N records, the half-seal warning — moves into the dot's title and
         colour: the facts stay reachable under the hood, they just stop being furniture.  A
         half-sealed pier wears the amber dot; hover says why.  The ♪→ suggest stays: it is a verb,
         not a saying.  And the list is CAPPED (*"the list shouldn't be more than yay many long"*) —
         five rows, then one dim toggle for the rest. -->
    <!-- friends — "a bit inliney too", but unboxed: wrapping chips (a suggestion row takes the full
         width below its chip).  The 🔗 caves are gone from here — they live in the our-box above. -->
    <div class="df-others">
    {#each (piers_all ? friend_piers : friend_piers.slice(0, PIERS_SHOWN)) as f (f.pub)}
        <div class="df-friend" class:starred={!!marks[f.pub]?.star}>
            <button class="df-dot df-dotbtn" onclick={() => pier_open(f.pub)} class:here={f.rung === 'here'} class:fading={f.rung === 'fading'} class:half={f.seal === 1 && f.rung !== 'away'}
                title={(f.ago == null ? `${f.name} — not heard this session (their tab is closed or away)` : `${f.name} — heard ${f.ago}s ago`)
                    + (f.cave ? ' · 🔗 your Cave (a device of yours)' : '') + (f.music ? ' · ♪ granted' : '') + (f.records != null ? ` · ${f.records} records` : '')
                    + (f.seal === 1 ? ` · ⚠ sealing 1 of 2 — ${f.seal_missing}; should heal itself, say so if it sits` : '')
                    + ' · click: open their cell — star, notes, ban'}>●</button>
            <!-- "Gwop eed831f1" — friendly prominent, prepub small (owner 2026-08-31: "both name and prepub …
                 make the [name] part bigger, the rest pretty small").  Unnamed pier → just the pub8, once. -->
            <span class="df-name" title={marks[f.pub]?.note || ''}>{marks[f.pub]?.star ? '★ ' : ''}{f.cave ? '🔗 ' : ''}{#if f.friendly}{f.friendly}<span class="df-fpub">{f.pub8}</span>{:else}<span class="df-fpub df-fpub-solo">{f.pub8}</span>{/if}</span>
            {#if f.devices?.length > 1}<span class="df-fpub" title="their devices online now — ♪ holds their music, ◌ only a pool">{f.devices.join(' · ')}</span>{/if}
            <!-- FORGET (away rows only): retire a pier that will never return — a dead Incognito tab, an
                 abandoned link test.  Swarm_pier_forget mints the standard signed %NotGrant per feature
                 (durable; the row stays in the ledger as history) + UnInvites the pub, and the retired
                 filter above drops it from this list.  Not offered while they're here/fading — forgetting
                 a live friend deserves more ceremony than a hover-✕. -->
            {#if f.rung === 'away'}
                <DeleteX inline ondelete={() => { forgotten.add(f.pub); forgotten = new Set(forgotten); (H as any)?.Swarm_pier_forget?.(null, f.pub) }}
                    confirm="forget?" glyph="✕"
                    title="forget {f.name} — retires this {f.cave ? 'device link' : 'friend'} (it can be re-invited later)" />
            {/if}
        </div>
    {/each}
    {#if friend_piers.length > PIERS_SHOWN}
        <button class="df-more" onclick={() => piers_all = !piers_all}
            title={piers_all ? 'fold the list back to the first few' : 'show every pier'}>
            {piers_all ? '▾ fewer' : `+ ${friend_piers.length - PIERS_SHOWN} more`}
        </button>
    {/if}
    </div>
    {#if !face.friends.length && !face.door?.landed}
        <div class="df-note">{face.newborn ? 'you are new here — the invite is how a friend joins you' : 'no friends yet — the invite is how one arrives'}</div>
    {/if}

    <!-- (the Invite verb + panel moved ABOVE the pier list, 2026-08-10 — see the note up there.) -->
</div>
{/if}

<style>
    /* SMALL — THE ICON, AND LITERALLY NOTHING ELSE (the owner 2026-08-10: *"Door becomes only a Door
       icon"*).  The name came off with it: a bud is one glyph you recognise, and a nowrap line of text
       beside it is what made the box wide and flat rather than a thing.
       NO `height: 100%` HERE — that was a measurement feedback loop, and the owner watched it happen
       (*"the Door is tiny! its box is a good height but far too narrow"*).  The measure pass reads this
       element's offset box as the face's NATURAL size; height:100% makes that height THE MOLD'S OWN
       HEIGHT, so the cell was sized from itself on one axis and from the text on the other — an aspect
       that is not a fact about anything.  An intrinsic box is the only honest thing to hand a measurer:
       the glyph's own size, on both axes, which is square and reads as square. */
    .df.df-small { font-size: 30px; line-height: 1; padding: 2px; }
    /* THE NAME-GATE — the same warm register as the rest of the Door (breathing halo, the rounded
       plum face), but pared to one welcome + one input.  pointer-events go back to auto on the box
       itself here (not just descendants) so the whole small card is live while nothing else is drawn. */
    .df.df-gate { pointer-events: auto; }
    .df-gate-title { font-size: 13px; font-weight: 700; color: #d9a9ef; }
    .df-gate-say { font-size: 10px; color: #cbb8d8; margin: 4px 0; max-width: 220px; line-height: 1.35; }
    .df {
        pointer-events: none;
        width: max-content;
        /* max-width RAISED 300→500 (owner 2026-08-30: "the Door inlay is half the area it should be").
           This is the Door's NATURAL layout width; the cell's --fit trick then scales it to inscribe.
            At 300 the Door topped out near HALF a big cell's inscribed width (~585px), and because it is
             a max-content (non-stretched) face the fit takes min(width,height) — a height-bound Door kept
              that narrow 300px and rendered at ~half area.  500 lets it reach the width-bound regime and
               fill the inlay; the min() fit still inscribes it (never overflows the wall), and a small
                cell just scales the whole thing down as before, so nothing else regresses. */
        /* 20em cap (owner 2026-09-01): without it, a long Pier list grows the max-content Door too wide,
           and the cell's min() fit then renders the whole thing SMALL.  Capping forces the piers to a
            single column (df-others is column now) and lets the fit scale a narrow Door UP — readable. */
        max-width: 28em;
        padding: 8px 12px;
        font-family: ui-rounded, 'Trebuchet MS', sans-serif;
        color: #ead9ef;
        text-align: left;
        border-radius: 10px;
        /* the sparkle: a slow-breathing halo — this face is FOR THE USER'S EYES */
        animation: df-breathe 3.2s ease-in-out infinite;
    }
    @keyframes df-breathe {
        0%, 100% { filter: drop-shadow(0 0 3px rgba(196, 130, 224, 0.35)); }
        50%      { filter: drop-shadow(0 0 10px rgba(196, 130, 224, 0.75)); }
    }
    /* the top line — name, ✎, pub, born/listen/settle badges — reads as one centred caption
       (owner 2026-08-30: "center the other stuff on that line").  flex-wrap so a long name + badges
        fall to a second centred row rather than shove off the cell edge. */
    .df-title {
        font-size: 12px; font-weight: 700; color: #d9a9ef;
        display: flex; flex-wrap: wrap; align-items: center; justify-content: center;
        gap: 0.15rem 0.4rem;
    }
    /* the invite door — a quiet disclosure at the foot of the friends list, not a call to action
       competing with them.  It only shouts (via InvitePanel's own `.ip-go`) once it is open and
        there is actually a stranger to greet. */
    /* (`.df-open` and `.df-tri` went with the fold, 2026-08-11 — the disclosure chip and its rotating
        ▸ existed for about twenty minutes between "you wouldn't know that did anything" and "we don't
         need a <details> like situation anymore". The panel is simply always here now.) */
    /* the panel takes pointer events back — `.df` is pointer-events:none so the cell beneath stays
       draggable/clickable, and every interactive descendant has to opt back in. */
    .df-panel { pointer-events: auto; margin-top: 4px; max-width: 260px; }
    /* the doorway to the Link Device cell — a quiet verb in the Door's register (like ✎ / +N more),
       not a loud call to action: the ceremony has its own cell now, this is just the way in. */
    .df-linkdev {
        pointer-events: auto; cursor: pointer; background: none; border: none;
        margin-top: 4px; padding: 0; text-align: left;
        font-size: 10px; color: #9a86b4;
    }
    .df-linkdev:hover { color: #d9a9ef; }
    .df-linkdev.live { color: #e8d7f5; font-size: 11px; }
    /* BACKGROUNDY (owner 2026-11-25): send log is for whoever is helping you, not a thing to do — faint until hovered */
    .df-bg { font-size: 8px; opacity: .35; }
    .df-bg:hover { opacity: 1; }
    .df-linkdev-chip {
        display: inline-block; padding: 1px 7px; border-radius: 999px;
        border: 1px solid #b48fc9; background: rgba(180, 143, 201, 0.18); font-weight: 600;
    }
    .df-linkdev.live:hover .df-linkdev-chip { background: rgba(180, 143, 201, 0.35); }
    .df-edit {
        pointer-events: auto;
        cursor: pointer;
        background: none;
        color: #b48fc9;
        border: none;
        font-size: 10px;
        padding: 0 3px;
    }
    .df-edit:hover { color: #fff; }
    /* forget ✕ — deliberately dim until hovered; red on hover says "this retires it" */
    .df-forget {
        pointer-events: auto;
        cursor: pointer;
        background: none;
        color: #6a5578;
        border: none;
        font-size: 10px;
        padding: 0 3px;
        opacity: .55;
    }
    .df-forget:hover { color: #e66; opacity: 1; }
    .df-naming { display: flex; gap: 3px; margin-top: 3px; }
    .df-input {
        pointer-events: auto;
        background: #241733;
        color: #ead9ef;
        border: 1px solid #8a6fae;
        border-radius: 6px;
        font-size: 10px;
        padding: 2px 6px;
        width: 170px;
    }
    .df-pub { font-size: 8px; opacity: 0.55; font-family: monospace; margin-left: 4px; }
    /* 🎧 the listening-only badge — a quiet, honest tag on the self line, not an alarm: the mode
       works, it just can't hold a share, and hover carries the mortal-identity whisper. */
    .df-folder { font-size: 9px; margin-left: 6px; padding: 1px 6px; cursor: pointer; pointer-events: auto; color: #2b1500;
        background: linear-gradient(180deg, #ffb156, #ff8c1a); border: none; border-radius: 4px; font-weight: 700; }
    .df-listen { font-size: 9px; color: #8fd0e8; margin-left: 5px; cursor: help; pointer-events: auto; }
    .df-settle { font-size: 9px; margin-left: 5px; cursor: help; pointer-events: auto; }
    .df-settle.ok { color: #7fc98a; }
    .df-settle.busy { color: #d8c56b; }
    .df-settle.owed { color: #e0965e; }
    .df-invite { font-size: 10px; margin-top: 3px; }
    .df-note { font-size: 9px; opacity: 0.7; font-style: italic; margin-top: 2px; }
    /* the friends ARE the app — they read at full size, not as a footnote ("friends list is
       tiny", the human 2026-07-19) */
    /* THE OUR-BOX — us, bounded.  Row one (me + Link Device) NEVER wraps and is what SETS the box's
       width (owner 2026-08-30: "that first row is the nowrap inline one, so it sets the width, and
       the other Piers stack up underneath in that width. it gets too wide otherwise") — so the box
       is width:fit-content off that row, and the caves/bodies rows use the width:0 + min-width:100%
       idiom to wrap INSIDE it without ever stretching it.  The border is the point ("the box is a
       box"). */
    .df-ourbox {
        position: relative;
        width: fit-content; max-width: 100%;
        margin-top: 12px; padding: 8px 8px 5px;
        border: 1px solid rgba(170, 150, 220, 0.35); border-radius: 8px;
        background: rgba(140, 120, 200, 0.07);
    }
    .df-ourrow { display: flex; flex-wrap: nowrap; align-items: center; gap: 12px; white-space: nowrap; }
    .df-ourrow2 { margin-top: 4px; gap: 10px; flex-wrap: wrap; }
    /* the "you" label floating off the box's top-left corner — a fieldset legend without the fieldset */
    .df-legend {
        position: absolute; top: -0.7em; left: 8px; padding: 0 6px; border-radius: 6px;
        font-size: 9px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase;
        color: #d9a9ef; background: #1e1628; border: 1px solid rgba(170, 150, 220, 0.35); line-height: 1.5;
    }
    /* a dot you can press: the same glyph, no button chrome, a ring while its box is open */
    .df-dotbtn { background: none; border: none; padding: 0 1px; cursor: pointer; pointer-events: auto; line-height: 1; font: inherit; font-size: 10px; }
    .df-dotbtn.open { outline: 1px solid currentColor; outline-offset: 1px; border-radius: 50%; }
    /* the box hanging off a dot — full width of its container, controls on wrapped lines */
    .df-dotbox {
        display: flex; flex-wrap: wrap; align-items: center; gap: 4px 10px; margin-top: 5px; padding: 5px 8px;
        border-radius: 7px; border: 1px solid rgba(127, 232, 191, 0.3); background: rgba(127, 232, 191, 0.06);
        font-size: 11px; pointer-events: auto;
    }
    .df-pierbox { grid-column: 1 / -1; flex-direction: column; align-items: stretch; }
    .df-pierhead { font-size: 12px; }
    .df-pierrow { display: flex; align-items: center; gap: 10px; }
    .df-note-in {
        width: 100%; box-sizing: border-box; resize: vertical; font: inherit; font-size: 11px; color: #dde;
        background: rgba(0, 0, 0, 0.25); border: 1px solid rgba(170, 150, 220, 0.3); border-radius: 5px; padding: 3px 6px;
    }
    .df-friend.starred .df-name { color: #f0d080; }
    /* width:min-content makes this row's contribution to the box's width the WIDEST SINGLE CHIP
       (chips are nowrap-atomic — never a break between 🔗 and the name), not the whole line of
       them; min-width:100% then hands it whatever width the box resolved (row one, or that widest
       chip when row one is narrower — incognito has no uptime row) and the chips wrap within it. */
    .df-caves {
        display: flex; flex-wrap: wrap; align-items: center; gap: 3px 12px;
        width: min-content; min-width: 100%; margin-top: 3px;
    }
    .df-caves .df-friend { white-space: nowrap; }
    /* THE FAMILY — the soul's bodies by instance name (facet D).  Same wrap idiom as the caves row,
       chips nowrap-atomic; the ROLE reads as a small badge, the name at full weight, self marked. */
    .df-family {
        display: flex; flex-wrap: wrap; align-items: center; gap: 3px 12px;
        width: min-content; min-width: 100%; margin-top: 3px;
    }
    .df-family .df-friend { white-space: nowrap; margin-top: 0; }
    /* THE PLOT — the family box's semantics filled in (owner 2026-09-01) */
    /* the 🧲: dim on every candidate, lit on the one holding it — moving it IS the setting */
    .df-mag {
        background: none; border: none; padding: 0 2px; margin-left: 4px; cursor: pointer;
        font-size: 11px; opacity: 0.25; filter: grayscale(1); pointer-events: auto;
    }
    .df-mag:hover { opacity: 0.6; }
    .df-mag.on { opacity: 1; filter: none; }
    /* LOFI rides only the lit 🧲, as a TICKBOX (owner 2026-10-04: "should look more like a tickbox") — a box glyph + label,
       no button chrome; dim unticked, lit ticked */
    .df-lofi {
        display: inline-flex; align-items: center; gap: 2px;
        background: none; border: none; padding: 0 2px; margin-left: 3px; cursor: pointer;
        font-size: 9px; letter-spacing: 0.06em; opacity: 0.45; pointer-events: auto; color: inherit;
    }
    .df-lofi .df-tick { font-size: 11px; line-height: 1; }
    .df-heistab { display: inline-flex; align-items: center; gap: 1px; margin-left: 6px; font-size: 10px; opacity: 0.8; pointer-events: auto; }
    .df-lofi:hover { opacity: 0.75; }
    .df-lofi.on { opacity: 1; color: #f0c8a8; }
    .df-flow {
        display: flex; align-items: center; gap: 6px; font-size: 11px;
        opacity: 0.75; white-space: nowrap;
    }
    .df-flow-glyph { width: 12px; text-align: center; opacity: 0.8; }
    .df-flow.serving { opacity: 1; color: #cbb0e6; }
    .df-flow.serving .df-flow-glyph { color: #b48fc9; }
    .df-flow.arrived { color: #9fc9b4; }
    .df-flow.refused { color: #d69a9a; }
    .df-flow-ends { font-weight: 600; }
    .df-flow-arrow { opacity: 0.5; margin: 0 1px; }
    .df-flow-of { font-family: monospace; font-size: 9px; opacity: 0.55; }
    .df-role {
        font-size: 8px; text-transform: uppercase; letter-spacing: 0.06em;
        color: #b48fc9; background: rgba(170, 150, 220, 0.14);
        padding: 0 4px; border-radius: 3px; margin-right: 4px; font-weight: 600;
    }
    .df-body-mine .df-name { color: #d8c8f0; }
    .df-ourbox .df-me, .df-ourbox .df-friend { margin-top: 0; }
    .df-ourbox .df-linkdev { margin-top: 0; }
    .df-ourbox .df-bodies { width: 0; min-width: 100%; margin-top: 2px; }
    /* friends — inline wrapping chips, unboxed; a suggestion row takes the full width */
    /* SINGLE COLUMN (owner 2026-09-01: "at 20em there's two wobbly columns of them") — a capped-width
       Door wraps a flex list into an uneven grid; stack the piers in one clean column instead. */
    /* SEVERAL PER LINE, EVENLY (owner 2026-10-14: "the list of Piers in Door should be several on each line or so").  The
       09-01 single column answered "two wobbly columns" from a wrapping flex list; a GRID of equal cells can't wobble — every
        name gets the same width and ellipsizes, so the columns line up however long the names are. */
    .df-others { display: grid; grid-template-columns: repeat(auto-fill, minmax(7.5rem, 1fr)); gap: 3px 12px; margin-top: 4px; }
    .df-others .df-friend { margin-top: 0; min-width: 0; }
    .df-others .df-friend .df-name { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; min-width: 0; }
    .df-others .df-more { grid-column: 1 / -1; justify-self: start; }
    .df-friend { display: flex; align-items: center; gap: 6px; font-size: 13px; margin-top: 4px; }
    /* the prepub tag beside a friendly name — small, dim, monospace (matches .df-pub on the title line). */
    .df-fpub { font-size: 8px; opacity: 0.5; font-family: monospace; font-weight: 400; margin-left: 5px; letter-spacing: 0; }
    /* when the pier is UNNAMED the pub8 is all there is, so it carries the name's own weight (not shrunk). */
    .df-fpub-solo { font-size: 12px; opacity: 0.8; margin-left: 0; }
    /* the me-row: same list, quieter voice — the friends read at full size, this is the context they sit in */
    .df-me { display: flex; align-items: center; gap: 6px; font-size: 11px; margin-top: 4px; opacity: 0.75; }
    .df-me .df-name { font-weight: 600; }
    .df-me.fresh .df-dot { color: #f0c060; text-shadow: 0 0 5px rgba(240, 190, 110, 0.8); }
    /* a crew row sealed in the last few minutes GLOWS — the Door is where a finished link lands, and the new
       mate's row is the receipt (owner 2026-09-03: "dump us off in the Door, and have a glow behind the new Crew Pier") */
    .df-body.fresh { box-shadow: 0 0 14px 3px rgba(240, 190, 110, 0.45); border-radius: 0.6rem; background: rgba(240, 190, 110, 0.10); }
    .df-friend .df-name { font-weight: 600; }
    .df-dot { color: #5a4a5f; font-size: 10px; }
    .df-dot.here { color: #7fe8bf; text-shadow: 0 0 4px #7fe8bf; }
    .df-dot.fading { color: #d8b86a; }
    /* the half-seal state now lives ON the dot (the row says only light + name): amber and slightly
       alive, because a silently-half-working link is the one state that looks fine and isn't. */
    .df-dot.half { color: #f0c060; animation: df-halfpulse 2.4s ease-in-out infinite; }
    @keyframes df-halfpulse { 0%, 100% { opacity: 0.6 } 50% { opacity: 1 } }
    .df-tag { font-size: 8px; color: #b48fc9; }
    .df-tag.dim { opacity: 0.6; }
    /* the bodies line — the same voice as a .df-tag row: small, dim, informative.  cursor:help +
       pointer-events:auto so the hover long-form is reachable through the .df pointer shield. */
    .df-bodies {
        display: flex; flex-wrap: wrap; align-items: baseline; gap: 6px;
        margin-top: 3px; cursor: help; pointer-events: auto;
    }
    /* a %Invite row — an arrived offer as a visible thing; the state word carries the colour:
       amber while it is in flight (arrived|redeeming), green sealed, red refused. */
    .df-invrow { display: flex; align-items: center; gap: 6px; font-size: 10px; margin-top: 2px; cursor: help; pointer-events: auto; }
    .df-invstate { font-size: 8px; color: #d8c56b; }
    .df-invrow.sealed .df-invstate { color: #7fc98a; }
    .df-invrow.refused .df-invstate, .df-invrow.unreachable .df-invstate { color: #e06a6a; }
    .df-invrow { flex-wrap: wrap; }
    .df-invwhy { flex-basis: 100%; font-size: 9px; color: #b9a98a; }
    .df-invretry { font-size: 9px; margin-left: 4px; padding: 0 4px; cursor: pointer; }
    .df-invx { margin-left: auto; opacity: 0.6; background: none; border: none; color: inherit; pointer-events: auto; }
    .df-invx:hover { opacity: 1; color: #e06a6a; }
    /* the +N more toggle — the cap's release valve, styled to whisper */
    .df-more {
        pointer-events: auto; cursor: pointer; background: none; border: none;
        font-size: 8px; color: #8a7a94; text-align: left; padding: 0;
    }
    .df-more:hover { color: #cbb8d8; }
    /* CALM (calm.ts, owner 2026-09-03: the glowy effects lag a slow page) — when <html data-calm> is
       stamped, every animation and filter halo in this face stops; the layout is untouched. */
    :global(html[data-calm]) * { animation: none !important; filter: none !important; box-shadow: none !important; }
</style>

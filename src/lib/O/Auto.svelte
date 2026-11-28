<script lang="ts">
    // Auto ghost — Story lifecycle owner + page resolver.
    //
    // Auto resolves the boot to a PAGE and runs as that one case:
    //   library — editor (?E) + plain app: the disk-backed book browser (this file's
    //             Library region) + Story lifecycle.
    //   run     — runner (?B): the Creduler + the single ?B Book, NO Library at all.
    // The Library is a region here, lit by the library page (like the Creduler region
    //  is lit by the runner role) — not a separate ghost.
    //
    // Wires: H:Mundo / A:Auto / w:Auto
    //
    // ── Library ──────────────────────────────────────────────────────────────
    //
    //   w/{Library:1}  — container for all known Book particles.
    //     /{Book:'LeafJuggle', ok_pct:0.9, last_run_ms:1712345678, active:true}
    //       /{TimeSpool:1}/{TimeTotal:'beliefs', avg:0.42}
    //           /{sample:0.38, at:1712340000}  — last 10, oldest evicted
    //
    //   Persisted at wormhole/Present/toc.snap via rw_op.
    //   Loaded once (w.c.Li_loaded guard).  Seeded with defaults if absent.
    //
    //   watch_c on Li fires auto_save_library() (outside mutex, via post_do).
    //
    // ── Story lifecycle ───────────────────────────────────────────────────────
    //
    //   Auto is the sole owner of H:Story.  When a book is activated (button
    //   click → e:activateBook), auto_reset_story() tears down the existing
    //   H:Story and post_do()s a fresh one for the new book.
    //
    //   resetStory elvis (from outside): same path.
    //
    // ── UI ───────────────────────────────────────────────────────────────────
    //
    //   Registers LibraryRun in H/{watched:UIs} so Otro mounts it.
    //   Li is placed into H/{watched:ave} so LibraryRun stays reactive.
    //
    // ── Wormhole Lines codec ──────────────────────────────────────────────────
    //
    //   encode_library / decode_library use encode_wh_lines / decode_wh_lines
    //   (from Text ghost).  Any mung errors are i()d into Li as {mung_error:1}
    //   particles and surfaced in LibraryRun.
    //
    // ── Timing history ────────────────────────────────────────────────────────
    //
    //   auto_sync_story_stats() reads TimeSpool/beliefs avg from The (Story ghost)
    //   and writes it back into book.sc.time_avg + book.sc.time_samples (capped 10).
    //   This makes per-book timing history persist across sessions via toc.snap,
    //   which LibraryRun uses to size bubbles by relative rank.

    import { _C, type TheC }    from "$lib/Stuff.svelte"
    import type { House }   from "$lib/O/Housing.svelte"
    import { onMount }      from "svelte"
    import LibraryRun       from "$lib/O/ui/LibraryRun.svelte"
    import { now_in_seconds, now_in_seconds_with_ms } from "$lib/Common";
    import { APP_DATA_DIR } from "$lib/app_data_dir"
    import { boot_param }   from "$lib/boot"
    import { ground_from_toc, ground_learn, ground_read, ground_toc_shipped, ground_role, ground_include, ground_closure, ground_loads } from "$lib/A/ground"
    import { Idento }       from "$lib/Common"
    import { prepubOf }     from "$lib/cluster_trust"
    import { crew_keys, crew_keys_home } from "$lib/O/Funk/Crewkeys"
    import { cluster_name } from "$lib/cluster_name"
    import { SoundSystem }  from "$lib/O/Audio.svelte"

    const DEFAULT_BOOKS = ['LeafJuggle', 'LeafFarm', 'StuffFlipping', 'HohoSurfer']
    const HEAD = 'Present'

    let { M } = $props()

    onMount(async () => {
    await M.eatfunc({

    Run_A_Auto(this: House) {
        const A = this.o({ A: 'Auto' })[0] || this.i({ A: 'Auto' })
        if (!A.o({ w: 'Auto' }).length) A.i({ w: 'Auto' })
        console.log(`📚 ${this.name} Auto wired`)
    },

    get_Library_path() {
        return `wormhole/${HEAD}/toc.snap`
    },
    autovivify_Library() {
        let C = _C({Library:1})
        for (let Book of DEFAULT_BOOKS) {
            C.i({Book})
        }
        return C
    },

//#region identity — Clustation, the next layer of "Automatically becoming who it is"
    // The cluster IDENTITY layer. A %Identity is the per-?I self: it OWNS a %Peering (our real pub
    //  address — 1:1 in the common case) and the trust it earns. It is the CONCRETION of a persisted
    //   identity-thang (the Thangs `identities` table, Peeroleum_spec §10) — the live particle a Dexie
    //    row hydrates into. The signing key rides on the %Identity (/Crew %Key particles, Crewkeys.ts — snappable, the secret munged in Story, never
    //     encoded); Lies_cluster_idento reads the ACTIVE one, so the relay `hello` (LiesLies) binds
    //      prepubOf(pub)→our socket and to:<pub> routes to a VERIFIED Id — the address Waft:Cluster lists.
    //   ?I=<tag> resume (mint first time) · ?I=new always-fresh fork · absent ⇒ inert (legacy key path).
    //    Lives in Auto because deciding our identity IS Auto's job (role/page → who, now → which key).

    // Clustation_mint — a fresh ed25519 keypair, the codebase way (Idento), as a storable
    //  {pub, key, prepub}. pub/key are full hex; prepub is the 16-hex routing address (= header.from /
    //   the %Peering name / the to:<pub> target).  No friendly label — a tab IS its prepub, truncated by
    //    CSS where shown; the human-label field was dead weight (the `id-<6hex>` default was just the prepub).
    async Clustation_mint(this: House) {
        const ido = new Idento()
        await ido.generateKeys()
        const f = ido.freeze()                       // { pub, key } hex
        const prepub = ido.pretty_pubkey()           // 16-hex
        // born rides the stored Thang: "is this identity BRAND NEW?" is a real question the
        //  door asks (a self born today auto-joins a scanned invite — the scan IS the intent).
        return { pub: f.pub as string, key: f.key as string, prepub, born: Date.now() }
    },

    // Clustation_mint_named — mint a REAL fresh keypair and persist+concrete+URL-sync it under its
    //  OWN prepub (a prepub can only be DISCOVERED from a mint, never CHOSEN — so this never accepts
    //   a tag to mint "as"). Shared by ?I=new and the pending-arrest "Generate a new identity" button
    //    (Clustation_generate_for_pending) so both paths mint exactly one way. replaceState (not
    //     assign) rewrites ?I= to the real prepub so a reload RESUMES this identity instead of minting
    //      another — no navigation, just the address bar + a reload's worth of memory.
    async Clustation_mint_named(this: House, H: House, A: TheC, wT: TheC): Promise<{ pub: string; key: string; prepub: string; born?: number }> {
        const stored = await (H as any).Clustation_mint()
        await (H as any).thang_add(wT, stored.prepub, stored)
        ;(H as any).Clustation_concrete(A, stored.prepub, stored)
        if (typeof window !== 'undefined' && window.history?.replaceState) {
            const url = new URL(window.location.href)
            url.searchParams.set('I', stored.prepub)
            window.history.replaceState(null, '', url.toString())
        }
        return stored
    },

    // Clustation_ensure_identity — resolve ?I= and stand up the active %Identity (+ its %Peering)
    //  under A:Clustation, persisted as an `identities` Thang. Idempotent per session (the Auto
    //   caller guards on H.c.identity_up). Async, but no liveQuery race: thang_add/thang_peek hit
    //    Dexie directly and the %Identity is concreted here-and-now, not awaited off a subscription.
    //  A NAMED ?I=<tag> this browser holds no key for is a MISS (2026-08-04, the reload-identity
    //   incident): there is no private half to reconstruct from a bare public prepub, so this used to
    //    silently mint an UNRELATED fresh identity and store it under the requested tag — a stale or
    //     foreign ?I= link then quietly became a different live identity with zero signal, and every-
    //      thing downstream (Pier routing, gen_write signing) broke against the wrong key with no
    //       visible cause. Now a miss ARRESTS instead: it stamps identity_pending on the top House
    //        (Auto's caller reads it to stop past this point, and Lies_channel_up reads it too, so the
    //         wire itself stays silent — no hello signs with a wrong/missing key) and pops the IdHatch
    //          so a human explicitly resolves it — paste the real key, or Generate a new identity.
    async Clustation_ensure_identity(this: House, H?: House): Promise<boolean> {
        // A FOLDER BEING ASKED FOR IS STILL COMING (2026-11-25, the owner's tab: IndexedDB answered 17s late, so the key
        //  missed, the share sat behind OPEN SHARE, and 5s later this arrested into the 🪪 Cluster identity hatch — "set up
        //   cluster trust" over a listener's boot).  While the share is solicited (disk_gated, or a remembered handle
        //    awaiting re-grant: fsa_expired) and not declined, the disk seed below is only waiting for a tap, so hold.
        const folder_asked = (top: any) => { const c: any = top?.c ?? {}; return !!(c.disk_gated || c.fsa_expired) && !c.listen_only }
        H = (H ?? this) as House
        let param = boot_param('I')
        if (!param) return true                       // no identity layer requested — done
        // The Thangs persistence helpers are deposited by a sibling ghost; if the boot tick beat
        //  that mount, report not-done so the caller retries next pass (don't latch).
        if (typeof (H as any).thang_add !== 'function' || typeof (H as any).thang_peek !== 'function') return false
        const A  = H.o({ A: 'Clustation' })[0] || H.i({ A: 'Clustation' })
        const wT = A.o({ w: 'Thangs', thangs: 'identities' })[0]
                || A.i({ w: 'Thangs', thangs: 'identities' })
        wT.c.up = A

        if (param === 'new') {
            const stored = await (H as any).Clustation_mint_named(H, A, wT)
            console.log(`🪪 Identity minted ${cluster_name(stored.prepub)} (${stored.prepub})`)
            return true
        }

        // A SHORT ?I= FINDS ITS ACCOUNT (owner 2026-11-20: "can I only give a tiny bit like ?I=950f … or even names!").  It is
        //  matched against the account dirs in the granted folder (Swarm_account_list): a friendly name off the roster
         //   (identities/toc.snap, any case) or the cluster_name, else hex as a prefix, else anywhere in the prepub.  ONE match
          //   rewrites the bar to the full prepub, so every later boot_param('I') reads the real key's name.
        //  None or several: say so and leave it short, which arrests into the IdHatch like any unknown ?I=.  Waits for the disk
        //   on the seed path's own clock below (identity_seed_since), so a folder that never comes still reaches the hatch.
        if (!/^[0-9a-f]{16}$/.test(param) && param.length >= 1 && typeof location !== 'undefined') {
            const topS = ((H as any).top_House?.() ?? H) as House
            const nav = typeof (H as any).Crate_nav === 'function' ? (H as any).Crate_nav() : null
            if (!nav || typeof (H as any).Swarm_account_list !== 'function') {
                const t0 = (topS.c as any).identity_seed_since ??= Date.now()
                if (Date.now() - t0 < 5000 || folder_asked(topS)) return false
            } else if (!(topS.c as any).identity_short_tried) {
                ;(topS.c as any).identity_short_tried = 1
                const all: string[] = (nav as any).atime_async ? [] : await (H as any).Swarm_account_list(nav, '')
                const want = param.toLowerCase()
                let named: string[] = []
                try {
                    const roster = await (H as any).Swarm_roster_open(nav, '')
                    const friendly = new Map((roster?.o({ Identity: 1 }) ?? []).map((r: any) => [String(r.sc.Identity), String(r.sc.friendly ?? '').toLowerCase()]))
                    named = all.filter(p => friendly.get(p) === want || cluster_name(p).toLowerCase() === want)
                } catch {}
                const hex = /^[0-9a-f]{3,}$/.test(want)
                const pre = hex ? all.filter(p => p.startsWith(want)) : []
                const hits = named.length ? named : pre.length ? pre : hex ? all.filter(p => p.includes(want)) : []
                if (hits.length === 1) {
                    const u = new URL(location.href); u.searchParams.set('I', hits[0])
                    try { const { replaceState } = await import("$app/navigation"); replaceState(u.pathname + u.search + u.hash, {}) }
                    catch { history.replaceState(history.state, '', u) }
                    console.log(`🪪 ?I=${param} → ${hits[0]} (${APP_DATA_DIR}/account)`)
                    param = hits[0]
                } else console.warn(`🪪 ?I=${param} matches ${hits.length ? hits.join(', ') : 'no account'} in ${APP_DATA_DIR}/account`)
            }
        }

        // ALREADY BEING IT IS DONE (2026-10-03, Inko lost its crew).  boot_param reads the LIVE bar, and a ceremony
        //  pins ?I=<prepub> mid-session (LinkDevice finalize_url, InvitePanel) onto a page that booted bare — whose
        //   identity is filed under its ROLE tag ('sound').  This path then concreted a SECOND %Identity filed under
        //    the prepub — a crew of one, no piers — and made it active: the Captain became a stranger and the Door
        //     shut.  The ?I= names a key, not a particle; if the active identity already wears that prepub, stop.
        const act = (H as any).Clustation_self?.(H)
        if (act && String(act.prepub || '') === param) return true
        const peeked = await (H as any).thang_peek('identities', param)
        // A row is only USABLE if its stored prepub IS the tag it is filed under. The old silent-mint
        //  bug wrote MISMATCHED rows — a freshly-minted keypair stored under the tag you ASKED for —
        //   and such a row is a trap, not a resume: Clustation_concrete files %Identity:<tag> but takes
        //    the ADDRESS from stored.prepub, so the tab binds its %Peering (and its relay hello) to a
        //     prepub that isn't the one in the URL. Everything then addresses it by the tag and reaches
        //      nobody — the "no Pier for pong ... to=<other prepub> — DROPPED" cascade, with the tab
        //       looking perfectly healthy from the inside. Refuse it exactly like a miss, and say which.
        const usable = peeked?.pub && peeked?.key && peeked?.prepub === param
        if (usable) {
            // TRIPWIRE (2026-10-03, Inko): a crew-joined Cave logged "Identity active" a SECOND time mid-session and
            //  came out with no crew and no piers — its Captain then read as a stranger.  This path should run once
            //   per page life; if it runs again, say who called and what the identity held before + after.
            const topI = ((H as any).top_House?.() ?? H) as House
            const was = A.o({ Identity: param })[0] as any
            const mates = (n: any) => { try { return (n?.o?.({ Crew: 1 })?.[0]?.o?.({ mate: 1 }) ?? []).map((m: any) => String(m.sc.mate).slice(0, 8) + ':' + String(m.sc.role || '')).join(',') } catch { return '?' } }
            if ((topI.c as any).identity_active_once) {
                console.warn(`🪪⚠ identity RE-CONCRETED mid-session (${param}) — before: ${was ? 'crew[' + mates(was) + '] piers=' + (was.o({ Peering: 1 })[0]?.o({ Pier: 1 })?.length ?? 0) : 'NO %Identity'} — H is ${H === topI ? 'top' : 'NOT top'}`, new Error('re-concrete').stack)
            }
            ;(topI.c as any).identity_active_once = 1
            ;(H as any).Clustation_concrete(A, param, peeked)
            if (was) { const now = A.o({ Identity: param })[0] as any; if (now !== was || mates(now) !== mates(was)) console.warn(`🪪⚠ identity concrete CHANGED the crew: ${mates(was)} → ${mates(now)}${now !== was ? ' (a NEW %Identity)' : ''}`) }
            console.log(`🪪 Identity active ${cluster_name(peeked.prepub)} (${peeked.prepub})`)
            return true
        }

        // DEXIE MISS → TRY THE DISK before arresting (2026-08-04, the second lost-identity of the day).
        //  The keys were never gone: Swarm_account_save has been writing the whole account (keypair
        //   embedded) to .jamsend/account/<prepub>/toc.snap all along, and Swarm_boot_seed reads it back.
        //    Nothing called it at boot, so a browser with a cleared Dexie arrested next to its own key.
        //  This is Identity_persist_todo §3's "one owed seam". Guards, each load-bearing:
        //   NAV NOT UP YET → return false, do NOT arrest. Auto re-enters ensure_identity every boot pass
        //    (the thang_add guard above uses the same retry), and A:Wormhole/c.nav is null until the disk
        //     stands up. Bounded by SEED_WAIT_MS so a browser with no share at all still reaches the
        //      arrest instead of retrying forever — silence must degrade to the hatch, never to a hang.
        //   REMOTE NAV → REFUSED, and not merely as policy. .jamsend is owner-local: the Wormhole will
        //    not serve any path with a .jamsend segment over the wire, so a remote nav CANNOT answer this
        //     read — and awaiting an atime_async nav here would deadlock anyway (Crate_nav's own caveat:
        //      its promise settles off an inbound relay frame whose delivery itself needs Atime, and we
        //       are under the beliefs mutex). Do not "fix" a failing seed by relaxing either half.
        //  The seed grafts into a DETACHED vault, never the live tree: we want the keypair, and an
        //   unattached C snaps nothing. Piers/grants under the seeded identity are therefore NOT adopted
        //    here — Swarm_piers_rehydrate owns that rail and reads Dexie, which is empty in exactly this
        //     scenario. Friends still need a re-graft pass; the key (what the arrest is about) is restored.
        //  ONCE, not once-per-pass: on an arrest ensure_identity returns false and Auto re-enters it on
        //   EVERY boot pass, so an un-guarded read here would hammer the disk forever. identity_seed_tried
        //    is stamped as soon as a real attempt completes (nav present, found or not) — a second read
        //     could not answer differently. The nav-not-up branch deliberately does NOT stamp it: that is
        //      the one case where waiting genuinely changes the answer.
        //   GHOST NOT DEPOSITED YET → return false, do NOT arrest (2026-08-08, Identity_persist_todo
        //    §6.2). Swarm_boot_seed and Crate_nav are eatfunc'd by sibling ghosts via the Creduler, i.e.
        //     ALWAYS later than the first boot pass — so a cold boot used to skip this whole block and
        //      fall straight through to the arrest, every time, with a perfectly good account on disk.
        //       It is the same retry-not-latch idiom as the thang_add mount guard at the top and the
        //        nav-not-up branch just below, and it shares their SEED_WAIT_MS clock deliberately:
        //         one budget for "the disk seed is not POSSIBLE yet", however many reasons stack up,
        //          so a build where the ghost genuinely never lands still reaches the hatch instead of
        //           hanging. Not stamped identity_seed_tried, for the nav branch's reason — waiting is
        //            exactly what changes the answer. If the ghosts land AFTER the arrest the seed still
        //             runs on the next pass and lifts it (Clustation_concrete clears the flag), so a
        //              slow Creduler degrades to a late resume, never to a stuck one.
        const SEED_WAIT_MS = 5000
        const topH = ((H as any).top_House?.() ?? H) as House
        const seed_ghosts = typeof (H as any).Swarm_boot_seed === 'function'
                         && typeof (H as any).Crate_nav === 'function'
        if (!seed_ghosts && !(topH.c as any).identity_seed_tried) {
            const t0 = (topH.c as any).identity_seed_since ??= Date.now()
            if (Date.now() - t0 < SEED_WAIT_MS) return false
        }
        if (seed_ghosts && !(topH.c as any).identity_seed_tried) {
            const nav = (H as any).Crate_nav()
            if (!nav) {
                // disk not up yet — hold the arrest open for a beat, then fall through to it.
                //  …or for as long as the folder is being ASKED for (folder_asked): the key is on that disk.
                const t0 = (topH.c as any).identity_seed_since ??= Date.now()
                if (Date.now() - t0 < SEED_WAIT_MS || folder_asked(topH)) return false
            } else if ((nav as any).atime_async) {
                ;(topH.c as any).identity_seed_tried = 1
                console.warn(`🪪 identity disk-seed skipped — nav is REMOTE; ${APP_DATA_DIR} never crosses the wire.`)
            } else {
                ;(topH.c as any).identity_seed_tried = 1
                try {
                    const vault = _C({ Account: 1, of: 'BootSeed' })
                    const seed  = await (H as any).Swarm_boot_seed(nav, '', vault, param)
                    const keys  = seed?.ident ? crew_keys(seed.ident) : null
                    if (keys?.pub && keys?.key && seed.prepub === param) {
                        const stored = { pub: keys.pub, key: keys.key, prepub: seed.prepub,
                                         born: seed.ident.sc.born, friendly: seed.ident.sc.friendly }
                        await (H as any).thang_add(wT, stored.prepub, stored)   // so the NEXT boot is a Dexie hit
                        const live = (H as any).Clustation_concrete(A, param, stored)
                        delete (topH.c as any).identity_seed_since
                        console.log(`🪪 Identity RESTORED from disk ${cluster_name(stored.prepub)} (${stored.prepub}) — ${APP_DATA_DIR}/account`)
                        // THE SECOND-RELOAD TRAP (2026-08-08, Identity_persist_todo §5 audit item 3,
                        //  §6.6). The line above restores the KEY and nothing else. The vault we just
                        //   seeded also holds the whole ledger this account owns — its %Piers (friends),
                        //    its %Idzeugs (the single-use invite serials its own door checks) and its
                        //     %ChainRoots — and we are about to drop the vault on the floor. Today that
                        //      merely looks like amnesia; it bites HARDER on reload #2, because by then
                        //       the identity is in Dexie, the disk is never consulted again (§6.0, and
                        //        that is correct), and the standup rehydrates a ledger from a stash
                        //         nobody ever wrote. Friends vanish and the owner's own invites answer
                        //          'unknown' — silently, on both counts.
                        //  So mirror the vault's ledger into the stash HERE, at the one moment we hold
                        //   both halves: concrete has just set active (the live-self guard inside every
                        //    _stash verb needs that, hence the ordering — do not hoist this), and the
                        //     vault is still in scope. We stash rather than graft particles on purpose:
                        //      the standup rehydrate rail already rebuilds them from the stash, is
                        //       idempotent, and is the path a warm reload proves every day — a
                        //        hand-rolled second grafter would be a second thing to keep true.
                        //  Non-fatal by construction: an identity restored WITHOUT its friends still
                        //   boots and still signs, which is strictly better than an arrest, so a throw
                        //    in here must never cost the key we just went to such lengths to recover.
                        try {
                            const got = (H as any).Swarm_restash_all?.(live, seed.ident)
                            if (got && (got.piers || got.izzes || got.roots))
                                console.log(`🪪 ledger restashed — ${got.piers} pier(s), ${got.izzes} invite(s), ${got.roots} chain root(s)`)
                        } catch (er) {
                            console.warn(`🪪 ledger restash failed (key is safe) — ${String(er).slice(0, 120)}`)
                        }
                        return true
                    }
                    if (seed?.prepub && seed.prepub !== param)
                        console.warn(`🪪 disk holds ${seed.others?.length ?? 0} account(s) but none is ${param}.`)
                } catch (er) {
                    console.warn(`🪪 identity disk-seed failed — ${String(er).slice(0, 120)}`)
                }
            }
        }

        // MISS (or a corrupt mismatched row) — arrest, don't substitute (see the doc comment above).
        const why = (peeked?.pub && peeked?.key)
            ? `stored row is CORRUPT — filed under ${param} but holds the keypair for ${peeked.prepub} (the old silent-mint bug). Generating a new identity is the clean fix; delete the bad row if you want the tag freed.`
            : `no key for ${param} is stored in this browser.`
        const top = ((H as any).top_House?.() ?? H) as House
        if ((top.c as any).identity_pending !== param) {
            (top.c as any).identity_pending = param
            ;(top.c as any).identity_pending_why = why
            console.warn(`🪪⚠ identity ARRESTED — ${why} Boot is held; resolve via the 🪪 hatch.`)
            const bag = (H as any).Lies_lens_bag?.()
            if (bag && !bag.oa({ Lens: 'Panel', of_Funkcion: 'IdHatch' })) {
                (H as any).Lies_lens_toggle?.('Panel', 'IdHatch', { altitude: 88 })
                ;(top.c as any).identity_hatch_auto = 1     // the arrest opened it — the resume closes it (Clustation_concrete)
            }
        }
        return false
    },

    // Clustation_generate_for_pending — the human's explicit "yes, make me a new one" for an
    //  ?I=<tag> this browser could not resume (the arrest above). A no-op unless a miss is actually
    //   pending, so a stray call (e.g. a stale button re-render) can't mint an unwanted identity.
    async Clustation_generate_for_pending(this: House, H?: House): Promise<boolean> {
        H = (H ?? this) as House
        const top = ((H as any).top_House?.() ?? H) as House
        if (!(top.c as any).identity_pending) return false
        if (typeof (H as any).thang_add !== 'function') return false
        const A  = H.o({ A: 'Clustation' })[0] || H.i({ A: 'Clustation' })
        const wT = A.o({ w: 'Thangs', thangs: 'identities' })[0]
                || A.i({ w: 'Thangs', thangs: 'identities' })
        wT.c.up = A
        await (H as any).Clustation_mint_named(H, A, wT)
        delete (top.c as any).identity_pending
        delete (top.c as any).identity_pending_why
        return true
    },

    // Clustation_concrete — make `stored` the live, ACTIVE %Identity under A:Clustation, owning its
    //  %Peering (the pub address, 1:1).  Keys ride on .c (a secret: never sc, never encoded); the
    //   active flag rides 1/absent so it stays snap-clean, and only ONE %Identity is active at a time.
    //    The single concretion both the ?I= mint|peek (ensure_identity) and the .env adopt (IdHatch)
    //     funnel through, so a key from either source becomes the same first-class object.
    Clustation_concrete(this: House, A: TheC, tag: string, stored: { pub: string; key: string; prepub: string; born?: number; friendly?: string }): TheC {
        for (const old of A.o({ Identity: 1 }) as TheC[]) delete old.sc.active
        const ident = A.oai({ Identity: tag }) as TheC
        ident.c.up = A
        ident.sc.prepub = stored.prepub
        // birth date, snap-clean (yyyy-mm-dd): the door's born-today auto-join reads it, the
        //  DoorFace shows it.  Absent on pre-born Thangs and adopted legacy keys — honestly old.
        if (stored.born) ident.sc.born = new Date(stored.born).toISOString().slice(0, 10)
        // cosmetic handle: a memorable face for the roster, derived from the prepub (which stays
        //  the real address).  Snap-clean scalar string; every mint|adopt funnels through here.
        ident.sc.nick = cluster_name(stored.prepub)
        ident.sc.active = 1
        const peering = ident.oai({ Peering: 1, name: stored.prepub }) as TheC
        peering.c.up = ident
        // the CHOSEN name (friendly) rehydrates onto both the identity and its page — this is
        //  what crosses the wire (Swarm_page → invites → the friend's roster), so a named self
        //   stays named across reloads.  Chosen via Clustation_friendly; absent = unnamed yet.
        if (stored.friendly) {
            ident.sc.friendly = stored.friendly
            peering.sc.friendly = stored.friendly
        }
        // THE KEY IS A PARTICLE (Crewkeys.ts, Crew_todo §4a REFINED): /Crew,soul / Key / mate:<me>,role:Captain —
        //  a crew of one from birth.  After the Peering so the snap order stays Peering-then-Crew.
        crew_keys_home(ident, { pub: stored.pub, key: stored.key, prepub: stored.prepub })
        ;(this as House).c.active_identity = ident
        // LIFT THE ARREST HERE (2026-08-08, Identity_persist_todo §6.3). identity_pending used to be
        //  cleared only by the two HUMAN gestures — Clustation_generate_for_pending and the IdHatch
        //   paste — so a boot that found its key on disk concreted it and stayed held anyway: the gate
        //    at the Auto caller (`if (top.c.identity_pending) return`) runs before everything downstream,
        //     so w:Story never stood up with the key sitting right there in hand. Observed on the daemon:
        //      an active identity, the account re-mirrored at 24s, and no Story across a full 60s run.
        //  This is the single chokepoint EVERY resume path funnels through (?I= Dexie hit, disk seed,
        //   legacy adopt, role default, mint) — which is the point. Clearing it anywhere else means the
        //    next resume path someone adds re-opens the hole. Concreting a key IS the answer to the
        //     arrest, whoever supplied it, so the flag has no business outliving this line. The two
        //      manual clears (Clustation_generate_for_pending, Clustation_adopt) are now redundant
        //       rather than wrong — left in place, they cost nothing and read as intent.
        const topC = (((this as any).top_House?.() ?? this) as House).c as any
        if (topC.identity_pending) { delete topC.identity_pending; delete topC.identity_pending_why }
        // …AND THE HATCH THE ARREST POPPED GOES WITH IT (owner 2026-11-12: a boot without the folder arrested, the grant resumed the key,
        //  and the splash lifted onto the cluster-identity hatch — "NOT in the trust flock…" — a page no listener should see).  Only the
        //   arrest's own pop: a hatch the human opened from 🪪 stays.
        if (topC.identity_hatch_auto) {
            delete topC.identity_hatch_auto
            try {
                const bag = (this as any).Lies_lens_bag?.()
                if (bag?.oa({ Lens: 'Panel', of_Funkcion: 'IdHatch' })) (this as any).Lies_lens_dismiss?.('Panel', 'IdHatch')
            } catch {}
        }
        return ident
    },

    // Clustation_friendly — NAME YOURSELF (the first-time move): stamp the chosen name on the
    //  active %Identity + its %Peering page (what invites carry), and persist it into the
    //   identities Thang under BOTH homes the identity answers to — its prepub tag and this
    //    page's role tag (a role-resumed boot must find the name too).  Returns false while
    //     the Thangs mount is still booting (caller can retry).
    async Clustation_friendly(this: House, name: string, H?: House): Promise<boolean> {
        H = (H ?? this) as House
        const top = (H.top_House?.() ?? H) as House
        const A = (top.o({ A: 'Clustation' }) as TheC[])[0]
        const ident = A && (A.o({ Identity: 1 }) as TheC[]).find(i => i.sc.active)
        // thang_put, not thang_add: the identity IS already stored under these tags — a rename
        //  is an update, and add's duplicate-throw was the bug that kept the name box open forever.
        if (!ident || !crew_keys(ident) || typeof (H as any).thang_put !== 'function') return false
        const clean = String(name ?? '').split(',').join(' ·').trim().slice(0, 24)
        // at least one letter or digit, in any script (owner 2026-10-07: "one word character at least") — `!!!` or a
        //  lone `·` is not a name anyone can be called by
        if (!/[\p{L}\p{N}]/u.test(clean)) return false
        // a name is not an address: a browser autofill (or a paste) that drops a URL into the name box would
        //  otherwise sail as the crew name ("add to your Crew the device showing https://…", 2026-09-03)
        if (/^[a-z][a-z0-9+.-]*:\/\//i.test(clean) || /^[\w.-]+\.[a-z]{2,}(\/|$)/i.test(clean)) return false
        // …nor an invite: a pasted token (`<16 hex>*<serial>*Music*…`) became a friend's name at jamserve (Pier 65ce7ac4,
        //  named `7950f300faa8a4f9*22243*M`, found 2026-10-25) — the 24-char cut leaves exactly that shape
        if (/^[0-9a-f]{16}\*/i.test(clean) || /[?&#]Iz=/.test(String(name ?? ''))) return false
        ident.sc.friendly = clean
        const peering = ident.o({ Peering: 1 })[0] as TheC | undefined
        if (peering) peering.sc.friendly = clean
        const wT = A.o({ w: 'Thangs', thangs: 'identities' })[0] || A.i({ w: 'Thangs', thangs: 'identities' })
        wT.c.up = A
        const born = ident.sc.born ? Date.parse(String(ident.sc.born)) : undefined
        const ik = crew_keys(ident)
        if (!ik) return false
        const stored = {
            pub: ik.pub, key: ik.key, prepub: String(ident.sc.prepub),
            ...(born ? { born } : {}), friendly: clean,
        }
        await (H as any).thang_put(wT, String(ident.sc.prepub), stored)
        const role = (top.c as any)?.id_role
        if (role) await (H as any).thang_put(wT, String(role), stored)
        ident.bump()
        return true
    },

    // Clustation_pin — store the ACTIVE identity under its OWN prepub tag, so a ?I=<prepub> boot
    //  RESUMES it.  The door calls this when a claimed ?Iz rewrites the address bar to ?I=<prepub>:
    //   a role-tagged default identity ('sound') is stored only under its role, and without the pin
    //    that reload would mint a STRANGER under the prepub tag — the friendship left on the old key.
    async Clustation_pin(this: House, H?: House): Promise<boolean> {
        H = (H ?? this) as House
        // WRONG SHAPE, FIXED 2026-08-08: this used to ask Clustation_active_identity, which returns the
        //  SIGNING KEY `{pub, key}` — a plain object with no `.c` — and then guarded on the identity's key.
        //   That guard could never pass, so Clustation_pin has ALWAYS returned false at its first line
        //    and has never pinned anything. Nothing caught it because the only caller (the door's
        //     ?Iz→?I swap) treats a false as "not mounted yet, fine" — so the failure it exists to
        //      prevent, minting a STRANGER under the prepub tag on the next reload, is exactly the
        //       failure it has been silently allowing. A verb whose whole body is unreachable reads as
        //        working code in every review; the tell was Identity_persist_todo §6.4 still being open
        //         when a verb that closes it was sitting right here. Resolve the PARTICLE instead —
        //          same two-step Clustation_active_identity itself uses (stamped ref, then the
        //           %Identity,active flag so an HMR re-mix still resolves).
        const top = ((H as any).top_House?.() ?? H) as House
        let ident = (top.c as any)?.active_identity as TheC | undefined
        if (!ident) {
            const Ac = (top.o({ A: 'Clustation' }) as TheC[])[0]
            ident = Ac && (Ac.o({ Identity: 1 }) as TheC[]).find(i => i.sc.active)
        }
        // thang_put: a re-pin of an already-pinned prepub is a no-op update, not a clash — the
        //  add-throw here silently killed the ?Iz→?I address-bar swap downstream of a re-join.
        if (!ident || !crew_keys(ident) || typeof (H as any).thang_put !== 'function') return false
        const A  = H.o({ A: 'Clustation' })[0] || H.i({ A: 'Clustation' })
        const wT = A.o({ w: 'Thangs', thangs: 'identities' })[0] || A.i({ w: 'Thangs', thangs: 'identities' })
        wT.c.up = A
        const born = ident.sc.born ? Date.parse(String(ident.sc.born)) : undefined
        const pk = crew_keys(ident)
        if (!pk) return false
        await (H as any).thang_put(wT, String(ident.sc.prepub), {
            pub: pk.pub, key: pk.key, prepub: String(ident.sc.prepub),
            ...(born ? { born } : {}),
            ...(ident.sc.friendly ? { friendly: String(ident.sc.friendly) } : {}),
        })
        return true
    },

    // Clustation_mirror_account — THE WRITE SIDE (2026-08-08, Identity_persist_todo §6.1 "gap 1").
    //  Auto.svelte used to claim, a few hundred lines up, that "Swarm_account_save has been writing the
    //   whole account to .jamsend/account/<prepub>/toc.snap all along". It has not: every caller of
    //    Swarm_persist in the tree was inside the SwarmDisk Book. So the read side wired 2026-08-04 has
    //     been arresting next to an account dir that nothing ever created — the whole of "editor lost
    //      its crypto again!?". Rung 2 was built at the model layer and simply had no app caller.
    //  ORDERING IS THE WHOLE SAFETY ARGUMENT (§6.5): this goes LAST, after gaps 2+3, and never before.
    //   Alone it makes things strictly WORSE — it creates the very file the broken read then arrests
    //    on, turning an honest "no key stored" into "restored from disk and held forever". 2 and 3 are
    //     in and proven above, so it is safe now and was not this morning.
    //  Guards, each load-bearing and each the same one the READ carries, for the same reasons:
    //   NO NAV → not an error, just not yet (FSA needs a gesture); we retry on a later tick.
    //   REMOTE NAV → REFUSED. .jamsend is owner-local by law — the Wormhole will not serve a path with
    //    a .jamsend segment over the wire, and awaiting an atime_async nav here would deadlock under
    //     the beliefs mutex (Crate_nav's own caveat). Do not relax either half to "fix" a failing write.
    //   NEVER PER TICK — the write is an enWaft of the whole account. Fire on a VERSION BUMP.
    //  On the trigger, honestly: §6.1 asks for a `Waft:Account` bump, and no such Waft exists in the
    //   live tree, so this watches the two shelves that actually move — the %Identity (a rename bumps
    //    it; Clustation_friendly calls ident.bump()) and its %Peering (piers, grants and Idzeugs are
    //     created under it, and creation bumps). That is a heuristic, not a proof: a mutation that
    //      bumps NEITHER would not re-mirror until the next boot. It is strictly better than the
    //       daemon's proven floor (once per identity per boot) and worth tightening if a case shows up.
    //  §6.0 stands: this is write-through, ONE direction. It never reads disk back to compare — a
    //   "is the disk still right?" check is exactly the round trip the owner refused.
    async Clustation_mirror_account(this: House, H?: House): Promise<boolean> {
        H = (H ?? this) as House
        if (typeof (H as any).Swarm_persist !== 'function' || typeof (H as any).Crate_nav !== 'function') return false
        const top = ((H as any).top_House?.() ?? H) as House
        let ident = (top.c as any)?.active_identity as TheC | undefined
        if (!ident) {
            const Ac = (top.o({ A: 'Clustation' }) as TheC[])[0]
            ident = Ac && (Ac.o({ Identity: 1 }) as TheC[]).find(i => i.sc.active)
        }
        if (!ident || !crew_keys(ident)) return false
        // THE CANONICAL ADDRESS IS THE WRITE LOCK (§7.4f / §6.6). Landing the write side is what gives
        //  the two-writers problem teeth: an always-up daemon and a tab that renames itself both mirror
        //   `.jamsend/account/<prepub>/`, there is no merge, and divergence is last-write-wins — so one
        //    of them loses silently, which for a spent invite is a security property, not a nicety.
        //  The ruling needs no new mechanism: only the place holding the BARE `<prepub>` may write;
        //   serial-numbered places (`<prepub>_1`, after a Steal Back) are readers. The token is an
        //    address that already exists and that an arriving session wants anyway. Advisory by design —
        //     every place here is the owner, so it is honoured by the code, not enforced against a
        //      modified client. Fails SAFE: if Swarm_address isn't deposited we simply don't write,
        //       which is exactly the behaviour that shipped before tonight.
        //  NOTE what this does NOT cover — §7.4f's re-read at reinstate. A place that hands back the
        //   canonical address and later takes it again will write from its own live tree, stale by
        //    whatever the borrower changed. Still owed; do not read this guard as closing §6.6.
        const addr = (H as any).Swarm_address?.(ident)
        if (addr && addr !== ident.sc.prepub) {
            if (!(top.c as any).account_mirror_muted) {
                ;(top.c as any).account_mirror_muted = 1
                console.log(`🪪 account mirror held — this place holds ${addr}, not the canonical ${ident.sc.prepub}; the bare-name holder owns the write.`)
            }
            return false
        }
        // THE REINSTATE HOLD (§7.4f "disk wins"): Swarm_reinstate stamps this the moment a body
        //  takes the bare name back — its live tree is stale by whatever the borrower wrote, and
        //   writing it now would clobber the fresher disk.  Held until the caller re-reads the
        //    account dir and clears the flag; loud once, because a silent hold reads as "mirrored".
        if ((top.c as any).account_mirror_stale) {
            if (!(top.c as any).account_mirror_stale_said) {
                ;(top.c as any).account_mirror_stale_said = 1
                console.warn(`🪪 account mirror held — reinstated at the bare name but the live tree predates the borrow; re-read ${APP_DATA_DIR}/account/${ident.sc.prepub}/ (disk wins, §7.4f) then clear account_mirror_stale.`)
            }
            return false
        }
        const peering = (ident.o({ Peering: 1 }) as TheC[])[0]
        // FOLD THE PEERING'S CHILDREN IN, not just the Peering itself — the tightening the comment
        //  above asks for ("a heuristic, not a proof … worth tightening if a case shows up").  A case
        //   showed up, 2026-08-13: a tab moved origin carrying the same ?I= and the same FSA folder,
        //    restored its identity and all 40 records, and came up `piers=0` — the Pier was never on
        //     disk to restore.  `bump()` is LOCAL (Stuff.svelte.ts — it moves this particle's serial,
        //      never its parent's), so any direct-child mutation that does NOT route through
        //       Swarm_iz_mark (which has bumped the %Peering itself since "redeeming compat",
        //        21c2ad6b) moves no version this mark could see.  The kin fold is the wider net:
        //         any bump on a DIRECT child of the Peering — %Pier or %Idzeug — moves the mark,
        //          however it got there.  A GRANDCHILD that bumps nothing above it is still missed —
        //           smaller than the hole this closes, but a hole, so say so.
        //  Cost is one walk of a handful of particles per evaluation — no enWaft, so the "NEVER PER
        //   TICK" ruling above still holds: this decides whether to encode, it does not encode.
        const kin = peering ? (peering.o() as TheC[]) : []
        let kinmark = 0
        for (const k of kin) kinmark += (+k.version || 0)
        // THE LEDGER PRINT (Phase 2, Persistence_todo §5.2) — the tightening that retires the
        //  heuristic's admitted hole ("a mutation that bumps NEITHER would not re-mirror until the
        //   next boot").  Versions are a PROXY for the durable ledgers; the stash IS them —
        //    Swarm_izzes (serials + claimed), Swarm_piers (seals + grants), Swarm_roots — and every
        //     _stash verb writes it, so hashing its content makes the mark a proof over the facts
        //      the snap exists to carry.  A grandchild mutation that bumps nothing above it still
        //       moves this print, and a settle nudge can no longer be swallowed by a stale mark.
        //  djb2 over one JSON.stringify of a few small objects — the same stretch the stashed
        //   deep-watch $effect already walks every change, so this adds no new cost class.  The
        //    stash spans all identities held here; a foreign identity's change re-mirrors this one
        //     spuriously at worst — one idempotent write-through, not a correctness cost.
        let ledger = ''
        try {
            const st = (top as any).stashed
            if (st) {
                const j = JSON.stringify([st.Swarm_izzes ?? 0, st.Swarm_piers ?? 0, st.Swarm_roots ?? 0])
                let h = 5381
                for (let i = 0; i < j.length; i++) h = ((h * 33) ^ j.charCodeAt(i)) >>> 0
                ledger = h.toString(36)
            }
        } catch { /* an unreadable stash prints as '' — the mark falls back to exactly the old heuristic */ }
        const mark = `${ident.sc.prepub}:${ident.version}:${peering?.version ?? 0}:${kin.length}:${kinmark}:${ledger}`
        // a matching mark means the disk already says all of this — an idempotent settle's owed
        //  flag is therefore SATISFIED here, not pending; leaving it set would show "settling…"
        //   forever after a repeat handshake that changed nothing.
        if ((top.c as any).account_mirror_mark === mark) { delete (top.c as any).account_settle_owed; return false }
        // THE NAV GUARD COMES AFTER THE MARK, AND IT IS LOUD.  A:Wormhole/c.nav is runtime-only —
        //  wiped by every reload, absent until the FSA gesture — so before openshare NOTHING can
        //   reach `.jamsend/account/`.  That used to be a silent `return false`, which made a real
        //    durability hole invisible: Piers have no Dexie home (the identities Thang stores only
        //     {pub,key,prepub,born,friendly}; iz marks at least have the Swarm_iz_stash twin), so a
        //      tab closed before its first openshare takes its Peering to the grave.  We cannot
        //       write without a handle — but we CAN say the write is owed, once per owed state.
        const nav = (H as any).Crate_nav()
        if (!nav || (nav as any).atime_async) {
            if ((top.c as any).account_mirror_owed !== mark) {
                ;(top.c as any).account_mirror_owed = mark
                console.warn(`🪪 account write OWED — Peering state moved but no share is open (no nav); it lands at the next openshare. Until then Piers/invite-serials exist only in this tab.`)
            }
            return false
        }
        delete (top.c as any).account_mirror_owed
        // AT MOST ONE MIRROR PER 30s (2026-11-13, owner: "FSA can be slower than Dexie and we shouldn't be
        //  too brittle").  The account carries live wire state (%Reach/%Want/%IveGot) and the pool library,
        //   so while music flows it really does change every few seconds — and each pass is an enWaft of the
        //    whole account plus a full FSA rewrite.  Dexie is the working store and keeps every change; this
        //     folder copy is the durable backup, so it can trail by 30s.  The first pass of a life is never
        //      held (account_mirror_at is .c, so unset after a reload).  Held = the mark stays unstamped, so
        //       the change stays owed, and one timer nudges the pass when the window opens.
        const MIRROR_GAP_MS = 30000
        const since = Date.now() - (+(top.c as any).account_mirror_at || 0)
        if ((top.c as any).account_mirror_at && since < MIRROR_GAP_MS) {
            if (!(top.c as any).account_mirror_later) {
                ;(top.c as any).account_mirror_later = setTimeout(() => {
                    delete (top.c as any).account_mirror_later
                    ;(H as any).Clustation_mirror_nudge?.(H)
                }, MIRROR_GAP_MS - since + 50)
            }
            return false
        }
        // STAMP BEFORE THE AWAIT, not after: the boot tick is async and re-enters, so a mark written
        //  on the far side of the write would let a second pass start the same enWaft concurrently.
        ;(top.c as any).account_mirror_mark = mark
        try {
            // TIMEBOX THE WRITE — THE BELIEFS MUTEX MUST NEVER HANG ON DISK (2026-08-31, the eed 609s
            //  wedge).  This await runs INSIDE the beliefs-mutex chain (the boot tick), and Swarm_persist
            //   → Swarm_account_save is a RAW FSA write — unlike wormhole ops it rides no Wormhole_park,
            //    so it has NO WH_OP_TIMEOUT.  An FSA handle that goes bad mid-session (seen live today:
            //     the editor tab lost its FSA) can leave the write pending FOREVER → the mutex held →
            //      no House drains → pier_hellos unprocessed, presence dead, the whole soul "offline"
            //       while the tab looks alive.  15s: far above any honest local write.  On timeout we
            //        LEAVE the mark SET (deliberately NOT the catch's clear-the-mark) — the underlying
            //         write may still be in flight, and clearing would let the next tick start a second
            //          concurrent enWaft on the same file; the mark blocks re-entry until the account
            //           versions again, at which point a truly dead handle costs 15s, not forever.
            const wrote_was = (ident.c as any).account_wrote_at
            const overran = Symbol('mirror-overran')
            const raced = await Promise.race([
                (H as any).Swarm_persist(nav, '', ident).then(() => true),
                new Promise(r => setTimeout(() => r(overran), 15000)),
            ])
            if (raced === overran) {
                console.error(`🪪🧱 account mirror overran 15s — FSA handle wedged? The write is abandoned (not cancelled); the mirror stays owed until the account next versions. The beliefs mutex is NOT held hostage.`)
                return false
            }
            // THE ACK EDGE (Persistence_todo §5.3): stamp when the mirror last LANDED and consume
            //  the settle-owed flag — the browser's counterpart of the daemon's persist_account
            //   consuming it.  DoorFace derives "settling… / settled ✓" from exactly these.
            ;(top.c as any).account_mirror_at = Date.now()
            delete (top.c as any).account_settle_owed
            // only a REAL write is said — Swarm_account_save skips a byte-identical one (and stamps
            //  account_wrote_at when it does write), so a quiet pass stays quiet.
            if ((ident.c as any).account_wrote_at !== wrote_was) console.log(`🪪 account mirrored → ${APP_DATA_DIR}/account/${ident.sc.prepub}/toc.snap`)
            return true
        } catch (er) {
            // Clear the mark so a transient failure (a gesture-less FSA handle, a full disk) retries
            //  on the next bump rather than latching this identity un-mirrored for the whole session.
            delete (top.c as any).account_mirror_mark
            console.warn(`🪪 account mirror failed — ${String(er).slice(0, 120)}`)
            // A REFUSED WRITE IS A LAPSED GRANT (owner 2026-11-25: "NotAllowedError … it didn't bother asking for an FSA").  Housing's
            //  Wormhole tick re-checks the handle's permission and, if it is gone, raises the OPEN SHARE bar naming the folder.
            if (/NotAllowed/.test(String((er as any)?.name || er))) (top.c as any).fsa_lapsed = 1
            return false
        }
    },

    // Clustation_mirror_nudge — the EVENT edge of the mirror above.  The mirror is evaluated by the
    //  Auto() pass, and Auto() runs only when the beliefs drive ticks — but the mutation that matters
    //   most is a plain click handler (InvitePanel.mint → Swarm_invite_url → Swarm_iz_mark; no elvis,
    //    no req), which never wakes the drive.  So "calling it every tick is the intended use" (above)
    //     presumed ticks a quiet Library page does not have.  Measured 2026-08-13: mint invites,
    //      nothing reaches disk until the next openshare — the gesture that happens to both supply
    //       the nav AND tick the drive.  The mutation seam (Swarm_iz_mark) now calls THIS instead of
    //        waiting to be noticed.
    //  Debounced + single-flight, because the seam can fire in a tight loop: a blotter winds the
    //   counter 126 times, and 126 concurrent enWafts of one file is exactly the overlapping-writers
    //    corruption Swarm_share_beat's single-flight exists to prevent.  One trailing timer → one
    //     write of whatever the tree says when it fires; a nudge landing mid-write re-arms behind the
    //      flight rather than overlapping it.  The timer id rides top.c — runtime-only, never
    //       encoded, dies with the tab, and that is correct: an unfired nudge is re-owed by the MARK
    //        comparison on the next evaluation, never by the timer surviving.
    Clustation_mirror_nudge(this: House, H?: House): void {
        H = (H ?? this) as House
        const top = ((H as any).top_House?.() ?? H) as House
        const c = top.c as any
        if (c.account_mirror_timer) return
        c.account_mirror_timer = setTimeout(async () => {
            delete c.account_mirror_timer
            if (c.account_mirror_flying) {
                // STALE-FLIGHT BREAKER (2026-08-13, the latch audit): a HUNG (not thrown) FSA write
                //  never reaches its finally — flying stayed truthy, this branch re-armed every 500ms
                //   forever, and the mark (stamped before the await) kept claiming the write landed.
                //    Same contract as Swarm_latch_stale: past 60s, say it, drop the lying mark, go.
                if (Date.now() - (+c.account_mirror_flying || 0) < 60000) { (H as any).Clustation_mirror_nudge?.(H); return }
                console.warn('🪪⚠ account mirror write hung >60s — latch broken, mark dropped, rewriting')
                delete (top.c as any).account_mirror_mark
            }
            c.account_mirror_flying = Date.now()
            try { await (H as any).Clustation_mirror_account?.(H) }
            finally { delete c.account_mirror_flying }
        }, 500)
    },

    // Clustation_adopt — take an EXTERNAL keypair (a pasted .env.cluster-<role> — IdHatch) and make
    //  it a first-class %Identity, exactly as ?I= does for a minted|peeked one.  Persists it to the
    //   `identities` Thang (named by prepub) so it survives reload, then concretes + activates it.
    //    Returns false if the Thangs persistence isn't mounted yet (caller can retry).  This is the
    //     migration: the cluster key stops living in the bare .stashed.cluster_idento slot.
    async Clustation_adopt(this: House, keypair: { pub: string; key: string }, H?: House): Promise<boolean> {
        H = (H ?? this) as House
        if (typeof (H as any).thang_put !== 'function') return false
        const prepub = prepubOf(keypair.pub)
        const stored = { pub: keypair.pub, key: keypair.key, prepub }
        const A  = H.o({ A: 'Clustation' })[0] || H.i({ A: 'Clustation' })
        const wT = A.o({ w: 'Thangs', thangs: 'identities' })[0] || A.i({ w: 'Thangs', thangs: 'identities' })
        wT.c.up = A
        // put, not add: re-adopting the same pasted key is a refresh, not a duplicate.
        await (H as any).thang_put(wT, prepub, stored)
        ;(H as any).Clustation_concrete(A, prepub, stored)
        // pasting a real key is the OTHER way to answer a pending ?I= arrest (Clustation_ensure_identity) —
        //  lift it here too, not just from Clustation_generate_for_pending.
        const top = ((H as any).top_House?.() ?? H) as House
        if ((top.c as any).identity_pending) { delete (top.c as any).identity_pending; delete (top.c as any).identity_pending_why }
        console.log(`🪪 Identity adopted ${prepub}`)
        return true
    },

    // Clustation_clear — deactivate the active %Identity (the IdHatch "Clear").  Leaves the persisted
    //  Thang in place (a switch-away, not a delete) — re-selectable by ?I=<prepub> or re-adopt.
    Clustation_clear(this: House, H?: House): void {
        H = (H ?? this) as House
        const top = (H.top_House?.() ?? H) as House
        const A = (top.o({ A: 'Clustation' }) as TheC[])[0]
        if (A) for (const id of A.o({ Identity: 1 }) as TheC[]) delete id.sc.active
        delete (top.c as any).active_identity
    },

    // Clustation_active_identity — the ACTIVE %Identity's signing key {pub, key}, or undefined.
    //  Read by Lies_cluster_idento. Prefers the stamped ref; falls back to the %Identity,active
    //   flag so a re-mixed method (HMR) still resolves.
    Clustation_active_identity(this: House, H?: House): { pub: string; key: string } | undefined {
        H = (H ?? this) as House
        const top = (H.top_House?.() ?? H) as House
        let ident = (top.c as any)?.active_identity as TheC | undefined
        if (!ident) {
            const A = (top.o({ A: 'Clustation' }) as TheC[])[0]
            ident = A && (A.o({ Identity: 1 }) as TheC[]).find(i => i.sc.active)
        }
        const keys = ident ? crew_keys(ident) : null
        return keys ? { pub: keys.pub, key: keys.key } : undefined
    },

    // Clustation_self — the active %Identity's PUBLIC face {prepub, nick}, or undefined.  prepub =
    //  our to:<pub> routing address (= %Peering name), the only thing the advertise frame carries (no
    //   secret); nick is the cosmetic handle (derived, never routed on).  Read off the same active
    //    %Identity as the signing key, so what we advertise is exactly who we sign as.
    Clustation_self(this: House, H?: House): { prepub: string; nick: string } | undefined {
        H = (H ?? this) as House
        const top = (H.top_House?.() ?? H) as House
        let ident = (top.c as any)?.active_identity as TheC | undefined
        if (!ident) {
            const A = (top.o({ A: 'Clustation' }) as TheC[])[0]
            ident = A && (A.o({ Identity: 1 }) as TheC[]).find(i => i.sc.active)
        }
        const prepub = ident?.sc.prepub as string | undefined
        return prepub ? { prepub, nick: (ident!.sc.nick as string) || cluster_name(prepub) } : undefined
    },

    // Clustation_roster — the identities THIS machine holds, for the Invite panel's SEE + SWITCH.
    //  Every stored identity Thang, deduped to one row per prepub (a rename stores the SAME identity
    //   under both its prepub tag AND its role tag, so the same key appears twice — collapse them,
    //    preferring the row that carries a friendly).  PUBLIC bits only — never the secret key.  The
    //     active one is flagged so the panel can mark "you are here".  Read-only: a switch is a
    //      ?I=<prepub> boot (a fresh fork is ?I=new), not a mutation here.
    Clustation_roster(this: House, H?: House): Array<{ prepub: string; nick: string; friendly?: string; born?: string; active: boolean }> {
        H = (H ?? this) as House
        const top = (H.top_House?.() ?? H) as House
        const A = (top.o({ A: 'Clustation' }) as TheC[])[0]
        if (!A) return []
        const active = (top.c as any)?.active_identity?.sc?.prepub
            ?? (A.o({ Identity: 1 }) as TheC[]).find(i => i.sc.active)?.sc?.prepub
        const wT = (A.o({ w: 'Thangs', thangs: 'identities' }) as TheC[])[0]
        const by = new Map<string, { prepub: string; nick: string; friendly?: string; born?: string; active: boolean }>()
        for (const t of (wT ? (wT.o({ thang: 1 }) as TheC[]) : [])) {
            const s = (t.sc as any)?.stashed
            if (!s?.prepub || !s?.pub) continue               // a real, keyed identity only
            const had = by.get(s.prepub)
            if (had && !(s.friendly && !had.friendly)) continue
            by.set(s.prepub, {
                prepub: s.prepub,
                nick: cluster_name(s.prepub),
                friendly: s.friendly,
                born: s.born ? new Date(s.born).toISOString().slice(0, 10) : undefined,
                active: s.prepub === active,
            })
        }
        return [...by.values()]
    },

    // Clustation_ensure_default — "this page always has an identity."  When a toplevel opts in
    //  (boot_qualand stamps H.c.id_role + assume_identity) and no ?I= was given and none is active yet,
    //   RESUME the identity stored under this page's ROLE (sound|word|runner|editor), or mint a fresh one
    //    and store it under that role.  So /BigSoundland is always the 'sound' identity and /BigWordland
    //     always 'word', each stable across reloads (persisted in the identities Thang keyed by ROLE — the
    //      key itself is a fresh random mint, the role is only the storage/display name, so nothing is
    //       derived from the role and it can't be impersonated).  A ?I= or a legacy adopt both WIN (they
    //        run first and leave an active identity); this only fills the gap of a bare page.  Retry-not-
    //         latch if the Thangs persistence ghost raced this boot tick.
    async Clustation_ensure_default(this: House, H?: House): Promise<boolean> {
        H = (H ?? this) as House
        const role = (H.c as any).id_role as string | undefined
        if (!role) return true                                           // page didn't opt in
        if ((H as any).Clustation_active_identity?.(H)) return true       // already have one — leave it
        if (typeof (H as any).thang_add !== 'function' || typeof (H as any).thang_peek !== 'function') return false
        const A  = H.o({ A: 'Clustation' })[0] || H.i({ A: 'Clustation' })
        const wT = A.o({ w: 'Thangs', thangs: 'identities' })[0] || A.i({ w: 'Thangs', thangs: 'identities' })
        wT.c.up = A
        let stored = await (H as any).thang_peek('identities', role) as { pub: string; key: string; prepub: string } | undefined
        if (!(stored?.pub && stored?.key)) {
            stored = await (H as any).Clustation_mint()
            await (H as any).thang_add(wT, role, stored)
        }
        ;(H as any).Clustation_concrete(A, role, stored!)
        // FILE IT UNDER ITS PREPUB TOO (2026-08-08, Identity_persist_todo §6.4). The role home above is
        //  the only one this path used to write, but Clustation_ensure_identity looks a ?I=<prepub> up
        //   by TAG and requires `peeked.prepub === param` — so a role-filed identity was invisible to
        //    its own prepub. It missed Dexie, fell to the disk seed, and therefore into gaps 1–3.
        //  This is not an edge case, which is why §6.4 was promoted: a real client never sets ?I= or ?B=
        //   (boot_qualand stamps book+role in code), so EVERY client is a role-filed identity and the
        //    role path IS the app. Writing both homes makes a ?I=<prepub> boot of a role identity a
        //     plain Dexie hit that never touches disk — §6.0's no-disk-read-on-a-healthy-boot satisfied
        //      harder, not relaxed. Same both-homes precedent as Clustation_friendly.
        //  Reusing Clustation_pin rather than a second thang_add: it is the same write, already proven
        //   at the door (the ?Iz→?I address-bar swap), and it is a thang_PUT — so this also back-fills
        //    the prepub home for role identities minted before tonight, on their next boot, instead of
        //     throwing on a duplicate the way add would. Non-fatal: a failed pin costs discoverability
        //      on the next boot, never this one's identity, so it must not gate the return.
        try { await (H as any).Clustation_pin?.(H) } catch (er) {
            console.warn(`🪪 pin of the ${role} identity failed — ?I=${stored!.prepub} will fall to the disk seed. ${String(er).slice(0, 90)}`)
        }
        console.log(`🪪 Identity ${role} ${cluster_name(stored!.prepub)} (${stored!.prepub}) — page default`)
        return true
    },

//#endregion

//#region keep-awake — the tab-liveness AC (both roles)
    // The whole "relay went quiet" failure class is a BACKGROUNDED tab the browser throttles/discards:
    //  its JS event loop slows to ~1/min, so the app-level ping/advertise stops getting DONE while the
    //   low-level ws ping/pong keeps ponging — the socket looks alive, the app is asleep (the half-open
    //    relay).  The cure is to flag the tab "playing media" (SoundSystem.keep_awake's silent gain-0
    //     osc), which Chrome exempts from BOTH throttle and discard.  This used to be runner-only, but the
    //      EDITOR is a background tab too whenever a human drives from the CLI — so it wants it just as much.
    //   The fragile link is the AC GRANT: keep_awake can only pin onto an already-resumed context, and a
    //    context only resumes inside a user gesture.  A booted runner nobody "taps to unmute" never gets
    //     one.  So we tumble the AC into being on ANY page interaction, and drop a self-clearing "keep
    //      awake" action on Mundo whose disappearance is the proof the AC landed.

    keep_awake_gat(this: House) {
        const top = this.top_House()
        let gat = (top.c as any).musu_gat
        if (!gat && typeof AudioContext !== 'undefined') { gat = new SoundSystem({}); (top.c as any).musu_gat = gat }
        return gat
    },

    // keep_awake_acquire — called from a user gesture (the Mundo button, or any-interaction tumble).
    //  Resume/create the AC (only possible inside a gesture), then pin the silent keep-awake source and
    //   nudge the runner re-advertise.  Safe to call cold (no-op until a gesture actually unlocks it).
    async keep_awake_acquire(this: House) {
        const H = this
        const gat = (H as any).keep_awake_gat()
        if (!gat) return
        try {
            if (!gat.AC) await gat.init()             // create + resume (needs the gesture we're inside)
            else if (!gat.AC_ready) await gat.AC_OK() // resume an existing suspended context
        } catch (e) { console.warn('keep_awake acquire failed', e) }
        if (gat.AC_ready) {
            gat.keep_awake()
            ;(H as any).Lies_ac_nudge?.()             // runner: re-advertise ac:1 THIS beat
            // We're in the gesture handler, OFF-tick — drop the Mundo button HERE and shoot a feebly_ponder
            //  at the top House so it vanishes at once, not on the next Auto tick (reactivity_docs: a tree
            //   change served outside a think needs a wake to flush the render; .c edits never move vers).
            if (H.c.keep_awake_shown) {
                await H.oai_enroll(H, { watched: 'actions' }).rm({ action: 1, role: 'keep_awake' })
                H.c.keep_awake_shown = false
            }
            ;(H as any).feebly_ponder?.()
        }
    },

    // keep_awake_tick — run every Auto tick (all roles).  Installs the any-interaction unlock once, keeps
    //  the silent source pinned once the AC is live, and toggles the Mundo "keep awake" button so its
    //   presence == "AC not yet acquired" and its disappearance == "tab is now kept awake".
    async keep_awake_tick(this: House, w: TheC) {
        const H = this
        const gat = (H as any).keep_awake_gat()

        // any-interaction unlock: a click/key/touch ANYWHERE tumbles the AC into being, so a runner nobody
        //  explicitly "taps to unmute" still warms.  Installed once per tab; self-removes once acquired.
        if (!H.c.ac_hooked && typeof window !== 'undefined' && window.addEventListener) {
            H.c.ac_hooked = true
            const EVTS = ['pointerdown', 'keydown', 'touchstart']
            const tumble = async () => {
                await (H as any).keep_awake_acquire()
                if ((H as any).keep_awake_gat()?.AC_ready)
                    for (const ev of EVTS) window.removeEventListener(ev, tumble)
            }
            for (const ev of EVTS) window.addEventListener(ev, tumble, { passive: true })
        }

        const wa = H.oai_enroll(H, { watched: 'actions' })
        if (gat?.AC_ready) {
            gat.keep_awake()                          // idempotent — re-attaches if an HMR/close tore it down
            if (H.c.keep_awake_shown) { await wa.rm({ action: 1, role: 'keep_awake' }); H.c.keep_awake_shown = false }
        } else if (!H.c.keep_awake_shown) {
            wa.oai({ action: 1, role: 'keep_awake' }, {
                label: 'keep awake', icon: '☕', cls: 'start',
                fn: () => (H as any).keep_awake_acquire(),
            })
            H.c.keep_awake_shown = true
        }
    },
//#endregion

//#region w:Auto
    async Auto(A: TheC, w: TheC, e?: TheC) {
        const H = this as House

        // Auto resolves the boot to a PAGE — the one case it runs as.  A booted ROLE (?B runner
        //  or ?E editor) is the `run` page: it boots the single Book it was given (H.c.book), with
        //   NO Library — neither the editor (editing a Waft) nor the runner (running one Book) has
        //    anything to browse or persist.  Only the plain app (no boot_role) is the `library`
        //     page: the disk-backed book browser below.  The Library is just a region lit by its
        //      page, the same way the Creduler region is lit by the runner role.
        //  A Ground page with no booted role (?G=Pile) is neither: its Ground's Mains are the page (auto_ground).
        const page = H.c.boot_role ? 'run' : H.c.ground ? 'ground' : 'library'

        // ── shared setup (both pages) ─────────────────────────────────────────
        if (!w.c.Auto_setup) {
            w.c.Auto_setup = true
            w.c.ave = H.oai_enroll(H, { watched: 'ave' })
            const wa = H.oai_enroll(H, { watched: 'actions' })
            // 'Id' hatch — a browser tab can't read the node-side .env.cluster-<role> files, so its
            //  cluster signing key lives on the top House's Dexie .stashed. This action toggles the IdHatch overlay where
            //   you set an identity (?I= mints one, or paste a role file to import), run "Set up cluster
            //    trust", or copy your public identity.
            wa.oai({ action: 1, role: 'identity' }, {
                label: 'Id', icon: '🪪',
                // hoist|drop the cluster-identity hatch as a Lens:Panel,of_Funkcion:IdHatch (the
                //  dock renders IdHatch's comp_Panel); altitude:88 floats it over everything.
                fn: () => { (H as any).Lies_lens_toggle?.('Panel', 'IdHatch', { altitude: 88 }) },
            })
        }

        // ?B= runner: stand up the Creduler — an outside-Story Lies on the top House.  It lives
        //  here (ambient) rather than inside the no_ambient Story Run it drives, so its channel
        //   and %req:run_intent pump on normal ticks (and Ghost_version_checkin's feebly_ponder
        //    actually fires).  The test's own inner Lies then sees count>1 and goes bare
        //     (Lies_role), leaving this one the sole runner.  Editor (?E=) needs none — its single
        //      inside-Story Lies is the editor.  One per instance.
        // `daemon` is a runner in EVERY respect but one: it is not the editor's runner (2026-08-08,
        //  Daemon_todo §4a, the owner's ruling that the relay's editor|runner restriction "should fall,
        //   dispatching only runners").  boot_role='runner' used to buy two unrelated things at once —
        //    `creduler:1`, which is what actually RUNS Books, and `runner:1`, which is what makes
        //     Lies_role answer 'runner' and therefore what stands the editor↔runner control channel at
        //      /relay?addr=runner.  An always-up box wants the first and must not have the second:
        //       `bind()` is additive and `deliverLocal` fans out to the whole set, so a second claimant
        //        of `runner` silently receives every frame meant for a human's tab (and sends run_phase
        //         back — the phantom run in someone else's cluster view, §4/§8.3).
        //  So a daemon boots the same Lies, minus the role claim.  It is still reachable — its %Peering
        //   under w:Swarm is named its own prepub and Socket_real dials THAT (Swarm_station_up stands it
        //    before dialling, deliberately) — which is the address invites are answered on anyway.
        //  Being LISTED on the relay under a `daemon` role is a separate, later thing (the owner's
        //   "maybe one day"); relay.ts now binds any sane role name for it, but nothing claims one yet.
        const runnerish = H.c.boot_role === 'runner' || H.c.boot_role === 'daemon'
        if (runnerish && !H.c.creduler_up) {
            H.c.creduler_up = true
            // humdinger:1 rides the snap when this runner is an end-user Big*land room (boot_qualand set
            //  H.c.humdinger for role sound) — Lies%humdinger, legible: it uses the full Lies stack but
            //   stays invisible to the editor's grid (no advertise/going-cold/ping-`from`; see Lies_humdinger).
            // THE RUNNER SEAT IS THE EDITOR'S DISPATCH TARGET — a HUMDINGER music page must not claim it
            //  (Ferry_todo §6-G, owner 2026-08-30 live: incognito's console drowning in "pier editor holds
            //   2050 unemits" — every Big*land tab was binding /relay?addr=runner on the SHARED relay, so a
            //    person's music page drank the editor's whole dispatch flood; the daemon precedent above is
            //     exactly this cure: creduler WITHOUT the role claim).  An explicit ?B= is someone deliberately
            //      driving a Book from their tab (the Butler's own machine_tab predicate) — they keep the seat.
            H.i({ A: 'Lies' }).i({ w: 'Lies', ...(H.c.boot_role === 'runner' && (!H.c.humdinger || boot_param('B')) ? { runner: 1 } : {}), creduler: 1, ...(H.c.humdinger ? { humdinger: 1 } : {}) })
            // Raise the Creduler gate NOW — before the just-created Lies has had a tick to
            //  run Creduler_ensure.  Auto may tick ahead of the new Lies (it's not in this
            //   pass's attend list), and the first-boot story-start below would otherwise
            //    stand up the no_ambient Story Run the same beat, grab the clock, and the
            //     Lies would never tick to load the spine → Story with no Run_A_<Book>.
            H.oai({ Creduler_pending: 1 })
            console.log('🧪 Creduler up — runner Lies outside Story')
        }

        // ── w:Supervisor — THE WATCHER, standing on Mundo beside the Creduler Lies ────────────────
        //   Deliberately HERE and not in the Run House: the failure a supervisor most needs to
        //    report is the one that kills the House it lives in.  auto_teardown_story (below) drops
        //     H:Story and leaves Mundo standing, so a supervisor inside the run could never say
        //      "the run died" — it would die with it.  Standing it beside the Creduler also means a
        //       DAEMON (no Book, no glass) gets one, which is the point of the registration slope:
        //        Supervisor never reaches for anything, so it works wherever it is stood.
        //   Guarded on the method, not on a flag: Supervisor_up is a ghost method, so it does not
        //    exist until the Creduler has loaded the spine (several beats after boot).  Auto ticks
        //     until it does, and Supervisor_up is idempotent, so the world simply appears the first
        //      tick the ghost is live and nothing has to sequence it.
        if ((H as any).Supervisor_up) (H as any).Supervisor_up(H)
        //   …AND THEN READ IT (2026-08-10).  Standing the world was only half the job: until this line,
        //    the roster was read from ONE place in the repo — a Sounditron beat — so every watch and
        //     dial froze the moment the resident Book finished, and a tab spent its whole life showing
        //      the boot's last answer.  Found with `runner_ask supervisor`; the tell was a probe edit
        //       that could not take effect on a live tab because nothing was re-reading.
        //    Here for the same reason Supervisor_up is here: this is the tick that survives the run.
        //     Self-throttled to 1s inside Supervisor_tick, so Auto's cadence is not the contract.
        if ((H as any).Supervisor_tick) (H as any).Supervisor_tick(H)

        // ── audio keep-awake (both roles) ─────────────────────────────────────
        //   Keep the tab flagged "playing media" so the browser spares it the background throttle/discard
        //    that wedges the relay (the "went quiet" failure class).  Was runner-only; the editor is a
        //     background tab too when a human drives from the CLI, so it runs for every page now.  Manages
        //      the any-interaction AC unlock + the self-clearing Mundo "keep awake" button.  (§keep-awake)
        await (H as any).keep_awake_tick(w)

        // WHO this page is (?I= ensure / arrest / legacy adopt / role default / mirror) — identity_settle, below.  On a Ground page
        //  (?G=) it is A:Identity's own think (AtheoryNexus_todo §0.0 E slice 2) and Auto waits for its %Who; elsewhere Auto runs it.
        if (H.c.ground) {
            const iw = H.oai({ A: 'Identity' }).oai({ w: 'Identity' })
            if (!iw.o({ Who: 1 }).length) return w.i({ see: '⏳ waiting for A:Identity to say who' })
        }
        else if (await H.identity_settle() === 'arrested') return

        // ?G=<Ground> — read the Ground's toc, say the page as %Page on Mundo, stand its Main (AtheoryNexus_todo §0.0 E).  Never
        //  holds the rest of this think: a run's storyFinished must still land while the toc is on its way.
        if (H.c.ground && !w.c.ground_done) H.auto_ground(w)


        // ── Library page region (book browser + disk-backed Library) ──────────
        //   Wholly skipped on the `run` page (any ?B/?E boot): a runner runs the one Book it was
        //    booted with, an editor edits a Waft — neither browses or persists a Library.
        let Li: TheC | undefined
        if (page === 'library') {
            // register the LibraryRun UI once (Otro mounts it off watched:UIs)
            if (!w.c.Lib_ui) {
                w.c.Lib_ui = true
                const uis = H.oai_enroll(H, { watched: 'UIs' })
                uis.oai({ UI: 'Library' }, { component: LibraryRun })
            }

            // ── load Library from disk once ───────────────────────────────────
            if (!w.c.Li_loaded) {
                const rw  = w.oai({ rw_queue: 1 })   // off-pump queue: serial %req items, owner-driven
                const req = await rw.oai({ req: 'lib_read', rw_name: H.get_Library_path(), rw_op: 'read' })
                if (!H.i_elvis_req(w, 'Wormhole', 'rw_op', { req }))
                    return w.i({ see: '⏳ Library...' })

                const reply = req.sc.reply
                // Storage not ready (no share open, or the cloud nav still seeding): the
                //  worker replies {error} rather than content.  That is NOT a decode
                //   failure — drop the finished req so a fresh read re-issues next think,
                //    and wait.  Without this the empty content fell through to decode and
                //     fatal'd as 'empty snap' every tick until a backend appeared.
                if (reply?.error) {
                    rw.drop(req)
                    return w.i({ see: '⏳ Library (waiting for storage)…' })
                }

                // AUTHORITATIVE ABSENCE — a not_found must be re-confirmed before it seeds
                //  DEFAULT_BOOKS over a real Library.  A transient not_found (storage not warm,
                //   a proxy racing a dir-expand) is byte-identical to a genuinely-absent file, and
                //    autovivify→auto_save_library would then overwrite the durable Library with the
                //     defaults.  So the FIRST not_found drops the req and re-asks once; only a SECOND
                //      consecutive not_found is trusted (mirrors the toc's notfound_once and the
                //       shared read contract in LiesStore_land_good — Robustness_plan Organ 3).  A
                //        present-but-empty file (content:'' , not not_found) is a CONFIRMED read and
                //         still seeds defaults — the disk really has an empty Library.
                if (reply?.not_found && !w.c.Li_notfound_once) {
                    w.c.Li_notfound_once = true
                    rw.drop(req)
                    return w.i({ see: '📭 Library not found — confirming…' })
                }

                // not_found (confirmed), or present-but-empty, both mean "no library yet" → defaults.
                const empty = !(reply?.content ?? '').trim()
                const { C: Li_new, errors } =
                    (reply?.not_found || empty)
                        ? {C: this.autovivify_Library(),errors:[]}
                    : H.decode_wh_lines(reply.content)

                if (errors.length || !Li_new) {
                    console.error('Library decode errors (fatal):', errors)
                    // Surface mung errors as children of a placeholder Li so
                    // LibraryRun can show them.
                    const err_Li = _C({ Library: 1 })
                    for (const msg of errors) err_Li.i({ mung_error: 1, msg })
                    w.i(err_Li)
                    w.c.ave.i(err_Li)
                    return w.i({ see: '⛔ Library errors — see UI' })
                }

                // Seed defaults if the file existed but was empty.
                if (!Li_new.o({ Book: 1 }).length) {
                    for (const name of DEFAULT_BOOKS)
                        // Bare mint: no `active:false` (enLine THROWS on a false sc value), and no
                        //  null ok_pct/last_run_ms — a null is neither number nor string, so
                        //   encode_stringies bails to the JSON-blob fallback for the WHOLE line.
                        //    Every reader tests `!= null`, so absent reads the same as null.
                        Li_new.i({ Book: name })
                    const first = Li_new.o({ Book: 1 })[0] as TheC | undefined
                    if (first) first.sc.active = 1
                }

                // Place Li into w and into ave for reactivity.
                w.i(Li_new)
                w.c.ave.i(Li_new)

                // Now that setup is complete, watch for subsequent mutations.
                H.watch_c(Li_new, async () => {
                    w.c.ave?.bump_version()
                    H.auto_save_library(w, Li_new)
                })

                w.c.Li_loaded = true
            }

            // ── get Li every tick ─────────────────────────────────────────────
            Li = w.o({ Library: 1 })[0] as TheC | undefined
            if (!Li) return w.i({ see: '⏳ Library...' })
        }

        // EVERY STORY STARTS IN A DESK where the tab can stand one (owner 2026-11-28: "no Story.svelte left after this") — a tab
        //  holding A:Runner takes the Book as a Desk job (LiesFunk Lies_desk_book).  old: the retiring page H:Story, asked for by
        //   --old-story (resetStory,old_story) and taken by a tab with no Runner to give the job to.
        const picks_a_book = (bname: string, old = false) => {
            if (Li) H.auto_spool_book_sample(Li)   // one %sample for the run being replaced (library only)
            const deskable = !old && !!H.o({ A: 'Runner' })[0] && typeof (H as any).Runner_job === 'function' && typeof (H as any).Lies_desk_book === 'function'
            if (deskable) void (H as any).Lies_desk_book(bname)
            else H.auto_reset_story(bname)
            w.c.ave?.roai({ activeBook: 1 }, { Book: bname })
        }

        // ── activateBook elvis ── library-only: toggles %active on a Library Book, so it
        //   genuinely needs Li.  Arrives from LibraryRun clicks. ──
        if (Li) {
            for (const ev of this.o_elvis(w, 'activateBook')) {
                const bname = ev.sc.Book as string
                if (!bname) continue
                for (const b of Li.o({ Book: 1 }) as TheC[]) {
                    if (b.sc.Book === bname) { b.sc.active = 1}
                    else { delete b.sc.active }
                }
                Li.bump_version()
                picks_a_book(bname)
            }
        }
        // ── resetStory elvis ── NOT library-gated: the Story_reset button (Story.svelte)
        //   fires it on a ?B= runner, which has no Library.  bname comes off the event (the
        //    button passes it); falls back to the active Library Book (library page) or the
        //     booted Book (H.c.book) when the event carries none. ──
        for (const ev of this.o_elvis(w, 'resetStory')) {
            const bname = (ev.sc.Book as string)
                ?? (Li ? (Li.o({ Book: 1, active: 1 }) as TheC[])[0]?.sc.Book : undefined)
                ?? (H.c.book as string | undefined)
            H.diag(`resetStory elvis received bname=${bname}`)
            if (bname) picks_a_book(bname, !!ev.sc.old_story)
        }
        // ── quitStory elvis ── a clean hang-up (Lies_engage_release): tear the Story world down to
        //   H:Mundo and stay IDLE — no rebuild (unlike resetStory).  The runner keeps its
        //    representation (identity, favourite_client, engagement lease on Mundo.c); only the run dies.
        for (const ev of this.o_elvis(w, 'quitStory')) { void ev; H.auto_teardown_story() }

        const active = Li ? (Li.o({ Book: 1 }) as TheC[]).find(b => b.sc.active) : undefined
        // ── storyFinished elvis ───────────────────────────────────────────────
        for (const ev of this.o_elvis(w, 'storyFinished')) {
            const bname = ev.sc.Book ?? active?.sc.Book ?? (H.c.book as string) ?? "Blank"
            const mode  = ev.sc.mode
            console.log(`📚 storyFinished: ${bname} [${mode}]`)
            w.i({storyFinished:1,Book:bname,mode})
            if (Li) H.auto_sync_story_stats(Li)   // book stats are library-only
            if (H.c.boot_role === 'runner' || H.c.boot_role === 'daemon') {
                H.Cred_spool(w, bname, mode as string)   // spool the Creduler soul
                // …and report the real verdict back to the editor over the channel, for the dock
                //  the last rungo fired on (the runner's Creduler Lies holds awaiting_verdict).
                //  A DAEMON SPOOLS BUT NEVER REPORTS (2026-08-08, §4a): nobody dispatched this Book,
                //   so there is no dock awaiting a verdict, and a Book the daemon ran for its own
                //    reasons must not surface in a human's editor as a run they did not start — that
                //     is half of §4's observed "phantom run in someone else's cluster view".  It has
                //      no channel to send on either, so this would be a no-op at best and a lie at worst.
                if (H.c.boot_role === 'runner') {
                    const liesW = H.o({ A: 'Lies' })[0]?.o({ w: 'Lies' })[0] as TheC | undefined
                    if (liesW) H.Lies_runner_verdict(liesW, bname)
                }
            }
            // < future: auto-advance to next book in Library order
        }

        // ── start Story (first boot only) ─────────────────────────────────────
        //   ?B/?E=<Book> (boot_param, stamped on H.c.book by Otro) is the book to boot; the
        //    library page falls back to its active book.  A boot_book absent from the Library
        //     still boots — picks_a_book → auto_reset_story stands up H:Story and Story_subHouse
        //      resolves its Run_A_<Book>.
        //   HOLD while the Creduler loads the spine (a runner with %Creduler_pending up): don't
        //    create w:Story into a half-loaded House; the Creduler wakes Auto (H.main) the moment
        //     every ghost reads live.  Editor / plain app never stamp pending, so they start at once.
        if (!w.c.story_started && H.oa({ Creduler_pending: 1 })) {
            w.i({ see: '⏳ Creduler loading spine…' })
        } else if (!w.c.story_started) {
            const start = (H.c.book as string) || (active?.sc.Book as string | undefined)
            if (start) {
                w.c.story_started = true
                if (Li) {   // mark it active in the Library so the browser agrees
                    for (const b of Li.o({ Book: 1 }) as TheC[]) {
                        if (b.sc.Book === start) b.sc.active = 1
                        else delete b.sc.active
                    }
                    Li.bump_version()
                }
                picks_a_book(start)
            }
        }

        if (Li) {
            H.auto_sync_story_stats(Li)
            w.i({ see: `📚 ${(Li.o({ Book: 1 }) as TheC[]).length} books` })
        } else {
            w.i({ see: `▶ runner — ${(H.c.book as string) ?? '?'}` })
        }
    },

//#region the Ground a page stands on

    // identity_settle — WHO this page is, settled once per think: 'arrested' while a named ?I= can't be resumed (IdHatch is up),
    //  else 'ready'.  Lifted whole out of Auto's think (AtheoryNexus_todo §0.0 E slice 2), so a Ground page runs it as A:Identity.
    async identity_settle(): Promise<'ready' | 'arrested'> {
        const H = this as House
        // ?I=<tag> cluster identity — stand up the Clustation Identity layer on the top House: the
        //  switchable, persisted %Identity (→ %Peering = our pub address) the relay `hello` signs
        //   with. ?I=new mints fresh, ?I=<tag> resumes. Absent ⇒ the legacy .stashed/.env key path,
        //    so this is inert until a peer is booted with ?I=. Editor or runner — anyone who
        //     declares an Id. Awaited: the mint|peek is async, but settles before the channel needs
        //      the key (Lies_channel_up's hello reads Lies_cluster_idento live each open).
        if (boot_param('I') && !H.c.identity_up) {
            // Latch only on success — ensure reports false if the Thangs helpers aren't mounted yet,
            //  so a boot tick that raced the ghost mount retries next pass instead of latching empty.
            if (await (H as any).Clustation_ensure_identity(H)) H.c.identity_up = true
        }
        // ARREST (2026-08-04): a named ?I=<tag> this browser can't resume leaves the top House flagged
        //  identity_pending (Clustation_ensure_identity, above). Nothing past this point runs — no
        //   Creduler-driven Story, no Library page — until a human resolves it via the IdHatch the miss
        //    already popped (paste the real key, or Generate a new identity). Re-checked every tick, so
        //     resolving it (either path clears identity_pending) resumes normal boot on the very next
        //      pass — no reload needed. Lies_channel_up carries the matching gate so the wire itself
        //       stays silent too (no hello signs with a wrong/missing key).
        if (((H as any).top_House?.() ?? H).c.identity_pending) return 'arrested'

        // Legacy migration (Robustness_plan Organ 4, the 9→2 collapse): a peer holding only a bare
        //  .stashed.cluster_idento (the pre-%Identity home — a 🪪-hatch paste that skipped adopt, or an
        //   older session) has a signing key Clustation_self can't see.  Lies_self derives its address from
        //    Lies_cluster_idento so ROUTING is already correct, but the roster / IdHatch / registry only
        //     surface first-class %Identity objects — so adopt the stashed key into one, ONCE, so an
        //      un-migrated editor/runner stops looking identity-less.  Skip when a ?I= identity is already
        //       active (it wins); retry next pass if Thangs persistence isn't mounted yet (don't latch empty).
        if (!boot_param('I') && !H.c.identity_adopted) {
            const legacy = ((H.top_House?.() as House | undefined)?.stashed as any)?.cluster_idento
            if (legacy?.pub && legacy?.key && !(H as any).Clustation_active_identity?.(H)) {
                if (await (H as any).Clustation_adopt(legacy, H)) H.c.identity_adopted = true
            } else H.c.identity_adopted = true   // nothing to adopt (or a ?I= is active) — don't re-scan
        }

        // "This page always has an identity" — a boot_qualand toplevel (H.c.assume_identity) with no ?I=
        //  and nothing adopted above resumes|mints its ROLE identity (H.c.id_role).  ?I= and the legacy
        //   adopt both win (they leave an active identity, which Clustation_ensure_default then skips);
        //    this only fills a bare page's gap.  Latch on success only (retry if Thangs raced the tick).
        if ((H.c as any).assume_identity && !boot_param('I') && !H.c.identity_default) {
            if (await (H as any).Clustation_ensure_default(H)) H.c.identity_default = true
        }

        // Mirror the account to .jamsend (Identity_persist_todo §6.1, "gap 1" — the write side that
        //  nothing in the app ever called, which is why the read side kept arresting beside an account
        //   dir that was never created).  HERE, after every identity path above has had its say, so we
        //    mirror whoever actually ended up active — ?I=, legacy adopt or role default alike — and
        //     after the identity_pending gate, so an ARRESTED boot never writes.  Self-throttling on a
        //      version bump and self-guarding on the nav, so calling it every tick is the intended use:
        //       it is a no-op until something about the account actually changes.  Not awaited for
        //        correctness by anything below; a failed mirror costs durability, never this boot.
        await (H as any).Clustation_mirror_account?.(H)
        return 'ready'
    },

    // Identity — A:Identity/w:Identity on a Ground page's Mundo: settles who the page is and says it as one row, %Who:<prepub>
    //  (or %Who:nobody — a page with no ?I= and no legacy key still boots, as it always has), or %Arrested while the IdHatch
    //   waits on a human.  Auto holds the rest of its think until %Who stands.
    async Identity(A: TheC, w: TheC) {
        const H = this as House
        const s = await H.identity_settle()
        if (s === 'arrested') {
            if (!w.o({ Arrested: 1 }).length) w.i({ Arrested: 1 })
            return
        }
        for (const a of w.o({ Arrested: 1 }) as TheC[]) w.drop(a)
        const who = String((H as any).Clustation_self?.(H)?.prepub || 'nobody')
        const row = w.o({ Who: 1 })[0] as TheC | undefined
        if (row?.sc.Who !== who) {
            if (row) w.drop(row)
            w.i({ Who: who })
            H.main()
        }
    },

    // auto_ground — a /Desk?G=<Ground> page (AtheoryNexus_todo §0.0 E): the URL booted its role as the Ground's name lowercased (Otro);
    //  here, once the wormhole answers, its hand-kept toc is read and learned (ground.ts — the bake stays the bootstrap for Core), the
    //   page is said as ONE row on Mundo — %Page,G,role,I with a %Main per Main: — and each Main A is stood, Core first (Ground.g holds
    //    the Mains' code).  A toc whose Role: disagrees with the booted role is said, not obeyed: the role can't change after boot.
    //  Called each Auto think until done; each pass does one step and returns.
    auto_ground(w: TheC) {
        const H = this as House
        const G = String(H.c.ground)
        if (!w.c.ground_read) {
            // THE GROUND COMES WITH THE CODE (2026-11-17): every wormhole/Ground/**/toc.snap is bundled into ground.ts (~15KB, an eager
            //  glob vite watches), so it is here synchronously and always matches the code this page runs.  There used to be a storage
            //   read first, with a 3s timeout falling back to this copy — but a page's storage can be a GitHub mirror a push behind the
            //    code (b8bc stood on the pushed Radio toc, no Spine:Jamsend, under the split Swarm.go), and every Ground ships anyway.
            const content = ground_toc_shipped(G)
            if (!(content ?? '').trim()) {
                w.c.ground_done = true
                console.warn(`⛔ ?G=${G}: no Ground ships as wormhole/Ground/${G}/toc.snap — the page stands on nothing`)
                return
            }
            const { C, errors } = H.decode_wh_lines(content)
            const top = C?.sc.Ground === G ? C : undefined   // the toc's root line IS %Ground:<G>
            if (errors.length || !top) {
                w.c.ground_done = true
                console.warn(`⛔ ?G=${G}: its toc won't read as %Ground:${G}`, errors)
                return
            }
            ground_learn(G, ground_from_toc(top))
            w.c.ground_read = true
            const role = ground_role(G)
            const page = H.oai({ Page: 1 })
            page.sc.G = G
            page.sc.role = role
            const I = boot_param('I')
            if (I) page.sc.I = I
            for (const m of top.o({ Main: 1 }) as TheC[]) page.oai({ Main: String(m.sc.Main) })
            // a player boots the runner machine (Otro: humdinger, no seat) — the role it boots as, not the role it is
            if (role !== 'hacker' && (role === 'player' ? 'runner' : role) !== H.c.boot_role) console.warn(`⚠ Ground/${G} says Role:${role} but the tab booted as ${H.c.boot_role ?? 'nothing'} — a role can't change after boot`)
            console.log(`⛰ page stands on Ground/${G} as ${role}`)
            // the Creduler holds until it can read this Ground's Spine (LiesLies Creduler_ghosts) — wake it now it can
            const lies_w = H.o({ A: 'Lies' })[0]?.o({ w: 'Lies' })[0] as TheC | undefined
            if (lies_w) H.i_elvisto(lies_w, 'think')
        }
        // the Mains' code: Core's (Ground.g holds Runner), and the Ground's own Load: files (Ground/Pile's Pile.g holds Pile).  Stood
        //  once the include door is up and the spine has loaded; a file already loaded (by the spine) is left alone
        if (typeof (H as any).Lies_ghost_include !== 'function' || H.oa({ Creduler_pending: 1 })) return
        if (!w.c.ground_loaded) {
            if (w.c.ground_core_asked) return
            w.c.ground_core_asked = true
            const lone = (ground_read(G)?.load ?? []).filter(p => p.endsWith('.g'))
            void ground_include(H, ['Core', ...lone]).then(r => {
                if (r.unknown.length || r.failed.length) console.warn(`⛔ Ground/${G}: would not stand (${[...r.unknown, ...r.failed].join(' ')})`)
                w.c.ground_loaded = true
                H.main()
            })
            return
        }
        const page = H.o({ Page: 1 })[0] as TheC
        for (const m of page.o({ Main: 1 }) as TheC[]) {
            const name = String(m.sc.Main)
            H.oai({ A: name }).oai({ w: name })
        }
        w.c.ground_done = true
    },

//#region Library encode / decode

    auto_save_library(w: TheC, Li: TheC) {
        const H = this as House
        H.post_do(async () => {
            const { snap, errors } = await H.encode_wh_lines(Li)
            if (errors.length) {
                console.error('Library encode errors (save aborted):', errors)
                for (const msg of errors) {
                    if (!Li.o({ mung_error: 1, msg }).length) Li.i({ mung_error: 1, msg })
                }
                Li.bump_version()
                return
            }
 
            const rw  = w.oai({ rw_queue: 1 })   // off-pump queue: serial %req items, owner-driven
            const req = await rw.oai({ req: 1, rw_name: H.get_Library_path(), rw_op: 'write', rw_data: snap })
            H.i_elvis_req(w, 'Wormhole', 'rw_op', { req })
            console.log(`💾 Library saved (${(Li.o({ Book: 1 }) as TheC[]).length} books)`)
        }, { see: 'save_library' })
    },


//#region Story lifecycle

    auto_reset_story(bname: string) {
        const H = this as House
        console.log(`🔄 auto_reset_story → ${bname}`)
        H.diag(`auto_reset_story called bname=${bname}`)
        // signal Otro to re-open its restore window
        H.top_House().c.restore_window_until = Date.now() + 3000

        // stop + drop existing H:Story if present (shared with the quitStory hang-up path)
        H.auto_teardown_story()

        // create fresh Story house in a post_do so ghosts are available
        H.post_do(async () => {
            H.diag(`post_do(activate ${bname}) fired`)
            const S = H.subHouse('Story')
            // CLEARING A SNAPPED FLAG IS A DELETE, NEVER AN ASSIGNMENT OF undefined.  `subHouse` is
            //  get-or-create, so a re-activated H:Story really can carry a stale `Run` and clearing it
            //   is right — but `= undefined` CREATES the key holding undefined, and the encoder
            //    faithfully brands the line `{"undef":["Run"]}` (Text.svelte's objecties.undef).  That
            //     marker was riding in every snap of the top House, and CLAUDE.md is explicit that an
            //      `undef` in a snap is a MINT BUG rather than furniture.  Behaviour was never wrong
            //       (undefined is falsy, and `H.sc.Run` is only ever tested for truth — Lies.svelte's
            //        `!testrun` guards, LangHold's LE sentinel); the SNAP was lying about the shape.
            //  A snapped boolean rides as `1` or ABSENT.  `delete` is this file's own idiom four lines
            //   away (`delete old.sc.active`), so it is what the neighbours already do.
            delete S.sc.Run
            S.i({ A: 'Story' }).i({ w: 'Story', Book: bname })
            // A:Cyto/w:Cyto is no longer created eagerly — Story_plan stands it up on demand
            //  only when the Book opts in via Opt/useCyto, so a Book that doesn't want its own
            //   Cyto never creates the world nor pays for it ticking.
            S.i_elvisto(S, 'think')
            H.diag(`subHouse created + think posted for ${bname}`)
            console.log(`▶ Story subHouse created for ${bname}`)
        }, { see: `activate ${bname}` })
    },

    // auto_teardown_story — stop every drive and drop H:Story, leaving only H:Mundo.  Shared by
    //  auto_reset_story (which then rebuilds) and the quitStory elvis (a clean hang-up that stays
    //   idle).  No-op when no Story world is up.  The run is gone; Mundo's representation stays.
    auto_teardown_story() {
        const H = this as House
        const existing = H.o({ H: 'Story' })[0] as House | undefined
        if (!existing) return
        // Stop every drive before teardown.  run particles live under w under A
        //  (S.i({A}).i({w}).i({run})), so the walk must go through the actor level — iterating
        //   existing.o({w:1}) directly skips A: and trips the `throw "forgot A"`.
        for (const A of existing.o({ A: 1 }) as TheC[])
            for (const w2 of A.o({ w: 1 }) as TheC[])
                for (const run of w2.o({ run: 1 }) as TheC[]) run.c.driving = false
        existing.stop()
        H.drop(existing)
        // CULL THE SUPERVISOR'S CORPSES (the owner 2026-08-27: "each Book the runner does can leave
        //  state in the Supervisor").  The run's worlds just left the tree; every watch|dial a Book
        //   registered against them is now an orphan on Mundo.  Supervisor_alive stamps them 'unknown'
        //    per tick, but they accumulate one set per Book forever — so drop them HERE, at the one
        //     moment we know a run just died.  Soft: no Supervisor up (a plain tab mid-boot) ⇒ no-op.
        try { (H as any).Supervisor_cull_orphans?.(H) } catch (e) {}
    },

//#region Story stats sync

    auto_sync_story_stats(Li: TheC) {
        // Sync ok_pct, done, and last_run_ms from the live Story house
        //   into the matching %Book each Auto tick — cheap, no I/O.
        // For timing %sample spooling see auto_spool_book_sample,
        //   called from picks_a_book once per activation.
        const H     = this as House
        const story = H.o({ H: 'Story' })[0] as House | undefined
        if (!story) return

        const stA = story.o({ A: 'Story' })[0] as TheC | undefined
        const stW = stA?.o({ w: 'Story' })[0] as TheC | undefined
        if (!stW) return

        const book_name = stW.sc.Book as string | undefined
        if (!book_name) return

        const run   = stW.o({ run: 1 })[0] as TheC | undefined
        const thisC = stW.c.This as TheC | undefined
        if (!run || !thisC) return

        const all_steps = thisC.o({ Step: 1 }) as TheC[]
        const done      = all_steps.length
        if (!done) return

        const ok      = all_steps.filter(s => s.sc.ok).length
        const ok_pct  = Math.round((ok / done) * 100) / 100
        const last_run_ms = now_in_seconds_with_ms()

        const book = Li.o({ Book: book_name })[0] as TheC | undefined
        if (!book) return

        // ── ok_pct ───────────────────────────────────────────────────────────
        const pct_changed = book.sc.ok_pct !== ok_pct
        if (pct_changed) {
            book.sc.ok_pct = ok_pct
            book.sc.done   = done
            Li.bump_version()
        }
        book.sc.last_run_ms = last_run_ms
    },

//#region Creduler — the runner's soul (credibility of code over time)

    // The Creduler persists, runner-side, which GHOST VERSIONS ran and whether they passed —
    //  and it lives INSIDE the Story it's about, not in a placeholder directory.  Per finished
    //   Book it writes two navigable Wafts under that Book's own dir:
    //   • <Book>/Credulate/toc.snap   (HEAD)  — the Book's current inputs, one %GhostInclude per
    //                            ghost, + a %last_ok tagged to the exact version-set the last
    //                             passing run used.
    //   • <Book>/Credulation/toc.snap (trail) — the recent runs, each with its version-set,
    //                            whittled to 20 (the default whittled-list length: a log of the
    //                             many versions tried RECENTLY, not forever).
    // Spooled on every storyFinished (runner only).  The in-mem soul (Mundo.c.cred) stays plain
    //  JS and is partitioned per Book (cred.books[book]); the C tree is built only at persist
    //   time and encoded as Lines (the same toc.snap format every other Waft uses, via
    //    encode_wh_lines) — inspectable and decodable like any snap, editor-openable by path.
    // git-commit status is a dev-server seam (the browser can't run git): not recorded until
    //  that endpoint lands.

    // Cred_ghost_versions — the live version (baked-in source_dige) of every included ghost.
    //  Ghostmeta_<name>() is deposited (own-enumerable) on H per compiled dock, so Object.keys
    //   finds them; the name is the path with separators flattened (cf Lang_ghostmeta_name).
    Cred_ghost_versions(): { name: string, dige: string }[] {
        const H = this as any
        const out: { name: string, dige: string }[] = []
        for (const k of Object.keys(H)) {
            if (k.startsWith('Ghostmeta_') && typeof H[k] === 'function') {
                const dige = H[k]()
                if (dige) out.push({ name: k.slice('Ghostmeta_'.length), dige })
            }
        }
        return out
    },

    // Cred_book_code — the code a Book ran, in TheACode's terms (AtheoryNexus_todo §0.0 E slice 3): the Grounds of Story (every
    //  run's driver) and of the Book's own Stands:, closed, Core first — each digested exactly as Theory's TheA_code_stand digests
    //   A:Runner's and a Desk's rows (no enclosing A) — and the ghost names of the files under them.  A Ground with a layer not
    //    loaded has no dige.  Null where Theory isn't on the tab (a page off a Ground): the spool then records every ghost, as before.
    Cred_book_code(): { grounds: { name: string, dige?: string }[], files: Set<string> } | null {
        const H = this as any
        if (typeof H.TheA_digest !== 'function' || typeof H.TheA_loaded !== 'function') return null
        const stW = (H.Lies_runner_story_w?.() ?? (H.o({ H: 'Story' })[0] as House | undefined)?.o({ A: 'Story' })[0]?.o({ w: 'Story' })[0]) as TheC | undefined
        const stands = ((stW?.c.The as TheC | undefined)?.o({ Stands: 1 }) ?? []).map(s => String(s.sc.Stands))
        const grounds: { name: string, dige?: string }[] = []
        const files = new Set<string>()
        for (const step of ground_closure(['Story', ...stands]).order) {
            const paths = ground_loads(step.name)
            const diges = paths.map(p => H.TheA_loaded(p))
            for (const p of paths) files.add(String(H.TheA_meta(p)).replace(/^Ghostmeta_/, ''))
            grounds.push(diges.every(d => d) ? { name: step.name, dige: H.TheA_digest(diges.join(' ')) } : { name: step.name })
        }
        return { grounds, files }
    },

    // Cred_assertion_gaps — the contract-vs-evidence verdict (Seen_split rulings 2026-07-18):
    //  for each declared %Assertion, did a matching %sworn actually latch this run?
    //   CONTRACT: `The/step=N/%Assertion:slug,sentence:…` — a child of its toc step; the hosting
    //    step IS the by-when (no by_n field).  EVIDENCE: the ave/%Assertioning,Story:<book>
    //     shelf, where story_harvest_sworn moves every latched %sworn pre-encode.  Neither side
    //      goes through the dige comparison, so entropy_forgive can NEVER mask a vanished proof
    //       (the hole accept-drops-proof-in-entropy-zone left open).  Returns the MISSING
    //        assertions; a Book with no contract returns [] and is wholly unaffected.
    //  (The churn bridge — the flat The/Assertions bucket + legacy `seen:` snap-text evidence —
    //   was DELETED 2026-07-19 once the whole fleet converted and re-recorded.)
    Cred_assertion_gaps(stW: TheC | undefined): { slug: string, sentence: string, n: number }[] {
        const The      = stW?.c.The as TheC | undefined
        const contract: { slug: string, sentence: string, n: number }[] = []
        for (const st of (The?.o({ step: 1 }) ?? []) as TheC[])
            for (const a of st.o({ Assertion: 1 }) as TheC[])
                contract.push({ slug: String(a.sc.Assertion), sentence: String(a.sc.sentence ?? ''), n: Number(st.sc.step) || 0 })
        if (!contract.length) return []
        const book  = stW?.sc.Book as string
        const shelf = (stW?.c.ave as TheC | undefined)?.o({ Assertioning: 1, Story: book })[0] as TheC | undefined
        const gaps: { slug: string, sentence: string, n: number }[] = []
        for (const a of contract) {
            if (!a.sentence) continue
            if (shelf?.oa({ sworn: a.sentence })) continue
            gaps.push(a)
        }
        return gaps
    },

    // Cred_run_outcome — the real pass/fail of the just-finished Story: how many Steps stamped
    //  %ok out of the total (the same signal auto_sync_story_stats reads).  null if no run yet.
    //  caveat = the ok steps that passed only by EntropyArrest forgiveness (§10): they count
    //   green (their %ok is true) but ride back tagged so the editor can show "passed, N forgiven".
    //  gaps = contract %Assertions whose %sworn never latched — a run with any gap is
    //   RED even at 100% steps: a labeled proof went missing, and no entropy span can forgive that.
    //  A RECORDING RUN HAS NOTHING TO PASS (2026-08-13 — the owner reading a wild report: *"doesn't
    //   seem like a good description of state"*).  `Step%ok` is the FIXTURE axis: did this run's snap
    //    match the recorded one.  In `mode:'new'` there IS no recorded one — the run is laying the
    //     fixture down — so every step is !ok structurally, and the old line reported `ok_pct:0` on a
    //      tab where eleven claims had latched including "the music played".  A first boot on a fresh
    //       identity is exactly when someone reads these logs, and it described a working app as
    //        totally broken.  So carry `mode`, and in 'new' let the CLAIM axis (sworn vs gaps) be the
    //         verdict — it is the only axis that means anything on an unrecorded run.  ok_pct goes
    //          null rather than 0: absent is honest, zero is a measurement nobody took.
    Cred_run_outcome(): { ok: boolean, ok_pct: number | null, done: number, caveat: number, mode: string, gaps?: { slug: string, sentence: string, n: number }[] } | null {
        const H = this as House
        // the runner's run — the page's H:Story, or a Desk's inner Story (LiesFunk Lies_runner_story_w)
        const stW   = ((H as any).Lies_runner_story_w?.() ?? (H.o({ H: 'Story' })[0] as House | undefined)?.o({ A: 'Story' })[0]?.o({ w: 'Story' })[0]) as TheC | undefined
        const thisC = stW?.c.This as TheC | undefined
        if (!thisC) return null
        const steps = thisC.o({ Step: 1 }) as TheC[]
        const done  = steps.length
        if (!done) return null
        const ok     = steps.filter(s => s.sc.ok).length
        const caveat = steps.filter(s => s.sc.ok && s.sc.caveat).length
        const gaps   = (H as any).Cred_assertion_gaps(stW) as { slug: string, sentence: string, n: number }[]
        const mode   = String((stW?.o({ run: 1 })[0] as TheC | undefined)?.sc.mode ?? 'check')
        const fresh  = mode === 'new'
        return {
            ok: fresh ? !gaps.length : (ok === done && !gaps.length),
            ok_pct: fresh ? null : Math.round((ok / done) * 100) / 100,
            done, caveat, mode,
            gaps: gaps.length ? gaps : undefined,
        }
    },

    // Cred_report_wild — the reporting-test-probe leg (Sounditron; Tyranny's /log rails): a Book
    //  carrying The/Opt/report POSTs its outcome to /log?stream=Startup-<user8> in the batch
    //   format the perl logger expects (newline-joined JSON lines).  ALWAYS one outcome line —
    //    the census ("how many webrtc connections ever work") needs successes as its denominator
    //     — and on a red|gapped run the per-step bundle too (+%desc, +the latched %sworn set read
    //      off the Assertioning shelf, the same entropy-proof source Cred_assertion_gaps uses).
    //       Fire-and-forget; a dev server without /log just warns (Tyranny's dev posture).
    Cred_report_wild(book: string, outcome: { ok: boolean, ok_pct: number | null, done: number, caveat: number, mode?: string, gaps?: any[] } | null) {
        const H = this as House
        if (!outcome || typeof fetch !== 'function') return
        // localhost has no /log (it's leproxy's handle_path in front of the perl logger, prod
        //  only) — a dev tab would just 404-spam the console.  POST only off-localhost.
        const host = typeof location !== 'undefined' ? location.hostname : ''
        if (host === 'localhost' || host === '127.0.0.1' || host === '::1' || host === '[::1]') return
        const story = H.o({ H: 'Story' })[0] as House | undefined
        const stW   = story?.o({ A: 'Story' })[0]?.o({ w: 'Story' })[0] as TheC | undefined
        const The   = stW?.c.The as TheC | undefined
        if (!(The?.o({ Opt: 1 })[0]?.o({ report: 1 }) ?? []).length) return   // opt-in per Book
        const self8 = String((H as any).Clustation_self?.()?.prepub ?? 'anon').slice(0, 8)
        const steps = ((stW?.c.This as TheC | undefined)?.o({ Step: 1 }) ?? []) as TheC[]
        const shelf = (stW?.c.ave as TheC | undefined)?.o({ Assertioning: 1, Story: book })[0] as TheC | undefined
        const sworn = ((shelf?.o({ sworn: 1 }) ?? []) as TheC[]).map(s => String(s.sc.sworn))
        // `sworn_n` beside the gaps: a reader scanning a wall of these needs the SHAPE of the run in
        //  the first line — "9 held, 4 missing" is a state, "ok:false" is a mood.  The sentences
        //   themselves already travel; counting them costs nothing and stops the eye from having to.
        const fresh = outcome.mode === 'new'
        const lines: any[] = [{ kind: 'outcome', book, at: now_in_seconds_with_ms(), ok: outcome.ok, ok_pct: outcome.ok_pct, mode: outcome.mode, done: outcome.done, caveat: outcome.caveat, sworn_n: sworn.length, gaps_n: (outcome.gaps ?? []).length, gaps: outcome.gaps, sworn }]
        if (!outcome.ok) {
            const the_steps = (The?.o({ step: 1 }) ?? []) as TheC[]
            const desc_of = (n: number) => the_steps.find(s => s.sc.step === n)?.sc.desc
            // On a recording run `ok` is not a verdict — say `unrecorded` instead of stamping a
            //  false `ok:false` on eight steps that were never compared to anything.
            for (const s of steps) lines.push(fresh
                ? { kind: 'step', n: s.sc.Step, unrecorded: 1, untried: s.sc.untried ? 1 : undefined, error: s.sc.error, desc: desc_of(s.sc.Step as number) }
                : { kind: 'step', n: s.sc.Step, ok: !!s.sc.ok, caveat: s.sc.caveat ? 1 : undefined, untried: s.sc.untried ? 1 : undefined, error: s.sc.error, desc: desc_of(s.sc.Step as number) })
        }
        fetch(`/log?stream=Startup-${self8}`, { method: 'POST', body: lines.map(l => JSON.stringify(l)).join('\n') })
            .catch(er => console.warn('Cred_report_wild upload', er))
    },

    // Cred_spool — record this run into the soul (in-mem on Mundo.c.cred, off-snap, partitioned
    //  per Book) and persist that Book's HEAD + trail INTO the Book's own Story directory.
    Cred_spool(w: TheC, book: string, mode: string) {
        const H = this as House
        const outcome = (H as any).Cred_run_outcome() as { ok: boolean, ok_pct: number | null, done: number, caveat: number, mode?: string, gaps?: any[] } | null
        if (!outcome) return
        ;(H as any).Cred_report_wild(book, outcome)
        // a Book's inputs are its Grounds (Story's + its own Stands:) where Theory can say them; else every ghost on the tab
        const code = (H as any).Cred_book_code() as { grounds: { name: string, dige?: string }[], files: Set<string> } | null
        const every = (H as any).Cred_ghost_versions() as { name: string, dige: string }[]
        const versions = code ? every.filter(v => code.files.has(v.name)) : every
        const grounds = (code?.grounds ?? []).reduce((m: any, g) => (g.dige && (m[g.name] = g.dige), m), {})
        const at = now_in_seconds_with_ms()
        const hc = H.c as any
        if (!hc.cred?.books) hc.cred = { books: {} }   // (re)shape; tolerate a stale pre-per-Book soul across HMR
        const cred = hc.cred
        const bk   = (cred.books[book] ??= { runs: [], last_ok: null }) as any
        // trail: one run + the exact version-set it used (flattened)
        const uses = versions.reduce((m: any, v) => (m[v.name] = v.dige, m), {})
        bk.runs.push({ at, ok: outcome.ok, ok_pct: outcome.ok_pct, mode, uses, grounds })
        // whittle the trail to 20 (the default whittled-list length): keep only the RECENT tries
        if (bk.runs.length > 20) bk.runs.splice(0, bk.runs.length - 20)
        // last-OK tagged to the versions it used (the credible HEAD)
        if (outcome.ok) bk.last_ok = { at, ok_pct: outcome.ok_pct, uses, grounds }
        // `ok_pct` is null on a recording run (nothing to compare against) — `NaN%` is what the old
        //  template printed there, so say `recording` and keep the percentage for real check runs.
        const grade = outcome.ok ? 'OK' : outcome.ok_pct == null ? 'recording' : Math.round(outcome.ok_pct * 100) + '%'
        console.log(`🧪 Cred spool: ${book} ${grade} — ${versions.length} ghosts, ${bk.runs.length} runs`)
        H.Cred_persist(w, `wormhole/Story/${book}/Credulate/toc.snap`,   H.Cred_head_C(book, versions, bk, grounds))
        H.Cred_persist(w, `wormhole/Story/${book}/Credulation/toc.snap`, H.Cred_trail_C(book, bk))
    },

    // Cred_head_C — the HEAD soul (Credulate) for one Book as a C tree: a %GhostInclude per
    //  included ghost (its live dige — these ARE the Book's inputs) and, if any run has passed,
    //   a %last_ok carrying the exact version-set it ran (a %uses per ghost).
    //  Each Ground the Book stood leads, as %TheACode:Ground/<Name>,dige — the row A:Runner and a Desk's A carry (one ledger).
    Cred_head_C(book: string, versions: { name: string, dige: string }[], bk: any, grounds: Record<string, string> = {}): TheC {
        const root = _C({ Credulate: 1, of_Book: book })
        for (const [name, dige] of Object.entries(grounds)) root.i({ TheACode: 'Ground/' + name, dige })
        for (const { name, dige } of versions) root.i({ GhostInclude: name, dige })
        if (bk.last_ok) {
            const lo = root.i({ last_ok: 1, at: bk.last_ok.at, ok_pct: bk.last_ok.ok_pct })
            for (const [name, dige] of Object.entries(bk.last_ok.grounds ?? {}) as [string, string][])
                lo.i({ TheACode: 'Ground/' + name, dige })
            for (const [name, dige] of Object.entries(bk.last_ok.uses) as [string, string][])
                lo.i({ uses: name, dige })
        }
        return root
    },

    // Cred_trail_C — the trail (Credulation) for one Book as a C tree: one %run per recorded run,
    //  numbered in order, each with its outcome and a %uses child per ghost version it exercised.
    //   ok is stored 1|0 (sc scalars are strings; a snap has no bool).
    Cred_trail_C(book: string, bk: any): TheC {
        const root = _C({ Credulation: 1, of_Book: book })
        bk.runs.forEach((r: any, i: number) => {
            const run = root.i({ run: i, at: r.at, ok: r.ok ? 1 : 0, ok_pct: r.ok_pct, mode: r.mode })
            for (const [name, dige] of Object.entries(r.grounds ?? {}) as [string, string][])
                run.i({ TheACode: 'Ground/' + name, dige })
            for (const [name, dige] of Object.entries(r.uses) as [string, string][])
                run.i({ uses: name, dige })
        })
        return root
    },

    // Cred_persist — encode a cred C tree to snap-line text (the toc.snap Lines format,
    //  via the shared encode_wh_lines) and write it through the same rw_op path the
    //   Library uses.  Lines, not JSON: a credulate is a small Waft corpus, decodable
    //    like every other snap.  Encode errors abort the write (a malformed snap is
    //     worse than a stale one).
    Cred_persist(w: TheC, path: string, C: TheC) {
        const H = this as House
        H.post_do(async () => {
            const { snap, errors } = await H.encode_wh_lines(C)
            if (errors.length) { console.error(`Cred encode errors (save aborted) ${path}:`, errors); return }
            const rw  = w.oai({ rw_queue: 1 })
            const req = await rw.oai({ req: 1, rw_name: path, rw_op: 'write', rw_data: snap })
            H.i_elvis_req(w, 'Wormhole', 'rw_op', { req })
        }, { see: 'cred_persist' })
    },

//#region Story spool

    auto_spool_book_sample(Li: TheC) {
        // Capture the beliefs-mutex time of whichever book is currently running,
        //   spooling one %sample into book/TimeSpool/TimeTotal,'beliefs'
        //   so each picks_a_book call (activateBook | resetStory) contributes
        //   exactly one data point — whether the story finished or not.
        // Returns early if Story isn't running yet or has no stepped steps.
        const H = this as House
        const story = H.o({ H: 'Story' })[0] as House | undefined
        if (!story) return

        const stA = story.o({ A: 'Story' })[0] as TheC | undefined
        const stW = stA?.o({ w: 'Story' })[0] as TheC | undefined
        if (!stW) return

        const book_name = stW.sc.Book as string | undefined
        if (!book_name) return

        const thisC = stW.c.This as TheC | undefined
        if (!thisC) return

        const ranSteps = (thisC.o({ Step: 1 }) as TheC[])
            .filter(s => Array.isArray(s.sc.Run_trace) && s.sc.Run_trace.length)
        if (!ranSteps.length) return

        let run_total_seconds = 0
        for (const step of ranSteps)
            run_total_seconds += H.sum_beliefs_time(step.sc.Run_trace as any[])

        const book = Li.o({ Book: book_name })[0] as TheC | undefined
        if (!book) return

        // find-or-create the per-book spool (lives on %Book so it
        //   round-trips through toc.snap — not under The)
        const book_spool = (book.o({ TimeSpool: 1 })[0] as TheC) ?? book.i({ TimeSpool: 1 })
        const book_tt    = (book_spool.o({ TimeTotal: 'beliefs' })[0] as TheC)
                        ?? book_spool.i({ TimeTotal: 'beliefs', avg: 0 })

        const old_avg = book_tt.sc.avg as number | undefined
        H.spool_time_sample(book_tt, run_total_seconds)
        if (book_tt.sc.avg !== old_avg) Li.bump_version()
    },

    })
    })
</script>

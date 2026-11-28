<script lang="ts">
    // LiesLies.svelte — the editor|runner role of a Lies, in one place.
    //
    // The two ends of the one Waft are an editor (full chrome, edits & compiles,
    //  writes the .go, does NOT mount/run it) and a runner (read → compile →
    //   include → run the docks the editor compiled).  Before this module that
    //    split was scattered as ad-hoc `w.sc.runner` / `w.sc.editor` reads and one
    //     ungated mount-notify; here it is one predicate that everything routes
    //      through, so the role lives in a single readable spot.
    //
    // ── One source of truth: H.c.role ─────────────────────────────────────────
    //
    //   The split is per-Run, not per-w: the editor and runner are each a Story
    //    Book's Run (Run_A_Editron / Run_A_PereStaple), and a Run owns several
    //     actors.  Pantheate is its OWN actor (A:Pantheate/w:Pantheate) — its w
    //      carries neither flag — yet the load-bearing gate (suppress the mount on
    //       the editor) lives in its handler.  So the authoritative role is stamped
    //        ONCE on the Run House as H.c.role by the Run_A_<Book> recipe, and every
    //         actor in that Run reads the same H.c.role.  No sibling-hunting.
    //
    //   The per-w flags (w%editor / w%runner, still stamped by the recipes) remain
    //    a valid fallback for a w handed in directly, and for the badge in Liesui.
    //
    // ── Three states, deliberately ────────────────────────────────────────────
    //
    //   editor — explicit (H.c.role='editor' or w%editor): full chrome, compiles +
    //            writes, but suppresses the mount (the Pantheate split).
    //   runner — explicit (H.c.role='runner' or w%runner): UIless, mounts + runs,
    //            folds the editor-nav apparatus out of its snap.
    //   bare   — neither stamped (the plain app, the Machinery test Runs): the
    //            legacy all-in-one — runs the editor chrome AND mounts/runs.  This
    //             is why the predicate is three-state and not a boolean: GhostList
    //              skips iff runner (bare keeps it), the mount skips iff editor
    //               (bare keeps it).  Collapsing bare into either end regresses the
    //                other behaviour.

    import type { TheC } from "$lib/Stuff.svelte"
    import type { House } from "$lib/O/Housing.svelte"
    import { onMount, mount } from "svelte"
    import { signHeader, verifyHeader, prepubOf, sha256hex, loadRoleKey, browserTrustedPubs, browserRole, mintClusterKey } from "$lib/cluster_trust"
    // the channel-liveness thresholds live in ONE place now (shared with the runner_ask CLI, which
    //  can't import a .ts) — see runner_liveness.mjs.  Was three inline literals that could drift.
    import { SLUGGISH_MS, DEAD_MS, LIVE_MS, PIER_CULL_MS } from "$lib/O/runner_liveness.mjs"
    import { sockcap_lines, sockcap_count, SOCKCAP_BOOT, socklog_armed, concap_drop, concap_drop_on_hide } from "$lib/O/sockcap"   // TEMP: relay-socket dump
    import { ghost_ledger_of } from "$lib/O/lang/compile"   // GhostLedger version identity (become_book version-gate)
    import { ground_read, ground_spine_paths, ground_flavour_gen } from "$lib/A/ground"
    import { origin_navs_stale } from "$lib/O/OriginNav.svelte.ts"   // a push marks the origin tree stale (push, not poll)   // a ?G page's spine is its Ground's Spine: rows

    let { M } = $props()

    // CREDULER_GHOSTS — the runner's include manifest: every .g it runs, loaded LIVE (its
    //  gen .go) onto H so the runner runs the editor's CURRENT code.  Grouped + ordered like
    //   Ghost.svelte's O/* mount list — extend it by adding a line (easier than building a way
    //    for the editor to flush the set to its runners live; the runner owns its own MO).
    //     These TAKE OVER from the frozen pinned_stable/*.go, which is now only the EDITOR's
    //      bootstrap — the editor can't ride the spine it's editing, but the runner can and
    //       should.  The runner's channel flaps on each push; fine, the runner re-runs anyway.
    const CREDULER_GHOSTS = [
        'Ghost/N/Peeroleum.g',          // transport spine — envelope, inbox/outbox, handshake
        'Ghost/N/Reliable.g',           // network-healing floor — inbound seq + retransmit + the lossy-carrier adversary
        'Ghost/N/Tribunal.g',           // carriers — mock / webrtc / websocket relay
        'Ghost/N/Presence.g',           // WHO IS ONLINE — the relay's `who` batch probe, asked once instead of a pulse per friend (Presence_todo.md)
        'Ghost/N/Repli.g',              // paginated streaming C** replication — offer/pull/pages, above the transport spine (ex-Musuation reality)
        'Ghost/Story/PeerTesting.g',    // the p2p tests (né Peregrination.g) — first of a new kind; more pile on here
        
        'Ghost/M/Sound.g',              // audio engine — synth PCM / measure-entropy / the real audio device (ex-Musuation reality)
        'Ghost/M/Crate.g',              // crate-digging — walk a music collection → records → the radiostock override
        'Ghost/M/Ra.g',                 // the PIPELINE spine — rastock: needles LUFS → baked gain → ONE opus encode cut into %Preview,seq chunk particles + demand-driven stream transcode
        'Ghost/M/Pool.g',               // the SP ISLAND — SoundPooling policy, pure: knobs/facts/policy/compare, split out of Ra.g 2026-09-17
        'Ghost/M/Heist.g',              // the heist engine — %Caper,at:<pier> moves ORIGINAL file bytes over Repli straight into the collection (newlyadded probation, catalog-identity dedup)
        'Ghost/M/Heard.g',              // the HEARD MAG — %Mag:heard,pub:<me> > %Cloud,page > %Card,id,pub: what I heard of whom (oblique) and what I took (♥); the heist is a query over it (replaced Jam.g, 2026-09-04)
        'Ghost/M/Orig.g',               // the %Original / grade-dispatch layer — the ogg128 export writes a real RFC-7845 Ogg/Opus container BACK (phone-sync ships .ogg) + its structural reader
        'Ghost/M/Radio.g',              // the RADIO — the %Radio face the glass mounts RadioFace on, its controls, the lockscreen card
        'Ghost/M/Playhead.g',           // …what is playing — the pump: stream-decode → AudioContext timeline → auto-advance, and the file road
        'Ghost/M/Dial.g',               // …what plays next — sources, the dial, Dial_decide, the lineup
        'Ghost/M/Stoker.g',             // …provisioning on any host — the stoker's tour, the listeners' cursor
        'Ghost/M/Riffle.g',             // …the display deck
        // Test recipes are `<Name>Testing.g` (owner ruling 2026-09-09; src/lib/L/testing.ts is the one
        //  predicate every face styles them by).  Book NAMES did not move with the files — a Book is
        //   named by its recipe do_fn, so e.g. `Radiation` fixtures under wormhole/Story/ stand.
        'Ghost/Story/MusuTesting.g',    // the Musu* tests — MusuTune, MusuRadio, MusuPier, MusuBounce, MusuReplica, MusuReco, the Repli bare-protocol Books
        'Ghost/Story/RaTesting.g',      // the Ra* PRODUCT tests — RaStock; racast/raterm Books pile on here
        'Ghost/Story/HeistTesting.g',   // the Heist* tests — MusuHeist rung 1; the cohort + cafe rungs pile on here
        'Ghost/Story/BerthTesting.g',   // the Berth* tests — MusuBerth: the persistence door round-trips a doc through disk and resets with the Story (§11.7)
        'Ghost/Story/ErrchannelTesting.g',// the Story ERROR CHANNEL test — ErrChannel: a captured throw rides w/%Errlog/%Err into the fixture and gates it (spec/Error_channel_todo.md; needs a live runner to record + declare)

        'Ghost/S/Swarm.g',              // swarm spine — identity/page/pier + the Idzeug invite (Swarm_spec.md)
        'Ghost/S/Jamsend.g',            // the music between friends on top of Swarm — share session, suggest, ive_got, the music stash (split out 2026-11-16)
        'Ghost/Story/SwarmTesting.g',   // the Swarm* tests — SwarmStaple; more pile on here
        'Ghost/Story/InvSeal.g',        // the Inv* tests, rung 1 — the seal-seam warmth gate (cold refuses / warm parks the consent)
        'Ghost/Story/InvFerry.g',       // the Inv* tests, rung 2 — the WHOLE ferry exchange as a state machine (mint→carry→verify→claim→cross; double-spend + forged presig refuse)
        'Ghost/Story/InvWalk.g',        // the Inv* tests, rung 3 — the FULL WALK: consent-park→puppet-confirm→sent→held→got→done + decline + spent-retry (the Book-blindness seam)

        'Ghost/V/Voro.g',               // the Vis lens — the crush fold policy (Musu drives + ◈ imposition call it)
        'Ghost/V/Vyto.g',               // the NEW glass, model side — organs/board/spool as named stubs (Vyto_spec.md; the moult)
        'Ghost/V/VytoTesting.g',        // the Vyto demo Books — VytoStaple: commission the glass beside a run and watch its grapple→stir→mirror→moment drive turn
        'Ghost/Story/VoroTesting.g',    // the Voro* tests — the first `<Name>Testing.g` (2026-09-09); the rest followed the same evening

        'Ghost/Story/Sounditron.g',     // the Sounditron — the real-environment diagnostic Book /BigSoundland runs (Opt/wild; assertions are the verdict)

        'Ghost/O/Supervisor.g',         // THE WATCHER — w:Supervisor on Mundo: a roster of watches other processes REGISTER (it never names what it watches), read every pass, quiet while they all read ok
    ]

    // ── RUNNER_FACETS — a runner's advertised self-state, as ONE ordered list ──────────────────────
    //   Every projection of a runner's live state used to be a separate hand-kept field list: the
    //    advertise BUILD + its throttle SIG (Lies_advertise), the advertise_recv UNPACK, and the
    //     roster's live-FOLD + dead-CLEAR (Lies_runner_roster) — five sites that all had to grow
    //      together (threading `fsa` through was the last such five-place edit, and the source of the
    //       dige-sync TODO the advertise comment used to point at).  This table is the single source:
    //        a new facet is one row here, and every site derives from it.
    //   • `read` names the facet's LIVE source on the runner (null ⇒ received + projected only).
    //   • `kind` 'flag' rides the wire + snaps as 1-or-absent (a boolean capability); 'text' rides +
    //      snaps verbatim-or-absent (an identity/name — book, the engaged client's pub).
    //   • ORDER is load-bearing: the roster folds in THIS order, so a fresh %Runner row's sc-key order
    //      (hence its snap text — the encoder walks sc in insertion order) stays byte-identical to the
    //       old hand-written block.  Do NOT reorder; append.
    //   • `ready` is the beacon's inherent "I'm reachable" bit: received + projected like a facet, but
    //      it has NO `read` (a live advertise always means ready:1; Lies_going_cold sends ready:0) and
    //       it is EXCLUDED from the sig (it never changes in steady state, so it must not trip the
    //        throttle) — hence the `if (f.read)` guard on the advertise/sig side.
    const RUNNER_FACETS: { k: string; kind: 'flag' | 'text'; read: ((H: any, w: any) => any) | null }[] = [
        { k: 'book',    kind: 'text', read: (H, _w) => (H.top_House().c.book as string) ?? '' },
        { k: 'ready',   kind: 'flag', read: null },
        { k: 'engaged', kind: 'text', read: (H, w) => { const e = H.Lies_engagement?.(w); return (e && e.status === 'active') ? (e.client ?? '') : '' } },
        { k: 'ac',      kind: 'flag', read: (H, _w) => !!H.top_House().c.musu_gat?.AC_ready },
        { k: 'fsa',     kind: 'flag', read: (H, w) => !!H.Lies_has_fsa(w) },   // a LOCAL FSA share (A.c.DL) — not the remoteWormhole proxy
        // the page-role of a boot_qualand toplevel (sound|word|runner|editor): the roster labels the peer
        //  by KIND so you read "sound" instead of eyeballing its prepub.  A non-toplevel runner (an /Otro
        //   Story runner) has no id_role ⇒ reads '' ⇒ absent, so this adds nothing to their snap — only a
        //    Big*land tab advertises a role.  Text-verbatim-or-absent, appended (never reorder the table).
        { k: 'role',    kind: 'text', read: (H, _w) => (H.top_House().c.id_role as string) ?? '' },
    ]

    onMount(async () => {
    await M.eatfunc({

        //#region role — editor|runner identity & readiness
        // ── Lies_role — the authoritative editor|runner role, or undefined ────
        //
        //   H.c.role (stamped on the Run House by Run_A_<Book>) wins; a passed-in
        //    w's own %editor/%runner flag is the fallback; bare → undefined.
        // ── 'hacker' — the THIRD role (2026-09-08, the owner: "we should avoid being that kind of
        //  editor? role:hacker for now?").  A code-WANDERING tab: it has the editor's local surface
        //   (docks, Lang, Langui, FSA read) and none of its singular duties.
        //  Why a new role rather than a flag: every duty in this file is gated by an EQUALITY test
        //   (`=== 'editor'`), so a third value opts out of all of them for free and no future duty can
        //    forget to exclude it.  The duties it must never take, and the two that enforce the "one
        //     editor" rule the owner remembered: the `%HostedIdentity` claim (LiesFunk ~:499 — "the
        //      editor that is claiming supersedes every other editor row") and `Lies_aim_setup`
        //       (LiesFunk:432).  A second EDITOR tab evicts the human's; a hacker tab cannot.
        //  It takes NO SEAT: `Lies_channel_up` below binds `?addr=runner` only for editor|runner, so a
        //   hacker cannot collide with the editor's dispatch target or evict anyone.  ⚠ UPDATED
        //    2026-09-10 — it is no longer channel-LESS.  It stands the read-only PLAYER channel that the
        //     parenthesis here always pointed at ("if it ever wants `runner_ask` reachability it joins
        //      READ-ONLY through the `Lies_player_seen` door, never as an editor") — and that door now
        //       admits role:hacker without a separate arm, because a code room has no ordinary end-user
        //        to protect.  See `Lies_player_seen`.  So: VISIBLE to `runner_ask minisnap`/`console`
        //         over `--player=`, never DISPATCHABLE (every consumer filters `role === 'runner'`).
        //  A hacker READS.  The write gates stay `=== 'editor'`: Waft saves (Lies.svelte:833), the
        //   compile `dock_source` (LangCompiling:274, LiesCortex:155), and the Keep's cursor WRITES
        //    (Lies.svelte:1013/1018 — the Keep is single-writer like the editor; a hacker's own
        //     where-was-I belongs in its trail, the Aside, which is per-day and append-only).
        Lies_role(w?: TheC): 'editor' | 'runner' | 'hacker' | undefined {
            const H = this as House
            // Position decides nature: a Lies INSIDE a Story Run is a compiler-under-test (the
            //  canonical Lies+Lang the tests embed), NOT the channel participant — so it forgoes
            //   runner|editor (and any Creduler) and stays bare.  The Lies OUTSIDE Story is the
            //    runner|editor + Creduler.  Gated on "more than one Lies in the tree": when this is
            //     the ONLY Lies it keeps its role (nothing else to defer to) — which is why this is
            //      non-breaking until a top-level Creduler Lies is added alongside.
            if ((H as any).Lies_inside_story() && (H as any).Lies_count_in_top() > 1) return undefined
            // THE WORLD'S OWN hacker STAMP OUTRANKS THE HOUSE ROLE (2026-09-17).  Story hands a Run House
            //  the machine boot_role ('editor' for any word room), and Run_A_Hackarium's `H.c.role ??=
            //   'hacker'` then did nothing — so the hacker room's Lies read as EDITOR.  Latent while the
            //    room mounted no spine (no channel could stand); the moment it did, the code room bound
            //     `?addr=editor` and would have EVICTED the human's editor — the one thing the hacker
            //      role exists to make impossible.  `hacker:1` is minted only by Run_A_Hackarium.
            if (w?.sc?.hacker) return 'hacker'
            const role = H.c.role
            if (role === 'editor' || role === 'runner' || role === 'hacker') return role
            if (w?.sc?.editor) return 'editor'
            if (w?.sc?.runner) return 'runner'
            if (w?.sc?.hacker) return 'hacker'
            return undefined
        },

        // Lies_inside_story — true if this Lies's House sits within a Story Run (a Run House carries
        //  %Run / no_ambient).  Walks up the House chain so a Lies nested any depth under the Run
        //   still reads as inside.  The top-level Creduler Lies (under Mundo) reads false.
        Lies_inside_story(): boolean {
            let h: any = this
            while (h) { if (h.sc?.Run || h.c?.no_ambient) return true; h = h.up }
            return false
        },

        // Lies_count_in_top — how many Houses in the whole top_House tree host an A:Lies.  Lets a
        //  Lies tell "I'm the only one" (keep the role) from "there's a top-level one, I'm the
        //   inner compiler" (defer).  Cheap: all_House is already materialised.
        Lies_count_in_top(): number {
            return (this as House).top_House().all_House
                .filter(h => ((h as any).o({ A: 'Lies' }) as TheC[]).length > 0).length
        },

        // Explicit-runner / explicit-editor.  Both false for a bare Lies — callers
        //  pick the side that matters: GhostList gates on !is_runner (bare runs it),
        //   the mount-notify gates on !is_editor (bare mounts).
        Lies_is_runner(w?: TheC): boolean { return (this as House).Lies_role(w) === 'runner' },
        Lies_is_editor(w?: TheC): boolean { return (this as House).Lies_role(w) === 'editor' },
        // Lies_has_docks — "this tab has the editor's local SURFACE", which is a different question
        //  from "this tab IS the editor".  Use it for CAPABILITIES (docks, Lang, cursor resume);
        //   keep `Lies_is_editor` for DUTIES (the relay, the Cluster claim, writes).  The split is the
        //    whole of role:hacker — see Lies_role above.
        Lies_has_docks(w?: TheC): boolean {
            if (w?.sc?.w === 'Wire') return false   // a wire-only world (LandPage's w:Wire,hacker) hears; it has nothing to write from
            const r = (this as House).Lies_role(w)
            return r === 'editor' || r === 'hacker'
        },
        Lies_is_hacker(w?: TheC): boolean { return (this as House).Lies_role(w) === 'hacker' },

        // Lies_humdinger — an end-user Big*land ROOM (a /BigSoundland music scape, a /BigWordland editor
        //  room; boot_qualand stamps H.c.humdinger for role word|sound).  It uses the FULL Lies stack —
        //   the relay channel, Creduler gen acquisition, remoteWormhole, Peeroleum for the music, its own
        //    Account identity — but speaks NONE of the editor-coordination presence protocol: it never
        //     advertises, never going-colds, and its pings carry no `from` (so the editor's Lies_pong
        //      can't mint a roster beacon from it).  Net: invisible to the editor's grid — no %Runner row,
        //       no dispatch target, no grant — "just clients on the relay that connect and do things, like
        //        the web".  A real ?E=/?B= machine has no id_role ⇒ no humdinger ⇒ the grid protocol is
        //         untouched.  The stance is legibly snapped as Lies%humdinger on w:Lies at mint.
        Lies_humdinger(_w?: TheC): boolean { return !!(this as House).top_House().c.humdinger },

        // Lies_player_seen — may this end-user room be SEEN on the grid?  (2026-08-08, the owner: "we just
        //  need to avoid shooting other Books at them, because they aren't free to borrow test runners like
        //   the runners are.")
        //  The humdinger gate above conflated TWO things — being VISIBLE (presence, addressability) and
        //   being DISPATCHABLE (eligible to receive Book runs) — and gated both by suppressing presence,
        //    because presence is what enrolls.  The cost was total blindness: a Sounditron cannot be pinged,
        //     dumped, poked or reloaded, so every question about the live pair had to go through the human,
        //      and the one experiment that matters (reproduce a one-sided reload, watch the reheal fire)
        //       could not be run at all.
        //  SPLIT THEM, and split them by ROLE VALUE rather than a flag on role:runner.  That is the whole
        //   safety argument: EVERY consumer of the registry filters `role === 'runner'` — dispatch
        //    (Lies_dispatch_target's dirPubs :563, Lies_rungo_target :1725), the Brink counts
        //     (LiesFunk :1902/:3426), this file's own roster projection (:1605), and scripts/runner_ask.mjs
        //      itself — so `role:'player'` is excluded from all of them BY CONSTRUCTION, with no edit to any.
        //       A boolean flag would have needed every one of those sites found and patched, and the leak
        //        history says there are always more sites than you think (this gate is FOUR: advertise,
        //         going_cold, and the `from` suppressions on ping + pong).  It is also the repo's own data
        //          model: a player is not a runner-with-a-flag, it is a different kind of thing, so it wears
        //           a different value.
        //  NON-PRODUCTION ONLY.  Gated on the diagnostic arm that already exists — the same one
        //   Lies_dump_socklog uses to decide whether to write traces (the 🪪 toggle's persistent
        //    localStorage arm, or a ?socklog / ?watch boot).  An ordinary end-user's music page is never
        //     armed, so it stays exactly as invisible as it is today: this widens the diagnostic
        //      population, never the public one.
        //  TWO LOCKS, and they answer different questions.  `production` is the DEPLOYMENT stance (stamped
        //   fail-closed in BigQualand: dev build AND not a prod host) — in production a room speaks to its
        //    peers over the relay and takes no part in any Cluster, full stop, and no localStorage key a
        //     user could acquire can change that.  The diagnostic arm is then the per-tab opt-in WITHIN a
        //      dev build, so an ordinary dev tab is still invisible until someone deliberately arms it.
        //  ROLE:HACKER IS ARMED BY CONSTRUCTION (2026-09-10, the owner: *"this is silly! lets get that
        //   fixed"* — a code room I could not read the timings of).  The arm above exists to protect an
        //    ORDINARY END-USER's page from being enrolled without them asking; a hacker room has no such
        //     user.  You only reach it by deliberately opening /BigWordland as a developer, its whole
        //      purpose is to be worked on, and it already carries the editor's local surface.  Requiring
        //       a separate localStorage arm on it protected nobody and cost exactly what the humdinger
        //        blindness above cost: every question about the room had to go through the human.
        //  The safety argument is unchanged and is the one made at length above — it joins as
        //   `role:'player'`, and EVERY dispatch consumer filters `role === 'runner'`, so a hacker room
        //    still cannot be sent a Book.  It becomes VISIBLE, not DISPATCHABLE.  `production` remains
        //     fail-closed above it, so this widens the diagnostic population inside a dev build only.
        Lies_player_seen(w?: TheC): boolean {
            const H = this as House
            if (H.top_House().c.production) return false
            // A HACKER ROOM IS ADMITTED WHETHER OR NOT IT IS A HUMDINGER (2026-09-17).  BigWordland's
            //  hacker boot is not a humdinger (boot_qualand stamps that for the sound room), so this
            //   returned false there and the code room stood no socket at all — "no channel, no editor
            //    claim" — and could not hear the dev server's docindex push.  A code room is dev-only
            //     and has no end-user to protect; the player door stays READ-ONLY (runner_ask console|
            //      minisnap, control frames in), never a dispatch seat.
            if (H.Lies_role(w) === 'hacker') return true
            if (!H.Lies_humdinger(w)) return false
            try { return socklog_armed() || sockcap_count() > 0 } catch { return false }
        },

        // Lies_channel_live — v1 send-readiness: the channel stood up and a transport
        //  carrier is wired.  Stands in for Peeroleum_peer_ready while this consumer is
        //   trust-everything (Lies_channel_up stamps Ud, drives no handshake): we address
        //    frames to the peer by role and let the relay route-or-drop, rather than gate on
        //     a handshake the v1 standup never seeds.  Swap back to peer_ready once the real
        //      hello/trust is driven on the Pier.
        Lies_channel_live(w: TheC): boolean {
            const at = w.o({ active_transport: 1 })[0] as TheC | undefined
            return !!(w.c.channel_up && at?.c.connection)
        },
        // Lies_relay_note — ring a CONSUMER-side channel event onto w.c.relay_log, the same off-snap
        //  ring Tribunal's carrier note() feeds, so the Relay Brink surfaces it (poll-on-tick, NO
        //   version bump — the run_phase wedge).  important:1 events (a reconnect, a compile landing)
        //    PERSIST in the panel instead of fading with routine SEND/RECV chatter — the state changes
        //     that must not slip past in a 5s window.  Best-effort: a logging miss never breaks a tick.
        Lies_relay_note(w: TheC, line: string, important = false) {
            try {
                const lg = (w.c.relay_log = ((w.c.relay_log as any[]) || []))
                lg.push({ line: String(line), at: Date.now(), important: important ? 1 : 0 })
                if (lg.length > 60) lg.shift()
            } catch (e) { /* off-snap best-effort */ }
        },

        //#endregion
        //#region run-mode & arm — Esc → run authority
        // ── run-mode control: in-place vs from-start ──────────────────────────
        //
        //   The editor's preference for what "run it now" (Esc) means:
        //     in_place   — resume the runner's Story where it is (story_drive, no
        //                   reset): safe, keeps accumulated world state.
        //     from_start — restart from step 0 — the Story_reset button's path
        //                   (Auto/resetStory → auto_reset_story tears down + rebuilds).
        //   Stored on the Run House (H.c.run_mode); defaults to in_place (the safe one).
        Lies_run_mode(): 'in_place' | 'from_start' {
            return ((this as House).c.run_mode as any) === 'from_start' ? 'from_start' : 'in_place'
        },
        e_Lies_set_run_mode(A: TheC, w: TheC, e: TheC) {
            const H = this as House
            const mode = e.sc.mode === 'from_start' ? 'from_start' : 'in_place'
            H.c.run_mode = mode
            H.tlog(`🔪 Lies run-mode → ${mode}`)
        },

        //#endregion
        //#region channel — standup, transport & emit (Peeroleum consumer)
        // ── the editor↔runner channel — Lies as a Peeroleum consumer ──────────
        //
        //   The transport is already built and proven: the `/relay` ws endpoint
        //    (src/lib/server/relay.ts, node-tested by scripts/relay-test.ts), the
        //     real ws client (`Socket_real` in Tribunal.g), and the spine's consumer
        //      seam (`Peeroleum_on` / `Peeroleum_send_consumer` / `Peeroleum_deliver`,
        //       Ghost/N/Peeroleum.g).  What was missing — and is wired here — is the
        //        Lies CONSUMER: stand the channel up on a Peering, register the two
        //         app frame types, and bridge them to the compile/run pipeline.
        //
        //   App frame types, plain-text bodies (spec/Editron.md §2):
        //     rungo        editor → runner   { demands: [{path, dige}], header:{seq} }
        //     become_book  editor → runner   { book }
        //     run_result   runner → editor   { path, dige, ok, errors, snap_dige }
        //     run_phase    runner → editor   { phase, n?, total?, secs?, book?, path? }
        //                    transient progress: rungo_ack → story_begun → step_done×N
        //                     → all_done (step_stall while a step drags) — the run, felt bouncing.
        //
        //   v1 scope (deferred items spelled out in the channel doc): one editor,
        //    one runner, trust-everything (the hello/trust handshake is skipped — we
        //     stamp %Ud so the inbox's pre-Ud gate passes app frames).  Auto-reconnect
        //      IS built now: Socket_real re-dials on close (backoff), re-fires `become`
        //       via port.on_open, and Lies_heartbeat forces a reconnect on a half-open
        //        socket gone silent.  Hosting the Peering on w:Lies keeps the consumer and
        //         its channel in one actor; a dedicated transport w (beside Wormhole) is a
        //          clean future move if Peeroleum particles on w:Lies get noisy.
        //
        //   LIVE verification is two-origin / browser-only: one relay is set-once
        //    role, so editor and runner cannot both run under a single dev server —
        //     exercise it with the runner on :9091 and a editor on staging :9092.

        // Lies_channel_up — idempotent, role-gated standup.  Lays the Peering/Pier,
        //  opens the real ws (own-origin /relay?addr=<role>), commands the relay role
        //   (`become`, piggy-backed on the ws `open` event so it doesn't clobber
        //    Socket_real's onopen flush), points the active transport at it, and
        //     registers the inbound frame handler for this role.  No-op unless the
        //      Run is an explicit editor|runner AND the transport ghosts compiled in.
        Lies_channel_up(w: TheC) {
            const H = this as House
            const role = H.Lies_role(w)
            // A humdinger (a music page, no runner|editor role) normally stands up NO channel — the
            //  2026-08-30 fix that stopped every music tab drinking the editor's dispatch flood. But a
            //   DIAGNOSTIC-ARMED dev humdinger (Lies_player_seen: dev build, not production, socklog/
            //    sockcap armed) stands up a READ-ONLY channel so runner_ask can introspect it live. It
            //     binds ?addr=player (its Lies Peering named 'player', never the runner slot) and
            //      registers ONLY the read-only runner_ask handler below (no become_book/rungo), so no
            //       wire frame can run a Book or move playback on it. An unarmed / production tab returns
            //        here exactly as before (owner 2026-09-01: "get you into the app instances").
            const player = role !== 'editor' && role !== 'runner' && H.Lies_player_seen(w)
            if (role !== 'editor' && role !== 'runner' && !player) return   // bare: no channel
            // ⚠ THE PLAYER DOOR BINDS `player`, WHATEVER THE ROLE VALUE IS.  `role ?? 'player'` was
            //  correct while the only tabs reaching here were role-LESS armed music pages, so the
            //   nullish fallback did the job. role:hacker broke that assumption the moment
            //    `Lies_player_seen` began admitting it (2026-09-10): `role` is the string 'hacker',
            //     so the fallback never fired and the tab bound `?addr=hacker` — an address nothing
            //      on the relay routes, so BigWordland silently stopped getting a websocket at all.
            //  Gate on the DOOR (`player`), not on the absence of a role. The comment above already
            //   promised this behaviour ("binds ?addr=player … never the runner slot"); the code just
            //    happened to agree with it for the one role that used to arrive.
            const chrole = player ? 'player' : (role ?? 'player')
            // ARREST (Auto.svelte, 2026-08-04): a named ?I=<tag> this browser can't resume leaves the
            //  top House flagged identity_pending until a human resolves it via the IdHatch the miss
            //   popped. Stay dark here too — Lies_cluster_idento would otherwise sign the hello with
            //    whatever legacy/default key happens to be lying around (or none), opening the channel
            //     under an identity that isn't the one the tab claims to be, which is exactly the
            //      "wrong Pier, gen_write REJECTED" cascade the arrest exists to prevent.
            if (((H as any).top_House?.() ?? H).c.identity_pending) return

            // Reconcile the latch against the live transport ghost — don't just trust it.  channel_up
            //  is stamped once at standup; if a later HMR remix (or a torn-down sub-House) strips
            //   Socket_real off H, the socket's OWN auto-reconnect can't save us — there is no
            //    transport ghost left to reconnect — and a bare `if (channel_up) return` would keep
            //     asserting "up" forever over a dead channel (the "relay down" wedge, Robustness_plan
            //      Organ 1).  So if the latch is set but the transport ghost has vanished, CLEAR it and
            //       fall through to re-stand-up once the ghost re-deposits (Peeroleum_on is keyed by
            //        type, so re-registering handlers is idempotent; the keepalive timer is guarded).
            //   A merely-DISCONNECTED ws is NOT this case: Socket_real stays a function across a
            //    reconnect and on_open re-fires become/hello — we must not flap channel_up during normal
            //     backoff, only when the ghost itself is gone.
            if (w.c.channel_up && typeof (H as any).Socket_real !== 'function') {
                H.tlog(`🔌 channel_up latch stale — Socket_real vanished (remix?) — re-standing-up`)
                delete w.c.channel_up
                delete w.c.no_socket_since; delete w.c.no_socket_note
            }
            if (w.c.channel_up) return                                 // genuinely up
            // undefined here is usually a miscompiled gen/N/Tribunal.go that DROPPED Socket_real (a bad editor ghost-compile does), NOT a timing race — grep the .go for it + recompile headless via LocalGen before theorising.
            //  LOUD, not silent: this guard once swallowed a cross-wired Tribunal.go (Peeroleum's compile
            //   output under Tribunal's Ghostmeta — Creduler reads "ready", Socket_real never deposits) for a
            //    whole session of "relay down" with zero telltale.  During the boot window the ghosts really
            //     are still mounting, so the note is throttled + starts after a grace beat — a healthy boot
            //      connects before it ever fires; a wedge rings the Relay Brink every 15s.
            if (typeof (H as any).Socket_real !== 'function') {
                const now = Date.now()
                w.c.no_socket_since ??= now
                if (now - (w.c.no_socket_since as number) > 15000
                    && (!w.c.no_socket_note || now - (w.c.no_socket_note as number) > 15000)) {
                    w.c.no_socket_note = now
                    H.Lies_relay_note(w, `⚠ channel wanted but Socket_real is undefined — transport ghost not deposited (miscompiled gen/N/Tribunal.go? grep it for Socket_real, recompile via LocalGen)`, true)
                }
                return   // transport ghosts absent
            }
            if (typeof WebSocket === 'undefined') return               // not a browser (tests/node)
            const peer = role === 'editor' ? 'runner' : 'editor'

            // Peering named by our own addr; Pier keyed by the peer (header.to routing).
            //  c.up stamped both levels — a Pier-hosted req silently never pumps otherwise.
            const peering = w.oai({ Peering: 1, name: chrole })
            peering.c.up = w
            const pier = peering.oai({ Pier: 1, pub: peer })
            pier.c.up = peering
            pier.oai({ Ud: 1 })   // trust-everything v1: satisfy the inbox pre-Ud gate

            // ONE SOCKET PER TAB when armed (Tribunal.g Carrier_join; off by default ⇒ exactly Socket_real).  The editor's frozen
            //  spine (pinned_stable/Tribunal.go) has no Carrier_join, so it always takes the old road.
            if (typeof (H as any).Carrier_join === 'function') (H as any).Carrier_join(w)
            else (H as any).Socket_real(w)
            const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
            // THE PORT DIES WITH ITS HOUSE (2026-11-15).  An in-place remount (a Vite hot update of Otro/its imports) stops the old
            //  House and builds a new one in the SAME page — but Socket_real's port re-dials forever unless close() is called, so the
            //   dead life kept its relay seat (Vingas: `family holds …_9700` after a dexie_safe.ts save).  House.stop runs on_hangup
            //    (and propagates down the sub-House tree), so close the port there.
            if (port?.close && !(w.c as any).port_hangup) { ;(w.c as any).port_hangup = 1; H.on_hangup?.(() => { try { ((w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any)?.close?.() } catch {} }) }
            // Announce our relay role on EVERY (re)connect, not just the first open: Socket_real now
            //  auto-reconnects, and a returning socket must re-`become` so the relay re-binds it to this
            //   role/addr. on_open fires immediately if already open, else on each (re)open. (Set-once
            //    role on the relay makes a repeat become with the same role a safe no-op.)
            if (port?.on_open) {
                port.on_open(() => { try { H.tlog(`🛰 ws SEND control:become role=${chrole}`); port.ws?.send(JSON.stringify({ control: 'become', role: chrole })) } catch { /* relay down — reconnect re-dials */ } })
                // Authenticated identity bind — beside `become`, both re-fire on every (re)connect. Where
                //  `become` binds our ?addr= role (unauthenticated — any socket could claim it), `hello`
                //   PROVES identity: a signed {control:hello,from,pub,ts} lets the relay bind prepubOf(pub)→
                //    this socket for the real key-holder, so a to:<pub> frame routes to a VERIFIED Id, not a
                //     self-asserted string. (relay.ts handleHello checks the self-sig + ts-freshness.)
                //  The cluster KEY lives consumer-side (Lies_cluster_idento → top-House stashed), read LIVE
                //   each open so an Id switch re-binds the new identity without a reload.
                //  No key ⇒ skip: the unsigned ?addr= path still carries (add-only); errors swallowed —
                //   relay down → reconnect re-dials, ?addr= meanwhile carries.
                // ⚑ THE HELLO MUST BE ACKNOWLEDGED, NOT MERELY SENT (2026-09-10 — "the lost identity bind").
                //  `become` above re-binds our ROLE synchronously on every reopen. This hello re-binds our
                //   IDENTITY — and it was fire-and-forget: it bails on a missing key, swallows everything in
                //    a bare `catch {}`, and NOTHING checked that `hello_ok` came back. Miss one and the tab
                //     talks OUT flawlessly (`Lies_ping` is addressed `to:'editor'`, a ROLE) while every
                //      `to:<our prepub>` frame is dropped at the relay FOR THE LIFE OF THE SOCKET. Out is a
                //       role, back is an identity; only the return leg can die, so nothing local notices.
                //  The owner saw it as `→EDITOR (silent 94s)` beside `⚠ DROPPED bridge→ pong → '<prepub>'
                //   ×60`, on a runner that was demonstrably alive and pinging the whole time. The badge goes
                //    silent because `sc.last` is refreshed ONLY by `Lies_pong_recv` — the very pongs being
                //     dropped. Repro + red/green proof: `scripts/relay-test.ts`.
                //  THE CURE IS A LATCH, not a timer: cleared on every (re)open, stamped when `hello_ok`
                //   lands, retried from the keepalive tick while it is unset. Idempotent by construction —
                //    it stops the moment the bind is acknowledged, and a keyless tab never starts.
                //  ⚠ Each attempt re-signs (the relay checks ts-freshness, so a replayed header is refused)
                //   and mints a FRESH seat dodge, so a retry cannot collide with a seat an earlier attempt
                //    actually won and get needlessly suffixed again.
                //  ⚠ And the retry is NOT silent. The bug was never the missed message — it was that
                //   nothing noticed. `catch {}` is what turned a one-RTT hiccup into a dead socket.
                // ⚠ THE EDITOR RIDES THE FROZEN SPINE (2026-09-11 — the 139-seat leak on staging).  This
                //  hook is fanned by Socket_real's `hello_ok` branch — which lives in gen/N/Tribunal.go,
                //   the spine only RUNNERS load (CREDULER_GHOSTS).  The editor's channel mounts
                //    pinned_stable/Tribunal.go (Lies_transport_up), and that copy was promoted
                //     2026-07-19 — no hello_ok branch at all, so the ack fell through to the generic
                //      control note, nothing fanned, the latch never stamped, and the retry below fired
                //       on EVERY keepalive tick for the life of the socket.  Reproduced on a headless
                //        editor against staging (hello_ok RECEIVED, then attempt 1, 2, 3…).  Any feature
                //         this file expects of Socket_real must ALSO be in pinned_stable/ — re-copy
                //          gen/N/{Peeroleum,Tribunal}.go there when the spine moves (Lies_transport_up).
                // Registered on the LIST, not the single `on_hello` slot — Swarm wants that hook too (it
                //  adopts the relay's granted addr) and installs its own only `if (!on_hello)`, so an
                //   assignment here would silently disable it the day these worlds merge. Own flag keeps
                //    it idempotent across a channel re-standup.
                // THE DOCINDEX PUSH (2026-09-17).  The dev server's digePlugin broadcasts control:'docindex'
                //  to editor|hacker sockets when a source file moved on disk (moved rows + server stamps).
                //   Registered on Tribunal's on_control_list (same fan-out shape as on_hello_list).  Handled
                //    OFF Atime here — the work is posted into the tick by Lies_docindex_heard.
                //     ⚠ Reaches only tabs riding the LIVE spine (gen/N/Tribunal.go): a hacker room today; the
                //      editor proper rides pinned_stable/ and hears it when that copy is next refreshed.
                if (!w.c.lies_control_hooked) {
                    w.c.lies_control_hooked = 1
                    ;((w.c as any).on_control_list ??= []).push((frame: any) => {
                        if (frame?.control === 'docindex') H.Lies_docindex_heard(w, frame)
                        else if (frame?.control === 'gen') H.Lies_gen_heard(w, frame)
                        else if (frame?.control === 'changed') H.Lies_changed_heard(w, frame)
                        else if (typeof frame?.control === 'string' && frame.control.startsWith('seat_')) H.Lies_seat_heard(w, frame)
                        else if (frame?.control === 'flock_ok' || frame?.control === 'flock_error') H.Lies_flock_heard(w, frame)
                        else if (frame?.control === 'watch_ok' && frame.refused?.length) console.warn(`👁 relay refused ${frame.refused.length} watch path(s):`, frame.refused.slice(0, 5).map((r: any) => `${r.path} (${r.why})`).join(', '))
                    })
                }
                if (!w.c.lies_hello_hooked) {
                    w.c.lies_hello_hooked = 1
                    ;((w.c as any).on_hello_list ??= []).push((frame: any) => {
                        if (frame?.nonce) w.c.relay_nonce = String(frame.nonce)   // the relay's challenge — our flock proof signs it
                        if (w.c.hello_tries) H.tlog(`🪪 hello_ok — identity bind recovered after ${w.c.hello_tries} retr${w.c.hello_tries === 1 ? 'y' : 'ies'}`)
                        w.c.hello_ok_at = Date.now()
                        delete w.c.hello_tries
                        // a seat ask that beat the hello is refused where the cluster is configured — ask again now, unless held
                        void H.Lies_flock_prove(w)   // vouch for this socket, then ask the seat (the relay gates it on the flock)
                    })
                }
                const send_hello = async (retry = false) => {
                    // THE SOCKET MUST BE OPEN, NOT MERELY CONNECTING.  `Lies_channel_live` (the retry's
                    //  gate) only asks whether the channel stood up and a carrier is wired — it says
                    //   NOTHING about readyState, so it reads true during the connect window. Without this
                    //    line the first retry fired mid-connect, threw `Still in CONNECTING state`, and
                    //     then raced the real on_open hello — two hellos, two seat dodges, one wasted.
                    //      (Measured on the first live reload after this fix landed; the retry log is what
                    //       showed it, which is the argument for not making the retry silent.)
                    //  readyState 1 = OPEN, compared numerically so this is safe wherever it is evaluated.
                    if ((port.ws as any)?.readyState !== 1) return
                    // ONE SOCKET (Carrier_join): when the station rides this same socket, ITS hello binds our identity here — a second
                    //  Lies hello would only add the dodge seat, and the station's arbiter hook would read that seat's ack as its own
                    //   door being refused.  Take the station's ack as ours (the fan in Tribunal stamps it), and vouch for the socket.
                    const door = port.door?.()
                    if (door && door !== w) {
                        if (port.hello_ok_at && !w.c.hello_ok_at) {
                            w.c.hello_ok_at = port.hello_ok_at
                            if (port.last_hello_ok?.nonce) w.c.relay_nonce = String(port.last_hello_ok.nonce)
                            void H.Lies_flock_prove(w)
                        }
                        return
                    }
                    const idento = H.Lies_cluster_idento(w)
                    if (!idento?.pub || !idento?.key) return
                    if (retry) {
                        w.c.hello_tries = Number(w.c.hello_tries ?? 0) + 1
                        H.tlog(`🪪↻ identity bind not acknowledged — re-sending hello (attempt ${w.c.hello_tries})`)
                        // Past a few attempts this is no longer a hiccup: ring the Relay Brink the same way
                        //  the identity-divergence gate does, because a tab that never binds looks perfectly
                        //   healthy from inside and only its INBOUND is dead — the whole point of this fix.
                        if (Number(w.c.hello_tries) === 3)
                            H.Lies_relay_note(w, `🪪↻ identity bind still unacknowledged after 3 tries — every to:<us> frame is being dropped at the relay; outbound looks fine`, true)
                    }
                    // FATAL invariant (Robustness_plan Organ 4/H5 — the loud gate the 9→2 collapse earns):
                    //  the prepub we HELLO-BIND under (prepubOf signing pub) MUST equal the prepub we
                    //   ADVERTISE / the editor keys grants + dispatch on (Lies_self).  With Lies_self now a
                    //    pure derivation of THIS same key they are equal by construction — so this never
                    //     fires in healthy code; it exists to catch a REGRESSION (a re-introduced identity
                    //      tier) at the exact seam, LOUDLY, instead of a silent black hole where every
                    //       to:<us> frame routes to a socket bound under a different prepub (the 20s stall,
                    //        "both runners ran it").  Deliberately NOT a hard throw — that would abort the
                    //         hello and strand us worse; instead we scream, ring the Relay Brink, and set a
                    //          flag Lies_advertise honours so we REFUSE to publish an address we can't
                    //           receive on.  Self-heals: an Id switch that re-aligns clears the flag.
                    const bound = prepubOf(idento.pub)
                    const advertised = (H as any).Lies_self?.(w)?.prepub
                    if (advertised && advertised !== bound) {
                        w.c.identity_diverged = true
                        console.error(`🪪🔥 IDENTITY DIVERGENCE: advertised ${advertised} ≠ hello-bound ${bound} — to:<us> frames misroute; refusing to advertise (Robustness_plan Organ 4/H5)`)
                        H.Lies_relay_note(w, `🪪🔥 identity divergence: advertised ${advertised} ≠ hello-bound ${bound} — a re-introduced identity tier? every to:<us> reply is being dropped`, true)
                    } else if (w.c.identity_diverged) {
                        delete w.c.identity_diverged   // re-aligned (e.g. an Id switch settled)
                    }
                    try {
                        const header = { control: 'hello', from: prepubOf(idento.pub), pub: idento.pub, ts: Date.now() }
                        const sign = await signHeader(header, idento.key)
                        // THE SEAT DODGE (2026-09-02, the two-socket self-collision — scripts/ceremony-addr-test.ts §D):
                        //  a no-`want` hello is granted the BARE prepub SEAT unconditionally (relay handleHello:
                        //   `let grant = addr`), so this role-channel socket was seating the tab's own soul name
                        //    FIRST — suffixing its own station off its own door (→ door-yield → rehome → 'foreign
                        //     want' → to:<soul> dead-ending unprocessed in w:Lies).  Want a throwaway numeric
                        //      suffix seat instead: the hello still BINDS the bare name (the courtesy bind `who`
                        //       presence and control-plane reach ride on — delivery is unchanged), but the SEAT —
                        //        the only thing arbitration fights over — becomes one no station will ever want.
                        //         `want` rides BESIDE the signed header (the signature stays over the 4 verified keys).
                        // ⚠ ONE SEAT PER SOCKET, NOT ONE PER HELLO (2026-09-11 — a live leak on staging).
                        //  This minted a FRESH random seat on every send.  With the hello RETRY below that
                        //   is one new `want` every keepalive tick, and `handleHello` binds each grant
                        //    additively — nothing releases a seat until the socket closes.  Measured on
                        //     staging: ONE editor socket holding ~95 seats in the relay's `locals`, still
                        //      climbing.  Unbounded growth in the routing map, no error anywhere.
                        //  The dodge only ever needed to be a name no station would want; it does not need
                        //   to be a new one each time.  Cache it on the socket's own latch, cleared on open.
                        if (!w.c.hello_want) { w.c.hello_want = header.from + '_9' + String(100 + Math.floor(Math.random() * 900)) }
                        const want = w.c.hello_want as string
                        // Stamped so the retry can leave a round trip before deciding this one was lost.
                        //  Without it the retry re-fires within milliseconds of the very first hello: on a
                        //   fresh load `last_ping` is unset, so the first keepalive tick runs immediately
                        //    after on_open and beats the ack home (measured 11ms, two hellos, two seats).
                        w.c.hello_sent_at = Date.now()
                        port.ws?.send(JSON.stringify({ ...header, sign, want }))
                        H.tlog(`🪪 ws SEND control:hello ${header.from} (seat dodge → _${want.slice(header.from.length + 1)})`)
                    } catch (e) {
                        // NOT swallowed any more — see the latch note above. A throw here leaves
                        //  hello_ok_at unset, so the keepalive keeps trying; saying so is what turns an
                        //   invisible dead socket into a visible retry.
                        H.tlog(`🪪☠ hello send failed (${String((e as any)?.message ?? e)}) — will retry on the keepalive tick`)
                    }
                }
                ;(w.c as any).lies_send_hello = send_hello
                port.on_open(async () => { delete w.c.hello_ok_at; delete w.c.hello_tries; delete w.c.hello_want; delete w.c.flock_tries; delete w.c.relay_nonce; await send_hello() })
                // THE WRITE SEAT (2026-10-27, LiesLang_todo §11) — a room with docks asks the relay for `seat:editor` on every
                //  (re)open.  The ask is the w's own %Seat particle, planted here from the role for now; a Ground could plant it
                //   instead (the room as advice, not a recipe that stamps a role).  See Lies_seat_heard.
                if (H.Lies_has_docks(w)) {
                    if (!w.o({ Seat: 'editor' })[0]) w.i({ Seat: 'editor', want: role === 'editor' ? 'take' : 'free' })
                    port.on_open(() => H.Lies_seat_ask(w))
                }
                // The moment the socket OPENS — first connect AND every reconnect — fire an immediate
                //  ping + (runner) advertise so the peer clears its "dialing ◌" face within one RTT
                //   instead of waiting out the 5s keepalive tick (ping) or the 15s beacon (advertise).
                //    Clear the throttles first: a reconnect's stale last_ping/last_advertise would gate
                //     the very re-announce the returning socket most needs to send.  Stamp socket_heard
                //      too — a fresh open IS the carrier working, so the stale-heard watchdog on the next
                //       keepalive tick doesn't mistake this brand-new socket for a DEAD one and re-dial it.
                //    NOT routed through Lies_keepalive: that would run the DEAD/SLUGGISH watchdog against
                //     the stale pre-drop `heard` and could spuriously tear the socket we just brought up.
                port.on_open(() => {
                    w.c.last_ping = 0; w.c.last_advertise = 0; w.c.socket_heard = Date.now()
                    try { H.Lies_ping(w); (H as any).Lies_advertise(w) } catch { /* next tick */ }
                })
            }
            ;(H as any).Tribunal_activate_websocket(w)

            // Inbound: the runner receives pushed source + become-Book commands; the editor
            //  receives results.
            // Liveness is a CARRIER fact, not a per-handler one: EVERY inbound consumer frame (not
            //  just a ping) proves the peer is alive, so route them all through `on`, which stamps
            //   last_heard (Lies_heard) before dispatching.  The watchdog then keys off "heard
            //    anything" — a think-quiesced peer still answering run_phase/etc. no longer reads dead.
            //     (Acks ride the carrier BELOW this consumer seam, so they're invisible here; catching
            //      those too is the pinned Peeroleum_deliver stamp — this is the non-pinned half, and
            //       the watchdog needs no further change when that lands, it already keys off last_heard.)
            const on = (type: string, fn: (cw: TheC, p: TheC, fr: any) => any) =>
                (H as any).Peeroleum_on(w, type, (cw: TheC, p: TheC, fr: any) => { H.Lies_heard(cw); return fn(cw, p, fr) })
            if (role === 'runner') {
                on('rungo',       (cw, _p, fr) => H.Lies_rungo_recv(cw, fr))
                on('become_book', (cw, _p, fr) => H.Lies_become_book_recv(cw, fr))
                on('ghost_ledger',(cw, _p, fr) => { H.Lies_ledger_recv(cw, fr); return true })   // editor→runner: the whole GhostLedger, replacing the runner's replica wholesale
                // runner_ask: an addr-less CLI (scripts/runner_ask.mjs) asks the LIVE runner to RUN a
                //  Book or EXAMINE state.  The reply is a {control:runner_ack,corr} frame the relay
                //   routes back by corr — NOT a Peeroleum envelope (the CLI is no peer), same as the
                //    editor's ghost_compile_ack.  Browser-side twin of become_book for real-time runs.
                on('runner_ask', (cw, _p, fr) => { void H.Lies_runner_ask_recv(cw, fr); return true })
                // remote Wormhole (method:remoteWormhole): the editor offers us a signed %Grant, and
                //  replies to our rw-ops.  We hold the grant + present it back (Funk/Grant.ts; LiesFunk).
                on('grant_offer',    (cw, _p, fr) => { void H.Lies_grant_offer_recv(cw, fr); return true })
                on('wormhole_reply', (cw, _p, fr) => { H.Lies_wormhole_reply_recv(cw, fr); return true })
            } else if (player) {
                // A diagnostic humdinger answers READ-ONLY introspection only — the SAME handler the
                //  runner uses, but WITHOUT become_book/rungo/ghost_ledger, so no wire frame can run a
                //   Book or mutate playback here. Lies_runner_ask_recv enforces the read-only op
                //    allowlist for a humdinger (refusing run/accept/release/retain/declare/reload) as the
                //     authority; the CLI-side PLAYER_OPS gate is only advisory.
                on('runner_ask', (cw, _p, fr) => { void H.Lies_runner_ask_recv(cw, fr); return true })
            } else {
                on('run_result', (cw, _p, fr) => H.Lies_run_result_recv(cw, fr))
                on('run_phase',  (cw, _p, fr) => H.Lies_run_phase_recv(cw, fr))
                // ghost_compile: a cluster peer (claude-cli editing a .g) hands the editor the dock-involved
                //  COMPILE job — {path, dige} for a .g that changed on disk. The editor force-loads the dock
                //   (displaying it: the compile reads the CodeMirror state, which only exists for a mounted
                //    dock), compiles, writes the .go, HMRs it to runners. Verify-in-handler (async), NOT in
                //     the sync inbox: the cluster sign rides the consumer payload, so the spine ferries it
                //      opaque and never needs to know about trust.
                on('ghost_compile', (cw, _p, fr) => { void H.Lies_ghost_compile_recv(cw, fr); return true })
                // advertise: a runner-on-the-grid (?I=) announcing itself — {from prepub, friendly,
                //  ready, book}. The editor keeps a %Runner roster keyed by prepub, one Runner Brink each.
                on('advertise', (cw, _p, fr) => { H.Lies_advertise_recv(cw, fr); return true })
                // remote Wormhole (method:remoteWormhole): a runner begs for disk access, then sends
                //  rw-ops carrying its %Grant; we verify the grant and serve from OUR own handle (LiesFunk).
                on('wormhole_beg', (cw, _p, fr) => { H.Lies_wormhole_beg_recv(cw, fr); return true })
                on('wormhole_req', (cw, _p, fr) => { void H.Lies_wormhole_req_recv(cw, fr); return true })
                // reactap: an addr-less CLI (scripts/reactap.mjs) asks THIS editor for a reactivity
                //  census.  Rides the runner_ask corr rails (the relay corr-remembers only
                //   ghost_compile + runner_ask asks) — the editor serves ONLY op:reactap; any other
                //    op landing here is misaddressed and swallowed (the CLI times out, as today).
                on('runner_ask', (cw, _p, fr) => {
                    if (fr?.ask?.op === 'reactap') void (H as any).Lies_reactap_recv(cw, fr)
                    return true
                })
            }
            // ping/pong heartbeat — both roles echo a ping and record a pong, so the real
            //  envelope path is provable (and shown by the badge), not just relay control.
            on('ping', (cw, _p, fr) => { H.Lies_pong(cw, fr);      return true })
            on('pong', (cw, _p, fr) => { H.Lies_pong_recv(cw, fr); return true })

            w.c.channel_up = true
            // INDEPENDENT keepalive timer — liveness must NOT ride the belief loop: a think-quiesced
            //  peer would stop pinging and the far watchdog would flap it (the LATENCY SWAMP / "44s to
            //   ack").  This setInterval ticks Lies_keepalive (watchdog + ping; .c+ws only, no snap-tree
            //    mutation, so safe off-think) on its own cadence; Lies_heartbeat still drives it in-think
            //     for the Aim Brink, and the 6s ping guard de-dups.  Set once (channel_up is guarded).
            if (typeof setInterval === 'function' && !w.c.keepalive_timer) {
                w.c.keepalive_timer = setInterval(() => { try { (H as any).Lies_keepalive(w) } catch { /* next tick */ } }, 5000)
            }
            // Page Lifecycle warmth (freeze/resume) rides the SAME once-per-channel lifetime as the keepalive
            //  timer above — a frozen tab's setInterval pauses, so these browser events are the wake/sleep edges.
            ;(H as any).Lies_lifecycle_hook(w)
            // a role is not an address (2026-09-10): the channel dials bare and `become`s its role; a player has no peer of its own
            H.tlog(`🔌 Lies channel up — become ${chrole}${chrole === 'player' ? '' : ` · talks to the ${peer}`}${(H as any).top_House?.()?.c?.one_socket ? ' · on the one socket' : ''}`)
        },

        // Lies_transport_up — put the transport ghosts on H so Lies_channel_up's
        //  `typeof Socket_real` guard can pass.  We include the spine + carriers'
        //   compiled .go DIRECTLY — no compile/Codebit/Ghostmeta chain — by enrolling
        //    each generated component in H/{watched:UIs}, exactly as a Pantheate include
        //     does.  Otro mounts it, its onMount eatfunc deposits Socket_real/
        //      Peeroleum_deliver/… onto every House.  Idempotent; browser + EDITOR only —
        //       the runner runs the LIVE spine (CREDULER_GHOSTS) so it tests current code, so
        //        this frozen copy is the editor's bootstrap alone.  Channel_up no-ops until the
        //         deposit lands, then opens the ws on a following tick.
        async Lies_transport_up(w: TheC) {
            const H = this as House
            const role = H.Lies_role(w)
            if (role !== 'editor' && role !== 'hacker') return   // the runner gets the live spine via CREDULER_GHOSTS
            // Reconcile the latch (mirrors Lies_channel_up, Robustness_plan Organ 1): transport_up gates
            //  the one-time enroll of the FROZEN spine that PROVIDES Socket_real.  If a remix strips that
            //   ghost, a stale transport_up would block the re-enroll that would bring it back — so clear
            //    the latch when the ghost has vanished and let the idempotent enroll (oa-guarded) re-run.
            if (w.c.transport_up && typeof (H as any).Socket_real !== 'function') delete w.c.transport_up
            if (w.c.transport_up) return
            if (typeof WebSocket === 'undefined') return               // not a browser
            w.c.transport_up = true

            // FROZEN channel transport — NOT gen/N/*.go.  The dev channel must not ride the very
            //  Peeroleum.go we're actively editing: importing gen/N/Peeroleum.go put it in the
            //   editor's module graph, so every compile HMR-reloaded the channel out from under
            //    itself (the "channel down / re-establishing" flap, and the settle stalls behind it).
            //   pinned_stable/*.go are a deliberate frozen copy of the working spine+carriers: the
            //    editor's channel rides this stable copy and never reloads.  The RUNNER dogfoods the
            //     LIVE spine (CREDULER_GHOSTS loads gen/N/*.go), so it tests current code; only the
            //      editor stays frozen, because it can't ride the spine it's actively editing.  To
            //       promote a new spine into the EDITOR's channel, re-copy gen/N/ → pinned_stable/ by
            //        hand (now: ghost-compile the spine .g so the editor writes gen/N/*.go, then cp).
            // A HACKER ROOM RIDES THE LIVE SPINE (2026-09-17).  The freeze exists because the EDITOR edits
            //  the spine and HMR would reload its own channel; a hacker room compiles nothing, so it can
            //   ride gen/N like a runner does — and it must, to hear what the frozen copy cannot yet (the
            //    on_control_list fan-out the docindex push rides).  The editor stays frozen as before.
            const spine = role === 'hacker' ? ['gen/N/Peeroleum.go', 'gen/N/Tribunal.go'] : ['pinned_stable/Peeroleum.go', 'pinned_stable/Tribunal.go']
            const uis = H.oai_enroll(H, { watched: 'UIs' })
            for (const gen of spine) {
                if (uis.oa({ UI: 'Pantheate-include', gen_path: gen })) continue   // already mounted
                const module = await import(/* @vite-ignore */ `../../lib/${gen}`)
                uis.oai({ UI: 'Pantheate-include', gen_path: gen }, { component: module.default })
            }
            H.main()   // wake a tick: channel_up re-runs once eatfunc has deposited Socket_real
        },

        // Lies_docindex_heard — the dev server says these docs moved on disk.  Two jobs:
        //  1. PRINT THE LADDER in ms, which is what the owner asked to see: our own write (known.at, when
        //     the row is ours) → the watcher's first event (event_at) → the index written (written_at) →
        //      heard here.  Each hop is a different subsystem (Chrome FSA · inotify/chokidar · the plugin ·
        //       the relay), so one line names the slow one.
        //  2. SYNC every OPEN doc that moved and is not our own write: defeat writeCarefully's luxury skip
        //     (known.at → 0) and ask Lang to re-issue its buffer through Lies_source_write, whose pull-
        //      before-push does the right thing with no new logic — pulls disk silently when the buffer is
        //       unedited, raises the surprise_read popover when it is, writes nothing otherwise.
        //  Nothing here touches a doc the tab has not opened: the roster (Atlas/Stemdex) reads the index
        //   Waft itself on its next refresh, and a push about a closed doc is not news.
        //#region seat — who WRITES, said once at the relay (LiesLang_todo §11 step 1, Editron.md §8.2 A)
        // The role says what a tab CAN be; the seat says what it IS right now.  One `seat:editor` per box, held at the relay
        //  (relay.ts handleSeat), on a socket — so a closed or half-open tab frees it with no timer of ours (the relay's
        //   ping round terminates a dead socket).  The state is the %Seat:editor particle on w:Lies:
        //    want:take|free  — the ask: `take` wrests it from a live holder (booting ?E= is a deliberate act), `free` waits
        //    held            — the relay granted it to us
        //    by:<who>        — someone else holds it (we asked and were refused, or it was wrested from us)
        //  A %Seat with neither held nor by is an ask the relay has not answered.  NO %Seat at all (a Book's inner Lies, a
        //   runner, a relay-less tab) means the relay never spoke: every gate then behaves exactly as it did before seats.
        Lies_seat_of(w: TheC): TheC | undefined {
            return w?.o?.({ Seat: 'editor' })[0] as TheC | undefined
        },
        // Lies_holds_seat — true|false once the relay has answered, undefined until it has (or if it never will).
        Lies_holds_seat(w: TheC): boolean | undefined {
            const seat = (this as House).Lies_seat_of(w)
            if (!seat) return undefined
            if (seat.sc.held) return true
            if (seat.sc.by || seat.sc.unproven) return false
            return undefined
        },
        // Lies_writer — the write gate.  The seat's answer when there is one, the old role equality when there is not.
        Lies_writer(w: TheC): boolean {
            const H = this as House
            return H.Lies_holds_seat(w) ?? H.Lies_role(w) === 'editor'
        },
        // Lies_seat_ask — send the %Seat's ask down the Lies socket.  `take` overrides the particle's own want (a typed
        //  save wrests).  Quiet no-op with no open socket: the next on_open asks again.
        Lies_seat_ask(w: TheC, take?: boolean, why?: string) {
            const H = this as House
            const seat = H.Lies_seat_of(w)
            if (!seat) return
            const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
            if ((port?.ws as any)?.readyState !== 1) return
            // `want:take` wrests ONCE, on the first ask of this life (the boot is the deliberate act) — a reconnect asks plain, or a
            //  socket blip would silently take the seat back from whoever typed since.
            const wrest = take ?? (seat.sc.want === 'take' && !w.c.seat_asked)
            w.c.seat_asked = 1
            const who = `${(typeof location !== 'undefined' && location.pathname.slice(1)) || H.name} ${H.Lies_role(w)}`   // 'BigWordland hacker', 'Otro editor'
            try { port.ws.send(JSON.stringify({ control: 'seat', want: 'editor', ...(wrest ? { take: 1 } : {}), who, ...(why ? { why } : {}) })) } catch { return }
            H.tlog(`✍ ws SEND control:seat want=editor${wrest ? ' take' : ''}${why ? ' — ' + why : ''}`)
        },
        // Lies_seat_heard — the relay's answer (seat_ok | seat_taken | seat_lost | seat_free), off Atime: posted into the tick.
        Lies_seat_heard(w: TheC, frame: any) {
            const H = this as House
            if (frame.seat && frame.seat !== 'editor') return
            if (frame.control === 'seat_error') {
                if (/hello first/.test(frame.reason)) return   // the ask beat our hello — the hello_ok hook asks again
                if (/not in the flock/.test(frame.reason)) {   // no flock key proven — the badge says so until one is
                    H.post_do(async () => { const seat = H.Lies_seat_of(w); if (seat && !seat.sc.unproven) { seat.sc.unproven = 1; delete seat.sc.held; seat.bump() } }, { see: 'seat_unproven' })
                }
                console.warn(`✍ seat ask refused by the relay — ${frame.reason}`); return
            }
            H.post_do(async () => {
                const seat = H.Lies_seat_of(w)
                if (!seat) return
                const was = H.Lies_holds_seat(w)
                if (frame.control === 'seat_ok') {
                    seat.sc.held = 1; delete seat.sc.by; delete seat.sc.unproven
                } else if (frame.control === 'seat_taken' || frame.control === 'seat_lost') {
                    delete seat.sc.held; seat.sc.by = String(frame.holder ?? frame.to ?? '?')
                } else if (frame.control === 'seat_free') {
                    H.Lies_seat_ask(w)
                    return
                } else return
                seat.bump()
                const now = H.Lies_holds_seat(w)
                if (now !== was) console.log(`✍ seat:editor ${now ? 'HELD — this tab writes' : `held by ${seat.sc.by} — this tab reads${frame.control === 'seat_lost' ? ' (wrested' + (frame.why ? ': ' + frame.why : '') + ')' : ''}`}`)
                H.Lies_relay_note(w, `✍ ${frame.control}${seat.sc.by ? ' → ' + seat.sc.by : ''}`, true)
                if (now) H.Lies_seat_pay_owed(w)
                H.i_elvisto(w, 'think')
            }, { see: 'seat_heard' })
        },
        // THE FLOCK PROOF (2026-10-28) — the seat answers only to a socket a CLUSTER_TRUSTED_PUBS key vouches for (relay
        //  handleFlock).  The tab keeps its own identity (its hello stays its face); the flock key is held BESIDE it and only
        //   ever signs one `flock` frame per hello — over the relay's challenge nonce (hello_ok), so it is good once, there.  The relay has the pubs, never the private keys, so the tab must hold
        //    one: read ONCE off the repo share (`.env.cluster-editor|claude`, beside the code) and kept in the top House's stash, so a
        //     later life without the share still proves.  A tab whose own identity IS a flock key (the trusted editor) proves by its hello alone.
        // Lies_flock_key — the flock key {pub, key}: re-read off the repo share when there is one (setup may have re-minted),
        //  else the stashed copy.  undefined ⇒ this tab can't prove (no repo share ever, or no key on disk is trusted).
        async Lies_flock_key(_w?: TheC): Promise<{ pub: string; key: string } | undefined> {
            const H = this as House
            const top = H.top_House()
            const trusted = browserTrustedPubs()
            const DL0 = top.o({ A: 'Wormhole' })[0]?.c.DL as any
            if (DL0 && H.Wormhole_is_repo() === undefined && !DL0.expanded) { try { await DL0.expand() } catch {} }   // hello can beat the first listing
            if (H.Wormhole_is_repo()) {
                // the tabs' own key (.env.cluster-flock, minted by cluster setup) — and ONLY it once it exists, so claude's CLI key
                //  stops being lent to browsers.  A checkout from before that setup falls back to the editor's role key, then claude's.
                const DL = top.o({ A: 'Wormhole' })[0]?.c.DL as any
                let has_flock = false
                for (const role of ['flock', 'editor', 'claude']) {
                    if (has_flock && role !== 'flock') break
                    let text = ''
                    try { text = await (await (await DL.handle.getFileHandle(`.env.cluster-${role}`)).getFile()).text() } catch { continue }
                    if (role === 'flock') { has_flock = true; top.c.flock_on_disk = text.match(/CLUSTER_IDENTO_FLOCK_PUB\s*=\s*([0-9a-f]{64})/)?.[1] ?? '' }
                    const env: Record<string, string> = {}
                    for (const ln of text.split('\n')) { const m = ln.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*?)\s*$/); if (m) env[m[1]] = m[2] }
                    const R = role.toUpperCase(), pub = env[`CLUSTER_IDENTO_${R}_PUB`], key = env[`CLUSTER_IDENTO_${R}_KEY`]
                    if (!pub || !key || !trusted.includes(pub)) {
                        if (role === 'flock' && pub && !top.c.flock_untrusted_said) { top.c.flock_untrusted_said = 1; console.warn(`🐑 .env.cluster-flock's pub ${prepubOf(pub)} is not in this page's baked trusted set — reload once the dev server has restarted`) }
                        continue
                    }
                    if (top.stashed && top.stashed.flock_idento?.pub !== pub) { top.stashed.flock_idento = { pub, key }; H.tlog(`🐑 flock key read off the repo share (.env.cluster-${role}, ${prepubOf(pub)}) — kept`) }
                    break
                }
            }
            const kept = top.stashed?.flock_idento
            // a stash kept from before .env.cluster-flock existed (claude's) is retired the moment the checkout has its own
            if (H.Wormhole_is_repo() && kept && top.c.flock_on_disk && kept.pub !== top.c.flock_on_disk) { delete top.stashed.flock_idento; return undefined }
            return kept?.pub && kept?.key && trusted.includes(kept.pub) ? { pub: kept.pub, key: kept.key } : undefined
        },
        // Lies_flock_prove — after hello_ok: vouch for this socket with the flock key, then ask the seat (on flock_ok).
        //  EVERY dev tab does it (a runner too: its socket is then a flock member for whatever the relay gates next); a tab
        //   whose share isn't the checkout and that never kept a key simply has nothing to prove with.
        //  Skipped where it can't matter: no trust configured, or our hello key is itself a flock key.
        async Lies_flock_prove(w: TheC) {
            const H = this as House
            const ask_seat = () => { if (H.Lies_seat_of(w) && !H.Lies_holds_seat(w)) H.Lies_seat_ask(w) }
            const trusted = browserTrustedPubs()
            const idento = H.Lies_cluster_idento(w)
            if (!trusted.length || !idento?.pub || trusted.includes(idento.pub)) return ask_seat()
            const fk = await H.Lies_flock_key(w)
            if (!fk) {
                // the relay refuses with "not in the flock" → %Seat,unproven → the badge.  The share may simply not be open
                //  yet at hello time (it restores async) — look again a few times before settling for the badge.
                const may_yet = H.Lies_seat_of(w) || H.Wormhole_is_repo() === undefined   // a music share will never grow a key
                if (may_yet && Number(w.c.flock_tries ?? 0) < 5) { w.c.flock_tries = Number(w.c.flock_tries ?? 0) + 1; setTimeout(() => void H.Lies_flock_prove(w), 4000) }
                return ask_seat()
            }
            const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
            if ((port?.ws as any)?.readyState !== 1) return
            const nonce = w.c.relay_nonce as string | undefined
            if (!nonce) return ask_seat()   // a relay older than the challenge — nothing to sign; the seat ask says where we stand
            const header = { control: 'flock', from: prepubOf(fk.pub), pub: fk.pub, of: prepubOf(idento.pub), nonce }
            try { port.ws.send(JSON.stringify({ ...header, sign: await signHeader(header, fk.key) })) } catch { return }
            H.tlog(`🐑 ws SEND control:flock ${header.of} vouched by ${header.from}`)
        },
        // Lies_flock_heard — the relay's answer, off Atime.  flock_ok ⇒ ask the seat now; flock_error ⇒ say why (the seat
        //  ask that follows is refused and marks %Seat,unproven).
        Lies_flock_heard(w: TheC, frame: any) {
            const H = this as House
            if (frame.control === 'flock_ok') { delete w.c.flock_tries; H.tlog(`🐑 flock proven — vouched by ${frame.by}`); if (H.Lies_seat_of(w) && !H.Lies_holds_seat(w)) H.Lies_seat_ask(w) }
            else { console.warn(`🐑 flock proof refused — ${frame.reason}`); if (H.Lies_seat_of(w)) H.Lies_seat_ask(w) }
        },
        // Lies_seat_owe — a write refused for want of the seat: remember it, and (for a typed save) wrest the seat.
        //  Paid by Lies_seat_pay_owed the moment the seat is held, so nothing a reader did is lost — only delayed.
        Lies_seat_owe(w: TheC, kind: 'waft' | 'source', path: string, it: any, take: boolean) {
            const H = this as House
            const owed = (w.c.seat_owed ??= new Map<string, any>()) as Map<string, any>
            const fresh = !owed.has(kind + ':' + path)
            owed.set(kind + ':' + path, { kind, path, it })
            if (fresh) console.log(`✍ ${kind} ${path} held back — seat:editor is ${H.Lies_seat_of(w)?.sc.by}'s${take ? '; wresting it' : ' (it saves when the seat comes here)'}`)
            if (take) H.Lies_seat_ask(w, true, `${kind} ${path}`)
        },
        Lies_seat_pay_owed(w: TheC) {
            const H = this as House
            const owed = w.c.seat_owed as Map<string, any> | undefined
            if (!owed?.size) return
            w.c.seat_owed = new Map()
            for (const { kind, path, it } of owed.values()) {
                if (kind === 'waft') H.Lies_waft_save(w, it)
                else H.i_elvisto(w, 'Lies_source_write', { path, text: it })
            }
            console.log(`✍ seat held — paid ${owed.size} held-back write(s)`)
        },
        //#endregion

        Lies_docindex_heard(w: TheC, frame: any) {
            const H = this as House
            const heard_at = Date.now()
            origin_navs_stale()   // source moved — an origin-read tree asks again on its next read
            const moved: { path: string, dige: string }[] = Array.isArray(frame?.moved) ? frame.moved : []
            const event_at = Number(frame?.event_at) || 0, written_at = Number(frame?.written_at) || 0
            // the receipt itself, synchronously — the ladder's wire hops need no tick to be read
            console.log(`⏱ docindex heard: ${frame.moved_n ?? moved.length} moved (${frame.why}) — inotify→index ${written_at - event_at}ms · index→heard ${heard_at - written_at}ms${moved.length ? ' · ' + moved.slice(0, 3).map((m) => m.path.split('/').pop()).join(' ') : ''}`)
            // URGENT: a push is an event, not ambient work — an idle room (a finished Book releases the
            //  clock) would otherwise sit on this until the next unrelated wake.
            H.post_do(async () => {
                const host = await H.LiesStore_req(w)
                let ours = 0, synced = 0, closed = 0
                const parts: string[] = []
                for (const m of moved) {
                    const good = host.o({ Good: 1, type: 'text/Doc', path: m.path })[0] as TheC | undefined
                    if (!good) { closed++; continue }
                    const known = good.o({ known: 1 })[0] as TheC | undefined
                    if (known && known.sc.dige === m.dige) {
                        // our own write coming back round — the one place write→inotify is measurable
                        ours++
                        const wrote_at = Number(known.sc.at) * 1000
                        if (wrote_at && event_at) parts.push(`${m.path.split('/').pop()} write→inotify ${event_at - wrote_at}ms`)
                        continue
                    }
                    if (known) known.sc.at = 0                         // no luxury skip: the next check reads disk
                    H.vaguely_ponder('Lang/Lang', 'Lang_disk_moved', { path: m.path })
                    synced++
                }
                console.log(`⏱ docindex synced — ${frame.docs != null ? `docs ${frame.docs}` : frame.why}${ours ? ` · ours ${ours}` : ''}${synced ? ` · syncing ${synced}` : ''}${closed ? ` · closed ${closed}` : ''}${parts.length ? ' · ' + parts.join(' · ') : ''}`)
            }, { see: 'docindex_heard' }, true)
        },

        // ── THE WATCH DESK, tab side (2026-09-17; server half in src/lib/server/watch.ts) ──
        //  Vite no longer watches wormhole/ (5k data files; inotify is budgeted per UID), and the docindex
        //   push only ever covered source docs.  So the tab says what it is fixated on: every %Good it holds
        //    under req:Store — Docs AND Wafts — goes to the relay as `{control:'watch', paths}` and the relay
        //     keeps one inotify watch per directory, pushing `{control:'changed', path, dige}` when one moves.
        //  Lies_watch_sync — the standing order.  Rides Lies_heartbeat (in-think, every beat): diff the
        //   current Good roster against what this SOCKET was last told, send only the delta, and start over
        //    on a new socket (interest dies with the socket at the relay, so a reconnect re-sends the lot).
        //     Cheap when nothing moved: one o() over the Goods and a string compare.
        Lies_watch_sync(w: TheC) {
            const H = this as House
            if (!H.Lies_channel_live(w)) return
            const ws = ((w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any)?.ws
            if (!ws || ws.readyState !== 1) return
            const store = w.o({ req: 'Store' })[0] as TheC | undefined
            if (!store) return
            const want = new Set<string>()
            for (const g of store.o({ Good: 1 }) as TheC[]) {
                const t = g.sc.type, p = g.sc.path as string | undefined
                if (p && (t === 'text/Doc' || t === 'text/Waft')) want.add(p)
            }
            const fresh = w.c.watch_ws !== ws                     // a new socket knows nothing of us
            const had: Set<string> = fresh ? new Set() : (w.c.watched as Set<string> | undefined) ?? new Set()
            const add: string[] = [], gone: string[] = []
            for (const p of want) if (!had.has(p)) add.push(p)
            for (const p of had) if (!want.has(p)) gone.push(p)
            if (!add.length && !gone.length) return
            try {
                if (add.length)  ws.send(JSON.stringify({ control: 'watch',   paths: add }))
                if (gone.length) ws.send(JSON.stringify({ control: 'unwatch', paths: gone }))
            } catch { return }                                    // relay down — the next beat re-tries on the next socket
            w.c.watch_ws = ws
            w.c.watched  = want
            console.log(`👁 watch ${fresh ? 'reset ' : ''}+${add.length}${gone.length ? ` -${gone.length}` : ''} → ${want.size} path(s) held`)
        },
        // Lies_changed_heard — the relay says one file we hold open moved on disk.  A DOC rides the
        //  docindex road exactly (same {path, dige} row: our own write comes back round as `ours`, a foreign
        //   edit pulls disk or parks a surprise_read through Lang_disk_moved).  A WAFT TAKES DISK
        //    (Lies_waft_retake, 2026-09-17 evening — Book:HohoRetake is the gate) unless a save of ours is
        //     pending (then the live tree is about to win the file anyway: kept, and the collision logged
        //      — `good.c.disk_moved` marks it) or the file VANISHED (noted only; not ours to re-create or to
        //       empty).  `known` on the Waft's Good (stamped by req_Store's write phase, widened 2026-09-17)
        //        tells our own save from someone else's.
        Lies_changed_heard(w: TheC, frame: any) {
            const H = this as House
            const path = String(frame?.path ?? '')
            if (!path) return
            const store = w.o({ req: 'Store' })[0] as TheC | undefined
            const good = store?.o({ Good: 1, path })[0] as TheC | undefined
            if (!good) return                                      // closed since we asked; the unwatch is on its way
            if (good.sc.type === 'text/Doc') {
                H.Lies_docindex_heard(w, { why: 'watch', moved: frame.gone ? [] : [{ path, dige: frame.dige }], moved_n: 1, event_at: frame.event_at, written_at: frame.event_at })
                return
            }
            const known = good.o({ known: 1 })[0] as TheC | undefined
            if (!frame.gone && known && known.sc.dige === frame.dige) {
                const wrote_at = Number(known.sc.at) * 1000
                console.log(`⏱ ${path.split('/').slice(-2).join('/')} — our own save back round${wrote_at && frame.event_at ? ` · write→inotify ${frame.event_at - wrote_at}ms` : ''}`)
                return
            }
            // URGENT post_do, as the docindex road: an event, not ambient work — and the retake mutates w
            H.post_do(async () => {
                const wpath = (good.sc.waft_path ?? path) as string
                const pending = !frame.gone && good.sc.waft_path && H.Lies_waft_save_pending(w, good.sc.waft_path as string)
                if (frame.gone || pending || !good.sc.waft_path) {
                    good.c.disk_moved = { dige: frame.gone ? null : frame.dige, at: Date.now(), pending: !!pending }   // runtime marker; a reader may act on it
                    console.log(`👁 Waft ${wpath} ${frame.gone ? 'VANISHED' : 'moved'} on disk under us${frame.gone ? '' : ` (dige ${frame.dige}${known ? ` ≠ ours ${known.sc.dige}` : ', no save of ours yet'})`} — live tree kept${pending ? ' (a save of ours is pending — it wins the file)' : ''}`)
                    return
                }
                H.Lies_waft_retake(w, good, frame.dige, `moved on disk (${frame.dige}${known ? ` ≠ ours ${known.sc.dige}` : ', no save of ours yet'})`)
            }, { see: 'waft_changed_heard' }, true)
        },

        // Lies_send_rungo — editor emit (from the compile-write path).  A **Rungo** is the
        //  authority to run: it carries a seq (the run-authority token — a fresh seq
        //   re-authorises a run even of unchanged code) and a list of ghost DEMANDS
        //    {path, dige} the runner must have live before it runs.  We never ship source —
        //     both origins share the disk and Vite HMR delivers the recompiled .go, so the
        //      runner acquires each demanded version locally (or reports failure).
        //   For now the compile-write path demands the single dock it just compiled; the
        //    demands LIST is the seam for a multi-ghost run (edit several, run once all land).
        Lies_send_rungo(w: TheC, sc: { path?: string, dige?: string, demands?: Array<{ path: string, dige: string }> }) {
            const H = this as House
            if (!H.Lies_is_editor(w)) return
            const pier = (w.o({ Peering: 1 })[0] as TheC | undefined)?.o({ Pier: 1 })[0] as TheC | undefined
            if (!pier || !H.Lies_channel_live(w)) return
            const demands = (sc.demands ?? (sc.path && sc.dige ? [{ path: sc.path, dige: sc.dige }] : []))
                .filter(d => d?.path && d?.dige)
            if (!demands.length) return
            // INDIVIDUATE: a rungo FIRES the run on whichever runner receives it (req_rungo → Lies_drive_run),
            //  and every runner shares /app + HMR, so a BROADCAST rungo makes ALL of them fire at once — the
            //   "Rungos going to both runners" bug.  Send to ONE runner (sticky: the one we're already running
            //    on; Lies_rungo_target), and BROADCAST only as a fallback when none is live (a lone pre-roster
            //     runner) — surfaced loudly so a broadcast is never silent.
            const to  = H.Lies_rungo_target(w)
            const lbl = demands.map(d => `${d.path}@${String(d.dige).slice(0, 8)}`).join(', ')
            if (to) {
                H.Lies_runner_pier(w, to)
                const seq = (H as any).Peeroleum_send_to(w, to, 'rungo', { demands })
                if (seq != null) { delete w.c.pending_rungo; H.tlog(`📤 rungo seq=${seq} → @${to.slice(0, 8)}: ${lbl}`); return }
            }
            // No live runner YET — the post-reconnect window: the channel is up but the just-arrived advertise
            //  hasn't been folded into the roster's last_heard (in-think) yet, so Lies_rungo_target sees nobody.
            //   HOLD the latest rungo and retry from Lies_drain_rungo (fires the instant the roster folds) —
            //    NEVER broadcast to an unpopulated roster, which sprays EVERY runner (the very both-ran-it bug).
            //     Latest supersedes; Lies_drain_rungo drops it after 60s if no runner ever appears.
            w.c.pending_rungo = { demands, at: Date.now() }
            H.tlog(`⏸ rungo held — no live runner yet: ${lbl}`)
        },

        // Lies_drain_rungo — re-attempt a HELD rungo (Lies_send_rungo parks it when no runner was live yet, e.g.
        //  the post-reconnect fold lag).  Driven from Lies_runner_roster (the instant an advertise folds in) and
        //   the heartbeat.  Individuates via Lies_rungo_target; NEVER broadcasts; drops after 60s with a surfaced
        //    note (genuinely no runner — better than a zombie firing late or a spray to all).
        Lies_drain_rungo(w: TheC) {
            const H = this as House
            if (!H.Lies_is_editor(w)) return
            const p = w.c.pending_rungo as { demands: Array<{ path: string, dige: string }>, at: number } | undefined
            if (!p) return
            const lbl = p.demands.map(d => `${d.path}@${String(d.dige).slice(0, 8)}`).join(', ')
            if (Date.now() - p.at > 60000) { delete w.c.pending_rungo; H.Lies_relay_note(w, `⚠ held rungo found no live runner in 60s — dropped (${lbl})`, true); return }
            const to = H.Lies_rungo_target(w)
            if (!to) return                       // still nobody live → keep holding
            H.Lies_runner_pier(w, to)
            const seq = (H as any).Peeroleum_send_to(w, to, 'rungo', { demands: p.demands })
            if (seq != null) { delete w.c.pending_rungo; H.tlog(`▶ drained held rungo seq=${seq} → @${to.slice(0, 8)}: ${lbl}`) }
        },

        // Lies_rungo_target — which ONE runner a rungo fires on.  A rungo is a re-run of what the editor is
        //  working on, so it must STICK to the runner already running it (else dispatch_target's free-first
        //   pick bounces the run between runners each recompile — A busy ⇒ next rungo lands on B).  Order:
        //    a live manual aim ▸ the sticky last target (set here + by become_book) ▸ a deterministic live
        //     runner (latest in the trusted directory).  undefined ⇒ no live runner → caller broadcasts.
        Lies_rungo_target(w: TheC): string | undefined {
            const H = this as House
            const now = Date.now()
            const roster = w.o({ Runner: 1 }) as TheC[]
            const live = (pub?: string) => { const r = roster.find(r => r.sc.Runner === pub); return !!r && Number(r.c.last_heard ?? 0) > 0 && now - Number(r.c.last_heard) < 45000 }
            const aim = w.c.aim_runner as string | undefined
            if (aim && live(aim)) return aim
            const sticky = w.c.rungo_runner as string | undefined
            if (sticky && live(sticky)) return sticky
            const cluster = w.o({ Waft: 'Cluster' })[0] as TheC | undefined
            const dirPubs = cluster
                ? (cluster.o({ HostedIdentity: 1 }) as TheC[]).filter(h => h.sc.role === 'runner').map(h => h.sc.HostedIdentity as string)
                : roster.map(r => r.sc.Runner as string)
            const livePubs = dirPubs.filter(live)
            const to = livePubs[livePubs.length - 1]   // latest in directory order — deterministic, so it sticks
            if (to) w.c.rungo_runner = to
            return to
        },

        // Lies_send_gen_write — ship a freshly-compiled .go straight down the editor's relay socket
        //  for Node to write to src/lib/<gen_path> (the relay has fs; the browser's File-System-Access
        //   write costs ~0.5s).  A raw control frame — NOT a Peeroleum envelope, NOT routed to the
        //    runner: the relay writes the file, Vite HMRs it to BOTH origins (shared /app), and the
        //     runner acquires the version that way.  Returns false (→ caller falls back to the local
        //      FSA write) when the socket isn't open.  Editor-only; other roles never compile-write.
        async Lies_send_gen_write(w: TheC, gen_path: string, body: string): Promise<boolean> {
            const H = this as House
            if (!H.Lies_is_editor(w)) return false
            const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
            const ws   = port?.ws as WebSocket | undefined
            if (!ws || ws.readyState !== WebSocket.OPEN) return false

            // Sign with the editor's cluster Idento so the relay's verify gate trusts this write
            //  (it is otherwise an RCE — any socket can gen_write code to disk). The signed unit is
            //   the header {control,path,from,body_hash}; body_hash is sha256 over the body string,
            //    so one sig pins exactly these bytes. Forward-compatible: when no key is configured we
            //     send unsigned and the relay warn-and-allows (current dev loop), so signing can land
            //      before CLUSTER_TRUSTED_PUBS is deployed without breaking anything.
            // FATAL when the cluster is enforced (trusted pubs configured) but this editor has no
            //  signing key: an unsigned gen_write is dropped by the relay, so silently falling back
            //   would hide a broken compile→disk loop. Error LOUDLY with the exact fix, don't send.
            const trusted = browserTrustedPubs()
            const idento  = H.Lies_cluster_idento(w)
            if (trusted.length && !idento) {
                const msg = `gen_write BLOCKED — cluster trust is enforced but this editor's identity isn't in the trusted set. Open the 🪪 Id action, make sure a ?I= identity is active, click "Set up cluster trust", then restart the dev server. (An unsigned gen_write is fatally rejected by the relay.)`
                H.tlog(`❌ ${msg}`)
                throw new Error(msg)
            }

            let frame: Record<string, unknown> = { control: 'gen_write', path: gen_path, body }
            if (idento) {
                try {
                    const body_hash = await sha256hex(body)
                    const header = { control: 'gen_write', path: gen_path, from: prepubOf(idento.pub), body_hash }
                    const sign   = await signHeader(header, idento.key)
                    frame = { ...header, body, sign }
                } catch (e) {
                    H.tlog(`⚠ gen_write sign failed (${String(e)}) — sending unsigned; relay rejects if enforcing`)
                }
            }
            try {
                ws.send(JSON.stringify(frame))
                H.tlog(`📤 gen_write → relay: ${gen_path} (${body.length}c)${frame.sign ? ' [signed]' : ' [UNSIGNED]'}`)
                return true
            } catch { return false }
        },

        // Lies_cluster_idento — this client's CLUSTER signing key {pub, key} (distinct from the page's
        //  main Peering Id), or undefined when none is provisioned (then gen_write goes unsigned — fine
        //   until the relay enforces). A BROWSER keeps it on the TOP House's Dexie-backed .stashed, set
        //    via the 🪪 Id hatch (paste a .env.cluster-<role>) — read live here, so it takes effect with
        //     no reload. A node client (runner/cli headless) instead reads its role key from the env.
        Lies_cluster_idento(w?: TheC): { pub: string; key: string } | undefined {
            const H = this as House
            // The ?I= active %Identity (Clustation) wins when present — the switchable, persisted
            //  cluster self. Falls through to the legacy single key (browser .stashed.cluster_idento
            //   via the 🪪 hatch, then a node role env) so an un-migrated editor/runner is unaffected.
            const active = (H as any).Clustation_active_identity?.(H)
            if (active?.pub && active?.key) return active
            const id = ((H.top_House?.() as House | undefined)?.stashed as any)?.cluster_idento
            if (id?.pub && id?.key) return { pub: id.pub, key: id.key }
            const role = browserRole() ?? H.Lies_role(w)
            const key  = role && typeof process !== 'undefined' ? loadRoleKey(role) : undefined
            const pub  = role && typeof process !== 'undefined'
                ? (process.env?.[`CLUSTER_IDENTO_${role.toUpperCase()}_PUB`]) : undefined
            return key && pub ? { pub, key } : undefined
        },

        // Lies_self — WHO WE ARE on the cluster: our prepub, the single answer claim_self / advertise /
        //  the relay hello all agree on BY CONSTRUCTION.  It is a PURE DERIVATION of the ONE signing key
        //   (Lies_cluster_idento — Clustation-active ?? .stashed ?? node env, in that precedence): the
        //    relay hello-binds our socket under prepubOf(signing pub) (Lies_channel_up), so deriving the
        //     advertise / grant-`for` / roster address from that SAME pub makes "advertised prepub" and
        //      "hello-bound prepub" identical — they cannot drift (Robustness_plan Organ 4, the 9→2
        //       collapse; retires the old Clustation_self ?? legacy two-tier fork that let H5 diverge at
        //        bootstrap).  undefined ⇒ no identity at all (a ?B= runner with no ?I and no env key).
        //   NOTE: prepub is the routing FACE; Clustation_self still owns the cosmetic nick (never routed on).
        Lies_self(w?: TheC): { prepub: string } | undefined {
            const H = this as House
            const idento = H.Lies_cluster_idento(w)
            return idento?.pub ? { prepub: prepubOf(idento.pub) } : undefined
        },

        // Lies_cluster_trust_status — the readout behind the IdHatch trust line + the setup gate.  The
        //  trusted set is the CODE-PUSH authority (relay gen_write + editor ghost_compile verify), keyed on
        //   FULL pubs.  `in_set` compares our active identity's pub against the BAKED browserTrustedPubs (what
        //    is loaded RIGHT NOW) — so it flips to true only after a dev-server restart re-bakes the file the
        //     setup wrote.  configured=false ⇒ trust not enforced at all (the relay warn-and-allows).
        Lies_cluster_trust_status(): { pub?: string; prepub?: string; in_set: boolean; configured: boolean } {
            const H = this as House
            const id = (H as any).Clustation_active_identity?.(H) as { pub: string } | undefined
            const trusted = browserTrustedPubs()
            return { pub: id?.pub, prepub: id?.pub ? prepubOf(id.pub) : undefined, in_set: !!id?.pub && trusted.includes(id.pub), configured: trusted.length > 0 }
        },

        // Lies_cluster_setup — the one-click cluster-trust bootstrap (IdHatch button).  Writes, via the
        //  editor's OWN Wormhole/FSA (the user's file access — NOT the relay gen_write gate, so an untrusted
        //   editor can still bootstrap itself), the two files the new model needs:
        //    • .env.cluster-pubs   — CLUSTER_TRUSTED_PUBS rebuilt to exactly {this editor, claude, tabs} (the code-push
        //       allowlist; runner/worker pubs are NOT here — %Grant governs their disk access).  EDITOR_URL kept.
        //    • .env.cluster-claude — the claude CLI's signing key, minted here if absent (reused if present, so a
        //       running CLI isn't rotated out).
        //    • .env.cluster-flock  — the dev tabs' flock key, likewise (Lies_flock_key reads it first).
        //   Reports the new set + any dropped stale pubs.  Ends by telling the human to RESTART the dev server
        //    (the relay reads CLUSTER_TRUSTED_PUBS at attach; Vite BAKES VITE_CLUSTER_TRUSTED_PUBS at build).
        async Lies_cluster_setup(): Promise<string> {
            const H  = this as House
            const id = (H as any).Clustation_active_identity?.(H) as { pub: string } | undefined
            if (!id?.pub) return '✗ no active identity — Set one (paste a key, or boot ?I=new) first.'
            const nav = H.top_House().o({ A: 'Wormhole' })[0]?.c.nav as any
            if (!nav?.write_file || !nav?.read_file) return '✗ no disk access — open the repo folder (the FaceSucker share gate) first.'
            try {
                const pubsText = (await nav.read_file('', '.env.cluster-pubs')) ?? ''
                const editorUrl = pubsText.match(/^\s*EDITOR_URL\s*=\s*(.+?)\s*$/m)?.[1] ?? 'http://172.17.0.1:9092'
                const had = (pubsText.match(/^\s*CLUSTER_TRUSTED_PUBS\s*=\s*(.*?)\s*$/m)?.[1] ?? '').split(',').map(s => s.trim()).filter(Boolean)
                // claude key: reuse the existing pub (don't rotate a live CLI), else mint one + write the secret.
                const claudeText = (await nav.read_file('', '.env.cluster-claude')) ?? ''
                let claudePub = claudeText.match(/CLUSTER_IDENTO_CLAUDE_PUB\s*=\s*([0-9a-f]{64})/)?.[1]
                let claudeMsg = `claude ${claudePub ? prepubOf(claudePub) + ' (kept)' : ''}`
                if (!claudePub) {
                    const k = await mintClusterKey()
                    claudePub = k.pub
                    await nav.write_file('', '.env.cluster-claude',
                        `# GENERATED by the editor cluster-setup — SECRET: the claude CLI signing key (addr ${prepubOf(k.pub)}). env_file into ONLY the claude service; never share.\n`
                        + `CLUSTER_IDENTO_CLAUDE_KEY=${k.key}\nCLUSTER_IDENTO_CLAUDE_PUB=${k.pub}\n`)
                    claudeMsg = `claude ${prepubOf(k.pub)} (minted → .env.cluster-claude)`
                }
                // the TABS' flock key (2026-10-28): what a dev tab reads off the repo share to vouch for its socket (Lies_flock_key),
                //  so claude's CLI key stops being lent to browsers.  Reused if present, like claude's.
                const flockText = (await nav.read_file('', '.env.cluster-flock')) ?? ''
                let flockPub = flockText.match(/CLUSTER_IDENTO_FLOCK_PUB\s*=\s*([0-9a-f]{64})/)?.[1]
                let flockMsg = `tabs ${flockPub ? prepubOf(flockPub) + ' (kept)' : ''}`
                if (!flockPub) {
                    const k = await mintClusterKey()
                    flockPub = k.pub
                    await nav.write_file('', '.env.cluster-flock',
                        `# GENERATED by the editor cluster-setup — SECRET: the dev tabs' flock key (addr ${prepubOf(k.pub)}). A tab whose share IS this repo reads it once to prove its socket to the relay. Never env_file it into a container.\n`
                        + `CLUSTER_IDENTO_FLOCK_KEY=${k.key}\nCLUSTER_IDENTO_FLOCK_PUB=${k.pub}\n`)
                    flockMsg = `tabs ${prepubOf(k.pub)} (minted → .env.cluster-flock)`
                }
                // the code-push allowlist: exactly {this editor, claude, the tabs' flock}.  Report stale pubs dropped (the old
                //  per-role editor/runner keys) so a curated set (a second signer) can be re-added on purpose.
                const keep = [id.pub, claudePub, flockPub]
                const dropped = had.filter(p => !keep.includes(p)).map(prepubOf)
                await nav.write_file('', '.env.cluster-pubs',
                    `# GENERATED by the editor cluster-setup — PUBLIC: the code-push trust flock + editor URL. Distribute everywhere.\n`
                    + `CLUSTER_TRUSTED_PUBS=${keep.join(',')}\nEDITOR_URL=${editorUrl}\n`)
                return `✓ trusted set = this editor ${prepubOf(id.pub)} + ${claudeMsg} + ${flockMsg}.`
                    + (dropped.length ? ` Dropped stale: ${dropped.join(', ')}.` : '')
                    + ` RESTART the dev server (relay reload + Vite re-bake) to load it.`
            } catch (e) {
                return `✗ cluster-setup failed: ${String((e as Error)?.message ?? e)}`
            }
        },

        // Lies_send_ghost_compile — hand the cluster the dock-involved compile job for a .g (the in-app
        //  twin of scripts/ghost_compile.ts; uncalled today, kept as the wired in-app send site). The
        //   signed unit is a self-contained {type,from,path,dige} in the CONSUMER PAYLOAD (not the spine
        //    header), so verification is independent of the transport — the spine just ferries it.
        //     Editor↔runner only (both Ud-handshaken); a non-peer signer (claude-cli) reaches the editor
        //      once the spine accepts cluster-trusted frames pre-Ud (the recv-window trust accept — TODO).
        async Lies_send_ghost_compile(w: TheC, path: string): Promise<boolean> {
            const H = this as House
            const idento = H.Lies_cluster_idento(w)
            if (!idento) { H.tlog(`⚠ ghost_compile ${path} — no cluster idento, not sending`); return false }
            const dige   = H.LiesStore_good_of(w, 'text/Doc', path)?.o({ known: 1 })[0]?.sc.dige as string | undefined
            const signed = { type: 'ghost_compile', from: prepubOf(idento.pub), path, dige }
            const sign   = await signHeader(signed, idento.key)
            // FAN OUT addressed to every roster runner (roles-divide/addresses-deliver): a recompile is
            //  for ALL runners, but the consumer role-broadcast delivers to ONE relay slot — with two
            //   runners the other silently keeps running STALE gen (a red run blamed on the test, the
            //    cross-wire family).  The roster knows every runner's prepub; send to EACH (a dead row's
            //     frames just book on its Pier until the reaper culls).  Broadcast only when the roster
            //      is empty — the lone identity-less runner that never advertised.
            const rows = (w.o({ Runner: 1 }) as TheC[]).map(r => String(r.sc.Runner)).filter(p => /^[0-9a-f]{16}$/.test(p))
            if (rows.length) {
                for (const p of rows) if ((H as any).Lies_runner_pier(w, p)) (H as any).Peeroleum_send_to(w, p, 'ghost_compile', { dock: signed, sign })
                H.tlog(`📤 ghost_compile → ${path} @ ${dige ?? '?'} [signed ${prepubOf(idento.pub)}] → ${rows.length} runner${rows.length > 1 ? 's' : ''}`)
            } else {
                ;(H as any).Peeroleum_send_consumer(w, 'ghost_compile', { dock: signed, sign })
                H.tlog(`📤 ghost_compile → ${path} @ ${dige ?? '?'} [signed ${prepubOf(idento.pub)}] (broadcast — no roster)`)
            }
            return true
        },

        // Lies_ghost_compile_recv — verify the payload signature against the trusted flock, then TAKE the
        //  dock-involved compile job for that .g as a BACKGROUND compile (force_compile).  It furnishes the
        //   dock and compiles it off the fresh disk text (e_Lang_dock_content → Lang_compile_source_state →
        //    Lang_compile_dock), landing the .go on disk + HMRing to runners, WITHOUT taking the active seat
        //     or mounting CodeMirror.  The old path forced the dock active so a CodeMirror state would mount
        //      and the compile could read it — but the compile reads disk text, not the live editor, so that
        //       was vestigial focus-theft: it switched the human's open dock|Interest for nothing.  An
        //        already-loaded dock is re-read from disk (delete content) so the changed .g lands, not the
        //         stale session copy.  Lies_provide_dock warms the %Good and routes it whether open or closed.
        //   Async (ed verify is a Promise) but fired un-awaited from the sync inbox handler, so the §7.3
        //    serial lock is never held across the await. Untrusted/unsigned → dropped, logged.
        //   TODO (merge UI): when the editor holds UNSAVED edits to the SAME dock (its buffer diverged from
        //    %Good) AND that dock is the active one, the disk-text reseat can clobber them.  The integrate-or-
        //     revert popover should mediate — raise a %surprise_read (mine = buffer, theirs = incoming disk)
        //      and let the existing SurprisePopover keep-mine/take-theirs flow resolve it, as
        //       req_LiesStore_writeCarefully does on the write leg.  (Narrowed by backgrounding: a compile of
        //        a dock the human is NOT editing no longer reseats anything — only same-active-dock collides.)
        async Lies_ghost_compile_recv(w: TheC, frame: any): Promise<void> {
            const H = this as House
            const dock = frame?.dock
            const sign = frame?.sign
            if (!dock?.path || typeof sign !== 'string') { H.tlog(`🚫 ghost_compile DROPPED — malformed`); return }
            const signer = await verifyHeader({ ...dock, sign }, browserTrustedPubs())
            if (!signer) { H.tlog(`🚫 ghost_compile DROPPED — untrusted/unsigned ${dock.path}`); return }
            const good = H.LiesStore_good_of(w, 'text/Doc', dock.path)
            if (good) delete good.c.content                    // force a fresh disk read of the changed .g
            await H.Lies_provide_dock(w, dock.path, { force_compile: true })
            H.tlog(`🔄 ghost_compile ${dock.path} @ ${dock.dige ?? '?'} from ${prepubOf(signer)} — forced into editor + compiling`)
            H.Lies_relay_note(w, `🔄 compiling ${dock.path.split('/').pop()} @ ${String(dock.dige ?? '?').slice(0, 8)}`, true)
            // pop a live %Errand at the Brink — settled to ok|failed by Lies_ghost_compile_ack when the
            //  .go lands or the compile errors (this mint covers an older CLI with no corr → no ack).
            ;(H as any).Upkeep_errand(`compile:${dock.path}`, { kind: 'compile', label: dock.path.split('/').pop(), phase: 'running', dige: dock.dige })
            // The verdict-reply (#2): tell the asking CLI we took the job (started), and remember its
            //  corr keyed by path so the async compile's done|error can be reported back to it when it
            //   settles (Lang_drain_compile_settles).  No corr (an older CLI) ⇒ no ack, just the compile.
            const corr = (frame.corr ?? frame.header?.corr) as string | undefined
            if (corr) {
                // gc_acks lives on the HOUSE, not w:Lies: the done/error hook runs in
                //  Lang_drain_compile_settles on w:Lang — a DIFFERENT w — so only H.c bridges the two
                //   ghosts.  Stash the channel w (this w:Lies, which holds the transport socket) so the
                //    reply rides down it no matter which w observes the completion.
                const acks = (H.c.gc_acks = (H.c.gc_acks as Record<string, { corr: string, dige?: string, at: number, w: TheC }>) || {})
                acks[dock.path] = { corr, dige: dock.dige, at: Date.now(), w }
                H.Lies_ghost_compile_ack(w, corr, 'started', { path: dock.path })
            }
        },
        // Lies_ghost_compile_ack — the editor's verdict-reply for a ghost_compile, a raw control frame
        //  straight down the relay socket (like gen_write — NOT a Peeroleum envelope: the CLI is no
        //   peer).  The relay routes it back to the asking socket by corr.  phases: started (took it) ·
        //    done{dige} (the .go landed) · error{errors} (compile failed) — the only POSITIVE proof of
        //     a live editor, vs the CLI's dige-poll/timeout guesses.  Best-effort: no socket ⇒ the CLI
        //      still settles on its poll or timeout.
        Lies_ghost_compile_ack(w: TheC, corr: string, phase: 'started' | 'done' | 'error', extra?: { path?: string, dige?: string, errors?: string[] }) {
            const H = this as House
            // mirror the compile job to the Brink as an %Upkeep Errand — started/done/error map to
            //  running/ok/failed.  Above the ws gate so the Brink updates even when the reply can't send.
            if (extra?.path) (H as any).Upkeep_errand(`compile:${extra.path}`, {
                kind: 'compile', label: extra.path.split('/').pop(),
                phase: phase === 'done' ? 'ok' : phase === 'error' ? 'failed' : 'running',
                ...(extra.dige ? { dige: extra.dige } : {}), errors: extra.errors?.length ?? 0,
            })
            const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
            const ws   = port?.ws as WebSocket | undefined
            if (!ws || ws.readyState !== WebSocket.OPEN) return
            try { ws.send(JSON.stringify({ control: 'ghost_compile_ack', corr, phase, ...extra })) } catch { /* CLI falls back to poll/timeout */ }
        },

        //#endregion
        //#region acquire & result — runner receives, acquires Ghostmeta, runs, reports
        // Lies_rungo_recv — runner receives a Rungo: the authority (seq) to run once a set of
        //  ghost DEMANDS are live here.  Keyed by seq — each Rungo is its own authority; a higher
        //   seq SUPERSEDES any still-waiting lower-seq Rungo (the editor moved on).  A Rungo can
        //    BEAT the code (HMR re-runs the .go a beat after the editor's write, so Ghostmeta still
        //     reads the old dige), so we PARK it in %req:rungo,seq and let req_rungo re-check each
        //      pump, firing the instant every demanded Ghostmeta matches.
        async Lies_rungo_recv(w: TheC, frame: any): Promise<boolean> {
            const H   = this as House
            const seq = frame?.header?.seq as number | undefined
            // demands: the new shape; fall back to the single {path, ghost_version} form.
            let demands = (Array.isArray(frame?.demands) ? frame.demands
                : (frame?.path && frame?.ghost_version ? [{ path: frame.path, dige: frame.ghost_version }] : []))
                .filter((d: any) => d?.path && d?.dige) as Array<{ path: string, dige: string }>
            if (seq == null || !demands.length) return false
            // REFUSE a rungo for code this runner doesn't hold (2026-11-04): a rungo re-runs the Book this runner stands, so a
            //  demand for a ghost it never loaded (outside its Spine and the Book's Stands) can only time out — and the editor
            //   compiling Ra.g, then Peeroleum.g, wedged the runner on exactly that.  Refused, nothing tried, said by name.
            const absent = demands.filter(d => H.Lies_ghost_get(d.path) === undefined)
            if (absent.length === demands.length) {
                const why = `${absent.map(d => d.path).join(', ')} not loaded on this runner — nothing here runs it`
                H.Lies_book_refuse(w, demands[0].path, why)
                H.tlog(`⌛ rungo seq=${seq} refused — ${why}`)
                return false
            }
            if (absent.length) H.tlog(`📥 rungo seq=${seq}: not waiting on ${absent.map(d => d.path).join(', ')} (not loaded here)`)
            demands = demands.filter(d => !absent.includes(d))
            // Clear spent Rungos so they don't accumulate (each seq is one-shot, not permanent):
            //  a finished one (already fired/failed) is dropped; a still-waiting lower-seq one is
            //   superseded — the editor has moved past it — then dropped.
            for (const old of w.o({ req: 'rungo' }) as TheC[]) {
                if (old.c.trickle_timer) { clearTimeout(old.c.trickle_timer as any); old.c.trickle_timer = undefined }
                if (old.sc.finished) { w.drop(old); continue }
                if ((old.sc.rungo as number) < seq) {
                    H.tlog(`📥 rungo seq=${seq} supersedes still-waiting seq=${old.sc.rungo}`)
                    ;(old.c.up as TheC).finish(old)
                    w.drop(old)
                }
            }
            const req = await w.oai({ req: 'rungo', rungo: seq }) as TheC
            req.c.demands     = demands
            req.c.await_since = Date.now()
            req.c.last_sig    = undefined
            H.tlog(`📥 rungo seq=${seq} recv: ${demands.map(d => `${d.path}@${String(d.dige).slice(0, 8)}`).join(', ')}`)
            H.Lies_runner_phase(w, 'rungo_ack', { seq })   // blip the editor: authority received
            H.i_elvisto(w, 'think')   // wake a tick so w.do() pumps the rungo now, not next gesture
            return true
        },

        // Lies_ghost_get — the GET half of the runner's acquire pair: the live source_dige of a
        //  ghost's compiled code, or undefined if it isn't loaded.  A compiled .g bakes
        //   Ghostmeta_<name>(), which ghostsHaunt deposits on every House — so this answers "is
        //    path's code on me, and at what version".  The runner never compiles; it acquires what
        //     the editor shipped.  req_rungo compares this to a demanded dige (currency); the
        //      Creduler checks it for presence (loaded at all) and rides it onto the GhostInclude
        //       ledger.  Pairs with the SET half Lies_ghost_set.
        Lies_ghost_get(path: string): string | undefined {
            const H = this as House
            return (H as any)[H.Lang_ghostmeta_name(path)]?.() as string | undefined
        },

        // Lies_ledger_pins — the editor's RECOMPILED set as {name:path, dige:ghost_dige}, read off the
        //  req:Codebit children of req:Cortex.  This is the DRIFT SURFACE a Book run is version-gated on:
        //   only docks the editor compiled this session can differ from what a runner loaded — an
        //    un-recompiled ghost is byte-identical committed-disk on both sides, so it's deliberately
        //     absent here (an unedited editor pins nothing → nothing to gate).  Pins carry the editor's
        //      SHIPPED ghost_dige (== a runner's Lies_ghost_get once it loads that gen); the editor's own
        //       Lies_ghost_get is stale (pinned_stable), so pins MUST come from the Codebit, never from it.
        Lies_ledger_pins(w: TheC): { name: string, dige: string }[] {
            const cortex = w.o({ req: 'Cortex' })[0] as TheC | undefined
            if (!cortex) return []
            return (cortex.o({ req: 'Codebit' }) as TheC[])
                .filter(cb => cb.sc.path && cb.sc.ghost_dige)
                .map(cb => ({ name: cb.sc.path as string, dige: cb.sc.ghost_dige as string }))
        },

        // Lies_ledger_head — the ONE version token for the editor's current recompiled set: an aggregate
        //  dige over Lies_ledger_pins.  become_book stamps this (with the pins) so a runner can want|have
        //   it; pure fn of the pins, so editor + runner agree the instant every pinned gen is loaded.
        Lies_ledger_head(w: TheC): string {
            const H = this as House
            return ghost_ledger_of(H.Lies_ledger_pins(w)).dige
        },

        // Lies_ledger_check — the RUNNER's want|have over an inbound pin set: each pinned dock's LIVE
        //  version (Lies_ghost_get) must equal the editor's shipped dige.  Returns the UNMET pins (empty
        //   = all met = safe to run).  A pin never loaded reads undefined ≠ dige → unmet, so the gate
        //    HOLDS until the gen lands (or times out) — never a silent stale run.
        Lies_ledger_check(pins: { name: string, dige: string }[]): { name: string, dige: string, live?: string }[] {
            const H = this as House
            return (pins ?? []).map(p => ({ ...p, live: H.Lies_ghost_get(p.name) }))
                               .filter(p => p.live !== p.dige)
        },

        // Lies_ledger_broadcast — editor push: ship the WHOLE current GhostLedger export (w.c.ledger_export,
        //  refreshed on each mint by credufunk_ledger) to every live runner, wholesale — never a delta.  A
        //   per-runner head-guard (r.c.ledger_pushed) skips a runner already holding this head, so calling it
        //    every roster tick is cheap; a freshly-live runner (guard undefined) catches up right here.
        Lies_ledger_broadcast(w: TheC) {
            const H = this as House
            if (!H.Lies_is_editor(w)) return
            const exp = (w.c as any).ledger_export as { head?: string } | undefined
            if (!exp?.head) return
            for (const r of w.o({ Runner: 1 }) as TheC[]) {
                const pub = String(r.sc.Runner)
                if (!/^[0-9a-f]{16}$/.test(pub)) continue
                if (r.c.ledger_pushed === exp.head) continue        // already holds this head
                if (!(H as any).Lies_runner_pier(w, pub)) continue
                ;(H as any).Peeroleum_send_to(w, pub, 'ghost_ledger', exp)
                r.c.ledger_pushed = exp.head
            }
        },

        // Lies_ledger_recv — runner side: REPLACE the whole ledger replica with the pushed export.  Wholesale
        //  (the editor never sends increments), so a plain assign is correct — no merge.  The replica's head
        //   version supplies pins for a runner_ask-initiated run (which carries none of its own), so even a
        //    bare CLI run self-checks its live ghosts against the editor's head — the no-VNC staleness surface.
        Lies_ledger_recv(w: TheC, frame: any) {
            const H = this as House
            if (!frame?.head) return
            ;(w.c as any).ledger_replica = { head: frame.head as string, versions: (frame.versions ?? []) as any[] }
            H.tlog(`📥 ghost_ledger recv: head=${String(frame.head).slice(0, 12)} (${(frame.versions ?? []).length} ver)`)
        },

        // Lies_ghost_set — the SET half: enrol a dock's gen .go in watched:UIs so Otro mounts it
        //  and its onMount eatfunc deposits the ghost's methods + Ghostmeta (which Lies_ghost_get
        //   then reads back).  Mirrors Lies_transport_up (same enrol for the frozen transport).
        //    "Assume compiled" still needs "assume loaded" — this is the loaded part.  Browser-tab
        //     only for now: a UIless run renders nothing, so onMount never fires (Everything_todo).
        async Lies_ghost_set(path: string) {
            const H   = this as House
            const gen = H.Lies_gen_path(path)
            if (!gen) return
            const uis = H.oai_enroll(H, { watched: 'UIs' })
            if (uis.oa({ UI: 'Pantheate-include', gen_path: gen })) return   // already enrolled
            const module = await import(/* @vite-ignore */ `../../lib/${gen}`)
            uis.oai({ UI: 'Pantheate-include', gen_path: gen }, { component: module.default })
        },

        // ── THE INCLUDE DOOR ──────────────────────────────────────────────────────────────────
        //  Lies_ghost_set does not LOAD a ghost.  It enrols the generated module in `watched:UIs`
        //   and relies on somebody RENDERING it — the module's onMount eatfunc is what deposits the
        //    methods.  So in this machine **the mount is the load**, and existence hangs off the same
        //     switch as visibility.  Three separate-looking frailties of the L ghosts are that one
        //      fact: a reload drops them, a room that filters UIs kills them, a humdinger refuses
        //       them.  A ghost you can only have by drawing it is a ghost no room can quietly keep.
        //
        //  Lies_ghost_include is the other door: import the module and mount it into a DETACHED node.
        //   onMount fires, the eatfunc deposits, nothing is drawn, and no room has to cooperate.
        //    (Proven headless by `scripts/SectResolve.spec.ts`, which loads Lagoon exactly this way.)
        //
        //  AND IT LEAVES A MARK.  The reason this was invisible for a day is that the only evidence a
        //   ghost had loaded was a console line — the one thing you cannot see from anywhere else.  So
        //    every attempt stamps the SAME `%GhostInclude:<gen>` shelf the Creduler already keeps for
        //     the spine (LiesLies ~:1054), and the spine and the hand-loaded land now read off one
        //      list.  `stood` carries the OUTCOME, not a flag: `stood:yes`, or the reason it didn't.
        //       One key, always overwritten, so a retry can never leave a stale complaint behind it —
        //        and `dige` lands beside it once the methods are actually live, which is the only
        //         proof that matters (an ack can lie; a dige is the version you are running).
        Lies_include_shelf(): TheC {
            const top = (this as House).top_House()
            return top.o({ A: 'Lies' })[0]?.o({ w: 'Lies' })[0] ?? top
        },

        // one line of sc: no commas (the peel parser splits on them), no newlines, bounded
        Lies_include_why(e: any): string {
            return String(e?.message ?? e ?? 'unknown').replace(/[\n,]+/g, ' ').slice(0, 120)
        },

        //  { aside: 1 } loads it KEPT ASIDE (Housing.ghost_aside): the .go's onMount gets a stand-in H whose eatfunc only
        //   keeps the version, so no House gets its methods — an A holding it runs it through TheA_as
        //    (spec/AtheoryStory_todo.md §1 "One tab").  Not hot-swapped by Creduler_reswap (that sweeps the spine only).
        //  { flavour: 'electrode' } loads the MEASURING build (src/lib/gen-electrode/, scripts/flavour_electrode.mjs) over the plain one —
        //   eatfunc's last-wins, as --swap does — and its shelf row is its own (`GhostInclude:gen-electrode/…,flavour`), since a flavour
        //    keeps its source's Ghostmeta dige.  Ground/Hacky/<Name> asks for it (ground.ts ground_include; spec/Electrode_todo.md §0).
        async Lies_ghost_include(path: string, opts?: { aside?: any, flavour?: string }): Promise<boolean> {
            const H     = this as House
            const shelf = H.Lies_include_shelf()
            const plain = H.Lies_gen_path(path)
            const gen   = plain && opts?.flavour ? ground_flavour_gen(path, opts.flavour) : plain
            if (!gen) {
                shelf.oai({ GhostInclude: path }, { stood: 'no gen path' })
                return false
            }
            const aside = { ...(opts?.aside ? { aside: 1 } : {}), ...(opts?.flavour ? { flavour: opts.flavour } : {}) }
            const row = shelf.oai({ GhostInclude: gen })
            try {
                const module = await import(/* @vite-ignore */ `../../lib/${gen}`)
                // detached on purpose — the mount is the load, so we pay the mount and skip the draw
                const host = opts?.aside ? { eatfunc: (hash: Record<string, Function>) => H.ghost_aside(hash) } : H
                mount(module.default, { target: document.createElement('div'), props: { H: host } })
                const dige = opts?.aside ? H.top_House().ghost_aside_dige[H.Lang_ghostmeta_name(path)] : H.Lies_ghost_get(path)
                shelf.oai({ GhostInclude: gen }, dige ? { stood: 'yes', ...aside, dige } : { stood: 'yes', ...aside })
                return true
            } catch (e) {
                shelf.oai({ GhostInclude: gen }, { stood: H.Lies_include_why(e) })
                H.tlog(`🚪 ghost_include ${path} — ${row.sc.stood}`)
                return false
            }
        },

        // Creduler_ghosts — what the Creduler loads.  On a Ground page (?G=, AtheoryNexus_todo §0.0 E slice 3) it is the Ground's
        //  hand-kept Spine: rows — Grounds by name, closed over what they stand on, Core first — so the "what code is live" ledger
        //   is the Ground's, said on A:Runner as %TheACode:Ground/<Name>,dige (Ground.g Runner).  Undefined while the page has not
        //    read its Ground yet (Auto auto_ground writes %Page): the Creduler holds, pending, until it has.  Elsewhere (/, Big*land,
        //     ?B=) it is CREDULER_GHOSTS, until those pages stand on Grounds too.
        Creduler_ghosts(): string[] | undefined {
            const H = (this as House).top_House()
            if (!H.c.ground) return CREDULER_GHOSTS
            const G = H.o({ Page: 1 })[0]?.sc.G as string | undefined
            if (!G) return undefined
            const g = ground_read(G)
            if (!g?.spine?.length) return CREDULER_GHOSTS
            if (!H.c.spine_paths) {
                const sp = ground_spine_paths(g.spine)
                if (sp.unknown.length) console.warn(`⛔ Ground/${G} Spine: names no Ground: ${sp.unknown.join(' ')}`)
                H.c.spine_paths = sp.paths
            }
            return H.c.spine_paths as string[]
        },

        // Creduler_ensure — the runner's bootstrap, driven by the Creduler (the Mundo runner
        //  Lies, outside Story).  Loads CREDULER_GHOSTS live onto H so the editor's compiled
        //   code is present before any Story begins, riding %Creduler_pending on H while it
        //    works — the greppable gate Story stalls on (waits:loadingcoding).  Loads any ghost
        //     not yet live; clears the flag once all are.  Called on H:Mundo with the runner Lies w.
        async Creduler_ensure(w: TheC) {
            const H = this as House
            const spine = H.Creduler_ghosts()
            if (!spine) {
                H.oai({ Creduler_pending: 1 })
                w.oai({ see: '⏳ Creduler waits for the page to read its Ground' })
                return
            }
            for (const s of w.o({ see: '⏳ Creduler waits for the page to read its Ground' }) as TheC[]) w.drop(s)
            // The GhostInclude ledger — one w/%GhostInclude:<gen>,dige per CREDULER_GHOST, so the
            //  runner's snap shows exactly what it's running and at what version.  Refreshed every
            //   tick: a just-acquired dige (the Creduler's own load, or an HMR/rungo push) drifts
            //    onto the SAME particle (oai merges in place — no duplicate), and an absent dige
            //     means enrolled-but-not-yet-live.  This is the read-out behind the "method missing
            //      until rungo pushes a version, then found" symptom.
            for (const p of spine) {
                const gen  = H.Lies_gen_path(p)
                if (!gen) continue
                const dige = H.Lies_ghost_get(p)
                w.oai({ GhostInclude: gen }, dige ? { dige } : {})
            }
            const unmet = spine.filter(p => !H.Lies_ghost_get(p))
            if (!unmet.length) {
                if (H.oa({ Creduler_pending: 1 })) {
                    for (const c of H.o({ Creduler_pending: 1 }) as TheC[]) H.drop(c)
                    H.tlog(`🧪 Creduler ready — ${spine.length} ghost(s) live`)
                    H.main()   // wake the pass so Auto starts the held Story now the spine is live
                }
                if (w.c.creduler_trickle) { clearTimeout(w.c.creduler_trickle as any); w.c.creduler_trickle = undefined }
                // The whole spine is live — a safe seam to fold in any RECOMPILED .go without a
                //  page reload.  Creduler_reswap self-gates on a run being in flight (it queues to
                //   the next boundary), so calling it every ready tick is correct + cheap (a HEAD
                //    ETag pre-filter; a real fetch+re-mount only on a changed .go).
                // ⚡ WAKE ON VITE'S OWN WORD (2026-09-17 — "why won't .go HMR?").  Measured on a runner and
                //  on eed alike: a recompiled gen/*.go DOES arrive over Vite's HMR socket (`[vite] hot updated:
                //   /src/lib/gen/M/Pool.go` on both), and Svelte swaps the hidden shim — but the swap never
                //    re-runs its onMount → eatfunc, so the Houses keep the boot-time methods.  What delivers is
                //     THIS reswap, and it only runs on a w:Lies TICK: a runner ticks all day, a music page's
                //      w:Lies quiesces once its boot Book is done (eed: `round=26` an hour apart), so eed never
                //       swept and every Ghost/M fix waited on a human reload.  So let Vite's afterUpdate be the
                //        wake: a gen/*.go in the payload clears the poll throttle and ticks the world, and the
                //         sweep below does what it always did.  No polling on a quiet page, no new road.
                if (!w.c.hmr_hooked) {
                    w.c.hmr_hooked = 1
                    try {
                        const hot = (import.meta as any).hot
                        hot?.on?.('vite:afterUpdate', (payload: any) => {
                            const gens = ((payload?.updates ?? []) as any[]).filter(u => /\/gen\/.+\.go(\?|$)/.test(String(u?.path ?? u?.acceptedPath ?? '')))
                            if (!gens.length) return
                            // once the server pushes code moved (Lies_gen_heard), that push IS the wake — a second one here
                            //  only raced it into a double swap (seen 2026-11-18: the same ghost swapped twice in 1ms)
                            if ((H.top_House() as any).c.gen_push_live) return
                            H.tlog(`👻 vite hot-updated ${gens.length} gen .go — waking the reswap sweep`)
                            w.c.reswap_last = 0
                            H.main()
                        })
                    } catch { /* not under vite dev — no HMR, no hook */ }
                }
                void H.Creduler_reswap(w)
                return
            }
            H.oai({ Creduler_pending: 1 })
            // WARM THE WHOLE SPINE IN PARALLEL first (the boot pole, measured 2026-08-30: "Creduler
            //  ready — 35 ghost(s) live" at 16.4s and 26.3s on two real boots — the serial await
            //   below paid one dev-server fetch+transform per gen module, in a row, inside the
            //    beliefs pass; the drain-lag rings show the matching multi-second "mutex held by
            //     H:Mundo think").  import() of one specifier is idempotent (one module record per
            //      URL), so firing them all here makes the serial loop below await work already in
            //       flight: the standup shrinks from sum(imports) to ~max(imports).  The ORDERED
            //        loop is KEPT — enrolment into watched:UIs stays in manifest order, so nothing
            //         observable reorders.  A failing module still surfaces in the loop's own await
            //          exactly as before; the warm's twin rejection is swallowed so it can't add an
            //           unhandled-rejection duplicate of the same error.
            for (const p of unmet) {
                const gen = H.Lies_gen_path(p)
                if (gen) import(/* @vite-ignore */ `../../lib/${gen}`).catch(() => {})
            }
            for (const p of unmet) await H.Lies_ghost_set(p)
            // The async mounts deposit Ghostmeta a beat or two later; their own
            //  Ghost_version_checkin → feebly_ponder is Runtime-gated (a no-op on this idle
            //   ambient Lies), and the Story heartbeat isn't up yet (Auto is holding it), so
            //    self-trickle an UNGATED re-check until every ghost reads live.  One timer,
            //     cleared on ready (cf req_rungo's trickle).
            if (!w.c.creduler_trickle) {
                w.c.creduler_trickle = setTimeout(() => {
                    w.c.creduler_trickle = undefined
                    H.i_elvisto(w, 'think')
                }, 150)
            }
        },

        // Creduler_reswap — HOT-SWAP a recompiled .go into the LIVE runner without a page reload.
        //
        //   The problem it solves: the runner acquires its spine ONCE at boot (Creduler_ensure →
        //    Lies_ghost_set → import(gen)).  A later LocalGen recompile rewrites the .go on disk,
        //     but nothing re-imports it: import() is idempotent per URL and the .go rides @vite-ignore
        //      (Vite doesn't track it, so HMR won't hot-update it).  The tab keeps running BOOT-TIME
        //       code until a hard reload — the [[reload-runner-after-recompile]] footgun.
        //
        //   The swap: for each spine ghost, cheaply HEAD its .go for the dev-server ETag (encodes
        //    content-length + mtime, so a recompile changes it).  On a changed ETag, re-import the .go
        //     with a cache-busting ?swap=<etag> query (a distinct module URL, so the browser fetches
        //      FRESH bytes past @vite-ignore) and DROP+RE-CREATE the watched:UIs enrolment with the
        //       fresh component — Otro's keyed #each then unmounts the old and mounts the new, whose
        //        onMount → eatfunc → ghostsHaunt Object.assign-overwrites the ghost's methods (incl. the
        //         baked Ghostmeta dige) onto every House.  Lies_ghost_get then reads the new version.
        //
        //   THE HARD CONSTRAINT — stable version across a Story run: a Story snaps between steps, so a
        //    code swap MID-RUN would mix two versions into the fixtures (false diffs, corrupt gate).
        //     So we swap ONLY at a safe seam — no run in flight (the active Storyrun is done|failed or
        //      absent, the same phase test become_book_drive's dup-guard uses).  If a recompile lands
        //       mid-run we DON'T swap; the changed ETag simply stays a candidate and gets picked up the
        //        next ready tick after the run settles (a wake is armed so we don't wait on happenstance).
        //
        //   First-seen ETags are recorded as the BASELINE (no swap) — a fresh boot already loaded the
        //    current bytes, so the first observation is "what's live", not "changed".
        // Creduler_gen_diges — every compiled ghost's content hash in ONE conditional GET, or null if
        //  this server has no such door (then the caller pays its old per-ghost HEAD sweep).
        //  The ETag is held on `w.c` so a quiet tab — the overwhelmingly common case — spends one 304
        //   per sweep and no body at all.  A 304 means "nothing in gen/ moved", which is exactly the
        //    question the sweep asks, so it can answer from the map it already holds.
        async Creduler_gen_diges(w: TheC): Promise<Record<string, string> | null> {
            const H = this as House
            if (w.c.gen_dige_off) return null                      // this server answered 404 once; don't ask again
            try {
                const headers: Record<string, string> = {}
                if (w.c.gen_dige_etag) headers['if-none-match'] = w.c.gen_dige_etag as string
                const r = await fetch('/__gen/dige', { headers, cache: 'no-store', signal: AbortSignal.timeout(4000) })
                if (r.status === 304) return (w.c.gen_dige_map as Record<string, string>) ?? null
                if (!r.ok) { w.c.gen_dige_off = 1; return null }
                const j = await r.json()
                const map: Record<string, string> = {}
                for (const k of Object.keys(j.dige ?? {})) map[k] = j.dige[k][0]
                w.c.gen_dige_etag = r.headers.get('etag') ?? undefined
                w.c.gen_dige_map = map
                return map
            } catch {
                // a timeout or a dev-server hiccup is NOT a missing endpoint — fall back for this sweep
                //  only, and ask again next time rather than latching off on one bad round trip
                return null
            }
        },

        // Lies_gen_heard — the server says CODE moved (vite.config digePlugin, control:'gen'): these builds are now these
        //  diges, each stored as src/lib/gen-dige/<Name>.<dige>.go (gen_store.ts).  Written down as rows on the TOP House's
        //   A:Code (Code_heard) — the world that hears the relay need not be the one Creduler_reswap sweeps, and the sweep judges
        //    the tape against %Built (Code_due).  Once one push is heard the poll drops to a slow fallback (GEN_FALLBACK_MS), a push
        //     wakes the sweep at once, and builds are imported BY NAME — a server that never pushed may have no store, and a failed
        //      module import stays failed for the life of the page.
        //  "Code moved", not "source moved" (the .g Doc — control:'docindex'); AtheoryNexus_todo §0.00 "Two arrivals".
        Lies_gen_heard(w: TheC, frame: any) {
            const H = this as House
            const top = H.top_House() as any
            top.c.gen_push_live = 1
            origin_navs_stale()
            top.Code_heard(frame)
            w.c.reswap_last = 0
            if (top.c.reswap_w) (top.c.reswap_w as TheC).c.reswap_last = 0
            const lag = frame?.event_at ? Date.now() - Number(frame.event_at) : null
            H.tlog(`🧬 code moved: ${(frame?.moved ?? []).length} build(s)${lag != null ? ` (${lag}ms since the write)` : ''}`)
            H.main()
        },

        // ── WHAT THIS TAB RUNS, AND WHEN IT MAY CHANGE (AtheoryNexus_todo §0.00 step 3) ──
        //  The sweep below used to keep its own maps on w.c (a baseline per source, the pushed diges) and gate on a bare `running`
        //   test.  Now the facts are rows on A:Code, beside the tape they are judged against:
        //
        //      A:Code / w:Code
        //        %TheAIO:moved,…            ← what the server said moved (Code_heard)
        //          %TheAHeard:<n>,gen,dige
        //        %Built:<gen>,dige          ← what this tab RUNS, per build it holds (spine and Ground-included alike)
        //        %TheAPin:<run>,book        ← a Story run in flight pins the code: while one stands nothing is taken
        //
        //  "A run never mixes two versions" is then a fact you can read — the pin — not a branch; and "re-import because a row says
        //   so" is literal: a build is DUE when its newest Heard names a dige its %Built does not (Code_due).  Live this is the top
        //    House (never snapped); a Book stands its own on its Run House and proves the rule there without touching real code.
        // THE COMPARTMENT (2026-11-19, "Atheory runs this"): A:Code stands in a holder marked %TheAAttend:run, so the House's own run
        //  loop (Theory TheA_attend_runs, every think) moves it when a pulse waits on its synapse — the way every outside arrival is
        //   meant to come in.  An arrival (Code_heard) is taped AND poked; the MOVE (Code_woken: sync, its own rows only) decides —
        //    %Take:<gen>,dige for each build due; and the EFFECT stays at the edge: the sweep (Creduler_reswap — an import is async, a
        //     move must not be) does what the %Take rows say, moves %Built, drops the Take.  Decision in the compartment, IO outside it.
        //
        //      A:Codes  %TheAAttend:run
        //        A:Code / w:Code
        //          %TheASynapse:moved,sum:latest     ← poked by Code_heard / Code_unpin
        //          %TheAIO:moved … %TheAHeard         ← the tape
        //          %Built:<gen>,dige  %TheAPin:<run>  ← what runs; a run in flight
        //          %Take:<gen>,dige                   ← what the move decided this tab should take next
        Code_w(): TheC {
            const H = this as House
            const holder = H.oai({ A: 'Codes' })
            holder.oai({ TheAAttend: 'run' })
            const cw = holder.oai({ A: 'Code' }).oai({ w: 'Code' })
            cw.oai({ TheASynapse: 'moved' }, { sum: 'latest' })
            return cw
        },
        // Code_poke — something the move judges by changed: a pulse on the synapse, and a knock (Theory TheA_poke).  Absent Theory
        //  (no Core on this House) nothing moves, and the sweep's served-map fallback still catches a missed build
        Code_poke(cw: TheC) {
            const H = this as House
            const syn = cw.o({ TheASynapse: 'moved' })[0] as TheC | undefined
            if (syn && typeof (H as any).TheA_poke === 'function') (H as any).TheA_poke(syn, {})
        },
        // Code_woken — the move: the %Take rows, decided again from scratch off the compartment's own rows
        Code_woken(w: TheC, _synapse?: TheC, _pulse?: TheC) {
            const H = this as House
            for (const t of w.o({ Take: 1 }) as TheC[]) w.drop(t)
            for (const d of H.Code_due(w)) w.i({ Take: d.gen, dige: d.dige })
        },
        Code_pin(cw: TheC, run: string, book?: string) {
            for (const p of cw.o({ TheAPin: 1 }) as TheC[]) if (p.sc.TheAPin !== run) cw.drop(p)
            // a pin takes back what was decided — the move decides again when it lifts (Code_unpin pokes)
            for (const t of cw.o({ Take: 1 }) as TheC[]) cw.drop(t)
            return cw.oai({ TheAPin: run }, book ? { book } : {})
        },
        Code_unpin(cw: TheC) {
            const pins = cw.o({ TheAPin: 1 }) as TheC[]
            if (!pins.length) return
            for (const p of pins) cw.drop(p)
            ;(this as House).Code_poke(cw)
        },
        Code_built(cw: TheC, gen: string, dige: string) {
            const row = cw.oai({ Built: gen })
            if (row.sc.dige !== dige) { row.sc.dige = dige; row.bump_version?.() }
            for (const t of cw.o({ Take: gen }) as TheC[]) if (t.sc.dige === dige) cw.drop(t)
            return row
        },
        // Code_due — the builds to take now: for each held build (one with a %Built — the first observation IS what runs), the
        //  newest Heard naming it, when its dige is not what this tab runs.  Nothing while a pin stands; nothing for a build that
        //   went away (`gone`).  [{gen, dige}], in tape order.  `held` narrows it (default: every %Built)
        Code_due(cw: TheC, held?: string[]): { gen: string, dige: string }[] {
            if (cw.o({ TheAPin: 1 }).length) return []
            const want = new Set(held ?? (cw.o({ Built: 1 }) as TheC[]).map(b => String(b.sc.Built)))
            const newest = new Map<string, string>()
            const tape = cw.o({ TheAIO: 'moved' })[0] as TheC | undefined
            for (const h of (tape?.o({ TheAHeard: 1 }) ?? []) as TheC[]) {
                const gen = String(h.sc.gen ?? '')
                if (!want.has(gen)) continue
                if (h.sc.dige) newest.set(gen, String(h.sc.dige))
                else newest.delete(gen)
            }
            const due: { gen: string, dige: string }[] = []
            for (const [gen, dige] of newest) {
                const built = cw.o({ Built: gen })[0] as TheC | undefined
                if (built?.sc.dige && built.sc.dige !== dige) due.push({ gen, dige })
            }
            return due
        },

        // Creduler_reswap — one sweep at a time.  A sweep awaits fetches and imports, so a second wake landing mid-sweep
        //  would see the same un-advanced baseline and swap the same ghost again; it asks for one more sweep instead.
        // Code_heard — "code moved" as ROWS, on THIS House: the outside's arrival written down where the page can see it and a Book
        //  can fake it (AtheoryNexus_todo §0.00 step 2).  One %TheAHeard per build per push, its take: the move that will eat it — Theory.g TheA_io's tape shape:
        //
        //      A:Code / w:Code
        //        %TheAIO:moved,heard:7,takes:3,keep:32
        //          %TheAHeard:6,take:3,gen:gen/Story/ErrchannelTesting.go,dige:c3ec53c4ae91cbc5
        //          %TheAHeard:7,take:3,gen:gen-electrode/A/AtheFishTesting.go,gone        ← the build went away
        //
        //  A tape and no synapse (Stuffica's screen tape is the precedent): nothing eats these yet, so a synapse would only pile
        //   pulses.  The Heard is the FACT and is never rewritten; what a tab does about it is its own (a runner swaps at a seam;
        //    the hacker page stays on a stable build and shows it — it stands no relay channel yet, so live only a runner hears).
        //  Live this is the top House (not snapped — Books snap their Run House); a Book calls it on its own House.  The lag (server
        //   write → heard) rides .c: a wall-clock duration in .sc would red any snap that ever carried it.
        Code_heard(frame: any) {
            const H = this as House
            const cw = H.Code_w()
            const tape = cw.oai({ TheAIO: 'moved' })
            const take = Number(tape.sc.takes || 0) + 1
            let n = Number(tape.sc.heard || 0)
            const lag = frame?.event_at ? Date.now() - Number(frame.event_at) : undefined
            for (const m of (frame?.moved ?? []) as { gen: string, dige: string }[]) {
                if (!m?.gen) continue
                n++
                const heard = tape.i({ TheAHeard: String(n), take, gen: m.gen, ...(m.dige ? { dige: m.dige } : { gone: 1 }) })
                if (lag != null) heard.c.lag = lag
            }
            // only the MOVE counts takes (Theory TheA_move); a Heard's take: names the move that will eat it, as TheA_io stamps it
            cw.oai({ TheAIO: 'moved' }, { heard: n, keep: 32 })
            const all = tape.o({ TheAHeard: 1 }) as TheC[]
            while (all.length > 32) tape.drop(all.shift()!)
            H.Code_poke(cw)
            return tape
        },

        async Creduler_reswap(w: TheC) {
            const H = this as House
            // …but a sweep can hang (an import in flight when the dev server restarts never settles), and a latch that never clears
            //  would stop every sweep after it — so the latch is a timestamp, and one older than RESWAP_STUCK_MS is let go
            const RESWAP_STUCK_MS = 30_000
            if (w.c.reswap_busy && Date.now() - (w.c.reswap_busy as number) < RESWAP_STUCK_MS) { w.c.reswap_again = 1; return }
            if (w.c.reswap_busy) H.tlog(`👻 reswap: the last sweep never finished (${Math.round((Date.now() - (w.c.reswap_busy as number)) / 1000)}s) — sweeping anyway`)
            w.c.reswap_busy = Date.now()
            try { await H.Creduler_reswap_once(w) }
            finally {
                w.c.reswap_busy = undefined
                if (w.c.reswap_again) { w.c.reswap_again = undefined; w.c.reswap_last = 0; H.i_elvisto(w, 'think') }
            }
        },

        async Creduler_reswap_once(w: TheC) {
            const H = this as House
            const top = H.top_House() as any
            top.c.reswap_w = w
            // throttle: at most one sweep per 2s — or, once the server has pushed (Lies_gen_heard), a slow fallback, since a
            //  push wakes the sweep itself (the owner, 2026-11-18: "that constant dige GET is super annoying")
            const GEN_FALLBACK_MS = 60_000
            const POLL_MS = top.c.gen_push_live ? GEN_FALLBACK_MS : 2000
            // NOT ON THE DAEMON (2026-10-14): it swaps ghosts off its own disk watch, so this probe was a fetch (or ~35
            //  HEADs) every 2s at its ORIGIN — prod — for nothing.  The polling itself is a case for Atheory_todo
            //   ("code changes should push out to the runners that need them").
            if ((H.top_House() as any)?.c?.boot_role === 'daemon') return
            const now = Date.now()
            if (((w.c.reswap_last as number) ?? 0) + POLL_MS > now) return
            w.c.reswap_last = now

            // Safe seam: never swap while a run is in flight (would mix two code versions into the snap).
            //  A candidate detected now is remembered (the ETag map is only advanced on a real swap), so
            //   it re-surfaces on the next ready tick once the run settles.
            //  The run's PIN is that fact as a row on A:Code (Code_pin) — Code_due takes nothing while it stands.
            const cw = top.Code_w() as TheC
            const inflight = H.Lies_rungo_record(w)
            const running  = !!inflight && inflight.sc.phase !== 'done' && inflight.sc.phase !== 'failed'
            if (running) {
                H.Code_pin(cw, String(inflight.sc.uid ?? inflight.sc.book ?? 'run'), inflight.sc.book ? String(inflight.sc.book) : undefined)
                if (w.c.reswap_wanted) H.i_elvisto(w, 'think')     // keep re-checking so we catch the boundary
                return
            }
            H.Code_unpin(cw)

            const uis   = H.oai_enroll(H, { watched: 'UIs' })
            let swapped = 0
            let wanted  = false

            // ONE QUESTION INSTEAD OF 38 (2026-09-09).  The loop below used to fire a HEAD per ghost,
            //  serially, every 2s, on every tab — measured with the Electrode tap at 280–315ms a sweep
            //   and the largest recurring cost on a live runner.  `Creduler_gen_diges` asks the dev
            //    server for every compiled ghost's hash in one conditional GET; when nothing has moved
            //     that is a 304 with no body, and the whole sweep costs one round trip.
            //  It returns null when the endpoint is not there (an older dev server, a remote node), and
            //   then every ghost falls through to its own HEAD exactly as before — so this is an
            //    accelerator with no new way to be wrong, which is the same posture the Atlas dige
            //     index takes.  A dige is also a STRONGER signal than the ETag it replaces: vite's
            //      ETag moves with mtime, so a touched-but-identical .go used to force a re-import.
            const fetched = await H.Creduler_gen_diges(w)
            // what this tab HOLDS: the spine (watched:UIs, re-enrolled to swap) and every Ground-included build on the include shelf
            //  (mounted once by Lies_ghost_include; re-mounted to swap).  An aside include is never swept — it is someone's scratch.
            const held: { gen: string, kind: 'spine' | 'shelf' }[] = []
            for (const p of H.Creduler_ghosts() ?? []) { const gen = H.Lies_gen_path(p); if (gen) held.push({ gen, kind: 'spine' }) }
            for (const row of (H.Lies_include_shelf()?.o({ GhostInclude: 1 }) ?? []) as TheC[]) {
                const gen = String(row.sc.GhostInclude)
                if (row.sc.stood === 'yes' && !row.sc.aside && /\.go$/.test(gen) && !held.some(x => x.gen === gen)) held.push({ gen, kind: 'shelf' })
            }
            // served mode: the baseline is %Built (first observation = what runs), and what is due is the tape's newest (Code_due)
            //  or, for a push this tab missed, the served map's.  Both are one alphabet (gen_store's dig = dige.ts's).
            // what the move decided (Code_woken's %Take rows), for builds this tab holds
            const due = fetched ? (cw.o({ Take: 1 }) as TheC[]).map(t => ({ gen: String(t.sc.Take), dige: String(t.sc.dige) })).filter(d => held.some(x => x.gen === d.gen)) : []
            const served: Record<string, string> | null = fetched ? { ...fetched } : null
            if (served) {
                let based = 0
                for (const x of held) if (served[x.gen] && !cw.o({ Built: x.gen }).length) { H.Code_built(cw, x.gen, served[x.gen]); based++ }
                if (based) H.Code_poke(cw)   // new baselines: let the move judge the tape against them
                for (const d of due) served[d.gen] = d.dige
            }
            // by content only where the server keeps a store — it has said so by pushing (a failed module import is permanent)
            const by_content = !!top.c.gen_push_live
            // TWO BASELINES, ONE PER SOURCE, and they must never be compared across.  A vite ETag and a
            //  content dige are different alphabets for the same question, so a tab that answered from
            //   HEADs and then got the served map — or lost it again, which one dev-server hiccup does —
            //    would find every stored value "changed" and hot-swap all 38 ghosts at once, mid-session,
            //     for nothing.  Keeping them apart makes a source flip cost one re-baseline (the
            //      `!(gen in etags)` branch below) and no swap at all, which is the honest answer:
            //       nothing on disk moved, only the way we asked.
            //  (served mode keeps that baseline as %Built rows on A:Code; the HEAD fallback keeps its etags on w.c as before)
            const etags: Record<string, string> = served ? {} : ((w.c.reswap_etags ??= {}) as Record<string, string>)
            if (served) for (const b of cw.o({ Built: 1 }) as TheC[]) if (b.sc.dige) etags[String(b.sc.Built)] = String(b.sc.dige)
            for (const { gen, kind } of (served ? held : held.filter(x => x.kind === 'spine'))) {
                const url = `/src/lib/${gen}`
                let etag: string | null = served ? (served[gen] ?? null) : null
                if (!served) {
                    try {
                        const r = await fetch(url, { method: 'HEAD', cache: 'no-store' })
                        etag = r.headers.get('etag')
                    } catch { continue }                           // dev server hiccup — try again next sweep
                }
                if (!etag) continue
                if (!(gen in etags)) { etags[gen] = etag; continue }   // baseline the first observation
                if (etags[gen] === etag) continue                  // unchanged
                wanted = true

                // Changed on disk → hot-swap.  Cache-bust so the browser fetches fresh bytes (the whole
                //  point — @vite-ignore means the plain URL is module-cached).  Import BEFORE touching the
                //   enrolment so a failed fetch/parse leaves the old (working) component mounted + the ETag
                //    un-advanced (we retry next sweep) rather than tearing down into a blank.
                let component: any
                let byname: string | null = null
                try {
                    // BY CONTENT when the server pushed this dige: the stored file can never be another build's bytes
                    byname = served && by_content ? `gen-dige/${gen.split('/').pop()!.replace(/\.go$/, '')}.${etag}.go` : null
                    const module = await import(/* @vite-ignore */ byname ? `../../lib/${byname}` : `../../lib/${gen}?swap=${encodeURIComponent(etag)}`)
                    component = module.default
                } catch (e) {
                    H.tlog(`👻 reswap ${gen}: import failed — ${String((e as any)?.message ?? e)} (keeping live version)`)
                    continue
                }
                if (!component) continue
                if (kind === 'shelf') {
                    // a Ground-included build: mount the new one as Lies_ghost_include does — its eatfunc overwrites the methods
                    mount(component, { target: document.createElement('div'), props: { H } })
                    const src = gen.replace(/^gen(-[a-z]+)?\//, 'Ghost/').replace(/\.go$/, '.g')
                    const ghost = H.Lies_ghost_get(src)
                    H.Lies_include_shelf().oai({ GhostInclude: gen }, ghost ? { dige: ghost } : {})
                    if (served) H.Code_built(cw, gen, etag)
                    else etags[gen] = etag
                    swapped++
                    H.tlog(`👻 reswap ${gen} @ ${etag}${byname ? ' (by content)' : ''} — Ground-included`)
                    continue
                }
                for (const old of uis.o({ UI: 'Pantheate-include', gen_path: gen }) as TheC[]) uis.drop(old)
                // component rides in .sc exactly as Lies_ghost_set / Pantheate enrol it (Otro reads
                //  uiC.sc.component); the added `swap` key changes keyser() so Otro's keyed #each
                //   unmounts the old mount and mounts the fresh one (re-running its onMount eatfunc).
                uis.i({ UI: 'Pantheate-include', gen_path: gen, swap: etag, component })
                if (served) H.Code_built(cw, gen, etag)            // only advance the baseline on a real swap
                else etags[gen] = etag
                swapped++
                H.tlog(`👻 reswap ${gen} @ ${etag}${byname ? ' (by content)' : ''}`)
            }

            w.c.reswap_wanted = wanted && swapped === 0 ? 1 : undefined
            if (swapped) {
                // The re-mounted components' onMount → eatfunc lands a beat later; wake so the
                //  GhostInclude ledger + any version reader picks up the new diges promptly.
                H.i_elvisto(w, 'think')
                H.tlog(`👻 Creduler reswap: ${swapped} ghost(s) hot-swapped (no reload)`)
            }
        },

        // Creduler_diag — READ-ONLY: is Creduler_pending stuck, and on what ghost(s)?  Added while
        //  hunting the begun-wedge (2026-07-30): Story() gates every run behind %Creduler_pending
        //   (Story.svelte:1812, "waits:loadingcoding") with no timeout — if a ghost's Pantheate-
        //    include component never mounts, this reads stuck forever with no error anywhere.
        Creduler_diag(): { pending: boolean, unmet: string[], total: number } {
            const H = this as House
            const spine = H.Creduler_ghosts() ?? []
            const unmet = spine.filter(p => !H.Lies_ghost_get(p))
            return { pending: !!H.oa({ Creduler_pending: 1 }), unmet, total: spine.length }
        },

        // Lies_deliver_soon — coalesce inbound frames into ONE Atime drain instead of one post_do per
        //  packet.  The real carrier (Tribunal on_message) used to wrap EVERY frame in H.post_do → H.todo,
        //   drained one-per-50ms under the beliefs mutex — the pile that death-spiralled the editor at 100+
        //    todos.  Instead: append to a per-w batch and, IF a drain isn't already queued, post ONE post_do
        //     that drains the WHOLE batch in a single mutex pass.  Atime is KEPT — booked frames still book +
        //      inbox.do() in arrival order (Peeroleum_deliver reused verbatim); we just stop paying the 50ms
        //       gap per packet.  `inbound_draining` is the coalesce: a burst of N frames = ONE post_do.
        //     (The tidier form is a first-class req:handle_inbound driven by reqyoncile — the same out-of-time
        //      Atime re-entry — to build once the editor's healthy enough to ghost-compile; post_do carries
        //       zero req-machinery risk, which is what a death-spiral fix wants.)
        Lies_deliver_soon(w: TheC, frame: any) {
            const H = this as House
            // carrier-truth liveness, stamped HERE — the raw ws event, OFF-think — because every other
            //  "heard" stamp (Lies_heard, the pong handler) rides the beliefs mutex: a think-starved tab
            //   (a BACKGROUNDED editor under Chrome's timer throttling, or a genuine spiral) starves
            //    those stamps while frames pour in fine, and the keepalive watchdog then declares a
            //     healthy channel DEAD and re-dials it every throttle-tick.  This stamp can't starve.
            w.c.socket_heard = Date.now()
            // …and a GLOBAL copy on the top House (2026-08-13): the presence gate lives in Swarm and has
            //  no path to this w — one stamp any ghost can read as "the wire itself is alive right now".
            try { (((this as House).top_House?.() ?? (this as any)) as any).c.socket_heard = Date.now() } catch {}
            ;((w.c.inbound_batch ??= []) as any[]).push(frame)
            if (w.c.inbound_draining) return
            w.c.inbound_draining = 1
            H.post_do(() => (H as any).Lies_drain_inbound(w), { see: 'handle_inbound' })
        },

        // Lies_drain_inbound — the batch drain, now LANED (2026-08-13, the 68s-mutex audit #2): outbound
        //  has had an express/bulk split since the Tribunal bulk lane, but inbound drained chunk bytes and
        //   control traffic in one FIFO under ONE mutex hold — 500 queued repli_page frames ahead of a
        //    friend's seal/pulse/rummage-answer, measured at a 15s hold (max frame 14.8s) that starved the
        //     share beat and shut the presence gate on healthy friends.  Express (everything that is not a
        //      chunk page) drains first and fully; bulk drains a bounded slice, and the overflow goes back
        //       on the batch behind a fresh post_do — so the beliefs mutex is RELEASED between slices and
        //        queued think/beat work interleaves.  Order within each lane stays FIFO.
        async Lies_drain_inbound(w: TheC) {
            const H = this as House
            const batch = (w.c.inbound_batch ?? []) as any[]
            w.c.inbound_batch = []
            w.c.inbound_draining = 0   // cleared right after the snapshot (sync, atomic) so a frame arriving
                                       //  DURING the drain lands in a fresh batch and queues its own post_do
            // WANTS ARE A LANE TOO (2026-11-09, the daemon wedged 130s+ in one hold): a listener re-asks a page every
            //  ~4s while it waits, so a slow serve breeds wants — one express batch of a friend's repli_wants at
            //   ~1s each held the mutex for minutes while the next batch grew behind it.  Repeats of one page
            //    (from, id, stream, from_idx) fold to the newest — a re-ask makes the older copy redundant (repli_want
            //     is ephemeral, nothing acks it) — and wants drain a bounded slice like chunk pages.
            const express: any[] = []
            const bulk: any[] = []
            const wants: any[] = []
            const want_at = new Map<string, number>()
            let folded = 0
            for (const f of batch) {
                const h = (f as any)?.header
                if (h?.type === 'repli_page') { bulk.push(f); continue }
                if (h?.type === 'repli_want') {
                    const k = `${h.from}|${h.id}|${h.stream}|${h.from_idx}`
                    const at = want_at.get(k)
                    if (at != null) { wants[at] = null; folded++ }
                    want_at.set(k, wants.length)
                    wants.push(f)
                    continue
                }
                express.push(f)
            }
            const live_wants = wants.filter(f => f)
            if (folded && (!w.c.inbound_fold_said || Date.now() - w.c.inbound_fold_said > 30000)) {
                w.c.inbound_fold_said = Date.now()
                console.log(`🛰 inbound: folded ${folded} repeated repli_want(s), ${live_wants.length} distinct waiting`)
            }
            const BULK_SLICE = (w.c as any).inbound_bulk_slice == null ? 24 : +(w.c as any).inbound_bulk_slice
            const WANT_SLICE = (w.c as any).inbound_want_slice == null ? 12 : +(w.c as any).inbound_want_slice
            const work = express.concat(live_wants.slice(0, WANT_SLICE), bulk.slice(0, BULK_SLICE))
            const rest = live_wants.slice(WANT_SLICE).concat(bulk.slice(BULK_SLICE))
            if (rest.length) {
                w.c.inbound_batch = rest.concat((w.c.inbound_batch ?? []) as any[])
                w.c.inbound_draining = 1
                H.post_do(() => (H as any).Lies_drain_inbound(w), { see: 'handle_inbound bulk' })
            }
            for (const frame of work) {
                try { await H.Peeroleum_deliver(w, frame) }
                catch (e) { console.warn('🛰 handle_inbound: deliver threw', e) }
            }
        },

        // req:rungo,seq — the parked run authority.  do_fn on w:Lies (runner): check every
        //  demand's live Ghostmeta against its wanted dige; fire when ALL match.  The give-up is
        //   WALL-CLOCK (the think loop re-pumps far faster than any ttlilt, so a try-counter
        //    blows its budget in ms).  Per-pump trace is gated on the live-set CHANGING, so a
        //     50ms re-pump loop doesn't spam — and a Ghost_version_checkin advancing `live` is
        //      visible.  NOTE pump still leans on Ghost_version_checkin → feebly_ponder (Runtime-
        //       gated); the trickle-think strength is the planned fix for the "hangs after checkin".
        // RUN-BEGIN 2/2 — req_rungo: currency-gated authority; waits for the exact compiled dige to be live
        //  before firing (so a verdict provably matches the pushed source).  The other is
        //   Lies_become_book_drive (LiesFunk): loose, run-now-by-name.  Two begin-paths is a dev ugliness
        //    — converge ~mid-Jul 2026.
        async req_rungo(req: TheC) {
            const H   = this as House
            const w   = req.c.up as TheC
            const seq = req.sc.rungo as number
            // This pump consumes any pending trickle — re-armed below only if still waiting.
            if (req.c.trickle_timer) { clearTimeout(req.c.trickle_timer as any); req.c.trickle_timer = undefined }
            const demands = (req.c.demands ?? []) as Array<{ path: string, dige: string }>
            const status = demands.map(d => {
                const live = H.Lies_ghost_get(d.path)
                return { ...d, live, met: live === d.dige }
            })
            const unmet = status.filter(s => !s.met)

            // trace each pump, but only when the live-set changes (reveals re-pump + acquire).
            const sig = status.map(s => `${s.path}=${String(s.live ?? 'none').slice(0, 8)}`).join(',')
            if (req.c.last_sig !== sig) {
                req.c.last_sig = sig
                H.tlog(`↻ rungo seq=${seq}: ${status.map(s => `${s.path} live=${String(s.live ?? 'none').slice(0, 8)} want=${String(s.dige).slice(0, 8)} ${s.met ? '✓' : '⏳'}`).join(' | ')}`)
            }

            if (!unmet.length) {
                // every demand live — FIRE.  Drive the Story Run once off the primary demand
                //  (its Good is invalidated; the others rely on the same HMR that made them live).
                //   No verdict here: the run is async (it pumps over many ticks), so the REAL
                //    pass/fail goes back from storyFinished (Lies_runner_verdict).  We just stash
                //     what we fired; meanwhile the editor badge reads '◴ working' because its held
                //      run_result still carries the prior dige.  TODO multi-demand: invalidate every Good.
                const primary = demands[0]
                H.Lies_drive_run(w, primary.path)
                w.c.awaiting_verdict = { path: primary.path, dige: primary.dige }
                H.Lies_runner_begin(w, primary.path)   // durable run-record (rungo twin of become_book)
                H.Lies_runner_phase(w, 'story_begun', { path: primary.path, seq })   // blip: Run kicked
                H.tlog(`▶ rungo seq=${seq} FIRES @ ${demands.map(d => String(d.dige).slice(0, 8)).join('+')} — ${demands.map(d => d.path).join(', ')} (all ${demands.length} live)`)
                ;(req.c.up as TheC).finish(req)
                return
            }
            if (Date.now() - (req.c.await_since as number) > 20000) {
                H.tlog(`✗ rungo seq=${seq} failed: ${unmet.map(s => `${s.path} live=${String(s.live ?? 'none').slice(0, 8)} ≠ want=${String(s.dige).slice(0, 8)}`).join(', ')} after 20s`)
                H.Lies_report_result(w, { path: demands[0].path, dige: demands[0].dige, ok: false, errors: [`failed to acquire ${unmet.map(s => s.path).join(', ')}`] })
                ;(req.c.up as TheC).finish(req)
                return
            }
            // Bow out for the snap (ttlilt is just snap-timing).  Then TRICKLE: an ungated,
            //  paced self re-check.  Ghost_version_checkin's feebly_ponder is Runtime-gated, so
            //   on an idle Creduler the just-landed code can sit ~5s before anything re-pumps
            //    this req (the live capture: code live at 31.027, rungo didn't notice until
            //     36.204).  i_elvisto(w,'think') is ungated — w.do() re-pumps req_rungo — so it
            //      fires within a trickle of HMR, not on the next happenstance Runtime re-entry.
            //       One timer at a time; cleared at the top of the next pump and on supersede.
            H.i_req_ttlilt(req, 1, { waiting: 'acquire' })
            // Spin counter: a healthy acquire lands in a spin or two; a stuck demand spins
            //  forever at ~7Hz.  Shout every 10th spin so the CPU burn is visible, not silent.
            req.c.trickle_spins = ((req.c.trickle_spins as number) ?? 0) + 1
            if ((req.c.trickle_spins as number) % 10 === 0)
                console.log(`🔥 req:rungo trickle still spinning — ${req.c.trickle_spins} × 150ms (~${Math.round((req.c.trickle_spins as number) * 0.15)}s) burning CPU on unmet demand`)
            req.c.trickle_timer = setTimeout(() => {
                req.c.trickle_timer = undefined
                if (!req.sc.finished) H.i_elvisto(w, 'think')
            }, 150)
        },

        // Ghost_version_checkin — called from the core ghostsHaunt on every HMR/haunt.  Fresh code
        //  (and its Ghostmeta dige) is now live, so wake a think on every live House so a parked
        //   %req:rungo re-checks Ghostmeta against the just-landed versions.  feebly_ponder is
        //    Runtime-gated, so on an idle Creduler this is a no-op — which is exactly why req_rungo
        //     carries its own ungated trickle (it doesn't depend on this wake landing).  The
        //      live-set-change `↻ rungo` trace is where you SEE the acquire; a waiting rungo lives
        //       on w:Lies (not the House), so there is nothing useful to enumerate here.
        Ghost_version_checkin() {
            for (const h of (this as House).all_House as House[]) h.feebly_ponder()
        },

        //#endregion
        //#region heartbeat — ping / pong
        // ── ping / pong — the channel heartbeat (proves the envelope path carries) ──
        //
        //   Lies_heartbeat fires a ping at most every 6s while the channel is live; the
        //    peer's 'ping' handler echoes a 'pong' carrying our send-time; our 'pong'
        //     handler stamps %channel_peer (role + RTT + last) on w:Lies, which the badge
        //      reads.  No pong ⇒ the slot stays absent|stale and the badge shows no peer —
        //       which is the honest signal we lacked while only control frames crossed.
        // Lies_heard — the frame-agnostic liveness stamp (called by Lies_channel_up's `on` wrapper
        //  before every consumer dispatch).  ANY inbound frame refreshes last_heard, so the watchdog
        //   tells "peer quiesced but alive" (heard recently) from "peer gone" (silent).  Bumps w so
        //    the badge / Relay Brink readers re-run.
        Lies_heard(w: TheC) {
            const H = this as House
            const peer = H.Lies_role(w) === 'editor' ? 'runner' : 'editor'
            w.oai({ channel_peer: peer }, { last_heard: Date.now() })
            w.bump_version()
        },
        Lies_heartbeat(w: TheC) {
            const H = this as House
            // %Aim (naive) owns the endpoint targeting now: ensure the Waft:Cluster,Aim + its
            //  watcher Funkcions exist (once) and hoist/retire the cluster Brinks (Runner peer-ping
            //   + Relay relay-ping) by role.  Done before the channel-live gate so a Brink can show
            //    "no channel / relay down" while the socket is down.
            ;(H as any).Lies_aim(w)
            // The Keep (editor only): load Waft:Keep from its snap, reopen its remembered
            //  ledger, and auto-resume the last-focused Waft when no ?W= was given.  Staged
            //   & self-gated; a no-op on runner|test worlds.  spec/Cluster_design.md.
            ;(H as any).Lies_keep_boot(w)
            // %Upkeep (the background work-ledger, opposite pole of %Interest): hoist/retire the
            //  Upkeep Brink by whether any %Errand (a compile, a sweep) is live, and reap settled
            //   ones.  Off the channel gate — a compile/sweep is local work that runs without a peer.
            ;(H as any).Lies_upkeep(w)
            // liveness + ping is split into Lies_keepalive so an INDEPENDENT timer (Lies_channel_up)
            //  can drive it OFF the belief loop too — liveness must not ride think, or a quiesced peer
            //   stops pinging and the far watchdog flaps it (the LATENCY SWAMP symptom).
            H.Lies_keepalive(w)
            // (the grid presence beacon — Lies_advertise — now rides Lies_keepalive's OFF-think timer,
            //  not here: it was made ephemeral (Peeroleum_send), so it books no %outbox/emit and survives a
            //   think-quiesce, keeping an idle runner on the editor's roster instead of dropping off it.)
            // Cull the channel's acked backlog (the §7.4 whittle).  That whittle is normally armed at Story
            //  step boundaries (Peregrination), but THIS channel lives outside any Story (no sc.Run → no
            //   _resolve_runstepped on it), so nothing else fires it and every app frame's acked emit would
            //    pile up.  Peeroleum_runstepped has no Story dependency — drive it here when the backlog grows.
            ;(H as any).Lies_channel_cull(w)
            ;(H as any).Lies_watch_sync(w)    // tell the relay which files we hold open (the watch desk) — delta only, all on a new socket
            ;(H as any).Lies_drain_rungo(w)   // editor-gated inside: drop a 60s-stale held rungo even with no Cluster Waft (where runner_roster doesn't run)
            // TEMP investigation: persist the relay-socket capture to disk via the Wormhole, so the
            //  traffic a human reads in DevTools is readable off /app too (and survives the &watch reload).
            //   In-think (safe to mint the rw_op req); ~10s throttled; remove with the rest of the scaffold.
            ;(H as any).Lies_dump_socklog(w)
            // The SUPPLY|HEIST trace (Radio_trace's ring) to disk on the SAME FSA path — the exfil
            //  that survives a relay outage, because a heisting tab runs on a LOCAL FSA share (never
            //   the remoteWormhole proxy), so this write never touches the relay.  Armed with socklog.
            ;(H as any).Lies_dump_supply(w)
        },
        // Lies_drop_console — AN ARMED MUSIC TAB SENDS ITS CONSOLE HOME (owner 2026-11-25: "it could just be another effect of
        //  &socklog").  A phone has no folder, so the socklog/supply dumps above land nowhere readable; this POSTs the console
        //   ring to the serving box (concap_drop → wormhole/_trace/drop-<pub8>-<time>.txt, one file per page life, overwritten).
        //    First at 60s, then every 5 min.  DRIVEN BY THE SUPERVISOR (Supervisor_log_tick, music pages only), not the Lies
        //     heartbeat: that heartbeat only runs where Lies_player_seen admits the tab, which is never in production — and a
        //      stranger's phone on prod is the tab this is for.  `w` is only where the throttle lives.  Not inside a Story, not on
        //       localhost (runner_ask reaches that box already), and a 404 (no /__log on this server) stops it for the page life.
        Lies_drop_console(w: TheC) {
            const H = this as House
            if (typeof window === 'undefined' || typeof fetch !== 'function') return
            if (!socklog_armed()) return
            if ((H as any).Lies_inside_story?.()) return
            if (w.c.drop_none) return
            const host = String(location.hostname || '')
            if (!host || host === 'localhost' || host === '127.0.0.1' || host === '::1' || host === '[::1]') return
            const M = H.top_House() as any
            if (!w.c.drop_hide) { w.c.drop_hide = 1; concap_drop_on_hide(() => { const me = M.Clustation_self ? M.Clustation_self() : null; return { name: me?.name, pub: me?.prepub } }) }
            const now = Date.now()
            if (now - SOCKCAP_BOOT < 60000) return
            if (w.c.drop_flying || (w.c.last_drop && now - (w.c.last_drop as number) < 300000)) return
            w.c.last_drop = now
            w.c.drop_flying = 1
            const me = M.Clustation_self ? M.Clustation_self() : null
            concap_drop({ name: me?.name, pub: me?.prepub })
                .then(r => { w.c.drop_flying = 0; if (r === '✗ 404') w.c.drop_none = 1; if (!String(r).startsWith('✓')) console.warn('📤 console drop: ' + r) })
                .catch(e => { w.c.drop_flying = 0; console.warn('📤 console drop failed — ' + (e?.message || e)) })
        },
        // Lies_dump_socklog — write the browser's relay-socket ring (sockcap) to wormhole/_socklog/<role>-
        //  <bootid>.jsonl.  One file per page life (SOCKCAP_BOOT), overwritten each beat, so a reload's
        //   fresh life writes a NEW file and the pre-reload log is preserved.  Editor|runner browser tabs
        //    only; ~30s throttle, and only when the ring moved; reuses the rw_queue → Wormhole rw_op write (Auto.save_library pattern).
        //  ALMOST-GONER: the sockcap diagnostic scaffold — kept on purpose (see sockcap.ts header).
        async Lies_dump_socklog(w: TheC) {
            const H = this as House
            if (typeof window === 'undefined') return
            const role = H.Lies_role(w)
            if (role !== 'editor' && role !== 'runner') return
            // OFF by default — this scaffold accretes a jsonl per page-life under wormhole/_socklog/.
            //  It writes iff the sockcap tap was ARMED (Otro installs it on ?socklog / the 🪪 toggle /
            //   ?watch): sockcap_count() stays 0 on an un-armed tab, so this early-returns.  (Was gated on
            //    the URL ?socklog ALONE — which the 🪪 toggle doesn't set — so the toggle captured but never
            //     dumped.  Now consistent with the capture arm.)
            if (!sockcap_count()) return
            const now = Date.now()
            if (w.c.last_socklog && now - (w.c.last_socklog as number) < 30000) return
            w.c.last_socklog = now
            // ONLY WHEN THE RING MOVED (2026-09-16).  This beat used to rewrite the WHOLE ring every 10s
            //  whether or not a frame had arrived — on the owner's box an FSA write of the 524KB file took
            //   10.8s, and while it ran every Wormhole read on the tab queued behind it (the per-queue
            //    "writes run alone" rule, since made per-path).  A quiet tab now writes nothing; a busy one
            //     writes at most every 30s.  Signature = byte length + tail, so a rolled-but-same-size ring
            //      still counts as moved.
            const lines = sockcap_lines()
            const sig   = `${lines.length}:${lines.slice(-160)}`
            if (w.c.socklog_sig === sig) return
            w.c.socklog_sig = sig
            // name carries role + our prepub (the pub) so a fleet of runners writes distinguishable
            //  files (was role+bootid only — three flock runners were indistinguishable). 'anon' until
            //   the identity stands up.
            const pub  = (H as any).Lies_self?.(w)?.prepub ?? 'anon'
            const path = `wormhole/_socklog/${role}-${pub}-${SOCKCAP_BOOT}.jsonl`
            // Own single-slot holder (NOT the shared {rw_queue:1}): each beat REPLACES its one req
            //  via r() instead of i()-ing a fresh row.  Why this matters:
            //   • The overflow — this caller-side holder is serviced by an elvis to Wormhole (the
            //      Wormhole drain sweeps only its OWN wrapper queue, never this one), and the growing
            //       ring rides the oai match key so a bare oai() never reuses — it i()s a new req every
            //        beat.  i()-without-replace() grows X.z without bound (drop() only marks; compact()
            //         only reclaims dropped rows) → the 6000 "giant stuff" fatal.  r() rebuilds the
            //          collection down to the single current req, so it stays size 1.
            //   • A DISTINCT holder from Lies_dump_supply — replace()'s nested-transaction guard is
            //      per-container-C (replace_having), and Lies_heartbeat fires both dumps un-awaited on
            //       the same tick; two r()s on ONE C throw "nested replace() transactions".  Separate
            //        holders keep them independent.
            //   • Safe to replace this %req's ref — it carries no do_fn/child-reqs/oncelers (roai's
            //      warning), just rw_* data an elvis hands to Wormhole; the fresh ref re-fires the write.
            const rw   = w.oai({ rw_queue: 'socklog' })
            const req  = await rw.r({ req: 1 }, { rw_name: path, rw_op: 'write', rw_data: lines })
            H.i_elvis_req(w, 'Wormhole', 'rw_op', { req })
        },
        // Lies_dump_supply — persist the SUPPLY|HEIST pipeline trace (top_House().c.supply_trace, the
        //  Radio_trace ring: dial→open→transcode→first-feed→first-sound→starve + heist-open/serve/
        //   stall/done/release) to wormhole/_trace/<role>-<pub>-<boot>.jsonl, so its timestamped marks
        //    are readable off /app WITHOUT the relay.  This is the exfil that keeps working when the
        //     relay drops / the CPU burns: it rides the SAME rw_op:'write' → Wormhole path as
        //      Lies_dump_socklog, and a HEISTING tab runs on a LOCAL FSA share (Lies_book_needsfsa
        //       refuses the remoteWormhole proxy — "each read/write there crosses a relay hop"), so the
        //        write lands straight on disk via FSA, no relay hop.  Marks are timestamped at CREATE
        //         (Radio_trace stamps entry.t), so a throttled/CPU-delayed flush still preserves timing.
        //  Armed with the SAME localStorage flag as socklog (the 🪪 hatch toggle / ?socklog / ?watch) —
        //   but needs NO reload, since it reads M.c.supply_trace directly, not the sockcap socket tap.
        //    ~5s throttle; overwrites the per-page-life file each beat (the ring is capped at 300).
        async Lies_dump_supply(w: TheC) {
            const H = this as House
            if (typeof window === 'undefined') return
            if (!socklog_armed()) return
            // A PLAIN APP TAB MAY DUMP (2026-08-05).  This used to require role editor|runner, and Lies_role is
            //  undefined on a bare BigSoundland tab — which is exactly the tab a human HEISTS in.  So the marks
            //   piled up in memory and NOTHING ever reached wormhole/_trace/, silently: you armed the toggle,
            //    got no file, and had no way to tell that from "nothing happened".  socklog_armed() is already
            //     the real opt-in, so the role test was only ever belt-and-braces.  What we DO still exclude is
            //      a Lies inside a Story Run (the compiler-under-test — it is not the channel participant, and
            //       a Book must not accrete trace files), which is the actual thing the role gate was buying.
            if ((H as any).Lies_inside_story?.()) return
            const trace = (H.top_House().c.supply_trace as any[]) || []
            if (!trace.length) return
            const now = Date.now()
            if (w.c.last_supplylog && now - (w.c.last_supplylog as number) < 5000) return
            w.c.last_supplylog = now
            const pub  = (H as any).Lies_self?.(w)?.prepub ?? 'anon'
            // a bare app tab has no role — name it `app` rather than `undefined`, so a fleet of tabs still
            //  writes distinguishable files and the filename says which kind of tab produced the marks.
            const role = H.Lies_role(w) ?? 'app'
            const path = `wormhole/_trace/${role}-${pub}-${SOCKCAP_BOOT}.jsonl`
            const data = trace.map((c) => JSON.stringify(c)).join('\n')
            if (w.c.supplylog_sig === data.length + ':' + data.slice(-160)) return   // ring unmoved — no rewrite (see Lies_dump_socklog)
            w.c.supplylog_sig = data.length + ':' + data.slice(-160)
            // Own single-slot holder, r()-replaced each beat — same shape + rationale as
            //  Lies_dump_socklog (see its note): keeps this caller-side collection at size 1 instead of
            //   i()-ing a fresh row per beat into the "giant stuff" overflow.  DISTINCT holder from
            //    socklog's so the two un-awaited r()s on one tick don't trip replace()'s per-C nested guard.
            const rw   = w.oai({ rw_queue: 'supply' })
            const req  = await rw.r({ req: 1 }, { rw_name: path, rw_op: 'write', rw_data: data })
            H.i_elvis_req(w, 'Wormhole', 'rw_op', { req })
        },
        // Lies_keepalive — the channel keepalive: the three-state liveness watchdog + the ping cadence.
        //  Touches ONLY .c + the ws (the ping is ephemeral → books no %outbox/emit, so no snap-tree
        //   mutation), which is exactly why it is safe to fire from an independent setInterval and not
        //    only the belief loop.  Lies_heartbeat also calls it in-think (alongside the Lies_aim Brink);
        //     the 6s ping guard de-dups the two cadences.
        Lies_keepalive(w: TheC) {
            const H = this as House
            if (!H.Lies_channel_live(w)) return
            const now = Date.now()
            const peer = H.Lies_role(w) === 'editor' ? 'runner' : 'editor'
            const cp   = w.o({ channel_peer: peer })[0] as TheC | undefined
            // Three liveness states — reconnect ONLY on the last (a re-dial tears a live channel):
            //  • LIVE     — our ping came home recently (`last` fresh): nothing to do.
            //  • SLUGGISH — we've HEARD the peer (last_heard: ANY inbound frame, stamped by Lies_heard)
            //     but our ping isn't coming home (`last` stale): the peer is alive but think-quiesced.
            //      DO NOT reconnect — surface it on the Relay Brink; the ping cadence is the nudge.
            //  • DEAD     — nothing inbound at all past the window: the carrier really is gone → re-dial.
            //   Folding last+last_heard into `heard` is what kills the old self-flap: a half-open SEND
            //    leg freezes `last` while frames still arrive — that now reads SLUGGISH, never DEAD, so
            //     we no longer force-close a socket that is actively receiving mid-ghost_compile.
            const last  = Number(cp?.sc.last ?? 0)
            // fold in socket_heard — the OFF-think raw-arrival stamp (Lies_deliver_soon).  last/last_heard
            //  ride the beliefs mutex, so a think-starved-but-receiving tab (backgrounded editor under
            //   Chrome timer throttling) read as silent and got its LIVE socket re-dialed every ~30-90s.
            //    A frame that reached the ws IS the carrier working — never re-dial over think starvation.
            const heard = Math.max(last, Number(cp?.sc.last_heard ?? 0), Number(w.c.socket_heard ?? 0))
            // A peer that has NEVER ponged cannot go DEAD (2026-08-14).  On a prod page there is no
            //  editor at all — every Big*land tab wears machine-role runner and dials a channel to
            //   `editor`, and the only inbound it ever sees is the relay's own connect acks
            //    (role/hello_ok), which stamp socket_heard/last_heard and so ARMED this death-watch.
            //     20s later: DEAD → port.reconnect() → the WHOLE websocket torn, and the identity
            //      binding riding it went with it (two sockets, one prepub) — peering died every
            //       ~20s, which read as "the daemon is offline" on every prod tab.  `last` is the
            //        one stamp only a real pong writes, so it is the proof a channel ever EXISTED
            //         this page-life; without it there is nothing to resurrect, silence is the
            //          steady state, and the re-dial only destroys.  Hard socket closes still
            //           reconnect via the ws close path — this gates only the silence watchdog.
            if (last && heard && now - heard > DEAD_MS) {   // DEAD_MS/SLUGGISH_MS imported from runner_liveness.mjs
                if (!w.c.last_reconnect || now - (w.c.last_reconnect as number) > DEAD_MS) {
                    const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
                    if (port?.reconnect) {
                        w.c.last_reconnect = now
                        const msg = `⚠ channel DEAD — ${Math.round((now - heard) / 1000)}s silent, re-dialing`
                        H.tlog(`🛰 ${msg}`)
                        H.Lies_relay_note(w, msg, true)   // surface in the Relay Brink (was console-only)
                        port.reconnect()
                    }
                }
            } else if (heard && last && now - last > SLUGGISH_MS
                       && (!w.c.last_sluggish || now - (w.c.last_sluggish as number) > SLUGGISH_MS)) {
                w.c.last_sluggish = now
                H.Lies_relay_note(w, `◍ peer sluggish — ${Math.round((now - last) / 1000)}s since pong, still hearing it (not reconnecting)`, false)
            }
            // the grid presence beacon rides HERE (off-think), independent of the 6s ping-dedup return
            //  below: now ephemeral (books no %outbox/emit), so it's safe off the mutex and keeps firing
            //   when the runner's think quiesces — an idle runner that only pings would otherwise vanish
            //    from the editor's roster.  Runner-only + ~15s self-throttled inside Lies_advertise.
            ;(H as any).Lies_advertise(w)
            // editor: the mirror gap of the advertise note above — beacons PARK off-think
            //  (Lies_advertise_recv / Lies_pong touch only w.c.beacons) and only the IN-think
            //   Lies_runner_roster folds them to the snapped %Runner rows, so an IDLE editor's
            //    think-quiesce froze the roster while the channel stayed live: the rack decayed to
            //     "● connected — no identity / ◍ channel live · beacons stale" and dispatch held on
            //      "runners known but none live yet" over perfect transport.  This is the missing
            //       trickle: a beacon newer than the last fold WAKES a think (a wake, not a hold —
            //        nothing here needs to gate a snap).  Self-quenching: the fold stamps
            //         last_roster_fold, so steady state costs ~one think per beacon batch (~15s),
            //          and a silent grid costs nothing.
            if (H.Lies_role(w) === 'editor') {
                const fold = Number(w.c.last_roster_fold ?? 0)
                const beacons = (w.c.beacons ?? {}) as Record<string, any>
                for (const k in beacons)
                    if (Number(beacons[k]?.last_heard ?? 0) > fold) { H.i_elvisto(w, 'think'); break }
            }
            if (w.c.last_ping && now - (w.c.last_ping as number) < 6000) return
            w.c.last_ping = now
            // RETRY AN UNACKNOWLEDGED HELLO (2026-09-10 — the lost identity bind; the full account sits
            //  beside `send_hello` at the channel standup).  The latch is cleared on every (re)open and
            //   stamped by `hello_ok`, so this fires ONLY while our identity bind is genuinely missing and
            //    stops itself the moment it lands.  Rides the existing 6s ping cadence rather than adding
            //     a timer, so a tab that never binds costs one frame per keepalive, not a spin.
            //  Sits BEFORE Lies_ping deliberately: a ping is `to:'editor'` (a ROLE) and will be answered
            //   `to:<our prepub>` (an IDENTITY), so there is no point asking for a pong we cannot receive.
            // The counting and the loud escalation live INSIDE send_hello, past its readyState gate, so a
            //  skipped attempt during the connect window is not counted as a failed try.
            // HELLO_GRACE: leave one generous round trip before calling a hello lost. The relay verifies
            //  a signature before it answers, so an ack is not instant, and a retry that beats it home
            //   just burns a second seat dodge for nothing.
            const HELLO_GRACE = 3000
            // ⚠ AND IT MUST GIVE UP.  Written without a cap first, which is the same unbounded-trickle
            //  shape this codebase keeps getting bitten by: if `hello_ok` never lands, this re-sent for
            //   ever.  Cap it, and SAY SO when it stops — a silent surrender is unfindable later.
            const HELLO_TRIES = 6
            if (H.Lies_channel_live(w) && !w.c.hello_ok_at
                && now - Number(w.c.hello_sent_at ?? 0) > HELLO_GRACE
                && Number(w.c.hello_tries ?? 0) < HELLO_TRIES
                && typeof (w.c as any).lies_send_hello === 'function')
                void (w.c as any).lies_send_hello(true)
            H.Lies_ping(w)
        },
        Lies_ping(w: TheC) {
            const H = this as House
            if (!H.Lies_channel_live(w)) return
            // A MUSIC PAGE PINGS NOBODY (2026-09-11 night).  Its peer role is 'editor' by the
            //  `role === 'editor' ? 'runner' : 'editor'` fork at standup, so every humdinger on the box
            //   pinged the editor every 5s and the editor dropped each one — `🛰☠ deliver: no Pier for
            //    ping from=player to=editor` in the owner's console, one line a minute, forever.  The
            //     player's channel exists for runner_ask diagnostics, which the CLI addresses by prepub;
            //      the keepalive it needs is the socket's own.  A runner keeps pinging (the editor's
            //       liveness badge reads the pong); an editor keeps pinging its runners.
            if (H.Lies_humdinger(w) && H.Lies_role(w) !== 'editor' && H.Lies_role(w) !== 'runner') return
            // a runner stamps its addressable prepub (the hello-bind identity = Lies_self) on the ping:
            //  the 5s ping is a faster, identity-robust liveness pulse than the 15s advertise, so the editor
            //   keeps the runner's roster row fresh off the heartbeat (Lies_pong) — even between advertises,
            //    and even for a runner that pings before its first advertise lands.
            //  A HUMDINGER room stamps NO `from`: Lies_pong mints a roster beacon from a ping's `from`
            //   alone (the "minimal ready beacon if first-heard" path), so an end-user music page would
            //    enroll itself as a runner every 5s even though it never advertises — the exact leak that
            //     put someone's /BigSoundland into the editor's dispatch pool.  Ping still fires (it feeds
            //      this page's OWN reconnect watchdog, like an editor's from-less ping); it just no longer
            //       announces WHO, so nothing enrolls.  Advertise is the sole enrollment authority.
            const from = (H.Lies_role(w) === 'runner' && !H.Lies_humdinger(w)) ? H.Lies_self(w)?.prepub : undefined
            // boot = this page-life's id, riding every ping (both roles — it names an INCARNATION,
            //  not an identity, so it enrolls nothing; the HUMDINGER leak was `from`, not this).
            //   The hearer's Lies_pong compares it per-Pier and resets a reborn peer's stream.
            ;(H as any).Peeroleum_send_consumer(w, 'ping', { t: Date.now(), boot: SOCKCAP_BOOT, ...(from ? { from } : {}) })
        },
        Lies_pong(w: TheC, fr: any) {   // echo a received ping straight back — AND the ping itself is
                                        //  proof the peer is alive, so stamp last_heard.  This is the
                                        //   liveness signal that survives a HALF-OPEN carrier: our own
                                        //    ping may be gated off (channel_live false → no pong comes
                                        //     home → `last` freezes), but we still HEAR the peer's pings,
                                        //      so the badge reads live off inbound traffic instead of
                                        //       going dark until the 20s watchdog re-dials.  In the snap,
                                        //        a fresh last_heard beside a stale `last` IS the half-open
                                        //         diagnosis, legibly — no off-snap connection-ref guessing.
            const H = this as House
            // Echo ADDRESSED to the pinger when it identified itself (roles-divide/addresses-deliver,
            //  Cluster_spec §3.2a/b): a role-slot pong (`to:"runner"`) is ONE relay binding, so with two
            //   runners the other one eats every pong — the starved runner's RTT slot freezes, its 20s
            //    watchdog reads DEAD, and it tears down + re-dials a perfectly healthy socket (the
            //     2026-07-05 flap: 3 sockets in 3 minutes).  The ping's `from` carries the pinger's live
            //      prepub; editor-side, promote its Pier and answer IT.  Role broadcast stays for the
            //       runner→editor direction (one editor per relay) and an identity-less pinger.
            const pinger = String(fr?.from ?? '').trim()
            // SIGN the echo with our own prepub, exactly as the ping is signed.  A pong used to carry only
            //  `t`, so a role-broadcast ping (`to:"runner"`, correct — the editor wants ANY of that kind)
            //   came home as N indistinguishable pongs and Lies_pong_recv had no way to say WHICH runner
            //    answered: one editor ping → two runners → two pongs, both filed in the single aggregate
            //     slot, last writer wins (the 2026-08-04 socklog).  This is the mirror of the fix above —
            //      that one gave the addressed direction its `to`, this gives the broadcast direction its
            //       `from`, so a fan-out answer is still individually attributable.
            //  Same HUMDINGER guard as Lies_ping: an end-user music page must never announce WHO on the
            //   heartbeat (that leak once enrolled a /BigSoundland into the editor's dispatch pool).  It
            //    costs nothing here — attribution only ever REFINES an existing roster row, it can't mint
            //     one; advertise remains the sole enrollment authority.
            const me = (H.Lies_humdinger(w) ? undefined : H.Lies_self(w)?.prepub)
            const echo = { t: fr?.t, ...(me ? { from: me } : {}) }
            if (H.Lies_role(w) === 'editor' && /^[0-9a-f]{16}$/.test(pinger) && (H as any).Lies_runner_pier(w, pinger))
                (H as any).Peeroleum_send_to(w, pinger, 'pong', echo)   // echo first — keep the peer's RTT honest
            else
                (H as any).Peeroleum_send_consumer(w, 'pong', echo)
            const peer = H.Lies_role(w) === 'editor' ? 'runner' : 'editor'
            // ── boot-epoch (the reconnect-seq-collision cure, Lies-channel half): the ping carries
            //  the pinger's page-life id.  A CHANGED boot on a Pier we hold stream state for = the
            //   peer RELOADED — its per-Pier seqs restarted, and our inbox's finished %unemit
            //    history would silently swallow every reused (seq,type): the 20s wormhole mute.
            //     Reset the stream (Peeroleum_reset_handshake — %Ud kept) so the reborn peer books
            //      fresh; first-heard boots just stamp.  The swarm channel's swarm_hi is the twin.
            {
                const boot = String(fr?.boot ?? '')
                if (boot) {
                    const from2 = String(fr?.from ?? '').trim()
                    const bp = peer === 'runner'
                        ? (/^[0-9a-f]{16}$/.test(from2)
                            ? (H as any).Lies_runner_pier(w, from2)
                            : (w.o({ Peering: 1 })[0] as TheC | undefined)?.o({ Pier: 1, pub: 'runner' })[0])
                        : (w.o({ Peering: 1 })[0] as TheC | undefined)?.o({ Pier: 1, pub: 'editor' })[0]
                    if (bp) {
                        if (bp.c.peer_boot && bp.c.peer_boot !== boot) {
                            console.warn(`🛰↻ ${peer} REBORN (boot ${String(bp.c.peer_boot).slice(0, 6)}→${boot.slice(0, 6)}) — resetting its stream so fresh seqs book fresh`)
                            ;(H as any).Peeroleum_reset_handshake?.(bp)
                        }
                        bp.c.peer_boot = boot
                    }
                }
            }
            w.oai({ channel_peer: peer }, { last_heard: Date.now() })      // oai: in-place merge, no transacting window (cf. pong_recv's roai)
            // editor: a runner's ping carries its prepub → keep THAT runner's roster liveness fresh off the
            //  5s heartbeat, not only the 15s advertise.  Off-think (no mutex held on the ephemeral route):
            //   touch ONLY w.c.beacons (pure .c, like Lies_advertise_recv); the in-think Lies_runner_roster
            //    names it + folds it to the snapped %Runner.  MERGE — never clobber a real advertise beacon's
            //     book/engaged; only bump last_heard (mint a minimal ready beacon if first-heard).
            if (peer === 'runner') {
                const from = String(fr?.from ?? '').trim()
                if (from) {
                    const beacons = (w.c.beacons ??= {}) as Record<string, any>
                    if (beacons[from]) beacons[from].last_heard = Date.now()
                    else beacons[from] = { last_heard: Date.now(), ready: true }
                }
            }
            w.bump_version()                                                // wake the .ob() readers (Runner Brink, Langui card)
        },
        async Lies_pong_recv(w: TheC, fr: any) {   // our ping came home — the channel is proven
            const H = this as House
            const rtt = Date.now() - (fr?.t ?? Date.now())
            const peer = H.Lies_role(w) === 'editor' ? 'runner' : 'editor'
            // The editor↔runner channel always crosses the relay↔relay bridge, so this round-trip
            //  is the BRIDGED time — a local-relay delivery would never reach this pong path.
            // roai, not oai: oai merges rtt/last in place and bumps only the %channel_peer child's
            //  own version — which Liesui's badge $effect doesn't track (it keys off w:Lies via
            //   examining/watch_c).  roai drops+recreates the child, bumping w:Lies, so the $effect
            //    re-runs and the badge's "● runner 414ms" actually ticks instead of freezing.
            //  %channel_peer stays deliberately AGGREGATE and role-keyed: "a pong came home from
            //   somebody of that kind" is a CARRIER fact (our send leg works), and the keepalive
            //    watchdog is right to read it that way — one live runner is enough to prove the socket.
            //     Attribution is a different question, answered below.
            await w.roai({ channel_peer: peer }, { rtt, last: Date.now() })
            // PER-RUNNER attribution: file this round-trip on the %Runner roster row of whoever actually
            //  answered.  The roster is already 1:1 with the runners (Lies_runner_roster) and is where the
            //   rack reads — so a fleet's RTTs land in the one place that has room for N of them, instead
            //    of N runners overwriting one aggregate slot.  Volatile timing rides `.c` off-snap, the
            //     rule the roster sets for last_heard/sent, so the ~5s heartbeat never churns the snap.
            //  NEVER mints: `o`, not `oai`.  An unknown prepub is simply not attributed — advertise is the
            //   sole enrollment authority (the HUMDINGER leak), and a pong must not be a back door to it.
            const who = String(fr?.from ?? '').trim()
            if (H.Lies_role(w) === 'editor' && /^[0-9a-f]{16}$/.test(who)) {
                const rn = w.o({ Runner: who })[0] as TheC | undefined
                if (rn) { rn.c.rtt = rtt; rn.c.last = Date.now(); w.bump_version() }
            }
        },

        // ── advertise — a runner-on-the-grid announces itself to the editor (the bootstrap
        //   coordinator).  This is the GRID-layer half: identity (Auto) → reachable → on the grid.
        //   The editor's roster is what a foreman (or a punter) later picks a runner from; for now
        //    it just lights a Runner Brink per known pub.  Role-addressed to 'editor' (the relay
        //     fans every runner→editor frame to the one editor socket; the `from` prepub says WHO),
        //      so it works for N runners even before per-pub to:<pub> dispatch lands.
        // Lies_advertise — runner emit, throttled ~8s, piggy-backed on the keepalive cadence so it
        //  rides the same independent timer that survives a think-quiesce.  No identity (a ?B= runner
        //   with no ?I) ⇒ nothing to advertise AS (the roster keys on prepub) → skip.
        Lies_advertise(w: TheC) {
            const H = this as House
            if (H.Lies_role(w) !== 'runner') return
            // an end-user Big*land room is machine-role runner but must NOT enter the editor's dispatch
            //  pool — one beacon enrolls it durably (Lies_runner_roster names every sender role:runner),
            //   then Story runs land on someone's music page.  Lies_humdinger is the whole gate.
            //  …UNLESS it is a diagnostic-armed room (Lies_player_seen, 2026-08-08): then it DOES beacon,
            //   carrying `player:1`, and the roster stamps `role:'player'` — visible + addressable, and
            //    excluded from every dispatch query by that role VALUE rather than by silence. The dispatch
            //     harm the original gate prevents is preserved exactly; only the blindness is lifted.
            if (H.Lies_humdinger(w) && !H.Lies_player_seen(w)) return
            if (!H.Lies_channel_live(w)) return
            // WHO we advertise AS must be the prepub the relay HELLO bound us under — else the editor
            //  addresses to:<pub> nobody is bound to and the relay drops it.  Lies_self resolves that exact
            //   identity: Clustation_self (the ?I= %Identity) when present, ELSE the stashed/env cluster key
            //    behind the hello (prepubOf(cluster_idento.pub)).  Gating on Clustation_self ALONE stranded
            //     every stashed/env-key runner (booted ?B= with no ?I=): it hello-binds + is fully addressable,
            //      yet never advertised, so the editor's roster stayed empty and dispatch fell back to BROADCAST
            //       (the "both runners ran it" regression).
            const self = (H as any).Lies_self?.(w) as { prepub: string } | undefined
            if (!self?.prepub) return
            // Honour the channel_up divergence gate (Robustness_plan Organ 4/H5): if the prepub we'd
            //  advertise ≠ the one the relay hello-bound us under, publishing it makes us a black hole
            //   (the editor addresses to:<us> a socket bound elsewhere) — better silent than misrouting.
            if (w.c.identity_diverged) return
            const now = Date.now()
            // The beacon's MATERIAL facets — what the editor's roster + allocator (Lies_dispatch_target)
            //  act on: book (a Book running), engaged (this runner's live lease-holder — dispatch SKIPS an
            //   engaged runner and tiers by it), ac (AudioContext unlocked — a needAC run prefers it).  A
            //    CHANGE to any of the three JUMPS the ~15s throttle, so a tap-for-sound / run start|end /
            //     lease take|release reaches the editor within a keepalive tick, not up to 15s.  Steady
            //      state (nothing changed) still beacons at ~15s — the sig-compare is the only gate added.
            // Read every self-facet from its live source ONCE (RUNNER_FACETS is the single list; `read`
            //  names each source).  The SIG is the self-facets joined — a CHANGE to any JUMPS the ~15s
            //   throttle, so a tap-for-sound / run start|end / lease take|release reaches the editor within
            //    a keepalive tick, not up to 15s.  `ready` has no read (always 1) so it's out of the sig and
            //     never trips the throttle; steady state (nothing changed) still beacons at ~15s.
            const vals: Record<string, any> = {}
            for (const f of RUNNER_FACETS) if (f.read) vals[f.k] = f.read(H, w)
            const sig = RUNNER_FACETS.filter(f => f.read).map(f => f.kind === 'flag' ? (vals[f.k] ? 1 : 0) : (vals[f.k] ?? '')).join('|')
            if (sig === w.c.last_adv_sig && w.c.last_advertise && now - (w.c.last_advertise as number) < 15000) return
            w.c.last_advertise = now
            w.c.last_adv_sig = sig
            // Encode the self-facets onto the wire: a text always rides (even '' — book/engaged); a flag
            //  rides as 1-or-omitted (keeps the frame small — ac/fsa).  ready:1 is the reachability bit.
            //   (No favourite_client on the beacon: the editor sources it from the Waft:Cluster/%HostedIdentity
            //    registry — advertise_recv reads hi.sc.favourite_client and ignores any wire copy.)
            const facets: Record<string, any> = {}
            for (const f of RUNNER_FACETS) { if (!f.read) continue; if (f.kind === 'text') facets[f.k] = vals[f.k]; else if (vals[f.k]) facets[f.k] = 1 }
            // Carry our FULL pub beside the prepub (Robustness_plan Organ 4, part 3): `from` stays the
            //  prepub (the routing key the editor's roster is built on), and `pub` lets the editor mint a
            //   grant whose `for` is a VERIFIABLE full pub (form-matches `by`) instead of an unverifiable
            //    16-hex string.  prepub = prepubOf(pub) so they never disagree; an OLD editor ignores the
            //     extra key (grants the prepub as before — feature-detected, fully back-compatible).
            const full_pub = H.Lies_cluster_idento(w)?.pub
            // `player:1` rides BESIDE the facets, not inside RUNNER_FACETS, deliberately: it is a durable
            //  fact about WHAT THIS TAB IS, not a live facet that can flip — so it must not enter the
            //   throttle sig (a sig key that never changes is dead weight) and must not be clearable by a
            //    going-cold beacon's facet-omission (which would silently promote a player to runner and
            //     put a music page back in the dispatch pool — the exact leak).  Same shape as `pub`.
            const player = H.Lies_player_seen(w) ? 1 : 0
            // `hacker:1` rides beside `player:1` and is the same SHAPE of fact — durable, out of the
            //  throttle sig, never cleared by omission.  It is a SUB-KIND, not a second role: the row's
            //   role stays 'player' so every dispatch filter still excludes it by construction.  Without
            //    it the census can only say "someone's music page" about a code room, which is a census
            //     that lies — and an instrument that mislabels is one you stop trusting.
            const hacker = H.Lies_role(w) === 'hacker' ? 1 : 0
            ;(H as any).Peeroleum_send_consumer(w, 'advertise', { from: self.prepub, ...(full_pub ? { pub: full_pub } : {}), ready: 1, ...(player ? { player: 1 } : {}), ...(hacker ? { hacker: 1 } : {}), ...facets })
        },
        // Lies_ac_nudge — the Sound Brink calls this the instant a gesture unlocks (or an init settles)
        //  the AudioContext, so the runner re-advertises ac:1 to the editor NOW rather than waiting for
        //   the next ~5s keepalive to notice the flip (Lies_advertise's ac_changed jump).  Self-locates
        //    w:Lies — the Sound face's own `w` isn't the channel world — and clears the throttle so the
        //     re-advertise fires this beat; a no-op off a runner channel (advertise is runner-gated).
        Lies_ac_nudge() {
            const H = this as House
            const w = ((H.o({ A: 'Lies' })[0] ?? H.top_House().o({ A: 'Lies' })[0]) as TheC | undefined)?.o({ w: 'Lies' })[0] as TheC | undefined
            if (!w) return
            w.c.last_advertise = 0                 // bypass the 15s beacon throttle
            ;(H as any).Lies_advertise(w)
        },

        // ── Page Lifecycle warmth — the OTHER half of runner warmth (SoundSystem.keep_awake pins the tab
        //   "playing media"; THIS closes the gap when the browser freezes/backgrounds it anyway).  A frozen
        //    tab's setInterval keepalive PAUSES: it stops pinging, `now` stalls, and on the far side the
        //     editor's roster ages this runner toward silent.  Two Page-Lifecycle events, listened for ONCE
        //      per channel (both roles; the advertise halves self-gate to runner):
        //   • resume / visibilitychange→visible — we're back: clear the ping/advertise throttles and run one
        //      keepalive pass NOW (it re-dials if the sleep outran DEAD_MS — `now` jumps past it on wake — else
        //       it re-pings + re-advertises), plus an explicit reconnect if the ws didn't survive the sleep.
        //   • freeze — about to suspend: a last-gasp cold advertise so the editor drops our grant THIS beat
        //      instead of inferring it ~45s later, and dispatch stops ringing a runner that can't answer.
        //  Listeners are never removed — same tab-lifetime as the keepalive setInterval that never clears.
        Lies_lifecycle_hook(w: TheC) {
            const H = this as House
            if (typeof document === 'undefined' || !document.addEventListener) return
            if (w.c.lifecycle_hooked) return
            w.c.lifecycle_hooked = true
            const back = () => {
                const port = (w.o({ transport: 1, type: 'websocket' })[0] as TheC | undefined)?.c.port as any
                // socket didn't survive the sleep → re-dial NOW (on_open re-announces); don't wait out scheduleRedial.
                if (port?.ws && port.ws.readyState !== WebSocket.OPEN && port.reconnect) { try { port.reconnect() } catch { /* redial races on its own */ } }
                // survived (or racing the redial) → un-throttle + one keepalive pass: watchdog re-dials a sleep
                //  that outran DEAD_MS, else it re-pings + re-advertises so the editor re-lists us within a beat.
                w.c.last_ping = 0; w.c.last_advertise = 0
                try { (H as any).Lies_keepalive(w) } catch { /* next tick */ }
            }
            document.addEventListener('resume', back)                                 // Page Lifecycle: un-frozen
            document.addEventListener('visibilitychange', () => {                      // the reliably-fired twin
                if (document.visibilityState === 'visible') back()
            })
            document.addEventListener('freeze', () => { try { (H as any).Lies_going_cold(w) } catch { /* suspending */ } })
        },
        // Lies_going_cold — the 'freeze' last gasp.  The browser is about to SUSPEND this tab (a backgrounded
        //  phone/laptop runner): the keepalive setInterval pauses, so pings stop and the editor would keep us in
        //   the dispatch pool for up to LIVE_MS (45s) — a blind window where a click rings a runner that can't
        //    answer.  Beat it: ONE advertise with ready:0 → Lies_advertise_recv parks a not-ready beacon, the
        //     in-think roster clears r.sc.ready (line ~1252), and the pickers (dispatch_target/preempt_target)
        //      skip a not-ready runner THIS beat.  Runner-only (advertise is); SYNCHRONOUS (freeze is the last
        //       code before suspend — no next tick to defer to); best-effort (a send that doesn't flush before
        //        suspend is no worse than the old silent-timeout).  Sent RAW (not via Lies_advertise) so it
        //         bypasses the sig/throttle; resume's back() clears last_advertise, so ready:1 restores on wake.
        Lies_going_cold(w: TheC) {
            const H = this as House
            if (H.Lies_role(w) !== 'runner') return
            // never advertised (humdinger room) ⇒ no cold beacon either — nothing to clear.  A
            //  diagnostic-armed player DID advertise, so it must be able to go cold too, or its row
            //   would read live for 45s after the tab closes.
            if (H.Lies_humdinger(w) && !H.Lies_player_seen(w)) return
            if (!H.Lies_channel_live(w)) return
            const self = (H as any).Lies_self?.(w) as { prepub: string } | undefined
            if (!self?.prepub) return
            // ready:0 with every facet OMITTED: advertise_recv folds a not-ready beacon with all facets
            //  cleared (a missing text reads '', a missing flag reads false), so the roster drops the grant
            //   THIS beat — and adding a facet never touches this line (it clears by omission, per RUNNER_FACETS).
            ;(H as any).Peeroleum_send_consumer(w, 'advertise', { from: self.prepub, ready: 0 })
        },

        // Lies_advertise_recv — the runner→editor presence beacon lands here, on the EPHEMERAL route,
        //  which dispatches OFF-think (no mutex held).  So this does the bare minimum that's lock-safe:
        //   park the beacon on w.c.beacons (pure .c, no snap-tree mutation).  The in-think Lies_runner_roster
        //    (a Lies_aim do-pass, under the mutex) folds it into the durable registry + the SNAPPED %Runner,
        //     where minting a snapped particle is safe.  The route's feebly_ponder nudges that think, so a
        //      fresh runner appears within the tick; the ~15s cadence keeps it refreshed.  (Keyed by prepub,
        //       the latest beacon per runner overwrites — bounded by the fleet size, GC'd when it goes stale.)
        Lies_advertise_recv(w: TheC, fr: any) {
            const H = this as House
            if (H.Lies_role(w) !== 'editor') return
            const from = String(fr?.from ?? '').trim()
            if (!from) return
            // Park the beacon: last_heard + each facet decoded per RUNNER_FACETS (text → value-or-'',
            //  flag → boolean).  favourite_client is NOT read from the wire — it's a registry-only fact
            //   (Waft:Cluster/%HostedIdentity), folded by the projection.  Beacon key order is irrelevant
            //    here (pure .c, never encoded); only the snapped %Runner the roster mints carries order.
            const beacons = (w.c.beacons ??= {}) as Record<string, any>
            const b: Record<string, any> = { last_heard: Date.now() }
            for (const f of RUNNER_FACETS) b[f.k] = f.kind === 'text' ? (fr?.[f.k] ? String(fr[f.k]) : '') : !!fr?.[f.k]
            if (fr?.pub) b.pub = String(fr.pub)   // the runner's FULL pub (Organ 4 part 3) — prepubOf(pub) === from
            if (fr?.player) b.player = 1          // a diagnostic-armed end-user room: seen, never dispatched
            if (fr?.hacker) b.hacker = 1          // …and this one is a CODE room, not a music page
            beacons[from] = b
            // no snap mutation, no bump here — the in-think projection owns the snapped tree.
        },

        // Lies_runner_roster — the editor's live VIEW of the grid, projected IN-THINK (a Lies_aim do-pass,
        //  under the mutex) from two sources: the durable Waft:Cluster/%HostedIdentity directory (WHO is a
        //   runner) and the off-think advertise beacons parked on w.c.beacons (each runner's latest live
        //    state).  Mints ONE snapped w:Lies/%Runner per registered runner — 1:1 with the registry — so the
        //     editor's SNAP legibly carries who it talks to and what each is doing, not just the oblique
        //      single-pair %channel_peer.  Volatile timing rides OFF-snap (.c.last_heard / .c.sent) so the
        //       ~15s beacon doesn't churn the snap; the PROVEN facets (ready|book|engaged) ride snapped and
        //        flip only on a real transition.  A runner LEAVES the roster only when its registry entry is
        //         forgotten (the directory is authority); going silent just lapses its live grant (clears
        //          ready|book|engaged) while the identity stays known — that's the "only grants are lost"
        //           whittle.  Minting|dropping a snapped particle is safe here under the mutex.
        Lies_runner_roster(w: TheC, cluster: TheC) {
            const H = this as House
            if (H.Lies_role(w) !== 'editor') return
            const now = Date.now()
            w.c.last_roster_fold = now   // quenches the keepalive's beacon-newer-than-fold think nudge
            const beacons = (w.c.beacons ?? {}) as Record<string, { last_heard: number, pub?: string, ready?: boolean, book?: string, engaged?: string, ac?: boolean, fsa?: boolean }>
            let changed = false
            // a beacon from a never-seen runner NAMES it in the durable registry (role:runner).
            //  The beacon carries no authority over favourite_client — left untouched (registry-only).
            for (const pub of Object.keys(beacons)) {
                const hi = cluster.oai({ HostedIdentity: pub }) as TheC
                // A PLAYER IS NOT A RUNNER (2026-08-08).  `player:1` on the beacon means a diagnostic-armed
                //  end-user room: it must be SEEN (addressable for ping/dump/poke) but must NEVER be
                //   dispatched a Book — the owner: "they aren't free to borrow test runners like the runners
                //    are."  Every dispatch query filters `role === 'runner'`, so this role VALUE is the whole
                //     exclusion, enforced at the one place a role is ever stamped.
                //  The transition is one-way on purpose: a row that has been a player STAYS a player even if
                //   a later beacon arrives without the flag (a going-cold beacon omits facets, and a
                //    disarmed tab stops beaconing entirely rather than beaconing as a runner).  Promoting a
                //     music page back into the dispatch pool is the exact leak this whole gate exists to
                //      prevent, so it may not happen by omission.
                const want_role = (beacons[pub]?.player || hi.sc.role === 'player') ? 'player' : 'runner'
                if (hi.sc.role !== want_role) { hi.sc.role = want_role; changed = true }
                // The SUB-KIND, snapped beside the role so the census can say WHAT a player row is.
                //  Sticky like the role and for the same reason (a going-cold beacon omits facets), and
                //   deliberately a separate key: nothing may branch dispatch on it, only presentation.
                if (beacons[pub]?.hacker && hi.sc.kind !== 'hacker') { hi.sc.kind = 'hacker'; changed = true }
                // Record the runner's FULL pub (Organ 4 part 3) beside its prepub key, so a grant we mint
                //  for it carries a verifiable `for` (prepubOf(pub) === the HostedIdentity key).  Durable
                //   identity fact, not a live facet — set once, never cleared on silence.
                const fp = beacons[pub]?.pub as string | undefined
                if (fp && hi.sc.pub !== fp) { hi.sc.pub = fp; changed = true }
            }
            // ONE snapped Runner per registered runner: mirror the durable identity, fold the live beacon.
            const runners = (cluster.o({ HostedIdentity: 1 }) as TheC[]).filter(h => h.sc.role === 'runner')
            const known   = new Set<string>()
            for (const hi of runners) {
                const pub = hi.sc.HostedIdentity as string
                known.add(pub)
                const r = w.oai({ Runner: pub }) as TheC                    // snapped: the editor's view of this runner exists
                // durable identity, mirrored from the registry (Brink + allocator both read this one place)
                if (hi.sc.favourite_client) { if (r.sc.favourite_client !== hi.sc.favourite_client) { r.sc.favourite_client = String(hi.sc.favourite_client); changed = true } }
                else if (r.sc.favourite_client) { delete r.sc.favourite_client; changed = true }
                // the FULL pub (Organ 4 part 3): mirror registry → row so Lies_grant_wormhole can mint a
                //  grant whose `for` is verifiable.  Absent for an OLD runner (no `pub` on its beacon).
                if (hi.sc.pub) { if (r.sc.pub !== hi.sc.pub) { r.sc.pub = String(hi.sc.pub); changed = true } }
                // live beacon → off-snap last_heard + the snapped proven facets.  Bump on a last_heard
                //  ADVANCE too (changed=true): it's .c (off-snap) so the bump only wakes the rack's $effect
                //   to refresh the heard-age — it adds NOTHING to the snap, so no churn.  Without it, a
                //    steadily-live runner re-advertising the same state never bumps and the row falsely
                //     flips to "silent" once the rack's cached heard ages past the window.
                const b = beacons[pub]
                if (b && b.last_heard > Number(r.c.last_heard ?? 0)) { r.c.last_heard = b.last_heard; changed = true }
                const live = Number(r.c.last_heard ?? 0) > 0 && now - Number(r.c.last_heard) < LIVE_MS
                if (live && b) {
                    // Project each facet per RUNNER_FACETS, IN its declared order (= the snap's sc-key order,
                    //  since the encoder walks sc in insertion order): a flag lands 1-or-absent, a text lands
                    //   value-or-absent, and a beacon that dropped a facet clears it — so the snapped %Runner
                    //    never lies about a runner's live state.  A `book` set means a dispatched call
                    //     connected → ▶, so it also clears the ☎ (r.c.sent).
                    const sc = r.sc as any
                    for (const f of RUNNER_FACETS) {
                        const v = (b as any)[f.k]
                        if (f.kind === 'flag') { if (v) { if (sc[f.k] !== 1) { sc[f.k] = 1; changed = true } } else if (sc[f.k]) { delete sc[f.k]; changed = true } }
                        else                   { if (v) { if (sc[f.k] !== v) { sc[f.k] = v; changed = true } } else if (sc[f.k]) { delete sc[f.k]; changed = true } }
                        if (f.k === 'book' && v) delete r.c.sent
                    }
                } else if (!live) {
                    // silent past the window — clear the live claims so the snap never lies that an unheard
                    //  runner is still ready|running.  Identity persists (unless anonymous, GC'd just below).
                    const sc = r.sc as any
                    if (RUNNER_FACETS.some(f => sc[f.k])) { for (const f of RUNNER_FACETS) delete sc[f.k]; changed = true }
                    if (b) delete beacons[pub]   // expired beacon consumed
                    // EPHEMERAL-identity GC — the "two runners, like before" leak-stop.  An ANONYMOUS runner
                    //  (no durable favourite_client binding) that isn't live is cruft: a prior session booted a
                    //   fresh cluster identity (?I=new / a re-minted stashed key), advertised once, and left a
                    //    role:runner entry the "never forgotten" registry kept forever — so the rack showed dead
                    //     ghosts beside the one live runner.  FORGET it (registry entry + its %Runner row).  A
                    //      BOUND runner (a client's favourite) is KEPT as 'offline' — that relationship is the
                    //       whole reason to remember it durably.  Skip one with a ☎ in flight (r.c.sent).  Self-
                    //        heals: a genuinely-live runner re-advertises within ~15s and re-registers; a dead one
                    //         never returns.  (The full durable directory / session-roster split is task #8.)
                    if (!hi.sc.favourite_client && !r.c.sent) { cluster.drop(hi); known.delete(pub); w.drop(r); changed = true }
                }
            }
            // a Runner LEAVES only when its registry entry is forgotten — the directory is the authority.
            for (const r of w.o({ Runner: 1 }) as TheC[]) if (!known.has(r.sc.Runner as string)) { w.drop(r); changed = true }
            // the transport reaper — a promoted Pier (Lies_runner_pier, the addressed transport minted on
            //  dispatch) is SESSION machinery: once its runner has been silent past PIER_CULL_MS it is an
            //   address to nobody, so reap it.  Only the transport lets go — the durable %HostedIdentity
            //    (directory) and the %Runner row (identity view; its live claims already lapsed at LIVE_MS)
            //     both stay — and it lets go at the same age the rack culls the icon from display.
            //      Re-promotion on the next dispatch is one oai (trust-everything-v1, no handshake) and the
            //       reliable carrier books straight (no inseq cursor to wedge), so a cull costs nothing.
            //        promoted_at covers a Pier rung toward a runner that never answered (a probe at a stale
            //         directory entry) — heard-time alone would reap it before the call stopped ringing.
            const peering = w.o({ Peering: 1 })[0] as TheC | undefined
            if (peering) for (const pier of (peering.o({ Pier: 1 }) as TheC[])) {
                const pub = pier.sc.pub as string | undefined
                if (!pub || pub === 'runner' || pub === 'editor') continue   // the role Pier IS the channel — never reaped here
                const heard = Number((w.o({ Runner: pub })[0] as TheC | undefined)?.c.last_heard ?? 0)
                const rung  = Number(pier.c.promoted_at ?? 0)
                if (now - Math.max(heard, rung) <= PIER_CULL_MS) continue
                peering.drop(pier); changed = true
            }
            if (changed) w.bump_version()
            H.Lies_drain_runs(w)    // a freed runner may release a held (exhausted-queue) job — drive in-think
            H.Lies_drain_rungo(w)   // a now-live runner takes a rungo HELD through the post-reconnect fold lag
            H.Lies_ledger_broadcast(w)   // and catches up the whole GhostLedger (per-runner head-guard → no-op if already current)
        },

        // Lies_favoured_runner — the C1 lookup: which runner is reserved as THIS client's?  Scan the
        //  Waft:Cluster/%HostedIdentity registry for the entry that favours `client` (default: our own
        //   prepub) and return its pub — the to:<prepub> dispatch target (feed Lies_send_become_book's
        //    `to`).  Read-only: no frame, no receiver.  The favour is a DURABLE registry fact on the
        //     runner's Waft:Cluster/%HostedIdentity — written there directly, never mirrored off the
        //      beacon; the client just looks up who favours it.
        Lies_favoured_runner(w: TheC, client?: string): string | undefined {
            const H = this as House
            const me = client ?? (H as any).Clustation_self?.()?.prepub
            if (!me) return undefined
            const cluster = w.o({ Waft: 'Cluster' })[0] as TheC | undefined
            const hi = (cluster?.o({ HostedIdentity: 1 }) as TheC[] | undefined)?.find(h => h.sc.favourite_client === me)
            return hi?.sc.HostedIdentity as string | undefined
        },

        // Lies_dispatch_target — choose ONE runner for a click-to-run, so a job stops BROADCASTING to the
        //  whole grid (the "two runners both ran it" bug).  Walks the Waft:Cluster directory (the durable,
        //   TRUSTED identities — role:runner) in order, reading live busy/favour off the %Runner roster.  The
        //    owner's policy: go down the registry, take the LATEST trusted runner that ISN'T busy, PREFERRING
        //     one not reserved as another client's favourite.  Tiers (lowest wins; the latest in directory order
        //      breaks ties): 0 free & favours-me · 1 free & unclaimed · 2 free but ANOTHER client's favourite ·
        //       3 busy (last resort — still beats broadcasting to all).  A just-dispatched runner (a fresh ☎,
        //        no book yet) counts as busy, so a BURST of jobs spreads across runners (multi-job→multi-runner).
        //   A manual aim (w.c.aim_runner) overrides.  undefined ⇒ no live runner → caller broadcasts (lone runner).
        //   `needAC` (a %Storying,needAC Book): PREFER an ac-live runner (its advertised AudioContext is
        //    already gesture-unlocked) over every favour tier — an AC-cold runner stalls the run up to 60s
        //     on a human gesture, which is worse than borrowing another client's favourite.  PREFER, never
        //      require: with no ac-live runner free we still dispatch (the runner's Sound Brink begs + the
        //       editor sees 🎤 awaiting_audio) — requiring would deadlock a fresh fleet where no tab has
        //        been granted AC yet, since the beg IS how the first grant happens.
        //   Returns {to} (a free runner to ring), {} (no live runner at all → caller broadcasts, fine for a
        //    lone runner), or {exhausted} (runners exist but ALL busy → HOLD the job, never steal a running
        //     one — the no-tailspin/no-clobber rule; Lies_queue_run/Lies_drain_runs pick it up when one frees).
        Lies_dispatch_target(w: TheC, needAC = false, needsFSA = false): { to?: string; exhausted?: boolean } {
            const H   = this as House
            if (H.Lies_role(w) !== 'editor') return {}
            const me  = H.Lies_self(w)?.prepub
            const now = Date.now()
            const roster = w.o({ Runner: 1 }) as TheC[]
            const slot   = (pub?: string) => roster.find(r => r.sc.Runner === pub)
            // candidates in DIRECTORY order (trusted identities); fall back to live-roster order pre-registry-load
            const cluster = w.o({ Waft: 'Cluster' })[0] as TheC | undefined
            const dirPubs = cluster
                ? (cluster.o({ HostedIdentity: 1 }) as TheC[]).filter(h => h.sc.role === 'runner').map(h => h.sc.HostedIdentity as string)
                : roster.map(r => r.sc.Runner as string)
            const live  = (r?: TheC) => !!r && Number(r.c.last_heard ?? 0) > 0 && now - Number(r.c.last_heard) < 45000
            // live AND ready: a runner that advertised ready:0 (Page-Lifecycle 'freeze', Lies_going_cold) is
            //  HEARD (its cold beacon just landed) but declared not-taking-work — skip it NOW, ~45s before the
            //   live-gate alone would.  Every normally-live runner carries ready:1 (advertise/ping → roster), so
            //    this bites ONLY a going-cold runner; it is a no-op for every existing flow.
            const cands = dirPubs.map(pub => ({ pub, r: slot(pub) })).filter(c => live(c.r) && !!c.r?.sc.ready)
            if (!cands.length) return {}                                         // nobody live → broadcast (lone runner)
            const aim = w.c.aim_runner as string | undefined
            if (aim && cands.some(c => c.pub === aim)) return { to: aim }        // the user's hand overrides
            // a runner is OUT of the pool if it's running a book, holds a lease, OR we just rang it (a fresh ☎,
            //  no ack yet) — so a BURST spreads across runners, and we never double-book one mid-run.
            const busy = (r?: TheC) => !!(r?.sc.book || r?.sc.engaged
                || (r?.c.sent && now - Number(r?.c.sent_at ?? 0) < 30000))
            const free = cands.filter(c => !busy(c.r))
            if (!free.length) return { exhausted: true }                         // all live runners busy → hold, don't steal
            const tier = (c: { pub: string, r?: TheC }) => {                     // among FREE: mine ▸ unclaimed ▸ other's-favourite
                const f = c.r?.sc.favourite_client as string | undefined
                let base = f && f !== me ? 2 : f === me ? 0 : 1
                if (needAC   && !c.r?.sc.ac)  base += 4                          // needAC: every ac-live tier beats every ac-cold one
                if (needsFSA && !c.r?.sc.fsa) base += 8                          // needsFSA outranks AC: a proxy-only runner is the worst pick (a needsFSA Book refuses there)
                return base
            }
            let best: { pub: string } | undefined, bestTier = 99                 // ceiling above the max stacked penalty (2+4+8)
            for (const c of free) { const t = tier(c); if (t <= bestTier) { bestTier = t; best = c } }    // <= ⇒ latest wins ties
            return { to: best!.pub }
        },

        // Lies_preempt_target — for a single INTERACTIVE click when every live runner is busy: rather than HOLD,
        //  reuse the runner we already drove (the sticky aim|rungo_runner if still live, else a live runner
        //   that's OURS by favourite_client, else any live one) and re-instruct it — its Story_reset cancels
        //    the prior run.  A click means "run THIS now on my runner", not "queue behind a run I've moved
        //     past".  StoryTimes (the multi-run sweep) keeps the hold/parallel-acquire path; this preempt is
        //      the one-click case only, until a real multi-run gesture (cancel-via-Brink / Ctrl-click) exists.
        Lies_preempt_target(w: TheC): string | undefined {
            const H   = this as House
            if (H.Lies_role(w) !== 'editor') return undefined
            const me  = H.Lies_self(w)?.prepub
            const now = Date.now()
            const roster = w.o({ Runner: 1 }) as TheC[]
            // live AND ready — never reuse a going-cold runner (ready:0, Lies_going_cold) even for a preempt:
            //  a frozen tab can't run the click, so falling through to broadcast/undefined beats ringing it.
            const live = (r?: TheC) => !!r && Number(r.c.last_heard ?? 0) > 0 && now - Number(r.c.last_heard) < 45000 && !!r.sc.ready
            const slot = (pub?: string) => roster.find(r => r.sc.Runner === pub)
            const sticky = (w.c.aim_runner ?? w.c.rungo_runner) as string | undefined
            if (sticky && live(slot(sticky))) return sticky                       // the one we last drove
            const mine = roster.find(r => live(r) && r.sc.favourite_client === me)
            if (mine) return mine.sc.Runner as string                            // else a live runner that's ours
            return (roster.find(r => live(r))?.sc.Runner) as string | undefined  // else any live one (don't lose the click)
        },

        // Lies_queue_run / Lies_drain_runs — the exhausted-runners backstop.  When dispatch is exhausted (every
        //  live runner busy) the job is HELD on w.c.pending_runs instead of stealing a busy one or broadcasting;
        //   advertise_recv drains the oldest when a runner's beacon shows it freed.  Per-client best-effort: two
        //    editors racing for the last free runner can still double-book in the ~15s advertise window — true
        //     cross-client fairness wants the relay-arbitrated lease (Cluster_spec §2/§5), which isn't built.
        Lies_queue_run(w: TheC, book: string) {
            const q = (w.c.pending_runs ??= []) as string[]
            if (!q.includes(book)) q.push(book)
        },
        Lies_drain_runs(w: TheC) {
            const H = this as House
            const q = (w.c.pending_runs ?? []) as string[]
            if (!q.length) return
            const needAC   = !!H.Lies_book_needac?.(w, q[0])     // a held run carries only the name — re-read the board's %Storying,needAC
            const needsFSA = !!H.Lies_book_needsfsa?.(w, q[0])   // …and needsFSA (routes to a local-disk runner)
            const pick = H.Lies_dispatch_target(w, needAC, needsFSA)
            if (pick.exhausted || pick.to === undefined) return   // still no free runner → keep waiting (no tailspin)
            const book = q.shift() as string
            H.Lies_send_become_book(w, book, pick.to, needAC, needsFSA)
            H.tlog(`▶ drained held run ${book} → @${pick.to.slice(0, 8)} (${q.length} left)`)
        },

        // Lies_channel_cull — run the §7.4 outbox/inbox archive (Peeroleum_runstepped) on the ambient
        //  channel, which has no Story step boundary to fire it.  Gated on the acked|done BACKLOG so it
        //   doesn't churn the snap every tick: it sweeps only once enough settled emits|unemits have piled
        //    (acked %outbox/emit → %outbox/recent, done %inbox/unemit → %inbox/recent, both capped 20).
        //     In-think (a do-pass mutation, like the other heartbeat work), so drop/i are safe.
        Lies_channel_cull(w: TheC) {
            const H = this as any
            if (typeof H.Peeroleum_runstepped !== 'function') return   // spine not deposited yet
            let backlog = 0
            for (const peering of w.o({ Peering: 1 }) as TheC[]) {
                for (const pier of peering.o({ Pier: 1 }) as TheC[]) {
                    const ob = pier.o({ outbox: 1 })[0] as TheC | undefined
                    if (ob) backlog += (ob.o({ emit: 1 }) as TheC[]).filter(e => e.sc.acked).length
                    const ib = pier.o({ inbox: 1 })[0] as TheC | undefined
                    if (ib) backlog += (ib.o({ req: 'unemit' }) as TheC[]).filter(u => u.sc.done).length
                }
            }
            if (backlog > 12) H.Peeroleum_runstepped(w)
        },
        //#endregion

    })
    })
</script>


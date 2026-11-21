<script lang="ts">
    // Otro
    import Ghost    from "$lib/O/Ghost.svelte"
    import { House } from "$lib/O/Housing.svelte"
    import { keyser } from "$lib/Stuff.svelte"
    import Actions from "$lib/O/ui/Actions.svelte"
    import Lens from "$lib/O/ui/Lens.svelte"
    import Stuffing from "$lib/data/Stuffing.svelte"
    import TodoSpool, { spool_open } from "$lib/O/ui/TodoSpool.svelte"
    import { onDestroy, onMount } from "svelte";
    import NaviScroll from "./ui/NaviScroll.svelte";
    import { boot_param } from "$lib/boot";
    import Butler from "./ui/Butler.svelte";
    import BootGate from "./ui/BootGate.svelte";
    import SwarmStandup from "./ui/SwarmStandup.svelte";
    import ArriveFace from "./ui/ArriveFace.svelte";
    import Stuffmush from "./ui/Stuffmush.svelte";
    import ArriveSplash from "./ui/ArriveSplash.svelte";
    import { sockcap_install, socklog_armed, concap_install } from "$lib/O/sockcap";   // ALMOST-GONER: relay-socket tap (dumped via Wormhole) — sockcap.ts header; concap = the console ring (runner_ask console)
    // TEMP — CPU-attribution experiment (?cpu_legs=1): cycles which Lies/Lang/Cyto/Story panel
    //  is mounted, announcing the leg on screen + console, so CPU readings taken externally
    //  (Activity Monitor / Task Manager) can be attributed to a panel. Inert unless armed —
    //  see CpuLegs.svelte.ts. Remove once the experiment's table is in.
    import { cpu_leg_hides } from "$lib/O/ui/CpuLegs.svelte";
    import CpuLegBanner from "$lib/O/ui/CpuLegBanner.svelte";

    //#region H:Mundo
    // ── all House construction inside $effect ─────────────────────────────────
    let H: House = $state(null!)
    let R
    // ?A=<World> chooses which top-level world boots (default Auto, the Library/Story owner;
    //  may_begin stands up A:<A>/w:<A>).  The editor and test runner are Story Books, NOT their
    //  own top-level worlds — they boot via ?B=<Book> (below) under the default Auto.
    //  boot_param abstracts the source: URL query in the browser, env var (A=) in node.
    //  Computed ONCE out here, and set on the LOCAL `h` below — NEVER as `H.c.x = …` inside
    //  the $effect: reading the $state H there makes the effect depend on H, which it also
    //  reassigns (`H = new House()`), so it self-retriggers forever, allocating a House every
    //  tick → the tab OOMs to multi-GB.  (Svelte 5: an effect re-runs on any $state it reads.)
    const toplevel = boot_param('A') || 'Auto'
    // a Ground page (?G=, /Desk) shows the Supervisor as a small rack in Mundo, where its full panel sat (ArriveFace,
    //  AtheoryArrive_todo §1.3) — the panel opens from the rack's ⋯
    const on_ground = !!boot_param('G')
    // a player page's splash is the Ground's Face: the tree, told by the Supervisor's fold of its Arrive rows (ArriveSplash)
    //  (Ground/Radio's Role is player — its toc says so, but Otro boots before any toc is read, so the name is mapped here)
    //  (Ground/Land's Role is hacker, the code landscape: read-only — no channel, no editor claim, a writing verb refused)
    const BOOT_ROLE_OF: Record<string, string> = { radio: 'player', land: 'hacker' }
    const ground_boot_role = (g: string) => BOOT_ROLE_OF[g.toLowerCase()] ?? g.toLowerCase()
    const on_player = ground_boot_role(boot_param('G') || '') === 'player'
    // a player page arriving with an invite (`?Iz=` in the query or the anchor — boot.ts has already put back a pending one) mounts
    //  the Butler in its invite-only dress: the door, the name, the seal (AtheoryArrive_todo §0, 2026-11-21: /Radio never landed one)
    const invite_landing = on_player && (!!boot_param('Iz') || (() => { try { return /(^#|&)Iz=/.test(location.hash || '') } catch { return false } })())
    let guts = $state(false)
    // ?B=<Book> auto-activates a Story Book under the default A=Auto (the Library/Story owner) —
    //  ?B=Editron boots the editor as a Book, ?B=PereStaple the test runner, etc.  Auto reads
    //   H.c.book on first boot and activates it (see Auto.svelte).  ?W=<Waft> rides alongside for
    //    the Book that opens one.  Stamped on the LOCAL `h`, never inside the $effect — same
    //     self-retrigger trap as toplevel above.
    // The param LETTER is the authoritative role: ?E=<Book> boots that Book as the EDITOR
    //  (full Lang chrome — what ?B=Editron did before); ?B=<Book> boots it as a UIless RUNNER
    //   (no w:Lang; Story + the Creduler).  Mundo carries the choice as %book + %boot_role; a Run
    //    House inherits boot_role at Story_subHouse, and a Book recipe only falls back to its own
    //     role when neither param is set (a Library-driven boot).  Computed out here and set on the
    //      LOCAL h — never read $state H inside the effect (the self-retrigger OOM trap above).
    const editor_book = boot_param('E')
    const book        = boot_param('B')
    // ?H=<Book> — a HACKER tab (2026-09-08).  The editor's local surface with none of its duties: it
    //  stands docks + Lang and reads the tree, but claims no editor row, runs no %Aim, and stands NO
    //   relay channel at all (Lies_role's header in LiesLies.svelte has the whole account).  It exists
    //    because there is exactly ONE editor and Lies enforces it — a second ?E= tab EVICTS the human's.
    //     A hacker tab is safe to open beside a working editor, which is the entire point.
    //  boot_role stays 'editor' so the machine's two-valued role checks, the world layout Auto lays and
    //   the disk gating (MountNav) are all inherited unchanged; the DIFFERENCE is carried by
    //    `h.c.role = 'hacker'`, which every duty gate misses because they test for equality.
    const hacker_book = boot_param('H')
    const on_grid     = boot_param('I')   // ?I=<tag> ALONE (no ?E/?B) — an idle runner-on-the-grid
    // ?G=<Ground> — the tab stands on a Ground (AtheoryNexus_todo §0.0 E, /Desk?I=…&G=Runner): the Ground says what runs and as what
    //  role.  Its toc is on the wormhole, which isn't up yet — so the role boots as the default the toc may only confirm, the
    //   Ground's name lowercased (Runner → runner); Auto reads the toc once it can and stamps %Page on Mundo.  Only a Ground whose
    //    name lowercases to a machine role (runner|daemon) boots from the URL alone for now.
    const ground      = boot_param('G')
    // &remoteWormhole=1: this tab has NO local tree — it acquires a method:remoteWormhole backend,
    //  begging a trusted editor to proxy its disk (a headless flock runner; see Cluster_spec "beg
    //   through the Brink").  Stamped on the LOCAL h (never read $state H inside the effect — the
    //    OOM trap above).  (Was &disk=proxy.)
    const remote_wormhole = boot_param('remoteWormhole') != null
    // ── investigation scaffold (TEMP — remove once roster/dispatch is confirmed healthy) ──────────
    //  Auto-reload a runner|editor tab every few minutes so fresh come-up + see-each-other handshakes
    //   keep cycling unattended (no human at the tab).  Cluster boots only (?E=/?B=/?I=), never the
    //    Library.  DEFAULT OFF now the dispatch fix is verified (was 3 during the investigation) — it
    //     disrupts a human at the tab + accretes socklog files; re-enable with &watch=<minutes>.
    //       Identity + edits persist to Dexie/.stashed across a reload.
    const watch_min = (() => { const v = boot_param('watch'); return v == null ? 0 : Number(v) })()
    // tap the relay socket (before the channel boots) so its traffic is captured for the Wormhole dump —
    //  ARMED opt-in ONLY: ?socklog (or implied by ?watch), never a plain tab.  OFF by default the tap never
    //   installs, sockcap stays empty, and Lies_dump_socklog early-returns — so no _socklog files and no
    //    rw-req blob every ~10s (which is what an always-on capture was parking in the snap).  Browser-guarded.
    if ((editor_book || hacker_book || book || on_grid || ground) && (boot_param('socklog') != null || socklog_armed() || watch_min > 0)) sockcap_install()
    // The CONSOLE ring — UNCONDITIONAL on any cluster boot (runner|editor|grid), no arm, no reload.
    //  Unlike the socket tap it is pure in-memory (bounded, never persisted, never snapped), so it is
    //   always ready when a bug happens and a human never has to pre-arm + reload to catch it.  Pulled
    //    read-only by `runner_ask console`.  Browser-guarded inside concap_install.
    //  2026-09-06: the install moved to routes/+layout.svelte — Otro is the CLUSTER page, so a music page
    //   (`/?I=`) never ran this line and its ring stayed empty.  Kept here as an idempotent no-op so a
    //    direct /Otro mount without the layout still has a ring.
    concap_install()
    if (typeof window !== 'undefined' && (editor_book || hacker_book || book || on_grid || ground) && watch_min > 0) {
        onMount(() => {
            const id = setInterval(() => { try { location.reload() } catch {} }, watch_min * 60_000)
            return () => clearInterval(id)
        })
    }
    $effect(() => {
        const h = new House({ name: 'Mundo' })
        h.c.toplevel = toplevel
        if (editor_book) { h.c.book = editor_book; h.c.boot_role = 'editor' }
        else if (hacker_book) { h.c.book = hacker_book; h.c.boot_role = 'editor'; h.c.role = 'hacker' }
        else if (book)   { h.c.book = book;        h.c.boot_role = 'runner' }
        // ?I= with no Book: a runner-on-the-grid.  Same runner role as ?B= (Creduler + channel), but
        //  NO H.c.book — so no Story starts at boot; the tab idles connected until the editor hands it
        //   a become_book.  /Otro?I=new is the whole on-ramp; the identity layer (Auto) does the rest.
        //  (?E=/?B= still win: an editor or booked runner that ALSO carries ?I just gains an identity.)
        else if (ground) {
            h.c.ground = ground
            const role = ground_boot_role(ground)
            if (role === 'runner' || role === 'daemon') h.c.boot_role = role
            // a player (Ground/Radio, AtheoryArrive_todo §5) boots as the music page does (BigQualand role 'sound'): the runner
            //  machine — the Creduler loads its Spine, the wire and the Supervisor stand — as a humdinger, an end-user page that
            //   claims no runner seat and is never dispatched a Book.  Its Main (A:Radio) is the page, not a Story
            else if (role === 'player') { h.c.boot_role = 'runner'; (h.c as any).humdinger = true }
            // a hacker page (Ground/Land) boots no machine role: only the House role, which Lies_role reads
            else if (role === 'hacker') h.c.role = 'hacker'
            else console.log(`⛰ ?G=${ground}: a page with no machine role — its Ground's Mains are the page`)
            // EVERY PAGE IS SOMEONE (owner 2026-11-18, Wallet_todo §2): a Ground page with no ?I= resumes|mints its ROLE's identity,
            //  the one its Big*land twin uses (BigQualand: id_role + assume_identity) — so /Desk?G=Land and /BigWordland are the same
            //   `hacker` someone, /Desk?G=Radio and /BigSoundland the same `sound` one.  Without it a Desk page was no one: no hello
            //    under an address, unreachable by --player=, its asks refused.  ?I= still wins (Auto's ensure_default skips an active one)
            const id_role = role === 'hacker' ? 'hacker' : role === 'player' ? 'sound' : null
            if (id_role) { (h.c as any).id_role = id_role; (h.c as any).assume_identity = true }
        }
        else if (on_grid) {                        h.c.boot_role = 'runner' }
        if (remote_wormhole) h.c.remote_wormhole = true
        H = h
        setTimeout(() => {
            houses = [H]
        },1)
    })

    // ── once ghosts have arrived, wire child Houses ───────────────────────────
    let setup_done = $state(false)
    $effect(() => {
        if (!H?.started || setup_done) return
        setup_done = true

        H.may_begin()

        // < drop this?
        setTimeout(() => {
            houses = H.all_House
        },1)

        setTimeout(() => {
            // S.i_elvisto(S, 'think')
            // S.todo.push("Blanks")
        },444)

        go_busily()
    })

    // ── the todo spool — EXTRACTED to ui/TodoSpool.svelte (2026-08-30) so the same flood-tracer
    //  rides BigSoundland's guts sprawl headers.  `spool_open` (module $state, one-at-a-time
    //   across every instance on the page) is imported only for the has-open-todo z-index lift.

    $effect(() => {
        if (!setup_done) return
        houses = H.all_House
    })

    // ── reactive house list via H.all_House ───────────────────────────────────
    // all_House lives on House so .o() / Xify() mutations stay inside H.*
    // and don't fire mid-derived in the template.
    let houses = $state([])

    function go_busily() {
        H.i_elvisto(H, 'think')
    }

    // ── disk|audio gate ────────────────────────────────────────────────────────
    // The fullscreen boot-permissions gate lives in ui/BootGate.svelte now (shared with
    //  BigWordland).  Otro's policy rides its defaults: the pure-audio beg defers to the
    //   Brink's Sound face under a dev boot, and the copy addresses the boot role.

    onDestroy(() => {
        H?.stop()
    })

    // Per-House toggle for the C** dump (the Stuffing tree).  Stored on the
    //  Dexie-backed .stashed, not in Opt/the C tree — it's a viewer preference,
    //   not Book state, so it shouldn't snap or bleed across Books.  Following
    //    the "lean stashed" doctrine we delete the key when off rather than
    //     storing a 0, so the autosave $effect (which tracks the key set) fires.
    //  The stash is keyed by the House's place (Housing stash_key), so two Desks keep two toggles.
    const showC = (house) => !!house.stashed?.showC
    function toggle_C(house) {
        if (house.stashed.showC) delete house.stashed.showC
        else house.stashed.showC = 1
    }
</script>

<!-- a player page (/Radio) begs for its audio tap up front, as BigSoundland does (owner 2026-11-10: "why was OPEN SHARE got rid
     of? it was correct"): it boots with boot_role runner, which hid the audio-only OPEN SHARE (ac_via_brink) and stood no gat -->
<BootGate {H} proactive={on_player} audio_fullscreen={on_player} />
<!-- …and stands its station + share with no face on it, as BigSoundland does (owner 2026-11-10: "it goes through to playing LOCAL rather
     than S"): on /Radio only the Door's InvitePanel stood the station, so with the Radio the main cell nobody could reach a friend until
     the Door was tapped (measured: the station socket opened at 40.9s, the instant of the tap).  SwarmStandup's header is that warning. -->
{#if on_player}<SwarmStandup {H} />{/if}
<!-- …and an arriving invite is landed by the Butler, BigSoundland's one door (InvitePanel inside it), lifting once it resolves -->
{#if H && invite_landing}<Butler {H} invite_only />{/if}

<NaviScroll {H} {houses}>
    {#snippet children({ scrollToHouseIdx, scrollToHouseIp, childrenOf })}
        {#each houses as house, i (house.c.ip)}
            {@const hasActions = house.actions.ob({}).length > 0}
            {@const stickyIndex = houses.slice(0, i).filter(h => h.actions.ob({}).length).length}
            {@const kids = childrenOf(house)}
            <div class="house-header"
                class:sticky={hasActions}
                class:has-open-todo={spool_open.ip === house.c.ip}
                id="house-{house.c.ip}"
                style="--stack-index: {stickyIndex};">
                <h2 class="house-name" title="navigate to this House"
                    class:clickable={hasActions}
                    onclick={hasActions ? () => scrollToHouseIdx(i) : null}>
                    {house.name}
                    {#if !house.started}<span class='ungood'>off</span>{/if}
                    <TodoSpool {house} {H} />
                </h2>
                <div class="house-nav">
                    <span class="arrow arrow-up" title="navigate to the previous House"
                        class:disabled={i === 0}
                        onclick={() => i > 0 && scrollToHouseIdx(i - 1)}>▲</span>
                    <span class="arrow arrow-down" title="navigate to the next House"
                        class:disabled={i === houses.length - 1}
                        onclick={() => i < houses.length - 1 && scrollToHouseIdx(i + 1)}>▼</span>
                </div>
                {#if kids.length}
                    <span class="kids-sep">/</span>
                    <div class="house-kids">
                        {#each kids as kid (kid.c.ip)}
                            <span class="kid" title="navigate to this House"
                                onclick={() => scrollToHouseIp(kid.c.ip)}>
                                {kid.name}
                            </span>
                        {/each}
                    </div>
                {/if}

                <div class="house-actions">
                    {#if on_player && i === 0}
                        <button class="cstar" class:on={guts} title="the guts — every other UI on this page" onclick={() => guts = !guts}>▦</button>
                    {/if}
                    {#if hasActions}<Actions N={house.actions.ob({ action: 1 })} H={house} />{/if}
                    {#if house.stashed}
                        <button class="cstar" class:on={showC(house)}
                            title="show this House's C** (Stuffing) tree"
                            onclick={() => toggle_C(house)}>C**</button>
                    {/if}
                </div>
            </div>
            {#each house.UIs.ob({ UI: 1 }) as uiC (keyser(uiC.sc))}
                {#if on_ground && uiC.sc.UI === 'Supervisor'}
                    <ArriveFace H={house} />
                {:else if on_player && uiC.sc.UI !== 'Radio'}
                    <!-- a player page is its glass: every other UI stays mounted (the spine shims must) but folded behind ▦ -->
                    <div class="guts" class:open={guts}><svelte:component this={uiC.sc.component} H={house} /></div>
                {:else if !cpu_leg_hides(uiC.sc.UI)}
                    {#if uiC.c.fu}
                        <!-- a UI the new generation (StoryFu) registered — framed so it's told apart from Story.svelte's -->
                        <div class="fu-ui" title="StoryFu — the new Story"><svelte:component this={uiC.sc.component} H={house} /></div>
                    {:else}
                        <svelte:component this={uiC.sc.component} H={house} />
                    {/if}
                {/if}
            {/each}
            {#if showC(house)}
                <!-- a Ground page explores C** with Stuffmush (Stuffing on a Stuffica view); the old pages keep Stuffing -->
                {#if on_ground}
                    <Stuffmush H={house} stuff={house} />
                {:else}
                    <Stuffing mem={house.imem('current')} stuff={house} H={house} M={house} />
                {/if}
            {/if}
        {/each}
    {/snippet}
</NaviScroll>


<CpuLegBanner />

{#if H}
    <Lens {H} kind="Panel" />
{/if}

{#if H && on_player}
    <ArriveSplash {H} />
{/if}

{#if H}
    <Ghost {H} tests={!on_player} />
{/if}

<style>
    /* the new generation's UIs (StoryFu) — a violet rail and a faint wash */
    .fu-ui {
        border-left: 3px solid #8b6cf0;
        background: color-mix(in srgb, #8b6cf0 7%, transparent);
        padding-left: 4px;
        border-radius: 2px;
    }
    .ungood { color: red; }

    /* Sits in the .house-actions row beside the data-driven <Actions>; styled to match them
       (a toggle: faint when off, solid when on) so the C** dump reads as just another action. */
    .cstar {
        padding: 0.3rem 0.6rem;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        line-height: 0.8;
        font-size: 0.8rem;
        background: #2196F3;
        color: white;
        opacity: 0.45;
    }
    .cstar:hover { opacity: 0.75; }
    .cstar.on { opacity: 1; }

    .house-header {
        display: flex;
        align-items: center;
        gap: 0.75rem;
        background: var(--background, rgb(215, 237, 255));
        padding: 0 0.5rem;
        min-height: 1.75rem;
        z-index: 100;
        position: relative;   /* the anchor .todo-pop hangs off */
    }
    .house-header.sticky {
        position: sticky;
        top: calc(var(--stack-index) * 1.75rem);
    }
    /* when a todo pop is open, lift this header above its siblings (they share z-index:100;
       later DOM order wins at equal z — so without this the popup hides behind headers below) */
    .house-header.has-open-todo { z-index: 200; }

    .house-name {
        margin: 0;
        flex: 0 0 auto;
        min-width: 4rem;
        display: flex;
        align-items: baseline;
        gap: 0.5rem;
        font-size: 1rem;
    }
    .house-name.clickable { cursor: pointer; }
    .house-name.clickable:hover { opacity: 0.7; }
    /* the drain-queue badge (TodoSpool) rides the end of the name flex — push it right, as
       the inline .todo-count used to sit.  All spool styling lives in ui/TodoSpool.svelte. */
    .house-name :global(.todo-count) { margin-left: auto; }

    .house-nav {
        flex: 0 0 auto;
        position: relative;
        width: 0.1rem;
        align-self: stretch;
    }
    .arrow {
        position: absolute;
        left: 0;
        right: 0;
        text-align: center;
        font-size: 1rem;
        line-height: 1;
        cursor: pointer;
        opacity: 0.55;
        user-select: none;
    }
    .arrow-up   { top: 0; }
    .arrow-down { bottom: 0; }
    .arrow:hover { opacity: 1; }
    .arrow.disabled { opacity: 0.15; cursor: default; }

    .kids-sep {
        font-size: 1.3em;
        opacity: 0.4;
        flex: 0 0 auto;
        align-self: center;
    }
    .house-kids {
        flex: 0 1 auto;
        min-width: 0;
        max-height: 1.5rem;
        display: flex;
        flex-direction: column;
        flex-wrap: wrap;
        align-content: center;
        gap: 0 0.75rem;
        overflow: hidden;
    }
    .kid {
        font-size: 0.85em;
        opacity: 0.7;
        cursor: pointer;
        white-space: nowrap;
        line-height: 1.1;
    }
    .kid:hover { opacity: 1; }

    .house-actions {
        flex: 1 1 auto;
        display: flex;
        justify-content: flex-end;
        min-width: 0;
    }
    .guts:not(.open) { display: none; }
</style>
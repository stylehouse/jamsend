<script lang="ts">
    // PlugFace — the PLUG CELL: every folder this browser holds a handle to (owner 2026-11-25: "in Door, we could have a plug icon,
    //  leading to Cell:Plug, which lists the FSA handles! and the Pile app can use|have its there").  The particle is %Plug on the
    //   client world, grappled only while focused (Sounditron_commission / RadioPage_organs), so leaving it folds it; ✕ drops it.
    //  Face contract: { n: TheC, H: House } — imperative mount, react off H.version.
    //  The handles are the Dexie `Handle` table (Housing's db): the music share (keyed by its House), its `:creds` twin, and the
    //   Pile's `Pile:<who>:<side>` rows.  Re-opening the music share goes through DirectoryOpener's own open_dir action and reloads
    //    (open_folder_again — a stood boot cannot be retro-fitted with a folder); a Pile row is only re-granted here, and the Pile's
    //     own face picks the grant up on its next look.
    import { page_nav } from "$lib/O/ui/page_nav"
    import { db } from "$lib/O/Housing.svelte"
    import { open_folder_again, folder_capable } from "$lib/O/ui/boot_gate.svelte.ts"
    import DeleteX from './micro/DeleteX.svelte'
    let { n, H } = $props()
    let pose = $derived.by(() => { void H?.version; return String(n?.c?.pose ?? 'big') })
    let small = $derived(pose === 'small')

    type Row = { key: string, kind: 'share' | 'creds' | 'pile', label: string, folder: string, perm: string, handle: any }
    let rows = $state<Row[]>([])
    let look = $state(0)
    let msg = $state('')
    const mode_of = (kind: string) => (kind === 'pile' ? 'read' : 'readwrite')
    async function load() {
        const out: Row[] = []
        try {
            for (const r of (await db.Handle.toArray()) as any[]) {
                const key = String(r.name)
                const kind = key.startsWith('Pile:') ? 'pile' : key.endsWith(':creds') ? 'creds' : 'share'
                const label = kind === 'pile' ? `🗂 Pile · ${key.split(':').slice(2).join(':') || '?'}`
                    : kind === 'creds' ? '🔐 credentials' : '🎵 music share'
                let perm = '?'
                try { perm = await r.handle.queryPermission({ mode: mode_of(kind) }) } catch { perm = 'gone' }
                out.push({ key, kind, label, folder: String(r.handle?.name ?? ''), perm, handle: r.handle })
            }
        } catch (e: any) { msg = '⛁ browser storage did not answer — ' + String(e?.message ?? e).slice(0, 80) }
        const order = { share: 0, creds: 1, pile: 2 }
        rows = out.sort((a, b) => order[a.kind] - order[b.kind] || a.key.localeCompare(b.key))
    }
    $effect(() => { void look; void load() })
    $effect(() => { const t = setInterval(() => look++, 4000); return () => clearInterval(t) })

    // the music share: through the opener (re-grant, or the picker to switch), then a clean reboot on a grant
    function share_open() { msg = ''; open_folder_again(H).then(m => { if (m) msg = m; look++ }) }
    // a Pile (or creds) row: just the browser's grant, inside this click
    async function regrant(r: Row) {
        try { r.perm = await r.handle.requestPermission({ mode: mode_of(r.kind) }) } catch (e: any) { msg = String(e?.message ?? e) }
        look++
    }
    async function forget(r: Row) { try { await db.Handle.delete(r.key) } catch {} look++ }
    function close() { try { page_nav(H, 'plug_close') } catch {} }
    const has_share = $derived(rows.some(r => r.kind === 'share'))
</script>

{#if small}
    <div class="pg-bud" title="folders">🔌</div>
{:else}
<div class="pg">
    <div class="pg-head">
        <span class="pg-name">🔌 Plug</span>
        <span class="pg-sub">folders this browser can reach</span>
        <button class="pg-x" onclick={close} title="close — back to the Door">✕</button>
    </div>
    {#each rows as r (r.key)}
        <div class="pg-row">
            <span class="pg-label">{r.label}</span>
            <span class="pg-folder">{r.folder || '—'}</span>
            <span class="pg-perm" class:ok={r.perm === 'granted'} title={r.perm === 'prompt' ? 'the browser forgot its grant (a restart does this) — one click re-opens it' : r.perm}>
                {r.perm === 'granted' ? '● open' : r.perm === 'prompt' ? '○ expired' : '✕ ' + r.perm}</span>
            {#if r.kind === 'share'}
                <button class="pg-btn" onclick={share_open} title={r.perm === 'granted' ? 'pick a different music folder (the page reloads)' : 're-open it (the page reloads)'}>
                    {r.perm === 'granted' ? 'switch…' : 're-open'}</button>
            {:else if r.perm !== 'granted'}
                <button class="pg-btn" onclick={() => regrant(r)}>re-open</button>
            {/if}
            <DeleteX inline ondelete={() => forget(r)} confirm="forget?" glyph="✕" title="forget this handle — the folder itself is untouched" />
        </div>
    {:else}
        <div class="pg-none">no folders yet</div>
    {/each}
    {#if !has_share && folder_capable()}
        <button class="pg-btn pg-open" onclick={share_open}>📁 open a music folder</button>
    {:else if !folder_capable()}
        <div class="pg-none">this browser can’t open folders — 🔗 Link Device to a computer running Chrome</div>
    {/if}
    {#if msg}<div class="pg-msg">{msg}</div>{/if}
</div>
{/if}

<style>
    /* pointer-events:none on the root, auto on every control — the glass_kinds contract (LinkFace/HaulFace record why) */
    .pg {
        pointer-events: none;
        display: flex; flex-direction: column; gap: 0.5rem;
        width: 22rem; max-width: 100%; box-sizing: border-box; padding: 0.8rem 1rem;
        color: #f4e6c8; overflow: hidden;
    }
    .pg-head { display: flex; align-items: baseline; gap: 0.5rem; }
    .pg-name { font-size: 1.4rem; font-weight: 700; color: #e8d7f5; }
    .pg-sub { font-size: 0.75rem; opacity: 0.6; }
    .pg-x {
        pointer-events: auto; margin-left: auto; cursor: pointer; background: rgba(0,0,0,0.25);
        border: 1px solid rgba(255,255,255,0.15); color: #f4e6c8; border-radius: 6px; padding: 0.1rem 0.5rem; font-size: 0.9rem;
    }
    .pg-row { display: flex; align-items: baseline; gap: 0.5rem; font-size: 0.85rem; flex-wrap: wrap; }
    .pg-row :global(*) { pointer-events: auto; }
    .pg-label { min-width: 7.5rem; }
    .pg-folder { font-family: monospace; opacity: 0.85; }
    .pg-perm { font-size: 0.75rem; color: #e0965e; }
    .pg-perm.ok { color: #7fc98a; }
    .pg-btn {
        pointer-events: auto; cursor: pointer; background: rgba(0,0,0,0.25); color: #f4e6c8;
        border: 1px solid rgba(240, 208, 128, 0.35); border-radius: 6px; padding: 0.1rem 0.6rem; font-size: 0.8rem;
    }
    .pg-open { align-self: flex-start; font-size: 0.9rem; padding: 0.25rem 0.8rem; }
    .pg-none, .pg-msg { font-size: 0.8rem; opacity: 0.7; font-style: italic; }
    .pg-bud {
        pointer-events: none; display: flex; align-items: center; justify-content: center;
        width: 100%; height: 100%; font-size: 2rem;
    }
</style>

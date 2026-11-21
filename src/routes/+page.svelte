<script lang="ts">
    // THE ROOT IS THE RADIO (owner 2026-11-22: "do it all").  `/` mounts /Radio — Otro standing on Ground/Radio — for every
    //  listener; a runner or editor seat (`?B=` / `?E=`, how runner_ask and the editor open tabs) keeps BigSoundland, the
    //   machine room those boots are written against.  /Radio lands an invite since 2026-11-21 (Otro's invite-only Butler), the
    //    rung this waited on (AtheoryArrive_todo §0).  `/BigSoundland` still mounts the old scape for anyone who wants it.
    //  MOUNTED, NOT REDIRECTED (2026-08-12's ruling stands): an invite is a URL with its token in the query, and a redirect
    //   rewrites the bar mid-arrival — mounting leaves `https://host/?Iz=…` exactly as it was scanned.
    //  CLIENT-ONLY (+page.ts `ssr = false`): only the browser can read the URL to choose, and it spares the bots' SSR too.
    import BigSoundland from "$lib/V/BigSoundland.svelte"
    import Otro from "$lib/O/Otro.svelte"
    import { boot_default, boot_param } from "$lib/boot"
    const seat = !!(boot_param('B') || boot_param('E'))
    if (!seat) boot_default('G', 'Radio')
</script>

{#if seat}<BigSoundland />{:else}<Otro />{/if}

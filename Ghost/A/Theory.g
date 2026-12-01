// Theory.g — Atheory's first organ: an A says which code it runs (spec/Atheory_todo.md §0.1 and §0.2).
//
//  Today every ghost's methods are merged flat onto every House, so nothing can say which code an actor runs.  This
//   stands that knowledge as particles on an A:
//
//      A:Athe_Tank
//        %TheACode:Athe_Tank,variant:plain,dige:…   ← the chain digest over its layers' digests (absent until all load)
//          %TheALayer:Ghost/A/AtheTesting.g,dige:…  ← one compiled .g and the digest of the code loaded for it
//                                                       (its Ghostmeta); no dige = not loaded, never a stand-in
//          %TheAClobber:<method>,won:<Ghostmeta_…>  ← a method two of its layers both define, and whose copy is live
//
//  Where methods came from is kept by Housing.ghostsHaunt (ghost_origin: method → file that last defined it;
//   ghost_files: file → the methods its latest load carried), the one place every compiled .g arrives.
//  What this does NOT do (owner, 2026-10-20): look methods up.  Code calls methods by name; req dispatch stays in
//   do_fn_for.  Joining data to code in general is the Sunpit's job, much later.
//  Names all start TheA so one grep finds them; they're deliberately cumbersome until they earn better.
//  The proof is Ghost/A/AtheTesting.g, Book AthePondCode.

IMPORT()
    import { sha256_hex } from "$lib/Common"
    import { Selection } from "$lib/Selection.svelte"

// TheA_digest — a short digest of a string; the chain digest is one of these over its layers' digests
TheA_digest(s):
    return sha256_hex(new TextEncoder().encode(String(s))).slice(0, 16)

// TheA_meta — a compiled file's Ghostmeta_* name; TheA_loaded — the digest of the version loaded for it.  Lang and Lies say so
//  when they're loaded; a House with only Theory and its toy (a page whose top is TheA_run) works it out from the path, the
//   same way: Ghostmeta_ and the path with its separators flattened
TheA_meta(path):
    return this.Lang_ghostmeta_name?.(path) ?? 'Ghostmeta_' + String(path).replace(/\.g$/, '').replace(/[^A-Za-z0-9]/g, '_')

// the dige of the code loaded for a file: its flat copy on the House, else what was last kept ASIDE (Housing.ghost_aside —
//  reachable only through an A that holds it)
TheA_loaded(path):
    let flat = this.Lies_ghost_get ? this.Lies_ghost_get(path) : this[this.TheA_meta(path)]?.()
    return flat || this.top_House().ghost_aside_dige?.[this.TheA_meta(path)]

// TheA_dispatches — does the House have to call this A's w through the A?  Yes when a layer of its code was kept ASIDE
//  (Housing.ghost_aside) and is not flat on the House: nothing else could run it, and a same-named flat method (Story.svelte's,
//   under a nested StoryFu) would be the wrong one.  Housing's do_fn_for asks this for every w it thinks; an A with no code
//    answers at once.  Not yet for code merged flat — an A holding an older version than the House's (AthePondVersions) keeps
//     being thought by the House's, until a ruling says every A runs its own
TheA_dispatches(A):
    // by the A's CHAIN — its own code and the code of the As it stands in — so an A in an A runs its holder's code
    //  (A:Story in A:Desk, which stood the Grounds once; Housing thinks it there when A:Desk wears %TheABelieves)
    let chain = this.TheA_chain(A)
    if (!chain.length) return false
    let aside = this.top_House().ghost_aside_dige || {}
    for (const layer of chain) {
        let meta = this.TheA_meta(layer.path)
        if (aside[meta] && !this[meta]) return true
    }
    return false

// TheA_stand — stand an A together with the code it runs: an A arrives WITH its code, because the code is what makes it
//  that kind of actor (the code row isn't a label stuck on later).  Still written by whoever stands the A, from the paths
//   it names; when A** prototypes really carry the methods, this is where the binding happens.  Returns the A.
//  `code` names the code when it isn't the A's own name (three tanks, one toy: A:Athe_Tank_FishFirst runs %TheACode:Athe_Tank).
TheA_stand(H, name, paths, variant, code):
    let A = H.oai({ A: name })
    this.TheA_code_stand(A, code || name, paths, variant)
    return A

// TheA_code_stand — stand (or refresh) what code an A runs, from the .g paths it's made of.  Idempotent: the same code
//  gives the same rows, and a changed file changes its layer's digest and so the chain's.  The chain digest is only said
//   once every layer is loaded; a stale one is dropped and the code row stood again (its layers are re-stood below).
TheA_code_stand(A, name, paths, variant, pinned):
    let diges = paths.map(path => (pinned && pinned[path]) || this.TheA_loaded(path))
    let all = diges.every(d => d)
    let code = A.o({ TheACode: name })[0]
    if (code && !all && code.sc.dige) {
        A.drop(code)
        code = null
    }
    let sc = { variant: variant || 'plain' }
    // an A standing in an A carries its pond's code too (A**): the chain digest starts from the enclosing A's
    let up = this.TheA_up(A)
    let up_dige = up ? up.o({ TheACode: 1 })[0]?.sc.dige : null
    if (up && !up_dige) all = false
    if (all) sc.dige = this.TheA_digest((up_dige ? [up_dige, ...diges] : diges).join(' '))
    code = A.oai({ TheACode: name }, sc)
    let want = {}
    for (let k = 0; k < paths.length; k++) {
        want[paths[k]] = 1
        this.TheA_layer_stand(code, paths[k], diges[k])
    }
    for (const layer of code.o({ TheALayer: 1 })) {
        if (!want[layer.sc.TheALayer]) code.drop(layer)
    }
    this.TheA_clobbers_stand(code, paths)
    return code

// TheA_layer_stand — one %TheALayer: its file and the digest of the code loaded for it.  A file that isn't loaded has
//  no dige; one that lost its dige is stood again without one.
TheA_layer_stand(code, path, dige):
    let layer = code.o({ TheALayer: path })[0]
    if (layer && !dige && layer.sc.dige) {
        code.drop(layer)
        layer = null
    }
    return dige ? code.oai({ TheALayer: path }, { dige }) : (layer || code.oai({ TheALayer: path }))

// TheA_clobbers_stand — methods two or more of this A's layers define (read off each file's CURRENT method list), and
//  whose copy is the live one.  Current state: a clobber that stops being one goes.
TheA_clobbers_stand(code, paths):
    let files = this.top_House().ghost_files || {}
    let origin = this.top_House().ghost_origin || {}
    let count = {}
    for (const path of paths) {
        for (const m of (files[this.TheA_meta(path)] || [])) count[m] = (count[m] || 0) + 1
    }
    let seen = {}
    for (const m of Object.keys(count)) {
        if (count[m] < 2) continue
        seen[m] = 1
        code.oai({ TheAClobber: m }, origin[m] ? { won: origin[m] } : {})
    }
    for (const row of code.o({ TheAClobber: 1 })) {
        if (!seen[row.sc.TheAClobber]) code.drop(row)
    }

// CodePush — code is compiled centrally and pushed out to the As that hold it (spec/Atheory_todo.md §0.2, "CodePush").
//
//      A:Athe_Tank
//        %TheACodePush:Ghost/A/AtheFishTesting.g   ← this file arrived and the A hasn't taken it in yet (one row per
//                                                     file, however many times it arrives before it's let through)
//        %TheACodeTaken,count:2                    ← how many pushes this A has taken in
//
//  Housing.ghostsHaunt calls TheA_code_push with the Ghostmeta_* name of every compiled file it takes in.  An A whose
//   %TheALayer names that file gets the row; an A that doesn't hold it hears nothing.  An A in a Story run keeps the row
//    until Story lets it through at the start of its next step (TheA_code_pushes_let) — Story mediates how code comes
//     through a Book.  An A in a House that runs in eras (%TheAEras on the House: a page driven by TheA_run) keeps it until
//      the next run starts, which takes it before round one (an era is everything run under one set of code).  Anywhere
//       else it goes through at once.  Going through is an elvis to the A's w: TheA_code_arrive.

// TheA_code_push — a compiled file arrived; mark it on every A that holds it, and let it through where nothing holds it back
TheA_code_push(meta):
    for (const h of this.every_House()) {
        for (const A of this.TheA_all(h)) {
            let holds = A.o({ TheACode: 1 }).some(code => code.o({ TheALayer: 1 }).some(layer => this.TheA_meta(layer.sc.TheALayer) === meta))
            if (!holds) continue
            for (const code of A.o({ TheACode: 1 })) {
                for (const layer of code.o({ TheALayer: 1 })) {
                    if (this.TheA_meta(layer.sc.TheALayer) === meta) A.oai({ TheACodePush: layer.sc.TheALayer })
                }
            }
            if (!this.TheA_code_waits(h)) this.TheA_code_push_deliver(h, A)
        }
    }

// TheA_code_waits — does something hold pushes back in this House?  A Story run (or a House inside one) lets them through at
//  each step; a House that runs in eras (%TheAEras, stood by whoever drives it with TheA_run) at the start of each run
TheA_code_waits(h):
    for (let r = h; r; r = r.up) {
        if (r.sc?.Run || r.o?.({ TheAEras: 1 }).length) return true
    }
    return false

// TheA_code_pushes_let — Story calls this at the start of each step of a run: every A in the run with a push waiting takes it
TheA_code_pushes_let(Run):
    for (const h of Run.all_House) {
        for (const A of this.TheA_all(h)) {
            if (A.o({ TheACodePush: 1 }).length) this.TheA_code_push_deliver(h, A)
        }
    }

// TheA_code_push_deliver — post the push to the A as an elvis on its w.  Delivered between ticks, never inside one, so the
//  code an A runs changes only between its turns
TheA_code_push_deliver(h, A):
    let w = A.o({ w: 1 })[0]
    if (!w) return
    // an A standing in an A isn't ticked by any House, so no elvis would ever reach it: it takes the push here, which is
    //  still between ticks (the step seam, or a push arriving with nothing holding it back)
    if (this.TheA_up(A)) return this.e_TheA_code_arrive(A, w, null)
    A.c.up = h
    w.c.up = A
    h.i_elvisto(w, 'TheA_code_arrive')

// e_TheA_code_arrive — the push arriving at the A: stand its code again from the files it names (a changed file gives a new
//  digest; the same file gives the same rows), count it taken, clear what was waiting, and think once with nothing asked
e_TheA_code_arrive(A, w, e):
    if (this.TheA_code_take(A)) this.i_elvisto(w, 'think')

// TheA_code_take — what arriving does, without the think: returns whether there was anything to take.  TheA_run calls it at
//  its era seam and moves the A in round one instead (a move with nothing asked is the think)
TheA_code_take(A):
    let pushes = A.o({ TheACodePush: 1 })
    if (!pushes.length) return false
    // a push that names a dige (and maybe a variant) stands that version; a plain one stands whatever is loaded now
    let pinned = {}
    let variant = null
    for (const push of pushes) {
        if (push.sc.dige) pinned[push.sc.TheACodePush] = push.sc.dige
        if (push.sc.variant) variant = push.sc.variant
    }
    for (const code of A.o({ TheACode: 1 })) {
        let paths = code.o({ TheALayer: 1 }).map(layer => layer.sc.TheALayer)
        this.TheA_code_stand(A, code.sc.TheACode, paths, variant || code.sc.variant, pinned)
    }
    // the As standing in this one run its code too (A**): their chain digests start from it, so stand theirs again
    for (const B of this.TheA_all(A)) {
        for (const code of B.o({ TheACode: 1 })) {
            let paths = code.o({ TheALayer: 1 }).map(layer => layer.sc.TheALayer)
            let keep = {}
            for (const layer of code.o({ TheALayer: 1 })) {
                if (layer.sc.dige) keep[layer.sc.TheALayer] = layer.sc.dige
            }
            this.TheA_code_stand(B, code.sc.TheACode, paths, code.sc.variant, keep)
        }
    }
    let taken = (A.o({ TheACodeTaken: 1 })[0]?.sc.count || 0) + 1
    A.oai({ TheACodeTaken: 1 }, { count: taken })
    for (const push of pushes) A.drop(push)
    return true
// A** — As stand inside As, and each runs its own code (spec/Atheory_design.md §1.11).
//
//      A:Pond_Warm                                 ← an A holding code and a world of its own
//        %TheACode:Athe_Pond,dige:…
//          %TheALayer:Ghost/A/AtheFishTesting.g,dige:…
//        w:Athe_Pond
//          %Weather:warm                           ← something the pond serves to whatever stands in it
//        A:Warm_P                                  ← an A standing in the pond: the pond's code, then its own
//          %TheACode:Athe_Tank,dige:…              ← the chain digest starts from the pond's
//          w:Athe_Tank
//
//  The tree means two things today.  CODE: an A runs its ancestors' layers and then its own, each at the version its
//   %TheALayer names — not whatever was merged flat onto the House last (TheA_as).  So a newer version of a file reaches an
//    A only when its push is let through, and two versions of one file can run side by side in one heap.  SERVICES: an A
//     asks for something (the weather) and gets the nearest one, walking up through the As it stands in, never sideways
//      and never from the top (TheA_seek_out) — a Book's pond sees its own weather, the way a Book's run should see its own
//       Supervisor and not the runner's (the MusuRadioAim leak).
//  Not yet: what an A may READ or WRITE by where it stands (turfs), from: resolved by nearness, a routine's own A running
//   through TheA_as (that's do_fn_for's unused w_inst seam, in Housing).
//  Calls by name are still JavaScript's: TheA_as just makes "this" the A, so a method name resolves on the A's code first.

// TheA_all — every A in a House, depth first, the As standing in As included
TheA_all(h):
    let out = []
    let walk = (C) => {
        for (const A of C.o({ A: 1 })) {
            out.push(A)
            walk(A)
        }
    }
    walk(h)
    return out

// TheA_up — the A an A stands in, or nothing for an A standing in a House.  Read off the tree, so it survives a reload
TheA_up(A):
    if (!A) return null
    // attend keeps an A's c.up its holder (an A it stands in, or its House): believed when the holder still holds it
    let up = A.c.up
    if (up && up.o?.({ A: 1 }).includes(A)) return up.sc?.A != null ? up : null
    for (const h of this.every_House()) {
        for (const B of this.TheA_all(h)) {
            if (B.o({ A: 1 }).includes(A)) return B
        }
    }
    return null

// TheA_chain — the layers an A runs, outermost A's first, each with the dige it holds
TheA_chain(A):
    let chain = []
    for (let a = A; a; a = this.TheA_up(a)) {
        let own = []
        for (const code of a.o({ TheACode: 1 })) {
            for (const layer of code.o({ TheALayer: 1 })) own.push({ path: layer.sc.TheALayer, dige: layer.sc.dige })
        }
        chain.unshift(...own)
    }
    return chain

// TheA_as — the A, speaking as its own code: the House, except that a method name resolves first on the versions of the
//  files the A's chain holds (later layers over earlier ones, the A's own over its pond's).  Methods of the House's own
//   classes stay bound to the House.  An A whose versions can't be found (never kept, or evicted) answers with the flat
//    House.  Cached on the A until its chain changes
TheA_as(A):
    // called from code already speaking as an A, "this" is that A's proxy: build over the House beneath it, never a proxy
    let H = this.TheA_base || this
    if (!A) return H
    let chain = this.TheA_chain(A)
    let key = chain.map(l => l.path + '@' + l.dige).join(' ')
    if (A.c.TheA_as && A.c.TheA_as.key === key && A.c.TheA_as.H === H) return A.c.TheA_as.me
    let versions = H.top_House().ghost_versions || {}
    let fns = {}
    let found = 0
    for (const l of chain) {
        let v = l.dige ? versions[this.TheA_meta(l.path)]?.[l.dige] : null
        if (!v) continue
        Object.assign(fns, v)
        found++
    }
    if (!found) return H
    let me = new Proxy(H, {
        get(t, k) {
            if (k === 'TheA_base') return t
            if (Object.prototype.hasOwnProperty.call(fns, k)) return fns[k]
            let v = Reflect.get(t, k, t)
            if (typeof v === 'function' && !Object.prototype.hasOwnProperty.call(t, k)) return v.bind(t)
            return v
        },
        set(t, k, v) {
            return Reflect.set(t, k, v, t)
        },
        has(t, k) {
            return Object.prototype.hasOwnProperty.call(fns, k) || k in t
        },
    })
    A.c.TheA_as = { key, H, me }
    return me

// TheA_seek_out — the nearest thing matching sc that an A can be served: its own world first, then each A it stands in, outward.
//  Never a sibling's, never the first one found from the top
TheA_seek_out(A, sc):
    for (let a = A; a; a = this.TheA_up(a)) {
        for (const w of a.o({ w: 1 })) {
            let hit = w.o(sc)[0]
            if (hit) return hit
        }
    }
    return null

// TheA_version_keep — keep a version of a file by its dige, as Housing.ghostsHaunt keeps every compiled one.  A Book uses it to
//  make a second version without compiling (and without merging it flat, where every other Book would run it)
TheA_version_keep(path, dige, hash):
    let top = this.top_House()
    top.ghost_versions ||= {}
    let meta = this.TheA_meta(path)
    top.ghost_versions[meta] ||= {}
    top.ghost_versions[meta][dige] = hash
    return dige

// TheA_version_of — the hash an A's layer runs for a file (its pinned version), or nothing
TheA_version_of(path, dige):
    return this.top_House().ghost_versions?.[this.TheA_meta(path)]?.[dige] || null

// TheA_code_push_to — push one version of a file to one A (a variant, say), rather than whatever arrived flat.  Waits for
//  Story like any push
TheA_code_push_to(h, A, path, dige, variant):
    A.oai({ TheACodePush: path }, variant ? { dige, variant } : { dige })
    if (!this.TheA_code_waits(h)) this.TheA_code_push_deliver(h, A)
// Moves and the boundary — how compartments run without their order mattering (spec/Atheory_design.md §0 has the words).
//
//      A:P
//        w:Athe_Tank                              ← a compartment
//          %TheAAxon:stream                     ← what it sends (it never looks for who hears)
//          %TheASynapse:clock,wake:turn,sum:count    ← an inlet; its waiting %TheAPulse rows are the compartment's inbox
//          %TheAOutbox                            ← what it sent this batch, not delivered yet (present only while in flight)
//            %TheAPulse,synapse:stream,swims:…
//      A:Q
//        w:Athe_Tank
//          %TheASynapse:stream,from:P,wake:arrive    ← hears P's stream
//
//  A MOVE is one compartment's go: it reads only its own rows and its inbox, writes only its own rows, and anything it sends
//   goes to its own outbox.  THE BOUNDARY then delivers every outbox to the synapses that hear it.  A BATCH is moves (any number,
//    in any order, with Story free to pause between them) followed by the boundary.  No move can see another move of the same
//     batch, so the order of moves can't change what comes out, and a loop of synapses is just two batches round.
//  Code calls code by name: whoever runs a move passes the compartment's own wake handler — a function, or its NAME, which is
//   then called on the compartment's own A (TheA_as), so a tank holding another version of the code wakes into that version.

// TheA_move — one compartment's move: each synapse with pulses waiting, in the order declared, summed as it says (count: one run
//  per pulse; latest: one run with the newest), each run handed its pulse.  A compartment holding %TheAWas commits one Turn per
//   synapse woken
TheA_move(w, wake):
    let was = w.o({ TheAWas: 1 })[0]
    let me = typeof wake === 'string' ? this.TheA_as(this.TheA_A(w)) : null
    for (const synapse of w.o({ TheASynapse: 1 })) {
        let pulses = synapse.o({ TheAPulse: 1 })
        if (!pulses.length) continue
        let before = was ? w.o() : null
        let sent_before = was ? this.TheA_outbox(w) : null
        let runs = synapse.sc.sum === 'latest' ? [pulses[pulses.length - 1]] : pulses
        // TENDRILS (a House holding %TheATendrils): what each pulse came from, ALL of them — sum:latest runs one but ate N — and
        //  the address this move sends from, the Turn it is about to commit (or the bare compartment, keeping no Turns)
        let tendrils = this.TheA_tendrils()
        let ate = tendrils ? this.TheA_ate_groups(pulses) : null
        let t0 = performance.now()
        if (tendrils) w.c.sending_from = this.TheA_addr(w) + (was ? '/Turn' + ((was.sc.made || 0) + 1) : '')
        for (const pulse of pulses) synapse.drop(pulse)
        // an answer (or a deadline) says whose wait it ends: OWED when that wait still stands as the move begins — a handler reads
        //  pulse.c.owed to tell a timely answer from a late one (Waits, below)
        for (const pulse of pulses) if (pulse.sc.wait) pulse.c.owed = w.o({ TheAWait: pulse.sc.wait }).length > 0
        let fn = typeof wake === 'string' ? me?.[wake]?.bind(me) : wake
        let wake_name = typeof wake === 'string' ? wake : (wake?.name || 'fn')
        // A SYNAPSE THAT NAMES A SUNPIT (pit:<name>) runs that Sunpit's turn (once per pulse, or once for the lot under sum:latest) instead of the w's wake — a J's API (§3.8b Y3)
        if (synapse.sc.pit) {
            let pit = w.o({ TheASunpit: synapse.sc.pit })[0]
            fn = pit ? (ww) => this.TheA_sunpit_turn(ww, pit) : null
            wake_name = 'pit:' + synapse.sc.pit
            // AN INBOX IS A KIND (as:<Kind>): each pulse lands as a row of that kind — what it carried, and who sent it — and the pit
            //  runs ONCE, its pass over that kind eating them (dropping them as it goes, as Pile's %Press pass does).  A gesture and a
            //   pulse become one thing: a row a pass eats
            if (pit && synapse.sc.as) {
                for (const pulse of pulses) {
                    let { TheAPulse: _p, synapse: _s, ...carried } = pulse.sc
                    w.i({ [synapse.sc.as]: String(carried.sender || carried.from || synapse.sc.from || synapse.sc.TheASynapse), ...carried })
                }
                runs = pulses.length ? [pulses[pulses.length - 1]] : []
            }
        }
        for (const pulse of runs) {
            if (!fn) {
                this.TheA_fault(w, 'no_wake', wake_name)
            } else if (fn.constructor?.name === 'AsyncFunction' || (!synapse.sc.pit && typeof wake === 'string' && me[wake]?.constructor?.name === 'AsyncFunction')) {
                this.TheA_fault(w, 'async_wake', wake_name)
            } else {
                try {
                    let back = fn(w, synapse, pulse)
                    if (back && typeof back.then === 'function') {
                        back.then(() => {}, () => {})
                        this.TheA_fault(w, 'async_wake', wake_name)
                    }
                } catch (e) {
                    this.TheA_fault(w, 'threw', wake_name, String(e?.message || e).split('\n')[0].slice(0, 120))
                }
            }
        }
        this.TheA_waits_end(w, pulses)
        delete w.c.sending_from
        let t1 = performance.now()
        let io = w.o({ TheAIO: synapse.sc.TheASynapse })[0]
        if (io) w.oai({ TheAIO: io.sc.TheAIO }, { takes: (io.sc.takes || 0) + 1 })
        let woke = synapse.o({ TheAWoke: 1 })[0]
        synapse.oai({ TheAWoke: 1 }, { count: (woke?.sc.count || 0) + runs.length, pulses: (woke?.sc.pulses || 0) + pulses.length })
        if (was) this.TheA_turn_commit(w, was, synapse, pulses.length, before, sent_before, ate, { t0, t1 })
    }

// GUARDS (Atheory_design §3 "The guards, made right") — a move is one sync batch, so a wake handler that is async, returns a
//  promise, or throws is a fault, not a crash.  An async one is never called: its sends would land after the boundary with no
//   from:, silently.  A promise returned anyway is ignored (its tail is outside the run) and faulted; a throw is caught and
//    faulted, and the move goes on.  Each is a row on the compartment, counting — %TheAFault:<why>,wake:<name>,n: (+err: for a
//     throw) — so a Book sees it and the board can draw it, and once on the console
TheA_fault(w, why, wake, err):
    let had = w.o({ TheAFault: why, wake })[0]
    w.oai({ TheAFault: why, wake }, { n: (had?.sc.n || 0) + 1, ...(err ? { err } : {}) })
    if (!had) console.warn('🛑 TheA ' + why + ': ' + this.TheA_addr(w) + ' ' + wake + (err ? ' — ' + err : ''))

// TheA_send — a compartment sends on one of its synapses: into its own outbox, carrying whatever it says (a fish's name and age).
//  Nobody hears it until the boundary.  In a House with tendrils it also carries from: — the move it was sent in — which the
//   boundary copies to every landing, after whatever the sender said, so a pulse can't pass on the from: it was woken by
// TheA_send(w, axon, sc, to) — `to` (an A's name or Aip) ADDRESSES the pulse: only that A hears it (the boundary).  The address is its own
//  argument, never a payload key: Theory's delivery keys — to, from, sender — share the pulse's sc with what it carries, so a payload
//   carrying one would be read as delivery (Meadow's tune sent `to:1` as a VALUE, and the boundary looked for an A called 1).  A payload that
//    tries is stripped of the key and counted (%TheAFault:reserved_key) — by construction, not by remembering
TheA_send(w, synapse, sc, to):
    let from = w.c.sending_from
    let carried = { ...(sc || {}) }
    let bad = ['to', 'from', 'sender'].filter((k) => carried[k] != null)
    if (bad.length) {
        for (const k of bad) delete carried[k]
        this.TheA_fault(w, 'reserved_key', synapse, 'a payload may not carry ' + bad.join(' ') + ' — address with TheA_send(w, axon, sc, to)')
    }
    let pulse = w.oai({ TheAOutbox: 1 }).i({ TheAPulse: 1, synapse, ...carried, ...(to ? { to: String(to) } : {}), ...(from ? { from } : {}) })
    pulse.c.sent_at = performance.now()

// TENDRILS — consistent eventing (Atheory_todo "Tendrils").  The unit of event is the Turn; a tendril is a pulse's from: (the Turn
//  that sent it, or the Heard that brought it in from outside) and a Turn's %TheAAte,from: per pulse it ate.  Back is following
//   from:, forward is finding the Ates that name you.  Opt-in per House by a particle, so the choice is legible and a House without
//    it moves exactly as before:
//
//      %TheATurn:7,synapse:clock,pulses:4
//        %TheAAte,from:Clock_A/Athe_Clock/Turn3      one per pulse, even when sum:latest ran one
//        %TheANeu:Fish,of:minnow 1
//
//  An address is the position stringified — <A>/<w>, then /Turn<n> or /Heard<n> — slashes and no colons, so it sits in a snap
//   value as plain text.  It lasts as long as what it names is kept: Turns trim unless a reader is behind them, and a from: that
//    outlived its Turn still says where it came from (TheA_at answers nothing)
TheA_tendrils():
    return this.o({ TheATendrils: 1 }).length > 0

// a compartment's address: <A>/<w>
TheA_addr(w):
    return (this.TheA_A(w)?.sc.A ?? '?') + '/' + w.sc.w

// TheA_at — what an address names: the compartment, its Turn, or its Heard — or nothing, once trimmed.  The A part is a name
//  (the nearest from this House) or an Aip (exactly that A)
TheA_at(addr):
    let [a, wn, last] = String(addr).split('/')
    let A = this.TheA_by(a)
    let w = A?.o({ w: wn })[0]
    if (!w || !last) return w || null
    let m = /^(Turn|Heard)(\d+)$/.exec(last)
    if (!m) return null
    if (m[1] === 'Turn') return w.o({ TheAWas: 1 })[0]?.o({ TheATurn: m[2] })[0] || null
    for (const io of [...w.o({ TheAIO: 1 }), ...w.o({ TheAOutside: 1 })]) {
        let heard = io.o({ TheAHeard: m[2] })[0]
        if (heard) return heard
    }
    return null

// TheA_came_from — back along a tendril: the addresses a Turn ate from, each sender once (an untraced pulse, poked by hand, says '')
TheA_came_from(turn):
    return turn ? turn.o({ TheAAte: 1 }).map(ate => ate.sc.from || '') : []

// TheA_ate — what a Turn ate, by sender: [{ from, n }]
TheA_ate(turn):
    return turn ? turn.o({ TheAAte: 1 }).map(ate => ({ from: ate.sc.from || '', n: ate.sc.n || 1 })) : []

// TheA_ate_groups — a move's pulses grouped by the from: they carry, in order of first arrival, each with how many and when the
//  first and last of them were sent (.c, performance.now) — one %TheAAte,from:,n: per group, so a hundred pulses from one Turn
//   are one row that says 100
TheA_ate_groups(pulses):
    let groups = []
    for (const pulse of pulses) {
        let from = pulse.sc.from || ''
        let g = groups.find(g => g.from === from)
        if (!g) {
            g = { from, n: 0, first: null, last: null }
            groups.push(g)
        }
        g.n++
        let at = pulse.c.sent_at
        if (at != null) {
            if (g.first == null || at < g.first) g.first = at
            if (g.last == null || at > g.last) g.last = at
        }
    }
    return groups

// TIMING into the snap — only in a House holding %TheATiming (and tracing).  A %TheATime child says when, RELATIVE to the run's
//  start (never wall clock) and for how long, in ms to 0.01: on a run (ms), a round and a Turn (at, ms), an Ate group (sent, and
//   last when its pulses were sent at different moments).  A child of its own so a Book drops the whole layer with one Entcase
//    (lematch,TheATime / means,drop) — the numbers differ every run; Story quantising them is Story_future's.  Without a run
//     (a move called by hand) there is no start to be relative to, so only the durations are said
TheA_timing():
    return this.TheA_tendrils() && this.o({ TheATiming: 1 }).length > 0

TheA_time(C, t0, t1, at_key):
    if (!this.TheA_timing() || t0 == null) return
    let r = (x) => Math.round(x * 100) / 100
    let base = this.c.run_t0
    let sc = { TheATime: 1 }
    let key = at_key || 'at'
    if (base != null) sc[key] = r(t0 - base)
    if (at_key) {
        if (base != null && t1 != null && t1 !== t0) sc.last = r(t1 - base)
    } else if (t1 != null) {
        sc.ms = r(t1 - t0)
    }
    if (Object.keys(sc).length > 1) C.i(sc)

// TheA_led_to — forward along the tendrils: every kept Turn that ate a pulse sent from addr, as addresses, by compartment name
TheA_led_to(addr):
    let out = []
    for (const A of this.TheA_all(this)) {
        for (const w of A.o({ w: 1 })) {
            for (const turn of w.o({ TheAWas: 1 })[0]?.o({ TheATurn: 1 }) || []) {
                if (turn.o({ TheAAte: 1 }).some(ate => ate.sc.from === addr)) out.push(this.TheA_addr(w) + '/Turn' + turn.sc.TheATurn)
            }
        }
    }
    return out.sort()

// what waits in a compartment's outbox
TheA_outbox(w):
    return w.o({ TheAOutbox: 1 })[0]?.o({ TheAPulse: 1 }) || []

// TheA_boundary — deliver the outboxes of a batch's compartments (names: their As, as As or names; none = every A in this House), in one fixed order (senders by name, each outbox oldest first) so the
//  order things happened in can't show.  A pulse goes to every synapse of its name that is FROM its sender, or, for a synapse with
//   no from:, to the sender's own synapse (a compartment telling itself, as the fish synapse does).  An outbox is dropped once
//    emptied.  Returns how many pulses landed.  Given a ready set, adds every A a pulse landed on (TheA_run's next round).
//  FROM IS BY NEARNESS (Atheory_design §1.15 R3): a synapse's from: names the A of that name nearest the synapse's own A, so two
//   ponds each with a Clock_A each hear their own.  Bound once per boundary, kept on synapse.c.from_A for reading
TheA_boundary(names, ready):
    let tree = this.TheA_tree()
    let batch = names && new Set(this.TheA_refs(names, tree))
    let senders = []
    for (const A of tree.all) {
        if (batch && !batch.has(A)) continue
        for (const w of A.o({ w: 1 })) {
            if (w.o({ TheAOutbox: 1 }).length) senders.push({ A, w })
        }
    }
    senders.sort((a, b) => String(a.A.sc.A).localeCompare(String(b.A.sc.A)))
    let landed = 0
    for (const { A, w } of senders) {
        let box = w.o({ TheAOutbox: 1 })[0]
        for (const pulse of box.o({ TheAPulse: 1 })) {
            let { TheAPulse, synapse: name, ...rest } = pulse.sc
            // ADDRESSED (to:<A>): only that A's synapses take it — the name resolved once, nearest the SENDER (R3); an address that
            //  resolves to nobody is heard by nobody, and spills
            let to = rest.to ? this.TheA_nearest(A, String(rest.to), tree) : null
            let heard = 0
            for (const B of tree.all) {
                if (rest.to && B !== to) continue
                for (const v of B.o({ w: 1 })) {
                    for (const synapse of v.o({ TheASynapse: name })) {
                        // from:J:<what> hears ANY sender wearing %TheAJ:<what> — a kind of J, not one name (§3.8b: a J has said what it is)
                        let fromJ = synapse.sc.from && String(synapse.sc.from).indexOf('J:') === 0
                        let hears = fromJ ? A.o({ TheAJ: String(synapse.sc.from).slice(2) }).length > 0
                            : synapse.sc.from ? this.TheA_from(synapse, B, tree) === A : v === w
                        if (!hears) continue
                        // a synapse hearing a kind says WHICH one spoke (sender:), since its from: names no one
                        synapse.i({ TheAPulse: 1, ...rest, ...(fromJ ? { sender: A.sc.A } : {}) }).c.sent_at = pulse.c.sent_at
                        landed++
                        heard++
                        if (ready) ready.add(B)
                    }
                }
            }
            // an address that named nobody says so — a payload key called to: (a value, not an address) lands here (Meadow's tune, 2026-11-29)
            if (!heard) this.TheA_spill(w, name, pulse.c.turn, rest.to && !to ? 'no A called ' + rest.to : null)
        }
        w.drop(box)
    }
    return landed

// TheA_tree — this House's As at once: all (depth first, as TheA_all) and up (each A's holder: an A, or this House), read off the
//  tree so it is right whatever c.up says.  A boundary walks it once
TheA_tree():
    let all = []
    let up = new Map()
    let walk = (C) => {
        for (const A of C.o({ A: 1 })) {
            all.push(A)
            up.set(A, C)
            // its id (Housing.Aip_claim), and its compartments', claimed in tree order so a reload comes out the same
            this.Aip_claim(A, C)
            for (const w of A.o({ w: 1 })) this.Aip_claim(w, A)
            walk(A)
        }
    }
    walk(this)
    return { all, up }

// AIP (AtheoryNexus_todo §3.10) — every standing H, A and w has an id of its own on .c.Aip: a Dip path, the holder's id then the
//  slot it claimed there (1.1.4.6), never reused, never snapped.  A name is what you SAY and finds the nearest; an Aip is exact.
//   TheA_tree claims them; the readers below take an A, an Aip or a name
TheA_is_aip(x):
    return typeof x === 'string' && /^\d+(\.\d+)*$/.test(x)

// TheA_aip — what stands at an Aip in this House (an A, or one of its compartments), or nothing
TheA_aip(aip, tree):
    tree = tree || this.TheA_tree()
    for (const A of tree.all) {
        if (A.c.Aip === aip) return A
        for (const w of A.o({ w: 1 })) {
            if (w.c.Aip === aip) return w
        }
    }
    return null

// TheA_by — an A from an A, an Aip, or a name (the nearest from here, R3)
TheA_by(x, tree):
    if (!x || typeof x !== 'string') return x || null
    if (!this.TheA_is_aip(x)) return this.TheA_nearest(null, x, tree)
    let n = this.TheA_aip(x, tree)
    return n?.sc.A != null ? n : null

// TheA_say — an Aip with the name beside it, for reading (1.1.4.6 Clock_A); the name is never part of the id
TheA_say(n):
    if (!n) return ''
    let name = n.sc.A ?? n.sc.w ?? n.name ?? ''
    return (n.c.Aip || '?') + (name ? ' ' + name : '')

// TheA_nearest — the A named name nearest from (an A, or nothing for this House): Housing's one resolver (_A_near, R3), kept
//  inside this House, walking into every A (not only believing ones), holders read off the tree.  A tie takes the first and warns
//   once per name, as everywhere
TheA_nearest(from, name, tree):
    tree = tree || this.TheA_tree()
    return this._A_near(from || this, name, { house: this, every: true, up: (A) => tree.up.get(A) })?.A || null

// TheA_refs — names at the edge, As inside: each name (asked from this House, so the shallowest answers), Aip or A, as an A;
//  what names nothing falls out
TheA_refs(list, tree):
    let out = []
    for (const x of list || []) {
        let A = this.TheA_by(x, tree)
        if (A && !out.includes(A)) out.push(A)
    }
    return out

// TheA_from — the A a synapse hears from: its from: by nearness from B, the A it stands in
TheA_from(synapse, B, tree):
    let A = this.TheA_nearest(B, synapse.sc.from, tree)
    synapse.c.from_A = A
    return A

// SPILL (IOexpr_todo §5) — a pulse no synapse heard.  A synapse nobody hears is a plug-hole, fine to leave open; a pulse sent INTO
//  one is news nobody took, so it is counted, not dropped silently: %TheASpilled:<synapse>,n: on the sender, and on the Turn that
//   sent it when the sender keeps Turns.  Unconditional — a fact about delivery, not tracing
TheA_spill(w, name, turn, why):
    let had = w.o({ TheASpilled: name })[0]
    w.oai({ TheASpilled: name }, { n: (had?.sc.n || 0) + 1, ...(why ? { why } : {}) })
    if (turn) {
        let on = turn.o({ TheASpilled: name })[0]
        turn.oai({ TheASpilled: name }, { n: (on?.sc.n || 0) + 1 })
    }

// TheA_run — the scheduler, by hand (Atheory_todo §0.0 "From the top", item 1): rounds of pulses, nothing ambient.  It holds
//  a READY set — the As something has poked (the caller says who, by name or A: an elvis from outside, in effect) — and never
//   scans for work.  Each round, every ready A moves (one batch, in name order — which can't matter), then the boundary, which
//    adds to the next round's ready set every A a pulse landed on.  When nothing is ready the run is quiet and stops by
//     itself; `most` only caps a runaway.  So a compartment nobody pulsed is never visited: none of its handlers run and none
//      of it is read.  Each run is the new %TheARun on `at`, its rounds as %TheARound:<n>,landed with a %TheAWent:<A> per mover.
//  Runs in a House with no ambient think, so nothing else wakes the compartments (a Book's Run House, today).  With no `wake`,
//   each world is woken by its own <w>_woken (w:Athe_Clock → Athe_Clock_woken) — a name, called by name, never looked up.
//  THE ERA SEAM: before round one, every A with code waiting (%TheACodePush) takes it — %TheAArrived:<A> on the run — and
//   moves in round one, with nothing asked if nothing else readied it.  So the code an A runs changes only between runs,
//    and a run is all one era.
//  SCOPE (optional, an A): only the As standing in it move and take code — a pond's run inside a House that thinks the rest
//   (TheA_attend_runs).  A pulse landing on a synapse outside the scope waits there for whoever drives that A
TheA_run(at, wake, ready, most, scope):
    // NO NESTED RUNS: a run inside a move would break the batch and clobber run_t0/run_round.  Refused, as a counting row on at
    if (this.c.run_t0 != null) {
        let had = at.o({ TheAFault: 'nested_run' })[0]
        at.oai({ TheAFault: 'nested_run' }, { n: (had?.sc.n || 0) + 1 })
        if (!had) console.warn('🛑 TheA nested_run refused — a run was asked for inside a move')
        return null
    }
    // names only at the edge: resolved once, here; the ready set is As from now on
    let todo = new Set(this.TheA_refs(ready))
    for (const old of at.o({ TheARun: 1 })) at.drop(old)
    let run = at.i({ TheARun: 1 })
    for (const A of this.TheA_all(scope || this)) {
        if (!A.o({ TheACodePush: 1 }).length || !this.TheA_code_take(A)) continue
        run.i({ TheAArrived: A.sc.A })
        todo.add(A)
    }
    let n = 0
    // TIMING (Theory.g TENDRILS): every run and round keeps when it began and ended on .c, never snapped; a move reads the run's
    //  start (to say its Turn's offset) and its round (to say which round it moved in)
    run.c.t0 = this.c.run_t0 = performance.now()
    try {
        while (todo.size && n < (most || 50)) {
            n++
            // in name order, two of one name in tree order — which can't matter
            let all = this.TheA_all(scope || this)
            let movers = [...todo].filter(A => all.includes(A))
                .sort((a, b) => String(a.sc.A).localeCompare(String(b.sc.A)) || all.indexOf(a) - all.indexOf(b))
            todo = new Set()
            let t_round = performance.now()
            this.c.run_round = n
            for (const A of movers) {
                for (const w of A.o({ w: 1 })) this.TheA_move(w, wake || w.sc.w + '_woken')
            }
            let landed = this.TheA_boundary(movers, todo)
            let round = run.i({ TheARound: String(n), ...(landed ? { landed } : {}) })
            for (const A of movers) round.i({ TheAWent: A.sc.A })
            round.c.t0 = t_round
            round.c.t1 = performance.now()
            this.TheA_time(round, round.c.t0, round.c.t1)
        }
    } finally {
        run.c.t1 = performance.now()
        this.TheA_time(run, run.c.t0, run.c.t1)
        delete this.c.run_round
        delete this.c.run_t0
    }
    let waits = this.TheA_waits()
    at.oai({ TheARun: 1 }, { rounds: n, ...(todo.size ? { cut: 1 } : { quiet: 1 }), ...(waits ? { waiting: waits } : {}) })
    return run

// THE RUN LOOP IN BELIEFS (THE MAP item 4; AtheoryNexus_todo §3.2, §3.5 step 2) — attention by mark.  An A holding
//  %TheAAttend:run gives the As standing in it to TheA_run: Housing's beliefs() calls TheA_attend_runs once per think (after
//   attend, before the req sweep), and each such A whose As have a pulse waiting gets one run, scoped to it, its %TheARun on
//    itself.  Nothing else: no pulse waiting, no run, nothing of it read beyond its synapses.  Found from the House down through
//     As that %TheABelieves (the Desk's shape), as the think walk finds As; an A without the mark is the think loop's, as ever.
//  A pulse from outside lands and wakes the House: TheA_poke.  So nobody calls TheA_run by hand — the House's loop does
//
//      A:Desk  %TheABelieves
//        A:Pond  %TheAAttend:run      ← its As move by pulse, in rounds; A:Pond itself is still thought
//          A:Clock_A / w:Athe_Clock
//          A:Tank / w:Athe_Tank
TheA_attend_runs():
    let holders = []
    let walk = (C) => {
        for (const A of C.o({ A: 1 })) {
            if (A.o({ TheAAttend: 'run' }).length) {
                holders.push(A)
            } else if (A.o({ TheABelieves: 1 }).length || A.o({ TheAAttend: 'think' }).length) {
                walk(A)
            }
        }
    }
    walk(this)
    let ran = 0
    for (const P of holders) {
        let ready = this.TheA_all(P).filter(A => A.o({ w: 1 }).some(w => w.o({ TheASynapse: 1 }).some(s => s.o({ TheAPulse: 1 }).length)))
        if (!ready.length) continue
        let run = this.TheA_run(P, null, ready, null, P)
        if (!run) continue
        ran++
        this.TheA_edge(P, run)
    }
    return ran

// TheA_edge — THE HOLDER IS THE EDGE (2026-11-19, the /Radio page on rows).  A move decides and writes rows; what those rows ask
//  of the world — an import, a play, a frame sent — is done OUTSIDE the run, by the A holding the compartments: after each run the
//   loop calls its <A>_ran(P, run), if it defines one (A:Radio → Radio_ran).  Called by name, so a holder without one costs
//    nothing.  It is not a move: it may be async, read anything and act, and whatever it learns comes back in as an arrival
//     (TheA_io), never by writing a compartment's rows.  A throw is a counting %TheAFault:edge on the holder, as a move's is
TheA_edge(P, run):
    // the screen first: a view standing on a compartment this run moved is walked and committed now (Stuffica.g: views commit AFTER
    //  the run, every changed one together) — held still in UItime, since a walk awaits.  Without one, nothing is read
    if (this.Stuffica_commit && this.TheA_all(P).some((A) => A.o({ w: 1 }).some((w) => w.o({ TheAView: 1 }).length))) {
        let commit = () => this.Stuffica_commit(run)
        let held = this.UItime ? this.UItime(commit, 'Stuffica commit ' + P.sc.A) : commit()
        if (held && typeof held.then === 'function') held.then(() => {}, (e) => console.warn('🛑 TheA edge: Stuffica commit — ' + String(e?.message || e).split('\n')[0]))
    }
    let name = P.sc.A + '_ran'
    let fn = this[name]
    if (typeof fn !== 'function') return
    let fault = (e) => {
        let had = P.o({ TheAFault: 'edge', wake: name })[0]
        P.oai({ TheAFault: 'edge', wake: name }, { n: (had?.sc.n || 0) + 1, err: String(e?.message || e).split('\n')[0].slice(0, 120) })
        if (!had) console.warn('🛑 TheA edge: ' + name + ' — ' + String(e?.message || e).split('\n')[0])
    }
    try {
        let back = fn.call(this, P, run)
        if (back && typeof back.then === 'function') back.then(() => {}, fault)
    } catch (e) {
        fault(e)
    }

// TheA_poke — a pulse from outside onto a synapse, and a knock on the House's door to deliver it (TheA_attend_runs, next
//  think; a shut door — a Story between steps — keeps the knock for the next step: Housing knock()).  Untaped: a compartment
//   that wants its arrivals on a tape declares %TheAIO and is spoken to through TheA_io
TheA_poke(synapse, sc):
    if (!synapse) return
    synapse.i({ TheAPulse: 1, ...(sc || {}) }).c.sent_at = performance.now()
    this.knock?.()

// IO — where the outside comes in (Atheory_todo §0.0 "From the top", item 3: what a replay mocks).  A compartment declaring
//  %TheAIO:<synapse> takes that synapse's pulses from outside the House — a page's timer, one day a socket — and from no A.
//   Every arrival comes through TheA_io, which pulses the synapse AND writes it down: %TheAHeard:<n> under the %TheAIO, the
//    TAPE.  A Heard's take: is which of the compartment's moves eats it (TheA_move counts takes on the %TheAIO), so the tape
//     knows which arrivals went in one run.  Nothing else from outside gets in, so playing a tape back through TheA_io, one
//      run per take, is the whole outside again.  keep: on the %TheAIO keeps only the newest that many (a page runs forever)
//
//      A:Host
//        w:Athe_Host
//          %TheAIO:outside,heard:4,takes:2
//            %TheAHeard:3,take:2,ms:900
//          %TheASynapse:outside,wake:hear,sum:count

// TheA_named — an edge reads the world BY NAME, from where its compartment stands (AtheoryNexus_todo §3.15: a frame is where names
//  resolve AND where rows land).  The A called name nearest the compartment (Housing _A_near, R3 — as a Sunpit's @name will), and
//   the read said once on the compartment's w as %TheASees:<name> — the watch list, observed: who this frame reads, so a source can be
//    known to wake it and the Nexus Edge from it be derived, before anything declares either.  Null while that A hasn't stood
//
//      A:Radio / A:Arrive / w:Arrive
//        %TheASees:Radio                ← w:Radio — the stoker, the radio, the lineup
//        %TheASees:Clustation           ← the live self, its friends, the station socket
TheA_named(A, name):
    let w = A?.o({ w: 1 })[0]
    let found = A ? this._A_near(A, name)?.A : null
    if (found && w && !w.o({ TheASees: name }).length) w.i({ TheASees: name })
    return found || null

// TheA_io — the outside says something to a compartment's IO synapse (the A by ref, Aip or name).  Returns the Heard, or
//  nothing if that A declares no such IO
TheA_io(name, io, sc):
    let A = this.TheA_by(name)
    let w = A?.o({ w: 1 }).find(w => w.o({ TheAIO: io }).length)
    let synapse = w?.o({ TheASynapse: io })[0]
    if (!synapse) return null
    // under a world's outside tape (TheA_outside_hear), the arrival goes there — one tape, one order; else on this compartment's own
    let near = this.TheA_outside(A)
    if (near) {
        let heard = this.TheA_outside_hear(A, io, sc)
        synapse.i({ TheAPulse: 1, ...sc, ...(this.TheA_tendrils() ? { from: this.TheA_addr(near.w) + '/Heard' + heard.sc.TheAHeard } : {}) }).c.sent_at = performance.now()
        return heard
    }
    let n = (w.o({ TheAIO: io })[0].sc.heard || 0) + 1
    let tape = w.oai({ TheAIO: io }, { heard: n })
    let heard = tape.i({ TheAHeard: String(n), take: (tape.sc.takes || 0) + 1, ...sc })
    synapse.i({ TheAPulse: 1, ...sc, ...(this.TheA_tendrils() ? { from: this.TheA_addr(w) + '/Heard' + n } : {}) }).c.sent_at = performance.now()
    let all = tape.o({ TheAHeard: 1 })
    while (tape.sc.keep && all.length > tape.sc.keep) tape.drop(all.shift())
    return heard

// TheA_tape — what an IO heard, as plain takes: [[sc, sc], [sc]], one list per move that ate them, oldest first.  Plain
//  objects, so they outlive the compartment they came from
TheA_tape(name, io):
    let A = this.TheA_by(name)
    let tape = A?.o({ w: 1 }).map(w => w.o({ TheAIO: io })[0]).find(t => t)
    let takes = []
    for (const heard of tape ? tape.o({ TheAHeard: 1 }) : []) {
        let { TheAHeard, take, ...sc } = heard.sc
        let last = takes[takes.length - 1]
        if (last && last.take === take) {
            last.heard.push(sc)
        } else {
            takes.push({ take, heard: [sc] })
        }
    }
    return takes.map(t => t.heard)

// TheA_replay — play a tape back: each take's arrivals through TheA_io, then a run from that A, as the outside did.  after(run, k)
//  sees each run as it ends (a Book compares it to what it kept)
TheA_replay(at, name, io, takes, after):
    let k = 0
    for (const heard of takes) {
        k++
        for (const sc of heard) this.TheA_io(name, io, sc)
        let run = this.TheA_run(at, null, [name])
        if (after) after(run, k)
    }

// Waits — a hold, by hand (Coding_guide "Wake ≠ Hold"; owner 2026-10-21: a hold is a pulse not yet delivered).  A compartment
//  that asks something of another sends the ask AND, in the same move, writes %TheAWait:<id> on itself: an answer it is owed.
//   A wait wakes nobody — the asker is not visited while it waits; only the answer, landing on a synapse like any pulse, readies
//    it.  The answer carries the id back (wait:<id>), and the move that eats it ends the wait.  So a run can be QUIET (nothing
//     ready) and still not SETTLED (an answer owed): TheA_run says waiting:<n> on a quiet run while any wait stands.  A wake
//      taken for a hold is the bug that guide names; here they are two different rows and can't be confused.
//
//      A:K_P
//        w:Athe_Tank
//          %TheAAxon:ask
//          %TheAWait:K_P#1,on:ask,food:worms      ← owed an answer; K_P is not visited until it comes
//          %TheASynapse:fed,from:Feeder,wake:eat  ← where it comes, carrying wait:K_P#1

// TheA_ask — send on an axon and hold for the answer.  The id is the A's name and its count of asks, so an answer that reaches
//  several hearers ends only its own asker's wait
//  WITHIN (optional, a count of ticks): the ask also POSTDATES a letter to its own future — sent on the asker's %TheAAxon:post to a
//   Postbox (below), which sends it back on its due axon that many ticks of ITS clock later, carrying the wait id and timesup:1.  So
//    the wait has two futures, the answer's and the deadline's, and whichever lands first ends it (Theory's twin of the House's
//     %timesup — Coding_guide "timesup"; AtheoryNexus_todo F: postdated, the fourth motion)
TheA_ask(w, axon, sc, within):
    let n = (w.o({ TheAAsked: 1 })[0]?.sc.count || 0) + 1
    w.oai({ TheAAsked: 1 }, { count: n })
    let id = this.TheA_A(w)?.sc.A + '#' + n
    w.i({ TheAWait: id, on: axon, ...sc, ...(within ? { within } : {}) })
    this.TheA_send(w, axon, { wait: id, by: this.TheA_A(w)?.sc.A, ...sc })
    if (within) this.TheA_send(w, 'post', { wait: id, in: within, ...sc })
    return id

// TheA_answer — answer an ask: its wait id goes back, and ADDRESSED to its asker (to:<by>) so only the asker is visited.  An answer sent
//  plainly (TheA_send with wait:) reaches every hearer of the axon and ends only the asker's wait — the others are visited for nothing
TheA_answer(w, axon, ask, sc):
    this.TheA_send(w, axon, { ...sc, wait: ask.wait }, ask.by)

// the end of a move's waits: each pulse carrying wait:<id> ends that wait if it still stands.  An answer ending a wait that was
//  postdated REVOKES its letter (a pulse on post — nobody reaches into the Postbox), so a deadline that can no longer matter never
//   visits the asker.  A pulse for a wait that is gone, sent to an ask THIS compartment made, arrived LATE — kept as
//    %TheALate:<id>,n (what it was: an answer after the deadline, or a deadline after the answer), never eaten silently
TheA_waits_end(w, pulses):
    let me = this.TheA_A(w)?.sc.A + '#'
    for (const pulse of pulses) {
        let id = pulse.sc.wait
        if (!id) continue
        let held = w.o({ TheAWait: id })
        if (held.length) {
            if (!pulse.sc.timesup && held.some((x) => x.sc.within)) this.TheA_send(w, 'post', { revoke: id })
            for (const x of held) w.drop(x)
        } else if (!pulse.c.owed && String(id).indexOf(me) === 0) {
            let had = w.o({ TheALate: id })[0]
            w.oai({ TheALate: id }, { n: (had?.sc.n || 0) + 1, ...(pulse.sc.timesup ? { what: 'deadline' } : { what: 'answer' }) })
        }
    }

// THE POSTBOX — a compartment that keeps postdated letters (Theory's own, for every pond).  It hears letters on %TheASynapse:post,wake:post
//  and time on %TheASynapse:clock,wake:tick (from: a clock — so which clock a deadline counts in is a wire, as for a tank).  Each letter
//   is %TheAPostdated:<wait>,due:<tick>,…what was asked; on the tick it comes due it goes back on %TheAAxon:due with timesup:1.  A revoke
//    (revoke:<wait>) drops it unsent.  The letters ARE the pending futures: a snap shows what is due when, and nothing is a timer
//
//      A:Postbox
//        w:TheA_Postbox
//          %TheASynapse:post,from:K_P,wake:post    %TheASynapse:clock,from:Clock_A,wake:tick    %TheAAxon:due
//          Ticks,count=1
//          %TheAPostdated:K_P#1,due=3,food=worms
TheA_Postbox(A, w):
    return

TheA_Postbox_woken(w, synapse, pulse):
    let ticks = w.o({ Ticks: 1 })[0]?.sc.count || 0
    if (synapse.sc.wake === 'post') {
        if (pulse.sc.revoke) {
            for (const x of w.o({ TheAPostdated: pulse.sc.revoke })) w.drop(x)
            return
        }
        let { wait, in: within, synapse: _s, from: _f, ...rest } = pulse.sc
        w.i({ TheAPostdated: wait, due: ticks + Number(within || 1), ...rest })
    } else if (synapse.sc.wake === 'tick') {
        ticks++
        w.oai({ Ticks: 1 }, { count: ticks })
        for (const x of w.o({ TheAPostdated: 1 })) {
            if (x.sc.due > ticks) continue
            let { TheAPostdated: wait, due: _d, ...rest } = x.sc
            this.TheA_send(w, 'due', { wait, timesup: 1, ...rest })
            w.drop(x)
        }
    } else {
        w.oai({ log: 'a synapse wakes something the postbox has no handler for: ' + synapse.sc.wake })
    }

// how many waits stand in this House (the As' compartments)
TheA_waits():
    let n = 0
    for (const A of this.TheA_all(this)) {
        for (const w of A.o({ w: 1 })) n += w.o({ TheAWait: 1 }).length
    }
    return n

// TheA_settled — a run is settled when it went quiet AND nothing is owed an answer
TheA_settled(run):
    return !!(run?.sc.quiet && !run.sc.waiting)

// TheA_A — the A a compartment belongs to
TheA_A(w):
    return this.TheA_all(this).find(A => A.o({ w: 1 }).includes(w))

// TheA_rows — what lives in a compartment: the kinds its Sunpit passes over (%TheAPass), or, with no Sunpit, everything that
//  isn't Atheory's own furniture (TheA*)
TheA_rows(w, rows):
    let pit = w.o({ TheASunpit: 1 })[0]
    let kinds = pit ? pit.o({ TheAPass: 1 }).map(pass => pass.sc.TheAPass) : null
    return rows.filter(row => {
        let k = Object.keys(row.sc)[0]
        return kinds ? kinds.includes(k) : !k.startsWith('TheA')
    })

// TheA_turn_commit — one %TheATurn: which synapse woke the compartment, how many pulses it ate, the code it ran under (its A's
//  %TheACode digest), and what changed ACROSS the move — %TheANeu (a row that wasn't there before), %TheAGoner (one that's
//   gone), %TheASent (a pulse it sent).  A Turn is not a counter: three clock pulses are three pond turns and one Turn
TheA_turn_commit(w, was, synapse, pulses, before_all, sent_before, ate, when):
    let before = this.TheA_rows(w, before_all)
    let after = this.TheA_rows(w, w.o())
    let made = (was.sc.made || 0) + 1
    w.oai({ TheAWas: 1 }, { made })
    let code = this.TheA_A(w)?.o({ TheACode: 1 })[0]?.sc.dige
    let round = ate && this.c.run_round
    let turn = was.i({ TheATurn: String(made), synapse: synapse.sc.TheASynapse, pulses, ...(code ? { code_dige: code } : {}), ...(round ? { round } : {}) })
    if (when) {
        turn.c.t0 = when.t0
        turn.c.t1 = when.t1
        if (ate) this.TheA_time(turn, when.t0, when.t1)
    }
    for (const g of ate || []) {
        let row = turn.i({ TheAAte: 1, ...(g.from ? { from: g.from } : {}), ...(g.n > 1 ? { n: g.n } : {}) })
        row.c.first = g.first
        row.c.last = g.last
        if (g.first != null) this.TheA_time(row, g.first, g.last, 'sent')
    }
    let label = (row) => Object.keys(row.sc)[0]
    for (const row of after) {
        if (!before.includes(row)) turn.i({ TheANeu: label(row), of: row.sc[label(row)] })
    }
    for (const row of before) {
        if (!after.includes(row)) turn.i({ TheAGoner: label(row), of: row.sc[label(row)] })
    }
    for (const pulse of this.TheA_outbox(w)) {
        if (sent_before.includes(pulse)) continue
        turn.i({ TheASent: pulse.sc.synapse, ...(pulse.sc.swims ? { of: pulse.sc.swims } : {}) })
        pulse.c.turn = turn
    }
    this.TheA_was_trim(was)

// TheA_was_trim — Turns drop when no reader is behind them: a %TheAReader:<name>,at:<Turn id> on %TheAWas has read every Turn up
//  to at (no at = nothing yet).  A Turn stays while any reader hasn't read it; once every reader has, only the last keep stay
TheA_was_trim(was):
    let readers = was.o({ TheAReader: 1 })
    let floor = readers.length ? Math.min(...readers.map(r => Number(r.sc.at || 0))) : Infinity
    let turns = was.o({ TheATurn: 1 })
    let extra = turns.length - (was.sc.keep || 1)
    for (const turn of turns) {
        if (extra <= 0 || Number(turn.sc.TheATurn) > floor) break
        was.drop(turn)
        extra--
    }

// TheA_read — a reader reads a compartment's history: every Turn after where it got to, oldest first, and it is now up to date
TheA_read(w, name):
    let was = w.o({ TheAWas: 1 })[0]
    if (!was) return []
    let reader = was.oai({ TheAReader: name })
    let read = was.o({ TheATurn: 1 }).filter(turn => Number(turn.sc.TheATurn) > Number(reader.sc.at || 0))
    if (was.sc.made) was.oai({ TheAReader: name }, { at: String(was.sc.made) })
    this.TheA_was_trim(was)
    return read
//#region Seem — spheres over a compartment (Atheory_todo §0.5)
//  A Seem keeps a Trace point (a D) for each row of the kinds it holds, re-paired every walk by Selection's resolve() —
//   identity OBSERVED, by what the Trace copies off the row (its mainkey's value as of:, and the rest), so a name holds an
//    egg that hatches together as the same point, now a fish.  Anything hung on a point (a %TheARegard) is an epiphyte: it rides
//     along while the point is paired and goes when the point goes, so nobody tidies.
//  The past is not the Trace's: a copy of the rows kept at a moment is a mark in the compartment's Was (K — kept only because
//   something asked).  Rolling back mints the rows again from it, and the next walk pairs the new particles to the same
//    points.  Without a mark there is no rollback, and that's fine: code shouldn't throw, and when it does, restart the run.
//
//      w:Athe_Tank
//        Egg:chub 9,born=19                   a row (Said)
//        TheAWas                              the compartment's past (its Turns too, when woken with a keep)
//          TheAMark:20,dontSnap=1             a holster: copies of the rows at turn 20 (the line snaps, the copies don't)
//        TheASeem:rows,walks=4
//          TheAKind:Egg …                     what it holds, one row per kind
//          TheASphere:eye,tense=Regard        a declared sphere; nothing is written into an undeclared one
//          TheATrace:Egg,of=chub 9,born=19     a point
//            TheARegard:eye,seen=4            another organ's opinion of it
//          TheAWalk:4                         what the last walk saw happen: TheABecame, TheANeu, TheAGoner

// TheA_seem — stand a Seem over a compartment, holding these kinds of row
TheA_seem(w, name, kinds):
    let seem = w.oai({ TheASeem: name })
    for (const kind of kinds) seem.oai({ TheAKind: kind })
    return seem

TheA_seem_kinds(seem):
    return seem.o({ TheAKind: 1 }).map(kind => kind.sc.TheAKind)

// what a Seem's points keep of their rows: a Seem holding says keeps the keys it holds as %TheASay (maybe none: only the row's
//  name); without, everything.  A sprinkle sucked out of a pile keeps only what it was sucked out for, so a change to anything
//   else is no change to it (a view's equivalence, Stuffica.g)
TheA_seem_says(seem):
    return seem.sc.says ? seem.o({ TheASay: 1 }).map(say => say.sc.TheASay) : null

// where a Seem's rows live: its compartment, or what its .c.from holds — rows held ELSEWHERE (a screen's view of Story's steps,
//  kept in the screen's own compartment).  Runtime, as a ref is: whoever stood the Seem points it, and points it again when the
//   pile is replaced.  Pointed at nothing, it reads its own compartment, where there are no rows of its kinds
//  A deep Seem (%TheADeep, kinds *) is the exception: its own compartment is the one tree it must never walk — the compartment
//   holds the Seem, the Seem grows a point for every row it walks, so the walk goes down into the points it is making, a tree
//    growing as fast as it is walked, all in microtasks, and the tab freezes (2026-10-25: Storica's snap view, pointed at null
//     until a step is opened, froze every runner at the start of every run).  Pointed at nothing, a deep Seem reads an empty tree
TheA_seem_source(w, seem):
    if (seem.c.from) return seem.c.from
    if (!seem.o({ TheADeep: 1 }).length) return w
    seem.c.nothing = seem.c.nothing || new TheC({ c: {}, sc: { TheANothing: 1 } })
    return seem.c.nothing

// a row's sc as a Trace point's: TheATrace:<its mainkey>,of:<that key's value>, then everything else it says — what the machine
//  believes the row's shape is.  resolve() pairs on whichever key:values are least ambiguous, so a named row holds together by
//   its name and a nameless one by whatever else it carries (owner: data without declared names is meant to be as okay as
//    possible).  D%* is written here once and never edited; one day this is where identity is DERIVED (a normalised title,
//     a digest) as well as copied.  A copy of the past is not the Trace's job: that's a mark, in the Was
TheA_trace_sc(sc, says):
    let k = Object.keys(sc)[0]
    let held = { TheATrace: k, of: sc[k] }
    for (const key of Object.keys(sc)) {
        if (key !== k && (!says || says.includes(key))) held[key] = sc[key]
    }
    return held

// the rows a Seem holds, in its compartment
TheA_seem_rows(w, seem):
    let kinds = this.TheA_seem_kinds(seem)
    return this.TheA_seem_source(w, seem).o().filter(row => kinds.includes(Object.keys(row.sc)[0]))

// TheA_seem_walk — one walk: the Trace points follow the rows, paired to last walk's by resolve(); what happened is the new
//  %TheAWalk.  Async (Selection is), so a routine awaits it between turns — a move never walks.
//  A Seem holding %TheADeep holds a whole tree: its kinds pick the top rows (TheAKind:* — any), and below them every row, to any
//   depth, is a point nested as the rows are — a snap decoded to C, seen whole.  Pointed at another tree (its .c.from) it RE-SEATS:
//    each point pairs with the one it was, so the view holds still and what fits stays put.  Every point says how this walk took
//     it (.c.how: fit — paired and unchanged; shift — paired, changed; neu — new; .c.at the walk), and the walk tallies them
//      (fit, shift, neu, gone; reseat when the tree was another one) — what a screen glows by
async TheA_seem_walk(w, name):
    let seem = w.o({ TheASeem: name })[0]
    if (!seem) return null
    let kinds = this.TheA_seem_kinds(seem)
    let says = this.TheA_seem_says(seem)
    let deep = seem.o({ TheADeep: 1 }).length
    let gate = deep && seem.o({ TheADeep: 1 })[0].sc.open ? this.TheA_seem_gate(seem) : null
    let walks = (seem.sc.walks || 0) + 1
    let source = this.TheA_seem_source(w, seem)
    let reseat = deep && seem.c.walked_from !== undefined && seem.c.walked_from !== source
    seem.c.walked_from = source
    let tally = { fit: 0, shift: 0, neu: 0 }
    let said = (D) => Object.entries(D.sc).map(([k, v]) => k + '=' + v).join(',')
    let Se = seem.c.Se
    if (!Se) {
        Se = new Selection()
        seem.c.Se = Se
    }
    // the Selection pins a top D to one walk (est_D_T); forget the last walk's, as Repli's Sent tree does
    seem.c.T = null
    // a Seem holding %TheAOver walks the As standing in its world's A, and their rows: a pond's view of its tanks
    let over = seem.o({ TheAOver: 1 }).length
    let rows_of = (v) => (v ? v.o().filter(row => row !== w && (kinds.includes('*') || kinds.includes(Object.keys(row.sc)[0]))) : [])
    let row_depth = over ? 2 : 1
    let became = []
    let neus = []
    let goners = []
    let all_gone = []
    let all_neu = []
    await Se.process({
        n: over ? this.TheA_A(w) : source,
        process_D: seem,
        match_sc: {},
        trace_sc: { TheATrace: 1 },
        each_fn: async (D, n, T) => {
            let depth = T.c.path.length - 1
            if (depth === 0) T.sc.more = over ? n.o({ A: 1 }) : rows_of(n)
            if (over && depth === 1) T.sc.more = rows_of(n.o({ w: 1 })[0])
            // a deep Seem never walks its own compartment (the points it is making — see TheA_seem_source).  One holding
            //  %TheADeep,open walks below a point only when its gate says so (TheA_seem_opened: Stuffica's Stuffmush, the screen
            //   asking for more); a shut point keeps how many it holds on .c.kids, which the view says.  A point's .c.where is its
            //    path of keys from the top — what the gate is asked by, the same walk after walk (a Dip is new for a new point)
            if (deep && depth >= 1) {
                let kids = n.o().filter(kid => kid !== w)
                let up = depth > 1 ? T.c.path[T.c.path.length - 2]?.sc.D : null
                D.c.where = (up?.c.where ? up.c.where + '/' : '') + this.TheA_point_key(D)
                if (gate && !this.TheA_seem_opened(gate, D.c.where, Object.keys(n.sc)[0])) {
                    D.c.kids = kids.length
                    T.sc.more = []
                } else {
                    if (D) D.c.kids = null
                    T.sc.more = kids
                }
            }
        },
        trace_fn: async (uD, n, T) => uD.i(this.TheA_trace_sc(n.sc, says)),
        traced_fn: async (D, bD, n, T) => {
            D.c.C = n
            if (seem.sc.dip) this.TheA_dip(seem, D, T)
            if (deep) {
                D.c.how = !bD ? 'neu' : said(bD) === said(D) ? 'fit' : 'shift'
                // what a shifted point WAS (its line as last walk said it) — runtime only, for a view to say a changed line's old value
                //  (Storica's snap view, Aprac_todo §0 2026-11-28 item 2)
                D.c.was = D.c.how === 'shift' ? said(bD) : undefined
                D.c.at = walks
                tally[D.c.how]++
            }
            if (T.c.path.length - 1 === row_depth && bD && bD.sc.TheATrace !== D.sc.TheATrace) became.push([D, bD])
        },
        resolved_fn: async (T, N, gone, neu) => {
            for (const D of gone) all_gone.push([D, T.sc.D])
            for (const D of neu) all_neu.push([D, T.sc.D])
            if (T.c.path.length - 1 !== row_depth - 1) return
            for (const D of gone) goners.push([D, T.sc.D])
            for (const D of neu) neus.push([D, T.sc.D])
        },
    })
    w.oai({ TheASeem: name }, { walks })
    for (const old of seem.o({ TheAWalk: 1 })) seem.drop(old)
    let walk = seem.i({ TheAWalk: String(walks), ...(deep ? this.TheA_nonzero({ reseat: reseat ? 1 : 0, ...tally, gone: all_gone.length }) : {}) })
    // where each point that went was (a deep walk): runtime, never snapped — a focus shows a goner under the point that held it
    //  (Stuffica_focus).  [gone D, the D it hung under]; the next walk replaces it
    if (deep) seem.c.gone = all_gone
    for (const [D, bD] of became) walk.i({ TheABecame: D.sc.TheATrace, of: D.sc.of, was: bD.sc.TheATrace })
    let where = (up) => (over && up && up !== seem ? { in: this.TheA_point_key(up) } : {})
    for (const [D, up] of neus) walk.i({ TheANeu: D.sc.TheATrace, of: D.sc.of, ...where(up) })
    for (const [D, up] of goners) walk.i({ TheAGoner: D.sc.TheATrace, of: D.sc.of, ...where(up) })
    let limbo = seem.o({ TheALimbo: 1 })[0]
    if (limbo) this.TheA_seem_limbo(seem, limbo, walk, walks, all_gone, all_neu)
    return walk

// a tally said without its zeros: a count of nothing is absent, as a false is
TheA_nonzero(o):
    let out = {}
    for (const [k, v] of Object.entries(o)) {
        if (v) out[k] = v
    }
    return out

// TheA_dip — a point's own name, for whoever must tell points apart over time (a UI keying an {#each}).  A Seem holding dip
//  stamps each new point with %Dip:seem,value:<name>_<n> — the Cyto/Waft protocol (Hovercraft Dip_assign): a slot claimed from
//   the nearest Dip above, the Seem's own row seeding it.  It hangs ON the point, so it rides resume like a regard: the same
//    point keeps it walk after walk, and a point that moves through limbo carries it.  Never reused, so a gone point's name
//     can't turn up on a stranger
TheA_dip(seem, D, T):
    let have = D.o({ Dip: 'seem' })[0]
    if (have) return have.sc.value
    let above = T.c.path.slice(0, -1).reverse().map(t => t.sc.D).find(uD => uD && uD !== seem && uD.o({ Dip: 'seem' }).length)
    let holder = above || seem
    let up = holder.o({ Dip: 'seem' })[0] || holder.i({ Dip: 'seem', value: String(seem.sc.TheASeem) })
    let i = (up.sc.i || 0) + 1
    holder.oai({ Dip: 'seem' }, { i })
    let value = up.sc.value + '_' + i
    D.i({ Dip: 'seem', value })
    return value

// a gated Seem's asks, read once a walk: %TheAOpen:<where> opens a point, %TheAShut:<where> keeps it shut, %TheAAuto:<kind> opens
//  every row of that kind nobody shut.  Sets — a Seem holds a point for every row it walked, so asking it per point is quadratic
TheA_seem_gate(seem):
    let set = (k) => new Set(seem.o({ [k]: 1 }).map(row => String(row.sc[k])))
    return { open: set('TheAOpen'), shut: set('TheAShut'), auto: set('TheAAuto') }

// is the point at where (of this kind) open, by a gate
TheA_seem_opened(gate, where, kind):
    if (gate.open.has(where)) return true
    if (gate.shut.has(where)) return false
    return gate.auto.has(kind)

// TheA_seem_limbo — atoms that move in the structure.  resolve() pairs a point only among its siblings, so a row that leaves one
//  place and turns up in another (a fish down a stream) is a goner here and a newcomer there.  A Seem holding %TheALimbo,keep:<n>
//   keeps each gone point, with what hung on it, for n walks; a newcomer with the same key is that point MOVED — it gets its
//    epiphytes back and the walk says %TheAMoved,from,to.  What never comes back drops out of limbo, gone for good
TheA_seem_limbo(seem, limbo, walk, walks, gone, neu):
    let kinds = this.TheA_seem_kinds(seem)
    let where = (up) => (up && up !== seem ? this.TheA_point_key(up) : 'here')
    for (const [D, up] of gone) {
        if (kinds.includes(D.sc.TheATrace)) this.TheA_copy_all(limbo, D, { from: where(up), gone_at: walks })
    }
    for (const [D, up] of neu) {
        let key = this.TheA_point_key(D)
        let was = limbo.o({ TheATrace: 1 }).find(point => this.TheA_point_key(point) === key)
        if (!was) continue
        for (const epi of was.o()) {
            if (!epi.sc.TheATrace) this.TheA_copy_all(D, epi, {})
        }
        walk.i({ TheAMoved: D.sc.TheATrace, of: D.sc.of, from: was.sc.from, to: where(up) })
        limbo.drop(was)
    }
    for (const point of limbo.o({ TheATrace: 1 })) {
        if (walks - point.sc.gone_at >= (limbo.sc.keep || 1)) limbo.drop(point)
    }

// a particle copied whole, everything under it too, with extra keys on the copy
TheA_copy_all(into, C, extra):
    let kept = into.i({ ...C.sc, ...extra })
    for (const kid of C.o()) this.TheA_copy_all(kept, kid, {})
    return kept

// the Trace point of a row, by its mainkey's value
TheA_seem_point(seem, of):
    return seem.o({ TheATrace: 1 }).find(point => point.sc.of === of)

// TheA_sphere — declare a sphere on a Seem: its name and tense (Regard: another organ's opinion of each point)
TheA_sphere(seem, name, tense):
    return seem.oai({ TheASphere: name }, { tense })

// TheA_regard — an organ's opinion of a point, written ON the point, so it lives and dies with it
TheA_regard(seem, point, name, sc):
    if (!seem.o({ TheASphere: name }).length) {
        seem.oai({ log: 'nothing is written into an undeclared sphere: ' + name })
        return null
    }
    return point.oai({ TheARegard: name }, sc)

TheA_regard_of(seem, point, name):
    return point.o({ TheARegard: name })[0]

// every regard of one sphere, wherever it is kept
TheA_regards(seem, name):
    return seem.o({ TheATrace: 1 }).flatMap(point => point.o({ TheARegard: name }))

// TheA_was — a compartment's Was: its past, there only because something asked for it (a keep of Turns for readers; a mark)
TheA_was(w):
    return w.oai({ TheAWas: 1 })

// TheA_seem_mark — keep a copy of the rows the Seem holds, in the compartment's Was.  The mark is a holster: the rows in it are
//  copies, never read as the compartment's own.  Not snapped: the line says it's kept
TheA_seem_mark(w, name, label):
    let seem = w.o({ TheASeem: name })[0]
    if (!seem) return null
    let was = this.TheA_was(w)
    for (const old of was.o({ TheAMark: String(label) })) was.drop(old)
    let mark = was.i({ TheAMark: String(label), dontSnap: 1 })
    for (const row of this.TheA_seem_rows(w, seem)) this.TheA_copy_all(mark, row, {})
    return mark

TheA_mark_of(w, label):
    return w.o({ TheAWas: 1 })[0]?.o({ TheAMark: String(label) })[0]

// TheA_seem_rollback — the compartment as it was at a mark: every row of the Seem's kinds dropped, and minted again from the
//  mark's copies, in order.  The particles are new; the next walk pairs them to the same points, so what hangs on a point
//   survives by the alignment alone.  The Seem's kinds are how much to re-synthesise — not a transaction over everything
TheA_seem_rollback(w, name, label):
    let seem = w.o({ TheASeem: name })[0]
    let mark = this.TheA_mark_of(w, label)
    if (!seem || !mark) return false
    // a mark that came back from text folded (it doesn't persist) holds nothing to roll back to: refused, said, the rows untouched
    if (mark.sc.folded) {
        seem.oai({ TheARefused: 'rollback', mark: String(label) }, { why: 'the mark was not kept across the reload' })
        return false
    }
    for (const row of this.TheA_seem_rows(w, seem)) w.drop(row)
    for (const kept of mark.o()) this.TheA_copy_all(w, kept, {})
    return true

// a row said plainly (its kind and what it carries, not its name), its kids too — two rows are the same state when these
//  match ('' is absent)
TheA_row_say(row):
    if (!row) return ''
    let k = Object.keys(row.sc)[0]
    let sc = [k, ...Object.entries(row.sc).filter(([key]) => key !== k).map(([key, v]) => key + '=' + v)].join(',')
    let kids = row.o().map(kid => this.TheA_row_say(kid))
    return sc + (kids.length ? '[' + kids.join(' ') + ']' : '')

// a point's key: what limbo matches a newcomer on — its kind and name, or its kind alone for a one-of-a-kind row
TheA_point_key(point):
    return point.sc.of === 1 ? point.sc.TheATrace : point.sc.TheATrace + ':' + point.sc.of

// TheA_pair — pair two sets of rows by OBSERVED identity, the way a Seem pairs one walk with the last: each row stands in as
//  its Trace sc, and resolve() pairs the news with the olds.  So an egg on one side and a fish of the same name on the other
//   are one thing (the name holds still; the kind doesn't count).  Returns [old row, new row] pairs, either side maybe absent
async TheA_pair(olds, news):
    let C = new TheC({ c: {}, sc: { TheAPairing: 1 } })
    for (const row of olds) C.i(this.TheA_trace_sc(row.sc)).c.C = row
    let pairs = []
    await C.replace({}, async () => {
        for (const row of news) C.i(this.TheA_trace_sc(row.sc)).c.C = row
    }, { pairs_fn: async (a, b) => { pairs.push([a?.c.C, b?.c.C]) } })
    return pairs

// TheA_seem_fork — a sibling: the mark minted into another compartment, with the same Seem standing there.  Both Wases hold
//  the mark, which is now their BASE — what they last agreed on
async TheA_seem_fork(w, name, label, into):
    let seem = w.o({ TheASeem: name })[0]
    let mark = this.TheA_mark_of(w, label)
    if (!seem || !mark) return null
    let theirs = this.TheA_seem(into, name, this.TheA_seem_kinds(seem))
    for (const policy of seem.o({ TheAPolicy: 1 })) {
        if (!theirs.o({ TheAPolicy: policy.sc.TheAPolicy }).length) this.TheA_copy_all(theirs, policy, {})
    }
    let was = this.TheA_was(into)
    for (const old of was.o({ TheAMark: String(label) })) was.drop(old)
    this.TheA_copy_all(was, mark, {})
    this.TheA_seem_rollback(into, name, label)
    await this.TheA_seem_walk(into, name)
    return theirs

// TheA_merge_policy — a kind's merge said as particles (rules are particles, §0.1): %TheAPolicy:<kind> on the Seem holds
//  %TheAStamp:<key> (newest wins, per key, no base needed) and %TheARides:<key>,on:<stamp> (travels only when its stamp
//   advanced — never on its own).  Given ours and theirs of one thing, the sc ours should become, or null when the policy has
//    nothing to say (no policy for the kind, or one side absent)
TheA_merge_policy(seem, o, t):
    if (!o || !t) return null
    let kind = Object.keys(o.sc)[0]
    let policy = seem.o({ TheAPolicy: kind })[0]
    if (!policy) return null
    let sc = { ...o.sc }
    for (const stamp of policy.o({ TheAStamp: 1 })) {
        let k = stamp.sc.TheAStamp
        if (!((t.sc[k] || 0) > (o.sc[k] || 0))) continue
        sc[k] = t.sc[k]
        for (const rider of policy.o({ TheARides: 1, on: k })) {
            let r = rider.sc.TheARides
            if (t.sc[r] != null) {
                sc[r] = t.sc[r]
            } else {
                delete sc[r]
            }
        }
    }
    return sc

// TheA_seem_merge — theirs comes in as a CANDIDATE, never the truth.  The candidate is handed to resolve(): base↔ours and
//  base↔theirs are paired by observed identity (TheA_pair), and what is new on both sides is paired between them.  Each thing
//   is then decided against the base: what only they changed is taken, what only we changed is kept, what both changed alike is
//    kept once, and what both changed differently is REFUSED — ours stays, and a %TheARefused row says both sides and stays in
//     the snap.  The decisions are the new %TheAMerge:<label> on our Seem, and a walk after re-pairs what was taken
async TheA_seem_merge(ours, theirs, name, label):
    let os = ours.o({ TheASeem: name })[0]
    let ts = theirs.o({ TheASeem: name })[0]
    let mark = this.TheA_mark_of(ours, label)
    if (!os || !ts || !mark) return null
    let base = mark.o()
    let O = this.TheA_seem_rows(ours, os)
    let T = this.TheA_seem_rows(theirs, ts)
    let BO = await this.TheA_pair(base, O)
    let BT = await this.TheA_pair(base, T)
    let things = []
    for (const b of base) {
        things.push({ b, o: BO.find(([x]) => x === b)?.[1], t: BT.find(([x]) => x === b)?.[1] })
    }
    let o_new = BO.filter(([x, y]) => !x && y).map(([, y]) => y)
    let t_new = BT.filter(([x, y]) => !x && y).map(([, y]) => y)
    for (const [o, t] of await this.TheA_pair(o_new, t_new)) things.push({ o, t })
    for (const old of os.o({ TheAMerge: 1 })) os.drop(old)
    let merge = os.i({ TheAMerge: String(label) })
    for (const { b, o, t } of things) {
        let bs = this.TheA_row_say(b)
        let os_ = this.TheA_row_say(o)
        let ts_ = this.TheA_row_say(t)
        let any = t || o || b
        let kind = Object.keys(any.sc)[0]
        let said = { kind, ...(any.sc[kind] === 1 ? {} : { of: any.sc[kind] }) }
        // a kind with a policy is decided by it alone (stamps and riders — no base needed)
        let ruled = this.TheA_merge_policy(os, o, t)
        if (ruled) {
            let moved = Object.keys({ ...ruled, ...o.sc }).filter(k => ruled[k] !== o.sc[k])
            if (moved.length) {
                let row = ours.i(ruled)
                for (const kid of o.o()) this.TheA_copy_all(row, kid, {})
                ours.drop(o)
                let took = merge.i({ TheATook: 'by policy', ...said })
                for (const k of moved) took.i({ TheAKey: k })
            }
            continue
        }
        if (os_ === ts_) continue
        if (os_ === bs) {
            if (o) ours.drop(o)
            if (t) this.TheA_copy_all(ours, t, {})
            merge.i({ TheATook: !t ? 'gone' : !o ? 'new' : 'changed', ...said })
        } else if (ts_ !== bs) {
            merge.i({ TheARefused: 'both changed', ...said, ours: os_ || 'gone', theirs: ts_ || 'gone' })
        }
    }
    await this.TheA_seem_walk(ours, name)
    return merge
//#endregion

//#region The Sunpit, run by Theory — and J (AtheoryNexus_todo §3.8b; owner 2026-11-29 "yes to Y1-3 … experimenting and playing with it
//  is required to discover what it wants to be")
//  A Sunpit is rows: %TheASunpit:<name> holding %TheAPass:<Kind> in order — "this handler over all of these, before the next".  Until now
//   every compartment ran its own by hand (the tank's turn, Pile_turn).  Theory runs it:
//    Y1  TheA_sunpit_turn(w, pit) — each pass, its rows found where `in:` says (a row of w's, by its value), handed to <w>_pass_<Kind>(w, rows,
//         pass), sync (a move is one batch).  Each pass counts `ran`; the pit counts `turns`; it returns how many passes CHANGED their kind
//    Y2  a pass with `watch:<Kinds>` runs only when one of those kinds moved since it last ran (coarse: their rows said as text) — else it
//         counts `slept`.  A derived row stops being re-made when nothing it derives from moved.  ("standing": woken by change)
//    +   a pass with `sends:<axon>` is said out loud by Theory when it changed its rows (the creature speaks on change, unprompted)
//    Y3  a synapse with `pit:<name>` runs that Sunpit when pulsed (TheA_move); an A wearing %TheAJ:<what> is a J, and its pits are its API
//         (TheA_api) — reached by poking one (TheA_poke_pit).  Hosted twice = two As, one code.

// a Sunpit's turn, sync; returns how many passes changed the rows of their own kind
TheA_sunpit_turn(w, pit):
    let me = this.TheA_as(this.TheA_A(w)) || this
    let prefix = String(w.sc.w)
    let changed = 0
    // CULTURE (Atheory_design §1.4, keys on the %TheASunpit line): frontier:turn takes every pass's rows ONCE, as they stood when the turn
    //  began (default: as each pass starts); gone:skip then passes over any of those that have left since (an egg hatched, a fish eaten)
    let at_start = pit.sc.frontier === 'turn' ? new Map() : null
    if (at_start) for (const pass of pit.o({ TheAPass: 1 })) {
        let at0 = pass.sc.in ? this.TheA_sunpit_in(w, String(pass.sc.in)) : w
        if (at0) at_start.set(pass, at0.o({ [String(pass.sc.TheAPass)]: 1 }))
    }
    for (const pass of pit.o({ TheAPass: 1 })) {
        let kind = String(pass.sc.TheAPass)
        let at = pass.sc.in ? this.TheA_sunpit_in(w, String(pass.sc.in)) : w
        if (!at) continue
        if (pass.sc.watch) {
            let saw = this.TheA_kinds_said(at, String(pass.sc.watch).split(' '))
            if (pass.c.saw === saw) {
                pass.sc.slept = (pass.sc.slept || 0) + 1
                continue
            }
        }
        let rows = at_start ? (at_start.get(pass) || []) : at.o({ [kind]: 1 })
        if (at_start && pit.sc.gone === 'skip') rows = rows.filter((r) => !r.c.drop && at.o({ [kind]: 1 }).includes(r))
        // ITS QUERY: a pass runs when its rows are there — its own kind, or any of READS:<Kinds> (the heron reads Fish and Heron: it comes when
        //  there are fish, and leaves when there are none).  ALWAYS: a pass that reads nothing at all (a clock's tick) runs every turn
        let query = pass.sc.reads ? String(pass.sc.reads).split(' ').some((k) => at.o({ [k]: 1 }).length) : rows.length > 0
        if (!query && !pass.sc.always) continue
        let name = prefix + '_pass_' + kind
        let fn = me[name]
        if (!fn) {
            this.TheA_fault(w, 'no_pass', name)
            continue
        }
        let before = this.TheA_kinds_said(at, [kind])
        // MAKES (opt-in): a pass that says what it makes is held to it — every kind it changed beyond those is caught, as a row
        let all_before = pass.sc.makes ? this.TheA_kinds_each(at) : null
        let back = fn.call(me, w, rows, pass)
        if (back && typeof back.then === 'function') this.TheA_fault(w, 'async_pass', name)
        if (all_before) {
            let said = new Set(String(pass.sc.makes).split(' '))
            let after = this.TheA_kinds_each(at)
            for (const k of new Set([...all_before.keys(), ...after.keys()])) {
                if (said.has(k) || all_before.get(k) === after.get(k)) continue
                let had = pit.o({ TheAUndeclared: k, pass: kind })[0]
                pit.oai({ TheAUndeclared: k, pass: kind }, { n: (had?.sc.n || 0) + 1 })
            }
        }
        pass.sc.ran = (pass.sc.ran || 0) + 1
        if (this.TheA_kinds_said(at, [kind]) !== before) {
            changed++
            // SENDS (§3.8e "a creature speaks when what it shows CHANGED"): a pass that says `sends:<axon>` has its rows said out loud by
            //  Theory whenever the pass changed them — each row's value as `says`, its other keys beside — so no handler remembers to
            //  WHEN:<value> says only rows that changed TO that value (a snail's belly turning full — not every change of belly)
            for (const r of pass.sc.sends ? at.o({ [kind]: 1 }) : []) {
                let { [kind]: v, ...rest } = r.sc
                if (pass.sc.when != null && String(v) !== String(pass.sc.when)) continue
                this.TheA_send(w, String(pass.sc.sends), { says: v, ...rest })
            }
        }
        if (pass.sc.watch) pass.c.saw = this.TheA_kinds_said(at, String(pass.sc.watch).split(' '))
    }
    pit.sc.turns = (pit.sc.turns || 0) + 1
    return changed

// every kind in a compartment, each said as text — what a MAKES check compares around one pass (Atheory's own rows left out)
TheA_kinds_each(at):
    let by = new Map()
    for (const r of at.o()) {
        let k = Object.keys(r.sc)[0]
        if (!k || k.startsWith('TheA')) continue
        by.set(k, (by.get(k) || '') + JSON.stringify(r.sc) + '\n')
    }
    return by

// THE PIT AS DATAFLOW (§3.8d): each pass READS its kind and what it watches, and MAKES what it says.  A pass that reads what a LATER pass
//  makes sees last turn's rows — a LAG, written on the pit as %TheALag:<kind>,reader,maker (sometimes wanted; now always visible).  The order
//   that has no lag is derived (reads after makes), or a %TheAFault:cycle when there is none.  Returns that order as pass kinds
TheA_pit_check(pit):
    let passes = pit.o({ TheAPass: 1 })
    let reads = (p) => [String(p.sc.TheAPass), ...String(p.sc.watch || '').split(' ').filter((x) => x), ...String(p.sc.reads || '').split(' ').filter((x) => x)]
    let makes = (p) => String(p.sc.makes || '').split(' ').filter((x) => x)
    for (const old of pit.o({ TheALag: 1 })) pit.drop(old)
    passes.forEach((p, i) => {
        for (const k of reads(p)) {
            for (const q of passes.slice(i + 1)) {
                if (q !== p && makes(q).includes(k)) pit.i({ TheALag: k, reader: p.sc.TheAPass, maker: q.sc.TheAPass })
            }
        }
    })
    // derive: a pass goes after every OTHER pass that makes what it reads (Kahn's, keeping declared order among equals)
    let left = [...passes]
    let order = []
    while (left.length) {
        let next = left.find((p) => !left.some((q) => q !== p && makes(q).some((k) => reads(p).includes(k))))
        if (!next) {
            pit.oai({ TheAFault: 'cycle' }, { among: left.map((x) => x.sc.TheAPass).join(' ') })
            return null
        }
        order.push(String(next.sc.TheAPass))
        left = left.filter((x) => x !== next)
    }
    return order

// some kinds' rows, said as text (coarse — enough to tell "moved"; .c only, never snapped)
TheA_kinds_said(at, kinds):
    let out = []
    for (const k of kinds) for (const r of at.o({ [k]: 1 })) out.push(JSON.stringify(r.sc))
    return out.join('\n')

// where a pass's rows live when it says `in:`: the row under w (two deep) whose first value is that name — a Mag:Taste, a Bag:seeds
TheA_sunpit_in(w, name):
    for (const r of w.o()) {
        if (r.sc[Object.keys(r.sc)[0]] === name) return r
        for (const q of r.o()) if (q.sc[Object.keys(q.sc)[0]] === name) return q
    }
    return null

// the As wearing %TheAJ:<what> (every one, if no what), in tree order
TheA_js(what):
    return this.TheA_all(this).filter((A) => A.o({ TheAJ: what || 1 }).length)

// HOSTING (§3.8, the owner 2026-11-01: "register that whole thing as some named hostable computation"): a J's KIND is declared once, as rows —
//  %TheAKind:<what> holding the world each one starts with (its rows, its Sunpits, its doors, ears and voice) — and TheA_host stands an
//   instance from it: an A wearing %TheAJ:<what>, its world a COPY of the kind's (never shared: rows are an instance's own).  The kind is found
//    nearest the holder, walking out (TheA_seek_out — a pond's kind serves the As in it).  A kind changed later changes only what is hosted after.
//
//      %TheAKind:Snail
//        w:Athe_Snail
//          Leaf:1  Leaf:2  Belly:empty
//          TheASunpit:graze › TheAPass:Leaf · TheAPass:Belly,watch:Leaf
//          TheASynapse:graze,pit:graze
TheA_kind(holder, what):
    return this.TheA_seek_out(holder, { TheAKind: what }) || holder.o({ TheAKind: what })[0] || null

TheA_host(holder, what, name):
    let kind = this.TheA_kind(holder, what)
    if (!kind) return null
    let A = holder.oai({ A: name })
    if (!A.o({ TheAJ: what }).length) A.i({ TheAJ: what })
    let copy = (from, to) => {
        for (const r of from.o()) copy(r, to.i({ ...r.sc }))
    }
    for (const kw of kind.o({ w: 1 })) {
        if (A.o({ w: kw.sc.w }).length) continue
        copy(kw, A.i({ ...kw.sc }))
    }
    // ITS CODE: a kind that says code:<name> and holds %TheALayer:<path>[,dige] stands each host on it — the version the kind names, pinned
    //  (a layer with a dige), else whatever is loaded.  So the kind is a species twice over: what one IS (its rows) and how it BEHAVES (its code)
    if (kind.sc.code) {
        let layers = kind.o({ TheALayer: 1 })
        let pinned = {}
        for (const l of layers) if (l.sc.dige) pinned[l.sc.TheALayer] = l.sc.dige
        this.TheA_code_stand(A, String(kind.sc.code), layers.map((l) => String(l.sc.TheALayer)), kind.sc.variant, pinned)
    }
    return A

// AN END (§3.8, lifecycle as rows): a J ends ITSELF — one of its own passes writes %Gone:<why> in its world — and its holder REAPS it at its
//  edge (after a run, as Meadow moves its board): every A held here whose world says Gone is dropped, and named in what this returns, with its
//   kind, so the holder may host another in its place.  Nobody reaches in to end anybody; a pulse addressed to one already reaped spills
TheA_reap(holder):
    let out = []
    for (const A of holder.o({ A: 1 })) {
        let gone = A.o({ w: 1 }).map((x) => x.o({ Gone: 1 })[0]).find((x) => x)
        if (!gone) continue
        out.push({ name: String(A.sc.A), why: String(gone.sc.Gone), kind: A.o({ TheAJ: 1 })[0]?.sc.TheAJ })
        holder.drop(A)
    }
    return out

// A SPECIES UPGRADED: a kind takes a new version of one of its files (its layer row now names that dige), and every J hosted from it under
//  this holder is pushed it (TheA_code_push_to — in a Story run it waits for the seam, as any push does).  One hosted after is born on it.
//   A J of another kind, or of none, is untouched.  Returns how many were pushed
TheA_kind_push(holder, what, path, dige, variant):
    let kind = this.TheA_kind(holder, what)
    if (!kind) return 0
    kind.oai({ TheALayer: path }, { dige })
    if (variant) kind.sc.variant = variant
    let n = 0
    for (const A of holder.o({ A: 1 })) {
        if (!A.o({ TheAJ: what }).length) continue
        this.TheA_code_push_to(this, A, path, dige, variant)
        n++
    }
    return n

// a J's API: its DOORS — the Sunpits a synapse with no from: reaches, by name (a pulse on one runs it).  A pit synapse WITH from: is an EAR:
//  it hears whoever it names (or a kind, J:<what>); nobody knocks on an ear (Meadow, 2026-11-29: `:poke Thrush listen` handed it an empty letter)
TheA_api(A):
    let out = []
    // …and not the OUTSIDE's door: a synapse fed by a taped IO (%TheAIO of its name) takes only what the tape says — a hand knocking there
    //  would slip in input no replay could know (Meadow's sun)
    for (const w of A.o({ w: 1 })) for (const s of w.o({ TheASynapse: 1 })) if (s.sc.pit && !s.sc.from && !w.o({ TheAIO: s.sc.TheASynapse }).length && w.o({ TheASunpit: s.sc.pit }).length) out.push(String(s.sc.pit))
    return out

// a J's ears: what it listens for — the sender (a name, or J:<what> for a kind) and the Sunpit it lands in
TheA_ears(A):
    let out = []
    for (const w of A.o({ w: 1 })) for (const s of w.o({ TheASynapse: 1 })) if (s.sc.pit && s.sc.from) out.push(String(s.sc.from) + '→' + String(s.sc.pit))
    return out

// poke a J through its API: a pulse on the synapse that reaches that Sunpit.  The caller runs (TheA_run with this A ready)
TheA_poke_pit(A, pit, sc):
    for (const w of A.o({ w: 1 })) {
        let s = w.o({ TheASynapse: 1 }).find((x) => x.sc.pit === pit && !x.sc.from)
        if (s) {
            s.i({ TheAPulse: 1, ...(sc || {}) })
            return A
        }
    }
    return null
//#endregion

//#region Persist — what of an A outlives a reload
//  A reload keeps what is particles and loses .c.  TheA_persist says an A as text, and TheA_thaw stands it again from that
//   text; between them, everything on .c is gone (a Seem's Selection, every D's Travel).  A particle marked dontSnap says it
//    doesn't persist: its line is kept, with folded:1, and what's under it is left out — as Story's snap folds it (enWaft
//     itself ignores the flag, so Theory folds first)

// TheA_persist — an A as text, its dontSnap subtrees folded
async TheA_persist(A):
    let fold = (C) => {
        let kept = new TheC({ c: {}, sc: C.sc.dontSnap ? { ...C.sc, folded: 1 } : { ...C.sc } })
        if (!C.sc.dontSnap) {
            for (const kid of C.o()) kept.i(fold(kid))
        }
        return kept
    }
    let out = await this.enWaft(fold(A))
    if (out.errors?.length) return null
    return out.snap

// TheA_thaw — an A stood again from its text, in H
TheA_thaw(H, snap):
    let { C } = this.decode_wh_lines(snap)
    if (C) H.i(C)
    return C
//#endregion
//#region The cursor — every compartment on this tab, read from anywhere (2026-11-19)
//  What a compartment keeps is already the whole story: its tape (%TheAIO > %TheAHeard — what arrived) and its rows (what its move
//   decided: %Arrived, %Take, %Built, %Sounding …).  The verb `tapes` says them for every A on every House of this tab, so one tab can
//    read another's (Land's `:ask tapes --to=<pub>`, `runner_ask tapes --player=<pub>`) — the cursor that goes all the way round the
//     program, one compartment at a time.  Read only.
verbs_Theory():
    let H = this
    return [
        { name: 'tapes', where: 'terminal', writes: 0, args: '[--n=3] [--grep=<A or w name>]',
          desc: 'every Atheory compartment on this tab — what arrived on its tapes and what its move decided',
          run: (w, a) => H.TheA_tapes(a) },
        { name: 'sees', where: 'terminal', writes: 0, args: '[--grep=<A or w name>]',
          desc: 'who each compartment reads by name — its TheASees rows resolved from where it stands — and the file each side came from',
          run: (w, a) => H.TheA_sees(a) },
        { name: 'letters', where: 'terminal', writes: 0, args: '[--grep=<House or path>]',
          desc: 'the post office — every House on this tab: letters sent and not yet read · timesups posted to the future · the holds Story waits on',
          run: (w, a) => H.TheA_letters(a) },
        { name: 'poke', where: 'terminal', writes: 0, args: '<A> [pit]',
          desc: 'poke a J through its API — a pulse on the synapse that reaches that Sunpit (its first, if no pit) — and say what doors it has',
          run: (w, a) => H.TheA_poke_verb(a) },
    ]

// :poke <A> [pit] — reach a J the only way it can be reached: through one of its Sunpits.  The A is the one of that name nearest the top
//  House (any depth — a creation's creatures stand in its A); its holder's think runs it (a creation's step, a House's run loop)
TheA_poke_verb(a):
    let name = String(a.verb || a.name || '').trim()
    if (!name) return { js: (this.TheA_js().length ? this.TheA_js() : this.top_House().TheA_js()).map((A) => A.sc.A + ' (' + A.o({ TheAJ: 1 })[0].sc.TheAJ + ') doors: ' + (this.TheA_api(A).join(' ') || '—') + (this.TheA_ears(A).length ? ' · ears: ' + this.TheA_ears(A).join(' ') : '')) }
    // the J of that name on THIS House first (a Book's Run House stands its own), then anywhere on the tab from the top
    let A = this.TheA_all(this).find((x) => x.sc.A === name) || this.TheA_all(this.top_House()).find((x) => x.sc.A === name)
    if (!A) return { error: 'no A called ' + name + ' on this tab — :poke with no name lists the Js' }
    let api = this.TheA_api(A)
    let outside = A.o({ w: 1 }).some((x) => x.o({ TheASynapse: 1 }).some((y) => y.sc.pit && x.o({ TheAIO: y.sc.TheASynapse }).length))
    if (!api.length) return { error: name + ' has no doors' + (outside ? ' a hand may knock — its way in is the outside\'s — fed by a tape' : this.TheA_ears(A).length ? ' — only ears (' + this.TheA_ears(A).join(' ') + '): it hears, nobody knocks' : ' — no synapse names a Sunpit (pit:)') }
    let pit = String((a.args && a.args[1]) || api[0])
    if (!api.includes(pit)) return { error: name + ' has no door called ' + pit + ' — its doors: ' + api.join(' ') }
    let taped = this.TheA_knock(A, pit)
    this.top_House().main?.()
    return { poked: name, door: pit, doors: api, ...(taped ? { taped } : {}) }

// THE OUTSIDE TAPE — ONE PER WORLD (owner 2026-11-30: "do the one outside tape per world, it seems obvious to chase elegance").  A holder's
//  world may keep ONE tape for everything that comes into anything standing in it (or deeper) from outside the House: %TheAOutside.  A door
//   the outside feeds (%TheAIO:<synapse>, said to through TheA_io — a clock's beat) and a hand's knock on a J's door (TheA_knock — :poke,
//    :knock, a 🚪 on the tour, a tuning) land on it alike, in the order they came: each a %TheAHeard naming where it went (at:<A>, door:),
//     what it carried, and its TAKE — the holder's run that ate it (TheA_outside_took, called after each run).  So a beat and a knock are
//      ordered by the tape itself (the hand tape's after:<A>/<io> — how far ANOTHER tape had got — is gone), nothing from outside can reach a
//       J below it untaped, and a replay is generic (TheA_outside_replay): stand the world again, put each take back through the doors it
//        came in by, run once per take.  The tape writes itself again as it goes, so the replayed past is the tape's past.
//  A compartment with no %TheAOutside above it keeps the older shape — its arrivals on its own %TheAIO (the AthePond Books' tapes).
//
//      A:Meadow / w:Meadow
//        %TheAOutside,heard:41,takes:38,keep:600
//          %TheAHeard:40,take:37,at:Sun,door:outside,beat:33         ← the outside, at the sun's fed door
//          %TheAHeard:41,take:38,at:Snail_2,door:graze,by:hand        ← a hand, at a snail's door
//          %TheAHeard:42,take:38,at:Meadow,door:knob,by:hand,knob:regrow,set:2   ← a tuning, knocked on the meadow's own door
//
// TheA_outside — the outside tape an A's arrivals go on, and the world holding it: the nearest %TheAOutside, its own world first, then
//  each A it stands in, outward (as TheA_seek_out).  Null when none is near
TheA_outside(A):
    for (let a = A; a; a = this.TheA_up(a)) {
        for (const w of a.o({ w: 1 })) {
            let tape = w.o({ TheAOutside: 1 })[0]
            if (tape) return { tape, w }
        }
    }
    return null

// TheA_outside_hear — write one arrival on A's outside tape: where it went, what it carried (sc), who brought it (by: hand — absent for a
//  fed door), and the take it goes in.  Returns the Heard, or null when no tape is near
TheA_outside_hear(A, door, sc, by):
    let near = this.TheA_outside(A)
    if (!near) return null
    let tape = near.tape
    let n = Number(tape.sc.heard || 0) + 1
    tape.sc.heard = String(n)
    let heard = tape.i({ TheAHeard: String(n), take: String(Number(tape.sc.takes || 0) + 1), at: String(A.sc.A), door: String(door), ...(by ? { by } : {}), ...(sc || {}) })
    let all = tape.o({ TheAHeard: 1 })
    while (tape.sc.keep && all.length > Number(tape.sc.keep)) tape.drop(all.shift())
    return heard

// TheA_outside_took — the holder of w ran: whatever arrived since its last run went in this take.  Call it after each run that could
//  have eaten an arrival (Meadow_run); a call with nothing new does nothing
TheA_outside_took(w):
    let tape = w?.o({ TheAOutside: 1 })[0]
    if (!tape) return
    let last = tape.o({ TheAHeard: 1 }).slice(-1)[0]
    if (last && Number(last.sc.take) > Number(tape.sc.takes || 0)) tape.sc.takes = String(last.sc.take)

// TheA_outside_takes — w's outside tape as plain takes, oldest first: [{ take, heard: [{ at, door, by, sc }] }].  Plain objects, so they
//  outlive the world they came from (a replay stands the world again before it reads them)
TheA_outside_takes(w):
    let tape = w?.o({ TheAOutside: 1 })[0]
    let takes = []
    for (const h of tape ? tape.o({ TheAHeard: 1 }) : []) {
        let { TheAHeard, take, at, door, by, ...sc } = h.sc
        let one = { at: String(at), door: String(door), by: by ? String(by) : '', sc }
        let last = takes[takes.length - 1]
        if (last && last.take === Number(take)) {
            last.heard.push(one)
        } else {
            takes.push({ take: Number(take), heard: [one] })
        }
    }
    return takes

// TheA_outside_replay — play takes back into a holder stood again: each take's arrivals through the doors they came in by (a fed door by
//  TheA_io, a hand's by TheA_knock — so the tape is written again as it goes), then run(), once per take, as the holder ran live.  Returns
//   how many went in, and where any could not (no A of that name — a replay that has already diverged)
TheA_outside_replay(holder, takes, run):
    let went = 0
    let missed = []
    let find = (name) => holder.sc.A === name ? holder : this.TheA_all(holder).find((x) => x.sc.A === name)
    for (const t of takes) {
        for (const h of t.heard) {
            let A = find(h.at)
            let ok = A ? (h.by === 'hand' ? this.TheA_knock(A, h.door, h.sc) != null : this.TheA_io(A, h.door, h.sc) != null) : false
            if (ok) {
                went++
            } else {
                missed.push(h.at + '/' + h.door)
            }
        }
        run()
    }
    return { went, missed }

// TheA_knock — a hand knocks on a J's door: a pulse on the synapse reaching that Sunpit (TheA_poke_pit), written on the nearest outside
//  tape as by:hand.  Returns the Heard's number (0: no tape near — the knock went in untaped), or null when A has no such door
TheA_knock(A, pit, sc):
    if (!this.TheA_poke_pit(A, pit, sc)) return null
    return Number(this.TheA_outside_hear(A, pit, sc, 'hand')?.sc.TheAHeard || 0)

// TheA_watch — wait for a truth, by letters (AtheoryNexus_todo F, stage 2).  The poll loops (Sounditron_await, VytoStaple_await …)
//  sleep 300ms at a time off the House: a wait nobody can see.  This is the same wait as rows: a held-open %req:<name> carrying two
//   timesups — the DEADLINE (method: what to decide if the truth never comes) and a LOOK every `every` seconds (TheA_watch_look),
//    which finishes the req the moment truth_fn() holds and otherwise re-arms itself.  Both hold Story's snap; the post office
//     (:letters) shows both.  The deadline is armed first, so when both come due together it decides first.  A deadline method that
//      neither finishes nor drops the req leaves it standing, unfinished, in the snap — the looking stops, a visible tell.
TheA_watch(w, name, secs, truth_fn, method, every, resolve):
    let req = w.oai({ req: name })
    req.c.do_fn = () => {}
    req.c.truth = truth_fn
    req.c.every = every || 0.3
    // TheA_until's promise rides the req from the START, so every way the watch ends answers it (the first cut set it after this
    //  returned — a truth already true here finished the req unanswered and the awaiter hung: VytoBunch/VytoOrchestra ⏱)
    if (resolve) req.c.resolve = resolve
    this.i_req_timesup(req, secs, method)
    // an async truth (a Promise) is never taken as true here — the first look awaits it
    let now = truth_fn()
    if (now && typeof now.then !== 'function') {
        this.TheA_watch_done(req)
        return req
    }
    this.i_req_timesup(req, req.c.every, 'TheA_watch_look')
    return req

TheA_watch_look(req, row):
    if (req.sc.finished || req.c.drop) return
    let truth = req.c.truth
    // await: a truth may be async, and a Promise is always truthy (the bug VytoStaple_await's header records)
    if (truth && await truth()) {
        // awaited (TheA_until): the AWAITER's own settle is the news — waking here too added a round the sleep loops never had
        //  (VytoMemo step 3: round 4 → 5), so say nothing happened; a plain watch's finish IS the news, so wake
        let awaited = !!req.c.resolve
        this.TheA_watch_done(req)
        if (awaited) return false
        return
    }
    let due = req.o({ timesup: 1 }).find((t) => t.sc.timesup !== 'TheA_watch_look')
    if (due && !due.sc.fired) this.i_req_timesup(req, req.c.every || 0.3, 'TheA_watch_look')
    // nothing happened: say so (false — e_timesup then wakes nobody) and only NUDGE, ambiently, as the sleep loops did with main().
    //  A forced think per look turned VytoMemo's 5 rounds into 64 and changed what its "forced repaints" step measures
    this.main()
    return false

// the one way a watch ends well: finished, and (for TheA_until) answered and dropped
TheA_watch_done(req):
    req.c.up.finish(req)
    if (req.c.resolve) {
        req.c.resolve(true)
        req.c.up.drop(req)
    }

// TheA_until — the awaitable watch: `await this.TheA_until(w, name, secs, truth_fn)` reads like the sleep loops it replaces (true when
//  the truth came, false at the deadline) but the waiting is rows — a %req:<name> with its LOOK and DEADLINE timesups, seen by :letters
//   and the data graph — and the req is dropped once it has answered (scaffolding, not ledger).  Call it from async work (an expecting()).
async TheA_until(w, name, secs, truth_fn, every):
    if (await truth_fn()) return true
    return await new Promise((resolve) => {
        this.TheA_watch(w, name, secs, truth_fn, 'TheA_until_due', every || 0.2, resolve)
    })

TheA_until_due(req, row):
    if (req.c.resolve) req.c.resolve(false)
    req.c.up.drop(req)

// TheA_letters — { tab, houses: [{ H, sent, postdated, holds }] } — the letters in flight on every House (AtheoryNexus_todo F, the four
//  motions).  sent = its todo, one line per elvis (method → where); postdated = its timesups (method, on which req, seconds left, fired);
//   holds = the Run copies Story's poll reads (a ttlilt or a timesup, of which w, seconds left).  Read only — no row is touched.
TheA_letters(a):
    let grep = a?.grep ? String(a.grep) : ''
    let now = Date.now() / 1000
    let where = (n) => {
        let bits = []
        for (let c = n; c && bits.length < 8; c = c.c?.up) {
            let k = Object.keys(c.sc || {})[0]
            if (!k) break
            let v = c.sc[k]
            bits.unshift(typeof v === 'string' || typeof v === 'number' ? k + ':' + v : k)
        }
        return bits.join('>')
    }
    let secs = (t) => Math.round(((t || 0) - now) * 10) / 10
    let out = []
    let houses = this.every_House ? this.every_House() : [this]
    for (const h of houses) {
        let name = String(h.sc?.H ?? h.name ?? '?')
        let sent = (h.todo || []).map((e) => (e.sc.fn ? 'fn:' + (e.sc.see ?? '?') : e.sc.elvis + (e.c.target ? ' → ' + where(e.c.target) : e.sc.Aw ? ' → ' + e.sc.Aw : '')))
        let alive = (t) => !t.c.drop && !t.c.handled && t.c.req && !t.c.req.sc.finished && !t.c.req.c.drop
        let postdated = [...(h.c.timesup_rows ?? [])].filter(alive).map((t) => ({ method: t.sc.timesup, on: where(t.c.req), in_s: secs(t.c.at), fired: t.sc.fired ? 1 : 0, posted: t.c.posted ? 1 : 0 }))
        let holds = h.o({ ttlilt: 1 }).map((t) => ({ of_w: t.sc.of_w, req: t.sc.req?.sc ? where(t.sc.req) : '?', kind: t.sc.timesup ? 'timesup:' + t.sc.timesup : 'ttlilt', left_s: secs(t.sc.until_ts), timed_out: t.sc.timed_out ? 1 : 0 }))
        if (!sent.length && !postdated.length && !holds.length) continue
        if (grep && !(name + ' ' + JSON.stringify([sent, postdated, holds])).includes(grep)) continue
        out.push({ H: name, sent, postdated, holds })
    }
    return { tab: String(this.top_House().sc.H || ''), houses: out }

// TheA_tapes — { tab, compartments: [{ at, ios: [{ io, heard, takes, last: [lines] }], woke, rows: [lines] }] } — every w holding a %TheAIO,
//  found from each House down through every A; `n` arrivals per tape (newest last), `grep` keeps the ones whose path names it
TheA_tapes(a):
    let n = Math.max(1, Math.min(32, +(a?.n || 3)))
    let grep = a?.grep ? String(a.grep) : ''
    let out = []
    let walk = (C, at) => {
        for (const A of C.o({ A: 1 })) {
            let here = at + '>A:' + A.sc.A
            for (const w of A.o({ w: 1 })) {
                let ios = [...w.o({ TheAIO: 1 }), ...w.o({ TheAOutside: 1 })]
                let path = here + '>w:' + w.sc.w
                if (ios.length && (!grep || path.includes(grep))) out.push(this.TheA_tape_said(w, path, ios, n))
            }
            walk(A, here)
        }
    }
    let houses = this.every_House ? this.every_House() : [this]
    for (const h of houses) walk(h, 'H:' + h.sc.H)
    return { tab: String(this.top_House().sc.H || ''), compartments: out }

// TheA_sees — { tab, frames: [{ at, A, doc, sees: [{ name, at, doc }] }] } — every compartment that has read another A by name
//  (TheA_named's %TheASees rows), each name resolved again from that frame (R3, a pure read — nothing lands), and the file each end's
//   code came from (TheA_doc_of).  The Gardener's derived Edges are these pairs (AtheoryNexus_todo §3.15 step 4): a frame whose file
//    and its named A's file are two Organs is an Edge the Nexus either has or lacks.  Read only.
TheA_sees(a):
    let grep = a?.grep ? String(a.grep) : ''
    let out = []
    let where = new Map()
    let walk = (C, at) => {
        for (const A of C.o({ A: 1 })) {
            let here = at + '>A:' + A.sc.A
            where.set(A, here)
            walk(A, here)
        }
    }
    let houses = this.every_House ? this.every_House() : [this]
    for (const h of houses) walk(h, 'H:' + h.sc.H)
    for (const [A, here] of where) {
        for (const w of A.o({ w: 1 })) {
            let rows = w.o({ TheASees: 1 })
            if (!rows.length) continue
            let path = here + '>w:' + w.sc.w
            if (grep && !path.includes(grep)) continue
            let sees = rows.map((r) => {
                let name = String(r.sc.TheASees)
                let got = this._A_near(A, name)?.A
                return { name: name, at: got ? (where.get(got) || null) : null, doc: this.TheA_doc_of(name) }
            })
            out.push({ at: path, A: String(A.sc.A), doc: this.TheA_doc_of(String(A.sc.A)), sees: sees })
        }
    }
    return { tab: String(this.top_House().sc.H || ''), frames: out }

// …the file an A's code came from, off Housing's ghost_origin (method → the Ghostmeta_* of the file that last defined it): the A's own
//  method (A:Radio → Radio), else its move (A:Arrive → Arrive_woken), else any method under its name.  Null when no method wears the
//   name — an A stood by another's code (A:Clustation is Swarm's oai) has no file of its own to say, and that is worth seeing
TheA_doc_of(name):
    let top = this.top_House()
    let origin = top.ghost_origin || {}
    let meta = origin[name] || origin[name + '_woken']
    if (!meta) {
        let k = Object.keys(origin).find((m) => m.indexOf(name + '_') === 0)
        meta = k ? origin[k] : null
    }
    if (!meta) return null
    let path = String(meta).replace(/^Ghostmeta_/, '').replace(/_/g, '/') + '.g'
    return path
// …a row as notation: %Built:gen/A/Theory.go,dige:… — the mainkey WITH its value (TheA_row_say drops it: it says a point, whose
//  value is its of=), a yes as the bare key
TheA_cursor_say(row):
    let say = (k, v) => (v === 1 || v === '1' ? k : k + ':' + v)
    return Object.entries(row.sc).map(([k, v]) => say(k, v)).join(',')

// …one compartment said: its tapes, how often it moved, and its own rows (Atheory's furniture left out)
TheA_tape_said(w, at, ios, n):
    let said = { at, ios: [], woke: 0, rows: [] }
    for (const io of ios) {
        let heard = io.o({ TheAHeard: 1 })
        said.ios.push({ io: io.sc.TheAOutside ? 'outside (the world\'s one tape)' : String(io.sc.TheAIO), heard: +(io.sc.heard || 0), takes: +(io.sc.takes || 0),
            last: heard.slice(-n).map((h) => this.TheA_cursor_say(h)) })
    }
    for (const s of w.o({ TheASynapse: 1 })) said.woke += +(s.o({ TheAWoke: 1 })[0]?.sc.count || 0)
    said.rows = w.o().filter((r) => !Object.keys(r.sc)[0].startsWith('TheA')).slice(0, 16).map((r) => this.TheA_cursor_say(r))
    return said
//#endregion

# Lines_todo.md — the Lines: how a C tree becomes text (a snap, a toc, a Waft)

**The Lines** (Text.svelte calls the region `//#region wormhole Lines`, `Text.svelte:150`) are the one text form of the C
 particle tree: one particle per line, indentation for nesting, `sc` written as comma-joined `k:v`.  A **snap** is the Lines
  of a live tree at a moment (Story takes one per step), a **toc.snap** is the Lines of something kept on disk (a Waft, a
   Book's `The`), and a **fixture** is a snap a human accepted.  They are all the same grammar.

Every claim about code below cites `file:line` as of 2026-11-22.  Line numbers drift; the function names don't.

## 0. What to get on with next

**◇ RULED 2026-11-22 (owner) — item 1 below is answered by a more founded encoder, not by "fatal" and not by a doc fix.**  *"we should have
 a more founded encoder(s) that remember whether a certain object in .sc is allowed to be there, and try to warn about most of them … when
  accepting new snap, that there's an object turned ref somewhere there would be another acknowledged detail … they might have encoders …
   we might never care, eg buffer, although Lines can also go across the wire via Repli with %buffer reassembled at the other end."*
- **An allow-list of objects in .sc, kept by the encoder** — per mainkey/key (e.g. `%buffer`'s bytes), each entry either a TYPE ENCODER (the
   object has a Lines form of its own and round-trips) or a known "ref is fine, we never care" — anything else WARNS.
- **A new ref is an acknowledged detail at accept**: when a Book's snap is accepted, an object-turned-ref that no entry allows is listed beside
   the oath gaps and the diff, to be acknowledged (then it joins the list) — never silently baked into a fixture.
- **The wire is the same question**: Lines ride Repli, and `%buffer` is reassembled at the far end — so a type encoder must be symmetric
   (enLine ↔ deLine), and the allow-list is shared by the snap, the toc and the wire.  First step: census every `{"ref":…}` in the
   fixtures (wormhole/Story/**/NNN.snap) to seed the list.

### The census (seed for the allow-list) — 2026-11-22

Every fixture `.snap` under `wormhole/Story/**` was scanned for `{"ref":…}` (16106 lines total, one marker per
 leaf — bucketed by `(mainkey, sc key, ref shape)`).  `toc.snap` files carry **none** of the objecties markers —
  `ref`/`undef`/`mung`/`loopy`/`hid` only ever land in a Story step snap, never a Book toc or a Waft.  The other
   markers, for contrast: `mung` (1120, nearly all `self,age` + `Key,secret` — deliberate scrubbing, not an
    object) and `loopy`/`hid` (95/0 — shared-C cycles, a decode gap already tracked at §0 #4) are a different
     concern from the allow-list; `undef` was 0 in every fixture.

| mainkey | sc key | ref says | count | minted at | verdict | fix |
|---|---|---|---|---|---|---|
| `Preview`/`Stream`/`Original`/`Prehead`/`Lossy` | `buf` | `Uint8Array()` | 14722 | `Ghost/M/Ra.g:1783`, `Ghost/M/Heist.g:217` (`ch.sc.buf = …`) | **c** | none — the owner's own example; Repli never reads this value off a Story snap (see wire note) |
| `action` | `fn` | `Function()` | 371 | `Ghost/O/StoryFu.g:3327-3328` (`wa.oai({action:1,role:'save'}, {label,icon,cls,fn:()=>…})`) | **c** | none — a Story action-row callback, never meant to decode |
| `UI` | `component` | `Function()` | 162 | `Ghost/O/StoryFu.g:1658`, `Ghost/V/Vyto.g:51`, `Ghost/O/Supervisor.g:74`, `Ghost/L/LandPage.g:54`, … | **c** | none — the UI-slot registry (`uis.oai({UI:'X'},{component:Face})`), presence is the signal |
| `lematch` | `sc_has` | `Object()` | 106 | `Hovercraft.svelte:1060` (`host.i({lematch:1, ...seg.sc})`, the `i_scheme_req` draft tree) | **c** | none — the scheme-description payload IS the condition object, by design |
| `req` | `w` | `%w:Lies` / `%w:Lang` | 158 | `Lies.svelte:1124` (`examining.oai({req:'timemachine'}, {playing:0, w})`), `Lang.svelte:254` (`w.oai({req:'workon'}, {w})`) — both merge straight into `.sc` via `oai`'s 2nd-arg → `maybe_mutate_sc` (`Stuff.svelte.ts:664`, `:744`) | **c** | none — same "obviously carries a value" shape as `%Spotlight,src`; a call-site comment would help |
| `action` | `options`+`on_pick` | `[Object(),…]` / `Function()` | 53 | `Ghost/O/StoryFu.g:3401`/`:3414` (`roai({action:1,role:'status'/'resnap'}, {options:[…], on_pick:()=>…})`) | **c** | none |
| `Seem` | `Se` | `Selection()` | ~95 (shares the `Seem` line with `opt`/`C`/`topD`) | `LangHold.svelte:934` (`Seem.sc.Se ??= new Selection({})`) | **a — bug** | `Se` is a worker instance, not a particle pointer; move to `Seem.c.Se` |
| `Seem` | `opt` | `Object()` (holds closures, e.g. `trace_fn`) | ~95 (same line) | `LangHold.svelte:936-957` (`Seem.sc.opt = {…trace_fn:(…)=>…}`, `if (opt.C !== undefined) Seem.sc.C = opt.C`) | **a — bug** | functions in `.sc` are the named sin (§8); move to `Seem.c.opt` |
| `Seem` | `C` | `%What:…`/`%Doc:…` (a `TheC` pointer) | ~95 (same line) | `LangHold.svelte:957`, `:1216` (`working.sc.C = H.Seem_clone_C(origin)`) | **c** | none — pointer-to-particle, same shape as `LE,target` |
| `Seem` | `topD` | `%Demonstrations:…` (a `TheC` pointer) | ~95 (same line) | `LangHold.svelte:1017` (`Seem.sc.topD = topD`) | **c** | none |
| `LE`/`LE2`/`LE3` | `target` | `%What:…` (a `TheC` pointer) | 85 | `LangHold.svelte:1163` (`LE.sc.target = what_C`) | **c** | none — "`LE.sc.target` is the current `%What` being checked out" (`LangHold.svelte:1480`), documented |
| `Interest`/`Spotlight` | `src` | `%What:…`/`%Doc:…` (a `TheC` pointer) | ~80 | `LiesCurse.svelte:103` (`spot.sc.src = src`), `LangHold.svelte:532` (`interest.sc.src = working_C`) | **c** | none |
| `Pmirror` | `src_Point` | `%Point:…` (a `TheC` pointer) | ~95 | `LangGraft.svelte:306` (`pmirror.sc.src_Point = pt`), documented at `:39` as `sc.src_Point : $C (read-only ref)` | **c** | none |
| `edge_upsert`/`upsert` | `style`(+`data`) | raw Cytoscape style `Object()` | 24 | `Cyto.svelte:1350-1359` (`wave.i({edge_upsert:1, id:eid, …, style:style_ch})`) | **c** | none — the live Cyto wave queue, drained before any snap would matter |
| `export_D` | `path` | array literal, via a `line:Object()` stringy (not even a marker) | 5 | not traced (single Book `MundaneStation`, low count) | unclassified | low priority |
| `req`/`requesty_wh` | `reply` | `Object()` | 3 | not traced (single-digit counts, pending-reply placeholder) | unclassified | low priority |

**One real find**: `%Seem,Se` and `%Seem,opt` are genuine **bug-class** refs living on the *same line* as the
 blessed `C`/`topD` pointers — a `Selection()` worker instance and an options bag carrying a live closure
  (`trace_fn`), both reachable only through `LangHold.svelte:934-957`.  Everything else census'd is either the
   pointer-to-a-particle idiom CLAUDE.md already names (`%Spotlight,src`) or a UI/animation payload nobody will
    ever decode — case **c**, not case **a**.  Zero cases wanted a type encoder (case **b**) — not even `buf`,
     because of the wire finding below.

**Proposed allow-list** (shape only — where it would actually live is still open):

```
{ Preview:'buf', Stream:'buf', Original:'buf', Prehead:'buf', Lossy:'buf' }: never_care   // Uint8Array; see wire note
{ action:'fn' }: never_care
{ action:'options' }: never_care
{ action:'on_pick' }: never_care
{ UI:'component' }: never_care
{ lematch:'sc_has' }: never_care
{ req:'w' }: never_care
{ Seem:'C' }: never_care            // TheC pointer
{ Seem:'topD' }: never_care         // TheC pointer
{ LE:'target' }: never_care         // TheC pointer
{ Interest:'src' }: never_care      // TheC pointer
{ Spotlight:'src' }: never_care     // TheC pointer
{ Pmirror:'src_Point' }: never_care // TheC pointer
{ edge_upsert:'style', edge_upsert:'data', upsert:'style' }: never_care
// NOT allow-listed — these should move to .c, not earn an entry:
// { Seem:'Se' }, { Seem:'opt' }
```

**The wire, checked**: Repli does **not** ride Text.svelte's generic `enLine`/`ref` marker at all.
 `Repli_lines_of` (`Ghost/N/Repli.g:297-330`) pulls every binary-shaped `.sc` value OUT before calling its own
  `enL` — `Repli_is_binary(sc[k])` diverts it into `bufmap.list` with a fresh per-frame `objecties.buffer` id
   and `objecties.bufk` naming the key, so the stringies line carries no trace of the bytes.  `Repli_merge`
    (`:345-420`) reads `objs.buffer` back into `c.await_buffer`/`c.await_bufk` for the page reconciler — a
     symmetric, SEPARATE binary path, not a Lines type-encoder.  So the owner's "we might never care, eg
      buffer" is exactly right for the generic allow-list: `buf` only shows up as a `ref` marker in a *Story
       snap* (which calls `enLine` directly, never through Repli's lines), and a Story snap genuinely never
        needs those bytes back — presence is the whole story.  A real type encoder (case **b**) is therefore
         not needed for anything census'd here.

**Hooking "warn at accept"**: `runner_ask accept` (`scripts/runner_ask.mjs`, op `'accept'`) relays to a live
 tab, which `LiesFunk.svelte:3220` (`op === 'accept'`) dispatches as `H.i_elvisto('Story/Story',
  'story_accept_all', {})` → `Story.svelte:884` `e_story_accept_all(A, w)`.  That method already does the
   oath-gap analogue at line 896 (`H.story_declare_all(w)`, sworn-assertion gaps) right before promoting each
    bad step's dige (`:897-902`).  A ref-gap check is the same shape: before `step.sc.accepted = true`, scan
     that step's `got_snap` text for `{"ref":…}` lines whose `(mainkey,key)` isn't in the allow-list above,
      collect them alongside the oath gaps `story_accept_all` already surfaces, and require the same explicit
       acknowledgement (`--allow=` in `scripts/story_accept.mjs`, or a new twin flag) before the fixture is
        written — never silently baked in, per the ruling.

**Contradictions between docs and code** (code is right in each case):

1. **An object in `.sc` is NOT fatal at encode.**  CLAUDE.md, `Statehome_todo.md` §5, the `enWaft` header
    (`Text.svelte:349`) and `scripts/MapEncode.spec.ts:134` all say it is.  In fact `enLine` turns it into an
     `objecties.ref` marker (`Text.svelte:770-772`, `:819`) and `encode_wh_lines` raises no error for it (its only errors
      are repeated refs `:279`, mung `:314`, blockquote `:320`).  Live fixtures carry it: `UI:Story	{"ref":{"component":"Function()"}}`.
       The decoder ignores `ref`, so the value is **silently lost on round-trip**.  Decide: make it fatal as documented, or fix the docs.
2. **`mainkey_match` does not exist.**  CLAUDE.md names it as the rule matcher enLine calls.  The matcher is
    `TheC.lematch` (`Stuff.svelte.ts:578`), and enLine re-checks the rules itself (`Text.svelte:734-761`) to collect
     `omit_sc` / `blockquote_these_sc` / `dontSnap` / `spay`.  It returns `{skip, munging, thence}`, not a mainkey.
3. **`drop` / `skip` does not re-parent children.**  `EntropyArrest.md` §5 and memory `entropy-arrest-drop-mutes-caveats`
    say "the line is gone, its children re-parent".  A skipped node sets `T.sc.not` and Travel never descends
     (`Selection.svelte.ts:149`), so the **whole subtree** vanishes (`Text.svelte:226-231` says so too).
4. **"`deL` decodes what `enL` encoded, exactly"** (`Cstructures_todo.md` §6.1) holds only for the stringies.  Every
    objecties marker (`ref`, `undef`, `mung`, `dontSnap`, `hid`) is dropped on decode, `loopy` **throws**
     (`Text.svelte:542-543`), `true` comes back as the string `"true"`, and a mung line is refused (`:534-537`).
5. **`max_child_depth` doesn't touch snaps.**  CLAUDE.md lists it as a live encode hazard.  The snap/world cap was
    removed 2026-08-07 (`history/Snap_depth_todo.md`).  It survives only in the `LiesFunk.svelte:2549` peek and the
     `LangHold.svelte:1421` origin-compare (`max_child_depth: 0`, kept on purpose).

**Stale small print:** CLAUDE.md says `StoryGhost.svelte`; Story is `src/lib/O/Story.svelte` (still mounted,
 `Ghost.svelte:35`) and its Atheory fork `Ghost/O/StoryFu.g`.  Every snap fix lands in **both** (`StoryFu.g:2`).
  The Text.svelte header (`:31-37`, `:641-642`) still shows space-separated `k:v  k2:v2`; the real separator is `,`.
   The `story_matching` Story rule says object refs are "excluded from diff" (`Story.svelte:1222-1227`); `compute_diff`
    includes objecties in its line normalisation (`Text.svelte:1215-1226`) and the dige hashes the whole line, so they aren't.
     `wormhole/Story/Editron/001.snap` still carries the old prose marker `/* subtree omitted (dontSnap) */`.

**Gaps:**

- **Four codecs, one grammar.**  `enLine`/`encode_wh_lines` (Waft + Story); `encode_toc_snap` (`Story.svelte:546`),
   which calls `enL` straight (`:576`), so **none of enLine's guards apply to a Book toc**: a `false` there writes
    `k:false` and decodes truthy; `wafts_parse` (`src/lib/L/wafts_keep.js:56`) splits on `,` by hand (no JSON fallback,
     no `k=N`), which is why the map's law is "no comma in a desc"; and node writers that print Lines by hand
      (`src/lib/server/dige.ts:198`, gated by `scripts/StatusWaft.spec.ts`).  Candidate: one shared node-safe codec
       (peel/depeel are already plain TS in `Common.ts`).
- **`unsafe_key` misses `=`** (`Text.svelte:609`): a key holding `=` peels as a number split and corrupts.  Rare; one char to fix.
- **A `{mk:…}` rule entry matches EVERYTHING in `lematch`.**  lematch only knows `sc_has`/`sc_only`; for an `mk` entry it calls
   `matches(undefined)`, which is true (`Stuff.svelte.ts:540-541`, `:592-597`).  Harmless today: WAFT_PROTOCOL's `mk` rules
    carry only `omit_sc`, which enLine checks correctly (`Text.svelte:737`).  A future `mk` rule with `skip` would skip the whole tree.
- **Loopy decode is unbuilt** (`Text.svelte:540-543`): a snap holding a shared C can be written but not read back.

## 1. What the field is

The one bet (`Homethink_todo.md` §1): *turn every kind of state into the same legible living matter, held where a group
 can see it, prove it, and rewrite it while it runs.*  **Legible** is the Lines: *"everything serialises to a snap: state is
  prose you can read and a diff you can trust.  If it matters, it snaps."*  And Text is the tongue: *"anything can be said
   aloud (`enWaft`) and heard back without loss; a protocol only decides what politeness strips (`omit_sc`)."*

So the Lines are not a debug dump.  They are how a datum becomes **true for the group** (`Statehome_todo.md` §2: *"the snap
 is the moment of recognition: a datum becomes true-for-the-group by showing itself in the serialisation"*).  Four consequences:

- **`.sc` speaks, `.c` doesn't.**  Only `sc` encodes.  `.c` is the runtime's flesh (refs, sockets, closures, instruments).
   A fact the group should see that lives on `.c` is the sin `Statehome_todo.md` §3 names.
- **One substrate, one grammar.**  A snap, a Waft, a Book toc, the program map (`Waft:Everything`) and the doc index are the
   same lines.  A reference in prose written `Kind:name` IS a snap-line head (`NOTATION.md` §References).
- **The diff is the court.**  A Book's fixtures are Lines, and a step passes when its snap hashes the same as the
   accepted one (§6).  The snap-diff is also *"the ocean: the place to notice what nobody thought to assert"* (`Homethink_todo.md`).
- **Honest on disk.**  Noise is forgiven at compare time, never hidden at encode, except by an authored structural rule (§6).

## 2. The grammar of a line

```
<2 spaces × depth><stringies>[\t<objecties JSON>]
```
(`enL`, `Text.svelte:629-635`; `deL`, `:651-662`.)

**stringies** is the `sc`, in key order.  The first key is the **mainkey**, the particle's type.  It is written in
 **peel** form by `depeel` (`Common.ts:799`), read back by `peel` (`Common.ts:731`):

| sc value | written | reads back as |
|---|---|---|
| number `1` | `k` (bare) | `1` (also the presence wildcard in a query) |
| other number | `k=N` | number |
| string | `k:v` | string, always, even `k:3` |
| `true` | `k:true` | the string `"true"` |
| `false` | **throws** in enLine (`Text.svelte:793`) | (would be the truthy `"false"`) |
| `undefined` | left out, marked `{"undef":["k"]}` (`:785`, `:821`) | absent |
| object / function | left out, marked `{"ref":{…}}` (`:770-772`) | lost |

Only the first `:` or `=` in a field splits, so a value may hold `:`, `/` and `=`: `FromWhat:Waft:Ghost/Net/Easy`.
 If any key holds `: , \t \n` or any string value holds `, \t \n` (or a value isn't a string|number|boolean), the whole
  stringies falls back to a **JSON object** (`encode_stringies`, `Text.svelte:603-617`).  deL reads a line starting `{` as JSON (`:660`).

**objecties** is the encoder's own marginalia after a tab: `loopy`, `hid`, `dontSnap`, `ref`, `mung`, `undef`
 (`Text.svelte:812-821`).  No tab means no markers.

**Blockquote**: a key named in a rule's `blockquote_these_sc` whose string ends in `\n` is written YAML-style below its line
 at odd indent (`2d+1` for `key: |`, `2d+3` for the body) (`Text.svelte:38-63`, `:840-855`; decode `:445-499`).  Story uses
  it for compile `source` and `%see,string` (`Story.svelte:1232-1258`).

**Real lines** — a Book toc (`wormhole/Story/AthePondAsk/toc.snap`):
```
story:AthePondAsk
  Stands:CoreTesting
  EntropyArrest
    Entcase:Self_round
      lematch,self,round
        means,drop
  step,dige:5c65fc80a8a8f1cf
  step=2,desc:stand Clock_A — a Feeder that serves two ticks after an order — K_P who asks it — K_P gets hungry and runs,dige:4e60066ead253a46
    Assertion:an-ask-holds-a,sentence:an ask holds a wait on the asker — the run goes quiet but is not settled while an answer is owed
```
`step` alone is step 1 (bare = number 1); `step=2` is a number; `dige:` is a string.  A step snap (`002.snap`):
```
Snap:H
  H:AthePondAsk,Run
    A:AthePondAsk
      w:AthePondAsk
        req:wrangle,eternal,ok
        TheARun,rounds=2,quiet,waiting
```
The JSON fallback, when a value carries a comma: `{"TheARefused":"both changed","kind":"Fish","of":"carp 3","ours":"Egg,born=9",…}`.
 A marker line: `self,round=3	{"mung":["age"]}`.

## 3. The functions

All on the House via `eatfunc` from `src/lib/O/Text.svelte` unless noted.

| fn | does | where |
|---|---|---|
| `enL` / `deL` | one line ↔ `{d, stringies, objecties}`; no rules | `:629`, `:651` |
| `encode_stringies` | peel or JSON fallback | `:603` |
| `enLine(n, q)` | one particle → lines, applying rules: skip, omit_sc, munging, spay `drop`, `dontSnap`, blockquote; the `false` throw; ref/undef markers | `:696-858` |
| `encode_wh_lines(C, opt)` | a whole tree: pass 1 dives (skip rules and `max_child_depth` prune here, `:223`, `:232`), pass 2 encodes; repeated C → `loopy`/`hid` stubs + an error | `:178-334` |
| `enWaft(C, opt)` | encode_wh_lines with WAFT_PROTOCOL defaults; returns `{snap, errors, muted_log}`; **errors ⇒ refuse to save** (`LiesStore.svelte:390-397`) | `:354-380` |
| `decode_wh_lines(snap)` | text → tree: stack by depth, BQ keys, errors on depth jump, second root, mung lines | `:429-578` |
| `deWaft(snap, path)` | decode + stamp `C.sc.Waft = path` (the file's place wins over its root line, so a copied file takes its new name) | `:392-397` |
| `lematch(rules)` | the rule matcher: `matching_any` / `unless_any` of `sc_has` / `sc_only` → `{skip, munging, thence}` | `Stuff.svelte.ts:578` |
| `peel` / `depeel` | the k:v codec | `Common.ts:731`, `:799` |
| `compute_diff`, `positional_diff`, `enDif`/`deDif` | line diffs and the `Dif:*` codec Storui draws | `:1208`, `:1339`, `:1387`, `:1469` |
| `story_process_node`, `snap_H`, `story_snap` | the Story snap walk (§6) | `Story.svelte:1268`, `:1313`, `:1449` |
| `encode_toc_snap` / `decode_toc_snap` | a Book's `The` ↔ its toc.snap | `Story.svelte:546`, `:599` |

A rule has the shape `{ matching_any:[{sc_has}|{sc_only}|{mk}], unless_any?, means:{ skip, munging:[{these_sc,type}],
 omit_sc, blockquote_these_sc, dontSnap, spay, thence_matching } }`.  `thence_matching` hands rules down to the children
  (`Story.svelte:1302`).

## 4. Protocols and `omit_sc`

A **protocol** is a rule list passed as `opt.matching`.  WAFT_PROTOCOL (`Text.svelte:370-373`) gives `Waft What Doc Point
 WaftTimes Cursor` `omit_sc: SESSION_KEYS` = `active, created_at, new, not_found` (`:365`), silently dropped and logged in
  `muted_log` (`:778`, `:323`).  The **vocabulary gate is parked**: `all_knowing` defaults true (`:375`) but its check is
   commented out (`:196-202`, `:258-269`), so any mainkey encodes (a Ting log of `tap|reveal|fly` rides the same format).
    `max_child_depth` (`:223`) cuts silently and is now used only by the peek verb and LangHold (§0 #5).
**Mung** (`means.munging`) is fatal in the Waft path (`:310-317`) and refused by the decoder; in a Story snap it is a
 kept marker (`{"mung":["age"]}`), because Story calls enLine directly and never errors on it.

## 5. Keeping a thing out of a snap — `dontSnap`, not `nosnap`

**There is no `nosnap` anywhere** in `src/`, `Ghost/`, `scripts/`, the spec docs or memory.  The flag is **`dontSnap`**,
 and it lives in three forms, all of them **Story-snap only**:

| form | set by | honoured at |
|---|---|---|
| `n.sc.dontSnap = 1` (a snapped flag on the particle) | the owner of the thing, e.g. `Repli.g:1699`, `LiesStore.svelte:346`, `LiesFunk.svelte:463`, `Lang.svelte:241` | `Story.svelte:1366` |
| `n.c.dontSnap` (a holder folds a House it doesn't own, without printing a flag) | nested Story | `Story.svelte:1366` |
| `means: { dontSnap: true }` on a rule (`%means,dontSnap` in an Entcase, or the equip-Waft rule `Story.svelte:1197-1198`) | `enLine` sets `q.dontSnap` (`Text.svelte:753`) → `story_process_node` copies it to `T.sc.dontSnap` (`Story.svelte:1290`) | `Story.svelte:1366` |

**What it does** (`Story.svelte:1366`: `if (((n.sc.dontSnap || n.c.dontSnap) && !is_root) || T.sc.dontSnap) T.sc.more = []`):

- **The line stays.**  The node's own line is written; so the snap shows the thing is there.  The sc flag reads as an
   ordinary key (`Sent_Tree,pier:DJ,dontSnap`); the rule form adds a marker (`stock,pub:eed831f1977c4e81	{"dontSnap":1}`, `Text.svelte:818`).
- **The children are never walked.**  No child line enters the snap, so nothing below it is in the **dige**; it can churn
   without redding any fixture, and Storui's changed/new traces don't see it either.  The node keeps working: the fold
    is about the snap, not the work (`Story.svelte:1359-1361`).
- **Never the snap's root** (`!is_root`, the 2026-10-30 leash fix, `:1362-1365`).
- **`enWaft` ignores it.**  `encode_wh_lines` prunes only on `skip` (`Text.svelte:232`); a `dontSnap` flag encodes as a
   key and a `dontSnap` rule only adds the marker, and the children are written all the same.  `scripts/MapEncode.spec.ts:70-95`
    pins both facts.  So a `%Map,dontSnap` Waft saves whole to disk.

The neighbours: **`%boring`** removes a node AND its subtree, line included (`Story.svelte:1356`).  A **`skip`** rule (or an
 Entcase `means,drop`, mapped to `skip` at `Hovercraft.svelte:784`) does the same at encode, in both paths.  Book Opts
  `dontSnapCyto` (`Story.svelte:1472`), `dontSnapVoronoiology` (`:1358`) and `dontSnapGhostList` drop whole sections;
   `dontSnapGhostList` also stops the GhostList work itself (`Lies.svelte:1056-1072`).

## 6. Story snaps, fixtures, dige, EntropyArrest

- **The snap.**  When a step settles, `story_snap` (`Story.svelte:1449`) writes a `Snap:H` header (`:1473`), then
   `snap_H` walks the Run House through `story_process_node` → `enLine` with `story_matching` (`:1085`) + the Book's
    Entcases (`entropy_rules`, `Hovercraft.svelte:704`) + inherited `thence` rules.  A `Snap:cytowave` section follows only under `useCyto`.
- **The dige.**  `dig(text) = sha256(text).hex[0:16]` (`Common.ts:67-69`).  The step's `got_dige = dig(snap)`
   (`Story.svelte:2740`); the fixture's is `dig(NNN.snap)` (`:2103`), counting the trailing newline.  So a whole Book's
    fixtures can be checked offline against its toc.
- **The gate** is `wormhole/Story/<Book>/NNN.snap` + the toc's `step=N,…,dige:` lines.  `Credulate/`, `Credulation/` and
   `TimeSpool` are churn the runner rewrites on every run.  Accept on a live runner (`runner_ask accept`, `scripts/story_accept.mjs`),
    never headless (CLAUDE.md).
- **EntropyArrest** (`EntropyArrest.md`): an `Entcase` in the Book's toc is a `lematch` plus a `%means`.  `spayer`
   (`tol:band|any|same`) forgives a **value** at compare time by grafting (`spay_graft`, `Text.svelte:1040`) and makes the step
    `ok` + `caveat`.  `tol:same` alone mutes the caveat (§11).  `drop` / `dontSnap` bite at **encode** and mute for real, so they
     must be in the toc **before** recording or every replay reds (memory `entcase-before-recording`).
- **Sworn assertions** ride the toc as `Assertion:<slug>,sentence:…` under their step.  Prefer an em-dash to a comma in a
   sentence: a comma tips the line into JSON.

## 7. Waft files and the program map

A Waft's file is `wormhole/<path>/toc.snap`; `enWaft` writes it (`LiesStore.svelte:390`) and `deWaft` reads it
 (`LiesStore.svelte:761`, `Lies.svelte:981`).  Shape: `Waft → (What|Doc)*`, `What → (What|Doc|Point)*`, Point a leaf
  (`history/Waft_spec.md`; the living doc is atop `src/lib/O/ui/Waft.svelte`).  Real:
```
Waft:Ghost/Net/Easy,desc:the wire — one spine and its carriers — the relay in the middle — the cluster channel the editor and its runners ride
  Funkcion:CreduFunk
    Funkcion:Storying,of_Book:PereStaple
```
`Waft:Ghost/Everything` and the area Wafts are hand-kept; `node scripts/wafts_everything.mjs [--check]` validates them
 through `wafts_keep.js` (no comma in a desc, because `wafts_parse` splits on commas, `wafts_keep.js:55-59`) and rewrites only
  what is derived.  Run it with no editor tab up: the editor saves open Wafts back.

## 8. Pitfalls

- **Booleans ride as `1` or absent.**  `false` throws in enLine (`Text.svelte:793`), and a snap that throws halts the step
   rather than wedging (`Story.svelte:2731-2755`).  Delete the key (`r()`/`replace()`), don't set `0`.  `encode_toc_snap` has no such guard (§0).
- **Never stamp a maybe-undefined value.**  `i({path: rec.sc.path})` writes `{"undef":["path"]}`: that marker is a mint bug, fix the mint.
- **Objects belong on `.c`.**  In `.sc` one becomes a `ref` marker and is lost on decode (§0 #1).  A C reachable twice is a
   fatal "repeated C ref" in enWaft (`Text.svelte:279`), written as `loopy`/`hid` stubs.
- **`k:3` is a string, `k=3` a number.**  A hand-written Line with the wrong separator still parses, and every comparison
   silently fails (`scripts/StatusWaft.spec.ts:7-11`).
- **Wall clock in `.sc` reds every fixture** that sees the world (memory `wall-clock-in-sc-reds-every-fixture`).  Instruments
   go on `.c`; a deadline like `until_ts` is munged (`Story.svelte:1201-1208`).
- **A comma in a value** makes the whole line JSON: legal, uglier, and fatal to `wafts_parse`.
- **A new row in a shared world** reds every Book that snaps it.  Say so, and let the human re-swear.
- **One fact per particle** (memory `w-means-w`): don't pile keys onto a `w:` line; the Lines read best when each mainkey says what the thing is.

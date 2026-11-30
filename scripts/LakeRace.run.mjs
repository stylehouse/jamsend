// LakeRace.run — one command for the headless ghost_compile lag-proof + cost curve.
//   node scripts/LakeRace.run.mjs
import { spawnSync } from 'node:child_process'
import path from 'node:path'
if (process.argv.includes('--help') || process.argv.includes('-h')) {
    console.log('LakeRace.run — one command for the headless ghost_compile lag-proof + cost curve.\nUsage: node scripts/LakeRace.run.mjs\nRuns scripts/LakeRace.spec.ts under vitest; no flags.')
    process.exit(0)
}
const ROOT = process.cwd()
const r = spawnSync(path.join(ROOT, 'node_modules/.bin/vitest'),
    ['run', '-c', 'scripts/LakeRace.vitest.config.mjs', 'scripts/LakeRace.spec.ts'],
    { cwd: ROOT, stdio: 'inherit', timeout: 240_000 })
process.exit(r.status ?? 1)

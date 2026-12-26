---
name: use-rushjs
description: briefly explains how to use rush monorepo commands
---
when running commands, installing packages in `welbi-tf` and `resident-experience`, remember that these are rush monorepos. Rush is a wrapper / harness around pnpm, so you should always run rush commands directly which will be in the `rush.json` or `package.json`. `rush` is for the entire monorepo context, and `rushx` invokes the specific rush script within a rush project. 

## Core commands
 
Run these from anywhere inside the repo:
 
| Command | What it does |
|---|---|
| `rush update` | Update the lockfile after editing any `package.json` (adding/removing/bumping deps). You can also run this after cloning / pulling for the first time |
| `rush update --full` | Re-resolve all dependencies within their semver ranges. |
| `rush add --package <name>` | Add a dependency to the current project and update the lockfile. Add `--dev` for devDependencies. |
| `rush build` | Build all projects incrementally, in dependency order. |
| `rush rebuild` | Force a full rebuild, ignoring the incremental cache. |
| `rush build --to <project>` | Build a project and everything it depends on. |
| `rush build --from <project>` | Build a project and everything that depends on it. |
| `rush build --only <project>` / `rushx build` | Build only the project specified or in the CWD |
| `rush check` | Verify that dependency versions are consistent across projects. |
 
## Multi-project watch mode
- Sometimes we work across an app and a lib in parallel (for example `@welbi/api-node` and `@welbi/logging`).
- Running `rushx dev` in the app folder is insufficient as any changes in the lib haven't been exposed yet.
- You can run `rush build:watch --to-except %project-name%` in another terminal session along with `rushx dev`
- You can look at the package.json for rush dependency graphs to figure out whichever projects you need to rebuild. 

## General stuff
- You can run other cli commands like `jest`, `nest`, `vitest` etc. directly with `pnpm %cli%` instead.
- If you want to run a specific test file, always try to do it with `pnpm jest` or `pnpm vitest` and filter to the test file. 
- The rush projects are defined in `rush.json` at repo root. Apps and libs are both projects.

## Gotchas
- Never run `npm install` or `pnpm install` directly at the root or inside a project — always go through Rush.
- If `rush install` complains the lockfile is out of date, run `rush update`.
- If a build fails with "module not found" for a package that clearly exists, check that it is declared in the importing project's `package.json` — phantom deps are blocked.
- `rush build` caches aggressively; if results look stale, use `rush rebuild`.
- Some projects take a long time to build and test, like `api-node` or `api-gql-new`. Ask for user permission always before doing this so we don't blow up our CPU
- Conserve tokens; use Sonnet/Haiku subagents to run rush commands wherever possible. 
- Multi-project watch mode can be a memory hog; prefer building dependencies sequentially when more than 1 app + 1 lib needs to be worked on, and always ask for permission before using watch mode. 

## Learn more
Official docs: https://rushjs.io/

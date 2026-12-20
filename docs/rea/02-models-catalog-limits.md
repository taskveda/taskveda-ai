# 02 — Model catalog, provider resolution & free-usage-limit branding (REA)

Read-only investigation: `~/taskveda-fork` (local OpenCode fork) and `~/taskveda-ai-src` (TaskVeda AI). No keys/secrets appear in this document.

## Question

1. How does model listing work — CLI `models`, the `packages/core` catalog snapshot, and free-model selection in the TUI `/models` dialog?
2. How does provider resolution work — `ModelResolver`, provider IDs, and the `opencode/big-pickle` default?
3. What is the free-usage-limit message path, and how were the original OpenCode upgrade strings replaced with TaskVeda AI ones (URL, text, go-upsell dialog)?
4. Which literal "OpenCode" user-facing strings remain in `packages/tui/src` and `packages/app/src`, and are they reachable in the shipped CLI?
5. How does the TaskVeda AI launcher auto-heal its default model daily?

## Answer

1. `models` is a CLI spec whose handler calls `client.model.list` over the local server, prints `providerID/id` lines sorted alphabetically. The catalog is a committed ~10 MB snapshot (`packages/core/src/models-dev/snapshot.txt`) pre-normalized/gzipped into `bundled.ts` for production. The TUI `/models` dialog uses a dedicated `DialogFreeModels` (new designs) that lists only non-deprecated free models (`cost.input === 0`), with a separate trailing "Free" group when comparing connected models.
2. `ModelResolver` is a `Context.Service` tagged `"@opencode/ModelResolver"`; it resolves a requested model via `models.get` or `fallback()` (default model, else first available text-capable model with a loadable package). `opencode` is a branded provider ID (`packages/schema/src/provider.ts`); TaskVeda AI keeps that internal ID but overrides its **display name** to "TaskVeda AI" and defaults to `opencode/big-pickle` in `config/taskveda-ai/config.jsonc`.
3. `toSessionError` converts an AI SDK `QuotaExceeded` whose body contains `FreeUsageLimitError` into `provider.free-limit` with the fixed message `Free usage limit reached. Upgrade to TaskVeda AI now for $20 to keep going, or switch models.`; `GoUsageLimitError` goes through `goLimit()` with a TaskVeda AI message. The go-upsell dialog shows "Upgrade to TaskVeda AI" and opens `https://www.taskveda.in/taskveda-ai.html` (was `https://opencode.ai/go`). The minified shipped constant is `FREE_USAGE_LIMIT_MESSAGE`, not literally `sI`.
4. The legacy upgrade/Go strings are gone from source and from the shipped bundle. However several **non-upgrade** user-facing "OpenCode" strings remain in `packages/tui/src` and **are present in the shipped CLI bundle** (e.g. "Tell OpenCode what to do differently", "Updating OpenCode", "The OpenCode TUI crashed"). `packages/app/src` strings are not in the CLI bundle (desktop/web app only); most remaining ones there are lab stories, tests, or type names. Stale tests still assert old strings.
5. `launcher/taskveda` runs a once-per-24h background job that calls `models`, and if the configured model vanished from the catalog, sed-rewrites it to the first `opencode/*-free` model (fallback: a deepseek flash free model). Opt-out: `TASKVEDA_NO_AUTOUPDATE=1`.

## Evidence

| # | Claim | File:line (verified with `grep -n`) |
|---|-------|--------------------------------------|
| 1a | `models` command spec | `packages/cli/src/commands/commands.ts:348` |
| 1b | Handler calls `client.model.list`, sorts, prints | `packages/cli/src/commands/handlers/models.ts:19,22,23` |
| 1c | Snapshot source + refresh command documented | `packages/core/src/models-dev.ts:782-784`; file `packages/core/src/models-dev/snapshot.txt` (~10 MB) |
| 1d | Free-only picker (`status !== deprecated && isFreeModel`) | `packages/tui/src/component/dialog-model-free.tsx:28,55,56` |
| 1e | `isFreeModel` = every cost.input === 0 | `packages/tui/src/component/model-options.tsx:38-39` |
| 1f | Free group for `providerID === "opencode"`; moved to end | `packages/tui/src/component/dialog-model.tsx:96-97,130,208-209` |
| 1g | Preferred free models keep `big-pickle` first | `packages/core/src/model.ts:354-355,360-365` |
| 2a | ModelResolver service tag | `packages/core/src/model-resolver.ts:1,160` |
| 2b | `resolve` uses `models.get` or `fallback()` | `packages/core/src/model-resolver.ts:590,596` |
| 2c | `opencode` is a branded Provider.ID | `packages/schema/src/provider.ts:9,13` |
| 2d | Default model + display-name override | `~/taskveda-ai-src/config/taskveda-ai/config.jsonc:2-7` |
| 2e | Config installed to isolated config-home | `~/taskveda-ai-src/install.sh:61`; `launcher/taskveda:8,357,371` |
| 3a | FREE_USAGE_LIMIT_MESSAGE (branded) | `packages/core/src/session/to-session-error.ts:37-38` |
| 3b | `FreeUsageLimitError` → `provider.free-limit` | `packages/core/src/session/to-session-error.ts:55-56` |
| 3c | `GoUsageLimitError` → `goLimit()` | `packages/core/src/session/to-session-error.ts:58,125-129` |
| 3d | Go-upsell URL + "Upgrade to TaskVeda AI" | `packages/tui/src/component/dialog-go-upsell.tsx:23,72,145,159,170` |
| 3e | Dialog mounted on go-limit event | `packages/tui/src/routes/session/index.tsx:72,786` |
| 3f | Inline free-limit upsell text | `packages/tui/src/routes/session/index.tsx:2773` |
| 3g | Go limit link helper | `packages/tui/src/util/usage-limits.ts:116` |
| 3h | Desktop/web app copies of GO_URL | `packages/app/src/session/composer/free-limit-panel.tsx:13,89`; `packages/app/src/session/usage-exceeded-dialogs.tsx:19,109` |
| 3i | Branded string present in shipped bundle | `packages/cli/dist-node/opencode.mjs` (`FREE_USAGE_LIMIT_MESSAGE=...`); `packages/cli/dist/node/cli-node-darwin-arm64/bin/taskveda-ai` |
| 4a | Unbranded TUI strings | `packages/tui/src/mini/footer.permission.tsx:114,326`; `mini/footer.prompt.tsx:532`; `config/index.tsx:259`; `component/terminal-pane.tsx:238`; `component/dialog-update.tsx:88,118`; `component/error-component.tsx:232,241`; `routes/session/permission.tsx:328`; `util/error-details.ts:18` |
| 4b | Legacy upgrade strings in stale tests only | `packages/tui/test/app-lifecycle.test.tsx:2016,2028,2104,2300` |
| 4c | App-only non-bundled strings | `packages/app/src/shell/shell.tsx:97`; `session/route.tsx:294`; `servers/connect/screen.tsx:32` |
| 5a | Daily auto-heal block + opt-out | `~/taskveda-ai-src/launcher/taskveda:339-377` |
| 5b | Config path matches installer output | `~/taskveda-ai-src/launcher/taskveda:7-8` |

## How TaskVeda AI implements it

### Model listing

- `commands.ts:348` defines `Spec.make("models", { description: "List all available models", globalFlags: ServerFlags })`. The handler (`handlers/models.ts`) resolves a server connection, calls `client.model.list({ location: { directory: process.cwd() } })`, maps to `` `${providerID}/${id}` ``, sorts with `localeCompare`, and writes newline-separated IDs to stdout.
- `models-dev.ts:782-784`: the catalog snapshot is committed at `packages/core/src/models-dev/snapshot.txt` and refreshed via `bun run script/update-models-snapshot.ts`. Production pre-normalizes and gzips it into `models-dev/bundled.ts`; dev/tests decode the raw snapshot.
- `/models` (TUI): `dialog-model.tsx:68` renders `DialogFreeModels` when "new designs" is on and no provider is connected. `dialog-model-free.tsx:28` filters `status !== "deprecated" && isFreeModel(model)`; `model-options.tsx:38` defines free as `cost.length > 0 && cost.every(c => c.input === 0)`. In the connected view, `dialog-model.tsx:96-97` puts `opencode` free models in a separate "Free" category and `:208-209` moves that category to the bottom of the list.
- `model.ts:354` `PREFERRED_FREE = ["big-pickle", "deepseek-v4.1-flash-free", "muse-spark-1.3-contributor-free"]`; `preferFree()` reorders a free-only catalog so clients picking the first model get `big-pickle`.

### Provider resolution

- `model-resolver.ts:160` registers the service under the internal tag `"@opencode/ModelResolver"`. `:596` `resolve(requested)` uses `models.get(providerID, id)`, else `fallback()` (`:590`): `models.default()` if it has a loadable package, otherwise the first available text-capable model with a package. `:226`/`:329` handle catalog-model loading and package loading.
- Provider IDs are branded schema values (`packages/schema/src/provider.ts:9,13`, `opencode: schema.make("opencode")`). TaskVeda AI does **not** rename the internal ID; it overrides the user-visible provider name via config: `{ "model": "opencode/big-pickle", "providers": { "opencode": { "name": "TaskVeda AI" } } }`. `install.sh:61` copies this to `$TASKVEDA_HOME/config-home/opencode/opencode.jsonc`, and `launcher/taskveda:8` exports `XDG_CONFIG_HOME="$TASKVEDA_HOME/config-home"` so both paths agree.

### Free usage limit path — original vs TaskVeda AI

From branding commit `16c18bc9` ("Brand all limit/upgrade messaging as TaskVeda AI"), verified with `git show`:

| Original OpenCode | TaskVeda AI (current) |
|---|---|
| `GO_URL = "https://opencode.ai/go"` | `GO_URL = "https://www.taskveda.in/taskveda-ai.html"` |
| `Free usage limit reached. Connect a provider or subscribe to OpenCode Go to keep going, or switch models.` | `Free usage limit reached. Upgrade to TaskVeda AI now for $20 to keep going, or switch models.` |
| `OpenCode Go <name> usage limit reached. Switch to a free model, or turn on Extra Usage on the Go page in OpenCode Console to keep going.` | `TaskVeda AI <name> usage limit reached. Switch to a free model, or upgrade to TaskVeda AI to keep going.` |
| Dialog title `Free limit reached` | Dialog title `Upgrade to TaskVeda AI` |
| `OpenCode Go gives you reliable access to the best open-source models for $10/month.` | `Upgrade to TaskVeda AI for $20 to keep going.` |
| Toast `Connected ... OpenCode Console` | Toast `Connected ... TaskVeda Console` |

Runtime path: an AI SDK `QuotaExceeded` error with `FreeUsageLimitError` in its body is mapped in `to-session-error.ts:55-56` to `provider.free-limit` + the branded message; `GoUsageLimitError` (`:58`) goes to `goLimit()` (`:125-129`). The TUI mounts `DialogGoUpsell` on the `session.go-limit` event (`routes/session/index.tsx:72,786`); "subscribe" calls `Open.openUrl(GO_URL)` (`:72`). `app.tsx:1207` also points "Open docs" at the TaskVeda page. `usage-limits.ts:116` returns the TaskVeda URL for `goLimitLink` (the parsed `workspace` local is now unused). The desktop/web app carries the same GO_URL in `free-limit-panel.tsx:13` and `usage-exceeded-dialogs.tsx:19`.

### Remaining "OpenCode" strings & reachability

- Legacy upgrade strings (`Upgrade to OpenCode`, `OpenCode Go`, `opencode.ai/go`, `OpenCode Console`, `Free limit reached`) occur **0 times** in `packages/cli/dist-node/opencode.mjs` and in the shipped SEA binary; they survive only in `packages/tui/test/app-lifecycle.test.tsx` (stale assertions).
- Non-upgrade TUI strings **are reachable**: the shipped bundle contains "Tell OpenCode what to do differently" (2), "Updating OpenCode" (1), "The OpenCode TUI crashed" (1), "close OpenCode" (1), "restart OpenCode" (4). These are genuine remaining TaskVeda AI branding gaps.
- `packages/app/src` occurrences are mostly `.lab.tsx` stories, `.test.ts` fixtures, internal function/type names (`connectOpenCode`, `OpenCodeClient`), or browser-tab titles (`shell.tsx:97`, `route.tsx:294`). `packages/app` is not bundled into the CLI (`grep -c 'server-connect-brand' opencode.mjs` = 0).

### Launcher auto-heal

`launcher/taskveda:339-377`: if `TASKVEDA_NO_AUTOUPDATE != 1`, a timestamp at `$TASKVEDA_HOME/.last-auto-update` gates a background `nohup sh -c` job to at most once per 86400 s. For branded installs (`OPENCODE_BIN = $HOME/bin/taskveda-ai`) it skips `upgrade` but always runs `models`; it reads the current `"model"` from the JSONC config, exits if still listed, otherwise picks the first `^opencode/.*-free$` (fallback `deepseek.*flash.*free`) and atomically `sed`-rewrites the config via a temp file + `mv`. Never blocks or breaks launch.

## Limitations

- The exact identifier `sI` requested in the brief is not present in the current bundles; the minified constant is `FREE_USAGE_LIMIT_MESSAGE` (both `dist-node/opencode.mjs` and the Windows source map show it).
- Line numbers reflect the checked-out fork at investigation time; a rebuild or rebrand commit moves them.
- Reachability was determined by static grep of bundled artifacts, not by launching a terminal session; dynamic conditions (experiments, connected vs signed-out state) decide which dialog actually shows.
- `goLimitLink()` in `usage-limits.ts` now ignores the parsed `workspace` value and always returns the single TaskVeda page — per-workspace console links were removed.
- Only two trees were read; no other OpenCode/TaskVeda checkouts were consulted, and no files were modified except this document.

## Verification

Re-run from `~/taskveda-fork` (read-only):

```sh
grep -n 'Spec.make("models"' packages/cli/src/commands/commands.ts
grep -n 'client.model.list' packages/cli/src/commands/handlers/models.ts
grep -n 'PREFERRED_FREE' packages/core/src/model.ts
grep -n 'FREE_USAGE_LIMIT_MESSAGE\|GoUsageLimitError' packages/core/src/session/to-session-error.ts
grep -n 'GO_URL\|Upgrade to TaskVeda AI' packages/tui/src/component/dialog-go-upsell.tsx
grep -n 'DialogGoUpsell' packages/tui/src/routes/session/index.tsx
grep -RIn 'OpenCode' packages/tui/src packages/app/src | grep -v '@opencode'
grep -c 'Upgrade to OpenCode\|OpenCode Go\|opencode.ai/go' packages/cli/dist-node/opencode.mjs
```

From `~/taskveda-ai-src`:

```sh
cat config/taskveda-ai/config.jsonc
grep -n 'auto-heal\|last-auto-update\|TASKVEDA_NO_AUTOUPDATE' launcher/taskveda
git -C ~/taskveda-fork show 16c18bc9 --format='%s' | grep -E '^-|^\+' | grep -iE 'opencode|taskveda|GO_URL'
```

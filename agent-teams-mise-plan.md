# Claude Code agent teams per directory via mise

**Status:** implemented
**Design:** `claude` is a mise tool; its shim loads each project's `[env]` before running the binary. No env logic in the shell.

## How it works

- `mise/config.toml` (global, via `MISE_CONFIG_DIR`) pins `claude = "latest"`.
- `%LOCALAPPDATA%\mise\shims` is on `PATH` in zsh (`zsh/init.zsh`) and in pwsh via `mise activate pwsh`, so `claude` resolves to the shim.
- A shim "reads the config for the current directory, picks the version, sets that project's `[env]` variables, and runs the real executable" (mise.dev /dev-tools/shims). Verified locally: a node shim printed `1` inside a project with the teams flag and `undefined` outside it.
- Teams flag lives in each repo, never in `~/.claude/settings.json`.

## Per-repo opt-in

```toml
# mise.local.toml — untracked
[env]
CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1"
```

Run `mise trust` once per repo. **Untrusted config is ignored silently by the shim** — the flag just never appears. `mise config ls` errors with "Config files ... are not trusted" when that is the cause.

Parent configs work too: mise loads config files from the filesystem root down to the current directory, deeper wins. A file at the repos root applies to every repo beneath it.

## EDITOR

`EDITOR=neovide` for claude only, because `EDITOR=nvim` is global (`zsh/env.zsh`, `pwsh/env.ps1`):

- zsh: `claude()` in `zsh/plugins/claude.zsh` sets it and calls `command claude`.
- pwsh: `function claude` in `pwsh/profile.ps1` sets `$env:EDITOR`, invokes the shim via `Get-Command claude -CommandType Application`, and restores the previous value in `finally`.

A `[wrappers.claude]` in mise config does **not** work: mise refuses a wrapper that delegates to itself ("command wrapper for claude cannot delegate to itself").

## Update path

`mise upgrade claude`. `claude update` and the built-in autoupdater fight the mise-owned install; check `claude doctor` for the current autoupdater key if it rewrites the install dir.

## Verification

```sh
claude --version                                        # through the shim
cd repo && mise exec -- printenv CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS   # 1
cd repo && node -p "process.env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS"   # 1 (shim path)
```

Inside claude: `printenv EDITOR` → `neovide`, `printenv CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` → `1`. Spawn a teammate with the Agent tool's `name` parameter; it appears in the agents panel (Shift+Down). After exit the variable is empty in the shell.

## Costs and limits

- Each launch pays shim env resolution (~0.5 s class, `mise exec` measured at 0.51 s).
- Global `[env] _.file` (`~/.config/zsh/.env`) applies too, so `TEST` is visible inside claude everywhere.
- No `tmux` in Git Bash, no iTerm2 on Windows: teammates run in-process; never set `"teammateMode": "iterm2"`.
- IDE launches get the flag only if `%LOCALAPPDATA%\mise\shims` is on the Windows user Path.

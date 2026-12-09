# Documentation Index & Codebase Map

This index maps every section, module, and configuration file in `zero-config` to its dedicated documentation in the `docs/` directory.

---

## Codebase Map

| Code Section / Path | Primary Files | Documentation | Summary |
|---------------------|---------------|---------------|---------|
| **Shell Startup (zsh)** | `zsh/init.zsh`, `zsh/env.zsh`, `zsh/alias.zsh` | `— (planned)` | `LOCALAPPDATA`/`CONFIG_ROOT` resolution, `PATH` and mise composition, plugin loop, history, prompt, completions. |
| **Zsh Plugins** | `zsh/plugins/*.zsh` | `docs/ssh.md` | Per-domain wrappers auto-sourced in filename order: banner, claude, copilot, crush, git, obsidian, opencode, ssh, supabase, wezterm. |
| **SSH Agents & Keys** | `zsh/plugins/ssh.zsh` | `docs/ssh.md` | Named agents under `~/.cache/ssh-agents`, private-key discovery under `~/.ssh`, and the `ssh-agent-load` key picker. |
| **Zsh Scripts & Completions** | `zsh/scripts/*.zsh`, `zsh/completions/_obsc`, `zsh/completions/_process-compose`, `zsh/integration/wezterm/windows-bash-osc.sh` | `— (planned)` | `clip`, `els`/`els-cli`/`els-env`, extra completions, and WezTerm OSC prompt marks. |
| **PowerShell** | `pwsh/profile.ps1`, `pwsh/env.ps1`, `pwsh/bootstrap.ps1` | `— (planned)` | Mirror of the zsh startup: env vars, `PATH`, PSReadLine, PSFzf, prompt. |
| **WezTerm** | `wezterm/init.lua` | `— (planned)` | Tokyo Night theme, opacity, key table, workspaces/sessions, `WEZTERM_EXE_DIR`. |
| **mise Toolchain** | `mise/config.toml` | `— (planned)` | Pinned tool versions, shims, `[env] _.file` loading `~/.config/zsh/.env`. |
| **Prompt (oh-my-posh)** | `zero.omp.toml`, `zero.omp.yaml` | `— (planned)` | Prompt theme consumed by both shells. |
| **Claude Teams via mise** | `docs/agent-teams-mise.md` | `docs/agent-teams-mise.md` | `claude` as a mise tool, per-repo teams flag, editor override. |
| **Snippets & Deno** | `ahk/Snippets.ahk`, `deno.json`, `deno/nnry.ts` | `— (planned)` | AutoHotkey hotstrings loaded via `load-snippet`; Deno task/import config. |

---

## Document Summaries

- **`docs/ssh.md`**
  Covers the named `ssh-agent` lifecycle (start, load, list, kill, clean) backed by env files under `~/.cache/ssh-agents`, the two-step `ssh-agent-load` flow that picks an agent and then a private key, and the discovery rules that turn `~/.ssh/<provider>/<account>/key` trees into a validated key list.

- **`docs/agent-teams-mise.md`**
  Implementation note for running Claude Code agent teams through mise: `claude` pinned as a mise tool so the shim applies each repo's `[env]`, the per-repo `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` flag, the `EDITOR=neovide` override, and the self-delegating wrapper limitation.

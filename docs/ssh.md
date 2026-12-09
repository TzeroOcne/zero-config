# SSH

Named `ssh-agent` management and private-key selection, defined in `zsh/plugins/ssh.zsh` and auto-sourced by the plugin loop in `zsh/init.zsh`. Every interactive prompt uses `gum` when it is installed and falls back to plain `read` otherwise.

---

## Overview

The plugin treats an SSH agent as a named resource:

- Starting or loading an agent writes its environment to `~/.cache/ssh-agents/<name>.env`, the raw output of `ssh-agent -s` (`SSH_AGENT_PID` and `SSH_AUTH_SOCK` plus their `export` lines).
- Loading an agent sources that file into the current shell, so `ssh`, `git`, and `ssh-add` in that shell talk to the same agent.
- The agent process outlives the shell. A new shell only has to re-source the env file (`ssh-agent-load`); the keys added to the agent are still there.
- Private keys live under `~/.ssh`, typically one directory per provider/account:

```
~/.ssh/
├── amazon/work/key
├── gcloud/personal/key
├── gcloud/work/key
├── github/personal/key
├── github/work/key
├── github/work/old/1/key
├── gitlab/personal/key
└── local/personal/personal-key
```

The plugin never adds a key implicitly: agents are started or loaded explicitly, and adding a key always goes through a picker or a direct `ssh-add`.

---

## Requirements

| Tool | Required | Used for |
|------|----------|----------|
| `ssh-agent` | yes | creating agents, writing env files, `ssh-agent -k` to stop them |
| `ssh-add` | yes | listing loaded identities, adding the chosen key |
| `ssh-keygen` | yes | validating candidate private keys and computing fingerprints |
| `gum` | no | agent picker (`gum choose`) and fuzzy-searchable key picker (`gum filter`); each falls back to a numbered `read` prompt |

---

## Commands

All public entry points are aliases at the end of `zsh/plugins/ssh.zsh`; that alias block is the authoritative API.

| Command | Underlying function | Behavior |
|---------|--------------------|----------|
| `ssh-agent-start <name>` | `start_named_ssh_agent` | Starts a new agent, writes `~/.cache/ssh-agents/<name>.env`, and loads it. An existing agent with the same name is killed first. Does not prompt for a key. |
| `ssh-agent-load [name]` | `load_current_ssh_agent` | Loads the named agent, or offers a picker (plus "Start new agent") when no name is given. In an interactive shell it then offers the private-key picker. |
| `ssh-agent-list` | `list_ssh_agents` | Prunes dead env files, then prints `[alive] <name> (<pid>) - <first ssh-add identity>` for every usable agent. |
| `ssh-agent-kill <name>` | `kill_named_ssh_agent` | Stops the agent named by that env file, deletes the env file, and restores the previously active `SSH_AGENT_PID`/`SSH_AUTH_SOCK` (or clears them when the killed agent was the active one). |
| `ssh-agent-clean` | `cleanup_dead_ssh_agents` | Removes every env file whose agent no longer answers; prints each removal with its PID, or `No dead SSH agents found.` |

Agent names are validated against `^[A-Za-z0-9._-]+$` because they become filenames under `~/.cache/ssh-agents`.

---

## Loading an agent and a key

`ssh-agent-load` is a two-step flow in an interactive shell: choose the agent, then choose the key to add to it.

```text
$ ssh-agent-load
? Select an SSH agent  [default, work, Start new agent]
? Select an SSH key  [amazon/work/key, github/personal/key, github/personal/key [loaded], …]
Loaded SSH agent: work (48213)
Added SSH key: github/personal/key

$ ssh-add -l
256 SHA256:… github/personal (ED25519)
```

Behavior details:

- The key prompt runs only after the agent loaded successfully. A missing or stale env file fails first and no key prompt appears.
- `ssh-agent-load <name>` also prompts for a key; it is still `load_current_ssh_agent <name>`.
- Scripts should call `load_named_ssh_agent <name>` directly, which loads the agent and stays silent.
- The prompt is skipped entirely outside an interactive TTY (`[[ -o interactive ]]`, `[[ -t 0 ]]`), so sourcing this plugin, `fzf --zsh`, oh-my-posh, and completions never block.
- Nothing about the key choice is persisted. The next shell only needs to load the same agent; the key remains in the agent process.
- With `gum` installed the agent list uses `gum choose` and the key list uses `gum filter --limit=1`, so typing narrows keys by fuzzy match. Without `gum`, both become numbered prompts.
- A failed `ssh-add` (wrong passphrase, aborted passphrase prompt) immediately retries the same key, so the passphrase prompt comes back the way it does with a plain `ssh-add`; the key picker is shown once. Ctrl-C during the passphrase prompt stops the command.
- If the agent disappears between attempts, the loop ends with `SSH agent is no longer available.` rather than retrying forever.

### Key states

| State | Output | Exit code |
|-------|--------|-----------|
| Agent and key loaded | `Loaded SSH agent: …` then `Added SSH key: …` | 0 |
| Selected key already in the agent | `Key already loaded: …` | 0 |
| Picker cancelled (Esc, Ctrl-C, empty input) | nothing, agent stays loaded | 0 |
| No candidate keys found | `No private keys found under <SSH_KEY_DIR>` | 0 |
| `ssh-add` fails (bad passphrase, aborted prompt) | `Failed to add key: …`, the passphrase prompt returns for the same key | retries until Ctrl-C |
| Agent gone between attempts | `SSH agent is no longer available.` | 1 |
| Agent failed to load | existing agent error, no key prompt | 1 |

---

## Key discovery

Discovery is a recursive scan of `~/.ssh` followed by validation, not a fixed filename pattern:

1. Every regular file anywhere below `~/.ssh` is a candidate. Dotfiles (`.nomedia`) are not matched by the zsh recursive glob.
2. The following are skipped by path: `*.pub`, `config`, `known_hosts`, `known_hosts.*`, and anything under `~/.ssh/agent/` (agent sockets).
3. Each remaining file must pass `ssh-keygen -l -f`. This rejects non-key files while still accepting passphrase-protected keys.
4. Candidates are shown by path relative to `~/.ssh` (`github/personal/key`, `local/personal/personal-key`) so irregular layouts stay unambiguous.

Consequences of this rule:

- `github/work/old/1/key` is listed alongside `github/work/key`; only the ` [loaded]` marker distinguishes them.
- `local/personal/personal-key` is listed even though it is not named `key` and has no `.pub` companion.
- A new key added anywhere under `~/.ssh` appears in the picker without editing the plugin.

`SSH_KEY_DIR` is a plain variable, so a test run can point discovery elsewhere:

```zsh
SSH_KEY_DIR=/tmp/empty ssh-agent-load   # -> No private keys found under /tmp/empty
```

---

## Validity checks

An agent counts as usable only when all of these hold:

| Check | Detail |
|-------|--------|
| `SSH_AGENT_PID` set | inherited agents without a PID are ignored |
| `SSH_AUTH_SOCK` set | the socket path must be present |
| `kill -0 "$SSH_AGENT_PID"` | the process must still exist |
| `[[ -S "$SSH_AUTH_SOCK" ]]` | the socket must exist |
| `ssh-add -l` exit `0` or `1` | `0` = keys loaded, `1` = agent alive but empty; any other status means dead |

Before switching agents, the plugin records the current `SSH_AGENT_PID`/`SSH_AUTH_SOCK`. If sourcing or validation fails, `ssh_agent_restore_env` puts the previous values back, so a failed load never leaves the shell pointing at a dead agent.

Loaded-key detection uses fingerprints: `ssh-keygen -lf` for the candidate, compared with the second column of `ssh-add -l`. That is why re-selecting an already-loaded key is a no-op instead of a duplicate entry.

---

## Files and state

| Path | Written by | Contents |
|------|-----------|----------|
| `~/.cache/ssh-agents/<name>.env` | `start_named_ssh_agent` | `ssh-agent -s` output: `SSH_AGENT_PID`, `SSH_AUTH_SOCK`, exports |
| `~/.ssh/<provider>/<account>/key` | you | private keys, discovered read-only |
| `~/.ssh/agent/` | external tools | agent sockets; excluded from discovery |

No other state exists. Key selections are not recorded anywhere, and `ssh-agent-kill` removes the env file it used.

---

## Troubleshooting

- **`ssh-agent-list` shows nothing after a reboot.** Agents do not survive a reboot; run `ssh-agent-clean` to drop the stale env files, then `ssh-agent-load`.
- **`Removed stale SSH agent: <name>` on load.** The env file pointed at a dead PID. It is deleted and the previous environment is restored; pick another agent or start a new one.
- **No key prompt appears.** The shell is not interactive (`[[ -o interactive ]]` false) or stdin is not a TTY. Call `ssh-agent-load` from a real terminal, or run `ssh-add <path>` yourself.
- **The agent picker does not list an agent that is running.** An agent is only listed if its env file exists and `SSH_AGENT_PID` is set. The socket at `~/.ssh/agent/s.*` belongs to another tool and is ignored by design.
- **Passphrase keys.** `ssh-add` prompts for the passphrase on the terminal; no keychain integration is attempted. Enter the passphrase, or the key is reported as `Failed to add key: …`.
- **A key shows ` [loaded]` but `ssh-add -l` disagrees.** The marker is a fingerprint comparison at picker time; re-run `ssh-agent-load` to refresh it.
- **Wrong key loaded.** `ssh-add -d <path>` removes a single identity from the current agent; `ssh-agent-kill <name>` stops the whole agent.

---

## Related

- `docs/index.md` — codebase map and the list of subsystems that are not documented yet.
- `docs/agent-teams-mise.md` — the other plugin whose behavior depends on an editor environment variable at launch.

# Repository Guidelines

Chezmoi dotfiles for personal Linux Mint (Cinnamon) desktops and x86-64 Ubuntu servers. The source directory is
`home/`, set by `.chezmoiroot`.

A machine with `noodle` in its hostname is a desktop and gets everything. Any other machine is a server and gets only
the files and scripts that a `!` line in `home/.chezmoiignore` names. Only that check decides what a machine gets, so do
not add `personal`, `headless`, OS, or architecture guards to other files. Put a server-only setting in a server-only
file, such as `home/private_dot_config/shell/server.sh`.

Servers have no 1Password. Never add a file or script that calls `onepasswordRead` to the server list. Put a server's
secrets in its `~/.private_alias`. [SERVER.md](SERVER.md) has the setup steps.

Hard-won machine and tooling findings live in [GOTCHAS.md](GOTCHAS.md). Read it before debugging desktop,
terminal, or Docker networking behaviour; several causes there are already diagnosed and expensive to re-derive.

## Vendor apt repo installers

- Third-party apt repos live in `home/.chezmoiscripts/linux/personal/`.
- Invoke the `add-apt-repo` skill before writing or editing one.

## Dependency management

CLI tools are managed by **mise** (`home/private_dot_config/mise/config.toml.tmpl`); system packages, daemons, and GUI
apps stay on **apt**. Pinned versions are centralized in `home/.chezmoidata.yaml`, where `# renovate:` annotations let
Renovate open version-bump PRs. Invoke the `manage-dependencies` skill before adding, pinning, or removing one. Servers
have their own short tool list, `home/private_dot_config/mise/conf.d/server.toml.tmpl`.

## Agent config

Instructions and skills for every coding agent live in their own repo, `garyj/dotagents`, cloned to `~/.agents` as a
`git-repo` external. `run_after_40_agents-install.sh` runs its `scripts/install`, which symlinks `~/.claude/CLAUDE.md`,
`~/.codex/AGENTS.md`, and the other global instruction files to `~/.agents/instructions.md`, and the skill stores to
`~/.agents/skills`. Edit agent config there, not here. A saved edit is live without an apply.

Skills that ship with a pinned CLI (agent-browser, sentry-cli, worktrunk) and deps-upgrade-report stay chezmoi
externals, extracted to `~/.local/share/agent-skills/<name>`, and the install links each into `~/.agents/skills`. Adding
one is a stanza in `.chezmoiexternal.toml.tmpl` and a pin in `.chezmoidata.yaml`, nothing in the dotagents repo.

## Shell Configuration

`dot_commonrc.tmpl` loop-sources `~/.config/shell/*.sh`. New aliases go in the matching topic file there, or a new file
for a new topic. `~/.private_alias` is machine-local and unmanaged, sourced last so it can override.

## Coding Style

- Respect existing file formatting; avoid reformatting unless you change content.
- This repo is public. Read secrets from 1Password with `onepasswordRead` in a template. `private_` only sets file
  permissions, so a secret in a `private_` file is still committed in plain text.
- Change managed application settings in the chezmoi source config, then apply them. Use the application UI only when the config cannot make the change.

## Testing Guidelines

There is no automated test suite. Validate changes with:

- `chezmoi diff` for a safe preview
- `chezmoi apply` on a test machine or container
- Manual execution of affected scripts in `home/.chezmoiscripts/` when relevant

The repo-root `justfile` wraps these (`just diff`, `just pc`) and shadows the machine-level
`~/justfile` inside a checkout. Add repo workflows there, not to `home/justfile`, which is a different file for a
different job.

## Commit Guidelines

Work directly on `master` in this checkout. Create a worktree or branch only when the user asks for one.

**Do not commit without explicit approval.** Make the edit, show `git diff --staged` (or `chezmoi diff` when relevant),
and wait for the user to say "commit", invoke `/commit`, or otherwise confirm. The user reviews each change before it
lands, do not assume a prior "yes" extends to later unrelated edits.

Run `prek install` once per clone, or the commit hook that scans for hidden Unicode never runs.

Commit messages typically start with a lowercase verb and colon (e.g., `add: ...`, `update: ...`). Keep them short and
action-oriented.

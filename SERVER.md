# Set up a server

These steps give an x86-64 Ubuntu server the shell, command-line tools, and agent config from this repo. The server's
hostname must not contain `noodle`, or it gets the full desktop install. Run the steps as your own user, not as root.
You need `sudo` on the server.

1. Install everything:

   ```bash
   sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b ~/.local/bin init --apply garyj
   ```

2. Log out and log in again. Then apply once more, because some files depend on tools that the first run installs:

   ```bash
   chezmoi apply && exec zsh
   ```

3. Make a signing key for this server. Git refuses to commit without one.

   ```bash
   ssh-keygen -t ed25519 -N '' -C "$(hostname)" -f ~/.ssh/id_ed_25519_signing
   cat ~/.ssh/id_ed_25519_signing.pub
   ```

   Add the printed line at <https://github.com/settings/ssh/new> with the key type **Signing Key**.

4. Log in to GitHub, Claude, Codex, and Antigravity. Each command prints a link that you can open on another machine.

   ```bash
   gh auth login -h github.com -p https -w -s workflow
   claude auth login
   codex login --device-auth
   agy login --no-browser
   ```

5. Put the server's secrets in `~/.private_alias`:

   ```bash
   touch ~/.private_alias && chmod 600 ~/.private_alias && nano ~/.private_alias
   ```

   ```bash
   export FILE_HOST_URL=''
   export FILE_HOST_TOKEN=''
   export ATUIN_SYNC_ADDRESS=''
   ```

   The values are in the 1Password items "Agent Files Service - Cloudflare" and "Atuin Config".

6. Get your shell history from the other machines. `atuin login` asks for the password and the key, which are also in
   "Atuin Config".

   ```bash
   exec zsh
   atuin login -u <username>
   atuin sync -f
   ```

To update the server later, run `chezmoi update`.

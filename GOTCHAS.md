# Gotchas

Hard-won findings about this machine and its tooling: things that cost real
time to work out and would cost it again.

## Docker `default-address-pools` (keep Docker off the LAN)

Docker's built-in default address pool ends with `192.168.0.0/16` (in `/20`
blocks), so once the `172.x` ranges fill up, new bridge networks spill into
`192.168` space. On a LAN that uses `192.168.x` — especially with a router VPN
to a remote subnet — a Docker `/20` can shadow the route and silently black-hole
traffic (e.g. a VPN at `192.168.20.0/24` swallowed by a bridge's `192.168.16.0/20`).

Fix in `/etc/docker/daemon.json` — fence Docker into `172.16/12` + a `10.x`
range, and use `/24` blocks so projects don't burn a `/20` each:

```json
{
  "default-address-pools": [
    { "base": "172.16.0.0/12", "size": 24 },
    { "base": "10.99.0.0/16",  "size": 24 }
  ]
}
```

`sudo systemctl restart docker`, then `docker network prune` to drop the old
`192.168` networks (compose recreates them from the new pool on next `up`).
Docs: [dockerd reference](https://docs.docker.com/reference/cli/dockerd/) ·
[networking overview](https://docs.docker.com/engine/network/).

## Ghostty launch latency (resident instance)

Super+Return runs `ghostty +new-window` against a resident daemon
(`app-com.mitchellh.ghostty.service`), so a slow launch is the daemon failing to
service a D-Bus request, not a cold start. Two distinct causes have turned up.
They look identical from the outside and are told apart only by sampling the
daemon while it stalls.

**Swap (fixed).** Nothing touches the daemon between keypresses, so under memory
pressure the kernel reads it as cold and pages it out. The next keypress then
blocks faulting its own heap back off the encrypted swapfile: worst case 14.2s,
88% of it in `D` state on `folio_wait_bit_common` at 4.5% CPU. Fixed with
`MemorySwapMax=0` in `home/private_dot_config/systemd/user/`. Confirm `VmSwap`
in `/proc/<pid>/status` is 0 before investigating anything else.

**GTK4 server grabs (fixed).** The remaining stall was deterministic once the
swap fix landed: 3.0s per window on kernel 7.0.0-31, 173 `XGrabServer` calls
at ~17ms each. GTK 4.14's X11 backend grabs the server for every
`tooltip-text` set (`gtk_widget_set_tooltip_text` ->
`gtk_widget_trigger_tooltip_query` -> `gdk_device_get_surface_at_position`),
which ghostty's window build does ~173 times and every title change does
twice, and on this NVIDIA setup each grab stalls the whole X server for several
milliseconds. The per-grab cost tracks the kernel with no trend (3ms on -28,
15.5 on -29, 6.5 on -30, 17 on -31, a full 60Hz frame), and AllowFlipping does
not move it. No ghostty option avoids the grabs; window-decoration, tab and
toolbar settings all leave 173. Fixed by preloading
`~/.local/lib/ghostty/nograb.so` into the daemon (source in
`home/dot_local/lib/ghostty/`, built by `run_onchange_after_build-ghostty-nograb`,
wired by the `nograb.conf` drop-in): `XGrabServer` becomes a no-op, launches
drop to 0.4-0.6s cold, and the per-title-change server stalls go away. The shim
strips `LD_PRELOAD` from its own environment so terminals do not inherit it.
The grab only makes a tooltip pointer query atomic; nothing visible depends on
it. Verify with `gdb -batch -ex 'break XGrabServer'` on an isolated instance
(`--gtk-single-instance=false`), which is traceable where the daemon is not.
The drop-in applies on the next daemon start, and
`systemctl --user restart app-com.mitchellh.ghostty.service` closes every open
terminal. Before trusting any timing, confirm the shim is loaded:

```bash
pid=$(systemctl --user show -p MainPID --value app-com.mitchellh.ghostty.service)
grep -c nograb /proc/$pid/maps
```

`kernel.yama.ptrace_scope=1` means **strace cannot attach to the daemon**. It is
not a descendant of your shell, and the failure is silent: a 0-byte output file
that reads like a clean negative result. Sample `/proc/<pid>/` instead, where
`stat` carries state and `majflt`, and `status` carries `VmSwap` and
`voluntary_ctxt_switches`. The `ghostty +new-window` client is traceable, being
a child of whatever invoked it.

Ignore `procs_blocked` in `/proc/stat`; it reads 40 to 55 on this box while a
full scan finds one or two genuine `D`-state tasks. PSI (`/proc/pressure/io`)
does reflect real swap traffic and is worth reading.

A wrapper that times every keypress and dumps `/proc` samples on any launch over
a second is archived on the `chore/ghostty-latency-probe` branch, with the
captures behind the numbers above. Restore it rather than rewriting it:

```bash
git checkout chore/ghostty-latency-probe -- \
  home/bin/executable_ghostty-new-window \
  home/bin/executable_ghostty-launch-report
```

Remove it again afterwards; it costs about 39ms on every keypress. Editing the
Super+Return binding needs a `custom-list` toggle to take effect, or Cinnamon
silently keeps running the old command.

## mise installs a new npm or pipx pin where the shell never looks

With `lockfile = true`, mise installs a pinned npm or pipx tool into a directory
named after its `mise.lock` entry, such as
`installs/npm-agent-browser/0.41.1~aube~4477ce3bc2ac3a98`. If `mise install`
runs before the lock has an entry for a new pin, mise installs to the plain
`0.41.1` directory and writes the entry afterwards. Every shell after that looks
for the hashed directory, finds nothing, and prints
`mise WARN  missing: npm:agent-browser@0.41.1`. `mise ls` then lists the version
twice, once marked `(missing)`.

Run `mise lock --global --platform linux-x64` before every `mise install`.
Without `--bump`, the lock moves only the entries whose pins changed and keeps
tools floated at `latest` where they are. Without `--platform`, a new lockfile
records every OS. `run_onchange_after_05_mise-install.sh.tmpl`, which runs on
`chezmoi apply` after a pin changes, and `just upgrade` both lock first. To
repair a machine that already warns, run `mise install`. The entry exists by
then, so mise installs to the hashed directory.

## autoreview cannot run the mise Codex inside its review sandbox

`autoreview` reports Codex as unavailable:

```
Codex tool sandbox preflight failed: the selected installation cannot execute
inside the read-only review sandbox.
```

Codex runs each reviewer tool call by starting itself again inside a bwrap
sandbox. The autoreview profile can read only system roots (`/bin`, `/sbin`,
`/usr`, `/etc`, `/lib`, `/lib64`, `/nix/store`), so the mise install under
`~/.local/share/mise` does not exist in there. A symlink from `/usr` does not
help, because bwrap cannot follow it back into `$HOME`. Older autoreview
versions did not check this. Their reviews ran, but the reviewer could see only
the diff and could not open any file.

`run_onchange_after_07_codex-system-copy.sh.tmpl` copies the pinned mise Codex
to `/usr/local/lib/codex` as root, and `~/.config/shell/agents.sh` exports
`CODEX_BIN` as that copy. `~/bin/autoreview` sets it too, but agents that follow
the skill run its script directly and skip the wrapper. mise still installs and pins Codex. The copy changes only when the
`coding_agents.codex` pin changes, and that `chezmoi apply` asks for sudo. Do
not widen the autoreview sandbox to reach the mise directory: the upstream
skill documents against it.

## HDMI audio freezes PipeWire and breaks dictation

When Handy says "the input device did not finish opening in time", every app's
sound is frozen too, for up to a minute. PipeWire's main thread is stuck in the
kernel, waiting for the NVIDIA HDMI audio codec to answer. While it waits,
`pactl info` hangs as well. Read the thread's wait point during a freeze:

```bash
cat /proc/$(pgrep -x -o pipewire)/wchan
```

`snd_hdac_bus_get_response_rirb` confirms the HDMI codec. A healthy idle
PipeWire shows `ep_poll`.

The fix disables both HDMI audio cards on this machine only, in
`~/.config/wireplumber/main.lua.d/51-disable-hdmi-audio.lua`. The file is not
in chezmoi. Its PCI addresses name a different card on other machines, and on
most Intel machines `00:1f.3` is the built-in speakers and headphone jack. If
the file is lost, recreate it, then run `systemctl --user restart wireplumber`:

```lua
table.insert(alsa_monitor.rules, {
  matches = {
    { { "device.name", "equals", "alsa_card.pci-0000_00_1f.3" } },
    { { "device.name", "equals", "alsa_card.pci-0000_01_00.1" } },
  },
  apply_properties = {
    ["device.disabled"] = true,
  },
})
```

WirePlumber 0.5 ignores Lua config files. After an upgrade past 0.4, port the
rule to `~/.config/wireplumber/wireplumber.conf.d/`.

#!/usr/bin/env bash

echo -- Running run_onchange_after_configure-gnome.sh.tmpl --

set -eufo pipefail

fc-cache

# Detect desktop environment at runtime
DE="${XDG_CURRENT_DESKTOP:-unknown}"
DE_LOWER=$(echo "$DE" | tr '[:upper:]' '[:lower:]')

is_cinnamon() { [[ "$DE_LOWER" == *"cinnamon"* ]]; }

echo "Detected desktop environment: $DE"


# =============================================================================
# Common Settings (applied regardless of desktop environment)
# =============================================================================

# Dark theme
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

# Also tell the xapp portal (xdg-desktop-portal-xapp) — this is what Chrome,
# Electron, and libadwaita apps read via org.freedesktop.portal.Settings on
# Cinnamon, where x-cinnamon-portals.conf lists xapp before gtk.
if gsettings list-schemas | grep -qx org.x.apps.portal; then
  gsettings set org.x.apps.portal color-scheme 'prefer-dark'
fi

# Disable IBus's built-in emoji hotkey entirely. Its emojier never renders a
# picker window outside GNOME Shell, so <Super>period/<Super>semicolon just
# swallow keystrokes into a dead annotation preedit. <Super>period stays the
# emoji key, driven by Smile (bound below).
if gsettings list-schemas | grep -qx org.freedesktop.ibus.panel.emoji; then
  gsettings set org.freedesktop.ibus.panel.emoji hotkey "@as []"
fi

# Window focus and raising
gsettings set org.gnome.desktop.wm.preferences num-workspaces 9
gsettings set org.gnome.desktop.wm.preferences auto-raise true
gsettings set org.gnome.desktop.wm.preferences auto-raise-delay 500
gsettings set org.gnome.desktop.wm.preferences focus-mode 'sloppy'
gsettings set org.gnome.desktop.wm.preferences focus-new-windows 'smart'
gsettings set org.gnome.desktop.wm.preferences raise-on-click true

# Resize with right button (Super+RightClick)
gsettings set org.gnome.desktop.wm.preferences resize-with-right-button true
gsettings set org.gnome.desktop.wm.preferences mouse-button-modifier '<Super>'

# gnome-terminal settings
if gsettings list-schemas | grep -q org.gnome.Terminal.Legacy.Settings; then
  gsettings set org.gnome.Terminal.Legacy.Settings default-show-menubar true
  profile=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ background-color 'rgb(23,20,33)'
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ default-size-columns 100
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ default-size-rows 20
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ font 'Fira Code 14'
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ foreground-color 'rgb(208,207,204)'
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ preserve-working-directory 'always'
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ custom-command ''
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ use-custom-command false
  gsettings set org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/ use-system-font false
fi


# =============================================================================
# Cinnamon-specific Settings
# =============================================================================

if is_cinnamon; then
  echo "Applying Cinnamon settings..."

  # Keyboard accessibility
  gsettings set org.cinnamon.desktop.a11y.keyboard bouncekeys-delay 300
  gsettings set org.cinnamon.desktop.a11y.keyboard mousekeys-accel-time 300
  gsettings set org.cinnamon.desktop.a11y.keyboard mousekeys-init-delay 300
  gsettings set org.cinnamon.desktop.a11y.keyboard mousekeys-max-speed 10
  gsettings set org.cinnamon.desktop.a11y.keyboard slowkeys-delay 300

  # Mouse accessibility
  gsettings set org.cinnamon.desktop.a11y.mouse dwell-click-enabled false
  gsettings set org.cinnamon.desktop.a11y.mouse dwell-threshold 10
  gsettings set org.cinnamon.desktop.a11y.mouse dwell-time 1.2
  gsettings set org.cinnamon.desktop.a11y.mouse secondary-click-enabled false
  gsettings set org.cinnamon.desktop.a11y.mouse secondary-click-time 1.2

  gsettings set org.cinnamon.desktop.peripherals.mouse double-click 400
  gsettings set org.cinnamon.desktop.peripherals.mouse drag-threshold 8

  # Panel applets
  gsettings set org.cinnamon enabled-applets "[
    'panel1:left:0:menu@cinnamon.org:0',
    'panel1:left:1:separator@cinnamon.org:1',
    'panel1:left:2:grouped-window-list@cinnamon.org:2',
    'panel1:right:0:multicore-sys-monitor@ccadeptic23:19',
    'panel1:right:2:qredshift@quintao:17',
    'panel1:right:3:temperature@fevimu:18',
    'panel1:right:4:scale@cinnamon.org:16',
    'panel1:right:5:workspace-switcher@cinnamon.org:15',
    'panel1:right:6:systray@cinnamon.org:3',
    'panel1:right:7:xapp-status@cinnamon.org:4',
    'panel1:right:8:notifications@cinnamon.org:5',
    'panel1:right:9:printers@cinnamon.org:6',
    'panel1:right:10:removable-drives@cinnamon.org:7',
    'panel1:right:11:keyboard@cinnamon.org:8',
    'panel1:right:12:favorites@cinnamon.org:9',
    'panel1:right:13:network@cinnamon.org:10',
    'panel1:right:14:sound@cinnamon.org:11',
    'panel1:right:15:power@cinnamon.org:12',
    'panel1:right:16:calendar@cinnamon.org:13',
    'panel1:right:17:cornerbar@cinnamon.org:14'
  ]"

  # Cinnamon general
  gsettings set org.cinnamon alttab-switcher-delay 50
  gsettings set org.cinnamon alttab-switcher-style 'icons+preview'
  gsettings set org.cinnamon desklet-snap-interval 25
  gsettings set org.cinnamon panels-autohide "['1:false']"
  gsettings set org.cinnamon panels-height "['1:30']"
  gsettings set org.cinnamon window-effect-speed 1
  gsettings set org.cinnamon workspace-osd-visible false

  # Background
  gsettings set org.cinnamon.desktop.background color-shading-type 'solid'
  gsettings set org.cinnamon.desktop.background picture-options 'none'

  # Theme
  gsettings set org.cinnamon.theme name 'Mint-Y-Dark'
  gsettings set org.cinnamon.desktop.interface gtk-theme 'Mint-Y-Dark'
  gsettings set org.cinnamon.desktop.interface icon-theme 'Yaru-olive'
  gsettings set org.cinnamon.desktop.interface cursor-theme 'Adwaita'

  # Interface
  gsettings set org.cinnamon.desktop.interface gtk-color-scheme 'prefer-dark'
  gsettings set org.cinnamon.desktop.interface cursor-blink-time 1200
  gsettings set org.cinnamon.desktop.interface cursor-size 24
  gsettings set org.cinnamon.desktop.interface text-scaling-factor 1.0
  gsettings set org.cinnamon.desktop.interface toolkit-accessibility false

  # Window management
  gsettings set org.cinnamon.desktop.wm.preferences num-workspaces 9
  gsettings set org.cinnamon.desktop.wm.preferences auto-raise true
  gsettings set org.cinnamon.desktop.wm.preferences auto-raise-delay 500
  gsettings set org.cinnamon.desktop.wm.preferences focus-mode 'sloppy'
  gsettings set org.cinnamon.desktop.wm.preferences focus-new-windows 'smart'
  gsettings set org.cinnamon.desktop.wm.preferences raise-on-click true
  gsettings set org.cinnamon.desktop.wm.preferences resize-with-right-button true
  gsettings set org.cinnamon.desktop.wm.preferences mouse-button-modifier '<Super>'

  # Keyboard repeat
  gsettings set org.cinnamon.desktop.peripherals.keyboard delay 300
  gsettings set org.cinnamon.desktop.peripherals.keyboard repeat-interval 20

  # Blank the monitor after the saver activates, not at the same instant, so the
  # screensaver is actually visible before the display powers down.
  gsettings set org.cinnamon.desktop.session idle-delay 3600
  gsettings set org.cinnamon.desktop.screensaver idle-activation-enabled true
  gsettings set org.cinnamon.desktop.screensaver lock-enabled true
  gsettings set org.cinnamon.desktop.screensaver lock-delay 0
  gsettings set org.cinnamon.settings-daemon.plugins.power sleep-display-ac 3900
  gsettings set org.cinnamon.settings-daemon.plugins.power sleep-display-battery 3900

  # Workspace switching
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-1 "['<Super>1']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-2 "['<Super>2']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-3 "['<Super>3']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-4 "['<Super>4']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-5 "['<Super>5']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-6 "['<Super>6']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-7 "['<Super>7']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-8 "['<Super>8']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-9 "['<Super>9']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-to-workspace-down "['F4']"

  # Move window to workspace
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-1 "['<Primary><Alt>1']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-2 "['<Primary><Alt>2']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-3 "['<Primary><Alt>3']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-4 "['<Primary><Alt>4']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-5 "['<Primary><Alt>5']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-6 "['<Primary><Alt>6']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-7 "['<Primary><Alt>7']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-8 "['<Primary><Alt>8']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-workspace-9 "['<Primary><Alt>9']"

  # Window management keybindings
  gsettings set org.cinnamon.desktop.keybindings.wm maximize "@as []"
  gsettings set org.cinnamon.desktop.keybindings.wm minimize "['<Alt>F3']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-corner-ne "['<Primary><Alt>KP_Page_Up']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-corner-nw "['<Primary><Alt>KP_Home']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-corner-se "['<Primary><Alt>KP_Next']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-corner-sw "['<Primary><Alt>KP_End']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-side-e "['<Primary><Alt>KP_Right']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-side-n "['<Primary><Alt>KP_Up']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-side-s "['<Primary><Alt>KP_Down']"
  gsettings set org.cinnamon.desktop.keybindings.wm move-to-side-w "['<Primary><Alt>KP_Left']"

  # Misc keybindings
  gsettings set org.cinnamon.desktop.keybindings.wm panel-run-dialog "['<Alt>F2', '<Super>r']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-group "['<Super>Tab']"
  gsettings set org.cinnamon.desktop.keybindings.wm switch-group-backward "['<Shift><Super>Tab']"
  gsettings set org.cinnamon.desktop.keybindings.wm toggle-maximized "['<Primary>F1']"
  gsettings set org.cinnamon.desktop.keybindings.wm toggle-above "['<Primary>F2']"
  gsettings set org.cinnamon.desktop.keybindings.wm unmaximize "@as []"
  gsettings set org.cinnamon.desktop.keybindings.wm toggle-fullscreen "@as []"
  gsettings set org.cinnamon.desktop.keybindings.wm show-desktop "@as []"

  # Sounds
  gsettings set org.cinnamon.sounds login-enabled false
  gsettings set org.cinnamon.sounds logout-enabled false
  gsettings set org.cinnamon.sounds notification-enabled false
  gsettings set org.cinnamon.sounds switch-enabled false
  gsettings set org.cinnamon.sounds tile-enabled false

  # Custom shortcuts
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/ binding "['<Super>apostrophe']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/ command 'code'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/ name 'VS Code'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ binding "['<Super>f']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ command 'bringme.sh firefox-dev firefox-devedition'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom1/ name 'Firefox Developer'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom2/ binding "['<Super>g']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom2/ command 'google-chrome --profile-directory=Default'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom2/ name 'Chrome'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom4/ binding "['<Super>w']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom4/ command 'bringme.sh "org.remmina.Remmina" "remmina"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom4/ name 'remmina'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom5/ binding "['<Super>q']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom5/ command 'remmina -c /home/garyj/.local/share/remmina/group_rdp_local-media_192-168-1-70.remmina'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom5/ name 'Local Media'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom6/ binding "['<Super>backslash']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom6/ command 'bringme.sh 1Password 1password'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom6/ name 'Bring 1Password'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom7/ binding "['<Super>slash']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom7/ command 'bringme.sh "ChromiumAI" "chromium --class=ChromiumAI --user-data-dir=$HOME/.config/chromium-ai --password-store=basic"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom7/ name 'Bring Chromium'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom8/ binding "['<Super>s']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom8/ command 'bringme.sh "Scratch" "codium $HOME/scratch"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom8/ name 'Scratch'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom9/ binding "['<Super>equal']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom9/ command "bringme.sh \"DiscoDiscoSexyPkm\" 'code $HOME/DiscoDisco --profile \"DiscoDiscoPKM\"'"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom9/ name 'DiscoDisco - VsCode'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom10/ binding "['<Super>semicolon']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom10/ command "bringme.sh GitKraken \"$HOME/bin/gitk\""
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom10/ name 'Gitkraken'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom11/ binding "['<Primary>Print', '<Primary><Shift><Super>s']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom11/ command 'flameshot gui'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom11/ name 'Screenshot - Flameshot - Area'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom12/ binding "['<Super>l']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom12/ command 'bringme.sh Clocks gnome-clocks'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom12/ name 'Gnome Clocks'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom13/ binding "['<Super>minus']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom13/ command 'bringme.sh "DiscoDisco - Obsidian" "flatpak run md.obsidian.Obsidian $HOME/DiscoDisco"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom13/ name 'DiscoDisco - Obsidian'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom14/ binding "['<Super>p']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom14/ command 'nemo Pictures'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom14/ name 'Nemo Pictures'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom15/ binding "['<Super>d']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom15/ command 'nemo Downloads'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom15/ name 'Nemo Downloads'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom16/ binding "['<Super><Shift>f']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom16/ command 'bringme.sh Ferdium "flatpak run org.ferdium.Ferdium"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom16/ name 'Bring Ferdium'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom17/ binding "['<Alt>1']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom17/ command 'bash -c "wmctrl -r :ACTIVE: -t 0 &&  wmctrl -s 0"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom17/ name 'Send to Workspace 1'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom18/ binding "['<Alt>2']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom18/ command 'bash -c "wmctrl -r :ACTIVE: -t 1 &&  wmctrl -s 1"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom18/ name 'Send to Workspace 2'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom19/ binding "['<Alt>3']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom19/ command 'bash -c "wmctrl -r :ACTIVE: -t 2 &&  wmctrl -s 2"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom19/ name 'Send to Workspace 3'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom20/ binding "['<Alt>4']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom20/ command 'bash -c "wmctrl -r :ACTIVE: -t 3 &&  wmctrl -s 3"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom20/ name 'Send to Workspace 4'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom21/ binding "['<Alt>5']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom21/ command 'bash -c "wmctrl -r :ACTIVE: -t 4 &&  wmctrl -s 4"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom21/ name 'Send to Workspace 5'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom22/ binding "['<Super><Shift>s']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom22/ command 'bringme.sh Slack slack'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom22/ name 'Bring Slack'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom23/ binding "['Calculator']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom23/ command 'bringme.sh Hubstaff hubstaff'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom23/ name 'Bring Hubstaff'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom24/ binding "['<Super>k']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom24/ command 'xkill'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom24/ name 'xkill'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom25/ binding "['<Super>Return']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom25/ command 'ghostty +new-window'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom25/ name 'Ghostty'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom26/ binding "['<Super>m']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom26/ command 'mongodb-compass'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom26/ name 'Compass'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom27/ binding "['<Super>KP_2', '<Super>z']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom27/ command 'google-chrome --profile-directory=garyjpacman'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom27/ name 'Chrome  - PACMAN'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom28/ binding "['<Super>KP_3', '<Super>x']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom28/ command 'google-chrome --profile-directory=garyjcom1'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom28/ name 'Chrome - C1'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom29/ binding "['<Super>KP_4', '<Super>j']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom29/ command 'google-chrome --profile-directory=garyjjad'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom29/ name 'Chrome - Jad'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom30/ binding "['<Alt>6']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom30/ command 'bash -c "wmctrl -r :ACTIVE: -t 5 &&  wmctrl -s 5"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom30/ name 'Send to Workspace 6'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom31/ binding "['<Alt>7']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom31/ command 'bash -c "wmctrl -r :ACTIVE: -t 6 &&  wmctrl -s 6"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom31/ name 'Send to Workspace 7'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom32/ binding "['<Super>o']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom32/ command 'google-chrome --profile-directory=garyjclaude'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom32/ name 'Chrome - Claude'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom33/ binding "['<Super>b']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom33/ command 'google-chrome --profile-directory=garyjbsec'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom33/ name 'Chrome - BSec'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom34/ binding "['<Super><Shift>d']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom34/ command 'bringme.sh "- Discord" "flatpak run com.discordapp.Discord"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom34/ name 'Bring Discord'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom35/ binding "['<Super>u']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom35/ command 'raise-siblings.sh'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom35/ name 'Raise sibling windows (same class)'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom36/ binding "['<Alt>8']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom36/ command 'bash -c "wmctrl -r :ACTIVE: -t 7 &&  wmctrl -s 7"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom36/ name 'Send to Workspace 8'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom37/ binding "['<Alt>9']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom37/ command 'bash -c "wmctrl -r :ACTIVE: -t 8 &&  wmctrl -s 8"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom37/ name 'Send to Workspace 9'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom38/ binding "['<Super>bracketleft']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom38/ command 'bringme.sh com.anthropic.Claude claude-desktop'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom38/ name 'Claude Desktop'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom39/ binding "['<Super>period']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom39/ command 'flatpak run it.mijorus.smile'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom39/ name 'Smile Emoji Picker'

  # Matches the WM_CLASS, not the title: Telegram titles its window after the open chat.
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom41/ binding "['<Super><Shift>t']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom41/ command 'bringme.sh TelegramDesktop "flatpak run org.telegram.desktop"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom41/ name 'Bring Telegram'

  # Grabbing F10 globally shadows the GTK menubar accel in every app.
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom42/ binding "['F10']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom42/ command 'rofi -show window -matching fuzzy'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom42/ name 'Window search'

  # Running the binary again toggles the window. The installs/latest link skips
  # the mise shim, which would run mise on every press before yoink starts.
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom43/ binding "['<Super>v']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom43/ command "$HOME/.local/share/mise/installs/github-garyj-yoink/latest/yoink"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom43/ name 'yoink clipboard history'

  # Full WM_CLASS: a bare t3code also matches browser tabs titled after the GitHub repo.
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom44/ binding "['<Super>t']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom44/ command 'bringme.sh com.t3tools.t3code t3code'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom44/ name 'Bring T3 Code'

  # Anchors on the WM_CLASS class field: a bare chatgpt also matches browser tabs titled ChatGPT.
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom45/ binding "['<Super>bracketright']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom45/ command 'bringme.sh "[.]Chatgpt" chatgpt'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom45/ name 'Bring ChatGPT'

  # Full WM_CLASS: a bare podman also matches terminal and browser titles.
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom46/ binding "['<Super><Shift>w']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom46/ command 'bringme.sh podman-desktop.podman-desktop "flatpak run io.podman_desktop.PodmanDesktop"'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom46/ name 'Bring Podman Desktop'

  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom47/ binding "['<Super>BackSpace']"
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom47/ command 'bringme.sh grok-bot.grok-bot grok-bot'
  gsettings set org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom47/ name 'Bring Grok Bot'

  gsettings set org.cinnamon.desktop.keybindings.media-keys calculator "['<Super>c']"
  gsettings set org.cinnamon.desktop.keybindings.media-keys home "['<Super>e']"
  gsettings set org.cinnamon.desktop.keybindings.media-keys screenshot-clip "[]"

  # Register custom keybinding list
  gsettings set org.cinnamon.desktop.keybindings custom-list "[\
  'custom0',\
  'custom1',\
  'custom2',\
  'custom4',\
  'custom5',\
  'custom6',\
  'custom7',\
  'custom8',\
  'custom9',\
  'custom10',\
  'custom11',\
  'custom12',\
  'custom13',\
  'custom14',\
  'custom15',\
  'custom16',\
  'custom17',\
  'custom18',\
  'custom19',\
  'custom20',\
  'custom21',\
  'custom22',\
  'custom23',\
  'custom24',\
  'custom25',\
  'custom26',\
  'custom27',\
  'custom28',\
  'custom29',\
  'custom30',\
  'custom31',\
  'custom32',\
  'custom33',\
  'custom34',\
  'custom35',\
  'custom36',\
  'custom37',\
  'custom38',\
  'custom39',\
  'custom41',\
  'custom42',\
  'custom43',\
  'custom44',\
  'custom45',\
  'custom46',\
  'custom47',\
  '__dummy__'\
  ]"

  # Default terminal, launched by Nemo's open-in-terminal (F6) and Ctrl+Alt+T.
  # +new-window opens via D-Bus in the resident ghostty instance (fast path)
  # and passes the caller's working directory along.
  gsettings set org.cinnamon.desktop.default-applications.terminal exec 'ghostty +new-window'
  gsettings set org.cinnamon.desktop.default-applications.terminal exec-arg '-e'

  # Nemo file manager
  gsettings set org.nemo.compact-view default-zoom-level 'standard'
  gsettings set org.nemo.icon-view default-zoom-level 'standard'
  gsettings set org.nemo.list-view default-zoom-level 'standard'
  gsettings set org.nemo.preferences click-policy 'single'
  gsettings set org.nemo.preferences default-folder-viewer 'list-view'
  gsettings set org.nemo.preferences show-hidden-files false
  gsettings set org.nemo.sidebar-panels.tree show-only-directories true
fi

echo "Desktop configuration complete for: $DE"



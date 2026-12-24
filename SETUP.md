# Dotfiles Setup Guide

Fresh Arch install → working desktop. Follow in order.

---

## 1. Base requirements

```bash
sudo pacman -S git base-devel xorg-server xorg-xinit
```

---

## 2. AUR helper

```bash
git clone https://aur.archlinux.org/yay.git
cd yay && makepkg -si
```

---

## 3. Qtile

### Packages
```bash
sudo pacman -S qtile python-pip
```

### Runtime dependencies (things qtile config calls)
```bash
sudo pacman -S \
  brightnessctl \        # brightness keys
  dunst \                # notifications
  picom \                # compositor
  nitrogen \             # wallpaper
  network-manager-applet \  # nm-connection-editor in tray menu
  flameshot \            # screenshot (mod+p and tray)
  pcmanfm \              # file manager (mod+g and tray)
  arandr \               # display config (tray)
  lxappearance \         # theme switcher (tray)
  xorg-setxkbmap \       # keyboard layout switching
  ffmpeg \               # screen recorder widget
  pipewire-pulse \       # pactl commands (volume + mic scripts)
  gnome-disk-utility     # Disks (tray)
```

### Post-install
- Wallpaper is set by qtile itself (`Screen(wallpaper=...)` in `config.py`) — no nitrogen needed

**Wallpapers:** drop images (png/jpg/jpeg/webp/bmp) into `~/wallpapers/` and pick
one with `mod+w` — a rofi grid with thumbnails. The choice is stored as the
symlink `~/.config/qtile/current-wallpaper`, which `config.py` resolves at load,
so it survives reloads and restarts. Same symlink idiom as the theme switcher.
- X11 is the daily session: `startx` (via `~/.xinitrc`). Wayland (`startw`, see below)
  works but is parked for now because of app incompatibilities

### Wayland

The config is **backend-aware**: one set of files serves both X11 and Wayland,
branching on `IS_WAYLAND` from `qtile/backend.py` (`qtile.core.name`). `startx`
keeps working unchanged as a fallback.

```bash
sudo pacman -S --needed xorg-xwayland xdg-desktop-portal-wlr wl-clipboard \
                        grim slurp satty wf-recorder wlr-randr kanshi
```

`xorg-xwayland` is only an *optional* dep of wlroots — without it every X11 app
fails to start under Wayland.

Start the session from a TTY with `startw` (`bin/startw`, symlink into
`~/.local/bin/`). Run it from anywhere: it `cd`s to `$HOME` first, because qtile
passes its cwd to every app it spawns.

**Backend differences handled in the config:**

| Concern | X11 | Wayland |
|---|---|---|
| Compositor | picom | none (no effects available) |
| Keyboard layout | `setxkbmap latam` | `wl_input_rules` + `core.set_keymap()` |
| Screenshot (`mod+p`) | flameshot | `scripts/screenshot.sh` (grim/slurp/satty) |
| Recording | ffmpeg `x11grab` | wf-recorder |
| Outputs | `scripts/{check_monitors,external,builtin}.sh` (xrandr) | kanshi + `scripts/monitors.sh` (wlr-randr), `mod+o` to cycle |

**Wayland gotchas worth knowing** (all documented in-file):

- Connector names differ: xrandr says `HDMI-1`, Wayland says `HDMI-A-1`.
- qtile rejects output configs containing a *disabled* head, and kanshi aborts a
  profile whose test fails — so kanshi only detects, `scripts/monitors.sh`
  applies geometry via wlr-randr, with retries.
- rofi's Wayland backend segfaults under qtile 0.37, so `menus/*.sh` force it
  onto XWayland — scoped to the rofi call only, since `qtile cmd-obj` derives
  its IPC socket name from `WAYLAND_DISPLAY`.
- Anything invoked from a `lazy.function` runs *inside* qtile's event loop:
  never call a Wayland client or wait on a subprocess there (it deadlocks the
  whole session). See the header of `qtile/screen_recorder.py`.
- Ctrl+Alt+F1..F7 must be bound explicitly (`keys.py`) — Wayland does not give
  you VT switching for free.

---

## 4. Rofi

### Packages
```bash
sudo pacman -S rofi
```

### Fonts
See [12. Fonts](#12-fonts). Rofi asks for `monospace`, which `fontconfig/fonts.conf` resolves.

### Notes
- `mod+space` → app launcher (`~/.config/qtile/menus/appmenu.sh`)
- `mod+v` → mic control (`~/.config/qtile/menus/mic.sh`)
- `mod+i` → AI prompt (`~/.config/qtile/menus/ai.sh`)
- `mod+u` → theme switcher (`~/.config/qtile/menus/theme.sh`)
- `mod+w` → wallpaper picker (`~/.config/qtile/menus/wallpaper.sh`)
- All menus use `~/.config/rofi/menu.rasi`

---

## 5. Alacritty

```bash
sudo pacman -S alacritty
```

No extra dependencies. Config lives in `~/.config/alacritty/`.

---

## 6. Dunst

```bash
sudo pacman -S dunst
```

Font: `monospace`, resolved by `fontconfig/fonts.conf` (see [12. Fonts](#12-fonts)).

---

## 7. Fish

### Packages
```bash
sudo pacman -S fish
chsh -s /usr/bin/fish   # set as default shell
```

### Plugin manager
```bash
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
```

### Plugins
```bash
fisher install jorgebucaran/nvm.fish
```

### Node (used in config.fish)
```bash
nvm install v22.22.2
nvm use v22.22.2
```

### Other tools referenced in config.fish
```bash
# pnpm
curl -fsSL https://get.pnpm.io/install.sh | sh

# bun
curl -fsSL https://bun.sh/install | bash
```

---

## 8. Tmux

### Packages
```bash
sudo pacman -S tmux
```

### Config location
Tmux doesn't read from `~/.config/` — copy or symlink the config to the home directory:

```bash
ln -s ~/path/to/dotfiles/tmux/tmux.conf ~/.tmux.conf
```

### Plugin manager (tpm)
```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Start tmux and press `prefix + I` (Alt+Space, then Shift+i) to install plugins.

---

## 9. Neovim

### Packages
```bash
sudo pacman -S neovim git gcc make tree-sitter-cli fzf lazygit github-cli
```

Requires Neovim 0.12+ (built-in `vim.pack`).

### Config
`bin/install.sh` links `~/.config/nvim`. The first `nvim` launch installs plugins,
treesitter parsers and Mason tools.

- Plugins are pinned in `nvim-pack-lock.json`; update with `:lua vim.pack.update()`
- Colors come from `~/.config/themes/current/nvim.lua`
- GitHub PRs (octo) need `gh auth login`; Claude Code needs the `claude` CLI

---

## 10. PCManFM

```bash
sudo pacman -S pcmanfm
```

No extra config needed beyond what's in `~/.config/pcmanfm/`.

---

## 11. Picom

```bash
sudo pacman -S picom
```

Config uses:
- `backend = "glx"` — requires a working GPU driver
- `animations = true` — supported natively in picom v13+
- `corner-radius = 8` — native, no fork needed

---

## 12. Fonts

One font for everything, for every user on the machine, named once in `fontconfig/fonts.conf` (installed as `/etc/fonts/local.conf`). Details and how to change it: [`fontconfig/README.md`](fontconfig/README.md).

```bash
grep -v '^#' fontconfig/packages.txt | sudo pacman -S --needed -
sudo fontconfig/install-system.sh   # once per machine
fontconfig/adopt-system.sh          # once per user
```

---

## 13. Display manager (optional)

The config uses `ly`:

```bash
sudo pacman -S ly
sudo systemctl enable ly
```

Or use `startx` with an `~/.xinitrc` containing:

```bash
exec qtile start
```

---

## Installing (this account or another one)

`bin/install.sh` symlinks everything in this repo into `$HOME`. It is
idempotent — re-run it after a `git pull` and it is a no-op for anything
already linked. Anything already there that is not the right symlink is moved
to `<name>.bak-<timestamp>`, never deleted.

```bash
git clone https://github.com/Chriscaracach/dotfiles.git ~/prog/dotfiles
sh ~/prog/dotfiles/bin/install.sh --dry-run   # see what it would do
sh ~/prog/dotfiles/bin/install.sh
```

What it links: `alacritty dunst kanshi lazygit nvim pcmanfm picom qtile rofi
themes xdg-desktop-portal` into `~/.config/`, the fish files entry by entry,
plus `~/.tmux.conf`, `~/.xinitrc`, and `~/.local/bin/startw`.

Two files are **copied, not linked**, and only when absent — linking them would
push one user's state or identity into the repo:

- `fish_variables` — fish rewrites it constantly (universal variables, including
  the `__theme_active` the theme switcher pokes).
- `.gitconfig` — carries a name and email. Set your own after installing.

It also creates the per-user state the configs expect: the `themes/current`
symlink (defaults to nord), the dunst theme drop-in, `~/wallpapers`, and the
`qtile/current-wallpaper` symlink. Those last two are gitignored — they are
choices, not config.

---

## Second user on the same machine

Every package is system-wide, so a second account needs no `pacman` at all —
only its own clone. Each user needs a **separate clone**: `mod+u` and `mod+w`
persist their choice as symlinks written *inside* the config dirs, so a shared
read-only copy would break both switchers.

Note `/home/<user>` is mode `700`, so one account cannot read the other's clone
or wallpapers. Share the wallpapers through a system path instead — done once,
as root:

```bash
sudo mkdir -p /usr/local/share/wallpapers
sudo cp ~/wallpapers/* /usr/local/share/wallpapers/
sudo chmod 755 /usr/local/share/wallpapers
```

`install.sh` points `~/wallpapers` at that directory when it exists (and falls
back to creating an empty `~/wallpapers` when it does not). To go back to a
private set, replace the symlink with a real directory.

Then, **logged in as the other user**:

```bash
git clone https://github.com/Chriscaracach/dotfiles.git ~/prog/dotfiles
sh ~/prog/dotfiles/bin/install.sh
git config --global user.name  "..."   # .gitconfig was copied from mine
git config --global user.email "..."
chsh -s /usr/bin/fish                  # if not already
```

Log out to a TTY and run `startx` (X11, the default), or `startw` for Wayland.
`~/.local/bin` is put on `PATH` by
`fish/config.fish`; from another shell, use the full path or add it yourself.

Caveats:

- Only one session can hold the DRM master, so both users cannot be on the
  graphical session at once — switch VTs (Ctrl+Alt+F1..F7, bound in `keys.py`)
  and start `startx` (or `startw`) on a free one.
- `config.fish` runs `nvm use v22.22.2` on every interactive shell. Without the
  fisher plugins and that Node version installed (section 7), it prints a
  harmless error on each new shell.
- The other account needs the `video` group for `brightnessctl`.

---

## Themes

Themes live in `~/.config/themes/<name>/` — six color files each (qtile, alacritty, rofi, dunst, fish, tmux). The active theme is just a symlink, which the configs import from:

```bash
ln -s ~/.config/themes/nord ~/.config/themes/current
```

Switch from the rofi menu with `mod+u` (`qtile/menus/theme.sh`) — it flips the symlink and live-reloads everything. Dunst picks its colors up through the `dunst/dunstrc.d/99-theme.conf` drop-in symlink (already in the repo).

To add a theme: copy an existing theme folder, change the hex values, done.

---

## Quick full install (copy-paste)

```bash
sudo pacman -S \
  qtile python-pip \
  rofi alacritty dunst picom nitrogen \
  network-manager-applet pcmanfm arandr lxappearance \
  flameshot brightnessctl ffmpeg \
  pipewire-pulse gnome-disk-utility xorg-setxkbmap \
  fish tmux neovim git gcc make \
  ly
grep -v '^#' fontconfig/packages.txt | sudo pacman -S --needed -

# Fisher
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
fisher install jorgebucaran/nvm.fish
nvm install v22.22.2
```

---

## After restoring dotfiles

1. `sh ~/prog/dotfiles/bin/install.sh` — this does the symlinking, and creates
   the `themes/current` symlink and `~/wallpapers` for you
2. `chsh -s /usr/bin/fish`
3. Run `nvim` once to trigger plugin sync
4. Clone tpm, then `prefix + I` inside tmux
5. Pick a wallpaper with `mod+w`
6. `sudo systemctl enable --now NetworkManager`
7. Fonts: `sudo fontconfig/install-system.sh` (once per machine), then `fontconfig/adopt-system.sh` (once per user)
8. `startx` (X11, the default session). `startw` starts the Wayland session, which is
   kept for a future move but not in daily use yet

---

## Temporary workarounds

**`qtile/sni_chromium_fix.py`** — monkeypatch so Chromium/Electron tray icons
(Slack, Drata Agent, …) show up in the `StatusNotifier` widget. Qtile drops
these items because Chromium registers them at a non-standard D-Bus path
(`/org/chromium/StatusNotifierItem/1`) and doesn't implement introspection,
so qtile falls back to the wrong path and crashes fetching the icon.
Related upstream issue: https://github.com/qtile/qtile/issues/3418

Written against qtile 0.36.0. **Delete this file (and its import at the top
of `qtile/widgets.py`) once a qtile release shows Electron tray icons without
it** — after a qtile upgrade, comment out the import and check if Slack/Drata
icons still appear.

**xcffib shim at the top of `qtile/config.py`** — qtile 0.37.1 calls
`UnmapWindowUnchecked`, which python-xcffib 1.11 removed, so every window hide
fails on X11. The shim aliases it to `UnmapWindow`. X11 only.
Upstream bug: https://github.com/qtile/qtile/issues/6159 — delete the block
once a qtile release contains the fix.

<img width="300" height="220" alt="WhatsApp Image 2026-05-10 at 7 43 59 PM" src="https://github.com/user-attachments/assets/759fdb64-7360-4a67-aae7-4b95dd7e4d04" />

# Dotfiles

My personal Linux desktop configuration. Everything here is what I actually use day to day — nothing included just for show.

## What's inside

**Window manager — Qtile**
Python-based tiling WM with a modular config split across dedicated files for keybindings, layouts, widgets, and colors. Nine workspaces with Nerd Font icons, vim-style navigation (hjkl), and a floating layout layer on top. Autostart handles the compositor, notifications, network applet, and monitor detection.

**Terminal — Alacritty**
Minimal TOML config. Colors from the active theme, `monospace` at 10pt.

**Shell — Fish**
Managed with Fisher. NVM integration for Node version switching, pnpm and bun on PATH.

**Multiplexer — Tmux**
Alt+Space prefix, vim-style pane resizing. Minimal transparent status bar on top: a mode dot (red on prefix, yellow in copy mode), windows named after their directory, and the pane's cwd plus git branch on the right, divided from the panes by a thin rule. Theme files hold only a color palette (`@thm_*` options); the layout lives once in `tmux.conf`. Yanks reach the system clipboard over OSC 52, so no xclip/wl-copy. No plugins (tpm stays loaded).

**Editor — Neovim**
Minimal config from scratch on Neovim 0.12, built for reviewing agent changes. Built-in `vim.pack`, LSP completion, statusline and tabline; about a dozen plugins (diffview, gitsigns, octo, claudecode.nvim, fzf-lua, nvim-tree, treesitter, conform). LSP for TypeScript, Python, Lua and web via Mason. Follows the theme switcher live.

**Compositor — Picom**
Rounded corners, transparency, animations, and blur. Mostly for aesthetics.

**Launcher — Rofi**
Nord-themed, keyboard-driven. Replaces dmenu entirely.

**Notifications — Dunst**
Positioned top-right, themed to match the active palette.

**Theme switcher**
One rofi menu (`mod+u`) re-themes the whole desktop — Qtile, Alacritty, Rofi, Dunst, fish, tmux, and Neovim — by flipping a single symlink (`~/.config/themes/current`). Every app imports its colors from that path natively, so there's no config rewriting and nothing to drift. Ships with Nord, Gruvbox, and Material Deep Ocean; adding a theme is just a new folder with seven small color files.

**Keybinding cheatsheets**
`mod+F1`–`mod+F4` toggle on-screen cheatsheets for Qtile, tmux, Neovim, and rofi — press to show, press again to hide. Nothing is maintained by hand: `qtile/scripts/cheatsheet.py` reads the bindings live (Qtile from `keys.py`, tmux from the running server's `list-keys`, Neovim from a headless keymap dump, rofi from `-dump-config`), renders a PNG with Pillow using the active theme's colors, and displays it centered with feh, auto-fitting the layout to the screen. Switching themes re-skins the cheatsheets automatically. Requires `feh`.

## Installation

```bash
git clone https://github.com/Chriscaracach/dotfiles.git ~/prog/dotfiles
sh ~/prog/dotfiles/bin/install.sh --dry-run   # see what it would do
sh ~/prog/dotfiles/bin/install.sh
```

`bin/install.sh` symlinks each directory into `~/.config/` (plus `~/.tmux.conf`,
`~/.xinitrc`, and `~/.local/bin/startw`) and creates the per-user state the
configs expect — the `themes/current` symlink, the dunst theme drop-in, and
`~/wallpapers`. It is idempotent, so re-run it after a `git pull`; anything it
would overwrite is backed up rather than replaced. Pick the pieces you want by
hand instead if you'd rather not take the whole thing.

Fonts: one font for the whole desktop, named once in [`fontconfig/fonts.conf`](fontconfig/README.md); every app just asks for `monospace` or `Sans`. Packages: `fontconfig/packages.txt`.

See [SETUP.md](SETUP.md) for the full package list, and for setting this up on a
second account on the same machine.

## On open source

These configs are public because I've learned a lot from other people's dotfiles and it felt right to give back. Feel free to take whatever's useful. If you find a bug or have a suggestion, open an issue — I'm open to feedback.

This isn't meant to be a distribution or a one-size-fits-all setup. It's opinionated and built for how I work, but the modular structure makes it easy to swap out the parts you don't want.

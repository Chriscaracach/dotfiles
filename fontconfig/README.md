# Fonts

**One font for (almost) everything, named in exactly one place.**

`fonts.conf` (→ `~/.config/fontconfig/fonts.conf`) maps every generic family — `sans-serif`, `serif`, `monospace`, `system-ui` — to a single alias, `dotfiles-font`, which names the real font once. Apps never name a font; they ask for `monospace` or `Sans`.

```
sans-serif ┐
serif      ├─► dotfiles-font ─► <THE FONT> → Noto Color Emoji → Symbols Nerd Font
monospace  │
system-ui  ┘
```

The only other fonts you'll see:

| What | Font | Why |
|---|---|---|
| Emoji | Noto Color Emoji | Second in the chain, so colour emoji win over monochrome glyphs |
| Icons the font lacks | Symbols Nerd Font | Last in the chain — a plain (unpatched) font still gets icons |
| Scripts the font lacks (CJK, Arabic, …) | Noto | Stock fontconfig fallback |
| Pages/docs that name Arial, Times, Courier | Liberation | Stock metric aliases, keeps layouts intact |
| Websites' own web fonts | as designed | Untouched |

## Change the font

1. Install it (and swap the package in `packages.txt`).
2. Edit the first `<family>` under `dotfiles-font` in `fonts.conf`.
3. Apply:
   ```bash
   fc-cache -f
   qtile cmd-obj -o cmd -f restart      # a reload is not enough: qtile reads fontconfig only at startup
   dunstctl reload; touch ~/.config/alacritty/alacritty.toml
   ```
   GTK apps, browsers and everything else pick it up on next launch.

A plain (unpatched) font is fine: icons come from Symbols Nerd Font. If you use a Nerd-patched font instead, prefer its `Mono` variant so icons stay one cell wide in the terminal.

Current font: **Monaspace Neon** (`otf-monaspace`). It has no Greek or Cyrillic; those fall back to Noto.

## Who asks for what

Sizes stay in each app's config; only the family is central.

| App | Asks for | Size lives in |
|---|---|---|
| Alacritty | `monospace` | `alacritty/alacritty.toml` (`size`) |
| Qtile bar | `monospace` | `qtile/config.py` (`widget_defaults`), per-widget `fontsize` in `qtile/widgets.py` |
| Rofi | `monospace N` | `rofi/config.rasi`, `rofi/menu.rasi`, `qtile/menus/appmenu.sh` |
| Dunst | `monospace 10` | `dunst/dunstrc` |
| Cheatsheets (Pillow) | `fc-match monospace` → file path | `qtile/scripts/cheatsheet.py` |
| GTK 3/4 | `Sans 11` | `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini` |
| GNOME/portal apps | gsettings, see below | dconf |
| tmux, nvim | inherit the terminal | — |

Not managed here: Zed and Windsurf name the font directly in their own settings.

gsettings (dconf, not a file — run once on a new machine):

```bash
gsettings set org.gnome.desktop.interface font-name 'Sans 11'
gsettings set org.gnome.desktop.interface monospace-font-name 'Monospace 11'
gsettings set org.gnome.desktop.interface document-font-name 'Sans 11'
```

Rendering (antialias, hinting, subpixel) is also set in `fonts.conf`; `gtk-3.0/settings.ini` intentionally has no `gtk-xft-*` lines so GTK follows it.

## Packages

`packages.txt` is the full list:

```bash
grep -v '^#' fontconfig/packages.txt | sudo pacman -S --needed -
```

## Debugging

```bash
fc-match monospace                       # what a generic resolves to
fc-match -s sans-serif | head            # full fallback order
fc-match 'sans-serif:charset=1f600'      # who draws 😀 (should be Noto Color Emoji)
fc-match 'monospace:charset=f121'        # who draws a Nerd icon
fc-list ':charset=1f600' family          # every font that has a glyph
```

Test a `fonts.conf` change without touching the live one: put it in `/tmp/x/fontconfig/fonts.conf` and run `XDG_CONFIG_HOME=/tmp/x fc-match monospace` (or `pango-view` to render a sample).

#!/usr/bin/env python3
"""Toggleable, theme-synced keybinding cheatsheets.

Usage: cheatsheet.py {qtile|tmux|nvim|rofi} [render]

Bindings are read live (qtile: keys.py, tmux: the running server,
nvim: headless keymap dump, rofi: -dump-config), the image is rendered
with the active theme's colors, and shown with feh. Press the bound key
once to show, again to hide. The optional "render" argument only writes
the PNG and prints its path (for debugging).
"""

import os
import re
import signal
import subprocess
import sys
import types
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

QTILE_DIR = Path("~/.config/qtile").expanduser()
THEME_LINK = Path("~/.config/themes/current").expanduser()
RUNTIME_DIR = Path(os.environ.get("XDG_RUNTIME_DIR", "/tmp"))
CACHE_DIR = Path(os.environ.get("XDG_CACHE_HOME", "~/.cache")).expanduser() / "cheatsheets"

def font_file(pattern):
    """Resolve a fontconfig pattern to a file path (Pillow needs a path).
    The family comes from ~/.config/fontconfig/fonts.conf."""
    return subprocess.run(["fc-match", "-f", "%{file}", pattern],
                          capture_output=True, text=True, check=True).stdout


FONT = font_file("monospace")
FONT_BOLD = font_file("monospace:bold")

SHEETS = ("qtile", "tmux", "nvim", "rofi")

MOD_NAMES = {"mod4": "Super", "mod1": "Alt", "shift": "Shift", "control": "Ctrl"}
KEY_NAMES = {
    "Return": "Enter", "space": "Space", "Tab": "Tab", "Escape": "Esc",
    "PPage": "PageUp", "NPage": "PageDown", "DC": "Delete", "IC": "Insert",
    "BTab": "Shift + Tab", "BSpace": "Backspace",
}


# --------------------------------------------------------------------------
# Theme
# --------------------------------------------------------------------------

def theme_colors():
    # Same Nord fallback + exec-the-theme approach as qtile's colors.py
    colors = {
        "color_dark": "#2e3440", "color_light": "#88c0d0",
        "color_accent": "#81a1c1", "color_fg": "#eceff4",
        "color_bg": "#2e3440", "color_middark": "#3b4252",
        "color_red": "#bf616a", "color_green": "#a3be8c",
        "color_yellow": "#ebcb8b", "color_blue": "#81a1c1",
        "color_magenta": "#b48ead", "color_cyan": "#88c0d0",
    }
    theme_file = THEME_LINK / "qtile.py"
    if theme_file.exists():
        ns = {}
        exec(theme_file.read_text(), ns)
        colors.update({k: v for k, v in ns.items() if k.startswith("color_")})
    return colors


def theme_name():
    try:
        return THEME_LINK.resolve().name
    except OSError:
        return "default"


# --------------------------------------------------------------------------
# Qtile bindings
# --------------------------------------------------------------------------

def pretty_combo(modifiers, key):
    parts = [MOD_NAMES.get(m, m.capitalize()) for m in modifiers]
    key = KEY_NAMES.get(key, key)
    parts.append(key.upper() if len(key) == 1 and key.isalpha() else key)
    return " + ".join(parts)


def load_qtile_keys():
    sys.path.insert(0, str(QTILE_DIR))
    from keys import init_keys

    groups = [types.SimpleNamespace(name=str(i)) for i in range(1, 10)]
    return init_keys("mod4", "terminal", groups)


def qtile_category(key):
    commands = getattr(key, "commands", None) or []
    names = {getattr(c, "name", "") for c in commands}
    selectors = {s[0] for c in commands for s in (getattr(c, "selectors", None) or [])}
    if "group" in selectors or "togroup" in names:
        return "Groups"
    if "spawn" in names:
        return "Launch & Menus"
    if "layout" in selectors or "window" in selectors or "next_layout" in names:
        return "Windows & Layout"
    return "General"


def collapse_digit_runs(entries):
    """Fold (Super + 1, ..., Super + 9) rows into a single Super + 1…9 row."""
    by_pattern = {}
    collapsed = []
    for combo, desc in entries:
        m = re.match(r"^(.*?)(\d)$", combo)
        if m:
            prefix, digit = m.groups()
            pattern = (prefix, re.sub(r"\d", "N", desc))
            if pattern in by_pattern:
                row, first = by_pattern[pattern]
                row[0] = f"{prefix}{first}…{digit}"
                row[1] = pattern[1]
                continue
            row = [combo, desc]
            by_pattern[pattern] = (row, digit)
            collapsed.append(row)
        else:
            collapsed.append([combo, desc])
    return [tuple(row) for row in collapsed]


def qtile_sections():
    order = ["Launch & Menus", "Windows & Layout", "Groups", "General"]
    sections = {name: [] for name in order}
    for key in load_qtile_keys():
        desc = key.desc or " ".join(
            getattr(c, "name", "?") for c in (getattr(key, "commands", None) or [])
        )
        sections[qtile_category(key)].append((pretty_combo(key.modifiers, key.key), desc))

    return "Qtile", "Mod key: Super", [
        (n, collapse_digit_runs(sections[n])) for n in order if sections[n]
    ]


# --------------------------------------------------------------------------
# Tmux bindings
# --------------------------------------------------------------------------

TMUX_COMMAND_DESCS = [
    (r"^split-window -h$", "Split pane — side by side"),
    (r"^split-window -v$", "Split pane — stacked"),
    (r"^resize-pane -L", "Resize pane left"),
    (r"^resize-pane -D", "Resize pane down"),
    (r"^resize-pane -U", "Resize pane up"),
    (r"^resize-pane -R", "Resize pane right"),
    (r"^resize-pane -Z$", "Zoom / unzoom pane"),
    (r"^source-file", "Reload tmux config"),
    (r"^send-prefix$", "Send the prefix key to the app"),
    (r"^run-shell .*/tpm/bindings/install_plugins$", "Install tpm plugins"),
    (r"^run-shell .*/tpm/bindings/update_plugins$", "Update tpm plugins"),
    (r"^run-shell .*/tpm/bindings/clean_plugins$", "Uninstall unused tpm plugins"),
]


def tmux_key_name(key):
    if len(key) >= 3 and key[0] == key[-1] and key[0] in "'\"":
        key = key[1:-1]
    key = re.sub(r"^M-", "Alt + ", key)
    key = re.sub(r"^C-", "Ctrl + ", key)
    key = re.sub(r"^S-", "Shift + ", key)
    return KEY_NAMES.get(key, key)


def tmux(*args):
    result = subprocess.run(["tmux", *args], capture_output=True, text=True)
    if result.returncode != 0:  # no server yet: start one so the config is loaded
        subprocess.run(["tmux", "start-server"], capture_output=True)
        result = subprocess.run(["tmux", *args], capture_output=True, text=True)
    return result.stdout


def tmux_sections():
    notes = {}
    for line in tmux("list-keys", "-N", "-T", "prefix").splitlines():
        m = re.match(r"^\S+\s+(\S+)\s+(.+)$", line)
        if m:
            notes[m.group(1)] = m.group(2).strip()

    custom, defaults = [], []
    for line in tmux("list-keys", "-T", "prefix").splitlines():
        m = re.match(r"^bind-key\s+(?:-r\s+)?-T\s+prefix\s+(\S+)\s+(.+)$", line)
        if not m:
            continue
        key, command = m.groups()
        if len(key) > 1 and key.startswith("\\"):  # list-keys escapes #, $, ; ...
            key = key[1:]
        if key in notes:
            defaults.append((tmux_key_name(key), notes[key]))
        else:
            desc = next(
                (d for pat, d in TMUX_COMMAND_DESCS if re.match(pat, command)),
                command if len(command) <= 40 else command[:37] + "…",
            )
            custom.append((tmux_key_name(key), desc))

    prefix = tmux("show-options", "-gv", "prefix").strip()
    subtitle = f"Prefix: {tmux_key_name(prefix)}  —  press it, then the key"
    sections = [(name, collapse_digit_runs(entries)) for name, entries in
                [("Custom", custom), ("Defaults", defaults)] if entries]
    return "Tmux", subtitle, sections


# --------------------------------------------------------------------------
# Neovim bindings
# --------------------------------------------------------------------------

NVIM_MODES = [("n", "Normal"), ("v", "Visual"), ("i", "Insert"), ("t", "Terminal")]


def nvim_key_name(lhs, leader):
    if leader and lhs.startswith(leader) and len(lhs) > len(leader):
        lhs = "<LDR>" + lhs[len(leader):]
    lhs = lhs.replace(" ", "<SPC>")
    # Trailing space keeps chords readable: <C-W>d -> "Ctrl+W d"
    lhs = re.sub(r"<[Cc]-(.+?)>", r"Ctrl+\1 ", lhs)
    lhs = re.sub(r"<[AMam]-(.+?)>", r"Alt+\1 ", lhs)
    lhs = re.sub(r"<[Ss]-(.+?)>", r"Shift+\1 ", lhs)
    for src, dst in (("<CR>", "Enter"), ("<Esc>", "Esc"), ("<Tab>", "Tab"),
                     ("<BS>", "Backspace"), ("<Space>", "Space")):
        lhs = lhs.replace(src, dst)
    leader_disp = "Spc" if leader == " " else leader
    lhs = lhs.replace("<LDR>", f"{leader_disp} ").replace("<SPC>", " Space")
    return re.sub(r"\s+", " ", lhs).strip()


def nvim_keymap_dump(name, *nvim_args):
    """Lines of mode<TAB>lhs<TAB>desc (plus a LEADER line) from a headless nvim."""
    dump = CACHE_DIR / name
    dump.unlink(missing_ok=True)
    # Dump after a defer so mappings registered via vim.schedule are included
    lua = (
        "vim.defer_fn(function() local T=string.char(9); "
        'local out={"LEADER"..T..(vim.g.mapleader or "\\\\")}; '
        'for _,mode in ipairs({"n","v","i","t"}) do '
        "for _,k in ipairs(vim.api.nvim_get_keymap(mode)) do "
        'if k.desc and k.desc ~= "" and not k.lhs:find("<Plug>") then '
        "out[#out+1]=mode..T..k.lhs..T..k.desc end end end; "
        f'vim.fn.writefile(out, "{dump}"); vim.cmd("qa!") end, 500)'
    )
    subprocess.run(["nvim", *nvim_args, "--headless", "-c", f"lua {lua}"],
                   capture_output=True, timeout=30)
    return dump.read_text().splitlines() if dump.exists() else []


def nvim_sections():
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    # Hide nvim's built-in maps (the ones `nvim --clean` also has)
    builtin = set(nvim_keymap_dump("nvim-maps-builtin.txt", "--clean"))

    leader = " "
    by_mode = {mode: [] for mode, _ in NVIM_MODES}
    for line in nvim_keymap_dump("nvim-maps.txt"):
        parts = line.split("\t", 2)
        if parts[0] == "LEADER":
            leader = parts[1] if len(parts) > 1 else " "
            continue
        if line in builtin:
            continue
        if len(parts) != 3:
            continue
        mode, lhs, desc = parts
        if desc.startswith(":") or mode not in by_mode:  # builtin :help defaults
            continue
        desc = re.sub(r"vim\.lsp\.(?:buf\.)?((?:\w+\.)?\w+)\(\)",
                      lambda m: "LSP " + re.sub(r"[._]", " ", m.group(1)), desc)
        by_mode[mode].append((nvim_key_name(lhs, leader), desc))

    sections = [(label, sorted(set(by_mode[mode])))
                for mode, label in NVIM_MODES if by_mode[mode]]
    leader_disp = "Space" if leader == " " else leader
    return "Neovim", f"Leader: {leader_disp}", sections


# --------------------------------------------------------------------------
# Rofi bindings
# --------------------------------------------------------------------------

# Which rofi actions to show (values still come live from -dump-config)
ROFI_ACTIONS = [
    ("accept-entry", "Accept selection"),
    ("accept-custom", "Run typed text as-is"),
    ("cancel", "Close"),
    ("mode-next", "Next mode"),
    ("mode-previous", "Previous mode"),
    ("row-up", "Move up"),
    ("row-down", "Move down"),
    ("page-prev", "Page up"),
    ("page-next", "Page down"),
    ("row-first", "First entry"),
    ("row-last", "Last entry"),
    ("delete-entry", "Delete entry from history"),
    ("clear-line", "Clear input"),
    ("remove-word-back", "Delete word"),
    ("toggle-case-sensitivity", "Toggle case sensitivity"),
]

ROFI_KEY_TOKENS = {
    "Control": "Ctrl", "Return": "Enter", "Escape": "Esc", "space": "Space",
    "ISO_Left_Tab": "Shift+Tab", "KP_Enter": "Enter", "BackSpace": "Backspace",
    "Page_Up": "PgUp", "Page_Down": "PgDn", "grave": "` (backtick)",
    "bracketleft": "[", "bracketright": "]",
}


def rofi_binding_name(value):
    alts = []
    for alt in value.split(","):
        if alt.startswith(("dead_", "KP_")):  # skip dead-key/numpad variants
            continue
        pretty = "+".join(ROFI_KEY_TOKENS.get(t, t) for t in alt.split("+"))
        if pretty not in alts:
            alts.append(pretty)
    return " / ".join(alts[:3])


def rofi_sections():
    menus = []
    for key in load_qtile_keys():
        for c in getattr(key, "commands", None) or []:
            args = " ".join(str(a) for a in (getattr(c, "args", None) or ()))
            if getattr(c, "name", "") == "spawn" and "menus/" in args:
                menus.append((pretty_combo(key.modifiers, key.key), key.desc or args))
                break

    config = {}
    out = subprocess.run(["rofi", "-dump-config"], capture_output=True, text=True).stdout
    for line in out.splitlines():  # defaults are dumped as /* kb-…: "…"; */
        m = re.match(r'^\s*(?:/\*)?\s*(kb-[a-z-]+):\s*"([^"]*)"\s*;', line)
        if m:
            config[m.group(1)] = m.group(2)
    inside = [(rofi_binding_name(config[f"kb-{name}"]), desc)
              for name, desc in ROFI_ACTIONS if config.get(f"kb-{name}")]

    sections = [(name, entries) for name, entries in
                [("Menus", menus), ("Inside rofi", inside)] if entries]
    return "Rofi", "Launcher & menus", sections


# --------------------------------------------------------------------------
# Rendering
# --------------------------------------------------------------------------

PAD = 40
ROW_H = 32
HEADER_GAP = 18
COL_GAP = 56
KEY_DESC_GAP = 26
MAX_DESC = 48
BAR_H = 50  # qtile top bar (40) + its margins; sheets live in the space below
MAX_W_FRAC = 0.90  # of the screen width
MAX_H_FRAC = 0.86  # of the screen height below the bar


def render(title, subtitle, sections, colors, screen):
    font = ImageFont.truetype(FONT, 17)
    font_bold = ImageFont.truetype(FONT_BOLD, 17)
    font_header = ImageFont.truetype(FONT_BOLD, 20)
    font_title = ImageFont.truetype(FONT_BOLD, 30)
    font_small = ImageFont.truetype(FONT, 14)

    rows = []
    for name, entries in sections:
        rows.append(("header", name))
        for combo, desc in entries:
            if len(desc) > MAX_DESC:
                desc = desc[: MAX_DESC - 1] + "…"
            rows.append(("entry", combo, desc))
    if not rows:
        sys.exit("no bindings found")

    def row_height(row):
        return ROW_H + (HEADER_GAP if row[0] == "header" else 0)

    def flow(ncols):
        total_h = sum(row_height(r) for r in rows)
        col_target = total_h / ncols
        columns, current, current_h = [], [], 0
        for row in rows:
            if current and current_h + row_height(row) / 2 > col_target \
                    and len(columns) < ncols - 1:
                columns.append(current)
                current, current_h = [], 0
            current.append(row)
            current_h += row_height(row)
        columns.append(current)
        # A header as the last row of a column belongs at the top of the next
        for i in range(len(columns) - 1):
            if columns[i] and columns[i][-1][0] == "header":
                columns[i + 1].insert(0, columns[i].pop())
        return columns

    measurer = ImageDraw.Draw(Image.new("RGB", (1, 1)))

    def width(text, f):
        return measurer.textlength(text, font=f)

    title_block = 84

    def measure(columns):
        col_dims = []
        for col in columns:
            key_w = max([width(r[1], font_bold) for r in col if r[0] == "entry"],
                        default=0)
            desc_w = max(
                [width(r[2], font) for r in col if r[0] == "entry"]
                + [width(r[1], font_header) for r in col if r[0] == "header"],
                default=0,
            )
            height = sum(row_height(r) for r in col)
            col_dims.append((key_w, desc_w, height))
        img_w = int(PAD * 2 + sum(k + KEY_DESC_GAP + d for k, d, _ in col_dims)
                    + COL_GAP * (len(columns) - 1))
        img_h = int(PAD * 2 + title_block + max(h for _, _, h in col_dims))
        return col_dims, img_w, img_h

    # Try 1-4 columns and keep the layout that fits the usable screen area
    # with the least shrinking (scale > 1 means it fits at full size)
    sw, usable_h = screen
    best = None
    for ncols in range(1, 5):
        columns = flow(ncols)
        col_dims, img_w, img_h = measure(columns)
        scale = min(MAX_W_FRAC * sw / img_w, MAX_H_FRAC * usable_h / img_h)
        if best is None or scale > best[0]:
            best = (scale, columns, col_dims, img_w, img_h)
    _, columns, col_dims, img_w, img_h = best

    img = Image.new("RGB", (img_w, img_h), colors["color_bg"])
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, img_w - 1, img_h - 1], outline=colors["color_middark"], width=2)

    draw.text((PAD, PAD - 6), title, font=font_title, fill=colors["color_fg"])
    draw.rectangle([PAD, PAD + 36, PAD + 64, PAD + 40], fill=colors["color_accent"])
    draw.text(
        (img_w - PAD - width(subtitle, font_small), PAD + 6),
        subtitle, font=font_small, fill=colors["color_accent"],
    )
    footer = f"theme: {theme_name()}"
    draw.text(
        (img_w - PAD - width(footer, font_small), img_h - PAD + 10),
        footer, font=font_small, fill=colors["color_middark"],
    )

    x = PAD
    for col, (key_w, desc_w, _) in zip(columns, col_dims):
        y = PAD + title_block
        for row in col:
            if row[0] == "header":
                y += HEADER_GAP
                draw.text((x, y), row[1], font=font_header, fill=colors["color_yellow"])
                draw.line(
                    [x, y + ROW_H - 6, x + key_w + KEY_DESC_GAP + desc_w, y + ROW_H - 6],
                    fill=colors["color_middark"], width=1,
                )
            else:
                draw.text((x, y + 2), row[1], font=font_bold, fill=colors["color_cyan"])
                draw.text((x + key_w + KEY_DESC_GAP, y + 2), row[2], font=font,
                          fill=colors["color_fg"])
            y += ROW_H
        x += key_w + KEY_DESC_GAP + desc_w + COL_GAP

    return img


# --------------------------------------------------------------------------
# Show / hide
# --------------------------------------------------------------------------

SECTION_BUILDERS = {
    "qtile": qtile_sections,
    "tmux": tmux_sections,
    "nvim": nvim_sections,
    "rofi": rofi_sections,
}


def screen_geometry():
    out = subprocess.run(["xrandr", "--current"], capture_output=True, text=True).stdout
    m = re.search(r" connected primary (\d+)x(\d+)\+(\d+)\+(\d+)", out) or re.search(
        r" connected.*? (\d+)x(\d+)\+(\d+)\+(\d+)", out
    )
    return tuple(map(int, m.groups())) if m else (1920, 1080, 0, 0)


def pid_file(name):
    return RUNTIME_DIR / f"cheatsheet-{name}.pid"


def visible_pid(name):
    f = pid_file(name)
    if f.exists():
        pid = int(f.read_text())
        if Path(f"/proc/{pid}").exists():
            return pid
        f.unlink()
    return None


def hide(name):
    pid = visible_pid(name)
    if pid:
        os.kill(pid, signal.SIGTERM)
        pid_file(name).unlink(missing_ok=True)
    return pid is not None


def build(name):
    title, subtitle, sections = SECTION_BUILDERS[name]()
    sw, sh, sx, sy = screen_geometry()
    usable_h = sh - BAR_H
    img = render(title, subtitle, sections, theme_colors(), (sw, usable_h))

    scale = min(1.0, MAX_W_FRAC * sw / img.width, MAX_H_FRAC * usable_h / img.height)
    if scale < 1:
        img = img.resize((int(img.width * scale), int(img.height * scale)),
                         Image.LANCZOS)

    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    png = CACHE_DIR / f"{name}.png"
    img.save(png)
    return png, (sw, sh, sx, sy)


def show(name):
    png, (sw, sh, sx, sy) = build(name)
    with Image.open(png) as img:
        x = sx + (sw - img.width) // 2
        y = sy + BAR_H + (sh - BAR_H - img.height) // 2
    proc = subprocess.Popen(
        ["feh", "--borderless", "--class", "cheatsheet",
         "--geometry", f"+{x}+{y}", str(png)]
    )
    pid_file(name).write_text(str(proc.pid))


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in SHEETS:
        sys.exit(f"usage: {sys.argv[0]} {{{'|'.join(SHEETS)}}} [render]")
    name = sys.argv[1]

    if len(sys.argv) > 2 and sys.argv[2] == "render":
        png, _ = build(name)
        print(png)
        return

    if not hide(name):
        for other in SHEETS:  # never show two sheets at once
            hide(other)
        show(name)


if __name__ == "__main__":
    main()

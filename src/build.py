#!/usr/bin/python3 -I
"""Packs this PC's Bedrock desktop into dist/: install.sh and two archives. Run again after changing something here.
Only what's named below goes in: no browser data, logins, tokens or histories.
build.py --public OWNER/REPO TAG   for anyone to see: into dist-public/ instead, without the wallpapers (other people's
pictures: install.sh gets the ones in Monolith's public collection from there), the weather's place, the list of other apps, and this PC's paths inside the programs."""
import hashlib, json, os, re, shutil, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); H = os.path.expanduser('~'); WALLS = ('apolloKapa/wallpapers', '1444e3c2e6f2ba701d019354c2bcc61035d9ff3e', '3840x2160-minimal-monochrome-desktop-wallpapers-v0-9orn3xt37xje1.jpg')   # the collection, its commit, the one to start with
PUBLIC = sys.argv[2:4] if sys.argv[1:2] == ['--public'] else None
if len(sys.argv) > 1 and not (PUBLIC and len(PUBLIC) == 2): sys.exit(__doc__)
DIST = HERE + ('/dist-public' if PUBLIC else '/dist'); PAY = DIST + '/payload'

# whole folders, put in place as one
UNITS = '''.local/share/monolith .local/share/theme-live .local/share/rofi-glass .local/share/cmatrix-theme .local/share/lavat-theme
.local/share/bedrock-translucent .local/share/icons/YAMIS .local/share/icons/Bibata-Modern-Ice .local/share/fonts/monolith
.local/share/fonts/google-sans-flex-ui .local/share/wallpaper-carousel .local/share/polkit-prompt .local/share/live-wallpaper
.local/share/nebula-shell .local/share/nebula-desk .local/share/nebula-lock .local/share/nebula-greeter .local/share/nebula-arrive .local/share/nebula-game .local/share/logout-animation'''.split()
# single files, and folders whose files are put in one by one beside what's there
FILES = '''.local/bin/bedrock .local/bin/monolith-bar .local/bin/strata .local/bin/fetch .local/bin/start-bedrock
.local/bin/bedrock-refresh-guard .local/bin/bedrock-next-window .local/bin/rofi-launcher .local/bin/theme-live .local/bin/theme-live-portal
.local/bin/bedrock-launcher .local/bin/bedrock-wallpaper .local/bin/bedrock-wallpaper-picker .local/bin/bedrock-bluetooth .local/bin/bedrock-polkit
.local/bin/bedrock-screenshot .local/bin/bedrock-close-and-quit .local/bin/no-notifications .local/bin/wallpaper-colours .local/bin/live-wallpaper
.local/bin/kitty .local/bin/kitten .local/bin/cmatrix .local/bin/lavat .local/bin/arch-spin-recolor
.local/bin/nebula-shell .local/bin/nebula-desk .local/bin/nebula-lock .local/bin/nebula-look .local/bin/nebula-power .local/bin/nebula-game .local/bin/bedrock-logout .local/bin/bedrock-pointer-screen .local/bin/wallpaper-fit
.local/share/icons/default/index.theme .local/share/icons/hicolor/scalable/apps/strata.svg
.local/share/applications/monolith-appimages.desktop .local/share/applications/monolith-phone.desktop .local/share/applications/monolith-settings.desktop
.local/share/applications/monolith-theme.desktop .local/share/applications/strata.desktop
.local/share/dbus-1/services .local/share/xdg-desktop-portal/portals
.config/bedrock/config.toml .config/bedrock/animations.toml .config/bedrock/monolith.toml .config/nebula-shell/visuals.json
.config/monolith/app-picks .config/monolith/settings.json .config/monolith/next.json .config/monolith/fastfetch
.config/kitty .config/rofi .config/cava .config/btop .config/fastfetch .config/fetch .config/zsh/greeting.zsh .config/gtk-3.0/settings.ini .config/gtk-4.0/settings.ini
.config/qt5ct .config/qt6ct .config/strata/settings.json .config/xdg-desktop-portal/bedrock-portals.conf .config/xdg-desktop-portal-wlr/Bedrock
.config/systemd/user/theme-live.service .config/systemd/user/theme-live.path .config/systemd/user/theme-live-portal.service .config/systemd/user/bedrock-refresh-guard.service
.config/systemd/user/nebula-greeter-look.path .config/systemd/user/nebula-greeter-look.service
.config/environment.d/60-monolith-path.conf .config/starship.toml .config/xdg-terminals.list .zshrc
.local/state/monolith/shell-palette.json .local/state/monolith/next-palette.json .local/state/monolith/next-palette.from .local/state/monolith/version
.local/state/monolith/desktop .local/state/monolith/app-defaults .local/state/monolith/icons-set .local/state/monolith/kitty_fastfetch.done'''.split()
ROOT = ['/usr/local/bin/monolith-start-bedrock', '/usr/share/wayland-sessions/bedrock.desktop', '/etc/pam.d/monolith']
SKIP = re.compile(r'(^|/)__pycache__(/|$)|bedrock-translucent/source-|\.before-|/before-|\.bak|~$|\.part$|/instruction for theme\.txt$|\.before\.')

def copy(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copy2(src, dst, follow_symlinks=False)

def tree(rel):
    src = f'{H}/{rel}'
    if not os.path.isdir(src): copy(src, f'{PAY}/home/{rel}'); return
    for d, dirs, files in os.walk(src):
        for n in files + [x for x in dirs if os.path.islink(f'{d}/{x}')]:
            r = os.path.relpath(f'{d}/{n}', H)
            if not SKIP.search(r): copy(f'{H}/{r}', f'{PAY}/home/{r}')

def edit(rel, change):
    p = f'{PAY}/home/{rel}'; s = open(p).read(); n = change(s)
    if n == s: sys.exit(f'{rel}: nothing to change, look at build.py')
    open(p, 'w').write(n)

def as_json(change):
    def run(s): d = json.loads(s); change(d); return json.dumps(d, indent=2, ensure_ascii=False) + '\n'
    return run

shutil.rmtree(DIST, ignore_errors=True); os.makedirs(PAY)
for x in UNITS + FILES: tree(x)
os.symlink('../share/monolith/bin/monolith', PAY + '/home/.local/bin/monolith')
for x in ROOT: copy(x, PAY + '/root' + x)

# this PC's own: its screens, graphics cards, tray icons and launch counts
def old(d): d['general']['avatarPath'] = ''; d['display']['monitors'] = {}   # (it had the laptop's own screen, eDP-1, switched off)
def new(d):
    for w in d['widgets']['items']: w['screen'] = ''   # (the first screen, whatever it's called)
    d['dock'].pop('hiddenScreens', None); d['bar'].pop('hiddenScreens', None); d['bar']['tray']['apps']['known'] = {}; d['launches'] = {}; d.pop('gaming', None); d.pop('menus', None)
    if PUBLIC: d.pop('weather', None); d['wallpaper'].update(liveEach={}, favourites=[], tab='pictures', path=f'{H}/Pictures/Wallpapers/{WALLS[2]}')
edit('.config/monolith/settings.json', as_json(old)); edit('.config/monolith/next.json', as_json(new))
edit('.config/strata/settings.json', as_json(lambda d: [d.pop(k, None) for k in ('data_dir', 'installs', 'data_dir_at')]))
# (with one screen the planet would stand on the clock; the bars have their place under it)
if PUBLIC: edit('.config/nebula-shell/visuals.json', as_json(lambda d: d['desk'].update(style='bars', clock='', bars='', clockOn=True, barsOn=True, hours24=True, planetY=.5, reach=1)))
# (the wallpaper bedrock-wallpaper shows at login)
if PUBLIC: open(PAY + '/home/.config/bedrock/wallpaper', 'w').write(f'{H}/Pictures/Wallpapers/{WALLS[2]}\n')
else: copy(H + '/.config/bedrock/wallpaper', PAY + '/home/.config/bedrock/wallpaper')
edit('.config/fetch/config', lambda s: re.sub(r'(?m)^# \(names only.*\n(custom_GPU.*\n)+', 'gpu\n', s))
edit('.config/bedrock/config.toml', lambda s: s.rstrip('\n') + '\n\n[input.touchpad]   # (added for the laptop; Settings -> Input wins over this)\ntap = true\n')
if PUBLIC: edit('.config/bedrock/config.toml', lambda s: re.sub(r'(?m)^"Super\+[CV]" = .*\n', '', s))   # (keys for this PC's own apps, Claude and Obsidian)
def keys(s):
    """the keys as the README has them, whatever they are on this PC; the brightness keys work on laptops; Super+V would only open Monolith's sidebar"""
    s = re.sub(r'(?m)^"[^"\n]+" = "spawn [^"\n]*/nebula-shell".*\n|^"(Super\+N|XF86MonBrightness(Up|Down))" = .*\n', '', s)
    return s.replace('[keybinds]\n', f'[keybinds]\n"Super+N" = "spawn {H}/.local/bin/nebula-shell"   # Nebula Shell, again to close it\n"Super+V" = "none"\n', 1).replace('monolith start (or Super+H)', 'monolith start')
if PUBLIC: edit('.config/bedrock/config.toml', keys)
# (where Debian and Ubuntu keep these)
edit('.local/bin/bedrock-polkit', lambda s: s.replace('exec "${POLKIT_FALLBACK:-/usr/lib/hyprpolkitagent/hyprpolkitagent}"', 'for a in /usr/lib/hyprpolkitagent/hyprpolkitagent /usr/libexec/hyprpolkitagent; do [ -x "$a" ] && exec "$a"; done'))
edit('.local/bin/bedrock-screenshot', lambda s: s.replace('edit: opens in Satty first', 'edit: opens in Satty (or Swappy) first').replace('    satty --filename', '    command -v satty >/dev/null || { swappy -f "$tmp" -o "$out"; exit; }\n    satty --filename'))
edit('.zshrc', lambda s: re.sub(r'/usr/share/zsh/plugins/(zsh-[a-z-]+)/', r'$zsh_plugins/\1/', s).replace('# --- Zsh Autosuggestions ---\n', '# (Arch, else Debian and Ubuntu)\nzsh_plugins=/usr/share/zsh/plugins; [[ -d $zsh_plugins/zsh-autosuggestions ]] || zsh_plugins=/usr/share\n\n# --- Zsh Autosuggestions ---\n', 1))
# (a new account has no Pictures folder of its own yet, or one by another name: install.sh puts the wallpapers in ~/Pictures)
edit('.local/bin/bedrock-wallpaper-picker', lambda s: re.sub(r'(?m)^(dir=.*/Wallpapers"\n)', r'\1[ -d "$dir" ] || dir="$HOME/Pictures/Wallpapers"\n', s))
edit('.config/kitty/user.conf', lambda s: s.rstrip('\n') + '\n\n# zsh here, whatever the login shell is (added by bedrock-dotfiles)\nshell /usr/bin/zsh\n')
for v in ('3.0', '4.0'): edit(f'.config/gtk-{v}/settings.ini', lambda s: re.sub(r'(?m)^gtk-modules=.*\n', '', s).replace('breeze_cursors', 'Bibata-Modern-Ice').replace('gtk-xft-dpi=122880', 'gtk-xft-dpi=98304'))   # (Plasma's 125% text)
# the session's settings, for Bedrock alone: in environment.d they'd reach the laptop's other desktops too
copy(H + '/.config/environment.d/50-session.conf', PAY + '/home/.config/bedrock/session.env')
edit('.config/bedrock/session.env', lambda s: re.sub(r'(?m)^# Read by.*', '# Read by ~/.local/bin/start-bedrock, so only Bedrock gets them.', s))
edit('.local/bin/start-bedrock', lambda s: s.replace('if [ "${BEDROCK_LOGIN_REENTRY', '# (added by bedrock-dotfiles: the cursor, Qt look and editor)\n[ -r "$HOME/.config/bedrock/session.env" ] && { set -a; . "$HOME/.config/bedrock/session.env"; set +a; }\nif [ "${BEDROCK_LOGIN_REENTRY', 1))
copy(H + '/.config/mimeapps.list', PAY + '/mimeapps.list')
if PUBLIC:   # only the apps install.sh brings
    keep = re.compile(r'(?i)^\[|=[^;]*(librewolf|strata|mousepad|loupe|mpv|zathura|file-?roller|nvim|kitty)[^;]*\.desktop;?$')
    s = open(PAY + '/mimeapps.list').read(); open(PAY + '/mimeapps.list', 'w').write(''.join(x + '\n' for x in s.splitlines() if keep.search(x)))

prof = [d for d in (f'{H}/.config/librewolf/librewolf/{x}' for x in os.listdir(H + '/.config/librewolf/librewolf')) if os.path.exists(d + '/chrome/monolith-colours.css')]
if len(prof) != 1: sys.exit(f'LibreWolf: {len(prof)} profiles with the theme, expected 1')
for f in ('user.js', 'chrome/userChrome.css', 'chrome/userContent.css', 'chrome/monolith-colours.css', 'chrome/monolith-pages.css'): copy(f'{prof[0]}/{f}', f'{PAY}/librewolf/{f}')

# paths with this PC's home folder in them: filled in on the other computer
marked = []
for d, _, files in os.walk(PAY):
    for n in files:
        p = f'{d}/{n}'
        if os.path.islink(p): continue
        b = open(p, 'rb').read()
        if b[:4] == b'\x7fELF' and PUBLIC:   # where they were built, kept for error messages only: as long as before, so nothing moves
            me = H.encode(); n = re.sub(re.escape(me) + rb'/\.config/Claude/scratch-workspaces/[0-9a-f-]{36}/[0-9a-f-]{36}/scratch-[0-9a-f-]+/', lambda m: me + b'/' + b'_' * (len(m[0]) - len(me) - 2) + b'/', b)
            n = n.replace(me, (b'/home/' + b'user' * 9)[:len(me)]); assert len(n) == len(b)
            if n != b: open(p, 'wb').write(n)
        if b[:4] == b'\x7fELF' or b'\0' in b[:4096]: continue
        if H.encode() in b:
            open(p, 'wb').write(b.replace(H.encode(), b'@HOME@')); marked.append(os.path.relpath(p, PAY))
open(PAY + '/homepaths.txt', 'w').write('\n'.join(marked) + '\n'); open(PAY + '/units.txt', 'w').write('\n'.join(UNITS) + '\n')
shutil.copy2(HERE + '/setup.py', PAY)

left = subprocess.run(['grep', '-rIlE', r'(ghp_|github_pat_|sk-[A-Za-z0-9_-]{20}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|xox[bp]-)', PAY], capture_output=True, text=True).stdout
if left: sys.exit('looks private, not packing:\n' + left)
if PUBLIC:
    who = [H, os.path.basename(H), 'scratch-workspaces', *(subprocess.run(['git', 'config', '--global', k], capture_output=True, text=True).stdout.strip() for k in ('user.name', 'user.email'))]
    left = subprocess.run(['grep', '-rlwaF', *(a for w in who if w for a in ('-e', w)), PAY], capture_output=True, text=True).stdout
    left += subprocess.run(['grep', '-rIlE', '"(latitude|longitude)": *-?[0-9]', PAY], capture_output=True, text=True).stdout
    if left: sys.exit('names this PC or its user, not packing:\n' + left)

subprocess.run(['tar', '--zstd', '--owner=0', '--group=0', '--numeric-owner', '-cf', DIST + '/bedrock-dotfiles.tar.zst', '-C', PAY, '.'], check=True, env={**os.environ, 'ZSTD_CLEVEL': '10', 'ZSTD_NBTHREADS': '4'})
walls = [] if PUBLIC else sorted(x for x in os.listdir(H + '/Pictures/Wallpapers') if not x.startswith('.'))
if walls: subprocess.run(['tar', '--owner=0', '--group=0', '--numeric-owner', '-cf', DIST + '/wallpapers.tar', '-C', H + '/Pictures/Wallpapers', '--', *walls], check=True)
# the installers: one text, the parts for Arch and for Ubuntu marked in it
if PUBLIC: [shutil.copy2(f'{HERE}/{x}', DIST) for x in ('ubuntu-extras.tar.zst', 'ubuntu-arm.tar.zst')]   # (made by ubuntu-extras.sh)
def cut(s, mark): return re.sub(rf'(?ms)^ *#<{mark}\n.*?^ *#{mark}>\n', '', s)
APT = 'sudo apt update && sudo apt upgrade'
for name, others, update, extra in (('install.sh', ('ubuntu', 'arm'), 'sudo pacman -Syu', ''), ('install-ubuntu.sh', ('arch', 'arm'), APT, 'ubuntu-extras.tar.zst'), ('install-ubuntu-arm.sh', ('arch', 'intel'), APT, 'ubuntu-arm.tar.zst'))[:3 if PUBLIC else 1]:
    s = open(HERE + '/install.sh').read()
    for x in others: s = cut(s, x)
    s = s.replace('@UPDATE@', update).replace('@UBUNTU@', extra)
    if PUBLIC:
        s = s.replace('@BASE@', 'https://github.com/{}/releases/download/{}'.format(*PUBLIC)).replace('curl -fsSL URL/', f'curl -fsSL https://raw.githubusercontent.com/{PUBLIC[0]}/main/')
        s = cut(s, 'walls')
        for mark, x in zip(('@WALLS_REPO@', '@WALLS_COMMIT@', '@WALLS_FIRST@'), WALLS): s = s.replace(mark, x)
    else: s = cut(s, 'public')
    s = re.sub(r'(?m)^ *#(<(walls|public|arch|ubuntu|intel|arm)|(walls|public|arch|ubuntu|intel|arm)>)\n', '', s)
    for mark, f in (('@SHA_MAIN@', 'bedrock-dotfiles.tar.zst'), ('@SHA_WALLS@', 'wallpapers.tar'), ('@SHA_UBUNTU@', extra)):
        if mark not in s: continue
        with open(f'{DIST}/{f}', 'rb') as fh: s = s.replace(mark, hashlib.file_digest(fh, 'sha256').hexdigest())
        s = s.replace(mark.replace('SHA', 'SIZE'), f'{os.path.getsize(f"{DIST}/{f}") / 1e6:.0f} MB')
    left = re.findall(r'@[A-Z]+_?[A-Z]+@', s)
    if left: sys.exit(f'{name}: not filled in: {left}')
    open(f'{DIST}/{name}', 'w').write(s); os.chmod(f'{DIST}/{name}', 0o755)
shutil.rmtree(PAY)
for f in sorted(os.listdir(DIST)): print(f'{os.path.getsize(f"{DIST}/{f}") / 1e6:8.1f} MB  {f}')

#!/usr/bin/python3 -I
"""Puts the unpacked dotfiles in place (setup.py PAYLOAD), or takes them out again (setup.py --undo).
Nothing of yours is deleted: what was there first is kept in ~/.local/share/bedrock-dotfiles/original."""
import configparser, glob, json, os, re, shutil, struct, subprocess, sys, time
H = os.path.expanduser('~'); STATE = H + '/.local/share/bedrock-dotfiles'; ORIG = STATE + '/original'; NEW = STATE + '/created.txt'
SERVICES = ['theme-live.path', 'theme-live.service', 'theme-live-portal.service', 'bedrock-refresh-guard.service', 'nebula-greeter-look.path', 'nebula-greeter-look.service']; NOW = time.strftime('%Y%m%d-%H%M%S')
PREFS = ('toolkit.legacyUserProfileCustomizations.stylesheets', 'browser.tabs.allow_transparent_browser')

def say(s): print('  ' + s, flush=True)
def run(*a): return subprocess.run(a, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0 if shutil.which(a[0]) else False
def created(): return open(NEW).read().splitlines() if os.path.exists(NEW) else []
def drop(p):
    if os.path.isdir(p) and not os.path.islink(p): shutil.rmtree(p)
    else: os.unlink(p)
def move(a, b): os.makedirs(os.path.dirname(b), exist_ok=True); shutil.move(a, b)
def same(a, b):
    try: return os.path.isfile(b) and not os.path.islink(b) and open(a, 'rb').read() == open(b, 'rb').read()
    except OSError: return False

def aside(rel, src=None):
    """what's there now, out of the way: the first time to original/, later (your own changes since) to before-DATE/"""
    dst = f'{H}/{rel}'
    if not os.path.lexists(dst):
        if rel not in created():
            with open(NEW, 'a') as f: f.write(rel + '\n')
    elif rel in created() or os.path.lexists(f'{ORIG}/{rel}'):
        if src and same(src, dst): return
        if os.path.isdir(dst) and not os.path.islink(dst): shutil.rmtree(dst)   # (a whole folder of ours)
        else: move(dst, f'{STATE}/before-{NOW}/{rel}')
    else: move(dst, f'{ORIG}/{rel}')

def place(src, rel):
    aside(rel, src); dst = f'{H}/{rel}'; os.makedirs(os.path.dirname(dst), exist_ok=True)
    if os.path.islink(src):
        if os.path.lexists(dst): os.unlink(dst)
        os.symlink(os.readlink(src), dst)
    elif os.path.isdir(src): shutil.copytree(src, dst, symlinks=True)
    else:
        shutil.copy2(src, dst + '.new'); os.replace(dst + '.new', dst)   # (a running program keeps its old file)

def write(rel, text):
    aside(rel); os.makedirs(os.path.dirname(f'{H}/{rel}'), exist_ok=True); open(f'{H}/{rel}', 'w').write(text)

def screen():
    """the laptop's own screen (else the first one on): name, width, height, dots per inch"""
    found = []
    for d in sorted(glob.glob('/sys/class/drm/card*-*')):
        try:
            if open(d + '/status').read().strip() != 'connected': continue
            w, h = map(int, re.match(r'(\d+)x(\d+)', open(d + '/modes').readline()).groups())
            e = open(d + '/edid', 'rb').read(); cm = e[21] if len(e) > 22 else 0
            found.append((os.path.basename(d).split('-', 1)[1], w, h, w / (cm / 2.54) if cm else 0))
        except (OSError, AttributeError): pass
    found.sort(key=lambda s: not s[0].startswith(('eDP', 'LVDS', 'DSI')))
    return found[0] if found else None

def fit():
    s = screen()
    if not s: say('Screen: none found, sizes left as on the PC'); return
    name, w, h, dpi = s
    scale = next(k for top, k in ((170, 1), (200, 1.25), (235, 1.5), (270, 1.75), (9e9, 2)) if dpi < top)
    if scale != 1 and not os.path.exists(H + '/.config/bedrock/outputs.toml'):
        write('.config/bedrock/outputs.toml', f"# The screens as set in Monolith's Settings → Displays. (This first size: bedrock-dotfiles, from the screen's {dpi:.0f} dpi.)\n\n[{name}]\nenabled = true\nscale = {scale}\n")
    p = H + '/.config/bedrock/config.toml'; t = open(p).read()
    # (the PC's 2091x1219 on 2560x1440, as much of this one)
    open(p, 'w').write(re.sub(r'(?m)^window_size = \[\d+, \d+\]', f'window_size = [{round(w / scale * .817)}, {round(h / scale * .8465)}]', t))
    say(f'Screen: {name}, {w}x{h} at {scale:g}x')

def mime(src):
    """the PC's default apps, where the app is here; yours stay for the rest"""
    data = [H + '/.local/share', H + '/.local/share/flatpak/exports/share', '/var/lib/flatpak/exports/share', '/usr/local/share', '/usr/share']
    here = lambda a: any(os.path.exists(f'{d}/applications/{a}') for d in data)
    def read(p):
        c = configparser.RawConfigParser(strict=False, delimiters=('=',)); c.optionxform = str
        if os.path.exists(p): c.read(p)
        return c
    c, new = read(H + '/.config/mimeapps.list'), read(src)
    if not c.has_section('Default Applications'): c.add_section('Default Applications')
    for k, v in new.items('Default Applications'):
        apps = [a for a in v.split(';') if a and here(a)]
        if apps: c.set('Default Applications', k, ';'.join(apps) + (';' if len(apps) > 1 else ''))
    write('.config/mimeapps.list', ''.join(f'[{s}]\n' + ''.join(f'{k}={v}\n' for k, v in c.items(s)) + '\n' for s in c.sections()))

def lw_profile():
    """the profile LibreWolf opens"""
    for root in (H + '/.librewolf', (os.environ.get('XDG_CONFIG_HOME') or H + '/.config') + '/librewolf/librewolf'):
        c = configparser.RawConfigParser(strict=False)
        try: c.read(root + '/profiles.ini')
        except configparser.Error: continue
        picks = [c[s]['Default'] for s in c.sections() if s.startswith('Install') and 'Default' in c[s]]
        profs = [c[s] for s in c.sections() if s.startswith('Profile') and 'Path' in c[s]]
        picks += [p['Path'] for p in sorted(profs, key=lambda p: p.get('Default') != '1')]
        for p in picks:
            p = p if p.startswith('/') else f'{root}/{p}'
            if os.path.isdir(p): return p

def librewolf(src):
    if not shutil.which('librewolf'): say('LibreWolf: not installed, so not themed'); return
    p = lw_profile()
    if not p:   # (never opened: once without a window, so it makes its profile)
        b = subprocess.Popen(['librewolf', '--headless', 'about:blank'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        end = time.time() + 45
        while time.time() < end and not ((p := lw_profile()) and os.path.exists(p + '/prefs.js')): time.sleep(.5)
        time.sleep(1); b.terminate()
        try: b.wait(15)
        except subprocess.TimeoutExpired: b.kill()
        p = lw_profile()
    if not p: say('LibreWolf: no profile yet. Open it once, close it, and run this again'); return
    if not p.startswith(H + '/'): say(f'LibreWolf: its profile is outside your home folder ({p}), so not themed'); return
    rel = os.path.relpath(p, H)
    for f in sorted(os.listdir(src + '/chrome')): place(f'{src}/chrome/{f}', f'{rel}/chrome/{f}')
    u = p + '/user.js'; mine = open(u).read() if os.path.exists(u) else ''
    if not all(re.search(rf'(?m)^\s*user_pref\("{re.escape(k)}",\s*true\)', mine) for k in PREFS):
        write(f'{rel}/user.js', (mine.rstrip('\n') + '\n\n' if mine else '') + open(src + '/user.js').read())
    say('LibreWolf: themed (it shows the next time LibreWolf starts)')

def install(pay):
    os.makedirs(ORIG, exist_ok=True)
    for r in open(pay + '/homepaths.txt').read().splitlines():
        p = f'{pay}/{r}'; b = open(p, 'rb').read(); open(p, 'wb').write(b.replace(b'@HOME@', H.encode()))
    shutil.copy2(pay + '/units.txt', STATE); shutil.copy2(pay + '/setup.py', STATE)   # (first: so it can be undone from any point on)
    units = open(pay + '/units.txt').read().split(); home = pay + '/home'
    bed = H + '/.config/bedrock/config.toml'; was = open(bed).read() if os.path.exists(bed) else None
    for u in units: place(f'{home}/{u}', u)
    for d, dirs, files in os.walk(home):
        r = os.path.relpath(d, home); dirs[:] = [x for x in dirs if os.path.normpath(f'{r}/{x}') not in units]
        for n in files + [x for x in dirs if os.path.islink(f'{d}/{x}')]:
            rel = os.path.normpath(f'{r}/{n}')
            if rel.startswith('Pictures/') and os.path.exists(f'{H}/{rel}'): continue
            place(f'{d}/{n}', rel)
    say('Files: in place')
    if was is not None and os.path.exists(H + '/.config/nebula-shell/keys-first.json'):   # (shortcuts changed in Nebula Shell: kept through an update)
        with open(pay + '/config-before.toml', 'w') as f: f.write(was)
        ok = run('python3', '-I', H + '/.local/share/nebula-shell/keys.py', 'carry', pay + '/config-before.toml')
        say('Your own shortcuts: kept' if ok else f'Your own shortcuts could not be carried over; they are in {STATE}/before-{NOW}')
    # Rofi's blur, built for the Rofi that's here (else the PC's)
    g = H + '/.local/share/rofi-glass'
    flags = subprocess.run(['pkg-config', '--cflags', '--libs', 'pangocairo'], capture_output=True, text=True).stdout.split() if shutil.which('pkg-config') else []
    if flags and run('cc', '-O3', '-shared', '-fPIC', '-o', g + '/glass.so.new', g + '/glass.c', g + '/effect.c', *flags, '-ldl', '-lm'): os.replace(g + '/glass.so.new', g + '/glass.so')
    n = H + '/.config/monolith/next.json'; d = json.load(open(n))
    if not os.path.exists(d['wallpaper']['path']):   # (installed without the wallpapers)
        w = H + '/Pictures/Wallpapers'; have = [x for x in sorted(os.listdir(w)) if x.lower().endswith(('.jpg', '.jpeg', '.png', '.webp'))] if os.path.isdir(w) else []
        if have: d['wallpaper']['path'] = f"{w}/{'default.webp' if 'default.webp' in have else have[0]}"; json.dump(d, open(n, 'w'), indent=2)
    w = H + '/.config/bedrock/wallpaper'   # (what's shown at login)
    if not os.path.exists(open(w).read().strip()): open(w, 'w').write(d['wallpaper']['path'] + '\n')
    fit(); mime(pay + '/mimeapps.list'); librewolf(pay + '/librewolf')
    run('fc-cache', H + '/.local/share/fonts'); run('update-desktop-database', H + '/.local/share/applications')
    for k, v in (('icon-theme', 'YAMIS'), ('gtk-theme', 'adw-gtk3-dark'), ('color-scheme', 'prefer-dark'), ('cursor-theme', 'Bibata-Modern-Ice'), ('cursor-size', '24')):
        run('gsettings', 'set', 'org.gnome.desktop.interface', k, v)
    ok = run('systemctl', '--user', 'daemon-reload') and run('systemctl', '--user', 'enable', *SERVICES)
    run('systemctl', '--user', 'restart', *SERVICES)
    say('Live colours: on' if ok else 'Live colours: could not be switched on. After logging in: systemctl --user enable --now ' + ' '.join(SERVICES))

def undo():
    if not os.path.isdir(STATE): sys.exit('Nothing to undo here.')
    if os.path.exists('/usr/local/lib/nebula-greeter'): sys.exit(f'Nebula\'s login screen is still in use. Take it out first, then run this again:\n  sudo sh {H}/.local/share/nebula-greeter/install.sh remove')
    run('systemctl', '--user', 'disable', '--now', *SERVICES); out = f'{H}/bedrock-dotfiles-removed-{NOW}'
    for r in created():
        if os.path.lexists(f'{H}/{r}'): move(f'{H}/{r}', f'{out}/{r}')
    # (what was here first, back: a folder of ours as one, the rest file by file)
    def back(rel):
        o, d = f'{ORIG}/{rel}', f'{H}/{rel}'
        if os.path.isdir(o) and not os.path.islink(o) and rel not in units:
            for n in sorted(os.listdir(o)): back(f'{rel}/{n}'.lstrip('/'))
            return
        if os.path.lexists(d): move(d, f'{out}/{rel}')
        move(o, d)
    units = open(STATE + '/units.txt').read().split()
    if os.path.isdir(ORIG): back('')
    run('systemctl', '--user', 'daemon-reload'); move(STATE, out + '/state')
    print(f'Your files from before are back. What was taken out is in {out}; delete it when you like.')
    if os.path.isdir(out + '/state/original-root'): print(f'Files from outside your home folder that were replaced are in {out}/state/original-root.')
    else: print('To take Bedrock off the login screen too:\n  sudo rm /usr/share/wayland-sessions/bedrock.desktop /usr/local/bin/monolith-start-bedrock /etc/pam.d/monolith')

if __name__ == '__main__':
    if sys.argv[1:] == ['--undo']: undo()
    else: install(os.path.abspath(sys.argv[1]))

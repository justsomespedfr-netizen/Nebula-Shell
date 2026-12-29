# Changes to Monolith 8.1.0

The source of the modified programs in the release. To build them:

```bash
git clone --branch v8.1.0 https://github.com/apolloKapa/monolith && cd monolith
for p in translucent theme-borders modes-and-live-blur settings-catalogue window-size-and-side focus-next-on-close hover-centers input-retry ask-size-again real-blur input-revoked frame-timing unplug zoom-blur canvas-pan no-notifications-no-lock no-launcher-no-alttab files-window-size files-7z-progress match-screen-heights nebula-effects; do git apply ../patches/$p.patch; done
for d in bedrock bar strata; do (cd monolith/native/$d && cargo build --release); done
```

| Patch | What it does |
| --- | --- |
| translucent, theme-borders, modes-and-live-blur, settings-catalogue | See-through windows, borders in the theme's colours, and their settings |
| window-size-and-side | On the canvas, new windows open at `window_size`, on a random side of the focused one |
| focus-next-on-close | Closing a window focuses the next one and glides to it |
| hover-centers | The view glides to the window under the pointer (`hover_centers`) |
| input-retry, input-revoked | Input devices refused at login are tried again |
| ask-size-again | A window that ignores `window_size` is told it once more |
| real-blur | Blur shows what's really behind a window, not the wallpaper alone (`blur_windows`) |
| frame-timing | Leaves at least 6 ms to draw each frame, for integrated graphics at high refresh rates |
| unplug | Unplugging the only screen no longer ends the session |
| zoom-blur | On a zoomed canvas, the blur shows the right part of the wallpaper |
| canvas-pan | Super + holding the wheel moves the canvas, over windows too (`canvas_drag`) |
| match-screen-heights | The pointer keeps its real height going between screens (`match_screen_heights`) |
| nebula-effects | Nebula's shooting stars, dust, clouds and the comet round the focused window; the blurred wallpaper is kept instead of redone each frame, which makes everything smoother |
| no-notifications-no-lock | Monolith's shell without its notifications and lock screen |
| no-launcher-no-alttab | Monolith's shell without its launcher and Alt+Tab switcher |
| files-window-size | Strata opens at Bedrock's `window_size` |
| files-7z-progress | Strata's progress when unpacking comes from what 7z has written, so it moves smoothly |

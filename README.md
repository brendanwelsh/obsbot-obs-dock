# OBSBOT Camera Dock for OBS Studio

Control your OBSBOT PTZ camera from a dock inside OBS Studio — drag-joystick
pan/tilt, zoom slider, presets, recenter, manual/AI mode — styled to sit
naturally alongside OBS's native Yami theme.

> Following OBS resource naming guidance, this project is "\<thing\> for OBS
> Studio", not "OBS \<thing\>". It is not affiliated with, endorsed by, or
> supported by the OBS Project, nor by Remo Tech Co., Ltd. (OBSBOT). "OBS" and
> "OBSBOT" are trademarks of their respective owners and are used here only to
> describe compatibility.

## How it works

This is a static web page that talks to the
[obsbot-controller](https://github.com/brendanwelsh/obsbot-controller) app's
local HTTP API (`http://127.0.0.1:8765`). The app owns the camera (UVC +
vendor USB protocol); this dock is a remote control for it. The app serves
this page itself at `/obs-dock`, so no separate hosting is needed.

## Install

**Option A — in OBS (20 seconds):**

1. Start the OBSBOT Controller app.
2. OBS Studio → **Docks → Custom Browser Docks...**
3. Dock name `OBSBOT Camera`, URL `http://127.0.0.1:8765/obs-dock`, Apply.

**Option B — scripted:** close OBS, then run `install.ps1` (adds the dock
entry to your OBS profile; OBS must not be running because it rewrites its
config on exit). Reopen OBS and the dock appears under Docks.

## Controls

- **Joystick** — drag to pan/tilt; speed scales with drag distance
- **+ / −** — hold to zoom; **slider** — jump to a zoom level
- **Recenter** — gimbal home (+ zoom reset if enabled in the app)
- **Mode** — Manual control (camera automation off) vs AI tracking
- **Presets 1-3** — click to fly to a saved shot, **right-click to save**

## Developing

`index.html` is self-contained (no build step). Served from a different
origin than the app (file://, another host), it falls back to
`http://127.0.0.1:8765` for API calls; the app sends permissive CORS headers
for exactly this use. The app bundles its own copy at
`obsbot_controller/web/obsdock.html` — keep them in sync.

## License

MIT — see [LICENSE](LICENSE).

# agent-desktop skill

Operate Windows (and macOS/Linux) desktop apps through native accessibility
trees with [vercel-labs/agent-desktop](https://github.com/vercel-labs/agent-desktop) —
no screenshots, no coordinate clicks. Controls are addressed by ref
(`@snapshot:eN`) from a UIA snapshot.

This repo is a skill package for the Muse / Hermes agents, not a fork of
agent-desktop itself. The upstream `SKILL.md` and Windows guide are kept
verbatim; local notes live in `NOTE.md`.

## Files

| File | What it is |
|---|---|
| `SKILL.md` | Upstream core skill (vercel-labs/agent-desktop, v1.4.1), verbatim |
| `agent-desktop-windows.md` | Upstream Windows skill, verbatim |
| `skill.yaml` | Skill metadata (`agent-desktop`, Korean, `include_in_prompt: false`) |
| `NOTE.md` | Local notes: install state, Muse bridge, Qwen4 note, Hermes merge note |
| `tools/agent-desktop-desktop.sh` | Muse → Windows desktop bridge script (see below) |

## Install on the Windows desktop

```powershell
npm install -g agent-desktop
agent-desktop version   # 1.4.1
agent-desktop status    # accessibility: granted
```

Node 18+ is required. No permission grant is needed for apps at the
terminal's integrity level on Windows.

## Muse bridge (remote control from Muse)

`agent-desktop` must run in the user's interactive desktop session
(WinSta0\Default). In an SSH / service session (session 0) the UIA tree
comes back empty — verified in practice.

`tools/agent-desktop-desktop.sh` bridges that gap: over SSH (via the hp
laptop as jump host, agent forwarding) it creates a scheduled task `AD-Muse`
that runs `agent-desktop <args>` in the interactive session (`/it`), waits,
and reads the JSON output back from `C:\Users\puhap\ad-out.json`.

```bash
./tools/agent-desktop-desktop.sh list-apps
./tools/agent-desktop-desktop.sh launch notepad
./tools/agent-desktop-desktop.sh snapshot -i --app notepad
```

Verified 2026-12-11: `list-apps`, `launch notepad`, `snapshot`, and `type`
into the Notepad text field all worked and the typed text was verified in a
fresh snapshot.

## Hermes merge note

Hermes (on the hp laptop) has a sibling skill, `windows-uia-ref-control`,
which does the same job with Python `uiautomation` (ref = child-index path
from the window root). The two engines are kept side by side:

- **Preferred: agent-desktop** — Rust CLI, JSON snapshots, headless by default.
- **Fallback: uiautomation** — when Node/npm is unavailable or agent-desktop
  cannot run, or to reuse an already-verified short `uia.py` operation.

The comparison table and when-to-use-each rule live in a section added to
`windows-uia-ref-control/SKILL.md` ("agent-desktop — 권장 엔진 (2026-12-11 병합)").
Neither skill's full text is duplicated into the other.

## Source of truth

Hermes (`/home/ddj/.agents/skills/agent-desktop/`) is the source of truth.
The daily 07:00 Hermes → Muse sync is one-way, so a Muse-side-only edit is
overwritten by the Hermes copy. Edit the Hermes copy first, then sync.
This GitHub repo is a distribution copy.

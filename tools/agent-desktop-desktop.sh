#!/bin/bash
# Muse -> Windows desktop agent-desktop bridge
# Usage: agent-desktop-desktop.sh <agent-desktop args...>
# e.g. ./agent-desktop-desktop.sh list-apps
#      ./agent-desktop-desktop.sh snapshot -i --app notepad
# How it works: SSH (via hp jump host, agent forwarding) writes the args as a
# JSON array to C:\Users\puhap\ad-cmd.json (base64, so spaces/Korean survive),
# then creates a scheduled task AD-Muse that runs the hidden PowerShell
# launcher C:\Users\puhap\ad-run-hidden.ps1 in the user's interactive session
# (agent-desktop in an SSH session sees no windows), runs it, waits, then
# reads C:\Users\puhap\ad-out.json back.
# The task runs powershell with -WindowStyle Hidden, so no black cmd window
# pops up on the desktop. The launcher reads ad-cmd.json and runs
# `agent-desktop @args`, writing output to ad-out.json.
set -e
if [ $# -eq 0 ]; then echo "usage: $0 <agent-desktop args...>" >&2; exit 2; fi
JSON=$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1:], ensure_ascii=False))' "$@")
B64=$(printf '%s' "$JSON" | base64 -w0)
eval $(ssh-agent -s) >/dev/null 2>&1
trap 'kill $SSH_AGENT_PID 2>/dev/null' EXIT
ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
DESK="ssh -o BatchMode=yes -o ConnectTimeout=15 puhap@100.99.168.90"
# write args file + recreate task + run it
~/workspace/tmp/ssh-hp.sh -A ddj@100.113.10.100 "$DESK 'powershell -NoProfile -Command \"[IO.File]::WriteAllBytes('\''C:\Users\puhap\ad-cmd.json'\'',[Convert]::FromBase64String('\''$B64'\'')); Remove-Item C:\Users\puhap\ad-out.json -ErrorAction SilentlyContinue\" & schtasks /create /tn AD-Muse /tr \"powershell -WindowStyle Hidden -NoProfile -File C:\Users\puhap\ad-run-hidden.ps1\" /sc once /st 23:59 /ru puhap /it /f & schtasks /run /tn AD-Muse'" >/dev/null 2>&1
# wait for output (up to 30s)
for i in $(seq 1 30); do
  sleep 1
  OUT=$(~/workspace/tmp/ssh-hp.sh -A ddj@100.113.10.100 "$DESK 'cmd /c type C:\\Users\\puhap\\ad-out.json 2>nul'" 2>/dev/null | grep -v "Identity added")
  if [ -n "$OUT" ]; then echo "$OUT"; exit 0; fi
done
echo "agent-desktop-desktop: no output after 30s" >&2
exit 1

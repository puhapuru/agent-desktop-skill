#!/bin/bash
# Muse -> Windows desktop agent-desktop bridge
# Usage: agent-desktop-desktop.sh <agent-desktop args...>
# e.g. ./agent-desktop-desktop.sh list-apps
#      ./agent-desktop-desktop.sh snapshot --surface focused
# How it works: SSH (via hp jump host, agent forwarding) creates a scheduled
# task AD-Muse that runs "agent-desktop <args>" in the user's interactive
# session (agent-desktop in an SSH session sees no windows), runs it, waits,
# then reads C:\Users\puhap\ad-out.json back.
set -e
if [ $# -eq 0 ]; then echo "usage: $0 <agent-desktop args...>" >&2; exit 2; fi
ARGS="$*"
eval $(ssh-agent -s) >/dev/null 2>&1
trap 'kill $SSH_AGENT_PID 2>/dev/null' EXIT
ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
SSH="\/workspace/tmp/ssh-hp.sh -A ddj@100.113.10.100 \"ssh -o BatchMode=yes -o ConnectTimeout=15 puhap@100.99.168.90"
# create/update task + run it (cmd quoting: task command is cmd /c agent-desktop ARGS > file)
~/workspace/tmp/ssh-hp.sh -A ddj@100.113.10.100 "ssh -o BatchMode=yes -o ConnectTimeout=15 puhap@100.99.168.90 'cmd /c del C:\\Users\\puhap\\ad-out.json 2>nul & schtasks /create /tn AD-Muse /tr \"cmd /c agent-desktop $ARGS > C:\\Users\\puhap\\ad-out.json\" /sc once /st 23:59 /ru puhap /it /f & schtasks /run /tn AD-Muse'" >/dev/null 2>&1
# wait for output (up to 30s)
for i in $(seq 1 30); do
  sleep 1
  OUT=$(~/workspace/tmp/ssh-hp.sh -A ddj@100.113.10.100 "ssh -o BatchMode=yes -o ConnectTimeout=15 puhap@100.99.168.90 'cmd /c type C:\\Users\\puhap\\ad-out.json 2>nul'" 2>/dev/null | grep -v "Identity added")
  if [ -n "$OUT" ]; then echo "$OUT"; exit 0; fi
done
echo "agent-desktop-desktop: no output after 30s" >&2
exit 1

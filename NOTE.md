# agent-desktop — 로컬 메모

- 출처: vercel-labs/agent-desktop (2026-12-10 클론, `~/workspace/tmp/agent-desktop-src`)
- SKILL.md: 업스트림 코어 스킬 원문 그대로. agent-desktop-windows.md: 업스트림 Windows 스킬 원문 그대로.
- 사용 원칙: 기본 헤드리스. `--headed`는 사용자가 명시적으로 요청한 경우에만. 스크린샷 좌표 클릭 대신 UIA 접근성 트리의 ref(`@snapshot:eN`)로 조작.
- Windows: 대화형 데스크톱 세션(WinSta0\Default)에서 실행해야 함. SSH/서비스 세션에서는 UIA를 읽을 수 없음. 관리자 권한 앱은 동일 권한으로 실행해야 입력 가능.
- Windows 데스크톱 본체 설치 완료 (2026-12-11): `npm install -g agent-desktop`로 1.4.1 설치, `agent-desktop status` accessibility granted. SSH 세션에서는 UIA를 읽을 수 없어 `list-apps`가 비어 있었다.
- Muse에서 데스크톱 agent-desktop을 부르는 방법: `~/workspace/tools/agent-desktop-desktop.sh <args>` — SSH(hp 경유) → 예약 작업 AD-Muse를 대화형 세션(/it)으로 실행 → `C:\Users\puhap\ad-out.json`을 읽어온다. 예: `./agent-desktop-desktop.sh list-apps`. 2026-12-11 테스트 성공: explorer, msedge, WindowsTerminal, MiniVI-Launcher, PathOfExile_KG.exe 등이 보였다.
- 검은 cmd 창 안 뜨게 (2026-12-11 수정): AD-Muse 작업은 `cmd /c agent-desktop ...`이 아니라 숨김 PowerShell 실행기 `C:\Users\puhap\ad-run-hidden.ps1`을 `-WindowStyle Hidden`으로 실행한다. 인자는 JSON 배열(`ad-cmd.json`, base64 전달)로 넘겨서 띄어쓰기/한글 인자도 깨지지 않는다. 이전 방식의 인자 쪼개짐 문제도 이걸로 해결됐다.
- Qwen4와 함께 쓰는 경우: agent-desktop은 UIA 텍스트라 비전 모델이 필요 없어 로컬 Qwen4와 잘 맞는다. 다만 Strata Qwen4 컨텍스트 64k라 스냅샷이 크면 압축이 자주 개입한다.
- 컨텍스트 절약 규칙 (2026-12-11, Qwen4 압축 문제 대응):
  - 스냅샷은 필요한 창·필요한 깊이만 찍는다. 전체 앱 목록(list-apps) 반복 호출 금지, --window-id로 특정 창만 본다.
  - 스냅샷 결과를 통째로 다음 턴에 끌고 다니지 말고, 필요한 ref·값만 요약해서 넘긴다.
  - 단계마다 진행 상황·결정을 파일에 쓰고, 다음 단계는 요약만 읽고 이어받는다 (헤르메스 /task, /queue 활용).
  - 헤르메스 압축 설정: qwen4-35b-a3b-compact 임계값 0.45(약 29k) → 0.60(약 39k), proactive_prune_tokens 0 → 8192. 50k 위험선 아래라 여유 있음. 백업: /home/ddj/.hermes/config.yaml.bak-20261211-muse-compact
- 관련 스킬 (헤르메스): `windows-uia-ref-control` — Python uiautomation 기반 UIA ref 조작 스킬. agent-desktop이 권장 엔진이고, uiautomation은 Node가 없거나 agent-desktop이 안 뜨는 경우의 폴백이다. 자세한 비교는 해당 스킬의 "agent-desktop — 권장 엔진 (2026-12-11 병합)" 섹션을 볼 것.
- 소스 오브 트루스: 헤르메스(`/home/ddj/.agents/skills/agent-desktop/`)가 원본이다. 매일 07:00 헤르메스→뮤즈 동기화는 한 방향이라, 뮤즈 쪽에서만 고친 내용은 동기화 때 헤르메스본으로 덮어쓰인다. 이 스킬을 고칠 때는 헤르메스본을 먼저 고치고 뮤즈로 동기화할 것. GitHub 저장소(https://github.com/puhapuru/agent-desktop-skill)는 배포용 사본이다.

## 헤르메스 + Qwen4 연결 (2026-12-11)

- 헤르메스가 Qwen4(Strata)로 데스크톱을 조종하는 경로: `~/.hermes/scripts/ad-desktop.sh <agent-desktop 인자>` — hp에서 실행하면 데스크톱 예약 작업 AD-Muse(숨김 PowerShell 실행기, 대화형 세션 /it)가 agent-desktop을 실행하고 결과를 `ad-out.json`으로 받아온다. 2026-12-11 실측: list-apps 약 5초.
- hp 리눅스에서 agent-desktop을 직접 실행하지 말 것 — 리눅스 앱만 보이고 윈도우 UIA는 안 보인다.
- Qwen4(Strata) 프로필: `qwen4` (모델 qwen4-35b-a3b-compact, http://100.99.168.90:8080/v1, 컨텍스트 64k, 압축 임계값 0.60). 호출 전 Strata가 살아 있는지 확인할 것 — 게임 실행 중이면 가드(strata-guard)가 Strata를 내릴 수 있고, 유휴 15분이면 내려간다. 필요하면 hp에서 ssh로 `C:\Users\puhap\strata-wake.ps1`을 실행해 깨운다.
- 컨텍스트 절약: 스냅샷은 필요한 창만 --window-id로, list-apps 반복 금지, ref·값만 요약해서 넘기고, 단계별 진행 상황은 파일에 기록한다.

## Qwen4 실측 결과 (2026-12-11)

- Hermes CLI `qwen4 -z`로 list-apps 테스트 성공 (약 82초): notepad.exe 2개(PID 14908, 10360) 정확히 보고. 브릿지 실제 호출 확인됨 (`ad-out.json` 09:19 갱신). Qwen4의 도구 호출·다단계 브릿지 흐름은 동작한다.
- 주의: Strata는 프록시 작업 중 8082로 이동했고, 프록시(:8080)는 아직 안 떠 있다. Hermes 설정은 8080을 가리키므로, 프록시가 뜰 때까지 Hermes의 Qwen4 경로는 안 된다. 테스트 때는 설정을 8082로 임시 변경했다가 원복했다 (백업: `config.yaml.bak-20261211-qwen4test`).
- 방화벽: Strata python(`...\Strata\terminal\0.1.77\python\python.exe`)에 인바운드 Block 규칙 2개가 걸려 있어 hp에서 Strata 포트로 TCP 연결이 타임아웃됐다. Block 규칙 2개를 비활성화하고 Tailscale 대역(100.64.0.0/10)에서만 TCP 8082를 허용하는 규칙("Strata serve 8082 (Tailscale only)")을 추가했다. 되돌리려면 해당 Allow 규칙을 삭제하고 Block 규칙 2개를 다시 활성화하면 된다.

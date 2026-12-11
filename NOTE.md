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

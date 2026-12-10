# agent-desktop — 로컬 메모

- 출처: vercel-labs/agent-desktop (2026-12-10 클론, `~/workspace/tmp/agent-desktop-src`)
- SKILL.md: 업스트림 코어 스킬 원문 그대로. agent-desktop-windows.md: 업스트림 Windows 스킬 원문 그대로.
- 사용 원칙: 기본 헤드리스. `--headed`는 사용자가 명시적으로 요청한 경우에만. 스크린샷 좌표 클릭 대신 UIA 접근성 트리의 ref(`@snapshot:eN`)로 조작.
- Windows: 대화형 데스크톱 세션(WinSta0\Default)에서 실행해야 함. SSH/서비스 세션에서는 UIA를 읽을 수 없음. 관리자 권한 앱은 동일 권한으로 실행해야 입력 가능.
- Windows 데스크톱 본체 설치 완료 (2026-12-11): `npm install -g agent-desktop`로 1.4.1 설치, `agent-desktop status` accessibility granted. SSH 세션에서는 UIA를 읽을 수 없어 `list-apps`가 비어 있었다.
- Muse에서 데스크톱 agent-desktop을 부르는 방법: `~/workspace/tools/agent-desktop-desktop.sh <args>` — SSH(hp 경유) → 예약 작업 AD-Muse를 대화형 세션(/it)으로 실행 → `C:\Users\puhap\ad-out.json`을 읽어온다. 예: `./agent-desktop-desktop.sh list-apps`. 2026-12-11 테스트 성공: explorer, msedge, WindowsTerminal, MiniVI-Launcher, PathOfExile_KG.exe 등이 보였다.
- Qwen4와 함께 쓰는 경우: agent-desktop은 UIA 텍스트라 비전 모델이 필요 없어 로컬 Qwen4와 잘 맞는다. 다만 Strata Qwen4 컨텍스트 64k라 스냅샷이 크면 압축이 자주 개입한다.
- 관련 스킬 (헤르메스): `windows-uia-ref-control` — Python uiautomation 기반 UIA ref 조작 스킬. agent-desktop이 권장 엔진이고, uiautomation은 Node가 없거나 agent-desktop이 안 뜨는 경우의 폴백이다. 자세한 비교는 해당 스킬의 "agent-desktop — 권장 엔진 (2026-12-11 병합)" 섹션을 볼 것.
- 소스 오브 트루스: 헤르메스(`/home/ddj/.agents/skills/agent-desktop/`)가 원본이다. 매일 07:00 헤르메스→뮤즈 동기화는 한 방향이라, 뮤즈 쪽에서만 고친 내용은 동기화 때 헤르메스본으로 덮어쓰인다. 이 스킬을 고칠 때는 헤르메스본을 먼저 고치고 뮤즈로 동기화할 것. GitHub 저장소(https://github.com/puhapuru/agent-desktop-skill)는 배포용 사본이다.

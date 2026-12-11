# agent-project-template

> AI 에이전트(Claude Code 등)와 안전하게 협업하기 위한 프로젝트 스캐폴드.
> 막연한 아이디어를 인터뷰로 명세화하고, 검증 게이트로 "예쁜 쓰레기"를 막고,
> 개발 → 마무리 → 운영까지 라이프사이클을 닫는다.
> **단일 자동화부터 멀티에이전트·실서비스까지** 범용. 스택 무관(Node·Python·GAS·정적웹 등).

---

## 사전 준비물

> **이 템플릿은 macOS / Linux 환경 기준입니다.** 검증·보호 스크립트(`verify.sh`·`guard.sh`·`*gate.sh`)가 셸 스크립트(`sh`)로 되어 있기 때문입니다. **Windows 사용자는 아래 "환경별 사용"의 사전 준비가 필요합니다.**

### 환경별 사용 (먼저 확인)

| 환경 | 준비 | 비고 |
|------|------|------|
| **macOS / Linux** | 추가 준비 없음 | 그대로 사용. `sh`·`git`이 기본 내장 |
| **Windows** | **WSL 또는 Git Bash 필수** | 아래 참고 |

**Windows 사용자 필수 준비** (둘 중 하나):
- **WSL (권장)**: Windows Subsystem for Linux. PowerShell에서 `wsl --install` 후 WSL 터미널에서 Claude Code를 실행한다. macOS와 동일하게 100% 작동한다.
- **Git Bash**: [git-scm.com](https://git-scm.com) 설치 시 함께 오는 Bash. 이 위에서 실행하면 `sh` 스크립트가 작동한다.

> **왜 필요한가**: 방법론 문서·슬래시 명령(`/spec` 등)·권한 설정(`settings.json`)은 OS 무관하게 작동한다. 하지만 검증 게이트와 위험 명령 차단 훅(`guard.sh`, 2차 안전망)은 `sh`가 있어야 돈다. **PowerShell·CMD 단독으로는 이 스크립트들이 동작하지 않아 안전망이 빠진다.**
>
> **이미 Windows에서 받아둔 레포**(v2.50 이하)는 v2.51을 받은 뒤 Git Bash에서 한 번만 실행: `git ls-files -z -- '*.sh' | xargs -0 rm -f && git checkout -- '*.sh'`. 셸 스크립트만 지우고 LF로 다시 꺼낸다(다른 파일 수정은 그대로). `git add --renormalize .`만으로는 이미 CRLF로 꺼낸 파일이 안 고쳐진다(실측). 커밋 안 한 `.sh` 수정이 있으면 먼저 커밋.
>
> IDE(Antigravity·VS Code 등)에서 쓸 때는 **IDE 내장 터미널이 WSL 또는 Git Bash를 가리키도록** 설정한 뒤 Claude Code를 실행하면 된다.

### 가져오기(다운로드)만 할 때: **Node.js 하나면 끝**
이 템플릿을 내 폴더로 받아오는 데 필요한 건 Node.js뿐이다. (`npx degit`이 Node에 포함된 `npx`를 쓴다.)
```bash
node -v          # 버전 숫자가 나오면 준비 완료
```
없으면: [nodejs.org](https://nodejs.org)에서 설치하거나, 맥이면 `brew install node`.
> install.sh(curl) 방식도 curl은 맥·리눅스 기본 내장이라 사실상 Node.js만 있으면 된다. (Windows는 WSL/Git Bash 안에서)

### 개발·검증까지 할 때 (가져온 뒤, 필요해지면)
> 자세한 점검 명령은 `PREREQUISITES.md` 참고.
가져오는 단계엔 필요 없고, 실제 작업할 때 쓰는 것들:
- **Claude Code**: 슬래시 명령(`/spec` 등) 실행 (`claude --version`)
- **Python 3**: 게이트 스크립트(spec-gate·golden-gate)가 사용 (`python3 --version`)
- **Git**: 버전 관리·푸시 (`git --version`)
- **셸 환경**: macOS/Linux는 기본. **Windows는 WSL 또는 Git Bash** (위 "환경별 사용" 참고)
- **스택별 도구**: 프로젝트 종류에 따라 그때 설치 (예: GAS면 clasp, Python이면 pytest 등)

---

## 빠른 시작: 공개 창고에서 가져오기

이 레포는 **원본 창고**다. 새 프로젝트를 시작할 때마다 여기서 **파일만** 가져와 설치한다.
(`.git`은 따라오지 않으므로, 새 프로젝트는 자기만의 git 이력을 갖는다 (창고와 분리).)

### 방법 1: degit 한 줄 (추천, 가장 깔끔)
프로젝트 폴더를 열고 터미널에서 (그 폴더 루트에 바로 풀린다):
```bash
npx degit only-victory/agent-project-template .
```
마지막 `.`이 "지금 이 폴더에 바로 풀어라"는 뜻이다. 하위 폴더가 더 생기지 않는다.

> `degit`은 깃허브에서 `.git` 없이 파일만 받아온다. 가장 빠르고 깨끗하다.

### 방법 2: install.sh 한 줄
프로젝트 폴더를 열고 터미널에서:
```bash
curl -fsSL https://raw.githubusercontent.com/only-victory/agent-project-template/main/install.sh | sh
```
degit이 있으면 그걸 쓰고, 없으면 git clone으로 폴백한다. 설치 후 안내 메시지까지 출력.

### 방법 3: Claude Code에게 시키기
터미널에서 `claude` 접속 후, 빈 프로젝트 폴더에서:
```
이 폴더에 https://github.com/only-victory/agent-project-template 의 파일을
degit으로 가져와서 설치해줘. 그다음 setup-check.sh를 돌려서 채울 빈칸을 알려줘.
```

### 방법 4: 이미 개발 중인 폴더에 얹기
```bash
npx degit only-victory/agent-project-template /tmp/apt
cp -r /tmp/apt/.claude /tmp/apt/docs /tmp/apt/AGENTS.md /tmp/apt/CLAUDE.md /tmp/apt/verify.sh /tmp/apt/setup-check.sh .
```
그다음 Claude Code에게 `docs/ops/apply-loop.prompt.md` 지시대로 레포에 접목해 달라고 한다.

> 깃허브 아이디(only-victory)가 이미 반영되어 있다. 다른 계정으로 쓰려면 이 값만 바꾸면 된다.

---

## 설치 직후 (필수 1회)

```bash
# 1) 빈칸 점검: 무엇을 채워야 하는지 보여준다
sh setup-check.sh

# 2) 터미널에서 Claude Code 접속
claude

# 3) 로드 확인 후 첫 작업
#    /memory 로 CLAUDE.md·AGENTS.md 로드 확인 → /init-project 또는 /spec
```

채워야 할 핵심: `AGENTS.md`의 `<PROJECT_NAME>`·위험작업, `verify.sh`의 실제 검사 명령.
(verify.sh는 `docs/ops/kit/recipes/`에 스택별 시작점이 있다: 복붙 후 교체.)

---

## 명령어 (Claude Code 슬래시 명령)

> 터미널에서 `claude`로 접속한 환경에서 작동한다. 각 명령은 "자주 쓰는 지시"의 단축어일 뿐이라,
> 명령 없이 평소 말로 시켜도 `AGENTS.md`(Claude Code는 `CLAUDE.md` 경유)가 자동 로드돼 같은 루프를 따른다.

> **명령어를 외울 필요 없다.** 아래는 빠른 단축어일 뿐, 평소 말로 해도("버그 고치고 싶어", "어디까지 했지?") 맞는 흐름으로 연결된다. 모호하면 AI가 되묻고, 위험한 작업은 확인 후 실행한다.

| 단계 | 명령 | 하는 일 |
|------|------|---------|
| **시작** | `/init-project [설명]` | 빈 폴더에서 새 제품 시작: 11축 인터뷰(깊게) → `docs/specs/PRD.md` |
| | `/spec [설명]` | 막연한 요구를 명세로: 깊이 선택 인터뷰 → `docs/plans/PLAN-*.md` |
| **개발** | `/feature [설명]` | 기능 추가: PRD부터, 계획 승인 후 실행 |
| | `/bugfix [설명]` | 버그 수정: 추측 금지, 원인규명부터. 마무리 때 재발방지 확인 |
| **검증** | `/verify` | 기술 검증: `./verify.sh` 실행, 실패 시 원인규명 복귀 |
| | `/validate` | 의미 검증: 골든셋(진짜 목표 달성?) → 통과/보류/재시도 |
| **막힘** | `/escalate [이유]` | 작업 중단: PLAN을 Blocked로, 에스컬레이션 경로로 알림 |
| | `/handoff` | 세션 인수인계 문서 생성 |
| **재개** | `/resume` | 멈췄다 돌아왔을 때 현재 위치·다음 진입점 브리핑 (로드맵 기반) |
| **회고** | `/retro` | 구간 회고: 반복 마찰을 카운트해 임계치 넘으면 개선·v3 신호로 격상 |
| **운영** | `/ops-init` | (opt-in) 운영 런북 활성화: 실서비스 진입 시 1회 |
| | `/incident [증상]` | 장애 대응: 범위파악 → 완화 → 원인규명 → 수정 |

> Antigravity *대화창*(채팅 UI)에서는 슬래시 명령이 안 먹는다. 그 경우 명령 파일 내용을 풀어서 말하면 된다.
> (터미널 + Claude Code 환경이면 그대로 작동.)

---

## 구성 (핵심 지도)

> 전체 파일 트리는 레포 자체가 보여주므로 나열하지 않는다. 여기엔 **각 문서가 뭘 하는지**(폴더가 못 주는 정보)만 남긴다.

**진입점 3개**
- `GETTING-STARTED.md`: 여기서 시작 (입문 가이드)
- `AGENTS.md`: 에이전트 지침 정본, 모든 도구 공통 (아래 규율 6개 import, 4개는 명령 실행 시 지연 로딩). `CLAUDE.md`는 이걸 import하는 Claude Code 진입점
- `STACK-OPTIONS.md`: 스택·에셋 참고 카탈로그 (정보 제공용, 강요 아님)

**docs/ops/ : 에이전트가 따르는 규율** (자동 로드 10 + 참조 7)
- `agent-loop`: 루프 5단계(정렬→결정→실행→검증→보고), 완료 계약, 막힘 조건
- `spec-interview`: 막연한 목표 → §0 동기 + 11축 명세 인터뷰 (깊이 선택)
- `guardrails`: 기술·보안·HITL·퀄리티 원칙 (공개 전 유출 점검 포함)
- `golden-set`: 의미 검증 질문(G1~G14) + 작업 유형별 라우팅
- `memory-context`: 기억=파일, 세션 시작 복원·세션 길이 (상시 로드)
- `handoff-guide`: 인수인계 서식·멀티 디바이스·RAG (`/handoff`·`/resume` 때만 읽음)
- `multi-agent`: 멀티에이전트 두 형태 구분, 작업 공간 분리
- `roadmap`(opt-in)·`decision-support`·`retro`·`intent-routing`
- 참조: `harness-design`(강제 설계 근거)·`doc-sync`·`apply-loop.prompt`(기존 레포 접목)
- `kit/`: 게이트 구현체(verify·spec-gate·golden-gate·escalation-gate·consistency-gate)·스택별 recipes (훅·권한 정본은 `.claude/`)

**docs/specs/ · docs/plans/ : 명세와 이력**
- PRD·ADR(결정 기록) / PLAN(작업 명세, 날짜·동기 헤더)·INDEX(전체 현황)·archive·CHANGELOG

**.claude/ : Claude Code 연결**
- `src/` 빈 자리표(.gitkeep 하나): 코드가 들어갈 자리를 미리 잡아둔 것. 템플릿엔 코드가 없는 게 정상
- `commands/` 슬래시 명령 12개(인터뷰 명령은 코드 수정 잠금) · `agents/verifier.md` 독립 검증자(읽기 전용) · `settings.json` 권한(자동/확인/차단) · `PERMISSIONS.md` 분류 기준 · `hooks/` 훅 5종(위험차단·위치복원·날짜센서 켜짐 + 검증게이트·실측 꺼짐, 안내는 HOOKS.md)
- `.github/workflows/verify.yml`: CI 게이트

## 핵심 원칙

- **인간 = 목표·계획·결정 / AI = 실행 + 정직한 보고** (ADR-000)
- **이중 검증**: `verify.sh`(기술) + `/validate`(의미·골든셋)
- **3단계 게이트**: 통과 / 보류 / 재시도 (pass/fail 이분법 금지)
- **자동 중단**: HITL 트리거(재시도 3회·비용상한·보안판단) → 사람에게
- **검증 없으면 예쁜 쓰레기**

---

## 정직한 한계 (가짜 안전감 방지)

이 템플릿은 **"프로세스 완성도"를 올린다. "코드 품질 그 자체"를 보장하진 않는다.**

- **게이트는 당신이 채운 만큼만 강하다.** 빈 `verify.sh`는 의도적으로 실패하지만,
  부실한 verify.sh(예: `echo ok`)는 통과시킨다. 실제 검사를 채우는 건 당신 몫.
- **점수·판정은 에이전트 자기평가다.** 골든셋 "충실/부분" 판정도, 완성도 %도
  에이전트가 스스로 매긴다 → 후하게 줄 수 있다. 리포트는 사람이 한 번 확인하라.
- **아키텍처·보안·확장성의 깊은 판단은 안 해준다.** 템플릿은 "물어봐라"고 시키지만
  *좋은 답*을 보장하진 않는다. 특히 돈·인증·개인정보가 들어가는 서비스는
  실제 전문성이 반드시 더해져야 한다.

즉 이건 **좋은 출발점이자 규율**이지, "완벽한 결과를 찍어내는 기계"가 아니다.

---

## 버전 히스토리

최근 주요 변경 (전체는 [CHANGELOG.md](./CHANGELOG.md) 참고):

- **v2.52**: Claude Code는 AGENTS.md를 같이 읽지 않았다: 지침 정본을 AGENTS.md로(CLAUDE.md는 @import만) + 틀린 도구 안내 3건 수정 + 게이트 목록 gates.sh 하나로 + PLAN 상위 문서 칸 + 쉬운 말 규칙
- **v2.51**: 같은 판정을 네 곳이 따로 하고 있었다: 상태 판정 단일화(status-vocab.conf + plan-status.sh) + stop 훅 범례 오탐·한글·공백 경로 수정 + session-start 경로·원장 + .gitattributes
- **v2.50**: 막는다던 가드가 22개 중 15개를 통과시켰다: guard.sh 토큰 판정 재작성(51종 실측, dash·bash·macOS awk) + kit 사본 폐기 + force push 과차단 수정
- **v2.49**: 읽기 전용이라던 규칙이 삭제를 통과시켰다: /doctor 실측 반영. 허용 규칙 접두 매칭 제거 + find 삭제형 차단 + 트립와이어 글자 단위 교정 + handoff-guide 분리
- **v2.48**: 철학은 맞았고 형식이 어긋나 있었다: 공식 프롬프팅 가이드 대조 7건 반영(역할 문장·멈춤 조건 단일화·절 순서·볼드 72쌍 제거·example 태그·압축 대응·연혁 이관)
- **v2.47**: 긴 호흡은 끊겨도 이어져야 긴 호흡이다: /run 체크포인트(기능 단위 커밋+원장, 재개 규칙, 정렬 재독) + verifier UI 라우트(UX 독립 채점, 실제 렌더) + guard.sh 스테이징 비밀 파일 차단
- **v2.46**: 경고등은 첫 시동에 울렸다: 6층 하네스·2026 동향 대조(방향 유지) + setup-check 컨텍스트 무게 트립와이어(첫 실행 즉시 발동, 70KB 실측 앵커링)
- **v2.45**: 한 기능 끝나면 멈추는 건 규칙이 없어서다: /blueprint(3층 문서 트리 선설계) + /run(연속 실행, 멈춤 조건 4개 한정) + agent-loop §1-3
- **v2.44**: 게이트가 추측하면 데이터 파일이 계획서로 오인된다: EXCLUDE에 HANDOFF·RETRO 추가, 본문 폴백 폐기(상태 필드 없는 PLAN은 명시 FAIL)
- **v2.43**: 산문 규칙과 대화 규칙은 다른 파일이다: 문체 가이드 이원화(대화용 명료성 3줄은 guardrails, 전문은 writing-style.md 지연 로딩)
- **v2.42**: 인터뷰는 끝났는데 매번 다시 앉는다: 자동 import 10→6개(지연 로딩 전환), 세션 시작 토큰 47% 절감(실측 12,800토큰). 안전장치는 intent-routing 기존 배선으로 충당
- **v2.41**: 산출물 어투는 있는데 대화 어투는 없었다: guardrails.md에 대화 어투(개조식) 신설
- **v2.40**: 맥락 없이 캐묻는 질문은 AI만 아는 질문처럼 느껴진다: spec-interview에 "맥락 먼저, 질문은 그다음" 규칙 신설 + §3 질문 가이드 무설명 용어 5곳에 괄호 풀이 추가
- **v2.39**: 장치가 사람 눈보다 좁으면 사람이 장치가 된다: spec-gate에 남아 있던 형제 게이트 누락(어휘 리터럴) 수정 + "고쳤으면 실패 경로도 실측한다" 원칙 신설
- **v2.38**: v2.37 실전 사후검증 반영: golden-gate 판정 어휘 사전화(완료/제출/배포/출시) + 상태 필드 앵커 제거 + verify.sh를 게이트 목록 단일 정본으로 통합(CI는 이제 verify.sh만 호출)
- **v2.37**: 조용한 통과가 제일 나쁜 실패다: 게이트 fail-closed 전환(인식 실패=FAIL). 스캔 범위 PLAN-*.md 고정 → 상태 보유 문서 전체. CI 배선(템플릿용/프로젝트용) 확인 신설
- **v2.36**: 명세 공백은 AI가 채운다: UI 값 정본(`ui-tokens.md`) + PRD 화면 명세(§6-3-1) + 인터뷰 §8-layout + 골든셋 G7b-G7d. 덧붙여 "동일 품질은 불가능, 동일 합격선만 가능" 2층 구조(1층 `agent-loop §1-1` 불변 / 2층 `model-calibration.md` 기본 꺼짐)
- **v2.35**: 1인의 루프 엔지니어링: 무인 실행 가이드(밤샘 3대 부채와 아침 리커버리·teach-back) + 주간 자동 점검 CI + 지시 3회→명령 승격 + plan mode 연결. worktree 병렬은 사유와 함께 거부
- **v2.34**: 보안 강제화: 골든셋에 보안 유형(G15-G19: 접근제어·인증·인젝션·비밀·의존성) 신설 + 인터뷰 보안 프로파일 + verifier 필수 확인. "동작함≠보안 통과", 미확인이면 done 금지
- **v2.33**: 지침의 기계 승격: 훅 5종(위치복원·날짜센서 켜짐, Stop검증게이트·토큰실측 꺼짐+가이드) + 인터뷰 명령 코드수정 잠금 + MEASUREMENTS.md
- **v2.32**: 멀티에이전트 범위 가드레일: 서브에이전트 추가 기준(격리 가치)·1인 소편성 원칙 + 충족률 점수(임의 점수 금지) + verifier 자동 위임 강화
- **v2.31**: 검증자 서브에이전트(verifier): 구현과 분리된 신선한 컨텍스트가 채점(읽기 전용) + 권한 설명 일원화·구성도 슬림화
- **v2.30**: 삭제(rm) 정책 완화: 차단→확인(ask). 예시·이미지 등 정당한 삭제는 승인 한 번으로, rm -rf만 차단 유지
- **v2.29**: 공개 유출 방지: git 커밋/푸시 시 비밀 패턴 경고(guard.sh) + 공개 전 점검(G14)
- **v2.28**: STACK-OPTIONS.md 참고 카탈로그: 잘 알려진 스택 선택지 정보 제공(강요 아님) + 검증 필터로 갱신
- **v2.27**: 인터뷰 §0 '동기' 축: 왜 만드나(수익/업무/학습/취미/요청)로 완성기준·성공지표·수명·검증강도 조율
- **v2.26**: 범용화 패스: 권한 기본값에서 특정 스택 제거(보편 명령만) + 인터뷰가 스택·환경 알면 반영 + 세션 길이 관리(/compact) + 환경별 사용(Windows WSL)
- **v2.25**: 멀티 디바이스 핸드오프: 여러 환경을 commit/push↔pull로 오가며 이어 작업
- **v2.24**: 권한 기본값(settings.json): 안전=자동·상태변경=확인·위험=차단(보수적) + guard.sh 2차망
- **v2.23**: PLAN 인덱스(INDEX.md)로 100개+ 한눈에 + 완료분 archive 보관
- **v2.22**: PLAN/PRD 생성·최종수정 날짜 메타 헤더(파일명 안 바꿔 git·링크 보존)
- **v2.21**: 배포 함정 '로컬≠커밋' git status/show 점검(미커밋 의존성으로 CI 빌드 깨짐 방지)
- **v2.20**: 멀티에이전트 두 형태 구분(한 세션 오케스트레이션 vs 여러 세션) + 동시 작업 충돌 방지
- **v2.19**: 완료 계약(Goal Contract): done/blocked/uncertain으로 끝없이 돌거나 애매하게 닫힘 방지
- **v2.18**: AI·외부 생성 데이터 검증(출력 신뢰 금지, 받는 즉시 구조 검증)
- **v2.17**: 컴포넌트 연결 검증(A출력=B입력) + em-dash 사전 방지
- **v2.16**: 외부 리뷰 선별 반영(가드 인터셉터 강화·로드맵 복구 우선)
- **v2.15**: UI/UX 감성·차별화 축 + 입문자 스택 추천
- **v2.14**: 자연어 의도 연결(명령어 안 외워도 됨) + 비가역 Echo-back 확인
- **v2.13**: 검증 라우팅(작업 유형별 골든셋) + 회고(반복 마찰 카운트→격상)
- **v2.12**: 결정 보조(트레이드오프·가역성·추천으로 사람 결정 도움)
- **v2.11**: 로드맵 안전장치(opt-in): 단계 추적·세션 재개(/resume)·이탈 감지·미정[?] 처리
- **v2.10**: 상업 리스크 흡수(비용·법규·전환) + 입문자 배려(용어 풀이·모름 안내)
- **v2.9**: 다역할 서비스 지원 (역할별 기능·사용자 여정·화면 구체성)
- **v2.8**: 인터뷰 질문을 선택형(번호+화살표)으로, 조기 개발 방지, 진행 표시·되돌리기
- **v2.7**: "서늘한 질문" + 가치·검증 축 (누가 왜 값을 치르나)
- **v2.6**: 사전 준비물 문서, 표기 정리
- **v2.5**: 공개 창고 모델 (degit 한 줄 설치)
- **v2.3**: verify.sh 스택별 레시피 + 운영 런북(opt-in)
- **v2.2**: 인터뷰 6축 → 11축, 깊이 선택
- **v2.0~2.1**: 멀티에이전트·HITL·골든셋 의미 검증 게이트
- **v1.0**: 최초 릴리스 (루프·인터뷰·가드레일·게이트)

---

## 라이선스
<원하는 라이선스: 예: MIT. 미정이면 비워둬도 됨>

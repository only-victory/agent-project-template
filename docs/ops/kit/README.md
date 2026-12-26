# kit: 보편 강제 스캐폴딩 (정책을 "실행되는 게이트"로)

`agent-loop`/`harness`가 *말*이라면 이 kit은 *게이트*다. 핵심은 단 하나의 보편 진입점.

- **verify.sh**: 이 레포의 "통과" 정의(스택 무관). 에이전트·CI·사람이 *같은 한 줄*을 호출.
- **훅·권한은 kit에 사본을 두지 않는다**: 정본은 `.claude/hooks/guard.sh`·`.claude/settings.json`. 위험·비가역 명령 차단(PreToolUse, exit 2). *[Claude Code 어댑터]* (v2.50: kit 사본이 v2.47·v2.49 수정을 못 받아 폐기)
- **qa.sh**: 검사를 감싸 돌린다(v2.54). 출력은 `.qa/`에 두고 대화에는 요약 한 줄과 실패 내용만. 시작 전 필요한 값 점검(`--need`), 건너뛴 검사는 미검증으로 표시(`--no-skip`이면 실패), 실행마다 걸린 시간 기록(`stats`). 쓰는 법은 파일 머리 주석.
- **ci.example.yml**: (1)미완성 바인딩 차단 (2)verify 실행. *[GitHub Actions 어댑터: 교체 가능]*

## 설치
1. `verify.sh` → 루트, 실제 검사 명령으로 채움, `chmod +x verify.sh`.
2. 이 템플릿의 `.claude/hooks/guard.sh`·`.claude/settings.json`을 같은 경로로 그대로 복사 (둘 다 커밋).
3. `ci.example.yml` → `.github/workflows/verify.yml` (또는 쓰는 CI로 이식).
4. `AGENTS.md` §2를 **"통과 = `./verify.sh` exit 0"** 한 줄로 단순화.

## 왜 보편적인가
스택이 바뀌어도 게이트는 안 바뀐다: 바뀌는 건 `verify.sh` 안의 명령뿐.
훅/CI는 얇은 어댑터라 도구·플랫폼에 맞게 갈아끼운다. 강도 설계 근거 = `harness-design.md`.

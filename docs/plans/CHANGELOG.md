# CHANGELOG

## v2.55.0: 2026-12-27
### 감싸면 통과했다: guard.sh 래퍼·여러 줄 구멍 메움 + 시험 목록 상주
- 배경: 12/27 월간 점검 첫 실행. guard.sh에 감싼 위험 명령 19종을 넣어 9종 통과 확인, 추가로 예약어·eval·여러 줄 27종 중 14종 오판 확인. 사용자 질문("물어보기 줄인 것 때문인가") → 무관, v2.50부터 있던 구멍. 사용자 승인 후 반영
- 변경:
  · `.claude/hooks/guard.sh` 4): 판정을 `check(자리)` 함수로 묶음. 구간 첫 말이 래퍼(sudo·doas·su·env·command·builtin·exec·eval·nohup·time·nice·ionice·chrt·taskset·xargs·parallel·timeout·stdbuf·flock·setsid·noglob·caffeinate·watch·busybox)·셸(sh·bash·zsh·dash·ksh·fish)·예약어(do·then·else·elif·if·while·until·!)면 뒤 토큰 중 rm·find·git·chmod·chown·chgrp·dd·mkfs* 자리마다 판정
  · `guard.sh` 1)~3): JSON의 `\n`을 공백이 아니라 줄바꿈으로 꺼냄(줄마다 명령). 줄 끝 역슬래시는 이어 붙임. `\r`은 공백. 파이프·SQL·포크 폭탄 검사는 한 줄로 편 사본(flat)으로 그대로
  · 신규 `.claude/hooks/guard-cases.txt`(막아야 함 61·통과해야 함 28), `.claude/hooks/guard-test.sh`(훅과 같은 JSON 입력, exit 값만 비교, 명령은 실행 안 함, 0건이면 실패)
  · `docs/ops/kit/gates.sh`: 게이트 4종 뒤에 guard-test 한 줄(파일 없으면 건너뜀). verify.sh·CI 2종이 자동으로 따라옴
  · `HOOKS.md`: guard.sh 고치면 목록에 경우를 더하고 시험을 돌린다
- 검증: guard-test dash·bash 89/89, 이전 guard.sh는 같은 89종에 66/89(틀린 23종은 전부 "막아야 함"), 1회 약 1.2초. dash -n, gates.sh exit 0
- 미검증: macOS 기본 awk(BWK). v2.50 때는 쟀지만 이번 환경엔 mawk뿐. guard-test.sh가 약해진 훅에서 exit 1을 내는지는 직접 재지 못함(이 환경이 .claude 파일 복사 명령을 막음). 대신 이전 훅을 같은 목록에 돌려 23종이 틀리는 것으로 확인. Windows(Git Bash) 미검증
- 다음: Windows에서 Git Bash 없으면 훅이 PowerShell로 돌아 조용히 빠지는 문제(문서 근거만 있음, 실측 전). session-metrics의 SessionEnd 1.5초 제한

## v2.54.0: 2026-12-27
### 규칙은 이미 있었고, 고친 건 스크립트였다: qa.sh 도입
- 배경: 실사용 레포 12/26 실측(기능별 검사 13~96분, 전체 화면 시험 357건 workers 1로 39~49분, 헛실패 재실행 23분, 권고 뒤 전체 재실행 32분, verify.sh 18회/커밋 5회, 전체 1번 출력 1,964줄 약 20만 자). 같은 날 그 레포에서 스크립트로 고쳐 출력 약 30줄·사전 점검 6초 확인. 부수 발견: 늘 건너뛰던 시험이 4일간 낡음, 막힌 실행의 정리 단계가 다른 실행의 시험 자료 8건 삭제, 시험·운영이 같은 프로젝트를 이름 앞글자로만 분리. 사용자 지시로 템플릿 반영
- 변경:
  · 신규 `docs/ops/kit/qa.sh` (POSIX sh + awk): `run <이름> [--need 변수]... [--no-skip] [--tail N] -- <명령>` / `last [N]` / `stats`. 기록 `.qa/<이름>-<시각>.log`, 이력 `.qa/history.tsv`. exit는 명령 값 그대로, 값 없음 2, --no-skip인데 건너뜀 있으면 1. 건너뜀은 기록의 마지막 "<숫자> skipped|건너뜀"
  · `agent-loop.md` ④: 검사 단계 블록 재작성(커밋 직전에만, 배포 전 건너뜀 없음, qa.sh로 실행, 멈춘 검사). 실마찰 괄호 2개와 §1-3 곁가지 줄을 줄여 상시 로드 33,250 → 33,262자(+12자)
  · `settings.json` allow: `qa.sh last`·`last *`·`stats`·`run verify -- ./verify.sh` 정확히 4줄. PERMISSIONS.md에 "감싸 실행하는 도구는 통째로 열지 않는다"
  · `.gitignore`: `.qa/`
  · `/verify`: qa.sh로 실행. `/retro`: `qa.sh stats`로 검사 시간 확인
  · `kit/README.md` qa.sh 소개, `recipes/README.md` 3줄(검사 아닌 파일 제외, 하나씩 실행의 비용과 동시 실행 전제, 정리 코드 안전장치)
  · `ops-runbook.template.md` §1-1: 시험·운영 분리 단위는 프로젝트(계정)
- 검증: qa.sh 15케이스 dash·bash 모두 15/15(통과 시 대화 1줄·기록 2,001줄, 실패 시 exit 전달과 마지막 N줄, 값 없으면 0초에 끝나고 명령 미실행, 건너뜀 68건 표시, --no-skip exit 1, 이름·인자 오류 exit 2, 공백 든 인자 보존, 없는 명령 127). ShellCheck warning+ 0, dash -n 전체, gates.sh exit 0, settings.json 파싱, em-dash 기존 예외 1곳만
- 미검증: macOS 기본 awk·date에서의 qa.sh 동작(이 환경에 없음. 쓰는 기능은 POSIX 범위와 `date +%s`). Playwright·pytest 실제 출력으로 건너뜀 개수를 세어 보진 않음(꼴만 맞춤). Claude Code에서 새 allow 4줄이 실제로 안 묻는지
- 다음: v3(업데이트 경로, 명령 → 스킬, 상시 로드 축소). 샌드박스는 실사용 시험 뒤

## v2.53.0: 2026-12-24
### 하루 개발의 절반이 검사였다: 검사 단계·권한 ask 축소·가짜 통과 제거·배포 순서
- 배경: 실사용 레포(사내 서비스) 12/16 기록 실측(검사 약 4h/9h, 화면 테스트 91회 2h45m, 멈춘 실행 7회가 40%), 12/17 권한 질문 과다, 12/17 시험 서버·배포 문서 논의, 12/24 용어 144개 대조(반영 41·추가 9·제외 94). 사용자 승인 후 반영
- 변경:
  · `agent-loop.md` ④: 검사 단계 4줄 + 멈춘 검사 규칙(3배·제한 시간 약 1분). §1-3: 곁가지 일은 다른 세션에서
  · `prd.template.md` §5 ②: 가장 가벼운 검사로 증명, 화면 테스트는 핵심 동선 3개 안팎
  · `verifier.md`: 재검증은 고친 부분만(다른 곳은 verify.sh가 잡음)
  · `settings.json` ask: `git add*`·`git commit*`·`git merge*`·`mv*`·`cp*`·`mkdir*` 제거(allow로 옮기지 않음: 기본 모드는 평소처럼 묻고 자동 모드는 분류기 판단). `Bash(git push *)` 추가(기존 `Bash(git push)`는 인자 없는 push만 잡았음). PERMISSIONS.md 표·원칙, run.md 커밋 안내 갱신
  · 레시피: web-node `npm test --if-present` → `npm test`, gas-clasp·static-web의 `2>/dev/null || echo` 제거, recipes/README 예시·주의 갱신, web-node에 화면 테스트 위치·제한 시간 주석
  · `golden-set.md`: G12 +1줄(고치기 전 실패 확인), G14 세부 질문 4줄을 제자리로, G15-G19를 코드 블록으로 닫음. `bugfix.md` 1줄
  · `intent-routing.md`: `<example>`을 표 아래로
  · `ops-runbook.template.md`: §1-1 배포 순서 신설(번호를 밀지 않으려 1-1로: /incident가 §3·§5를 가리킴), §4에 "안 돌아오는 것". `ops-init.md` 1줄
  · `install.sh`: `cp -rn` → `cp -Rn` (새 ShellCheck SC2336 경고. 동작 같음)
- 검증: ShellCheck warning+ 0, dash -n 전체, gates.sh exit 0, settings.json 파싱, 상시 로드 33,250자(v2.52 32,396자, 기준 40,000자), em-dash 기존 예외 1곳만, 코드 블록 짝 맞음. 레시피 실패 경로 실측: 테스트 없는 package.json에서 `--if-present` exit 0 / `npm test` exit 1, 테스트 있으면 exit 0
- 미검증: 권한 변경 뒤 Claude Code가 실제로 덜 묻는지는 이 환경에서 못 돌림(공식 문서 근거: ask 규칙은 모든 모드에서 물음). 검사 단계 규칙의 시간 절감 효과는 아직 숫자 없음: 실사용 레포에서 재측정 필요
- 다음: 샌드박스 자동 허용 모드 실사용 시험 후 검토. v3(명령 → 스킬, 상시 로드 축소, `<example>` 정리)는 그대로

## v2.52.0: 2026-12-11
### Claude Code는 AGENTS.md를 같이 읽지 않았다: 최신 도구 대조 + v2.51 잔여
- 배경: 사용자 요청으로 Claude Code·Gemini CLI·Codex 최신 문서와 대조 검토(2026-12-11). 틀린 안내 3건 + 낡은 구조 확인, 사용자 승인 후 반영
- 변경:
  · 신규 `AGENTS.md`: 기존 CLAUDE.md 본문 이동(머리말만 "모든 도구 공통 정본"으로 교체, 로드 카나리는 Claude 전용이라 CLAUDE.md로)
  · `CLAUDE.md`: `@AGENTS.md` + Claude Code 전용 2줄(로드 카나리, 명령·훅·권한 위치). import 깊이 CLAUDE→AGENTS→docs 2단(한도 4단)
  · 참조 갱신: prd.template 2, handoff-guide, doc-sync 3, ui-tokens, model-calibration 3, kit/README, gas-clasp.sh, ops-init, agent-loop 3, memory-context 2, ci.example.yml(미완성 슬롯 검사 대상), apply-loop 2, CLAUDE.template, README 5, GETTING-STARTED 6
  · 틀린 안내 수정: GETTING-STARTED §3·§9("둘 다 읽는다"·cp 복사 권장 삭제, 도구별 읽는 파일 표기, Gemini CLI는 context.fileName 설정 안내), docs/ops/README 4줄(없는 루트 AGENTS.md·삭제된 kit 사본·spec-interview 상시 로드 오기), HOOKS.md("Claude Code 전용" → Claude에만 배선, 타 도구 미검증)
  · `setup-check.sh`: 슬롯 검사 대상 AGENTS.md, 무게 측정은 @import 재귀 추적. 31,946 → 32,396자(약 8.1k 토큰)
  · 신규 `docs/ops/kit/gates.sh`: 게이트 4종 목록 정본. verify.sh·kit/verify.sh·verify.yml·weekly-audit.yml이 호출. settings.json allow에 `Bash(sh docs/ops/kit/gates.sh)`. guardrails "게이트 목록 한 곳" 줄·AGENTS §2·ci.example 주석을 gates.sh 기준으로
  · `prd.template.md` 머리 "상위 문서" 칸, `/blueprint` 3단계에 채우기 지시. plan-status 판정 영향 없음 확인(템플릿 복사본이 착수로 정상 판정)
  · `guardrails.md` 대화 어투 +1줄: 쉬운 말(ASD-STE100 일부)
- 검증: ShellCheck warning+ 0, dash -n 전체, gates.sh exit 0, 실패 경로 2종 exit 1(필수칸 빈 착수 PLAN → spec-gate, 버전 불일치 → consistency-gate), verify.sh 전파 exit 1, settings.json 파싱, 낡은 참조 grep 0, em-dash 기존 예외 1곳만
- 미검증: original-awk(BWK) 재실측은 이번 환경에 설치 불가로 생략. awk를 쓰는 plan-status·guard는 이번에 안 바뀜. Gemini CLI의 AGENTS.md 내 @import 처리, Windows에서 Git 없이 sh 훅이 도는지
- 다음(v3): 명령 → 스킬, 상시 로드 축소, `<example>` 정리, 타 도구 훅 배선 실측

## v2.51.0: 2026-09-29
### 같은 판정을 네 곳이 따로 하고 있었다: 감사 2순위 + 외부 검토 반영
- 배경: v2.50 감사 잔여 + 외부 검토 3건(stop 훅 범례 오탐, session-start 경로·착수, .gitattributes). 검토 결과 셋 다 실마찰. 근본 원인은 상태 판정 로직 4벌(형제 누락 6회째)
- 변경:
  · 신규 `docs/ops/kit/status-vocab.conf`: IN_PROGRESS·BLOCKED·PLAN_CLOSED·RELEASE_CLOSED·EXCLUDE. ERE, 대소문자 무시, `\s` 대신 공백+`*`
  · 신규 `docs/ops/kit/plan-status.sh`: POSIX sh + awk. 출력 `경로\topen\tclosed\tblocked\t상태값` 또는 `경로\tnostatus`(PLAN-·RELEASE-만). 어휘 파일 없음·빈 항목이면 exit 1
  · `spec-gate.sh`·`golden-gate.sh`: python 본문의 어휘·파싱 제거, plan-status.sh 출력만 소비. 26개 픽스처 결과 v2.50과 동일(diff 0)
  · `stop-verify-gate.sh`: 판정기 사용(범례 오탐·한글 누락 해소), 판정기 실패 시 exit 2, `git status --porcelain -z`로 공백 경로·이름 변경 처리. 9케이스 실측(템플릿 원본 0, 한글 착수 흔적 없음 2, 검증 후 무변경 0, 공백 경로 수정 2, 완료만 0, 어휘 없음 2, stop_hook_active 0, 공백 경로 이름 변경 2, docs·md만 0). dash·BWK awk 동일
  · `session-start.sh`: ROADMAP*.md 탐색(루트 → docs/specs → docs/plans, docs/ops 제외), 진행/막힘 PLAN 최대 5줄(판정기), 판정기 실패 경고, /run 원장 "다음 착수" 마지막 줄, 원장 제외 마지막 `## ` 제목, HANDOFF 갱신 뒤 커밋 수. 항상 exit 0. 템플릿 원본에서 예시 행 주입 없음 확인
  · 신규 `.gitattributes`: `*.sh text eol=lf`. README Windows 절에 기존 클론 1회 조치: `git ls-files -z -- '*.sh' | xargs -0 rm -f && git checkout -- '*.sh'` (renormalize는 작업 폴더 CRLF를 못 고침: autocrlf=true 재현으로 실측. 다른 파일 수정 보존·guard 통과 확인)
  · 문서: CLAUDE.md §2, golden-set.md, guardrails.md, HOOKS.md 설명을 conf·판정기 기준으로
- 검증: ShellCheck warning+ 0, sh -n 전체, 게이트 4종 exit 0, guard 51/51(dash·bash·BWK), setup-check 31,946자, settings.json 파싱, em-dash 기존 예외 1곳만
- 미검증: Windows 실기기(Git Bash) 재현은 못 함. Linux에서 core.autocrlf=true로 근사
- 다음(v2.52): 게이트 단일 진입점(verify.sh·verify.yml·weekly-audit), PLAN 상위 문서 링크

## v2.50.0: 2026-09-29
### 막는다던 가드가 22개 중 15개를 통과시켰다: 감사 1순위 반영
- 배경: v2.49 전수 감사(ShellCheck 0.11.0 POSIX 모드, dash·bash 실행, 실제 JSON 훅 입력 22종). High 3건 = 권한 격리 층
- 변경:
  · `.claude/hooks/guard.sh` 전면 재작성(토큰 판정). ① awk로 JSON command 값만 추출, 실패 시 원문 전체 검사(과차단 쪽으로 실패) ② 인용부호 제거·공백 통일 ③ 구간 분리 전 검사: curl/wget→셸 파이프, DROP TABLE/DATABASE/SCHEMA·TRUNCATE, 포크 폭탄 ④ 구간별: sudo·env·xargs 등 래퍼 건너뛰기, rm(재귀 옵션 모든 표기 + 루트·홈·상위·현재 전체·시스템 디렉터리 대상), find(위험 경로 + -delete 또는 -exec/-execdir/-ok 뒤 rm), git push(-f 계열 옵션 토큰·--force*·+refspec), git reset --hard, git clean -f, chmod/chown/chgrp -R 시스템·홈 대상, mkfs, dd if=/of= ⑤ 스테이징 비밀 파일 검사(v2.47) 유지, 검사 대상을 payload에서 command로 좁힘
  · 실측: 차단 33 + 통과 18 = 51종. dash 51/51, bash 51/51, original-awk 20231127(BWK, macOS 계열) 51/51. ShellCheck warning+ 0. 100회 1.81초(1회 약 18ms)
  · `docs/ops/kit/hooks/guard.sh`·`docs/ops/kit/settings.json` 삭제(kit/settings는 PreToolUse 훅 1개뿐인 초기 버전이라 allow/ask/deny 전무). 참조 갱신: kit/README 2곳, apply-loop.prompt.md:34, harness-design.md 58·71·86, README 151
  · `.claude/settings.json` deny: `git push*--force*`·`git push*-f*` → `git push -f*`·`git push --force*`·`git push * -f*`·`git push * --force*`·`git push * +*` (fnmatch 근사로 정상 push 3종 통과·강제 4종 차단 확인)
  · `guardrails.md` 게이트 설계 원칙 +2줄: 토큰 판정, 로직 단일 위치
- 미검증: settings.json glob 해석은 Claude Code 실매처가 아니라 fnmatch 근사. guard.sh는 셸 구문을 완전히 해석하지 않는다(eval·변수 간접 참조·base64 디코딩 실행 같은 난독화는 못 잡음). 이건 1차 방어선(settings)과 사람 승인이 맡는다는 전제
- 남은 감사 항목(2·3순위): session-start 4건, stop-verify-gate 범례 상시 매칭, .gitattributes, 게이트 목록 3벌, PLAN 상위 링크

## v2.49.0: 2026-09-29
### 읽기 전용이라던 규칙이 삭제를 통과시켰다: /doctor 실측 반영
- 배경: 사용자가 Claude Code에서 `/doctor` 실행. 정리 제안은 사용자가 "No"로 거절(템플릿 레포를 /doctor가 직접 고치면 듀얼 CHANGELOG·게이트·zip 루틴을 건너뛰므로) → 같은 내용을 이 판에서 루틴대로 반영. 권한 기본 모드 auto(전역) 제안은 거절 유지(비가역=사람, 구멍 막기 전 문턱 낮추기 금지)
- 보안 (실사고급):
  · `.claude/settings.json` allow: `X*` 접두 매칭 15개 → `X` + `X *` 쌍으로. `sh*gate.sh` → `sh docs/ops/kit/*-gate.sh`(/doctor 미탐지, `shred` 매칭 구멍)
  · ask 추가 8개: find `-delete`·`-exec`·`-execdir`·`-ok`·`-fprint`, git diff/log/show `--output`
  · `guard.sh` deny에 `find (/|~|$HOME|..) ... (-delete|-exec(dir)? rm)` 추가. 실측 10종: 루트형 삭제 4종 차단, 읽기 find·-exec grep·./build 삭제(→ask 몫) 통과, 기존 rm -rf·force push 차단 유지
- 트립와이어: 단위 바이트 → 글자. LIMIT_KB=70 → LIMIT_CHARS=40000. 현재 31,343자(약 7.8k 토큰). 측정 실패 시 통과 아님(fail-closed). 고장 케이스(기준 1000자)로 빨개짐 확인
- /doctor 정리 반영: CLAUDE.md v2.42 이력 문단 삭제(Check 3) / memory-context §2·§2-1·§4 → `docs/ops/handoff-guide.md`(Check 4, 절 번호 유지). 참조 갱신: handoff.md 2곳, resume.md, spec-interview.md:207, README, GETTING-STARTED
- 문서 정합: guardrails 게이트 설계 원칙에 "권한 사전 허용은 명령 경계까지" 1줄, PERMISSIONS.md에 "규칙 쓰는 법" 절
- 정정: 이전 토큰 수치(v2.36 "2.4만", v2.42 "4만", v2.46 "62KB")는 바이트÷4 추정이라 한글에서 2~3배 과대. 이력은 고치지 않고 여기 정정만 남김
- 미검증: `echo *` allow가 셸 리다이렉트(`echo x > file`)까지 허용하는지는 Claude Code 매칭 규칙 확인 필요(이번엔 판단 보류). 새 허용 규칙 문법(`X *`)이 사용자 Claude Code 2.1.28x에서 의도대로 동작하는지 실사용 확인 필요

## v2.48.0: 2026-09-18
### 철학은 맞았고 형식이 어긋나 있었다: 공식 프롬프팅 가이드 대조 반영
- 기준: platform.claude.com 프롬프팅 베스트 프랙티스(현행) + code.claude.com 메모리 문서. 검색·fetch로 원문 확인
- 판정 요약: Role 누락 / Context 우수(과다) / Instructions 순차 ✅ / Constraints 부정형 과다 / Examples 태그 미사용 / 길이 경계(agent-loop 194줄) / 강조 과잉 / 자기검증 지시 없음 ✅ / 긴 실행 압축 문장 누락 / 파생 정보 슬롯
- 변경:
  · F1 `CLAUDE.md` 역할 2줄 신설
  · F2 멈춤 조건 단일화: CLAUDE.md §1은 §1-3 참조로, agent-loop §1-3 ②에 "비용 상한" 흡수, run.md 동기화
  · F3 agent-loop §1-2↔§1-3 위치 교정(본문 무변경)
  · F4 문장 전체 볼드 72쌍 제거(7파일). [MUST]/[SHOULD] 태그 유지. 부정형→긍정형 8건 손수 재작성(§1-2 인용 기준·§1-3 전진·대화 어투 2·게이트 원칙 2·검증 문장 1·멈춤 문장 1)
  · F5 `<example>` 태그 4개 신설(bad/good 쌍)
  · F6 agent-loop §1-3에 컨텍스트 압축 대응 1줄
  · F7 agent-loop 도입부 v2.42 연혁 → 규칙 1줄. CLAUDE.md §3 레이아웃 슬롯 안내 수정
  · 이모지 헤더 제거(CLAUDE.md·agent-loop)
- 검증: 볼드 짝 무결성(7파일 홀수 0), 게이트 4종 exit 0, 트립와이어 63KB, em-dash 신규 0
- 한계: 부정 지시 66→63. 나머지 긍정형 전환은 규칙 손댈 때마다 점진
- 보류: path-scoped rules(공식 기능) 문법 확인 후 v2.49 후보

## v2.47.0: 2026-08-31
### 긴 호흡은 끊겨도 이어져야 긴 호흡이다: /run 체크포인트 + UX 독립 채점
- 배경: 2026-08-31 동향 검색(긴 실행 에이전트 패턴·UI/UX 방법론). v2.46 동향 대조는 반복하지 않음
- 변경:
  · `run.md`: 재개 규칙(HANDOFF `## /run 진행 원장`의 "다음 착수"), 기능마다 정렬 재독(L0·PLAN 파일 재독, 요약 기억 금지), 체크포인트(로컬 커밋 + 원장 1줄, 서식 명시), 늦은 승인 후 원장·git status 재확인, 커밋 권한 안내
  · `verifier.md` UI 라우트: 실제 렌더 필수(불가 시 "판단 불가"), G6~G7d 채점, G7a 참고 시안 대조(없으면 Hold), G6 동선 직접 밟기
  · `validate.md`: UI 유형이면 verifier 위임 + "UX 채점자: verifier" 표기. 위임 불가 환경은 "자기 채점(독립 검증 아님)" 명시
  · `agent-loop §1-3`: 체크포인트 기능 단위·정렬 드리프트 방어 [MUST] 2줄
  · `guard.sh`: commit/push 시 `git diff --cached --name-only`로 .env·pem·key·p12·pfx·credentials·secrets 검사, 발견 시 exit 2. 기존엔 명령 문자열만 검사해 스테이징 파일은 구멍이었음
  · `PERMISSIONS.md`: commit ask 유지하되 /run 시 세션 단위 항상 허용 가능 근거(guard.sh 2차망) 명시
- 검증: guard.sh 5종 실측(.env 스테이징 차단 / 제거 후 통과 / .pem 차단 / 비커밋 명령 미검사 / force push 기존 차단 유지). 게이트 4종 exit 0. HANDOFF는 v2.44부터 게이트 EXCLUDE라 원장 표의 "Done"이 golden-gate에 오탐되지 않음 확인
- 보류: 참고 사례 벤치마킹 루브릭, Agent UX 패턴(조건부), 디자인 카탈로그 스킬
- 미검증: /run이 실제로 세션 단절 후 원장에서 정확히 재개하는지, verifier가 렌더 수단을 실제로 확보하는지(정적 HTML·dev 서버 환경차)는 실프로젝트 1회 완주 필요

## v2.46.0: 2026-08-31
### 경고등은 첫 시동에 울렸다: 6층 하네스 대조 + 컨텍스트 트립와이어
- 배경: Harness Engineering 6층 참고자료 + 2026-08 동향 검토 요청. 웹 검색으로 동향 확인(harness engineering·SDD)
- 6층 대조: Guides·Loop·Sensors·Memory 강함 / Permissions 중간(tool budget 기계화 없음) / Observability 얇음(cost tracking·trip wire 없음). Observability 공백은 v2.42 실사고와 일치
- 동향 대조: 방향 유지 판정. §3.2=Hashimoto 전제, verifier=SDD 별도 검증 에이전트 패턴, spec-anchored 입장 일치. Thoughtworks 경고(명세 검토 부담)는 /blueprint에 유효
- 변경(A): `setup-check.sh` 컨텍스트 무게 트립와이어. import 총량 + CLAUDE.md 합산, 기준 초과 시 경고 + 최대 파일 지목 + 지연 로딩 안내
  · 첫 실측: 60KB 기준에 62KB로 즉시 발동. 원인 agent-loop.md 17→21KB(이번 세션 §1-1·1-2·1-3). 기본 상태 발동 = 경고 피로 위험 → 기준 70KB로 실측 앵커링(주석에 근거 명시)
- 보류(B·C): BACKLOG #9 검토 체크리스트(승격 조건·사각지대 경고 필수), #10 수용 기준 형식(판정 불가 사례 발생 시). #11 agent-loop 다이어트 신규 등록
- 미검증: 70KB 기준이 적정한지는 다음 성장 시 재발동 여부로 판정. 트립와이어가 실제로 "고치는 행동"까지 이어지는지는 사람 몫

## v2.45.0: 2026-08-27
### 한 기능 끝나면 멈추는 건 규칙이 없어서다: 3층 트리 + 연속 실행
- 배경(실마찰): 긴 호흡 개발이 안 됨. 기능 1개 후 정지. 실로그에서 3층 트리를 즉석 발명하는 장면 확인
- 신설:
  · `.claude/commands/blueprint.md`: 문서 트리 선설계 명령(코드 금지, L0→L1 승인→L2 필수3칸 전부→spec-gate 일괄→착수가능/대기 구분 보고)
  · `.claude/commands/run.md`: 연속 실행 명령(사이클: PLAN→구현→verify→validate→Done→1줄 보고→다음)
  · `docs/specs/areas/area.template.md`: L1 영역 구조 문서(상태 필드 없음, 게이트 대상 아님: 기능별 수용기준은 L2 PLAN 소관)
  · `agent-loop §1-3`: 연속 모드 정본. 멈춤 조건 4개 한정, 그 외 확인 대기 금지. 검증 생략 아님 명시. unattended와 구분
  · CLAUDE.md §5에 진입 한 줄
- 재사용: "무엇/어떻게/수용기준" = 기존 필수 3칸 그대로. L2는 prd.template 재사용. 신규 게이트 없음(영역 문서는 구조 문서라 게이트 불필요 판정)
- 토큰: 신설 지침 전부 명령 파일(비-import). agent-loop 추가분만 상시(약 0.9KB)
- 미검증: /blueprint→/run 전체 사이클을 실프로젝트에서 1회 완주해야 검증됨. [?] 건너뛰기·배치 질문이 실제로 흐름을 안 끊는지 관찰 필요

## v2.44.0: 2026-08-12
### 게이트가 추측하면 데이터 파일이 계획서로 오인된다
- 배경(오탐 신고): HANDOFF.md 제목 "인수인계: itsales.infra 착수"가 spec-gate에 걸려 필수 3칸 요구받음
- 재현 검증: 신고 3개 주장 전부 코드 원문으로 확인(폴백 실재·"착수" 매칭·EXCLUDE 누락). 추가 발견 2건: RETRO.md 같은 계열 누락, 뭉실 세션의 Draft 오탐도 같은 폴백이 원인
- 변경:
  · spec-gate·golden-gate EXCLUDE += HANDOFF.md, RETRO.md (형제 동시 수정)
  · spec-gate 본문 폴백 폐기 → 상태 필드 없는 PLAN-·RELEASE- 이름 파일은 명시 FAIL("상태 필드 추가하라"), 그 외 이름은 스킵. 추측 제거 + fail-closed 유지 양립
- 검증: 6종 케이스 실측(사고 재현 통과 전환·RETRO 오탐 부재·상태 없는 PLAN 명시 FAIL·기존 FAIL 유지·비PLAN 스킵·정상 상태 양 게이트 OK)
- 미검증: 신고된 실제 프로젝트(itsales.infra)에 적용해 재발 없는지는 그쪽에서 확인 필요

## v2.43.0: 2026-08-12
### 산문 규칙과 대화 규칙은 다른 파일이다: 문체 가이드 이원화 반영
- 배경: 사용자 제공 문체 가이드(금지 16종·연결·용어·인물·출처) 반영 요청
- 판정: 통째 import 부적합. 근거 3개: 산문 전용 규칙 다수(개조식 대화와 지향 상이), 3,700토큰 상시 부담(v2.42 절감 잠식), v2.42 판정 기준("특정 상황 전용은 import 금지") 해당
- 변경:
  · A: `guardrails.md` 대화 어투 절에 [MUST] 2줄 추가: 단언 가능하면 단언(이중 완곡 금지) / 형식 종결·결산 라벨·재정리 금지
  · B: `docs/specs/writing-style.md` 신설(5.4KB). 원문 충실 전사, em-dash는 §4 규칙대로 콜론 치환. 머리에 적용 범위(산출물 전용·대화 미적용)와 로드 방식(import 금지, 요청 시 읽기) 명시
  · CLAUDE.md 참조 블록에 포인터 1줄
- 제외(사유): 인물명·출처·인용구·접속사 규칙은 대화에 무의미, B 파일에만 존재. 구어체 동사 금지(박는다·가른다 등)는 대화에선 자연스러워 A에서 제외, 산출물(B)에만 적용
- 미검증: 실제 글 산출물 요청 시 AI가 writing-style.md를 빠짐없이 읽는지 확인 필요. 대화 어투 3줄이 과하게 딱딱한 응답을 만드는지도 관찰 대상

## v2.42.0: 2026-08-12
### 인터뷰는 끝났는데 매번 다시 앉는다: 지연 로딩 전환
- 배경(자체 점검 리포트): 세션 자동 로드 약 40,000토큰. spec-interview.md는 인터뷰 안 하는 세션에도 매번 로드
- 재검증(전 항목 실측):
  · /spec·/init-project·/retro·/escalate 명령 파일에 "docs/ops/X.md 절차대로" 지시 실재 확인 → 이중 부담 확정
  · agent-loop.md의 "지침 파일은 짧게 유지" 원칙 문장 실재 확인 → 원칙 자기위반 확정
  · 리포트가 예외로 남긴 roadmap.md 독자 검증: /resume에서만 전문 참조, 타 상시 문서는 개념([?] 미정)만 인용 → 같은 계열로 판정, 제외 대상에 추가
  · memory-context.md는 잔류 판정: session-start 훅이 "없거나 어긋나면 memory-context §1 절차로 확인"을 매 세션 폴백으로 지목 → 상시 필요성 실재
- 변경:
  · CLAUDE.md import 10개 → 6개 (spec-interview·retro·multi-agent·roadmap 제외)
  · 실측 절감: 51,194 bytes ≈ 12,800토큰, 자동 로드 총량 47% 감소 (97,644 → 56,239 bytes)
  · 안전장치 추가 안 함: intent-routing.md(잔류)가 자연어→명령 등가 연결 + 각 명령이 그 시점에 파일 읽음. 포인터 신설은 절감분 잠식이라 기각 (리포트 제안과 다른 판단)
  · agent-loop.md에 실마찰 기록 + 신규 지침 파일 생성 시 판정 기준 추가: "매 세션 필요한가, 특정 명령에서만 필요한가"
  · README import 개수 표기 10 → 6 갱신
- 가져오지 않은 것: verify.sh 빌드 분리(프로젝트별 결정), 세션 기록 디스크 정리·PC 부하(환경 문제, 템플릿 범위 밖)
- 알려진 한계: "로드맵 새로 짜줘" 류 자연어는 intent-routing 표에 직접 항목 없음. 실마찰 발생 시 라우팅 행 추가로 대응(§3.2 보류)
- 미검증: 실제 세션에서 /spec 자연어 진입 시 spec-interview.md를 빠짐없이 읽는지, 절감이 체감 속도로 이어지는지는 다음 실사용에서 확인 필요

## v2.41.0: 2026-08-12
### 산출물 어투는 있는데 대화 어투는 없었다
- 배경: "AI 응답이 서술형이라 AI스럽다"는 피드백
- 재검증: guardrails.md "산출물 표기" 범위가 "글·문서·UI 텍스트·코드 주석"으로 한정돼 세션 중 대화 자체는 미포함 확인. 완전 신규 영역(§3.2 판정 불필요)
- 변경: `## 대화 어투` 신설. 개조식 기본(명사형 어미), 공감성 서두 생략, 예외 조건(감정 예민 주제·서술형 요청 시) 명시
- 미검증: 실제 다음 세션들에서 개조식 적용이 체감상 자연스러운지, 과도해서 딱딱하게 느껴지진 않는지 확인 필요

## v2.40.0: 2026-08-12
### 맥락 없이 캐묻는 질문은 AI만 아는 질문처럼 느껴진다
- 배경(실사용 마찰): "/spec 인터뷰가 AI만 아는 질문을 하고 맥락 없이 물어봐서 이해하기 어렵다"는 입문자 피드백
- 재검증: `spec-interview.md` §1 "입문자 배려" 규칙(용어 괄호 풀이)이 있는데 §3 질문 가이드 원문이 그 규칙을 어기고 있음을 grep으로 확인. "멱등성"·"graceful degradation"·"어뷰징" 무설명 노출
- 판단: 용어 문제와 별개로 더 근본 원인은 "질문에 왜 묻는지가 없다"는 것. 용어를 다 풀어도 맥락 없이 던지면 여전히 AI만 아는 질문처럼 느껴짐
- 변경:
  · §1에 "맥락 먼저, 질문은 그다음" [MUST] 신설: 이유 한 문장 → 질문. 축 전환 시 "지금부터는 ○○을 정하려고 합니다" 안내
  · 실제 문답 예시(6축 엣지·실패 모드) 1개를 규칙 바로 아래 추가해 형식 시연
  · "이 규칙은 §3 질문 가이드의 문구를 그대로 따라 읽을 때도 적용된다" 명시: 가이드 원문 자체가 예외가 아님을 못박음
  · §3 본문 용어 5곳에 괄호 풀이 추가: 멱등성(§5), graceful degradation(§6), 롤백(§7), 어뷰징·kill-switch(§9)
- 패턴 관찰: "규칙은 있는데 그 규칙이 적용돼야 할 본문이 규칙을 안 지킴" ─ v2.39 형제 게이트 누락과 다른 층(문서 자기 자신)에서 같은 모양 재발. 다음에 새 축·새 게이트를 추가할 때 "이 추가분이 기존 규칙을 스스로 지키는가"를 점검하는 습관이 필요해 보이나, 코드(게이트)와 문서(가이드 원문) 두 층에서 각 1회씩이라 아직 §3.2 임계(3회) 미달로 규칙화는 보류
- 미검증: 이 수정이 실제로 "AI만 아는 질문 같다"는 체감을 줄이는지는 다음 /spec 실행에서 확인 필요

## v2.39.0: 2026-08-12
### 장치가 사람 눈보다 좁으면 사람이 장치가 된다: spec-gate 형제 누락 수정
- 배경(실사용 2차 사후검증): 같은 프로젝트가 v2.38 적용 후 CI 14초→6분 40초, 시험 1,030개 첫 실행 보고. 그 과정에서 5개 지적 중 4개는 이미 v2.38에서 해결됨을 대조 확인, 1개는 우리가 놓친 것으로 확인
- 재검증: `grep -n "In Progress" docs/ops/kit/spec-gate.sh` 실행 → `if "In Progress" not in s: continue` 리터럴 그대로 확인. golden-gate는 CLOSED 사전으로 이미 고쳤는데 spec-gate는 형제 게이트인데도 같은 수정이 전파 안 됨
- 변경:
  · `spec-gate.sh`: `IN_PROGRESS` 어휘 사전 도입(`In Progress|착수|진행\s*중|작업\s*중`). `status_value()` 도입해 golden-gate와 동일하게 앵커 없이 상태 필드 추출. 상태 필드 자체가 없는 구식 문서를 위한 폴백(본문 전체 검색)도 추가해 이중 안전판 확보
  · `guardrails.md` 게이트 설계 원칙: 어휘 사전화 원칙이 "Done 한 단어"가 아니라 모든 상태 리터럴에 적용됨을 명시(형제 게이트 누락 재발 방지 문구). "게이트를 고치면 실패 경로도 실측한다" 원칙 신설(저쪽이 5개 게이트를 일부러 깨서 빨개짐을 확인한 방법론 채택). 섹션 도입부에 RETRO 인용문 추가
- 가져오지 않은 것: stop-verify-gate를 켠 것은 opt-in 설계가 의도대로 작동한 사례라 템플릿 수정 대상 아님
- 정정(같은 턴 재검토): "내고 나서 검증했다는 정직 보고는 doc-sync 범위 내"라고 적었던 판단을 doc-sync.md 재확인 후 철회. doc-sync는 코드↔문서 불일치만 다루고 검증 순서(사전/사후)는 다루지 않음. `golden-set.md` 게이트 강제 절에 "검증 순서는 결과가 아니라 사실대로 적는다" 별도 항목 신설: 결과 표에 `검증 시점: 사전/사후` 명시
- 미검증: spec-gate의 새 IN_PROGRESS 사전이 그 프로젝트의 실제 표기(착수/진행 중 등 정확히 무엇을 쓰는지)와 일치하는지는 확인 안 됨. 다음 재검증에서 확인 필요
- 패턴 관찰: 이번이 두 번째로 "한 파일은 고치고 형제 파일은 놓침" 사고다(v2.36 UI 트랙 때도 아니지만 유사 계열). 향후 게이트 수정 시 "이 수정과 같은 패턴을 쓰는 다른 게이트가 있는가"를 점검 항목으로 두는 것을 고려할 만하나, 재발 1회로는 아직 규칙화 보류(§3.2)
- 추가(같은 날 전수조사): 78파일 x 14항목 전수조사 실시. 정상 12항목(import 10개 실재, 셸 18개 문법 통과, settings.json 배선 3종 실재, 골든셋 G번호 30개 무결, 버전 삼중 일치, CLAUDE.md 60줄, 게이트 4종 exit 0, spec/golden 상태 추출 로직 동일). 깨진 참조 의심 16건 중 14건은 런타임 생성 파일 또는 경로 표기 차이로 무혐의 판정
- 발견·수정: `docs/ops/kit/verify.sh`(이식용 시드)가 게이트 2종에 정체. 루트와 동일한 4종으로 동기화 + "정본은 루트" 주석. **형제 누락 3회째**(golden→spec 어휘, 루트→kit verify): retro 임계 충족으로 "게이트 수정 시 형제 파일 점검" 절차를 v2.40 후보로 승격(이번엔 §3.2 보류가 아니라 임계 도달)
- 판단 보류 1건: 최종 검토일 다수가 2026-06월인 것은 버그가 아니라 신선도 신호가 정직하게 작동 중인 것. 날짜만 갱신하면 거짓이 됨. 실제 재검토 여부는 사람 결정 대기

## v2.38.0: 2026-08-12
### 범위는 고쳤는데 어휘·앵커·정본은 안 고쳤다: v2.37 실전 사후검증 반영
- 배경(실사용 사후검증): v2.37을 실제 Flutter 프로젝트(RELEASE-*.md로 출시)에 적용해 돌린 세션 기록을 받음. 그 세션이 우리 v2.37을 재현·수정하는 과정 자체가 증거
- 재검증 결과: 4개 주장 중 3개 채택, 저쪽의 verify.sh diff·golden-gate diff·consistency-gate diff·CI diff를 직접 대조
  · 어휘: `re.search(r'(?i)(상태|status)\s*[:|]\s*done', s)` 영문 리터럴 고정 확인. "완료"·"제출"·"배포"·"출시" 못 잡음 재확인
  · 앵커: 저쪽이 직접 수정하며 겪은 함정("줄 맨 앞에만 걸려 있어서 중간 상태:를 못 봄")이지만 재사용 가치 있는 원칙으로 판단해 채택
  · 단일정본: 우리 `verify.sh`가 spec-gate·golden-gate 2개만 돌리고 `ci.example.yml`은 4개를 따로 도는 것 실측 확인. v2.37의 setup-check.sh 경고는 증상 완화였지 근본 수정이 아니었음을 인정
- 변경:
  · `golden-gate.sh`: CLOSED 사전을 문서 종류별(PLAN: done/완료, RELEASE: done/완료/제출/배포/출시)로 분리. 커스터마이즈 지점임을 주석에 명시. `status_value()` 정규식에서 `^` 앵커 제거
  · `verify.sh`: escalation-gate·consistency-gate 추가해 게이트 4종 전체를 정본으로 통합(기존엔 spec·golden 2개뿐이었음). 프로젝트 검사는 5)번으로 밀림
  · `ci.example.yml`: 개별 게이트 스텝 4개 제거, `sh ./verify.sh` 단일 호출로 단순화. block-unfilled-bindings 체크만 별도 유지(verify.sh 실행 전 조기 실패용)
  · `guardrails.md` 게이트 설계 원칙에 3개 항목 추가: 어휘 하드코딩 금지, 상태 필드 앵커 금지, 게이트 목록 단일정본
- 가져오지 않은 것(§3.2 재확인): `reports-baked-gate.sh`(프로젝트 전용 유료 리포트 캐시 검증), Flutter `flutter analyze && flutter test` 실행 스텝. 일반화 불가능
- 추가(같은 날 2차): 실전 세션이 자기 CLAUDE.md §2의 문서-코드 불일치를 고치는 걸 보고 우리 쪽을 전수 검색 → **같은 불일치가 우리에게도 있었다.** `CLAUDE.md §2`("spec-gate + golden-gate" 2종 서술, "PLAN을 Done으로 못 닫는다")와 `golden-set.md 게이트 강제 절`("PLAN-*.md를 Done으로 바꿀 때")을 v2.38 게이트 현실(4종 정본·RELEASE 포함·한글 어휘)과 정합시킴. "RELEASE는 배포가 아니라 제출 시점에 문다"는 시점 원칙 채택. 단 그쪽 사고 연혁("몇 달간 0개 통과"·"1.8.0+30")은 템플릿에 넣지 않음 ─ 남의 프로젝트 이력이 새 프로젝트마다 거짓 이력으로 복제되기 때문. 사고 교훈의 정본은 guardrails.md 게이트 설계 원칙과 이 CHANGELOG다
- 미검증: 이 v2.38을 그 실제 프로젝트에 다시 적용해 golden-gate가 그들의 실제 CLOSED 어휘·서식과 정확히 맞는지는 확인 안 됨. 우리가 넣은 어휘 사전(완료/제출/배포/출시)이 그들이 실사용으로 검증한 것과 같은 목록이라 재사용했지만, 다른 프로젝트는 또 다른 어휘를 쓸 수 있음 ─ 그래서 사전을 하드코딩하지 않고 확장 지점으로 열어둠

## v2.37.0: 2026-08-12
### 조용한 통과가 제일 나쁜 실패다: 게이트 4개 사고 재현·수정
- 배경(실사용 사고 리포트): 게이트 4종 중 2개가 파일 0개를 훑고 통과 판정. 리포트 근거: 실제 CI 로그·grep 결과·훅 파일 목록 대조
- 재현 확인(우리 v2.36 레포에서 직접 검증):
  · `spec-gate.sh`·`golden-gate.sh`: `glob.glob("docs/plans/PLAN-*.md")`로 확인. RELEASE-*.md 등 다른 이름은 스캔 대상에서 원천 제외됨을 실측
  · `consistency-gate.sh`: 버전 패턴 미검출 시 `echo SKIP; exit 0` 확인. 조용한 통과 재현
  · `.github/workflows/verify.yml`: 게이트 4종만 실행, `./verify.sh` 호출 없음 확인. 반면 `docs/ops/kit/ci.example.yml`(프로젝트용 권장 CI)은 verify.sh 호출과 block-unfilled-bindings까지 포함 확인 → 리포트의 "CI 14초" 원인 = 템플릿 자체 점검용 CI를 프로젝트에 그대로 씀
  · `stop-verify-gate.sh`: 리포트는 "발동 조건이 좁다"고 했으나 실측 결과 이미 `docs/plans/*.md` 전체를 스캔함(PLAN- 고정 아님). 진짜 원인은 훅 미배선(opt-in 기본값)뿐 → 리포트 절반만 정확, 나머지 절반은 재확인 후 기각
- 변경:
  · `spec-gate.sh`·`golden-gate.sh`: 스캔 범위 `docs/plans/*.md` 전체로 확장, EXCLUDE 집합(CHANGELOG.md·INDEX.md·MEASUREMENTS.md·BACKLOG-deferred.md)과 `*.template.md` 제외로 오탐 방지
  · `consistency-gate.sh`: SKIP+exit 0 → FAIL+exit 1. 대체 규칙 2가지(서식 병기 / 정규식 수정+기록)를 stderr에 안내
  · `setup-check.sh`: CI 배선 확인 신설. `.github/workflows/verify.yml`에 `./verify.sh` 호출이 없으면 설치 직후 경고 + `ci.example.yml`로 교체 안내
  · `guardrails.md`에 `## 게이트 설계 원칙(fail-closed)` 신설: 인식 실패는 exit 0이 아니라 exit 1, 스캔 범위는 파일명 접두사가 아니라 상태 필드 기준, 훅은 배선까지 확인, 템플릿용/프로젝트용 CI 구분. 이번 4개 사고의 공통 원인을 원칙 1개로 수렴
- 판단: 전부 실제 재현된 사고라 §3.2 판정(실마찰인가 검증) 없이 즉시 반영. 다만 stop-verify-gate 관련 주장은 재확인 후 절반 기각 ─ 리포트를 그대로 승인하지 않고 파일을 직접 열어 검증한 결과
- 미검증: 이 수정이 실제로 신고된 프로젝트(RELEASE-*.md 씀)에서 게이트를 통과시키는지는 그 레포에 직접 적용해 확인 필요. 여기서는 우리 템플릿 레포 안에서 코드 경로만 검증함

## v2.36.0: 2026-07-30
### 명세 공백은 AI가 채운다: UI 상세 계획 + 모델 무관 합격선
- 배경(실마찰): PLAN이 화면 상세를 담지 못해 AI가 영역 구조·카루셀 동작·버튼 모양을 임의 결정. 진단 = "게이트가 판정하지 않는 항목은 반드시 모델이 정한다"
- 신설:
  · `docs/specs/ui-tokens.md`: UI 값 단일 출처. 색(강조 1개만)·간격(4배수 7값)·모서리 3종·타이포 상한·버튼 변형 3종 x 상태 4개·반응형 분기점 2개. 코드 내 색상 리터럴·임의 px 금지. 웹이면 CSS 변수 파일을 정본으로 대체 가능(문서·코드 분리 제거)
  · `docs/ops/model-calibration.md`: 2층(교체 가능). **기본 꺼짐** ─ CLAUDE.md import 목록에 없음. 켜려면 `@docs/ops/model-calibration.md` 추가. 정정 서술 억제·위임 상한·과잉 검증 방지·응답 길이. 실사용 검증 0회 명시
- 변경:
  · `prd.template §6-3-1 화면 명세` 신설: 영역 구조·영역별 요소와 개수·빈/로딩/오류·버튼 변형·간격 단계·반응형·참고 시안·`[?]` 미정. 비면 실행 금지
  · `spec-interview §8-layout` 신설: 화면 구조 5문. 답 없으면 `[?]`로 남기고 실행 잠금. "글보다 시안이 싸다" ─ 구조를 말로 못 정하면 시안 2~3개 HTML로 뽑아 고르게 함
  · `golden-set` G7b(UI 값 출처: 임의 값 1개라도 있으면 Hold)·G7c(상태 완결성)·G7d(명세 준수: 말없이 바꾼 건 Retry) 추가. 라우팅 표 UI 행에 반영. 기존 G15-G19(보안)와 번호 충돌 피해 UI 라우트를 문자 접미로 확장
  · `agent-loop §1-1 모델 무관 합격선` 신설: 파일이 판정한다·능력 부족을 숨기지 않는다·완료 3분류(done/blocked/uncertain)·요청 범위 준수·보고 형식·문서 길이
  · `agent-loop §④`에 검증 주체 명시: 외부 게이트가 판정자. 자기 재확인 유무로 품질이 흔들리면 프롬프트가 아니라 게이트를 고친다. verifier의 고위험 검증은 주체 분리이므로 별개
  · `multi-agent §0-1`에 위임 상한 1줄: 하나로 되면 하나만. 자기 재확인 목적 서브에이전트 금지
  · `CLAUDE.md`: §2에 모델 무관 합격선 1줄(미검증은 통과 아님), §5에 화면 작업 진입 순서, 참조 블록에 신규 문서 2개
- 거부(사유 명문화): 하드코딩 값 검출 게이트(grep 자동 차단) ─ G7b를 사람이 몇 번 확인해 반복 위반이 확인되면 승격. 컴포넌트 카탈로그 ─ 화면 3개 이상 만든 뒤 판단
- 미검증 (정직 보고): 모델 무관 합격선의 검증 방법은 "같은 PLAN을 다른 모델 2개로 돌려 게이트 결과 비교"인데 아직 수행 0회. 2층 model-calibration도 실사용 0회. UI 트랙은 화면 1개 구현으로 검증 예정
- 판단 근거: 계획서를 길게 쓰는 게 아니라 반복 결정을 한 번만 하는 방향. 화면마다 버튼 모양을 적으면 3번째 화면에서 무너진다

### 추가: 재참조 판단 (토큰 절감, 정확성 우선 고정)
- 배경(실측): CLAUDE.md 자동 import 10개 = 세션당 1회 약 97,644 bytes(≈2.4만 토큰). 이와 별개로 `/feature`·`/bugfix`·`/validate`가 golden-set.md(14KB)·prd.template.md(9.3KB) 같은 비-import 문서를 **명령 실행마다** 재읽기 지시. 한 세션에 기능 3개 만들면 golden-set만 3회 재로드
- 변경: `agent-loop §1-2` 신설. 스킵 판정 기준 = "기억"이 아니라 "지금 컨텍스트에서 원문 그대로 인용 가능한가". 인용 불가 시 미독으로 취급(재읽기). 압축(컴팩션) 이후는 전부 미독 취급. 합격선을 정하는 문구(골든셋 G번호)는 인용 가능해도 의심되면 재확인 ─ 정확성이 절감보다 항상 우선
- 적용: `.claude/commands/feature.md`·`bugfix.md`·`validate.md`에 각 1~3줄 규칙 참조 추가
- 설계 결정: 새 import 파일을 만들지 않고 이미 로드되는 `agent-loop.md`에 규칙을 넣음 ─ 절감 장치 자체가 토큰을 늘리는 역설 회피
- 미검증: 실제 재읽기 감소량은 세션 로그로 아직 측정 안 함. 다음 세션에서 /feature 반복 시 golden-set 재읽기 여부 관찰 필요

## v2.35.0: 2026-07-14
### 1인의 루프 엔지니어링: Loop층 재심사
- 배경: Loop Engineering 담론(Automations·Worktrees·Skills·Sub-agents·Connectors·External State + 3대 리스크: 검증 부채·이해 부채·인지적 저항) 감사. 재심사 기준 = "1인의 부채를 줄이나 늘리나"
- 채택:
  · docs/ops/unattended-run.md 신설(참조 7번째): 무인(밤샘) 실행 실마찰 대응. 시작 전(좁은 PLAN·안전 작업만·dangerously-skip 금지·자주 커밋) + 아침 리커버리 3단(verify→verifier 백지검증→teach-back). 이해 부채 상환 원칙: "설명 못 듣겠는 코드는 아직 내 것이 아니다"
  · .github/workflows/weekly-audit.yml: 주 1회(토 아침 KST) 게이트 4종 + 의존성 감사 자리(G19 자동화, 스택 정하면 주석 해제). push 없어도 도는 "자는 동안 직원"
  · retro에 프롬프트 승격 체크: 같은 지시 3회 타이핑 → 슬래시 명령 승격(Skills 개념을 우리 3회 규칙으로 흡수)
  · agent-loop에 plan mode 연결(중간 크기 작업: 냉철검토 때부터의 유일 공백 해소)
- 거부(사유 명문화): worktree 병렬 ─ 검증·이해 부채를 곱함. multi-agent.md에 기록. MCP connectors는 실등록 트리거 대기 유지
- (보강) 수익 동기의 퍼널 강제: 실마찰 "개발 자체에만 몰두, 사업·디자인·행동 관점 부재 + 다작인데 뭐가 우선인지 모름". 관점 25종 나열 대신 돈의 퍼널(발견→가치→결제→유지)로 우선순위를 기계화 ─ §2-0에 수익이면 퍼널 4문(지불자·지불대상·발견경로·판정기준) [MUST], PRD에 수익 퍼널 필드(막힌 단 표시), decision-support 다음 추천이 막힌 단 우선("막힌 단 아닌 개선은 소음"). 다작 규율(돈 트랙 1개·실험은 0단 검증만·판정일 필수)은 개인 실천으로 안내(템플릿은 프로젝트 단위라 포트폴리오 표는 범위 밖)
- 판단 근거: 1인에게 Loop층은 "더 돌리기"가 아니라 "안 볼 때도 안전하기"


## v2.34.0: 2026-07-13
### 보안 강제화: 표지판에서 검문소로
- 배경: 실사용 마찰. Supabase RLS 등 서버 보안이 안 지켜진 채 개발이 진행됨. 원인 진단 = guardrails에 OWASP 원칙은 [MUST]로 있었으나 "적용: 해당하면 적용"의 opt-in 참조라 강제가 없었음(지침≠강제). 명시를 늘려도 안 걸림 → 강제가 답. "보안 사고 나면 개발자가 죽어난다"
- 보편 기준선(OWASP Top 10 + 접근제어·인증·인젝션·비밀·의존성)으로, 개발 흐름 세 지점에 강제:
  · **시작점(인터뷰)**: [MUST] 보안 프로파일 확정 ─ 데이터저장/인증/결제/개인정보/입력/공개 중 해당하면 "보안 민감"으로 표시, 이후 검증 강도 자동 연동. PRD에 필드 추가
  · **검증점(골든셋)**: 보안 민감 유형 G15-G19 신설(라우팅에 의무 판정). G15 접근제어(인증 없이 읽히나·RLS/규칙/미들웨어 실제 켜졌나·기본값 전체공개 아닌가), G16 인증/인가(IDOR·서버측 권한검사), G17 입력검증/인젝션(SQL·XSS), G18 비밀·최소권한, G19 의존성·설정
  · **출구(완료)**: 보안 민감인데 G15-G19 하나라도 미확인이면 done 금지 → uncertain/Hold로 사람에게. "동작함"은 보안 통과가 아님
- verifier가 고위험(인증·데이터·결제) 작업에서 이 유형을 반드시 적용(미확인 시 Pass 금지)
- guardrails 웹/앱 보안에 강제 포인터([MUST] 참조로 끝나지 않고 G15-G19 강제)
- 스택 무관 원칙: RLS·정책·미들웨어는 "접근 제어"라는 보편 원칙의 스택별 구현 수단으로 취급. Supabase면 RLS, 다른 스택이면 그 방법으로 자동 적용
- (보강) 직진 실행자→조언하는 동승자: 실사용 마찰 "MVP 속도 추천도, 전체 보며 '이것도 필요하다'는 제안도 없이 직진만 한다". 원인=스코프 규율(부탁 안 한 기능 금지)이 유용한 제안까지 억누름. 제안은 하되 구현은 승인 후 원칙으로 세 지점 반영: ①agent-loop ② 계획 승인 시 빼기 제안(MVP 컷→BACKLOG)+채우기 제안(완성도) [MUST] ②decision-support §3 전체 그림(PRD·로드맵) 대비 다음 추천+얕은 부분 지적, "뭐가 부족한지 제안해줘" 즉석 실행(intent-routing 연결) ③feature-completeness.md 신설(화면·폼·목록·인증·데이터·외부연동 유형별 "되는 것≠완성" 체크리스트, 참조 문서). 핵심: 빠진 걸 모르고 빼먹기 ≠ 알고 미루기
- (보강) 검수 3건 수정: 템플릿 전수 검수에서 발견 ─ ①루트 CHANGELOG가 v2.33에서 멈춤 + consistency-gate가 README·plans/CHANGELOG만 비교(세 번째 lag 사각지대) → v2.34 스토리 추가 + 게이트가 루트 CHANGELOG도 검사하게 확장(음성 테스트로 감지 확인) ②golden-gate의 Done 판정 폴백("Done" 단어만 있어도 검사)이 오탐 소지 → 상태 표기 정규식만 인정하게 조임(오탐·정탐 테스트 통과) ③golden-gate 주석 G1~G3→현행화, README에 src/ 빈 자리표 설명 1줄(실마찰: 첫 push 때 "src가 왜 있지" 혼란)
- (보강) 기억 3층 분리 원칙: 장기 에이전트의 메모리 오염 사례(중복 축적·로그 혼입·기억 품질 저하, Mastra Observational Memory 논의) 검토. 진단은 유효하나 Observer/Reflector 2-에이전트는 1인 소편성·"비가역은 사람이" 원칙과 충돌해 거부. 대신 예방으로: 기억을 항구층(PRD·ADR)/상태층(PLAN·INDEX)/휘발층(로그·임시값=기록 금지)으로 분리하는 원칙을 memory-context §0-1에 명문화 + /retro에 기억 위생 체크(휘발 혼입·Done 미이동·중복, 정리는 사람 승인). 근거: 오염 원인은 정리 부족이 아니라 애초에 섞는 것 ─ 예방이 치료보다 싸다
- 이전 MCP 보안 한 줄 보류 건과 별개(그건 외부 도구 연결 보안, 이건 제품 자체 보안)


## v2.33.0: 2026-07-09
### 지침의 기계 승격 (Anthropic 표준 설계도의 훅 라이프사이클 반영)
- 배경: 표준 아키텍처 대조에서 확인 ─ 훅 이벤트 중 PreToolUse만 사용 중. "지침 ≠ 강제" 간극(README lag 등에서 반복 확인)을 메우는 기계 지점을 미사용
- 절충 배포(a안): 5종 전부 제작, 안전 3종 기본 켜짐 / 강력·의존성 있는 2종 기본 꺼짐+활성화 가이드(.claude/hooks/HOOKS.md). 동시 활성화의 원인 격리 문제를 사용자 스위치로 해소
- 켜짐: session-start.sh(SessionStart ─ 로드맵 위치·In Progress PLAN·인수인계 자동 주입=위치 복원 기계화), plan-date-check.sh(PostToolUse ─ PLAN/PRD 날짜 미갱신 센서), 기존 guard.sh
- 꺼짐: stop-verify-gate.sh(Stop ─ In Progress 있는데 검증 흔적 없거나 검증 후 재수정이면 응답 종료 차단. 무한차단 방지 내장), session-metrics.sh(SessionEnd ─ 트랜스크립트 파싱→MEASUREMENTS.md 토큰 자동 기록. 내부 포맷 의존이라 조용한 실패 설계)
- 인터뷰 명령 잠금: /spec·/init-project에 allowed-tools(Read·Grep·Glob·docs만 쓰기) ─ "조기 개발 방지"를 권한 층으로 승격
- verify.sh가 성공 흔적(.claude/.last-verify)을 남김(Stop 게이트의 센서). docs/plans/MEASUREMENTS.md 표 신설(실측 누적)
- 테스트: 훅 4종 각 2~3케이스(차단·통과·루프방지·조용한 실패) 전부 통과. 실동작(훅 발화)은 Claude Code 런타임에서 확인 필요 ─ 7/11 실사용이 그 검증
- 한계 기록: 훅은 Claude Code 전용(타 도구는 문서 지침 폴백)
- (보강) 템플릿 배포 CI 정상화: 첫 push 시 연쇄 CI 실패 발견. 근본 원인 = '사용자 프로젝트를 검사하는 것'과 '템플릿 자체를 검사하는 것'을 CI가 안 나눴음
  · block-unfilled 제거: CLAUDE.md·prd.template.md·verify.sh의 플레이스홀더(<PROJECT_NAME> 등)를 막았는데, 이건 사용자가 채울 견본이라 템플릿 배포 상태에선 무조건 실패(자기모순)
  · verify.sh 스텝 제거: verify.sh는 사용자 프로젝트의 검사 진입점이라 '미구현'이 정상 상태인데, 템플릿 레포 CI가 돌려서 항상 exit 1
  · 결론: 템플릿 배포 레포의 CI = 게이트 4종(spec·golden·escalation·consistency)만. verify.sh와 채움 검사는 사용자 프로젝트의 몫
  · 내 검증 루틴 구멍도 드러남: CI엔 게이트가 5~6개였는데 내 사전 점검은 3~4개만 돌렸음. 앞으로 'CI에 있는 것 = 내가 돌리는 것' 일치 원칙
- (보강) escalation-gate 기본 통과: 실사용에서 첫 push 시 CI 빨간불 발견. 원인 두 가지 ─ ①템플릿 기본값의 담당 줄이 플레이스홀더(<이름 또는 팀>)라 게이트가 막음(의도된 동작이나 첫인상 나쁨) ②내 사전 검증 루틴에 escalation-gate가 빠져 있어 못 잡음. 조치: 기본값을 '담당: 나 [SINGLE-AGENT]'로(받자마자 통과, 팀 작업이면 교체 안내 유지), 검증 루틴 4종으로 확장
- (보강) harness-design에 '세 층 어휘' 매핑: 프롬프트/컨텍스트/에이전틱 엔지니어링이 템플릿 어디에 구현돼 있는지 연결(사람용 설계 노트, 자동 로드 아님). 프롬프트 기법 문서 추가는 정체성 희석이라 거부
- (보강) 아카이브 제안 트리거 명시: 실사용에서 'Done인데 archive 이동이 안 된다' 마찰 발견. 원인=자동 이동은 의도적으로 없음(참조 중 링크 깨짐·mv는 확인 권한)이나, Done 닫는 시점에 AI가 이동을 '제안'하는 트리거가 doc-sync에 약했음. 'Done으로 닫을 때 반드시 묻는다'로 명시


## v2.32.0: 2026-07-09
### 멀티에이전트 범위 가드레일 + 충족률 점수 + 자동 위임 강화
- 배경: 오케스트레이션 실습 대화에서 정리된 기준들을 명문화. 셋 다 "추가"가 아니라 "잘못된 확장을 막는 기준"
- multi-agent: 서브에이전트 추가 기준 명시 ─ 개수가 아니라 격리 가치(①컨텍스트 격리 ②권한 격리)로 정당화. 둘 다 못 대면 역할극(수집 금지). 오케스트라 크기=지휘자(사람) 처리량, 1인이면 소편성(메인+verifier±explorer)
- golden-set: 점수는 충족률(N개 중 M개 Pass=M/N, 각 Pass에 증거)로만. 근거 없는 임의 점수("87점") 금지 ─ 검증 위조의 점수 버전
- verifier description 능동형("구현이 끝나면 자동으로 사용, 고위험엔 필수") ─ 메인 세션의 자동 위임 확률을 높임
- 반영 보류 유지(근거 기록): explorer 정식 추가(실사용 확인 후), 에이전트 친화 코드베이스(마찰 0회), MCP 보안 한 줄(실사용 시), 스킬 전환(철회 확정)


## v2.31.0: 2026-07-05
### 검증자 서브에이전트 (자기 채점 구조 해소) + 문서 통합·슬림
- 배경: 2026-07 냉철 검토에서 확인된 공백. 구현한 세션이 golden-set을 자문자답 → 구현 중 오해가 채점에도 묻음. 2026 컨센서스는 "일한 자가 채점하지 않게, 신선한 컨텍스트가 검증"
- .claude/agents/verifier.md 신규: 읽기+검증 실행 전용(Read·Grep·Glob·Bash, Edit/Write 없음[MUST])
  · 파일(PRD/PLAN)만 기준, 대화 맥락 안 물려받음("기억=파일" 원칙이 독립 검증을 가능케 함)
  · 판정=완료계약(Pass/Hold/Retry+근거), 기준 문서 없으면 즉시 Hold
  · 과잉 지적 금지[MUST]: 정확성·명시 요구사항 갭만 [필수], 나머지 [선택] (과잉 엔지니어링 방지)
- 강도 연동: 경량=생략 / 표준=[SHOULD] / 고위험(돈·인증·삭제·배포)=[MUST]. 미지원 도구 폴백: 새 세션 /validate → 같은 세션(현행)
- 연결: agent-loop ④(검증 주체 분리), golden-set(실행 주체 우선순위), harness-design(검증 독립성=강제장치), multi-agent(형태 A의 공식 구현=서브에이전트), GETTING-STARTED §6-2
- (통합) 권한 설명 3중 중복 해소: PERMISSIONS.md가 본체, harness-design·GETTING-STARTED는 포인터로 슬림
- (슬림) README 구성도 55줄→27줄: 전체 파일 나열 제거(레포가 보여줌), "각 문서 역할 한 줄"만 유지 ─ 요약부 lag의 근본 완화
- (보강) consistency-gate.sh 신규: README 요약부 lag(3회 반복, retro 임계 충족)의 재발 방지 센서. CHANGELOG 최신 버전이 README 히스토리에 없으면 실패. CI 연결. 테스트 2건(정합=통과, lag 재현=실패) 확인
- 한계 정직 기록: verifier의 실동작(서브에이전트 스폰)은 Claude Code 런타임에서만 테스트 가능. 이 환경에선 구조 검증(권한·형식·금지 명시)까지 수행. 사용자가 실프로젝트에서 1회 실동작 확인 권장


## v2.30.0: 2026-07-03
### 삭제(rm) 정책 완화: 차단(deny) → 확인(ask)
- 실사용 마찰: 불필요한 이미지·예시 파일을 지우라고 했는데 "삭제 거부" 뜸. 사용자가 매번 직접 삭제 → 안전장치가 정당한 작업을 방해 (역설: AI 판단·guard 없이 사람이 무방비로 삭제하게 됨)
- 원인: v2.24에서 rm 전체(rm*)를 deny(차단)에 넣었음. 보수적이었으나 과했음
- 변경: settings.json에서 일반 rm은 ask(확인)로 완화, rm -rf·rm -fr·sudo rm만 deny 유지
  · 일반 `rm 파일`·`rm -r 폴더` → "지울까요?" 확인 후 실행 (예시·이미지 삭제가 여기)
  · `rm -rf` 계열 → 여전히 차단 (v2.20 세션 간 삭제 사고 유발자)
  · guard.sh는 그 위에서 rm -rf /·~·$HOME·.. 시스템 파괴 경로 항상 차단(그대로)
- PERMISSIONS.md에 "삭제 정책" 섹션: 정책 설명 + 조절법(안전한 rm -rf는 ask로 내려도 됨, 더 엄격히도 가능)
- 원칙 유지: 무조건 열기(allow) 아님. 비가역은 사람 확인. "삭제 거부는 안전장치가 작동하는 것"
- (보강) 문서 정합성 수리 3건 (전체 검토에서 발견):
  · spec-interview 헤더 "10축" 표기 → 실제(§0+11축=12축)로 정정
  · harness-design 권한 설명 "삭제=deny" → v2.30 실제(일반 삭제=ask, rm -rf=deny)로 동기화
  · GETTING-STARTED(입문 가이드)에 v2.24~2.30 누락분 반영: §0 동기 축, STACK-OPTIONS 안내, 권한 3단계와 "삭제 거부" 설명
  · 참고: HANDOFF·RETRO·ops-runbook 등 "없는 파일 참조"는 런타임 생성 파일이라 정상(수리 대상 아님)


## v2.29.0: 2026-07-01
### 공개 유출 방지 (민감정보가 공개 레포에 새는 것 차단)
- 배경: "구조 노출로 정보 탈취?" 질문에서 출발. 구조 노출은 위험 아님(공개 레포는 원래 다 보임, security through obscurity는 약한 방어). 진짜 위험은 "내용에 비밀이 섞여 공개되는 것"
- 계열: v2.21(로컬≠커밋) 안전 버전. 그때는 "빠진 게 있나", 이번은 "새면 안 될 게 섞였나"
- guard.sh(2차망) 강화: git add/commit/push에 비밀 패턴(sk-·api_key·private key·AKIA·password=·xox 토큰) 있으면 경고+멈춤(exit 2). 오탐 가능해 "차단"보다 "사람이 확인"(진짜 비밀이면 빼고, 오탐이면 재실행). 4개 케이스 테스트 통과
- golden-set G14 추가(배포·커밋 유형): 공개 전 git diff --staged로 민감정보 확인, 비밀은 환경변수·.env로, 이미 커밋됐으면 키 폐기·재발급
- guardrails 보안: "공개 전 유출 점검" [MUST] 구체화
- 원칙: 숨겨서 지키기 아니라 "공개돼도 안전하게". guard.sh는 1차 경고일 뿐 사람이 최종 확인
- (보강) STACK-OPTIONS 전체 카테고리 인기 항목 보충(2026 채택도 검증): ORM(Prisma·Drizzle)·상태관리(Zustand)·서버상태(TanStack Query)·폼(React Hook Form)·린터(ESLint·Biome)·백엔드 대안·배포 대안. 신생 트렌드 제외, 널리 쓰임만


## v2.28.0: 2026-07-01
### STACK-OPTIONS.md 스택 선택 참고 카탈로그 (정보 제공용)
- 필요: 스택 고를 때 "어떤 선택지가 있나" 정보 제공. 잘 알려진 기술을 누구나 참고·사용해보게. 강요 아님
- 검토: "트렌드 자동 반영"은 거부(검증 안 된 신기술 = 예쁜 쓰레기 위험). 대신 "잘 알려지고 널리 쓰이는 것"(채택도=검증) 위주 + 의식적 갱신
- STACK-OPTIONS.md 신규: 웹서비스 스택 7개 카테고리(기반·도구·인프라·화면·결제·운영·확장), 각 항목 대표+대안
  · 수록 원칙 명시: "누락없이"=잘 알려진 후보를 빠짐없이(무명까지 다 아님). 널리 쓰임 필터가 유용성 유지
  · 한국 특화(포트원·카카오·Pretendard 등)는 🇰🇷 라벨 ─ 지역 다르면 해당 지역 것으로
  · "떠오르는" 섹션: 대세 전 기술 격리(본 목록 안정성 보호)
  · "최신 유지법" 섹션: 자동 아님. 손볼 때 웹서치+채택필터로 의식적 갱신, 갱신 로그
- 자동 로드 안 함(토큰 절약). spec-interview §8-stack에서 "막막하면 참고" 연결
- (보강) README '구성' 파일 트리 갱신: 그동안 누락됐던 STACK-OPTIONS·PREREQUISITES·PUBLISH·install.sh·INDEX.md·archive·PERMISSIONS.md 반영, 슬래시 명령 10개→12개 정정
- (보강) §8 에셋·리소스 섹션 추가: 3D모델(Kenney·Quaternius·KayKit·Synty·PolyHaven)·텍스처·애니메이션(Mixamo)·사운드·아이콘·이미지. '기술'과 '재료' 구분. 웹서치로 2026 CC0/무료 소스 검증
- 원칙 유지: 강요 아닌 정보 제공. 결정은 사람. v2.26 범용화와 충돌 안 함


## v2.27.0: 2026-06-30
### 인터뷰 §0 '동기' 축 (왜 만드나 → 강도 조율)
- 필요: 인터뷰가 "어떻게 만드나(build it right)"엔 강한데 "왜/무엇을 만드나(build the right thing)"의 첫 단추가 없었음. "이거 왜 만들어요?"가 빠져 있었음
- 검토: CFO/CMO 역할극으로 AI가 시장성을 "판단"하는 건 거부(근거 없는 환각, "검증 없으면 예쁜 쓰레기" 위반). AI는 판단 아닌 "질문"만
- spec-interview §0 동기 축 추가(빠른 깊이에도 포함, 선택형): 수익/업무효율/학습/취미/남의요청/기타
- §2-0 신규: 동기가 기존 축들의 강도를 조절(새 질문 안 늘림)
  · 수익→완성도 높게·성공지표=매출·오래살 코드·§11 강화 / 취미·학습→가볍게·버려질 코드·§11 생략
- [MUST] AI는 동기를 판단·평가 안 함(시장성은 만든 후 실측의 영역). 어떤 동기도 정당
- PRD §1에 동기 필드 추가. 진행 표시 총축수 11→12(0축부터)
- 무게: 새 축은 §0 하나. 나머지는 "동기가 기존 축 강도를 정한다"로 연결(질문 수 거의 안 늘림)


## v2.26.0: 2026-06-25
### 범용화 패스 (특정 스택 색 제거, 인터뷰로 채우는 구조)
- 문제 인식: v2.24 권한 기본값에 특정 사용자 스택(clasp·vercel·aws·docker·npm·python)이 박혀 있었음. v2.25는 "PC 3대" 같은 특정 환경 표현. 범용 템플릿 원칙(인프라 미정) 위반
- settings.json: 언어·스택 무관 보편 명령만 남김(읽기·조회·검사 + git 기본 + rm·sudo 차단). npm·python·clasp·vercel·aws 전부 제거
- PERMISSIONS.md: "스택 정해지면 동사 기준으로 추가"하는 가이드로 재작성. 스택별은 예시로만(그대로 박지 말 것 명시)
- spec-interview §8-env 추가: 인터뷰/사전 확인에서 스택·멀티환경이 정해지면 → 그 프로젝트의 settings.json·핸드오프에 반영하도록 연결 (템플릿엔 안 박되, 알게 되면 채움)
- memory-context: "PC 3대·자리·집·노트북" → "여러 작업 환경"으로 일반화
- 원칙 재확인: 방법론·가치관엔 개인화, 특정 기술·환경엔 거리. 알아서 채우는 건 인터뷰의 몫
- (보강) README·PREREQUISITES에 '환경별 사용' 추가: 템플릿은 macOS/Linux 기준, Windows는 WSL 또는 Git Bash 필수(없으면 guard.sh 안전망 미작동). 범용성의 OS 구멍을 문서로 메움
- (보강) memory-context §0에 '세션 길이 관리' 한 줄: 긴 세션에서 딴 길로 새는 것 방지 → /compact·/clear로 정리, 맥락은 파일이 잡음. 문서는 가볍게, 실제 예방은 '세션 안 끊고 무한정 이어가지 않기' 습관


## v2.25.0: 2026-06-25
### 멀티 디바이스 핸드오프 (PC 여러 대 오가며 이어 작업)
- 필요: PC 3대를 오가며 한 프로젝트를 이어감. commit/push↔pull로 바톤 넘기기
- 핵심: git은 "커밋된 것"만 옮긴다. 코드뿐 아니라 상태 파일(roadmap·PLAN·HANDOFF)도 커밋돼야 다음 PC가 이어받음
- memory-context §2-1 추가 (멀티 디바이스 워크플로우):
  · 떠나는 PC: 상태 파일 갱신 → 사용자가 commit+push → 로컬=원격 일치 확인 후 종료
  · 이어받는 PC: 사용자가 pull → 새 세션 → roadmap·HANDOFF 읽고 위치 복원(/resume) = 바톤 받기
  · 약한 고리 명시: push 빠뜨리면 안 넘어감, HANDOFF는 수동, 여러 PC 동시 작업 금지(형태 B 충돌)
- /handoff에 멀티 디바이스 안내 추가(상태파일도 push 대상, 커밋은 사용자가 직접)
- 부품은 이미 있었음(roadmap·handoff·resume·세션복원). 흐름을 한곳에 명시한 것


## v2.24.0: 2026-06-25
### 권한 기본값 설정 (매번 승인 피로 감소, 보수적)
- 발견: 작업 시킬 때마다 bash 명령 승인(엔터)을 요구해 옆에 붙어 지켜봐야 함. 안전한 ls·cat·test까지 매번 물음
- settings.json permissions 추가 (보수적 3단계):
  · allow(자동, 29개): 읽기·조회·검사·빌드·테스트만(ls·cat·grep·git status/diff/log·npm test/build/lint·verify·clasp pull)
  · ask(확인, 17개): 상태 바꾸는 것(add·commit·push·install·mv·cp·node·python·clasp push·docker). npm run*은 ask, build/test/lint만 allow(npm run deploy 함정 방지)
  · deny(차단, 17개): 비가역·배포·삭제(rm·sudo·--force·reset --hard·deploy·--prod·aws delete/terminate·prune·dd)
- 설계 원칙: 의심스러우면 allow 아닌 ask. 와일드카드는 좁게. guard.sh(PreToolUse)가 2차망
- .claude/PERMISSIONS.md: 분류 기준(동사로 판단)·조정법(좁게 시작→넓히기)·금지(--dangerously-skip-permissions)
- harness-design에 "권한=1차 게이트, guard.sh=2차망" 연결
- 안전성: allow는 상태 안 바꾸는 것만, 위험은 deny+guard.sh 이중. "좁게 시작" 권고


## v2.23.0: 2026-06-25
### PLAN 인덱스 + 완료 아카이브 (문서 100개+ 관리)
- 필요: PLAN이 100~200개로 늘면 한 폴더에 섞여 "뭐가 끝났고 뭐가 진행중인지" 확인 불가
- 검토: 폴더로 상태별 분류(draft/in-progress/done)는 함정 → 상태 바뀔 때마다 파일 이동 → git 추적 끊김·링크 깨짐·AI 빠뜨림. 그래서 C+A 절충 채택
- INDEX.md 신규: 전체 PLAN을 한 장의 표로(상태·생성·최종수정·한줄). 200개도 한눈에, 파일은 안 옮김
  · 상태값 정의 포함: Draft / In Progress / Blocked / Done (검증판정 Pass/Hold/Retry, 미정 [?]와 구분)
- archive/ 신규: 완료(Done)되고 참조 끝난 PLAN만 이동. 완료분은 더 안 바뀌어 경로 변경에도 링크 안전. 진행중은 안 옮김
- 연결: memory-context(파일맵+세션시작 INDEX 우선 훑기), doc-sync(PLAN 추가·상태변경 시 INDEX 갱신, 완료 시 archive 이동)
- 균형: 진행중 문서는 평평하게 유지(git/링크 보존), 끝난 것만 치움. 한눈 관리는 INDEX가 담당


## v2.22.0: 2026-06-25
### PLAN/PRD 생성·수정 날짜 추적 (파일 안 메타 헤더 방식)
- 필요: 문서를 언제 만들고 언제 고쳤는지 확인이 어려웠음
- 검토 후 결정: 날짜를 "파일명"이 아니라 "파일 안 헤더"에 (파일명에 수정일 넣으면 git이 다른 파일로 인식→히스토리 끊김, 참조 링크 깨짐, 충돌)
- prd.template.md 헤더에 메타 추가: 생성일(고정) · 최종 수정일(갱신) · 상태
- agent-loop ⑤보고 동기화 점검에 "PLAN/PRD 수정 시 최종 수정일 갱신" [MUST] 연결
- doc-sync 매핑에 "PLAN/PRD 수정 → 최종 수정일 갱신" 행 추가 (AI가 빠뜨리면 잡히게)
- 생성일은 한 번만, 파일명·git 히스토리·링크는 보존


## v2.21.0: 2026-06-24
### 배포 함정 '로컬 != 커밋' 점검 (실배포 오류에서 발견)
- 발견: 커밋된 page.tsx가 import하는 LEARNING_PATH가 topics.ts의 미커밋 변경분에만 있어, 로컬 빌드는 통과(워킹트리 포함)했지만 Vercel은 커밋된 main으로 빌드해 실패
- 원인: 우리 검증(verify.sh·골든셋)은 "내가 보는 워킹트리"를 검사. 버그는 "워킹트리와 커밋의 차이"에 숨어서 검증 범위 밖이었음. (컨텍스트 길이 문제 아님)
- 계열: v2.17(코드 간 불일치)·v2.18(데이터 불일치)과 같은 "내 환경≠실제 환경" 문제. 가장 흔한 'git 환경 불일치'만 빠져 있었음
- 골든셋 G13 추가 (배포·커밋 작업일 때): 커밋 전 git status로 의존성 스테이징 확인. "로컬에서 됨 != 커밋된 상태에서 됨"
- 라우팅 표에 "배포·커밋" 유형 추가
- agent-loop ④검증에 [MUST] 커밋·배포 전 git status 추가
- G13 보강: `git show HEAD:<파일> | grep <심볼>`로 커밋된 결과물에 심볼이 실제 있는지 직접 확인(스테이징 확인보다 한 단계 확실). 실사용 AI가 독립적으로 같은 결론에 도달 = 외부 수렴 확인
- 가볍게: git status 한 줄 습관이면 막힘. 거대한 CI 시스템 안 만듦


## v2.20.0: 2026-06-24
### 멀티에이전트 두 형태 구분 + 여러 세션 동시 작업 충돌 방지 (실사용 발견)
- 발견: 한 프로젝트에서 세션 2개를 열어 각각 다른 대상(1번/2번 교육 프로그램)을 동시 수정했더니 서로의 산출물을 지움. 경로를 나눠도 "정리 본능"과 공유 파일 덮어쓰기로 충돌
- 원인 분석: 멀티에이전트에 두 형태가 있는데 템플릿은 형태 A(한 세션 오케스트레이션)만 다뤘음
  · 형태 A: 한 지휘자가 서브에이전트 거느림 → 지휘자가 조율 가능
  · 형태 B: 여러 세션 각자 AI → 지휘자 없음, 서로의 존재 모름 → AI 규칙으로 못 막음
- multi-agent.md 보강:
  · §0-1 두 형태 구분 표 + 형태 B 핵심 경고([MUST]): 같은 폴더 공유 시 덮어쓰기, AI 지시로 못 막음
  · §2 "담당 경로 밖은 무시"[MUST] 추가: 보지도·정리하지도 마(정리 본능이 남의 작업 지움)
  · §2-1 작업 공간 분리 추가: 순차(권장)·git 브랜치·폴더 복제. 같은 폴더 동시 수정 금지[MUST]
- agent-loop 동시성에 [MUST] 여러 세션 동시 수정 금지 연결
- 균형: 거대한 오케스트레이션 시스템은 안 만듦(과함). 형태 구분 + 무시 규칙 + 작업공간 분리 안내만


## v2.19.0: 2026-06-24
### 완료 계약(Goal Contract) 강화 (외부 패턴 수렴 확인 후 1개만 반영)
- 배경: 코딩 에이전트 도구들(Codex Goals, LazyCodex, Gajae-Code)이 독립적으로 같은 패턴(goal+evidence+loop)으로 수렴. 우리 방향과 일치 확인 ─ 또 한 번 외부 검증
- 발견: 우리는 "성공 기준(done)"은 묻는데 "막힘/중단 조건(blocked)"이 약했음. 긴 세션·자동 루프가 끝없이 돌거나 "된 것 같다"로 애매하게 닫힐 수 있었음
- PRD §5를 완료 계약 4요소로 강화:
  · ① 완료 상태(done) ② 검증 증거(evidence) ③ 제약(constraints) ④ 막힘·중단 조건(blocked/uncertain)
  · ④가 핵심: 멈춤 신호 + 멈출 때 남길 것(시도경로·증거·blocker·다음 입력) + uncertain은 [?]로
- agent-loop ④검증에 [MUST] 막힘 조건에서 멈춤 추가(끝없이 돌지 않게)
- 추종 안 함: tmux 병렬 worker·worktree·특정 도구 명령어는 체급·인프라 달라 제외
- 무게: 새 문서 0개. PRD 성공기준을 계약 형태로 조임 + 루프에 한 줄. 텐션 강화


## v2.18.0: 2026-06-23
### AI·외부 생성 데이터 검증 (실배포 오류에서 발견)
- 발견: AI가 생성한 JSON의 일부 필드가 가끔 누락된 채 와서 렌더링 단계에서 런타임 오류. 빌드·개발검증은 통과("개발 때 잘 나옴"). AI 출력은 매번 달라 가끔 빠지는 케이스가 배포 후 터짐
- 골든셋 G11c-G11d 추가 (AI·외부 생성 데이터 쓰는 작업일 때만):
  · G11c 출력 신뢰 금지: AI·외부가 준 데이터를 그대로 믿지 말고 받는 즉시 구조(필수 필드) 검증 관문
  · G11d 불완전 출력 대비: 누락·빈 값 와도 안전 처리(재요청·기본값·명확한 에러)
  · 검증 라우팅 표에 "AI·외부 생성 데이터 사용" 유형 추가
- 명시: 근본 해결은 도구(받는 지점 스키마 검증). 문항은 "AI 출력은 믿을 만하다"는 착각을 막는 안전장치
- 구체 구현(특정 검증 라이브러리)은 템플릿에 안 박음(인프라 미정). 관점만 보편 원칙으로


## v2.17.0: 2026-06-23
### 컴포넌트 연결 검증 + em-dash 사전 방지 (실사용 발견)
- 발견 1: 컴포넌트 간 참조 불일치(A 출력 != B 입력)가 빌드는 통과하고 배포에서 터짐. 가끔이지만 실서비스 영향 큼
  · 골든셋 G11a-G11b 추가: 연결 지점 검증(이름·형태 일치) + "빌드 통과 != 연결 정상"(동적언어는 실행/타입체크/통합테스트로 확인)
  · 검증 라우팅 표에 "컴포넌트 연결" 유형 추가
  · 명시: 근본 해결은 도구(TypeScript·통합테스트를 verify.sh에). 문항은 맹점 의식용 안전장치
- 발견 2: em-dash 방지를 매번 sed 사후청소만 했지 규칙이 문서에 없었음
  · guardrails "산출물 표기" 추가: em-dash(:) 사전 금지 [MUST] + AI 글 패턴 회피. 모든 글·UI·주석·커밋에 적용
  · 사후 청소가 아니라 사전 방지로 전환


## v2.16.0: 2026-06-22
### 외부 리뷰 의견 선별 반영 (옥석 가려 3개만 채택)
- 받은 의견 5개 중 검토 후 채택:
  · guard.sh 인터셉터 메시지 강화: 위험 명령 차단 시 "무엇을·왜 설명→승인→진행" 절차를 명확히 안내 (HITL 강제 가시화)
  · recipes verify 주입 가이드(§8-verify): 스택 정해지면 recipes에서 verify.sh 시작점 1회 주입. 단 동적 자동수정 금지(검증 기준은 사람 통제)
  · 로드맵 복구 최우선화: 컨텍스트 스위칭 잦은 1인 작업 위해 세션 시작 시 ROADMAP "현재 위치" 싱크를 최우선으로 명시
- 거절한 의견 (반영 안 함):
  · multi-agent·escalation 삭제 제안 → 거절. "1인=불필요"는 오해(멀티에이전트=AI 여럿, 에스컬레이션=AI가 막히면 사람에게. 1인일수록 필요)
  · intent-routing+decision-support 통합 제안 → 보류. 입구(의도 연결)와 과정(결정 보조)은 트리거가 달라 합치면 흐려짐. 문서는 개수가 아니라 명료함이 기준


## v2.15.0: 2026-06-22
### UI/UX 감성·차별화 + 입문자 스택 추천 (UI 서비스 조건부)
- 발견: 작동하는 UI는 묻는데 "갖고 싶은 UI"는 안 물었다. 같은 기능도 감성이 흥행을 가른다(카카오 캐릭터 카드 예). 동시에 입문자는 "뭘로 만들지" 스택 결정에서 벽을 만난다.
- 인터뷰 8축 UX 확장 (UI 서비스일 때만):
  · §8-design 감성·디자인: 첫인상에서 느낄 것, 경쟁자와 시각 차별점, 타겟 분위기
  · §8-stack 구현 스택 결정: 무엇으로 만들지 정하되 특정 스택 강제 안 함(인프라 미정)
- 입문자 스택 가이드: "모르겠다"면 용도별 기본값 추천(웹→React+Tailwind+shadcn 등). 추천일 뿐 강제 아님, 템플릿에 안 박음
- 골든셋 G7a: 감성·첫인상 검증("갖고 싶은가/경쟁자와 구별되는가"). 내부 도구·자동화 면제
- PRD 6-3에 감성·구현스택 칸 추가
- 균형: 전부 "UI 서비스일 때만" 조건부. 자동화·내부도구엔 0. 모르는 사람엔 추천, 아는 사람엔 비킴


## v2.14.0: 2026-06-21
### 자연어 의도 연결 (명령어를 몰라도 되게)
- docs/ops/intent-routing.md 신규: 사용자가 평소 말로 하면 맞는 흐름으로 연결
  · 의도→흐름 매핑 ("버그 고치고 싶어"→bugfix 흐름). 명령어 강요 안 함
  · 안전장치(핵심): 잘못 이해 위험을 위험도로 나눔
    - 낮은 위험: 이해한 대로 실행 + 보고
    - 모호: 추측 금지, 되묻기
    - 비가역(삭제·배포·되돌리기): "이해한 것 되말하고 확인" 후 실행
  · Echo-back: 실행 전 이해한 바를 사람 말로 되비춰 잘못된 '이해'에서 멈추게
  · 능동 안내: 분기점에서 다음 할 일을 사람 말로 먼저 제안
  · "뭐 할 수 있어?"엔 명령어 목록 대신 상황으로 답
- CLAUDE.md: 자연어 우선 규칙 + import. agent-loop ②결정(되묻기·비가역 확인) 위에 얹음
- 균형: 자연어 편의 + 안전. "다 알아서 해"가 아니라 "편하게 받되 모호·위험하면 멈춤"


## v2.13.1: 2026-06-21
### 전 문서 텐션 점검 (요청: 문서 자체가 텐션 떨어지지 않게)
- 13개 ops 문서를 텐션(강제력) 관점에서 전수 점검
- memory-context.md 텐션 보강 (가장 약했음 - 노트북 이동 연속성의 핵심인데 권고문 수준이었음):
  · 세션 시작 체크리스트를 [MUST]로: "맥락 복원 없이 작업 시작 금지" + 건너뛰면 결과(중복 결정·작업) 명시
  · "기억=파일" 원칙을 [MUST]로: 파일에 안 남긴 건 다음 세션에 없는 것
  · 침묵 스킵 금지: 복원 이력 없으면 "없음" 명시
- retro.md 임계치를 [MUST]로: 카운트 3 도달 시 격상 강제(그냥 카운트만 금지)
- 나머지 11개 문서는 텐션 충분 확인 (guardrails·doc-sync·decision-support·apply-loop 등은 명령형·금지 조항이 측정 숫자보다 강함)


## v2.13.0: 2026-06-21
### 검증 라우팅 + 회고 + 파일명 유래 (gstack 자극, 우리 철학으로 흡수)
- 검증 라우팅 (골든셋 텐션 강화): 작업 유형 판정을 의무화 → 해당 유형 문항을 빠짐없이 평가
  · "맞는 검증만" 때문에 느슨해지지 않게 "반드시"로 조임. 판정 유형을 결과표 맨 위에 명시, 침묵 스킵 금지
  · /validate 명령에 유형 판정 단계 추가
- 회고 docs/ops/retro.md + /retro 신규: 반복 마찰을 RETRO.md에 누적 카운트
  · 카운트 3+ → 구조적 문제로 격상(BACKLOG/v3 신호). 임계치가 텐션
  · 로드맵 단계 완료 시 회고 제안 연결. "회고가 곧 버전 진화의 엔진"
- 전 ops 파일에 "파일명 유래" 추가: 왜 이 이름인지 (11개 파일)
- gstack(YC 대표 도구)에서 검증 라우팅·회고 아이디어만 흡수. 23역할·브라우저자동화·인프라는 의도적 제외(규모·철학 다름)
- 균형: 무게가 아니라 텐션을 더함. retro.md는 얄팍한 양식이 아니라 반복을 카운트하고 임계치에 행동을 강제하는 밀도 있는 문서


## v2.12.0: 2026-06-21
### 결정·기획 보조 (실전 피드백 반영)
- 실전 진단: 인터뷰·실행·검수는 잘되나 "검수 후 결정·기획"이 어렵다 → 사람 몫을 돕는 레이어
- docs/ops/decision-support.md 신규: AI가 결정을 떠넘기지 않고 "고르기 쉽게 판 깔기"
  · 기획 보조: 꼭 정할 것 3개로 범위 좁히기 + 레퍼런스 패턴 + 지금/나중 분리
  · 결정 보조: 선택지에 트레이드오프·가역성·추천(이유) 필수. "알아서 고르세요" 금지
  · 검수 후 보조: 결과 보고 끝에 "그래서 다음 결정은 이것"까지 연결
- 연결: agent-loop ②결정·⑤보고, spec-interview(막힐 때), CLAUDE.md import
- 기존 [?] 미정 처리(roadmap §3)와 직결 - 못 정하면 안전하게 보류
- 무게: 새 게이트 0개, 문서 1개 + 연결 줄. HITL 유지(추천하되 결정은 사람)


## v2.11.0: 2026-06-21
### 로드맵 안전장치 (opt-in, 큰 프로젝트)
- docs/ops/roadmap.md 신규: 길 잃지 않고·끊겨도 잇고·몰라도 굴러가게
- 계층: ROADMAP(부모) / PLAN(자식) + 상태 롤업 (자식 Done → 부모 [x], 검증 통과로만)
- /resume 명령: 멈췄다 돌아오면 현재 위치·다음 진입점·미정 목록 브리핑
- 이탈 감지: 로드맵 벗어나면 복귀/수정/곁가지를 사람에게 물음 (AI 임의 변경 금지)
- [?] 미정 3종 정의: 보류(결정 미룸)·무지(정보 필요)·불확실(검증 필요) + 끝내 못 정하면 가역적 기본값
- 기능 추가 반영 규칙: 작은 건 PLAN만, 방향 바꾸면 로드맵+PLAN, 애매하면 질문
- 연결: CLAUDE.md import, 세션 체크리스트, agent-loop 정렬, PLAN 템플릿(부모 단계 줄)
- 무게/텐션 균형: opt-in(작은 작업은 PLAN만), 진행률 % 안 씀(셀 수 있는 사실만), 이탈 시 멈춰 묻는 텐션 유지


## v2.10.0: 2026-06-21
### 상업적 리스크 흡수 + 입문자 배려
- 리스크 흡수 (기존 축에 한 줄씩, 새 축 없음):
  · 7축 제약·위험: "놓치면 죽는 리스크"(비용 폭주·법규·보안) 한 줄
  · 8축 UX: 전환·이탈 마찰 지점 한 줄
  · 9축 운영: 비상 정지(kill-switch)·비용 상한·요청 제한 한 줄
  · PRD §7: 생존 안전장치 칸 + 상업 리스크 예시
- 입문자 배려:
  · 전문 용어 괄호 풀이 원칙
  · 어려운 질문엔 "모르면 '모름'" 안내 (막힘 방지)
  · "처음이에요" 신호 감지 시 자동 경량화(깊이↓·더 쉽게)
  · 깊이 선택 화면에 입문자 안내 추가
- 무게 관리: 새 축·새 파일 0개. InstaMind 문서의 범용 관점만 흡수, 특정 스택은 제외
- 10축→11축 표기 정합


## v2.9.0: 2026-06-21
### 역할별 기능 분리 + 사용자 여정 (다역할 서비스 지원)
- 인터뷰 4축(사용자·맥락)에 역할 파악 + 역할별 여정(Step) 캐묻기 추가 (역할 2개 이상일 때)
- 화면 구체성 가이드(§4-screen): 화면당 보는 것/할 수 있는 행동/결과 + 빈 상태·에러
- PRD 템플릿 §2-1 "역할별 기능/사용자 여정" 섹션 (opt-in, 역할 2개 이상일 때만)
  · 역할별 핵심 목적 + Step 표(화면/보는 것/행동/결과)
- 골든셋 G6a~G6c: 역할 누락·여정 완결·화면 구체성 검증 (다역할 서비스)
- init-project·spec 명령에 역할별 캐묻기 반영
- 역할 구성은 프로젝트마다 다름 존중 (고객+관리자 / 관리자+매니저 / 셋 다 등). 단일 역할이면 전부 건너뜀(YAGNI)


## v2.8.3: 2026-06-21
### 설치 안내 간소화
- README 방법1·2에서 'cd my-project' 줄 제거 (IDE에서 폴더 열고 터미널 켜면 이미 그 폴더라 불필요)
- 설치 명령을 degit/curl 한 줄로 단순화


## v2.8.2: 2026-06-21
### 공개용 변경 내역 정비
- 루트 CHANGELOG.md 신규: 버전별 마일스톤 요약 (Keep a Changelog 형식)
- README에 "버전 히스토리" 섹션 추가 → 사람들이 무엇이 바뀌었는지 파악
- doc-sync에 "버전 릴리스 시 3곳 함께 갱신" 규칙 추가


## v2.8.1: 2026-06-21
### 선택형 질문 기본화
- 인터뷰 모든 질문을 선택형(AskUserQuestion)으로 제시하는 것을 기본으로 강화
- 항상 마지막 보기로 "직접 입력" 제공 → 보기로 못 가두면서도 고르기 쉽게
- 보기 만드는 법 명시: 흔한 답 2~4개 구체 제시 (막연한 예/아니오 금지)
- 진짜 목표·가치 축도 보기 + "직접 입력" 강조로 자기 말 유도
- init-project·spec 명령에 동일 반영


## v2.8.0: 2026-06-21
### 인터뷰 끊김·조기개발 방지 (중대 수정)
- **조기 개발 금지 강제**: 고른 깊이의 모든 축을 다 묻고 사용자 확인 전엔 코드 생성 금지 (중간에 "충분하다"며 개발로 넘어가던 문제 해결)
- **진행 표시 [N/총축수]**: 매 질문에 현재 위치·남은 축 표시 → 사용자가 흐름 파악
- **되돌리기 허용**: "앞 질문 다시/N축으로 돌아가자" 즉시 반영 (일방통행 아님)
- **각 답변 후 "지금까지 정리" 갱신**: 흐름 놓침·오답 즉시 교정
- **보기·번호 선택형**: 가능한 질문은 번호 보기로 제시 (단 진짜목표·가치 축은 열린 질문 유지)
- 종료 조건에 "모든 축 완료 + 사용자 확인" 명시, 자가 점검 추가
- init-project·spec 명령, CLAUDE.md 진입점에 동일 규칙 반영


## v2.7.1: 2026-06-21
### 설치 안내 명확화
- README 방법1·2를 "이미 만든 프로젝트 폴더 안에서 루트에 바로 풀기"로 수정
- mkdir 중첩 패턴을 기본에서 빼고, 새 폴더 생성은 보조 안내로 이동
- 마지막 `.`의 의미("지금 이 폴더에 바로") 명시 → 하위 폴더 중첩 혼란 제거
- (install.sh는 TARGET 기본값이 이미 현재 폴더라 수정 불필요)


## v2.7.0: 2026-06-21
### 서늘한 질문 + 가치·검증 축
- 인터뷰 ★1 진짜 목표에 "존재 이유를 흔드는 질문" 추가 (누가 필요로 하나 / 없으면 곤란한가 / 왜 기존 걸 안 쓰나 / 안 만들면 무슨 일)
- 11번 축 "가치·검증" 신규 (표준+ 권장): 누가 왜 값 치르나 / 가장 싼 검증 / 핵심 가치에 닿나
- 인터뷰 규율에 "서늘하되 적대적이지 않게" 추가: 심문이 아니라 명료화, 방어적 답 방지
- PRD 템플릿 §6-5 가치·검증 칸 추가
- 10축 → 11축 표기 정합


## v2.6.0: 2026-06-21
### 표기 정리 + 사전 준비물
- 전체 파일에서 em dash(긴 줄표) 제거: 콜론(:)·괄호로 치환 (AI 글 특유 기호 정리, 44개 파일)
- PREREQUISITES.md 신규: 가져오기=Node.js만 / 개발=Claude Code·Python3·Git·스택도구
- README 사전 준비물 섹션에 PREREQUISITES.md 참조 추가
- 치환 후 전 게이트 작동 확인 (spec·golden·escalation·CI YAML 정상)


## v2.5.1: 2026-06-21
### 계정 반영
- 모든 <USER> 플레이스홀더를 only-victory로 치환 (README·install.sh·PUBLISH.md 12곳)
- 설치 명령이 별도 수정 없이 바로 작동: npx degit only-victory/agent-project-template .


## v2.5.0: 2026-06-21
### 공개 창고 모델 (가져다 쓰기)
- install.sh 추가: 공개 레포에서 파일만(.git 없이) 현재 폴더에 설치, degit 우선·git clone 폴백
- README 빠른시작 → "창고에서 가져오기" 4방법(degit/install.sh/Claude에게/기존레포 얹기)
- PUBLISH.md → "창고 1회 생성 + 이후 degit 한 줄" 흐름으로 재작성
- 핵심 모델: 원본 창고 1개 유지 → 새 프로젝트마다 degit으로 파일만 pull (창고와 git 분리)


## v2.4.0: 2026-06-21
### 공개 배포 준비
- README 전면 재작성: 설치법 3종(Template/clone/기존레포) + 명령어표 + 구성 + 정직한 한계
- .gitignore 추가: 민감정보(.env·.clasp.json·키) 커밋 방지
- PUBLISH.md 추가: 깃허브 최초 공개 절차 + Template repository 설정 안내
- 공개 전 민감정보 스캔 통과 (회사·실명·키 없음 확인)


## v2.3.1: 2026-06-21
### 스택 중립성 보정
- verify.sh 기본 주석을 스택 중립으로 (특정 스택을 디폴트처럼 보이지 않게)
- recipes/README.md에 '여러 스택 혼용' 섹션 추가 (Node+GAS 등 멀티스택 레포 가이드)
- 어느 스택도 대표가 아님을 명시: 레포가 실제 쓰는 것만 넣고 나머지 삭제


## v2.3.0: 2026-06-21
### 코드 품질 + 운영 사이클 (정직한 결론: A1+B1+B2)
- **A1 verify.sh 레시피 팩**: docs/ops/kit/recipes/ (웹·Python·GAS·정적웹 4종)
  · 버전 박제 없이 "패턴"만, "실제 명령으로 교체" 명시 → 신선도 위험 회피
  · GAS는 clasp 특수성 반영(로컬 실행 불가 → 정적 점검까지만 + HITL)
- **B1 운영 런북 (opt-in)**: docs/ops/templates/ops-runbook.template.md (씨앗)
  · /ops-init 으로 활성화, /incident 로 장애 대응 진입
  · 안 켜면 강제 0 (확장 제한 없음). 최종 검증일로 신선도 관리
- **B2 버그→재발방지 환류**: 골든셋 G12 (표준+ 권장, 빠른 깊이·오타성·프로토타입 면제)
  · 새 문서 없이 기존 골든셋에 질문 1개 (중복 회피). bugfix 명령에 마무리 단계로 연결
  · BACKLOG 1번(자동 테스트 도입)과 비충돌: 인프라 없으면 "도입 신호"로만
### 갇힘 방지 (사용자 우려 반영)
- 모든 신규 요소에 깊이 면제 또는 opt-in/opt-out 탈출구 내장
- 강제 게이트는 0개 추가: A1=재료, B1=opt-in, B2=권장


## v2.2.0: 2026-06-21
### 인터뷰 확장: 완성도 지향
- `spec-interview.md` 6축 → **10축** (데이터·상태, 엣지·실패, UX 흐름, 운영·관측 추가)
- **깊이 선택** 도입: 빠른(3축)/표준(8축)/깊게(10축): 매 인터뷰 시작 시 선택
- **이중 강제**: 체크리스트(필수 3축 게이트) + 완성도 점수(충실/부분/미답 → %)
- `prd.template.md` §6-1~6-4 신규 카테고리 칸 + §8-1 인터뷰 완료 리포트 칸 추가
- `spec-gate.sh` 확장: In Progress PLAN에 인터뷰 리포트 없으면 fail (인터뷰 거쳤다는 증거 강제)
- `spec.md`/`init-project.md` 슬래시 명령: 깊이 선택 + 10축 흐름 반영
- 고위험 신호(돈·인증·삭제·외부전송) 감지 시 깊이 상향 1회 제안 규칙


## v2.1.0: 2026-06-20
### 강제(Enforcement): 권고를 게이트로
- `docs/ops/kit/golden-gate.sh` 신규: Done PLAN에 골든셋 결과 없으면 fail (의미 검증 강제)
- `docs/ops/kit/escalation-gate.sh` 신규: 에스컬레이션 경로 미설정 시 CI 차단 ([SINGLE-AGENT] 마커로 면제)
- `verify.sh`: spec-gate + golden-gate를 단일 진입점에 통합
- `.github/workflows/verify.yml`: golden-gate·escalation-gate 스텝 추가
- `prd.template.md` §9 골든셋 검증 결과 칸 추가 (Done 전 필수)
### 검증
- 빈 템플릿 / Done(골든셋 무) / Done(골든셋 유) / In Progress / 에스컬레이션 빈칸·마커: 6개 시나리오 통과 확인
- 에스컬레이션 검사의 fail-open 버그(설명문 마커 오인식) 수정 → '담당:' 줄 앵커링

## v2.0.0: 2026-06-18
### 추가
- `docs/ops/multi-agent.md`: 역할 분리(기획/실행/검토), 퀄리티 게이트 3단계(통과/보류/재시도), HITL 트리거, 에스컬레이션 경로
- `docs/ops/golden-set.md`: 의미 검증 질문 세트 (G1~G11), `/validate` 명령 기반
- `docs/ops/memory-context.md`: 세션 간 컨텍스트 연속성, HANDOFF.md 패턴, ADR 재사용
- `.claude/commands/validate.md`: 골든셋 의미 검증 슬래시 명령
- `.claude/commands/escalate.md`: 작업 중단 + 에스컬레이션 슬래시 명령
- `.claude/commands/handoff.md`: 세션 인수인계 문서 생성 슬래시 명령
- `guardrails.md`에 HITL·퀄리티 게이트·에스컬레이션 섹션 추가

### 변경
- `CLAUDE.md`: multi-agent.md·memory-context.md import 추가, §2 검증에 의미 검증(/validate) 추가, §6 멀티에이전트 섹션 추가
- `GETTING-STARTED.md`: §7~§10 신규 개념 설명 추가
- `README.md`: 구조 업데이트, 신규 파일 표시
- `BACKLOG-deferred.md`: 9~12번 항목 추가

## v1.0.0: 2026-06-17
- 최초 릴리스: agent-loop, spec-interview, guardrails, doc-sync, harness-design, kit

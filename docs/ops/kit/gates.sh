#!/usr/bin/env sh
# gates: 게이트 목록의 정본 (v2.52). 게이트를 더하거나 빼면 여기만 고친다.
# 부르는 곳: 루트 verify.sh · kit/verify.sh(이식용 시드) · CI(verify.yml·weekly-audit.yml).
# 이전엔 이 4줄이 verify.sh·verify.yml·weekly-audit.yml에 따로 적혀 있었다(목록 3벌).
#   v2.38에 한 번 "verify.sh와 CI가 다른 목록을 돌려 절반만 검사"한 사고가 있었고,
#   같은 구조가 템플릿 CI 2개에 남아 있었다. 이제 모두 이 파일 하나를 부른다.
# 실패: 게이트 하나라도 실패하면 즉시 exit 1 (set -e).
set -eu
sh docs/ops/kit/spec-gate.sh         # 착수한 PLAN의 필수칸(목표·범위·수용기준)
sh docs/ops/kit/golden-gate.sh       # 닫는 PLAN·내보내는 RELEASE의 골든셋(/validate) 결과
sh docs/ops/kit/escalation-gate.sh   # 에스컬레이션 경로 빈칸(1인이면 [SINGLE-AGENT] 면제)
sh docs/ops/kit/consistency-gate.sh  # CHANGELOG 최신 버전이 README에도 반영됐는지
# 훅 자체 시험 (v2.55): 차단 훅이 막을 것을 막는지 89종으로 잰다(약 1초). 게이트 4종과 별개.
#   훅을 안 쓰는 레포(파일 없음)는 건너뛴다. 파일이 있는데 시험이 틀리면 실패.
if [ -f .claude/hooks/guard-test.sh ]; then sh .claude/hooks/guard-test.sh; fi

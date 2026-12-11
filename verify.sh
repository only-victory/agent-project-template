#!/usr/bin/env sh
# 이 파일은 '사용자 프로젝트'의 검사 진입점이다(게이트 목록 정본은 docs/ops/kit/gates.sh).
# (템플릿 배포 레포 자체의 CI는 이 파일을 돌리지 않는다: 미구현이 정상 상태라서.
#  템플릿 CI는 게이트 4종만 돌려 '템플릿 자체'를 검사한다.)
# 이 레포의 "통과" 정의 = exit 0. 스택 무관.
#
# v2.38: 게이트 목록을 여기 하나로 모았다.
#   이전엔 이 파일이 게이트 2개(spec·golden)만 돌리고, CI(ci.example.yml)가
#   다른 4개(spec·golden·escalation·consistency)를 따로 돌았다. 겹치는 건
#   둘뿐이라 어느 쪽도 전부를 보지 않았다: 실사용에서 실제로 발견된 사고다.
#   목록이 두 벌이면 반드시 어긋난다. 이제 CI는 이 파일을 그대로 돌린다(ci.example.yml).
# v2.52: 게이트 4줄 자체는 gates.sh로 옮겼다. 템플릿 CI 2개도 같은 파일을 부른다.
set -eu
# 1~4) 게이트 4종(명세·골든셋·에스컬레이션·요약부 정합). 목록 정본은 gates.sh (v2.52)
sh docs/ops/kit/gates.sh
# 5) 이 프로젝트 검사: 아래를 이 레포의 실제 검사 명령으로 교체 (스택 무관)
#    스택별 시작점: docs/ops/kit/recipes/ (Node/Python/GAS/정적웹)
#    여러 스택을 함께 쓰면 레시피를 이어 붙인다 (recipes/README.md '혼용' 참고)
echo "verify.sh 미구현: 5)를 실제 검사 명령으로 교체하세요(이 상태는 통과 아님)" >&2; exit 1

# stop-verify-gate 훅(켜져 있으면)이 참조하는 검증 흔적
mkdir -p .claude && touch .claude/.last-verify

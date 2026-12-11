#!/usr/bin/env sh
# [이식용 시드] 기존 프로젝트에 이 루프를 이식할 때 복사해 가는 verify.sh 시작점.
# 게이트 목록 정본은 gates.sh다(v2.52). 이 파일은 그걸 부르기만 하니 게이트가 바뀌어도 고칠 필요 없다.
# 예전엔 게이트를 여기 직접 나열해서 루트와 따로 맞춰야 했고, 실제로 이 파일이 게이트 2종에
# 멈춰 이식받은 프로젝트가 절반만 검사받을 뻔했다(v2.39 전수조사).
#
# 이 레포의 "통과" 정의 = 이 스크립트가 exit 0. 기술스택 무관.
# 아래 검사 영역을 이 프로젝트의 실제 명령으로 교체한다.
# 비운 채로 두면 의도적으로 실패한다 → 검증 빈칸(즉흥 검증)을 원천 차단.
set -eu

# --- 게이트(스택 무관, 그대로 둠) ------------------------------------------
sh docs/ops/kit/gates.sh   # 게이트 4종. 목록 정본은 gates.sh (v2.52: 여기 다시 나열하지 않는다)

# --- 채우기: 이 프로젝트의 기술 검사로 교체 --------------------------------
# 예) pnpm install --frozen-lockfile && pnpm lint && pnpm typecheck && pnpm test && pnpm build
# 예) make lint test
# 예) uv run ruff check . && uv run pytest
# 예) cargo fmt --check && cargo clippy -- -D warnings && cargo test
echo "verify.sh 미구현: 기술 검사 명령으로 교체하세요(이 상태는 통과가 아님)" >&2; exit 1
# --------------------------------------------------------------------------

# stop-verify-gate 훅(켜져 있으면)이 참조하는 검증 흔적
mkdir -p .claude && touch .claude/.last-verify

# docs/ops: 하네스(강제) 설계 + 운영 루프 정본

- `agent-loop.md`: 행동 루프 정본 (루트 `AGENTS.md`가 @import, Claude Code는 `CLAUDE.md` → `AGENTS.md` 경유)
- `spec-interview.md`: 착수 전 명세 인터뷰 절차(막연한 목표 방지). 상시 로드 아님: /spec·/init-project가 읽음
- `harness-design.md`: 게이트 강도·설계 (셋업 때만 참조)
- `CLAUDE.template.md`: 기존 레포에 이식할 때 쓰는 지침 파일 시드(채운 뒤 루트 `AGENTS.md`로 저장)
- `apply-loop.prompt.md`: 이 체제를 *기존* 다른 레포에 이식하는 부트스트랩 프롬프트
- `kit/`: 게이트 4종 · `gates.sh`(게이트 목록 정본) · 상태 판정기 · verify.sh 이식용 시드 · ci.example.yml. 훅·권한 정본은 `.claude/`(kit 사본 없음)

설치형 게이트(실제 차단)는 루트 `.github/`·`.claude/`에 배치됨.

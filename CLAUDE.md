<!-- Claude Code 진입점. 규칙 정본은 AGENTS.md(모든 도구 공통)다.
     v2.52: 예전엔 "CLAUDE.md를 AGENTS.md로 복사"하라고 안내해 두 벌이 생겼다.
     Claude Code는 CLAUDE.md가 있으면 AGENTS.md를 따로 읽지 않으므로, 여기서 import한다.
     이 파일엔 Claude Code 전용 내용만 둔다. 공통 규칙을 여기 복사하지 않는다. -->

@AGENTS.md

## Claude Code 전용
- 로드 카나리: 세션 시작 시 위 import가 안 보이면(/memory) 작업 전에 먼저 알린다.
- 슬래시 명령은 `.claude/commands/`, 훅은 `.claude/hooks/`(HOOKS.md), 권한은 `.claude/settings.json`(PERMISSIONS.md).

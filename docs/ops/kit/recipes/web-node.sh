# --- 3) 이 프로젝트 검사: Node/TypeScript 웹·API ---------------------------
# 교체 가이드: package.json의 실제 script 이름에 맞춰라. 없는 단계는 지운다.
# 의존 설치는 lockfile 기준으로(재현성). 아래는 npm 기준: pnpm/yarn이면 바꿔라.

npm ci                          # lockfile 그대로 설치 (npm install 아님)
npm run lint                    # 린트 (없으면 삭제)
npx tsc --noEmit                # 타입체크 (JS 프로젝트면 삭제)
npm test                        # 테스트. 아직 없으면 이 줄을 지우고 BACKLOG에 기록한다.
                                # --if-present는 쓰지 않는다: 테스트가 없는데 통과로 보인다(v2.53)
npm run build                   # 빌드 (SSR/번들이면 필수, 없으면 삭제)
# 화면 테스트(Playwright 등)는 여기 넣지 않는다: 기능 완성 때 그 기능 것 1번, 배포 전 전체 1번(agent-loop ④).
# 테스트 하나의 제한 시간은 약 1분 이하로 둔다(예: playwright.config의 timeout). 길면 멈춘 테스트를 끝없이 기다린다.
# --------------------------------------------------------------------------

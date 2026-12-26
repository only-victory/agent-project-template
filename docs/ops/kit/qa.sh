#!/usr/bin/env sh
# qa: 검사를 돌리되, 출력은 파일에 두고 대화에는 요약 한 줄과 실패 내용만 보낸다 (v2.54).
#
# 왜 있나 (실마찰): 전체 화면 시험 1번의 출력 1,964줄(약 20만 자)이 매번 대화로 들어와 토큰을 먹었다.
#   값 하나가 빠져 27건이 헛실패하고 23분을 다시 돌렸다. 늘 건너뛰던 시험이 4일간 낡은 채 아무도 몰랐다.
#   같은 내용의 글 규칙은 이미 있었지만 지켜지지 않았고, 고친 건 이런 스크립트였다(지침 ≠ 강제).
#
# 쓰는 법:
#   sh docs/ops/kit/qa.sh run <이름> [--need 변수]... [--no-skip] [--tail N] -- <명령...>
#       --need 변수   그 환경 값이 비어 있으면 명령을 시작하지 않고 바로 끝낸다(exit 2). 여러 번 쓸 수 있다.
#       --no-skip     건너뛴 검사가 1건이라도 있으면 실패로 끝낸다. 배포 전 전체 실행에 쓴다.
#       --tail N      실패했을 때 보여 줄 기록의 마지막 줄 수(기본 40).
#   sh docs/ops/kit/qa.sh last [N]    최근 실행 N개(기본 5)의 요약
#   sh docs/ops/kit/qa.sh stats       이름별 횟수·실패·걸린 시간 합계 (/retro가 읽는다: 짐작 말고 숫자로)
#
# 예:
#   sh docs/ops/kit/qa.sh run verify -- ./verify.sh
#   sh docs/ops/kit/qa.sh run e2e-all --need DATABASE_URL --no-skip -- npx playwright test
#
# 남기는 것: .qa/<이름>-<시각>.log (전체 출력), .qa/history.tsv (시각·이름·결과·초·건너뜀·기록 경로)
# 끝나는 값: 명령의 exit 값 그대로. 필요한 값이 없으면 2. --no-skip인데 건너뜀이 있으면 1.
# 건너뜀 세는 법: 기록에서 마지막 "<숫자> skipped" 또는 "<숫자> 건너뜀"을 읽는다(Playwright·pytest·Jest·Vitest 꼴).
#   그런 줄이 없으면 0으로 본다. 도구가 다른 말로 적으면 못 센다: 그 도구에선 --no-skip을 믿지 않는다.
# 의존: POSIX sh + awk + date.
set -u
dir=.qa
hist=$dir/history.tsv

die() { printf '[qa] %s\n' "$1" >&2; exit 2; }

cmd=${1:-}
[ $# -gt 0 ] && shift

case "$cmd" in
run)
  label=${1:-}
  [ $# -gt 0 ] && shift
  case "$label" in
    ''|*[!A-Za-z0-9._-]*) die "이름은 영문·숫자·점·밑줄·빼기만 쓴다: '$label'" ;;
  esac
  noskip=0; tailn=40; missing=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --need)
        [ $# -ge 2 ] || die "--need 뒤에 변수 이름이 없다"
        case "$2" in ''|[0-9]*|*[!A-Za-z0-9_]*) die "변수 이름이 이상하다: '$2'" ;; esac
        eval "val=\${$2:-}"
        [ -n "$val" ] || missing="$missing $2"
        shift 2 ;;
      --no-skip) noskip=1; shift ;;
      --tail)
        [ $# -ge 2 ] || die "--tail 뒤에 숫자가 없다"
        case "$2" in ''|*[!0-9]*) die "--tail은 숫자만: '$2'" ;; esac
        tailn=$2; shift 2 ;;
      --) shift; break ;;
      *) die "모르는 옵션: '$1' (명령 앞에 -- 를 넣었나?)" ;;
    esac
  done
  [ $# -gt 0 ] || die "돌릴 명령이 없다. -- 뒤에 명령을 적는다"

  mkdir -p "$dir" || die "$dir 폴더를 만들 수 없다"
  ts=$(date +%Y%m%d-%H%M%S)

  if [ -n "$missing" ]; then
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$ts" "$label" 2 0 0 "-" >> "$hist"
    printf '[qa] %s: 시작 안 함. 필요한 값이 비어 있다:%s\n' "$label" "$missing" >&2
    exit 2
  fi

  log=$dir/$label-$ts.log
  start=$(date +%s)
  "$@" > "$log" 2>&1
  rc=$?
  secs=$(( $(date +%s) - start ))

  skipped=$(grep -Eio '[0-9]+ +(skipped|건너뜀)' "$log" 2>/dev/null | tail -1 | awk '{ print $1 + 0 }')
  [ -n "$skipped" ] || skipped=0

  verdict=통과
  if [ "$rc" -ne 0 ]; then
    verdict=실패
  elif [ "$noskip" -eq 1 ] && [ "$skipped" -gt 0 ]; then
    verdict="실패(미검증이 있음)"; rc=1
  fi

  line="[qa] $label: $verdict (${secs}초)"
  [ "$skipped" -gt 0 ] && line="$line · 미검증 ${skipped}건(건너뜀: 통과로 세지 않는다)"
  line="$line · 기록 $log"
  printf '%s\n' "$line"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$ts" "$label" "$rc" "$secs" "$skipped" "$log" >> "$hist"

  if [ "$rc" -ne 0 ]; then
    printf -- '--- 기록의 마지막 %s줄 (전체는 %s) ---\n' "$tailn" "$log"
    tail -n "$tailn" "$log"
  fi
  exit "$rc"
  ;;

last)
  n=${1:-5}
  case "$n" in ''|*[!0-9]*) die "last 뒤는 숫자만: '$n'" ;; esac
  [ -f "$hist" ] || { echo "[qa] 아직 실행 기록이 없다"; exit 0; }
  tail -n "$n" "$hist" | awk -F '\t' '{
    v = ($3 == 0) ? "통과" : (($3 == 2 && $6 == "-") ? "시작 안 함" : "실패")
    s = ($5 > 0) ? " · 미검증 " $5 "건" : ""
    printf "%s  %s: %s (%s초)%s · %s\n", $1, $2, v, $4, s, $6
  }'
  ;;

stats)
  [ -f "$hist" ] || { echo "[qa] 아직 실행 기록이 없다"; exit 0; }
  awk -F '\t' '
    { n[$2]++; t[$2] += $4; if ($3 != 0) f[$2]++; if ($5 > 0) k[$2]++; all += $4 }
    END {
      for (l in n) printf "%d\t%s\t%d\t%d\t%d\n", t[l], l, n[l], f[l] + 0, k[l] + 0
      printf "%d\t%s\t%d\t%d\t%d\n", all, "(합계)", NR, 0, 0
    }' "$hist" | sort -rn | awk -F '\t' '
    BEGIN { print "이름\t횟수\t실패\t미검증 있던 실행\t걸린 시간" }
    $2 == "(합계)" { tot = sprintf("합계\t%d\t-\t-\t%d분 %d초", $3, $1 / 60, $1 % 60); next }
    { printf "%s\t%d\t%d\t%d\t%d분 %d초\n", $2, $3, $4, $5, $1 / 60, $1 % 60 }
    END { print tot }'
  ;;

*)
  die "쓰는 법: qa.sh run <이름> [--need 변수]... [--no-skip] [--tail N] -- <명령> | qa.sh last [N] | qa.sh stats"
  ;;
esac

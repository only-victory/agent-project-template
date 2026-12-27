#!/usr/bin/env sh
# guard-test: guard.sh가 막을 것을 막고 통과시킬 것을 통과시키는지 잰다 (v2.55).
# 왜: v2.50에 51종을 실측했지만 목록을 레포에 남기지 않아, 그 뒤 생긴 구멍을 아무도 못 봤다.
#     목록(guard-cases.txt)과 이 파일을 같이 두고 CI가 돌린다. guard.sh를 고치면 여기서 걸린다.
# 사용: sh .claude/hooks/guard-test.sh        (통과 exit 0, 하나라도 틀리면 exit 1)
# 훅과 같은 입력 꼴(JSON, stdin)로 넣고 exit 값만 본다. 실제 명령은 하나도 실행하지 않는다.
dir=$(dirname "$0"); g="$dir/guard.sh"; f="$dir/guard-cases.txt"
[ -f "$g" ] && [ -f "$f" ] || { echo "guard-test: guard.sh 또는 guard-cases.txt가 없다" >&2; exit 1; }
ok=0; bad=0
while IFS= read -r line; do
  case "$line" in ''|'#'*) continue ;; esac
  exp=${line%%|*}; c=${line#*|}
  json=$(printf '%s' "$c" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/<NL>/\\n/g')
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$json" | sh "$g" >/dev/null 2>&1; got=$?
  if [ "$got" = "$exp" ]; then ok=$((ok + 1))
  else bad=$((bad + 1)); printf '틀림: 기대 %s, 실제 %s | %s\n' "$exp" "$got" "$c" >&2; fi
done < "$f"
[ $((ok + bad)) -gt 0 ] || { echo "guard-test: 시험이 0건이다(목록이 비었다)" >&2; exit 1; }
printf 'guard-test: %s건 중 %s건 맞음\n' "$((ok + bad))" "$ok"
[ "$bad" -eq 0 ]

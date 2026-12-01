#!/usr/bin/env bash
# flow の result-<step>-<attempt>.json を書いた直後に、flow が受け付ける形か確かめる（PostToolUse: Write|Edit）。
# 規則は ~/projects/flow の src/core/state.ts（result）と src/core/db-reset.ts（isDbResetRequest）に合わせる。
set -euo pipefail
f=$(jq -r '.tool_input.file_path // empty')
case "$f" in */flow/result-*.json) ;; *) exit 0 ;; esac
[ -f "$f" ] || exit 0
if ! err=$(jq -r '
  def s: type == "string" and (gsub("\\s"; "") | length > 0);
  [
    (if (.result | IN("ok","ng","blocked","failed")) then empty else "result は ok / ng / blocked / failed のどれか" end),
    (if (.summary | s) then empty else "summary は空でない文字列" end),
    (if (.summary | type) == "string" and ((.summary | gsub("^\\s+|\\s+$"; "") | split("\n") | length) > 3) then "summary は 3 行まで" else empty end),
    (if (.artifacts | type) == "array" and all(.artifacts[]; type == "string") then empty else "artifacts は文字列の配列" end),
    (if .result == "blocked" and ((.needs | s) | not) then "blocked のとき needs は空でない文字列（配列にしない）" else empty end),
    (if .db_reset == null then empty
     elif .result != "blocked" then "db_reset は result: blocked のときだけ"
     elif ((.db_reset.id | type) == "string" and (.db_reset.id | test("^[a-zA-Z0-9_-]{1,64}$"))
           and (.db_reset.mode | IN("snapshot","seed")) and (.db_reset.reason | s)) then empty
     else "db_reset は id（英数字・-・_）、mode（snapshot / seed）、reason（空でない文字列）" end)
  ] | .[]' "$f" 2>&1); then
  echo "$f は JSON として読めません: $err" >&2
  exit 2
fi
if [ -n "$err" ]; then
  printf '%s は flow の result の形（仕様書 3.3）になっていません。直して書き直してください:\n%s\n' "$f" "$err" >&2
  exit 2
fi

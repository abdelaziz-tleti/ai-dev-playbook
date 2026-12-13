#!/bin/sh
# Shows model, effort, context used and session cost; nudges /clear when the context grows.
CLEAR_HINT_TOKENS=${CLEAR_HINT_TOKENS:-120000}
jq -r --argjson hint "$CLEAR_HINT_TOKENS" '
  (.context_window.current_usage // {}) as $u
  | (($u.input_tokens // 0) + ($u.cache_read_input_tokens // 0) + ($u.cache_creation_input_tokens // 0)) as $ctx
  | "\(.model.display_name // "?")"
    + (if .effort.level then " \(.effort.level)" else "" end)
    + " | ctx \(($ctx/1000)|floor)k (\(.context_window.used_percentage // 0 | floor)%)"
    + " | $\(.cost.total_cost_usd // 0 | . * 100 | floor / 100)"
    + (if $ctx >= $hint then " | new task? /clear" else "" end)
'

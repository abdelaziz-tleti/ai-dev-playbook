#!/bin/sh
# UserPromptSubmit hook: shows the user (not Claude) a reminder to raise effort on
# hard tasks. Output is JSON systemMessage only, so it adds no tokens to the context.
jq -c '
  (.prompt // "" | ascii_downcase) as $p
  | if ($p | test("^/effort|ultrathink")) then empty
    elif ($p | test("\\b(bug|debug|crash|flaky|race|fraud|ato\\b|incident|investig|enqu[eê]t|s[eé]curit|security|vuln|migration|r[eé]gression|regression|perf)"))
    then {systemMessage: "Hard task? /effort high (or ultrathink for one message), then back to medium."}
    else empty end
'

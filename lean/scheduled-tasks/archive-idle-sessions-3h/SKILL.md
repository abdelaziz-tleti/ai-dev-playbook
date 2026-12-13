---
name: archive-idle-sessions-3h
description: Archive local Claude Code sessions idle for more than 3 hours to cut resource use
---

Maintenance task. Answer in one line at most, no comment.
1. Load the tools with ToolSearch: "select:mcp__ccd_session_mgmt__list_sessions,mcp__ccd_session_mgmt__archive_session".
2. Call list_sessions with limit=100 (without include_archived).
3. For each session that meets ALL of these conditions, call archive_session (session_id + label + reason "inactive >3h"):
   - live == true
   - isRunning == false and state is "idle" or "needs_input" (never "working", never "failed")
   - pinned != true
   - lastActivityAt is older than 3 hours from the current time (check with Bash `date -u`)
4. Never archive a session that is working or pinned. Never delete anything (never delete_session). If archive_session refuses a session for a reason other than the one in step 7, move to the next one without retrying.
5. Finish with: "N session(s) archived: titles".
6. Last action: archive your own session with archive_session session_id "self".
7. If the auto-mode classifier says a hook modified the call input, repeat the call ONCE, as the only action, with exactly the input quoted in the error. If refused again, do not retry and write "auto-archive refused" in your final line.

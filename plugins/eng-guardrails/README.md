# eng-guardrails

Engineering guardrails for AI coding agents. This plugin adds four things to Claude and needs no setup, no hooks and no scripts.

- `core-rules`: a condensed rule set covering security, zero regression, testing, code review and evidence-based investigation. Claude loads it when it writes, reviews or debugs code.
- `best-practices-guardian`: a review agent that audits a codebase against those rules, with security as the first priority.
- `caveman`: a skill that makes answers short and direct to save output tokens.
- `token-lean`: a skill that reduces input tokens by searching before reading and keeping command output small.

## Usage

Install the plugin, then ask Claude to "follow the core rules", to "review this change with the best-practices-guardian agent", or to answer in caveman mode. Source and the full rule set: https://github.com/abdelaziz-tleti/ai-dev-playbook

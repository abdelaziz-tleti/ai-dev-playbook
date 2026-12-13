# GreenDev

Safer, leaner AI coding. GreenDev gives Claude a short set of proven engineering rules, an agent that audits code against them, and two skills that cut token use. It needs no setup and no account, and it makes no network calls.

## What problem it solves

AI coding agents tend to guess names, skip tests, change more than asked and claim success without proof. They also waste tokens by reading whole files. GreenDev pushes the agent toward careful, verified, minimal work.

## What you get

- `core-rules` (skill): a condensed rule set. Security comes first, then zero regression, then clean design and style. It covers testing with a failing test first, code review severity levels, authentication and payment safety, and how to back every claim with evidence. Claude loads it when it writes, reviews or debugs code.
- `best-practices-guardian` (agent): audits a codebase or a change against those rules and reports findings by severity, with security as the first priority. It also runs root-cause investigations with proof and traceability.
- `caveman` (skill): short, direct answers that keep full technical accuracy and cut output tokens.
- `token-lean` (skill): reads less and prints less, by searching before reading and keeping tool output small.

## Example prompts

1. "Follow the core rules and add input validation to the signup form."
2. "Review my current changes with the best-practices-guardian agent and list CRITICAL and HIGH issues."
3. "Investigate why this report shows duplicate orders. Label each claim PROVEN, HYPOTHESIS or RULED OUT."
4. "Answer in caveman mode and keep it lean."

## Who it is for

Developers and teams who use Claude for code and want consistent, reviewable, lower-cost results.

## Privacy and support

Collects no data. Everything stays in your session. Questions and issues go to the issue tracker of the ai-dev-playbook project on GitHub, linked from this plugin's homepage field. MIT licensed.

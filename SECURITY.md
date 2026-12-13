# Security policy

This repository ships Markdown rules and shell installers that write into `~/.claude/`.

## Reporting a vulnerability

Please report privately through GitHub's "Report a vulnerability" (Security tab) rather than a public issue. Include the file, the command and the observed behavior. Expect a first answer within 7 days.

## Scope

In scope: installer scripts overwriting or deleting user files unexpectedly, unsafe handling of `settings.json`, hooks that execute untrusted input.
Out of scope: opinions about the rules themselves (open a normal issue).

Every installer run backs up touched files under `~/.claude/backups/`.

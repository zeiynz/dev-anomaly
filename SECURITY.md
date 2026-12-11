# Security

## What the scripts do
* `scan_project.sh` and `impact.sh` read project files. They make no network calls.
* `verify.sh` lists checks by default. With `--run` it executes the project's own code with your permissions and environment.

## Limits
The rules in SKILL.md guide the agent, they do not enforce anything. Keep agent permission prompts on and run untrusted repositories in a container without secrets.

## Reporting a vulnerability
Use "Report a vulnerability" under the repository's Security tab. Do not open a public issue.

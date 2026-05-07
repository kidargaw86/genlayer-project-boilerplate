# Branching and CI Rules

This repository uses a PR-first workflow.

## Main Branch Protection

- `main` is protected and should not receive direct pushes.
- All changes must come from Pull Requests.
- At least one successful CI run is required before merge.

> Note: GitHub branch protection must be enabled in repository settings to enforce this fully.

## Common Branch Naming Rules

Use one of these prefixes:

- `feature/<short-description>`
- `fix/<short-description>`
- `chore/<short-description>`
- `docs/<short-description>`
- `refactor/<short-description>`
- `hotfix/<short-description>`

Examples:

- `feature/health-endpoint-ui`
- `fix/mobile-health-timeout`
- `docs/setup-and-run-guide`

## Pull Request Rules

- Keep PRs focused and small when possible.
- Link related issue/task if available.
- Ensure CI passes before requesting merge.
- Do not merge if direct push guard fails.

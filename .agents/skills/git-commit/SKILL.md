---
name: git-commit
description: >-
  Create well-structured, descriptive Git commits following Conventional Commits
  with pre-commit safety and quality checks for vgreen_mobile. Use when the user
  asks to commit changes, write a commit message, or review staged/unstaged diffs
  before committing.
---

# Git Commit

Create clean, atomic, and descriptive commits tailored to `vgreen_mobile`.

## Commit Message Format (Conventional Commits)

```text
<type>(<scope>): <short imperative summary>

- <what changed and why (concise bullet)>
- <secondary change or verification note, if applicable>
```

### Allowed Types
- `feat`: New user-facing feature or capability
- `fix`: Bug fix
- `refactor`: Code restructuring without behavior change
- `style`: Formatting, lint, or UI polish only
- `test`: Adding or updating unit/widget tests
- `docs`: Documentation, rules, or skills updates
- `build`: Gradle, dependencies (`pubspec.yaml`), or build config
- `chore`: Tooling, `.gitignore`, hooks, or maintenance

### Common Scopes
- Feature name under `lib/features/<feature>` (e.g., `auth`, `home`, `profile`)
- Core/shared modules: `core`, `theme`, `widgets`, `routing`, `di`
- Platform/tooling: `android`, `deps`, `git`, `skills`, `rules`

### Writing Rules
- Subject line: lowercase, imperative mood ("add", "fix", "update", not "added"), no trailing period, max ~72 characters.
- Body: 1–4 concise bullets explaining **what** changed and **why** (not just repeating filenames).
- Keep commits focused: if unrelated changes exist, suggest splitting into separate commits.

## Step-by-Step Procedure

### 1. Inspect Repository State
Run:
```bash
git status
git diff --stat
```
Check staged and unstaged changes:
- Ensure **no** secrets, `.env` files, keystores (`*.jks`, `*.keystore`), or generated artifacts (e.g. `graphify-out/`, `build/`) are included.

### 2. Pre-Commit Verification (when Dart/Flutter files changed)
If any `.dart` files or `pubspec.yaml` were modified:
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
Do not commit broken formatting, analyzer errors, or failing tests unless the user explicitly asks for a WIP commit.

### 3. Draft & Confirm Commit Message
Present the list of files to be committed and the proposed commit message to the user for confirmation (unless the user already asked to commit directly without preview).

### 4. Stage & Commit
Stage the intended files explicitly (avoid blind `git add -A` if unrelated untracked files exist) and commit:
```bash
git add <files>
git commit -m "<subject>" -m "<body>"
```
Verify with `git log -1 --stat`.

# Git Workflow

A clean Git history is created by committing small, working changes with clear messages. Generated files, local IDE settings and signing keys are excluded by `.gitignore`.

## Initialize the repository

Run these commands from the project root after extracting the ZIP:

```bash
git init
git branch -M main
git add .
git commit -m "chore: scaffold Flutter task manager"
```

## Suggested commit sequence for future work

Use one logical change per commit, for example:

```text
feat: add onboarding screen and supplied artwork
feat: build responsive home dashboard
feat: add task filtering and status updates
feat: add profile screen and preferences
refactor: separate providers and reusable UI components
test: cover task and profile state providers
docs: document setup and app architecture
```

The sequence above is a suggested history for future commits, not a claim that those commits already exist in this ZIP. Do not commit `build/`, `.dart_tool/`, local signing files, or generated platform-specific secrets.

## Before pushing

```bash
flutter pub get
flutter analyze
flutter test
git status
git log --oneline --decorate -5
```

Then connect the repository to GitHub and push:

```bash
git remote add origin https://github.com/YOUR-USERNAME/hifah-task-manager.git
git push -u origin main
```

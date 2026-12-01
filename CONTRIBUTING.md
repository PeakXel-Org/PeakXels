# Contributing Guidelines

This document defines the conventions, rules, and procedures that all team members must follow when contributing to the Astrologika project. These guidelines help maintain an organized workflow, consistent codebase, and effective team collaboration.

## 1. General Collaboration Rules

- All team members must work using their assigned feature branches.
- Do not push commits directly to the `main` or `development` branches.
- The `development` branch serves as the shared integration branch for combining and testing features.
- The `main` branch serves as the stable branch containing tested and approved versions of the project.
- All changes intended for `development` or `main` must be submitted through a Pull Request (PR).
- Always synchronize your local `main` and `development` branches with their respective remote branches.
- Use the latest `development` branch as the starting point for all new feature branches.
- Follow the established branch naming and commit message conventions.
- Keep commits focused on specific changes.
- Test your changes before creating a PR.
- Communicate with the team when encountering conflicts, issues, or significant changes.

## 2. Branch Naming Convention

All feature branches must follow this format:

`type/linear-issue-id/short-description`

### Branch Types

| Type | Purpose | Example |
|---|---|---|
| `feat` | New gameplay features or functionality | `feat/pea-107-machine-interaction` |
| `fix` | Bug fixes and corrections | `fix/pea-108-door-collision` |
| `refactor` | Improve code structure without changing behavior | `refactor/pea-109-collision-system` |
| `docs` | Documentation changes | `docs/pea-110-update-readme` |
| `test` | Adding or updating tests | `test/pea-111-player-movement` |
| `chore` | Project maintenance and configuration | `chore/pea-112-project-setup` |

### Branch Naming Rules

- Always use lowercase letters.
- Use hyphens to separate words in the description.
- Include the corresponding Linear issue ID.
- Keep descriptions short, simple, and readable.
- Create a separate branch for each assigned task or user story.
- Do not use spaces or special characters in branch names.
- The permanent `main` and `development` branches are exceptions to the feature branch naming convention.

## 3. Commit Message Convention

All commit messages must follow the Conventional Commits format:

`type(scope): description`

### Commit Types

| Type | Purpose | Example |
|---|---|---|
| `feat` | Introduces a new feature | `feat(player): add player movement` |
| `fix` | Fixes a bug | `fix(door): correct collision detection` |
| `refactor` | Improves existing code structure | `refactor(collision): centralize collision handling` |
| `docs` | Updates documentation | `docs(readme): update project description` |
| `test` | Adds or updates tests | `test(player): add movement tests` |
| `chore` | Performs maintenance tasks | `chore(godot): update project settings` |

### Commit Message Rules

- Use lowercase letters for the type, scope, and description.
- Write a short, simple, and readable description.
- Use the present tense and an imperative style.
- Do not end the description with a period.
- Keep each commit focused on a specific change.
- Avoid vague messages such as `update`, `changes`, or `fixes`.

## 4. Pulling and Synchronization Rules

All team members must keep their local `main` and `development` branches synchronized with their respective remote branches.

### Synchronize the Main Branch

```bash
git switch main
git pull origin main
```

### Synchronize the Development Branch

```bash
git switch development
git pull origin development
```

### Create a New Feature Branch

Always create feature branches from the latest `development` branch.

```bash
git switch development
git pull origin development
git switch -c feat/pea-130-main-challenge-progression
```

### Update an Existing Feature Branch

If `development` receives new changes while you are working:

```bash
git switch development
git pull origin development
git switch feat/pea-130-main-challenge-progression
git merge development
```

### Synchronization Rules

- Keep your local `main` synchronized with `origin/main`.
- Keep your local `development` synchronized with `origin/development`.
- Always use the latest `development` branch as the starting point for new feature branches.
- Keep existing feature branches updated with `development` when necessary.
- Do not merge `main` into feature branches unless specifically required.
- Resolve merge conflicts carefully.
- Test your changes after resolving conflicts.
- Never overwrite another developer's work.

## 5. Pushing Rules

All developers must push their changes to their respective feature branches.

### First Push

```bash
git push -u origin feat/pea-107-machine-interaction
```

### Subsequent Pushes

```bash
git push
```

### Pushing Rules

- Push only to your assigned feature branch during feature development.
- Never push directly to `main` or `development`; both branches are protected.
- Do not push unfinished or untested changes to shared branches.
- Make sure your commits follow the established convention.
- Review your changes before pushing.
- Ensure that unnecessary files, temporary files, and generated files are not included.
- Push regularly to keep your remote feature branch updated.
- Use a Pull Request to integrate your feature branch into `development`.

## 6. Pull Request Guidelines

Pull Requests are required for **all changes targeting both `development` and `main`**.

### Feature Branch to Development

- Submit a PR from your feature branch into `development`.
- The base branch must be `development`.
- The source branch must be your assigned feature branch.
- Include a clear title, summary of changes, and related Linear issue.
- Include testing and verification details.
- Attach screenshots or recordings when applicable.
- Refer to `.github/PULL_REQUEST_TEMPLATE.md` for the required PR format.

### Development to Main

- Submit a separate PR from `development` into `main` when changes are ready for the stable branch.
- The base branch must be `main`.
- The source branch must be `development`.
- Include a summary of the changes and relevant Linear issues.
- Include testing and verification details.
- Refer to `.github/PULL_REQUEST_TEMPLATE.md` for the required PR format.

### Pull Request Requirements

Every PR targeting `development` or `main` must meet these requirements:

- Use a clear and meaningful PR title following the team's commit convention where appropriate.
- Explain what changed and why.
- Identify the related Linear issue.
- Provide a brief description of important modifications.
- Include testing and verification details.
- Attach screenshots or recordings when applicable.
- Complete the PR checklist.
- Ensure the required automated CI check, `Validate Godot Project`, passes.
- Obtain at least two approvals from other team members.
- Address requested changes and resolve all review conversations before merging.

## 7. Code Review Guidelines

Every PR targeting `development` or `main` must be reviewed by at least two other team members before merging.

### Reviewer Responsibilities

Reviewers must check the following:

- **Functionality:** Verify that the implemented feature works as intended.
- **Code Quality:** Check readability, consistency, and maintainability.
- **Architecture and Design:** Ensure that the implementation follows the project's established architecture and design decisions.
- **Error Handling:** Check how the implementation handles unexpected situations and potential errors.
- **Compatibility:** Ensure that the changes do not negatively affect existing game functionality.
- **Testing:** Verify that appropriate testing has been performed.

### Review Expectations

- Provide clear and constructive feedback.
- Explain identified problems and suggest improvements when necessary.
- Ask questions when the implementation is unclear.
- Do not approve changes that contain unresolved critical issues.
- Developers must address requested changes before merging.
- Required approvals and review conversations must remain valid at the time of merging.

## 8. CI and Branch Protection

The `main` and `development` branches are protected by repository rulesets.

- Direct pushes to `main` and `development` are not allowed.
- Changes must be submitted through a PR.
- The `Validate Godot Project` GitHub Actions check must pass before a PR can be merged.
- PRs must have at least two approvals from other team members.
- Stale approvals are dismissed when new reviewable changes are pushed.
- The most recent reviewable push must receive approval.
- All review conversations must be resolved.
- The branch must be up to date with its base branch before merging.
- Force pushes and deletion of the protected branches are not allowed.

The GitHub Actions workflow runs the Godot project validation for pull requests targeting `main` and `development`. It also runs on pushes according to the workflow configuration. A successful workflow run does not replace the required PR reviews and approvals.

## 9. Merging Rules

All team members must follow the established integration and release procedures to maintain code consistency and project stability.

### Feature Branch to Development

A feature branch may be merged into `development` only through a PR when:

- The assigned feature or task has been implemented.
- The changes have been tested by the developer.
- The developer has reviewed the changes for unnecessary files or unrelated modifications.
- Potential merge conflicts have been addressed.
- At least two other team members have approved the PR.
- All review conversations have been resolved.
- The `Validate Godot Project` CI check has passed.
- The PR branch is up to date with `development`.
- The changes do not introduce known critical issues that affect existing functionality.

### Development to Main

Changes from `development` may be merged into `main` only through a PR when:

- The changes have been tested and verified in `development`.
- At least two other team members have approved the PR.
- All requested changes have been addressed.
- All review conversations have been resolved.
- The `Validate Godot Project` CI check has passed.
- The PR branch is up to date with `main`.
- No unresolved critical issues or known bugs remain that affect the stable release.

### Merging Convention

- Use **Squash and merge** as the preferred merging method for PRs into both `development` and `main`.
- Do not merge your own PR without the required approvals.
- Do not bypass established review, CI, or merging requirements.
- Delete feature branches after their changes have been successfully merged and the branches are no longer needed.
- Do not delete the permanent `main` and `development` branches.

## 10. Merge Conflict Resolution

All team members must resolve merge conflicts carefully to maintain code consistency and prevent unintended changes.

### Merge Conflict Resolution Rules

- Review all conflicted files before making changes.
- Understand the differences between the conflicting versions.
- Preserve the intended functionality of both changes whenever possible.
- Do not automatically accept all incoming or current changes without reviewing them.
- Remove all conflict markers before completing the merge.
- Test the affected functionality after resolving conflicts.
- Communicate with the concerned team members when the correct implementation is unclear.
- Follow the established Conventional Commits format when creating separate commits for conflict-related code changes.
- Default Git-generated merge commit messages may be retained when completing merge operations.

### Merge Commit Messages

- Retain Git's default merge commit message whenever possible.
- Developers may edit merge commit messages for clarity when necessary.
- Merge commit messages are exempt from the Conventional Commits format.
- Conventional Commits must still be followed for regular feature, fix, refactor, and other development commits.

## 11. General Development Expectations

All team members are expected to:

- Follow the project's established coding standards and architecture.
- Write readable, organized, and maintainable code.
- Avoid unnecessary duplication.
- Keep changes within the scope of the assigned task.
- Test implemented features before submitting a PR to `development`.
- Respect existing implementations and other team members' contributions.
- Communicate technical decisions that may affect other parts of the project.

---

**Note:** All team members are expected to read, understand, and follow these guidelines throughout the development of Astrologika. Any changes to these conventions must be discussed and agreed upon by the team.

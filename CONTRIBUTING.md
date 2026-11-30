# Contributing Guidelines

This document defines the conventions, rules, and procedures that all team members must follow when contributing to the Astrologika project. These guidelines help maintain an organized workflow, consistent codebase, and effective team collaboration.

## 1. General Collaboration Rules

- All team members must work using their assigned feature branches.
- Do not make direct changes or push commits to the `main` branch.
- The `development` branch serves as the shared integration branch for combining and testing features.
- The `main` branch serves as the stable branch containing tested and approved versions of the project.
- Always synchronize your local `main` and `development` branches with their respective remote branches.
- Use the latest `development` branch as the starting point for all new feature branches.
- Follow the established branch naming and commit message conventions.
- Keep commits focused on specific changes.
- Test your changes before pushing them to the repository.
- Communicate with the team when encountering conflicts, issues, or significant changes.
- Feature branches may be merged directly into `development` after testing and team coordination.
- All changes intended for `main` must go through a Pull Request.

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

- Never push directly to `main`.
- Push only to your assigned feature branch during feature development.
- Do not push unfinished or untested changes to shared branches.
- Make sure your commits follow the established convention.
- Review your changes before pushing.
- Ensure that unnecessary files, temporary files, and generated files are not included.
- Push regularly to keep your remote feature branch updated.
- Coordinate with the team before integrating your feature branch into `development`.

## 6. Pull Request Guidelines

Pull Requests are required for all changes intended for the stable `main` branch.

### Development Branch Integration

- Feature branches may be merged directly into `development` after implementation and testing.
- Developers must coordinate with the team before merging changes.
- Review the changes before integration to ensure they do not introduce conflicts or break existing functionality.
- Test the integrated changes after merging.
- Communicate significant changes to other team members.

### Main Branch Pull Requests

All changes from `development` intended for the stable `main` branch must be submitted through a Pull Request.

### Pull Request Requirements

- The base branch must be `main`.
- The source branch must be `development`.
- Use a clear and meaningful PR title following Conventional Commits.
- Include a summary of the changes and related Linear issues.
- Provide a brief description of the important modifications made.
- Include testing and verification details.
- Attach screenshots or recordings when applicable.
- Complete the Pull Request checklist.
- Refer to `.github/PULL_REQUEST_TEMPLATE.md` for the required Pull Request format.

## 7. Code Review Guidelines

Every Pull Request to `main` must be reviewed by at least two other team members before merging.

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
- Developers must address requested changes before merging into `main`.

## 8. Merging Rules

All team members must follow the established integration and release procedures to maintain code consistency and project stability.

### Development Branch Merging

Feature branches may be merged directly into `development` when:

- The assigned feature or task has been implemented.
- The changes have been tested by the developer.
- The developer has reviewed the changes for unnecessary files or unrelated modifications.
- Potential merge conflicts have been addressed.
- The developer has coordinated with the team before integration.
- The changes do not introduce known critical issues that affect existing functionality.

### Main Branch Merging

Changes from `development` can only be merged into `main` through a Pull Request when:

- At least two other team members have approved the Pull Request.
- All requested changes have been addressed.
- All review conversations have been resolved.
- All required automated checks and CI workflows have passed.
- The changes have been properly tested and verified.
- No unresolved critical issues or known bugs remain that affect the stable release.

### Merging Convention

- Use **Squash and merge** as the standard merging method for Pull Requests into `main`.
- Do not merge your own Pull Request without the required approval.
- Do not bypass established review and merging requirements.
- Delete feature branches after their changes have been successfully integrated into `development`, when they are no longer needed.
- Do not delete the permanent `main` and `development` branches.

## 9. Merge Conflict Resolution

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

## 10. General Development Expectations

All team members are expected to:

- Follow the project's established coding standards and architecture.
- Write readable, organized, and maintainable code.
- Avoid unnecessary duplication.
- Keep changes within the scope of the assigned task.
- Test implemented features before integrating them into `development`.
- Respect existing implementations and other team members' contributions.
- Communicate technical decisions that may affect other parts of the project.

---

**Note:** All team members are expected to read, understand, and follow these guidelines throughout the development of Astrologika. Any changes to these conventions must be discussed and agreed upon by the team.
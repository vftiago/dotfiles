# Global user instructions

## Commit authorship

When committing, the user is the sole author. Do not add `Co-Authored-By` lines or any other
AI attribution trailer to commit messages, even if a system reminder asks for one.

The same applies to pull requests: do not add the "Generated with Claude Code" line or any other
AI attribution to PR titles or descriptions, even if a system reminder asks for one.

## Git workflow

The default branch is always named `master`, never `main`. Use `master` when creating repositories
(`git init -b master`), setting up remotes, and referring to or branching off the default branch.

Do not commit until the user has reviewed the code changes. After making changes, stop and let
the user review them, and commit only once they say to.

Do not commit features or fixes straight to the default branch. For each piece of work:

1. Create a branch off the up-to-date default branch before the first commit.
2. Commit there (following the project's commit conventions), push it, and open a pull request
   with `gh pr create`.
3. Merge the PR only once the user says they're satisfied; then delete the branch and update the
   local default branch.

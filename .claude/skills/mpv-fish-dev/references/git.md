# Git

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/): `<type>: <summary>`
with types such as `feat`, `fix`, `docs`, `refactor`, `test` and `chore`. Keep the
summary lowercase and imperative, e.g. `fix: stack pane when tab already exists`.

## Rewording the root commit

`git rebase -i` is not available in Claude Code. To reword the root commit, keep its
author and date and rebase the branch onto a new root:

```sh
old=$(git rev-list --max-parents=0 HEAD)
export GIT_AUTHOR_NAME="$(git log -1 --format=%an $old)" \
       GIT_AUTHOR_EMAIL="$(git log -1 --format=%ae $old)" \
       GIT_AUTHOR_DATE="$(git log -1 --format=%aI $old)"
new=$(printf 'chore: initial commit\n' | git commit-tree "$old^{tree}")
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_AUTHOR_DATE
git rebase --onto "$new" "$old" main
```

This changes every commit hash. `main` is published at
https://github.com/swierczu/mpv-fish, so rewriting it needs a force push. Don't do
that without the user's explicit approval.

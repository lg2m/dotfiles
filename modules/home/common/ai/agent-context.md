# Disk hygiene

Many agents share this machine's disk. Keep everything you create inside the
project so the user can see each project's footprint, and clean up after
yourself.

## Where files go

- Never write to `/tmp`, `/var/tmp` or `$HOME` scratch directories.
- The project root is the main checkout, not a worktree:
  `dirname "$(git rev-parse --path-format=absolute --git-common-dir)"`.
  Outside a git repo, it's the directory you were started in.
- Give each task one name and use these two paths:
  - `<root>/.lane/trees/<task>`: the git worktree
    (`git worktree add <root>/.lane/trees/<task> -b <branch>`).
  - `<root>/.lane/trees/<task>.tmp`: scratch files, build directories, VM
    images, downloads and logs.
- Point tools at the scratch directory: run commands with
  `TMPDIR=<root>/.lane/trees/<task>.tmp` (this covers `mktemp`, `nix develop`,
  compilers and test runners). Pass explicit output paths under it when a tool
  ignores `TMPDIR`.
- Don't copy a whole repo when a worktree or a sparse checkout will do.

## Cleanup

- Before you finish, delete `<task>.tmp` unless the user asked to keep the
  output, then remove your worktree (`git worktree remove <path>`, then
  `git worktree prune`). Keep a worktree only when its branch has unpushed work
  the user still needs, and say so.
- Never delete files you didn't create, or another agent's directory under
  `.lane/trees`, even if it looks abandoned.
- If a task needs more than ~10 GB of scratch space, check `df -h` first. If
  less than 50 GB would be free, ask before you start.
- When you finish, report anything large you left behind and its path.

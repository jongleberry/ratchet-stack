# A checkout that worktrees share

Every worktree of a repository shares one `.git/config`, and git writes it through
`.git/config.lock`. While one command holds that lock, every other command that writes the config
fails with `Unable to create '.../.git/config.lock': File exists`, in every worktree.

## Commands that write `.git/config`

- `git worktree add`, `remove`, and `move`.
- `git switch -c` and `git checkout -b` when they set up tracking, `git push -u`, and
  `git branch --set-upstream-to`.
- `git branch -m` and `git branch -d` or `-D`, which rename or remove the branch's section.
- `git config` without `--global`.

When an agent harness runs commands in a sandbox that keeps `.git/config` read-only, run these
outside it, the way the harness already requires for `git worktree add`. A sandboxed write fails,
and the protection may leave a placeholder lock that blocks every other session's writes until
the sandboxed command ends.

## A lock that will not clear

A lock file is normal while a git command runs. Remove one only when all three hold:

1. It is 0 bytes, or older than a few minutes: `ls -l --time-style=+%T .git/config.lock`.
2. No git process is working in that repository: `pgrep -a git` lists none whose directory is
   the repository or one of its worktrees.
3. It is not a mount, such as a sandbox's read-only placeholder: `findmnt -T .git/config.lock`
   shows only the file system the repository is on. A placeholder goes away when the command
   that holds it ends; deleting it from inside a sandbox fails or does nothing.

Removing a lock that a live command still holds lets two writers replace the file at once, and
the config can lose sections. Whether you remove it or not, report it: which lock, its size and
age, what held it if you found out, and which command failed. Do not work around it in silence,
for example by retrying until it clears or by switching to a command that writes nothing, because
the next session hits it too.

## Keep the config small

`git branch -d` removes the branch's `branch.<name>` section. A branch deleted any other way,
such as by removing its ref, leaves the section behind: remove it with
`git config --remove-section branch.<name>`. A config that grows with every branch slows every
git command and keeps its lock held longer.

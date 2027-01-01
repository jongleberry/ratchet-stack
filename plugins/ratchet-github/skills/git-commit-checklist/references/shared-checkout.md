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

This holds for any lock git leaves under its directory: `config.lock` and `packed-refs.lock` in
the common directory (`git rev-parse --git-common-dir`), and `index.lock` and `HEAD.lock` in the
worktree's own (`git rev-parse --git-dir`). Use the full path the error names.

A lock file is normal while a git command runs, and git creates it empty, so an empty lock is not
a sign that it is stale. Remove one only when all of these hold:

1. It is older than a few minutes: `find "$lock" -mmin +5` prints it, or `stat -c %y "$lock"`
   (`stat -f %Sm` on macOS) next to `date`.
2. No git process is working in that repository or one of its worktrees. A sandboxed `ps` or
   `pgrep` sees only its own processes, so list them from outside any sandbox. When a harness
   runs a command outside its sandbox only if it is the whole command, a pipe or a `&&` chain
   loses that: run `ps -eo pid,args` alone, and filter its output in a separate step. For each
   git process, find the repository it targets: its `-C`, `--git-dir`, or `--file` argument, a
   `GIT_DIR` in `/proc/<pid>/environ`, and otherwise `readlink /proc/<pid>/cwd` (`lsof -p <pid>`
   on macOS), also outside the sandbox. A git process whose repository you cannot tell counts as
   working in this one: leave the lock.
3. It is not a mount, such as a sandbox's read-only placeholder: `findmnt -T "$lock"` shows only
   the file system the repository is on. A placeholder goes away when the command that holds it
   ends.

If you cannot see other sessions' processes, leave the lock and report it. Remove it with the age check in the same command, so a
new lock created since the checks is not removed, and only a regular file at that path:
`find "$lock" -maxdepth 0 -type f -mmin +5 -delete`.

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

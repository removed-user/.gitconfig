# Special Config Directory
Holds configuration for the **$GIT_CONFIG** dir

---

> System Dir:
   - `/etc/git/`
> User Dir:
   - `~/.config/git`
> Repo Dirs:
   - `~/.config/git/.git`
   - `/etc/git/.git`

---

> "Source of Truth" Dir:
   - `~/.config/git/git_config_gitdir`
   - `/etc/git/git_config_gitdir`


# Notes 
### Watch Out for includeIf Restrictions

Per the Git config documentation:

`[includeIf "hasconfig:remote.*.url:..."]`

Git explicitly forbids included files from defining remote URLs.

Unconditional `[include]` does not have this restriction.

### `pushurl` 
Can set many to push to multiple remotes at once

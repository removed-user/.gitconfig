# Multi-Remote Git Setup & Squashed Release Workflow

This setup replaces the generic `origin` remote with explicit host remotes (`github`, `gitlab`, and `local`), automatically pushes to all configured remotes, and publishes clean, single-commit squashed releases from `dev` to `main` without leaving your working branch.

---

## 1. Global Config (`~/.gitconfig`)

```ini
[alias]
    # Explicit clone aliases to avoid creating a generic "origin" remote
    ghclone = clone -o github
    glclone = clone -o gitlab

    # Squash-publish the current snapshot of `dev` onto `main` and push to all remotes
    publish = "!f() { \
        new_commit=$(git commit-tree dev^{tree} -p main -m \"${1:-Release}\") && \
        git branch -f main \"$new_commit\" && \
        git push all main; \
    }; f"

# Conditionally load personal multi-remote settings when any remote URL contains your username
[includeIf "hasconfig:remote.*.url:https://*/my_username/**"]
    path = ~/.gitconfig-personal
```

---

## 2. Personal Multi-Remote Config (`~/.gitconfig-personal`)

```ini
# Rewrite HTTPS URLs to SSH automatically when pushing
[url "git@github.com:my_username/"]
    pushInsteadOf = https://github.com

[url "git@gitlab.com:my_username/"]
    pushInsteadOf = https://gitlab.com

# Group all personal remotes (error-tolerant: pushes to each remote independently)
[remotes]
    all = local github gitlab

# Default `git push` target for all branches
[remote]
    pushDefault = all
```

---

## 3. Per-Repository Config (`.git/config`)

Each personal repository defines its individual remotes (`local`, `github`, `gitlab`) using HTTPS URLs for pulling/matching and tracks a primary remote on `dev`:

```ini
[remote "local"]
    url = /path/to/local/mirror.git
    fetch = +refs/heads/*:refs/remotes/local/*

[remote "github"]
    url = https://github.com
    fetch = +refs/heads/*:refs/remotes/github/*

[remote "gitlab"]
    url = https://gitlab.com
    fetch = +refs/heads/*:refs/remotes/gitlab/*

[branch "dev"]
    remote = github
    merge = refs/heads/dev
```

---

## 4. Daily Workflow

* **Initialize a new repo's `main` branch (one-time setup):**
  ```bash
  git branch main $(git commit-tree dev^{tree} -m "Initial release")
  git push all main
  ```
* **Day-to-day development on `dev`:**
  ```bash
  git commit -am "WIP: messy work-in-progress commit"
  git push   # Pushes `dev` to local, github, and gitlab over SSH; warns if any remote is missing
  ```
* **Publish a squashed release to `main`:**
  ```bash
  git publish "v1.0: Release summary"
  ```
  * **`git commit-tree dev^{tree} -p main`**: Creates a single commit from `dev`'s exact file tree with `main` as its parent (no merge conflicts or branch switching).
  * **`git branch -f main "\$new_commit"`**: Advances the local `main` pointer to the new commit while keeping you on `dev`.
  * **`git push all main`**: Fast-forward pushes `main` to `local`, `github`, and `gitlab`.

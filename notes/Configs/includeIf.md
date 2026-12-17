### Supported `includeIf` Condition Prefixes

| Prefix | Matches Against | Example |
| :--- | :--- | :--- |
| **`gitdir:`** | The path to the `.git` directory (case-sensitive). | `[includeIf "gitdir:~/work/"]` |
| **`worktree:`** | The path to the working tree (useful when using `git worktree`). | `[includeIf "worktree:~/builds/"]` |
| **`onbranch:`** | The name of the currently checked-out branch. | `[includeIf "onbranch:main"]` |
| **`hasconfig:remote.*.url:`** | Any configured remote URL matching the pattern (Git 2.36+). | `[includeIf "hasconfig:remote.*.url:https://github.com**"]` |
| **`hostname:`** | The machine's hostname (`gethostname()`). | `[includeIf "hostname:work-laptop"]` |

<details>
<summary>*Case_Insensitive*</summary>

| Prefix | Matches Against | Example |
| :--- | :--- | :--- | 
| **`gitdir/i:`** | Same as `gitdir:`, but **case-insensitive** (useful on Windows/macOS). | `[includeIf "gitdir/i:c:/projects/"]` |
| **`worktree/i:`** | Same as `worktree:`, but **case-insensitive**. | `[includeIf "worktree/i:d:/builds/"]` |
</summary>

</details>

---

### Key Syntax Rules & Gotchas

* **Trailing slashes matter for directories:** Ending a `gitdir:` path with `/` automatically acts like `/**`, matching all repositories nested inside that folder. Without a trailing slash, it only matches that exact `.git` folder.
* **Wildcards:** Standard glob patterns (`*`, `?`, `**`) work across all condition types.
* **Relative `path` resolution:** Inside the block, `path = foo.inc` resolves relative to the *config file containing the `includeIf`*, not the repository directory.
* **Order of precedence:** Git evaluates `includeIf` blocks top-to-bottom. If multiple conditions match, later includes override earlier ones.
* **Nested includes:** An included config file can itself contain further `[include]` or `[includeIf]` blocks.

### Common Example

```ini
[includeIf "gitdir:~/work/"]
    path = ~/.gitconfig-work

[includeIf "hasconfig:remote.*.url:git@github.com:my-org/**"]
    path = ~/.gitconfig-org

[includeIf "onbranch:release/*"]
    path = ~/.gitconfig-release

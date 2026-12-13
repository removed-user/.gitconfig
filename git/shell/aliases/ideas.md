### Merge Feature Branch into convergence branch
```sh
git config --global alias.mtc '!f() { CURR=$(git branch --show-current); git checkout convergence && git pull origin convergence && git merge "$CURR" && git push origin convergence && git checkout "$CURR"; }; f'
```

### Squash-Merge A Release into main from convergence branch (git release)
```sh
git config --global alias.release '!f() { if [ -z "$1" ]; then echo "Usage: git release <version-tag>"; return 1; fi; git checkout main && git pull origin main && git merge --squash convergence && git commit -m "Release $1" && git tag -a "$1" -m "Release $1" && git push origin main --tags && git checkout convergence; }; f'
```

# set symref for branch 
#### eg: symbolic link but hit branches

```
!branchsymlink(); {
git symbolic-ref refs/heads/<alias-branch> git symbolic-ref refs/heads/<target-branch>
}; branchsymlink
```

### fetch all git-config items that are prefixed with "$1"

```
 if [ -n "${file}" ]; then 
filearg='--file='"${file}"
fi
regexp='^'"${regexp}"''
git config get --all --show-names --regexp "${filearg}" "${regexp}"
```

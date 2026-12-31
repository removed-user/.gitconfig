```
[remotes]
    all = github gitlab

[remote]
    pushDefault = all
```

`remote.pushDefault = all`
-  Works across all branches automatically 
-  If you ever want a `<name>` branch to only push to `<remote>`
-  Use a `branch.<name>.pushRemote = <remote>` override

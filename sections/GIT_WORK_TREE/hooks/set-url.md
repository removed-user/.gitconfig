## Newly Cloned/Initialized Repos: 
`git config init.templateDir
"${Global_Hooks_Directory}"`

`init.templateDir`
Hooks: 
- post-checkout 
- pre-push

#### Change the remote name 
- from: origin
- to: "${REMOTE}"
> eg:
- from: origin
- to: github/gitlab/codeberg
use a case statement

```
#!/bin/sh
CURRENT_URL=$(git remote get-url origin)
# Example: Replace old host with new host
NEW_URL=$(echo "$CURRENT_URL" | sed 's|old-host.com|new-host.com|')

if [ "$CURRENT_URL" != "$NEW_URL" ]; then
    git remote set-url origin "$NEW_URL"
    echo "Updated origin URL to $NEW_URL"
fi
```

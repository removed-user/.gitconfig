#!/usr/bin/env bash

FILES=(
  "/etc/gitconfig"
  "${XDG_CONFIG_HOME:-$HOME/.config}/git/config"
  "$HOME/.gitconfig"
  "$(git rev-parse --git-dir 2>/dev/null)/config"
)

for file in "${FILES[@]}"; do
  [[ -f "$file" ]] || continue

  # 1. Catch syntax errors first
  if ! err=$(git config --file "$file" --list 2>&1 >/dev/null); then
    echo "❌ Syntax error in $file: $err"
    continue
  fi

  # 2. Walk line-by-line to catch semantic/value errors
  section=""
  line_num=0

  while IFS= read -r raw_line || [[ -n "$raw_line" ]]; do
    ((line_num++))

    # Strip leading/trailing whitespace and full-line comments
    line="${raw_line#"${raw_line%%[![:space:]]*}"}"
    [[ -z "$line" || "$line" == \#* || "$line" == \;* ]] && continue

    # Match [section] or [section "subsection"]
    if [[ "$line" =~ ^\[([a-zA-Z0-9.-]+)([[:space:]]+\"([^\"]+)\")?\] ]]; then
      sec_name="${BASH_REMATCH[1]}"
      sub_name="${BASH_REMATCH[3]}"
      if [[ -n "$sub_name" ]]; then
        section="${sec_name}.${sub_name}"
      else
        section="${sec_name}"
      fi
      continue
    fi

    # Match key = value
    if [[ "$line" =~ ^([a-zA-Z0-9-]+)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
      key="${section}.${BASH_REMATCH[1]}"
      val="${BASH_REMATCH[2]}"

      # Test injecting this single key=value into a dummy git command
      if ! err=$(GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null \
                 git -c "$key=$val" rev-parse --git-dir 2>&1 >/dev/null); then
        echo "❌ Semantic/value failure in $file at line $line_num:"
        echo "   Line: $raw_line"
        echo "   Error: $err"
      fi
    fi
  done < "$file"
done

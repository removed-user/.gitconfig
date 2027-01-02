git config set --file=sections/aliases/main alias.ig2 '!f() {
  root=$(git rev-parse --show-toplevel) || return 1
  file="$root/.gitignore"
if [ -z "${1}" ]; then cat "${file}"; else 
  for arg in "$@"; do
  case  $(grep -qxF -- "$arg" "$file" 2>/dev/null; echo $?) in
  0) cat "$file" | sed 's#'"^${arg}\$"'##g' 2>&1 | sort -uo "$file" ;;
  1) { [ -f "$file" ] && cat "$file"; printf "%s\n" "$arg"; } | tee "$file" >/dev/null ;;
  *) ;; esac
  done
fi
}; f'
 # printf "%s\n" "$arg" >> "$file" ;;

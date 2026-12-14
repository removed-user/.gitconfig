verify_git_configs() {
   git_config_list() { (
    git config list --show-origin |\
    awk \
    'BEGIN { FS=" " }
    {
    gsub(/^file:/, "", $1)
        if ($1 != "" && !seen[$1]++) { print $1 }
    }'
   ); }

GIT_CONFIG_FILES="$(git_config_list | xargs)"

    failed_files=""

    for file in "$@"; do
        git config --file "$file" --list > /dev/null 2>&1
status=$?
case "${status}" in
            0);;
            1) failed_files="${failed_files} ${file}";;
          128) failed_files="${failed_files} ${file}";;

        printf "File: Problem: %s: %s: status:%d\n" "${file}" "${Problem}" "${status}"

    if [ -n "$failed_files" ]; then
        printf 'Failed files:\n'
        printf '\t%s\n' "${failed_files}" >&2
    fi
}

            FORMAT='  %-7s: %s\n'
            set -- \
                "Script"  "${0##*/} (PID: $$)" \
                "Caller"  "${PARENT_COMM} (PPID: $PPID)" \
                "Command" "${PARENT_ARGS}" \
                "Args"    "${*:-none}"

{
printf "${FORMAT}" "$@"
}

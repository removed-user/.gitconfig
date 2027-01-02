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

    failed_files=""

#"$@"

    for file in "$(git_config_list)"; do
        git config --file "${file}" --list > /dev/null 2>&1
status=$?
case "${status}" in
            0);;
            1) failed_files="${failed_files} ${file}";;
          128) failed_files="${failed_files} ${file}";;

    if [ -n "${failed_files}" ]; then
        printf 'Failed files:\n'

        for ff in "${failed_files}"; do
        printf "\tFile: %s:\n\tProblem: %s:\n\tStatus: %d\n" "${ff}" "${Problem}" "${status}" >&2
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

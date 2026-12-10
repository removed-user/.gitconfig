set_sk_flags() {
    DEV_OPTS="$(
        fido2-token -I "${AUTHENTICATOR_DEVICE:-/dev/hidraw0}" | \
        awk -F':' '/^[[:space:]]*options:/ {
            gsub(/[,[:space:]]+/, "\n", $2)
            sub(/^\n+/, "", $2)
            sub(/\n+$/, "", $2)
            print $2
        }'
    )"

    DEFAULT_SK_FLAGS="01"
    while IFS= read -r opt; do
        case "${opt}" in
            alwaysUv) DEFAULT_SK_FLAGS="05" ;;
        esac
    done <<EOF
${DEV_OPTS}
EOF

    SSH_SK_FLAGS="${SSH_SK_FLAGS:-${DEFAULT_SK_FLAGS}}"
}
set_sk_flags

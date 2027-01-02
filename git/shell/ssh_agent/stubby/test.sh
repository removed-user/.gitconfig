set_sk_flags() {
    DEV_OPTS="$(fido2-token -I "${AUTHENTICATOR_DEVICE}" 2>/dev/null | awk -F': ' '/^options:/ { gsub(/,/, " ", $2); print $2 }')"
    fido2-token -I "${AUTHENTICATOR_DEVICE}" 2>/dev/null | awk -F': ' '/^options:/ { gsub(/,/, " ", $2); print $2 }'

    case " ${DEV_OPTS} " in
        *" alwaysUv "*) DEFAULT_SK_FLAGS="05" ;;
        *)              DEFAULT_SK_FLAGS="01" ;;
    esac
    printf '%s\n' "${SSH_SK_FLAGS:-${DEFAULT_SK_FLAGS}}"
}
AUTHENTICATOR_DEVICE="${AUTHENTICATOR_DEVICE:-/dev/hidraw0}" \
set_sk_flags

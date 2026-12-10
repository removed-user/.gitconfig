#!/bin/dash

: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
main() (
get_agent_dir() ( DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0"); git -C "$(dirname -- "$DASH_SOURCE")" rev-parse --show-prefix | sed 's|/$||; /^$/s|^|.|' )
AGENT_PREFIX_DIR="${GIT_CONFIG_DIR}"/"$(dirname "$(get_agent_dir)")"
. "${AGENT_PREFIX_DIR}/common.sh"


DEVICE_OPTS="$(
AUTHENTICATOR_DEVICE="${AUTHENTICATOR_DEVICE:-/dev/hidraw0}"
                fido2-token -I "${AUTHENTICATOR_DEVICE}" 2>/dev/null | \
                awk -F':' '/^[[:space:]]*options:/ { print $2 }'
            )"

case ",${DEVICE_OPTS}," in
                *,*alwaysUv*,*)
                    case ",${DEVICE_OPTS}," in
                        *,*noclientPin*,*) err "alwaysUv is set on ${AUTHENTICATOR_DEVICE}, but no PIN is configured"; return 1 ;;
                    esac
                    SSH_SK_FLAGS="05"
                    ;;
            esac

            
  printf '%s\n'  "${SSH_SK_FLAGS}"
)
  main

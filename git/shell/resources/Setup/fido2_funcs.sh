#!/bin/sh
 print_devices() {
    fido2-token -L | awk -F ':' '{print $1}'
    }

 get_relying_parties() {
    fido2-token -L -r "${AUTHENTICATOR_DEVICE}" | awk -F ' ' '{print $3}'
    # Outputs...
    # <index[1]> <rp_id[key]> <rp_id[value]>
    # 00: rp_id: ssh:
    }

 get_credential_id() {
    fido2-token -L -k "${RELYING_PARTY}" "${AUTHENTICATOR_DEVICE}" | awk -F ' ' '{print $2}'
    # 00: <CREDENTIAL_ID> <USER_INFO> <ALGORITHM>
    }

 get_relevant_pubkey() {
    CREDENTIAL_ID="$(get_credential_id)"
    fido2-token -I -k "${RELYING_PARTY}" -i "${CREDENTIAL_ID}" "${AUTHENTICATOR_DEVICE}"
    }

 del_key() {
    fido2-token -D -i "${CREDENTIAL_ID}" "${AUTHENTICATOR_DEVICE}"
    }

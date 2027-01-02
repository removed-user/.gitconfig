#!/bin/bash
unset create_all_resident_keys create_resident_key
create_resident_key() {
    get_perhost_value ()
   {
    local CONFIG="${1}";
    local KEY="${2}";
    local value
    value=$(git config --file "${CONFIG}" --get "${KEY}");
    if [ -z "${value}" ]; then
        printf 'Config File: %s\n\tMissing Key: %s\n' "${CONFIG}" "${key}" >&2
        return 1;
    fi;
    printf '%s' "${value}"
   }

local PERHOST_CONFIG="${1}"
local KEY_TYPE="${KEY_TYPE:-ed25519-sk}"
  
local APPLICATION='ssh:'"$(get_perhost_value "${PERHOST_CONFIG}"  host.name)"
local PERHOST_USERNAME="$(get_perhost_value "${PERHOST_CONFIG}"  user.name)"
local COMMENT="${COMMENT:-Account Key for ${APPLICATION}}"
local DEVICE=$(fido2-token -L | awk -F ':' '{print $1}')
#FIXME: Fails if there are/is no device node;
# Which in-turn requires mdev.conf/udev rules; which yoy have a generator for.
## create a setup function to generate/run the generator for them 

if [[ ${APPLICATION} == "ssh:github" ]] || [[ ${APPLICATION} == "ssh:github.com" ]];
then 
local CLR='\033[0m'
local ORANGE='"\033[38;2;255;165;0m'
local RED='\033[31m'
printf "${ORANGE}Github fails to properly parse 'ssh:\${namespace}' APPLICATION strings${CLR}"'\n' 
printf "${RED}Replacing '${APPLICATION}' string with 'ssh:' ${CLR}\n" 
printf 'Check Github Bug report ticket: #5031545\n'
local WORKAROUND='ssh:'
   fi

local -a KEYGEN_OPTS=(
    -N '' 
    -t "${KEY_TYPE}" 
    -C "${COMMENT}" 
    -O user="${PERHOST_USERNAME}" 
    -O device="${DEVICE}"
    -O resident 
    -O application="${WORKAROUND:-$APPLICATION}" 
    -f "${HOME}/.ssh/id_${KEY_TYPE}_${WORKAROUND:-$APPLICATION}"
    )

printf 'Creating Key on '"${DEVICE}"' for '"${PERHOST_CONFIG}"'\n'
printf KEYGEN_OPTS:
printf '\t%s %q\n' "${KEYGEN_OPTS[@]}"

ssh-keygen "${KEYGEN_OPTS[@]}"
}

create_all_resident_keys() {
local PERHOST_DIR="${HOME}/.config/git/host/perhost"
[ ! -e "${PERHOST_DIR}" ] && echo 'missing '"${PERHOST_DIR}" && return 1

for cfg in "${PERHOST_DIR}"/*; do
    [ -f "${cfg}" ] || continue
    create_resident_key "${cfg}"
  done
}

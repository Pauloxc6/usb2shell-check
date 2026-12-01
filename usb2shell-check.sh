#!/usr/bin/env bash
#=================================
# Vars
#=================================

export LANG=C
export LC_ALL=C

export RESET=$'\e[0m'
export RED=$'\e[31;1m'
export GREEN=$'\e[32;1m'
export YELLOW=$'\e[33;1m'
export BLUE=$'\e[34;1m'
export PURPLE=$'\e[35;1m'
export CYAN=$'\e[36;1m'
export WHITE=$'\e[37;1m'

version="v1.0.0"

#=================================
# Messages
#=================================

declare -A msgaction
msgaction[usb66]="66,6.6.158,Update to this release or newer"
msgaction[usb612]="612,6.12.112,Update to this release or newer"
msgaction[usb618]="618,6.18.54,Update to this release or newer"
msgaction[usb72]="72,7.2.8,Update to this release or newer"

#=================================
# Functions
#=================================

function debug(){
    # shellcheck disable=SC2329
    function cleanup(){
        set +x
        echo -e "${WHITE}[${BLUE}DEBUG${WHITE}](${CYAN}$(date +'%T / %F')${WHITE}) ${BLUE}Finishing debugging!${RESET}"
    }

    echo -e "${WHITE}[${BLUE}DEBUG${WHITE}](${CYAN}$(date +'%T / %F')${WHITE}) ${BLUE}Started debugging!${RESET}"

    set -x

    trap cleanup EXIT
}

function __help__(){
    cat << EOF
Usage: bash usb2shell-check.sh [OPTIONS]

Options:
    -h, --help               Display this help message
    -d, --debug              Enable mode debuging

    Basic:
    -s, --scan               Operation mode: local

Examples:

    bash usb2shell-check.sh -s
EOF
    exit 0
}


function localcheck(){

    echo -e "${GREEN}[${WHITE}*${GREEN}] Checking Connection With: ${BLUE}usb://${USER:-root}@${HOSTNAME}${RESET}"

    kerver="$(uname -r)"
    cleanver="${kerver%%[-_]*}"
    maj=$(echo "${cleanver}" | cut -d. -f1)
    min=$(echo "${cleanver}" | cut -d. -f2)
    usbbranch="${maj}${min}"

    if [[ "${maj}" -lt 6 || ( "${maj}" -eq 6 && "${min}" -lt 5 ) ]]; then
        echo -e "${GREEN}[+] Not Vulnerable! (Kernel < 6.5 is not affected)${RESET}"
        return 0
    fi

    if [[ "${maj}" -gt 7 || ( "${maj}" -eq 7 && "${min}" -ge 3 ) ]]; then
        echo -e "${GREEN}[+] Not Vulnerable!${RESET}"
        return 0
    fi

    vercrr="End of Life"
    chkmsg="Update to a supported kernel release (6.6.158+, 6.12.112+, 6.18.54+, 7.2.8+, or 7.3+)"

    for msgact in "${msgaction[@]}"; do
        chkver="$(echo "${msgact}" | awk -F',' '{print $1}')"
        minfix="$(echo "${msgact}" | awk -F',' '{print $2}')"
        msgfix="$(echo "${msgact}" | awk -F',' '{print $3}')"

        if [[ "${usbbranch}" == "${chkver}" ]]; then
            if [[ "$(printf '%s\n%s\n' "${minfix}" "${cleanver}" | sort -V | head -n1)" == "${minfix}" ]]; then
                echo -e "${GREEN}[+] Not Vulnerable!${RESET}"
                return 0
            else
                vercrr="Kernel/${minfix}"
                chkmsg="${msgfix}"
                break
            fi
        fi
    done

    echo -e "\n${RED}[!] Vulnerable host ${WHITE}[${CYAN}usb://${USER:-root}@${HOSTNAME}${WHITE}]${RESET}"
    echo -e "${RED} \_> ${YELLOW}Action: ${RED}Kernel/${kerver//$'\r'/} ${WHITE}-> ${GREEN}${vercrr}: ${BLUE}${chkmsg}${RESET}"

    usb=no
    if [ -d /sys/module/usb_storage ] || [ -d /sys/module/uas ] || \
       [ -d /sys/bus/usb/drivers/usb-storage ] || [ -d /sys/bus/usb/drivers/uas ]; then
        usb=yes
    elif find "/lib/modules/$kerver" -name 'usb-storage.ko*' -o -name 'uas.ko*' 2>/dev/null | grep -q .; then
        usb=yes
    fi

    echo -e "${RED}[!] Usb mass storage available: ${WHITE}$usb${RESET}"

    auth=$(cat /sys/bus/usb/devices/usb*/authorized_default 2>/dev/null | sort -u | tr '\n' ' ')
    [ -n "$auth" ] && echo -e "${RED}[!] usb authorized_default: ${BLUE}$auth${RESET}"

    if [ "$usb" = no ]; then
        echo -e "${YELLOW}[*] result: ${WHITE}vulnerable kernel, but no usb mass storage driver found; update anyway${RESET}"
        exit 1
    fi

    echo -e "${RED}[!] result: ${YELLOW}vulnerable, unless your vendor backported the fix${RESET}"
    echo -e "${CYAN}[*] mitigation: ${WHITE}update the kernel, or block usb-storage and uas on untrusted ports${RESET}"
    exit 1
}

#=================================
# Banner
#=================================

cat <<BANNER
${YELLOW}
      ▌  ▞▀▖   ▌     ▜▜      ▌        ▌  
▌ ▌▞▀▘▛▀▖ ▗▘▞▀▘▛▀▖▞▀▖▐▐▄▄▖▞▀▖▛▀▖▞▀▖▞▀▖▌▗▘
▌ ▌▝▀▖▌ ▌▗▘ ▝▀▖▌ ▌▛▀ ▐▐   ▌ ▖▌ ▌▛▀ ▌ ▖▛▚ 
▝▀▘▀▀ ▀▀ ▀▀▘▀▀ ▘ ▘▝▀▘ ▘▘  ▝▀ ▘ ▘▝▀▘▝▀ ▘ ▘

${BLUE}Version: ${WHITE}${version}
${BLUE}By: ${RED}@Pauloxc6${RESET}
BANNER

#=================================
# Parser
#=================================

if [ -z "$1" ]; then __help__ ; fi

while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help) __help__ ;;
        -d|--debug) debug   ;;
        -s|--scan) shift ; mod="local"   ;;
    esac
    shift
done

#=================================
# Main
#=================================

case "${mod,,}" in
    "local") localcheck ;;
esac

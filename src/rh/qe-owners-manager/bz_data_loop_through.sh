#!/bin/bash


COMPONENTS_LIST=(
   # Please fill the list with output of 
   # SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_RHEL_VERSION=9 SEARCH=',Apps QE,'  DATA_FILE=./qe-owners_backup.csv  qe-owners-manager 2>/dev/null | grep -v "^$"
)

RHELS_LIST=(
     RHEL11
     RHEL10
     RHEL9
)

declare -r BHF_COLOR_BLUE_LIGHT='\033[0;36m'
declare -r BHF_COLOR_DEFAULT='\033[0m'
declare -r BHF_COLOR_GREEN='\033[0;32m'


bhf_print_info()
{
    if [ -n "$BHF_NO_COLOR" ]; then
        echo "INFO:    ${1}"
    else
        echo -e "${BHF_COLOR_BLUE_LIGHT}INFO:${BHF_COLOR_DEFAULT}    ${1}"
    fi
} >&2


bhf_print_success()
{
    if [ -n "$BHF_NO_COLOR" ]; then
        echo "SUCCESS: ${1}"
    else
        echo -e "${BHF_COLOR_GREEN}SUCCESS:${BHF_COLOR_DEFAULT} ${1}"
    fi
} >&2


help_print() {
    echo "The program for looping throught \`BZ data\` components and printing \`active\` components."
    echo ""
    echo "    bz_data_loop_through"
    echo ""
    echo "    DATA_DETAIL=1 bz_data_loop_through"
    exit 0
}


main() {
    for c in "${COMPONENTS_LIST[@]}"; do
        for r in "${RHELS_LIST[@]}"; do
            if [ -f "${r}/${c}" ]; then
                bhf_print_info "${r}/${c} - The data found"
                if grep -q "Active: 1" "${r}/${c}"; then
                    bhf_print_success "Active component: $c - $r"
                    [ -n "$DATA_DETAIL" ] && cat "${r}/${c}"
                    break
                fi
            fi
        done
        echo "----------------------------" 1>&2
    done
}


[[ "$@" =~ "--help" ]] && help_print
main


#!/bin/bash

SEARCH="${SEARCH:-.*}"
DATA_FILE="${DATA_FILE:-qe-owners.csv}"
MIN_LIMIT="${MIN_LIMIT:-1}"


declare -r BHF_COLOR_RED='\033[0;31m'
declare -r BHF_COLOR_BLUE='\033[0;34m'
declare -r BHF_COLOR_BLUE_LIGHT='\033[0;36m'
declare -r BHF_COLOR_GREEN='\033[0;32m'
declare -r BHF_COLOR_YELLOW='\033[0;33m'
declare -r BHF_COLOR_DEFAULT='\033[0m'

declare -r BZ_DATA_FIELD_QA_CONTACT="QA Contact"
declare -r BZ_DATA_FIELD_SST_POOL="SST Pool"
declare -r BZ_DATA_FIELD_ASSIGNED_TEAM="Assigned Team"
declare -r BZ_DATA_FIELD_ACTIVE="Active"


bhf_print_error()
{
    if [ -n "$BHF_NO_COLOR" ]; then
        echo "ERROR:   ${1}"
    else
        echo -e "${BHF_COLOR_RED}ERROR:${BHF_COLOR_DEFAULT}   ${1}"
    fi
} >&2


bhf_print_info()
{
    if [ -n "$BHF_NO_COLOR" ]; then
        echo "INFO:    ${1}"
    else
        echo -e "${BHF_COLOR_BLUE_LIGHT}INFO:${BHF_COLOR_DEFAULT}    ${1}"
    fi
} >&2


bhf_print_debug()
{
    [ -z "$BHF_DEBUG" ] && return

    if [ -n "$BHF_NO_COLOR" ]; then
        echo "DEBUG:   ${1}"
    else
        echo -e "${BHF_COLOR_BLUE}DEBUG:${BHF_COLOR_DEFAULT}   ${1}"
    fi
} >&2


bhf_print_warning()
{
    if [ -n "$BHF_NO_COLOR" ]; then
        echo "WARNING: ${1}"
    else
        echo -e "${BHF_COLOR_YELLOW}WARNING:${BHF_COLOR_DEFAULT} ${1}"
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


bhf_error_exit()
{
    # Optional 2nd parameter is a number for exit code in range 2-255
    # If the parameter is not supplied then 1 exit code is used by default
    bhf_print_error "$1"
    local -i exit_code="${2:-1}"
    bhf_print_info "Exiting"
    exit "$exit_code"
}


help_print() {
    echo "The script is for updating the database \`qe-owners.csv\`."
    echo ""
    echo "This uses functions from the BHF (BASH Helper Functions) framework."
    echo "                                        To show debug use BHF_DEBUG=1"
    echo ""
    echo "Bugzilla data can be manipulated using:"
    echo "                                        BZ_DATA_COMPONENTS_GIT - Path to bugzilla components repository."
    echo "                                                                 It is cloned somewhere in the filesystem."
    echo "                                        BZ_DATA_IGNORE - Do not analyze component data (set to 1)"
    echo "                                        BZ_DATA_DETAILS - Print details about component from \`BZ data\`."
    echo "                                        BZ_DATA_PRINT_ALL_RHELS - Print details all RHEL files that are active and in range."
    echo ""
    echo "Related to Mapping feature:"
    echo "                            MAPPING_FILE - Path to mapping file"
    echo "                            MAPPING_USE - Analyze mapping file and use it"
    echo ""
    echo "IO:"
    echo "                             DATA_FILE - File where to search for data."
    echo "                             WRITE - Output file where to save ET ownership changes (csv suffix)"
    echo ""
    echo "Show:"
    echo "                             WHOLE_LINES - Print whole lines (set to 1)."
    echo "                             NUMBER_OF_LINE - Print number of line (set to 1)."
    echo "                             USE_OLD_RPM_GROUP - If RPM group and subgroup is used then keep it"
    echo ""
    echo "Filtering:"
    echo "                             MIN_LIMIT - The lowest number that we want to touch."
    echo "                             MAX_LIMIT - The highest number that we want to touch."
    echo "                             MIN_RHEL_VERSION - The lowest RHEL version to accept for data changes"
    echo "                             SKIP_NOT_ACTIVE_COMPONENTS - Set to '1' to skip component that are inactive"
    echo "                             SEARCH - What are you searching for. Expects regex."
    echo "________________________________________________________________________________________________________"
    echo ""
    echo "Export the following variables:"
    echo "                               \`export BZ_DATA_COMPONENTS_GIT=\` Your git with cloned bugzilla data. It is practical to put it into ~/.bashrc"
    echo "Examples (SHOW data):"
    echo ""
    echo "        SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager"
    echo ""
    echo "                      ^ Prints only components for group Apps QE."
    echo ""
    echo ""
    echo "        MIN_LIMIT=1 MAX_LIMIT=5 SEARCH=',Apps QE,' DATA_FILE=./qe-owners_backup.csv qe-owners-manager"
    echo ""
    echo "                      ^ Prints data only for group Apps QE, only 1-5 records."
    echo ""
    echo ""
    echo "        SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_LIMIT=1 MAX_LIMIT=5 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager"
    echo ""
    echo "                      ^ Prints data only for group Apps QE, only 1-5 records. Skip not active components."
    echo ""
    echo ""
    echo "        SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null"
    echo ""
    echo "                      ^ Prints data only for group Apps QE, only 1-2 records. Skip not active components. Print only the component names to stdout."
    echo ""
    echo ""
    echo "        SKIP_NOT_ACTIVE_COMPONENTS=1 BZ_DATA_DETAILS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null"
    echo ""
    echo "                      ^ Prints data only for group Apps QE, only 1-2 records. Skip not active components. Print only the component names to stdout."
    echo ""
    echo ""
    echo "        SKIP_NOT_ACTIVE_COMPONENTS=1 BZ_DATA_DETAILS=1 BZ_DATA_PRINT_ALL_RHELS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null"
    echo ""
    echo "                      ^ Prints data only for group Apps QE, only 1-2 records. Skip not active components, but print all RHELs. Print component names, RHEL versions and BZ data to stdout."
    echo ""
    echo ""
    echo "        MIN_RHEL_VERSION=9 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager"
    echo ""
    echo "                      ^ Print only components that are RHEL-9 or newer. It is valid only for first 2 records and Apps Group"
    echo ""
    echo ""
    echo "        NUMBER_OF_LINE=1 SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null"
    echo ""
    echo "                      ^ Prints components with \`line number\` in the beginning followed with \`component name\` for group Apps QE, only 1-2 records."
    echo ""
    echo ""
    echo "        BZ_DATA_DETAILS='1' BZ_DATA_PRINT_ALL_RHELS=1 MIN_RHEL_VERSION=8 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager"
    echo ""
    echo "                      ^ Prints components in the group Apps QE, only 1-2 records. Print all RHELs and its data that are minimaly RHEL-8"
    echo ""
    echo "Edits:"
    echo "        BHF_DEBUG=1 SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_RHEL_VERSION=9 SEARCH=',Apps QE,' MAPPING_USE=1 MAPPING_FILE=mapping WRITE=./qe-owners.csv DATA_FILE=./qe-owners_backup.csv qe-owners-manager"
    echo ""
    echo "                      ^ This writes data with proper mapping and skips non active components and RHEL9 as a minimum. It also print debug informations."
    exit 0
}


args_check() {
    if [ -n "$BZ_DATA_IGNORE" ]; then
        if [ -n "$BZ_DATA_DETAILS" ] || [ -n "$BZ_DATA_PRINT_ALL_RHELS" ]; then
            bhf_error_exit "The variable \`BZ_DATA_IGNORE\` set and other \`BZ_DATA_*\` variables set at the same time."
        fi
    else
        if [ -n "$BZ_DATA_COMPONENTS_GIT" ]; then
            if ! [ -d "$BZ_DATA_COMPONENTS_GIT" ]; then
                bhf_error_exit "ERROR: The variable \`BZ_DATA_COMPONENTS_GIT\` contains non-existing direcotry"
            fi
        else
            bhf_print_error "The variable \`BZ_DATA_COMPONENTS_GIT\` not set."
            echo "       Set it with \`export BZ_DATA_COMPONENTS_GIT=\` " 2>&1
            echo "" 2>&1
            echo "       Or set \`export BZ_DATA_IGNORE=1\` to skip checking of this variable." 2>&1
            exit 1
        fi
    fi

    if [ -n "$MAPPING_USE" ]; then
        if ! [ -f "$MAPPING_FILE" ] && ! [ -f "mapping" ]; then
            bhf_error_exit "ERROR: The variable \`MAPPING_USE\` used while \`MAPPING_FILE\` not set to path to mapping file."
        fi
    fi

    if [ -n "$ONLY_COMPONENTS" ]; then
        if [ -n "$BZ_DATA_DETAILS" ] || [ -n "$BZ_DATA_PRINT_ALL_RHELS" ] || [ -n "$WRITE" ] || [ -n "$MAPPING_USE" ]; then
            bhf_error_exit "The variable \`ONLY_COMPONENTS\` set while \`BZ_DATA_DETAILS\` or \`BZ_DATA_PRINT_ALL_RHELS\` or \`WRITE\` or \`MAPPING_USE\` set."
        fi
    fi
    if [ "$MIN_LIMIT" -ge "1" ] && [ "$MIN_LIMIT" -le "${#dict_components[*]}" ]; then
        :
    else
        bhf_error_exit "The MIN_LIMIT out of range"
    fi
    if [ "$max_limit" -ge "$MIN_LIMIT" ] && [ "$max_limit" -le "${#dict_components[*]}" ]; then
        :
    else
        bhf_error_exit "ERROR: The MAX_LIMIT or MIN_LIMIT out of range"
    fi
}


rhel_versions_from_bz_data() {
    ls "$BZ_DATA_COMPONENTS_GIT"/RHEL* -d | rev | cut -d \/ -f 1 | rev | sort -n -k 2 -t "L" -r
}


load_filtered_components(){
    while IFS="," read -r lon_key value; do
        IFS=":" read -r lon key <<< "$lon_key"
        [[ "$lon" == "" ]] && bhf_error_exit "Invalid filter"
        dict_components["$key"]="$lon:$key,$value"
        arr_components+=( "$key" )
    done <<< "$( grep "$SEARCH" "$DATA_FILE" -n )"
}


get_bz_data_field() {
    declare -r path="$1"
    declare -r bz_field="$2"
    field="$( grep "$bz_field" "$path" )"
    [ $? -eq 0 ] && cut -d":" -f 2 <<< "$field" | sed "s/ //"
}


get_assigned_team() {
    # Not used, it was decided to migrate to get_bz_data_field
    declare -r path="$1"
    assigned_team="$( grep "Assigned Team" "$path" )"
    [ $? -eq 0 ] && cut -d" " -f 3 <<< "$assigned_team"
}


get_mapping_file() {
    if [ -n "$MAPPING_FILE" ]; then
        if [ -f "$MAPPING_FILE" ]; then
            echo "$MAPPING_FILE"
        else
            bhf_error_exit "Mapping not found"
        fi
    else
        [ -f "mapping" ] && echo "./mapping"
    fi
    return 0
}


mapper() {
    local -r mapping_file_path="$1"
    while read line; do
        if [[ "$line" =~ ^RULE ]]; then
            id_pair="$( echo "$line" | cut -d ";" -f 1 | cut -d ":" -f 2 )"
            id_text="$( echo $id_pair | cut -d "=" -f1 )"
            id_value="$( echo $id_pair | cut -d "=" -f2 )"
            ! [[ $id_text =~ ^ID$ ]] && bhf_error_exit "Expected ID text in rule"

            # There is missing proper inspection of rule to see if it meets requirements for right format of data
            rule_data="$( echo "$line" | cut -d ";" -f 2- )"

            mapping_rules["$id_value"]="$rule_data"
        fi
    done < "$mapping_file_path"
}


mapper_print() {
    for rule_id in "${!mapping_rules[@]}"; do
        rule_line="${mapping_rules[$rule_id]}"
        bhf_print_debug "RULE_ID: $rule_id, RULE: $rule_line"
    done
}


declare -r MAPPER_DATA_FIELD_KEY=1
declare -r MAPPER_DATA_FIELD_VALUE=2
declare -r MAPPER_DATA_ACTION_KEY=3
declare -r MAPPER_DATA_ACTION_VALUE=4

mapper_parse() {
    local -r id_value="$1"
    local -r field="$2"
    rule_line="${mapping_rules["$id_value"]}"

    if [ "$field" -eq "$MAPPER_DATA_FIELD_KEY" ]; then
        echo "$rule_line" | awk -F'[:;]' '{print $2}' | cut -d'=' -f 1
    elif [ "$field" -eq "$MAPPER_DATA_FIELD_VALUE" ]; then
        echo "$rule_line" | awk -F'[:;]' '{print $2}' | cut -d'=' -f 2
    elif [ "$field" -eq "$MAPPER_DATA_ACTION_KEY" ]; then
        echo "$rule_line" | cut -d';' -f 2 | awk -F'[:=]' '{print $2}'
    elif [ "$field" -eq "$MAPPER_DATA_ACTION_VALUE" ]; then
        echo "$rule_line" | cut -d';' -f 2 | awk -F'[:=]' '{print $3}'
    else
        bhf_error_exit "Invalid field value in \`mapper_parse\` function"
    fi
}


write_ownership() {
    [ -z "$WRITE" ] && return
    source_file_abs="$( realpath "$DATA_FILE" )"
    write_file_abs="$( realpath "$WRITE" )"
    [[ "$source_file_abs" == "$write_file_abs" ]] && bhf_error_exit "Output file ownership DB is the same as source ownership file (${DATA_FILE})"
    echo "$1" > "$WRITE"
    bhf_print_success "Database writeen to the file '${WRITE}'"
}


load_ownership_file() {
    echo "$( < $DATA_FILE )"
}


replace_component_record() {
    local -r component="$1"
    local -r new_string="$2"
    line_number="$( grep -n "^$component," <<< "$ownership_data" | cut -d":" -f1)"
    commas="${new_string//[^,]}"
    if [ "${#commas}" -eq 2 ]; then
        suffix_data=",$( grep "^$component," <<< "$ownership_data" | cut -d"," -f 7- )"
    elif [ "${#commas}" -eq 4 ] || [ "${#commas}" -eq 6 ]; then
        suffix_data=""
    else
        bhf_error_exit "Invalid suffix count (${#commas}) for component ($component)"
    fi

    if [ -n "$USE_OLD_RPM_GROUP" ]; then
        rpm_groups="$( grep "^$component," <<< "$ownership_data" | cut -d"," -f 2,3 )"
    else
        rpm_groups=","
    fi

    bhf_print_debug "commas num - ${#commas}"
    bhf_print_debug "rpm_groups - ${rpm_groups}"
    bhf_print_debug "line_number - $line_number"
    bhf_print_debug "suffix_data - $suffix_data"
    bhf_print_debug "new_string - $new_string"

    if [ "${#commas}" -eq 6 ]; then
        new_record="${component},${new_string}${suffix_data}"
    else
        if [ "${#commas}" -eq 5 ]; then
           rpm_groups="$( cut -d "," -f 2,3 <<< "$new_string" )"
        fi
        new_record="${component},${rpm_groups},${new_string}${suffix_data}"
    fi
    bhf_print_info "replaced string - $new_record"
    ownership_data="$( sed "${line_number}a ${new_record}" <<< "$ownership_data" )" || bhf_error_exit "Adding new record to QE ownership failed"
    ownership_data="$( sed "${line_number}d" <<< "$ownership_data" )" || bhf_error_exit "Deleting old QE ownership record failed"
    bhf_print_success "Replacing done"
}


print_delimiter() {
    delimiter_string="=============================="
    if [ -n "$BZ_DATA_DETAILS" ]; then
        echo "$delimiter_string"
    else
        echo "$delimiter_string" 1>&2
    fi
}


print_rhel_header() {
    local -r rhel_ver="$1"
    if [ -n "$BZ_DATA_DETAILS" ]; then
        echo "------------------------------"
        echo "            $rhel_ver"
        echo "------------------------------"
    else
        echo "------------------------------" 1>&2
        echo "            $rhel_ver" 1>&2
        echo "------------------------------" 1>&2
    fi
}


print_bz_data_details() {
    [ -n "$BZ_DATA_DETAILS" ] && cat "$BZ_DATA_COMPONENTS_GIT/$1/$component"
}


print_all_rhels_bz_data() {
    bhf_print_info "Possible RHEL versions calculated as range of the newest to the oldest:"
    echo "$arr_rhel_versions" 1>&2
    print_delimiter
}


check_active_component() {
    local -r bz_component_path="$1"
    bz_data_field_activate="$( get_bz_data_field "$bz_component_path" "$BZ_DATA_FIELD_ACTIVE" )"
    if [ $? -eq 0 ]; then
        if [[ "$bz_data_field_activate" != "1" ]]; then
            bhf_print_warning "${BZ_DATA_FIELD_ACTIVE} field not enabled in component file for the component $component in this iteration ($rhel_v)."
            [ -n "$SKIP_NOT_ACTIVE_COMPONENTS" ] && bhf_print_warning "Skipping the component \`$component\` in this iteration ($rhel_v)" && return 1
        fi
    else
        bhf_print_warning "${BZ_DATA_FIELD_ACTIVE} field not found in the component file for the component $component in this iteration ($rhel_v)."
        [ -n "$SKIP_NOT_ACTIVE_COMPONENTS" ] && bhf_print_warning "Skipping the component \`$components\` in this iterationi ($rhel_v)" && return 1
    fi
    return 0
}


print_args() {
     [ -n "$DATA_FILE" ] && bhf_print_info "Using QE ownerhisp file - ${DATA_FILE}"
     [ -n "$WRITE" ] && bhf_print_info "Write QE ownership file - ${WRITE}"
     [ -n "$BZ_DATA_COMPONENTS_GIT" ] && bhf_print_info "Bugzilla data components git - ${BZ_DATA_COMPONENTS_GIT}"
}


update_record() {
    local -r rule_id="$1"
    updated_record="$( mapper_parse "$rule_id" "$MAPPER_DATA_ACTION_VALUE" )"
    bhf_print_info "Used rule ${rule_id}"
    replace_component_record "$component" "$updated_record"
}


compare_rhel_versions() {
    # We give it 2 parameters.
    # @param 1 RHEL version of the current processed RHEL
    # @param 2 Minimal accepted version
    local -r rhel_cur="$( echo $1 | sed 's/RHEL//' )"
    local -r rhel_acpt="$( echo $2 | sed 's/RHEL//' )"
    if [ "$rhel_cur" -ge "$rhel_acpt" ]; then
        bhf_print_debug "Current RHEL ${rhel_cur} is accepted as minimal supported RHEL for the component $componet"
        return 0
    else
        bhf_print_warning "Current RHEL ${rhel_cur} is not accepted as minimal supported RHEL for the component $component"
        return 1
    fi
}


apply_rule() {
    bz_data_field_key="$( mapper_parse "$rule_id" "$MAPPER_DATA_FIELD_KEY" )"
    bz_data_field_value="$( mapper_parse "$rule_id" "$MAPPER_DATA_FIELD_VALUE" )"
    if [[ "$bz_data_field_key" == "COMPONENT" ]]; then
        if [[ "$component" =~ "$bz_data_field_value" ]]; then
            bz_data_field_found=1
            bhf_print_debug "Selected component '$component'"
            update_record "$rule_id"
        else
            bhf_print_debug "'${bz_data_field_key}' selected in the rule, but it has different value '${bz_data_field_value}' than component. Skipping."
        fi
    else
        bz_data_field="$( get_bz_data_field "$bz_component_path" "$bz_data_field_key" )"
        if [ $? -eq 0 ]; then
            if [[ "$bz_data_field" == "$bz_data_field_value" ]]; then
                 bz_data_field_found=1
                 bhf_print_debug "Selected field '${bz_data_field_key}' from BZ data is '${bz_data_field}'"
                 update_record "$rule_id"
            else
                bhf_print_debug "'${bz_data_field_key}' found, but it has different value '${bz_data_field_value}'. Skipping."
            fi
        else
            bhf_print_debug "'${bz_data_field_key}' not found in the component file for value '${bz_data_field_value}'. Skipping."
        fi
    fi
}


validate_rhel_version() {
    # It alos prints component name
    is_valid_ver=""
    if [ -n "$MIN_RHEL_VERSION" ]; then
        compare_rhel_versions "$rhel_v" "$MIN_RHEL_VERSION" && is_valid_ver="1"
    else
        is_valid_ver="1"
    fi

    if [ -n "$is_valid_ver" ]; then
        # I redirect to sderr to not print the Warnings this iteration. It will be printed later in the `main` function
        [ -z "$component_name_printed" ] && check_active_component "$bz_component_path" 2>/dev/null && echo "$line" && bhf_print_success "Component ($component) valid based on current filtering criteria on ${rhel_v}" && component_name_printed=1
        return 0
    else
        return 1
    fi
}


print_active_component_data_v2() {
    # @return 1 if we need to save the last RHEL version because we need to print it the next iteration of `rhel_v`.
    if check_active_component "$bz_component_path"; then
        if [ -n "$previous_rhel_version" ]; then
            print_rhel_header "$previous_rhel_version"
            print_bz_data_details "$previous_rhel_version"
            previous_rhel_version=""
            print_rhel_header "$rhel_v"
            print_bz_data_details "$rhel_v"
        else
            print_rhel_header "$rhel_v"
            print_bz_data_details "$rhel_v"
        fi
    else
        return 1
    fi
    return 0
}

print_active_component_data() {
    # @return 1 if we need to save the last RHEL version because we need to print it the next iteration of `rhel_v`.
    if check_active_component "$bz_component_path"; then
        print_rhel_header "$rhel_v"
        print_bz_data_details "$rhel_v"
        return 0
    else
        return 1
    fi
}


is_details_print_set() {
    [ -n "$BZ_DATA_PRINT_ALL_RHELS" ] || [ -n "$BZ_DATA_DETAILS" ] || [ -n "$SKIP_NOT_ACTIVE_COMPONENTS" ]
}


main() {
    ownership_data="$( load_ownership_file )"
    declare -A dict_components
    declare -a arr_components
    # I store values to normall array also because Associative array (dict_components) has hash ordering
    # and we need the same order how it is ordered in source file
    load_filtered_components

    max_limit="${MAX_LIMIT:-${#dict_components[*]}}"
    print_args
    args_check

    if [ -n "$MAPPING_USE" ]; then
        mapping_file="$( get_mapping_file )"
        bhf_print_info "Using Mapping file - $mapping_file"
        declare -A mapping_rules
        mapper "$mapping_file"
        mapper_print
    fi

    declare -a arr_rhel_versions="$( rhel_versions_from_bz_data )"
    print_all_rhels_bz_data

    for component in "${arr_components[@]}"; do
        line="${dict_components[$component]}"
        [ -z "$NUMBER_OF_LINE" ] && line="$( cut -d ":" -f2 <<< $line )"
        [ -z "$WHOLE_LINES" ]    && line="$( cut -d "," -f1 <<< $line )"

        ((counter++))
        [ "$counter" -lt "$MIN_LIMIT" ] && continue
        [ "$counter" -gt "$max_limit" ] && break

        # There is the condition because first line is supposed to be formated to not print on first line
        [ "$counter" -ne "1" ] && echo "" 1>&2
        print_delimiter

        # If set, then BZ data found in the BZ data components git
        ! is_details_print_set && [ -z "$SKIP_NOT_ACTIVE_COMPONENTS" ] && [ -z "$MIN_RHEL_VERSION" ] && echo "$line" && continue
        rhel_v_cnt=0
        are_bz_data_found=""
        component_name_printed=""
        previous_rhel_version=""
        for rhel_v in ${arr_rhel_versions[@]}; do
            ((rhel_v_cnt++))
            bz_component_path="$BZ_DATA_COMPONENTS_GIT/$rhel_v/$component"
            if [ -f "$bz_component_path" ]; then
                bhf_print_debug "${rhel_v} has records in \`Bugzilla data/components\` repository for $component"
                validate_rhel_version || break

                are_bz_data_found=1

                if is_details_print_set; then
                    print_active_component_data || continue
                fi

                bz_data_field_found=""
                for rule_id in "${!mapping_rules[@]}"; do
                    apply_rule
                    [ -n "$bz_data_field_found" ] && break
                done 

                [ -z "$bz_data_field_found" ] && [ -n "$MAPPING_USE" ] && bhf_print_warning "No rules found for this BZ component file/component"
                [ "$rhel_v_cnt" -eq "${#arr_rhel_versions[*]}" ] && echo ""
                [ -z "$BZ_DATA_PRINT_ALL_RHELS" ] && break
            fi
        done
        [ -z "$are_bz_data_found" ] && bhf_print_warning "No valid BZ data found for this component. Skipping this component ($component)."
        print_delimiter
    done
    print_delimiter
    write_ownership "$ownership_data"
}


[[ "$@" =~ "--help" ]] && help_print
main


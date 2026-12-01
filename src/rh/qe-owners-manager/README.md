# qe-owners-manager

## help

```
The script is for updating the database `qe-owners.csv`.

This uses functions from the BHF (BASH Helper Functions) framework.
                                        To show debug use BHF_DEBUG=1

Bugzilla data can be manipulated using:
                                        BZ_DATA_COMPONENTS_GIT - Path to bugzilla components repository.
                                                                 It is cloned somewhere in the filesystem
                                        BZ_DATA_IGNORE - Do not analyze component data (set to 1)
                                        BZ_DATA_DETAILS - Print details about component from `BZ data`.
                                        BZ_DATA_PRINT_ALL_RHELS - Print details all RHEL available versions files.

Set the following variable related to Mapping feature:
                                                       MAPPING_FILE - Path to mapping file
                                                       MAPPING_USE - Analyze mapping file and use it

Set the following variables:
                             DATA_FILE - File where to search for data.
                             MIN_LIMIT - The lowest number that we want to touch.
                             MAX_LIMIT - The highest number that we want to touch.
                             MIN_RHEL_VERSION - The lowest RHEL version to accept for data changes
                             NUMBER_OF_LINE - Print number of line (set to 1).
                             OUTPUT_FILE - File where to write changes.
                             ONLY_COMPONETNS - Print only components without header and footer (set to 1)
                             USE_OLD_RPM_GROUP - If RPM group and subgroup is used then keep it
                             SEARCH - What are you searching for. Expects regex.
                             WHOLE_LINES - Print whole lines (set to 1).
                             WRITE - Output file where to save ET ownership changes (csv suffix)
Strict checking:
                             ONLY_ACTIVE_COMPONENTS - Set to '1' to require component to be active
                             SKIP_NOT_ACTIVE_COMPONENTS - Set to '1' to skip component that are inactive
```

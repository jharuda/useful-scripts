# qe-owners-manager

## help

```
The script is for updating the database `qe-owners.csv`.

This uses functions from the BHF (BASH Helper Functions) framework.
                                        To show debug use BHF_DEBUG=1

Bugzilla data can be manipulated using:
                                        BZ_DATA_COMPONENTS_GIT - Path to bugzilla components repository.
                                                                 It is cloned somewhere in the filesystem.
                                        BZ_DATA_IGNORE - Do not analyze component data (set to 1)
                                        BZ_DATA_DETAILS - Print details about component from `BZ data`.
                                        BZ_DATA_PRINT_ALL_RHELS - Print details all RHEL files that are active and in range.

Related to Mapping feature:
                            MAPPING_FILE - Path to mapping file
                            MAPPING_USE - Analyze mapping file and use it

IO:
                             DATA_FILE - File where to search for data.
                             WRITE - Output file where to save ET ownership changes (csv suffix)

Show:
                             WHOLE_LINES - Print whole lines (set to 1).
                             NUMBER_OF_LINE - Print number of line (set to 1).
                             USE_OLD_RPM_GROUP - If RPM group and subgroup is used then keep it

Filtering:
                             MIN_LIMIT - The lowest number that we want to touch.
                             MAX_LIMIT - The highest number that we want to touch.
                             MIN_RHEL_VERSION - The lowest RHEL version to accept for data changes
                             SKIP_NOT_ACTIVE_COMPONENTS - Set to '1' to skip component that are inactive
                             SEARCH - What are you searching for. Expects regex.
________________________________________________________________________________________________________

Export the following variables:
                               `export BZ_DATA_COMPONENTS_GIT=` Your git with cloned bugzilla data. It is practical to put it into ~/.bashrc
Examples (SHOW data):

        MIN_LIMIT=1 MAX_LIMIT=5 SEARCH=',Apps QE,' DATA_FILE=./qe-owners_backup.csv qe-owners-manager

                      ^ Prints data only for group Apps QE, only 1-5 records.


        SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_LIMIT=1 MAX_LIMIT=5 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager

                      ^ Prints data only for group Apps QE, only 1-5 records. Skip not active components.


        SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null

                      ^ Prints data only for group Apps QE, only 1-2 records. Skip not active components. Print only the component names to stdout.


        SKIP_NOT_ACTIVE_COMPONENTS=1 BZ_DATA_DETAILS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null

                      ^ Prints data only for group Apps QE, only 1-2 records. Skip not active components. Print only the component names to stdout.


        SKIP_NOT_ACTIVE_COMPONENTS=1 BZ_DATA_DETAILS=1 BZ_DATA_PRINT_ALL_RHELS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null

                      ^ Prints data only for group Apps QE, only 1-2 records. Skip not active components, but print all RHELs. Print component names, RHEL versions and BZ data to stdout.


        MIN_RHEL_VERSION=9 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager

                      ^ Print only components that are RHEL-9 or newer. It is valid only for first 2 records and Apps Group


        NUMBER_OF_LINE=1 SKIP_NOT_ACTIVE_COMPONENTS=1 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager 2>/dev/null

                      ^ Prints components with `line number` in the beginning followed with `component name` for group Apps QE, only 1-2 records.


        BZ_DATA_DETAILS='1' BZ_DATA_PRINT_ALL_RHELS=1 MIN_RHEL_VERSION=8 MIN_LIMIT=1 MAX_LIMIT=2 SEARCH=',Apps QE,' DATA_FILE=./qe-owners.csv qe-owners-manager

                      ^ Prints components in the group Apps QE, only 1-2 records. Print all RHELs and its data that are minimaly RHEL-8
```

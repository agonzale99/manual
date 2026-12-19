#!/usr/bin/env bash

readonly DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/manual/"
readonly DB="$DATA_DIR/manual.tsv"

show_help() {
    echo "Usage: manual [OPTION | PROGRAM]"
    echo ""
    echo "  -l    List available manuals"
    echo "  -a    Add a manual"
    echo "  -r    Remove a manual"
    echo "  -h    Show help"
}

# Error function
error () {
	printf 'Error %s\n' "$1" >&2
	exit 1
}

# Function has three main responsablities:
#  1. Ensure data dircetory exist
#  2. Create the database if it does not exist
#  3. Report initialization errors (non reaable/writable)
init_db () {
	mkdir -p "$DATA_DIR" ||
		error "Cannot create data directory"

	if [[ ! -e "$DB" ]]; then
		touch "$DB" ||
			error "Cannot create database"
	fi

	[[ -f "$DB" ]] ||
		error "Databasae is not a regular file"

	[[ -r "$DB" && -w "$DB" ]] ||
		error "Database is not readeble or writable"
}

add_manual() {
	echo "$1"
	echo "$2"
}

case "$1" in
    -l)
	init_db
        echo "Listing manuals"
        ;;
    -a)
        echo "Adding manual"
        add_manual $2 $3
	;;
    -r)
        echo "Removing manual"
        ;;
    -h|--help|"")
        show_help
        ;;
    *)
        echo "Opening manual: $1"
        ;;
esac




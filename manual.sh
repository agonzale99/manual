#!/usr/bin/env bash

readonly DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/manual/"
readonly DB="$DATA_DIR/manual.tsv"

# Show help function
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

# Function that finds the manual of the given word
find_manual () {
	local target="$1"

	MANUAL_TARGET="$target" awk -F '\t' '
		BEGIN {
			found = 0
			target=ENVIRON["MANUAL_TARGET"]
		}

		$1 == target {
			print $2
			found = 1
			exit
		}
		END {
			if (!found)
				exit 1
		}
	' "$DB"
}

# List Manuals with a little of format
list_manuals() {
	awk -F '\t' '
		BEGIN {
			width = length("NAME")
		}
		{
			names[NR] = $1
			locations[NR] = $2

			if (length($1) > width)
				width = length($1)
		}
		END {
			if (NR == 0) { 
				printf "No manuals registered."
				exit
			}

			printf "%-*s  %s\n", width, "NAME", "LOCATION"

			for (i = 1; i <= width; i++)
				printf "-"

			printf "  -----------------------------------------\n"

			for (i = 1; i <= NR; i++)
				printf "%-*s  %s\n", width, names[i], locations[i]
		}
	' "$DB" || error "Cannot read database"
}

# Remove a manual
remove_manual() {
	local name="$1"
	local status=0
	local tmp

	# Check if th emanual exist
	if ! find_manual "$name" > /dev/null; then
		error "Manual '$name' not found"
	fi

	# Create a temporary file
	tmp=$(mktemp "$DATA_DIR/.manual.XXX") ||
		error "Cannot create temporary file"

	# Filter the database
	if ! MANUAL_TARGET="$name" awk -F '\t' '
		BEGIN {
			target = ENVIRON["MANUAL_TARGET"]
		}
		
		$1 != target
	' "$DB" > "$tmp"; then
	
	rm -f -- "$tmp"
	error "Cannot filter database"
	fi
	
	# Replace the original database
	if ! mv -fT -- "$tmp" "$DB"; then
		rm -f -- "$tmp"
		error "Cannot update database"
	fi

	printf "Manual '%s' removed succesfully. \n" "$name"

}

# Adds a manual
add_manual() {
	local name="$1"
	local location="$2"
	local status

	# validate input
	[[ -n "$name" && -n "$location" ]] ||
		error "Name and location cannot be empty"

	[[ "$name" != -* ]] ||
		error "Name cannot start with hyphen"

	if [[ "$name" == *$'\t'* || "$name" == *$'\n'* ||
		"$location" == *$'\t'* || "$location" == *$'\n'* ]]; then
		error "Tabs and newlines are not allowed"
	fi

	# check for duplicates
	if find_manual "$name" > /dev/null; then
		error "Manual '$name' already exist"
	fi

	# Process location
	case "$location" in
		http://*|https://*)
			;;
		*)
			[[ -f "$location" ]] || 
				error "File '$location' does not exist'"

			location=$(realpath -- "$location") ||
				error "Cannot resolve file path"
			;;
	esac

	# Validate the resolved path
	if [[ "$location" == *$'\t'* || "$location" == *$'\n'* ]]; then
		error "Resolved path contains invalid characters"
	fi	

	# Register manual
	printf '%s\t%s\n' "$name" "$location" >> "$DB" ||
		error "Cannot write to database"

	printf "Manual '%s' added succesfully. \n" "$name"
	

}

# Open manual
open_manual() {
	local name="$1"
	local location
	local status=0

	# Retrieve manual location
	location=$(find_manual "$name") ||
		error "Manual '$name' not found"

	case "$location" in 
		http://*|https://*)
			command -v firefox > /dev/null ||
				error "Firefox is not installed or not in the PATH"

			nohup firefox "$location" > /dev/null 2>&1 &
			;;
		*)
			[[ -f "$location" ]] ||
				error "File '$location' no longer exist"
			
			command -v xdg-open > /dev/null ||
				error "xdg-open is not avaliable"

			nohup xdg-open "$location" > /dev/null 2>&1 &
			;;

	esac

	printf "Opening manual '$s'.\n" "$name"

}
case "$1" in
    -l)
	echo "listing manuals"
	init_db
	list_manuals
        ;;
    -a)
        echo "Adding manual"
        init_db
	add_manual $2 $3
	;;
    -r)
        echo "Removing manual"
        init_db
	remove_manual $2
	;;
    -h|--help|"")
        show_help
        ;;
    *)
        init_db
	open_manual $1
        ;;
esac




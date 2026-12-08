#!/usr/bin/env bash

DB="${XDG_DATA_HOME:-$HOME/.local/share}/manual/manual.tsv"

show_help() {
    echo "Usage: manual [OPTION | PROGRAM]"
    echo ""
    echo "  -l    List available manuals"
    echo "  -a    Add a manual"
    echo "  -r    Remove a manual"
    echo "  -h    Show help"
}

add_manual() {
	echo "$1"
	echo "$2"
}

case "$1" in
    -l)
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




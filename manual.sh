#!/usr/bin/env bash

DB="${XDG_DATA_HOME:-$HOME/.local/share}/manual/manual.tsv"

echo "$DB"

show_help() {
    echo "Usage: manual [OPTION | PROGRAM]"
    echo ""
    echo "  -l    List available manuals"
    echo "  -a    Add a manual"
    echo "  -r    Remove a manual"
    echo "  -h    Show help"
}

case "$1" in
    -l)
        echo "Listing manuals"
        ;;
    -a)
        echo "Adding manual"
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

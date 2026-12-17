#!/bin/bash

# Script invocation:
#	format.sh [options] DIRS TYPES
#
# Argument 1 is a list of directories to search for files in, delimited by commas
#	e.g., src,include
#	This is required
# Argument 2 is a list of file types to search for, delimited by commas
#	e.g., *.c,*.h,*.cpp,*.hpp
#	This is required
#
# Optional arguments:
# -e specifies a list of directories to exclude, delimited by commas
#	e.g.: -e src/gdtoa,src/external
# -p generates a patch file using `git`
#
# Set the CLANG_FORMAT environment variable to select the clang-format binary.
#
# Paths are relative to MESON_SOURCE_ROOT if it is set (as in Meson run targets),
# otherwise to the current working directory.
#
## NOTE: Due to getopts limitations, optional arguments must precede positional arguments

set -o pipefail

CLANG_FORMAT=${CLANG_FORMAT:-clang-format}
EXCLUDES_ARG=
PATCH='0'

while getopts "e:p" opt; do
	case $opt in
		e) EXCLUDES_ARG="$OPTARG"
		;;
		p) PATCH='1'
		;;
		\?) echo "Invalid option -$OPTARG" >&2
			exit 1
		;;
	esac
done

# Shift off the getopts args, leaving us with positional args
shift $((OPTIND - 1))

if [ $# -lt 2 ]; then
	echo "usage: $0 [-e EXCLUDES] [-p] DIRS TYPES" >&2
	exit 1
fi

cd "${MESON_SOURCE_ROOT:-.}" || exit 1

# Search directories: skip (with a warning) any that do not exist
IFS=',' read -ra ENTRIES <<< "$1"
DIRS=()
for entry in "${ENTRIES[@]}"; do
	[ -z "$entry" ] && continue
	if [ -d "$entry" ]; then
		DIRS+=("$entry")
	else
		echo "format.sh: skipping missing directory: $entry" >&2
	fi
done

if [ ${#DIRS[@]} -eq 0 ]; then
	echo "format.sh: no directories to format" >&2
	exit 0
fi

# File name patterns: ( -iname A -o -iname B ... )
IFS=',' read -ra ENTRIES <<< "$2"
NAME_ARGS=()
for entry in "${ENTRIES[@]}"; do
	[ -z "$entry" ] && continue
	[ ${#NAME_ARGS[@]} -gt 0 ] && NAME_ARGS+=(-o)
	NAME_ARGS+=(-iname "$entry")
done

if [ ${#NAME_ARGS[@]} -eq 0 ]; then
	echo "format.sh: no file types specified" >&2
	exit 1
fi

# Excluded directories: ( -path A -o -path B ... ) -prune
IFS=',' read -ra ENTRIES <<< "$EXCLUDES_ARG"
PRUNE_ARGS=()
for entry in "${ENTRIES[@]}"; do
	[ -z "$entry" ] && continue
	[ ${#PRUNE_ARGS[@]} -gt 0 ] && PRUNE_ARGS+=(-o)
	PRUNE_ARGS+=(-path "$entry")
done

if [ ${#PRUNE_ARGS[@]} -gt 0 ]; then
	PRUNE_ARGS=(-type d \( "${PRUNE_ARGS[@]}" \) -prune -o)
fi

# Collect files first so that find failures are reported and clang-format
# is not invoked without any files.
FILE_LIST=$(mktemp) || exit 1
trap 'rm -f "$FILE_LIST"' EXIT

find "${DIRS[@]}" "${PRUNE_ARGS[@]}" -type f \( "${NAME_ARGS[@]}" \) -print0 > "$FILE_LIST" || exit 1

if [ -s "$FILE_LIST" ]; then
	xargs -0 "${CLANG_FORMAT}" -style=file -i -fallback-style=none < "$FILE_LIST" || exit 1
fi

if [ "$PATCH" == '1' ]; then
	git diff > clang_format.patch

	# Delete if 0 size
	if [ ! -s clang_format.patch ]
	then
		rm clang_format.patch
	fi
fi

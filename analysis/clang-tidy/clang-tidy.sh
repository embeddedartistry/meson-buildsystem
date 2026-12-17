#!/bin/bash

# This script expects you to use a .clang-tidy file in your resposistory, rather than
# supplying checks through the command line.

# Usage: clang-tidy.sh <clang-tidy binary> [options and files...]

CLANG_TIDY=$1
shift

# Drop empty arguments (e.g., the default empty clangtidy_options)
args=()
for arg in "$@"; do
	[ -n "${arg}" ] && args+=("${arg}")
done

MESON_BUILD_ROOT=${MESON_BUILD_ROOT:-./buildresults}

cd "${MESON_BUILD_ROOT}"
sed -i.bak 's/-pipe//g' compile_commands.json

"${CLANG_TIDY}" -quiet -p "${MESON_BUILD_ROOT}" "${args[@]}"

# Restore the old copy
mv compile_commands.json.bak compile_commands.json

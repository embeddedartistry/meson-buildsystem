###############################
# Clang-tidy Analysis Support #
###############################
# By including this module in your build, you will gain access to a clang-tidy
# target, which runs clang-tidy on your project using the default settings
# which are expected to be in .clang-tidy file(s) in your source tree.
#
# You must provide a list of files to run `clang-tidy` on in a variable called
# clangtidy_files. The value should be an array of files objects. The variable must
# be declared before invoking this build module.
#
# If you want to provide manual options, you can specify them in a variable called
# clangtidy_options, which must be defined before including this module with subdir().
# The value of the variable must be a string or an array.

# Clang-tidy run target will be unavailable if the program isn't found.
#
# An unversioned `clang-tidy` is preferred. To select a specific binary, set
# `clang-tidy` in the [binaries] section of a native file. Otherwise, fall back
# to versioned binaries (newest first), as installed by apt.llvm.org (`clang-tidy-N`)
# and MacPorts (`clang-tidy-mp-N`).
clangtidy = find_program(
	'clang-tidy',
	'clang-tidy-22',
	'clang-tidy-mp-22',
	'clang-tidy-21',
	'clang-tidy-mp-21',
	'clang-tidy-20',
	'clang-tidy-mp-20',
	'clang-tidy-19',
	'clang-tidy-mp-19',
	'clang-tidy-18',
	'clang-tidy-mp-18',
	'clang-tidy-17',
	'clang-tidy-mp-17',
	'clang-tidy-16',
	'clang-tidy-mp-16',
	'clang-tidy-15',
	'clang-tidy-mp-15',
	'clang-tidy-14',
	'clang-tidy-mp-14',
	required: false, disabler: true)

# If you want to implement a custom clang-tidy target, you can reference
# This files object to gain access to the script
clangtidy_script = files('clang-tidy.sh')

if clangtidy.found()
	if get_variable('clangtidy_files', []).length() == 0
		warning('clangtidy_files list not defined before including module, so the target is disabled.')
	else
		run_target('clang-tidy',
			command: [
				clangtidy_script,
				clangtidy,
				# Optional user overrides
				get_variable('clangtidy_options', ''),
				# Files,
				clangtidy_files
			],
		)
		run_target('clang-tidy-fix',
			command: [
				clangtidy_script,
				clangtidy,
				# Optional user overrides
				get_variable('clangtidy_options', ''),
				'--fix-errors', '--fix-notes',
				# Files,
				clangtidy_files
			],
		)
	endif
endif

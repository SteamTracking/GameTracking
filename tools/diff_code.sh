#!/bin/bash
set -euo pipefail

# Usage: diff_code.sh <old commit> <new commit> <output folder> <appid> [get options...]
# Diffs the code of the win64 engine and game DLLs that changed between two commits of a game repository.
# Runs in that repository, with the DLLs of the new commit on disk.
# Writes a report for each DLL with changes to its path under <output folder>, for example
# <output folder>/game/bin/win64/engine2.txt, and downloads the old DLLs to <output folder>/old.

. "${0%/*}/../common.sh"

OLD_COMMIT="$1"
NEW_COMMIT="$2"
OUTPUT_DIR="$3"
APP_ID="$4"
shift 4

OLD_DIR="$OUTPUT_DIR/old"

# Prints "<sha> <path>" for every win64 DLL in a manifest
# @param $1 - Commit
# @param $2 - Manifest path
ListGameDlls ()
{
	git show "$1:$2" | awk '{ sub(/\r$/, "") } $5 ~ /^game\\.*bin\\win64\\.*\.dll$/ { gsub(/\\/, "/", $5); print $3, $5 }'
}

TARGETS=()
OLD_DLLS=()
NEW_DLLS=()

MANIFESTS="$(git ls-tree --name-only "$NEW_COMMIT" manifests/)"

for manifest in $MANIFESTS; do
	# A new manifest has no old DLLs to compare with
	if ! git cat-file -e "$OLD_COMMIT:$manifest" 2> /dev/null; then
		continue
	fi

	depot="${manifest##*_}"
	depot="${depot%.txt}"

	manifest_id="$(git show "$OLD_COMMIT:$manifest" | sed -n 's|^Manifest ID / date *: *\([0-9]*\).*|\1|p')"
	old_dlls="$(ListGameDlls "$OLD_COMMIT" "$manifest")"
	new_dlls="$(ListGameDlls "$NEW_COMMIT" "$manifest")"
	changed=0

	while read -r sha path; do
		old_sha="$(awk -v path="$path" '$2 == path { print $1 }' <<< "$old_dlls")"

		if [[ -z "$old_sha" || "$old_sha" == "$sha" ]]; then
			continue
		fi

		# Third-party libraries do not import tier0
		if ! grep -q -a -i -F 'tier0.dll' "$path"; then
			continue
		fi

		OLD_DLLS+=("$OLD_DIR/$depot/$manifest_id/$path")
		NEW_DLLS+=("$path")
		changed=1
	done <<< "$new_dlls"

	if [[ $changed == 1 ]]; then
		TARGETS+=("$depot:$manifest_id")
	fi
done

if [[ ${#TARGETS[@]} -eq 0 ]]; then
	echo "No DLL changed"
	exit 0
fi

# One run for all targets, because Steam rate limits logins
if ! "$STEAM_FILE_DOWNLOADER_PATH" get "$APP_ID" "${TARGETS[@]}" --output "$OLD_DIR" "$@" -- "${NEW_DLLS[@]}"; then
	# Partly downloaded DLLs must not be read
	rm -rf "$OLD_DIR"
	exit 1
fi

failed=0

for i in "${!NEW_DLLS[@]}"; do
	path="${NEW_DLLS[$i]}"
	report="$OUTPUT_DIR/${path%.dll}.txt"

	mkdir -p "${report%/*}"

	if ! "$DUMP_STRINGS_PATH" diff "${OLD_DLLS[$i]}" "$path" > "$report"; then
		rm "$report"
		echo "::warning::Could not diff $path"
		failed=1
		continue
	fi

	# Most rebuilt DLLs have the same code, and their report is only a summary
	if ! grep -q '^## ' "$report"; then
		rm "$report"
		continue
	fi

	echo "Code changed in $path"
done

exit "$failed"

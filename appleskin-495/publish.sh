#!/usr/bin/env bash
# Publishes the AppleSkin #495 fix to your fork as branch fix/error.
#
#   ./publish.sh              # clones/pushes into ~/AppleSkin
#   ./publish.sh /path/to/dir # use a specific directory
#   ./publish.sh --no-push    # stop right before pushing (dry run)
set -euo pipefail

FORK="eyadmkv"
BRANCH="fix/error"
BASE_BRANCH="26.4-fabric"
UPSTREAM_URL="https://github.com/squeek502/AppleSkin.git"
FORK_URL="https://github.com/${FORK}/AppleSkin.git"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH="${HERE}/0001-remove-obsolete-jei-mixin.patch"

NO_PUSH=0
REPO_DIR="${HOME}/AppleSkin"
for arg in "$@"; do
	case "$arg" in
		--no-push) NO_PUSH=1 ;;
		-*) echo "unknown option: $arg" >&2; exit 2 ;;
		*) REPO_DIR="$arg" ;;
	esac
done

[ -f "$PATCH" ] || { echo "missing patch: $PATCH" >&2; exit 1; }

if [ -d "${REPO_DIR}/.git" ]; then
	cd "$REPO_DIR"
else
	git clone "$FORK_URL" "$REPO_DIR"
	cd "$REPO_DIR"
fi

git remote get-url upstream >/dev/null 2>&1 \
	&& git remote set-url upstream "$UPSTREAM_URL" \
	|| git remote add upstream "$UPSTREAM_URL"

git fetch upstream "$BASE_BRANCH"
git checkout -B "$BRANCH" FETCH_HEAD

# `git am` keeps the original author (your GitHub noreply identity).
# It still needs a committer identity, so fall back to the same one.
if [ -z "$(git config user.email || true)" ]; then
	git config user.name "Eyad Mohammed"
	git config user.email "108591924+eyadmkv@users.noreply.github.com"
fi

git am "$PATCH"

echo
git --no-pager log --stat -1
echo
echo "Compare / open PR:"
echo "  https://github.com/squeek502/AppleSkin/compare/${BASE_BRANCH}...${FORK}:${BRANCH}?expand=1"

if [ "$NO_PUSH" -eq 1 ]; then
	echo
	echo "--no-push given, stopping before push."
	exit 0
fi

git push -u origin "$BRANCH"

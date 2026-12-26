#!/usr/bin/env bash
# Resolve the README import against this checkout, including uncommitted changes.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_ALLOW_PROTOCOL=file XDG_CACHE_HOME="$tmp/cache"
git init -q "$tmp/library"
cp -R src abla.toml "$tmp/library/"
git -C "$tmp/library" add src abla.toml
git -C "$tmp/library" -c user.name=Test -c user.email=test@example.org commit -qm snapshot
export GIT_CONFIG_GLOBAL="$tmp/gitconfig"
git config --file "$GIT_CONFIG_GLOBAL" url."file://$tmp/library".insteadOf https://github.com/AndreBaltazar8/abla-smtp.git
mkdir "$tmp/app"
cp tests/package.ab "$tmp/app/main.ab"
cd "$tmp/app"
printf 'entry = "main.ab"\n' > abla.toml
"$1" package update --project .
"$1" build main.ab --fast --offline -o check
./check

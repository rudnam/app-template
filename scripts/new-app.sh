#!/usr/bin/env bash
# Starts a new app from this template:
#
#   scripts/new-app.sh <name> [go-module]
#
# e.g. scripts/new-app.sh habit-tracker creates ../habit-tracker with the Go
# module github.com/rudnam/habit-tracker and the display name
# "Habit Tracker", and makes the first commit. The Android app (android/)
# becomes com.rudnam.habittracker, with classes HabitTrackerApp and so on.
# It copies the files git knows about (committed or not; ignored files, such
# as build output and signing keys, stay behind).
set -euo pipefail

name=${1:?usage: scripts/new-app.sh <name> [go-module]}
[[ $name =~ ^[a-z][a-z0-9-]*$ ]] || { echo "name must be lower-case letters, digits and dashes: $name" >&2; exit 2; }
module=${2:-github.com/rudnam/$name}
title=$(sed -E 's/(^|-)([a-z])/ \U\2/g; s/^ //' <<<"$name")   # habit-tracker -> Habit Tracker
pkg=${name//-/}                                                 # habittracker: the Android package's last part
class=${title// /}                                             # HabitTracker: Kotlin class names
upper=${pkg^^}                                                 # HABITTRACKER: environment variables
case $pkg in   # an Android package's parts can't be Java keywords
  abstract|assert|boolean|break|byte|case|catch|char|class|const|continue|default|do|double|else|enum|extends|final|finally|float|for|goto|if|implements|import|instanceof|int|interface|long|native|new|package|private|protected|public|return|short|static|strictfp|super|switch|synchronized|this|throw|throws|transient|try|void|volatile|while|true|false|null)
    echo "$pkg can't be an Android package name; choose another name" >&2; exit 2 ;;
esac

src=$(cd "$(dirname "$0")/.." && pwd)
dest=$(dirname "$src")/$name
[[ ! -e $dest ]] || { echo "$dest already exists" >&2; exit 1; }

echo "Creating $dest ($title, module $module)"
mkdir "$dest"
(cd "$src" && git ls-files -z --cached --others --exclude-standard | xargs -0 tar -cf - 2>/dev/null) | tar -xf - -C "$dest"
cd "$dest"

# The template's own tooling and notes don't belong in the new app.
rm scripts/new-app.sh
rmdir scripts 2>/dev/null || true
sed -i '/<!-- template:start -->/,/<!-- template:end -->/d' README.md
cat -s README.md > README.tmp && mv README.tmp README.md   # squeeze the blank lines left behind

# Text files only: grep -I skips binary ones (the preview key, fonts, images).
# The Android tokens contain no "app-template" or "App Template", so the
# replacements don't touch each other's results.
grep -rlI --exclude-dir=node_modules -e 'app-template' -e 'App Template' -e 'apptemplate' -e 'AppTemplate' -e 'APPTEMPLATE' . |
  while read -r f; do
    sed -i "s#github.com/francis/app-template#$module#g; s#app-template#$name#g; s#App Template#$title#g;
            s#apptemplate#$pkg#g; s#AppTemplate#$class#g; s#APPTEMPLATE#$upper#g" "$f"
  done

# Files and folders named after the app, deepest first: the Android
# sources' package folders (com/rudnam/apptemplate in every module and source
# set: src/main, src/test, src/debug, ...) and files such as AppTemplateApp.kt.
find . -depth \( -name '*app-template*' -o -name '*apptemplate*' -o -name '*AppTemplate*' \) -print0 |
  while IFS= read -r -d '' f; do
    base=$(basename "$f" | sed "s#app-template#$name#g; s#apptemplate#$pkg#g; s#AppTemplate#$class#g")
    mv "$f" "$(dirname "$f")/$base"
  done

git init -q
git add -A
git commit -qm "Start $name from app-template"
echo
echo "Done. Next:"
echo "  cd ../$name"
echo "  ./verify.sh                 # check everything works"
echo "  ./preview.sh                # click through it at http://localhost:8081"
echo "Then read README.md: 'Adding a feature' and 'Removing the example'."

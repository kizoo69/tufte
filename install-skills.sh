#!/usr/bin/env sh
#
# Make the theme's agent skills available to a site by linking them into .claude/skills.

set -u

PROG="$(basename "$0")"
THEME_DIR="$(cd "$(dirname "$0")" && pwd)" || exit 1

usage() {
    cat >&2 <<EOF
Usage: $PROG [-c] [SITE_DIR]

  -c        copy the skills instead of linking them (where symlinks do not work)
  SITE_DIR  root of the Hugo site; defaults to the site whose themes/ holds this theme

Existing skills are never overwritten.
EOF
    exit "${1:-2}"
}

fail() {
    printf '%s: %s\n' "$PROG" "$1" >&2
    exit 1
}

install_skill() {
    source_dir="$1"
    name="$(basename "$source_dir")"
    target="$skills_dir/$name"

    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ "$mode" = link ]; then
            [ -L "$target" ] && [ "$(readlink "$target")" = "$link_base/$name" ] && return 0
        else
            [ ! -L "$target" ] && diff -r "$source_dir" "$target" >/dev/null 2>&1 && return 0
        fi
        printf '%s: %s already exists and differs; remove it and run again\n' "$PROG" "$target" >&2
        return 1
    fi

    if [ "$mode" = link ]; then
        ln -s "$link_base/$name" "$target"
    else
        cp -R "$source_dir" "$target"
    fi
}

mode=link
while getopts ch option; do
    case "$option" in
        c) mode=copy ;;
        h) usage 0 ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))
[ "$#" -le 1 ] || usage

parent_dir="$(dirname "$THEME_DIR")"
if [ "$#" -eq 1 ]; then
    [ -d "$1" ] || fail "no such directory: $1"
    site_dir="$(cd "$1" && pwd)"
elif [ "$(basename "$parent_dir")" = themes ]; then
    site_dir="$(dirname "$parent_dir")"
else
    fail "the theme is not in a site's themes/ directory; pass SITE_DIR"
fi

# A relative link survives moving or cloning the site.
if [ "$parent_dir" = "$site_dir/themes" ]; then
    link_base="../../themes/$(basename "$THEME_DIR")/skills"
else
    link_base="$THEME_DIR/skills"
fi

skills_dir="$site_dir/.claude/skills"
mkdir -p "$skills_dir" || fail "cannot create $skills_dir"

status=0
for skill in "$THEME_DIR"/skills/*/; do
    [ -f "$skill/SKILL.md" ] || continue
    install_skill "${skill%/}" || status=1
done
exit "$status"

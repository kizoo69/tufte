#!/usr/bin/env sh
#
# Compare the theme's shortcodes and their parameters with SKILL.md and the README list.

set -u

PROG="$(basename "$0")"
SKILL_DIR="$(cd -P "$(dirname "$0")" && pwd -P)" || exit 1

usage() {
    cat >&2 <<EOF
Usage: $PROG [THEME_DIR]

THEME_DIR defaults to the theme that contains this script. Pass it when the
skill was copied elsewhere. Silent when everything matches; exits with 1 when
something differs and with 2 when it cannot run.
EOF
    exit 2
}

fail() {
    printf '%s: %s\n' "$PROG" "$1" >&2
    exit 2
}

# "name parameter" pairs; a bare "name" line for the shortcode itself.
template_pairs() {
    for template in "$SHORTCODES"/*.html; do
        name="$(basename "$template" .html)"
        printf '%s\n' "$name"
        # The leading class keeps .Page.Store.Get out.
        grep -oE '(^|[^A-Za-z])\.Get +("[^"]+"|[0-9]+)' "$template" |
            sed -E "s/^.*\.Get +//; s/\"//g; s/^/$name /"
    done | sort -u
}

document_pairs() {
    awk '
        /^## /      { name = "" }
        /^### `/    { split($0, part, "`"); name = part[2]; print name }
        /^Parameters: / && name != "" {
            count = split($0, part, "`")
            for (i = 2; i <= count; i += 2) print name " " part[i]
        }
    ' "$SKILL_DIR/SKILL.md" | sort -u
}

readme_names() {
    awk '/^## /  { inside = ($0 == "## Shortcodes") }
         inside && /^- `/ { split($0, part, "`"); print part[2] }' "$README" | sort -u
}

report() {
    [ -z "$2" ] && return
    printf '%s\n' "$1" >&2
    printf '%s\n' "$2" | sed 's/^/  /' >&2
    status=1
}

case "${1:-}" in -*) usage ;; esac
[ "$#" -le 1 ] || usage

theme_dir="${1:-$SKILL_DIR/../..}"
SHORTCODES="$theme_dir/layouts/shortcodes"
README="$theme_dir/README.md"
[ -d "$SHORTCODES" ] || fail "no layouts/shortcodes in $theme_dir (pass THEME_DIR)"
[ -f "$README" ] || fail "no README.md in $theme_dir"

work_dir="$(mktemp -d)" || fail "cannot create a temporary directory"
trap 'rm -rf "$work_dir"' EXIT
status=0

template_pairs > "$work_dir/templates"
document_pairs > "$work_dir/document"
grep -v ' ' "$work_dir/templates" > "$work_dir/names"
readme_names > "$work_dir/readme"

report "In the templates but not in SKILL.md:" "$(comm -23 "$work_dir/templates" "$work_dir/document")"
report "In SKILL.md but not in the templates:" "$(comm -13 "$work_dir/templates" "$work_dir/document")"
report "Missing from the README shortcode list:" "$(comm -23 "$work_dir/names" "$work_dir/readme")"
report "In the README shortcode list but not in the theme:" "$(comm -13 "$work_dir/names" "$work_dir/readme")"

exit "$status"

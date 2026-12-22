#!/bin/sh
# PostToolUse hook: run RuboCop on the Ruby file just edited.
# Exit 2 sends the offences to the agent. Every other case exits 0 silently,
# including a missing ruby, bundler or gem. Nothing is installed or corrected.

command -v ruby >/dev/null 2>&1 || exit 0
command -v bundle >/dev/null 2>&1 || exit 0

file=$(ruby -rjson -e 'print JSON.parse($stdin.read).dig("tool_input", "file_path")' 2>/dev/null) || exit 0

case $file in
  *.rb | *.rake | *.gemspec | */Gemfile | */Rakefile) ;;
  *) exit 0 ;;
esac

root=${CLAUDE_PROJECT_DIR:-$(pwd)}
case $file in
  "$root"/*) ;;
  *) exit 0 ;;
esac
[ -f "$file" ] || exit 0
cd "$root" || exit 0

export BUNDLE_AUTO_INSTALL=false
bundle exec rubocop --version >/dev/null 2>&1 || exit 0

output=$(bundle exec rubocop --force-exclusion --format emacs "$file" 2>/dev/null)
[ $? -eq 1 ] || exit 0

printf 'RuboCop offences:\n%s\n' "$output" >&2
exit 2

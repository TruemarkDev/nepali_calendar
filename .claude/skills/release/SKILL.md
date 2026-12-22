---
name: release
description: Prepare a release of the nepali_calendar gem. Use when the owner asks to cut, tag or ship a version, or to move the apps to a new one.
---

# Release

CI cuts the release: `.github/workflows/release.yml` runs on every push to `master`. It has not run yet. When `lib/`, `app/` or the gemspec changed since the last `v*` tag, it releases the next patch version, or the version in `lib/nepali_calendar/version.rb` if a pull request raised it above the last tag. It commits the version if needed, tags, and publishes a GitHub release with the `.gem` and `SHA256SUMS.txt`. Nothing goes to rubygems.org, where the name belongs to the upstream author: do not run `rake release`, and do not create `v*` tags or releases by hand.

What is left to do in the pull request:

1. For a minor or major release, raise the version in `lib/nepali_calendar/version.rb`. For a patch, leave it.
2. In `CHANGELOG.md`, put the changes under a heading for the version that will be released. Check it against `git log` since the last `v*` tag.
3. Run `bundle exec rake`. It must pass.
4. Run `ruby -I lib benchmark/conversion.rb` and compare with the previous release on the same machine and Ruby. Report both.
5. If `lib/nepali_calendar/legacy.rb` or the fiscal year classes changed, run the `compat-reviewer` subagent.
6. Report and stop. Commit, push and merge happen only when the owner asks for them. Merging to `master` releases.

## Moving the apps (separate step, needs the owner's approval)

An application that loads the gem from GitHub with no tag or ref takes whatever is on the default branch (`master`) at its next `bundle update nepali_calendar`. Prefer pinning a release with `tag:`.

- In each app, run `bundle update nepali_calendar`, check that the `Gemfile.lock` diff is what you expect, and run that app's tests for date and fiscal year code.
- Coming from 1.x: 2.0 drops the Rails dependency and removes some internal methods. Read "Changed" and "Removed" in `CHANGELOG.md` and search each app for them.
- Each app is its own repository with its own guide. Read it first.

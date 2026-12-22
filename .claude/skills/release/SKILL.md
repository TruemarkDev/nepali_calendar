---
name: release
description: Prepare a release of the nepali_calendar gem. Use when the owner asks to cut, tag or ship a version, or to move the apps to a new one.
---

# Release

1. Set the version in `lib/nepali_calendar/version.rb`.
2. In `CHANGELOG.md`, put the changes under a heading for that version. Check it against `git log` since the last `v*` tag.
3. Run `bundle exec rake`. It must pass.
4. Run `ruby -I lib benchmark/conversion.rb` and compare with the previous release on the same machine and Ruby. Report both.
5. If `lib/nepali_calendar/legacy.rb` or the fiscal year classes changed, run the `compat-reviewer` subagent.
6. Report and stop. Commit, push, tag (`vX.Y.Z`) and `rake release` happen only when the owner asks for them.

## Moving the apps (separate step, needs the owner's approval)

`../LeaveBalanceApp` and `../PayrollApp` load the gem from GitHub with no tag or ref, so `bundle update nepali_calendar` takes whatever is on the default branch (`master`) at that moment.

- In each app, run `bundle update nepali_calendar`, check that the `Gemfile.lock` diff is what you expect, and run that app's tests for date and fiscal year code.
- Coming from 1.x: 2.0 drops the Rails dependency and removes some internal methods. Read "Changed" and "Removed" in `CHANGELOG.md` and search each app for them.
- Each app is its own repository with its own guide. Read it first.

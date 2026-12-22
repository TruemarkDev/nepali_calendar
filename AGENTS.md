# nepali_calendar

Guide for any agent working in this repository (Claude Code, Codex and others).

A Ruby gem (Ruby 3.3+) that converts between Bikram Sambat (BS) and Gregorian (AD) dates and models BS dates, months and fiscal years. Two production Rails apps, `../LeaveBalanceApp` and `../PayrollApp`, use its 1.x API.

## Layout

| Path | Contents |
| --- | --- |
| `lib/nepali_calendar.rb` | Entry point, error classes, load order |
| `lib/nepali_calendar/month_lengths.rb` | The data: days per month for BS 2000 to 2090 |
| `lib/nepali_calendar/table.rb` | Month starts built from the data; lookup both ways |
| `lib/nepali_calendar/{bs_date,formatting,month,fiscal_year,fiscal_year_period}.rb` | The 2.x objects; `formatting.rb` is `BsDate#strftime` |
| `lib/nepali_calendar/core_ext.rb` | `Date#to_bs`, `Time#to_bs` |
| `lib/nepali_calendar/legacy.rb` | 1.x `BsCalendar`, `AdCalendar`, `Calendar`, `BS` |
| `lib/nepali_calendar/{railtie,view_helpers}.rb`, `app/views/` | Rails only: the `bs_calendar` helper |
| `spec/`, `benchmark/conversion.rb` | RSpec suite and benchmark |

## Rules

- **The 1.x API is a compatibility contract.** It is `legacy.rb` plus the 1.x methods on `FiscalYear` and `FiscalYearPeriod` (for example `fiscal_years_list_in_ad`, `current_fiscal_year`). Any change to it needs a `CHANGELOG.md` entry and a spec. Keep its quirks: `BsCalendar#wday` runs 1 to 7 and `AdCalendar#wday` 0 to 6, `ad_to_bs` and `bs_to_ad` return `nil` outside the table, and date fields may be strings.
- **Month-length data** changes go in `lib/nepali_calendar/month_lengths.rb`, with a spec that cites the published source and the date it was read.
- No runtime dependencies. Nothing from Rails or Active Support in `lib/` outside the railtie and view helper. The one existing exception is `BsDate.current`, which uses `Date.current` only when it is defined.
- Value objects stay immutable.
- Names say what the value is: no abbreviations or single letters. `bs` and `ad` are the calendars' names, and `jd` stays only as the alias that mirrors Ruby's `Date`. RuboCop enforces the length; the meaning is on you.
- Errors descend from `NepaliCalendar::Error` (itself a `Date::Error`).
- Ruby style is Shopify's (`rubocop-shopify`, with the performance, rspec and rake plugins), with one owner override: single-quoted strings everywhere, double quotes only when the string needs interpolation or an escape sequence (enforced by `Style/StringLiterals`).
- Every behaviour change comes with a spec.
- Measure performance-sensitive changes with the benchmark before and after.
- Commit or push only when asked.
- CI releases from `master` (`.github/workflows/release.yml`, not yet run): a merge that changes `lib/`, `app/` or the gemspec is released, with the version picked by `script/release_plan.rb`. Raise `version.rb` only for a minor or major release, and do not create `v*` tags by hand.

## Verification

```sh
bundle exec rake                        # specs and RuboCop
bundle exec rspec                       # specs only
bundle exec rubocop                     # style only
ruby -I lib benchmark/conversion.rb     # benchmark
```

lefthook runs RuboCop and gitleaks before commit, and the specs before push.

## Handoff

Report the files changed, the commands run with their results, anything skipped, benchmark figures before and after when relevant, and any effect on the two apps.

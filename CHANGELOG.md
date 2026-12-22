# Changelog

## 2.0.1

### Fixed

- Month lengths of BS 2081: Falgun has 29 days, not 30, and Chaitra has 31, not
  30. The year is still 366 days, so no other month or year moves.
- The 31 AD dates from 2025-03-14 to 2025-04-13 now convert to a different BS
  date, one day on from before: 2025-03-14 is 1 Chaitra 2081 (was 30 Falgun) and
  2025-04-13 is 31 Chaitra 2081 (was 30 Chaitra). `2081-11-30` is now an invalid
  date and `2081-12-31` is a valid one.
- A date entered in BS for Chaitra 2081 and converted with the old table was
  stored one day late in AD. Upgrading does not change stored dates; check any
  that were entered that way.
- Sources, read 2026-12-22:
  [Hamro Patro](https://www.hamropatro.com/calendar/2081/12),
  [Saral Patro](https://www.saralpatro.com/2081),
  [Miti](https://usemiti.com/month-dates/2081), the
  [SEE 2081 routine](https://www.collegesnepal.com/notice/see-exam-schedule-of-2081-published-by-national-examinations-board/)
  (7 Chaitra is 20 March 2025) and a
  [news report](https://www.pardafas.com/2025/03/28/121064/) dated 15 Chaitra
  on 28 March 2025.

## 2.0.0

A rewrite. The 1.x entry points (`BsCalendar.ad_to_bs`, `AdCalendar.bs_to_ad`,
`BsCalendar.new`, `FiscalYear.fiscal_years_list_in_ad` and the rest of the
documented API) still work and return the same dates, so an application can
upgrade first and move to the new objects later.

### Added

- `NepaliCalendar::BsDate`, an immutable, comparable Bikram Sambat date with
  arithmetic, ranges, parsing and `strftime`, in English or Nepali.
- `Date#to_bs`, `Time#to_bs` and `BsDate#to_date`.
- `BsDate#julian_day` and `BsDate.julian_day`, with `jd` as an alias for each.
- `NepaliCalendar::Month`, with its days, its weeks and its AD date range.
- `FiscalYear.for`, `FiscalYear.current`, `#name`, `#dates`, `#to_date_range`,
  `#days`, `#include?`, `#pred`, and comparison, so fiscal years work in ranges.
- `NepaliCalendar::InvalidDate` and `NepaliCalendar::OutOfRange`. Both descend
  from `Date::Error`, so `rescue Date::Error` and `rescue ArgumentError` catch them.
- `BsDate#+` and `#-` take Active Support durations of years, months, weeks and days.
- `BsCalendar` and `AdCalendar` work as hash keys and with `uniq`, and their
  `as_json` returns `year`, `month`, `day`, `wday`, `month_name` and `wday_name`.
- `benchmark/conversion.rb`.
- A GitHub Actions release workflow that tags `master` and publishes a GitHub release (not yet run).
- RuboCop on the Shopify style with the performance, RSpec and Rake cops,
  a lefthook configuration, and `AGENTS.md` with the Claude Code setup in `.claude/`.

### Changed

- Conversion looks the month up in a table of month starts built once at load,
  instead of walking from 1944 a day at a time.
- The gem needs Ruby 3.3 or later and no longer depends on Rails or Active
  Support. The view helper is loaded only inside a Rails application.
- `BsCalendar.ad_to_bs` and `AdCalendar.bs_to_ad` return `nil` on both sides of
  the table. Before, a date past the end raised `NoMethodError`.
- `BsCalendar.new` and `AdCalendar.new` raise `InvalidDate` for a date that does
  not exist, work out the weekday themselves and no longer have attribute writers.
- An application that rescues `Date::Error` or `ArgumentError` around a
  conversion now catches an invalid BS date, where before the error escaped as
  an `Exception`. Check that such a rescue does not turn a date the user typed
  wrongly into a blank that is then saved.
- `FiscalYear.fiscal_years_list_in_ad` returns `[]` for a start date after next
  fiscal year. Before, it raised `NoMethodError`.
- `FiscalYear#start_year` and `#end_year` return four-digit integers.
  `FiscalYear.new(78, 79)` is still accepted, and so is `FiscalYear.new(2078)`.
- The `bs_calendar` view helper yields `BsDate` objects, whose `wday` runs from
  0 for Aaitabar as `Date#wday` does, and links to the first day of the months
  on either side.
- `FiscalYear#beginning_of_year` and `#end_of_year` return a `BsDate`. Before,
  they returned a `BsCalendar`; a `BsDate` has `day_name` where that had
  `wday_name`, and counts `wday` from 0.
- A day or month of 0 is an invalid date. Before, `AdCalendar.bs_to_ad(2082, 1, 0)`
  returned the day before the month began.
- `AdCalendar.today` returns today. Before, it read today's AD date as a BS date
  and converted that.

### Fixed

- `AdCalendar.bs_to_ad` was one day late for every day of Baisakh 2000.
- `BsCalendar.ad_to_bs` returned `nil` for 14 April 1943 to 1 January 1944, which
  the table covers, and returned 1 Baisakh 2091 for 14 April 2034, which it does not.
- The invalid-date errors were instances of `Exception`, which a plain `rescue`
  does not catch.
- Four of the 38 specs failed on master.

### Removed

- The internal class methods of `Calendar`, `BsCalendar` and `AdCalendar`
  (`total_days`, `total_days_for_bs`, `travel`, `get_bs_date`, `ref_date` and
  the like), `Calendar#render`, and the `travel` view helper.
- `ParameterError`, `ParseError` and `CommunicationError`, which nothing raised.
- `bs.txt`. The month lengths are in `lib/nepali_calendar/month_lengths.rb`.
- `.travis.yml`, replaced by a GitHub Actions workflow.

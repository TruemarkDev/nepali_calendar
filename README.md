# Nepali Calendar

A Ruby gem for Bikram Sambat (BS, the Nepali calendar) dates and conversion to and from Gregorian (AD) dates. This is a fork of https://github.com/lalusaud/nepali_calendar.

## Installation

```ruby
gem 'nepali_calendar', github: 'TruemarkDev/nepali_calendar'
```

To pin a release, add its tag. This line works once the v2.0.0 release exists, which it does not yet:

```ruby
gem 'nepali_calendar', github: 'TruemarkDev/nepali_calendar', tag: 'v2.0.0'
```

Requires Ruby 3.3 or later. There are no runtime dependencies.

## Usage

Bundler requires the gem for you. In plain Ruby, `require 'nepali_calendar'`.

### Converting

```ruby
Date.new(2025, 12, 22).to_bs          # => #<NepaliCalendar::BsDate 2082-09-07>
Time.new(2025, 12, 22, 23, 30).to_bs  # => #<NepaliCalendar::BsDate 2082-09-07>
```

A `Time` is converted using its own calendar date, in its own time zone.

### BsDate

`BsDate` is immutable and comparable. The examples below use these short names:

```ruby
BsDate = NepaliCalendar::BsDate
date = BsDate.new(2082, 9, 7)

date.to_s                  # => "2082-09-07"
date.to_date.to_s          # => "2025-12-22"
date.month_name            # => "Poush"
date.day_name              # => "Sombar"
date.wday                  # => 1
date.yday                  # => 253

BsDate.parse('2082/9/7')   # => #<NepaliCalendar::BsDate 2082-09-07>
BsDate.new(2082, 3, -1)    # => #<NepaliCalendar::BsDate 2082-03-32>
BsDate.valid_date?(2082, 4, 32)  # => false
```

`wday` counts from 0 for Aaitabar (Sunday), like `Date#wday`. `date.julian_day` and `BsDate.julian_day(number)` convert to and from the Julian day number; `jd` remains as an alias of both, for parity with Ruby's `Date`. `parse` accepts a four-digit year, then month and day, separated by `-`, `/` or `.`.

`BsDate.today` follows `Date.today`, the system time zone. `BsDate.current` follows `Date.current` when Active Support provides it, so in Rails it uses the application's time zone.

```ruby
BsDate.today    # => #<NepaliCalendar::BsDate 2083-09-07>  (run on 2026-12-22)
BsDate.current  # => #<NepaliCalendar::BsDate 2083-09-07>  (run on 2026-12-22)
```

Arithmetic, ranges and boundaries:

```ruby
date + 30                  # => #<NepaliCalendar::BsDate 2082-10-07>
date - 7                   # => #<NepaliCalendar::BsDate 2082-08-29>
BsDate.new(2083, 1, 1) - BsDate.new(2082, 1, 1)  # => 365

date >> 1                  # => #<NepaliCalendar::BsDate 2082-10-07>
date << 9                  # => #<NepaliCalendar::BsDate 2081-12-07>
BsDate.new(2082, 3, 32) >> 1  # => #<NepaliCalendar::BsDate 2082-04-31>
date.next_year             # => #<NepaliCalendar::BsDate 2083-09-07>

date.beginning_of_week     # => #<NepaliCalendar::BsDate 2082-09-06>
date.end_of_week           # => #<NepaliCalendar::BsDate 2082-09-12>
date.end_of_month          # => #<NepaliCalendar::BsDate 2082-09-30>
date.beginning_of_year     # => #<NepaliCalendar::BsDate 2082-01-01>

(date.beginning_of_month..date.end_of_month).count  # => 30
```

`>>` and `<<` move by months and use the last day when the target month is shorter. Weeks run from Aaitabar to Sanibar. A `BsDate` is never equal to a `Date`; convert one side first. `+` and `-` also take Active Support durations of years, months, weeks and days (`date + 2.months`); hours, minutes and seconds raise `ArgumentError`.

Formatting:

```ruby
date.strftime('%-d %B %Y')                        # => "7 Poush 2082"
date.strftime('%A, %d %b %y')                     # => "Sombar, 07 Pou 82"
date.strftime('%A, %-d %B %Y', locale: :ne)       # => "सोमबार, ७ पुस २०८२"
date.strftime('%F', locale: :ne)                  # => "२०८२-०९-०७"
```

The directives are `%Y %y %m %d %e %j %B %b %A %a %F %%`, and `-` removes padding (`%-d`). Others, such as `%H`, are left as written.

### Month

```ruby
month = NepaliCalendar::Month.new(2082, 9)   # or Month.for(date), Month.current

month.name                  # => "Poush"
month.name(:ne)             # => "पुस"
month.length                # => 30
month.first_day             # => #<NepaliCalendar::BsDate 2082-09-01>
month.last_day              # => #<NepaliCalendar::BsDate 2082-09-30>
month.to_date_range.to_s    # => "2025-12-16..2026-01-14"
month.succ                  # => #<NepaliCalendar::Month 2082-10>
month + 4                   # => #<NepaliCalendar::Month 2083-01>
month.include?(Date.new(2025, 12, 22))  # => true
month.weeks.size            # => 5
month.weeks.first.map(&:day)  # => [28, 29, 1, 2, 3, 4, 5]
```

`month.dates` is the range of `BsDate`s in the month. `month.weeks` returns full weeks, so it includes days from the neighbouring months. In the first and last month of the supported range the days that fall outside it are `nil`; `month.first?` and `month.last?` tell you when you are there. `include?` on a `Month` or a `FiscalYear` is `false` for a date outside the supported range.

### FiscalYear

A fiscal year runs from 1 Shrawan to the last day of Ashad.

```ruby
fy = NepaliCalendar::FiscalYear.new(2082)   # or FiscalYear.for(date), date.fiscal_year

fy.name                     # => "2082/83"
fy.to_s                     # => "8283"
fy.beginning_of_year        # => #<NepaliCalendar::BsDate 2082-04-01>
fy.end_of_year              # => #<NepaliCalendar::BsDate 2083-03-32>
fy.to_date_range.to_s       # => "2025-07-17..2026-07-16"
fy.days                     # => 365
fy.include?(Date.new(2025, 12, 22))  # => true
fy.succ                     # => #<NepaliCalendar::FiscalYear 2083/84>
(fy..fy.succ.succ).map(&:name)       # => ["2082/83", "2083/84", "2084/85"]

NepaliCalendar::FiscalYear.current   # => #<NepaliCalendar::FiscalYear 2083/84>  (run on 2026-12-22)
```

### Errors

`NepaliCalendar::InvalidDate` is raised for a date that does not exist and `NepaliCalendar::OutOfRange` for one outside the supported range. Both descend from `Date::Error`, so `rescue Date::Error` (or `ArgumentError`) catches them.

```ruby
NepaliCalendar::BsDate.new(2082, 4, 32)  # raises NepaliCalendar::InvalidDate: invalid BS date: 2082-4-32
Date.new(2040, 1, 1).to_bs               # raises NepaliCalendar::OutOfRange: 2040-01-01 is outside BS 2000..2090
```

### Rails view helper

`bs_calendar` renders one month as a table, with links to the previous and next months. The block receives a `BsDate` for each cell and returns the cell's content.

```erb
<%= bs_calendar do |date| %>
  <%= date.day %>
<% end %>
```

The month comes from `params[:start_date]` (a BS date such as `2082-09-01`). If that is missing or cannot be read, the current month is shown. Pass `month: NepaliCalendar::Month.new(2083, 1)` to choose it yourself.

In the first and last months of the supported range (Baisakh 2000 and Chaitra 2090) the cells outside the range are left empty and the link that would leave the range is not shown.

## Coming from 1.x

The documented 1.x calls still work. Some return different objects or behave differently at the edges, so read [CHANGELOG.md](CHANGELOG.md) before upgrading. Class names below are under `NepaliCalendar::`.

| 1.x call | 2.0 equivalent |
| --- | --- |
| `BsCalendar.ad_to_bs(2025, 12, 22)` | `Date.new(2025, 12, 22).to_bs` |
| `AdCalendar.bs_to_ad(2082, 9, 7)` | `BsDate.new(2082, 9, 7).to_date` |
| `BsCalendar.new(nil, year: 2082, month: 9, day: 7)` | `BsDate.new(2082, 9, 7)` |
| `AdCalendar.new(nil, year: 2025, month: 12, day: 22)` | `Date.new(2025, 12, 22)` |
| `BsCalendar.today` | `BsDate.today` (`BsDate.current` for the Rails time zone) |
| `AdCalendar.today` | `Date.today` |
| `bs.wday` (1 to 7) | `date.wday` (0 to 6) |
| `bs.wday_name` | `date.day_name` |
| `FiscalYear.new(82, 83)` | `FiscalYear.new(2082)` |
| `FiscalYear.fiscal_year_for_bs_date(2082, 9, 7)` | `BsDate.new(2082, 9, 7).fiscal_year` |
| `FiscalYear.fiscal_year_in_bs_for_ad_date(ad_date)` | `FiscalYear.for(ad_date)` |
| `FiscalYear.current_fiscal_year` | `FiscalYear.current` (uses the Rails time zone) |
| `FiscalYear.fiscal_years_list_in_ad(ad_date)` | `(FiscalYear.for(ad_date)..FiscalYear.current.succ).map(&:period)` |
| `fy.is_current_fiscal_year?` | `fy.current?` |
| `NepaliCalendar::BS[2082][1]` | `MONTH_LENGTHS[2082][0]` |

Check code that uses the result of `FiscalYear#beginning_of_year` or `#end_of_year`, or the value passed to a `bs_calendar` block. 1.x gave a `BsCalendar` there; 2.0 gives a `BsDate`, which has no `wday_name` and counts `wday` from 0.

## Supported range and data

BS 2000-01-01 to 2090-12-30 (AD 1943-04-14 to 2034-04-13). Fiscal year 2090/91 ends outside this range, so asking for its end date raises `OutOfRange`. `FiscalYear.fiscal_years_list_in_ad` always includes the fiscal year after the current one, so it will raise from 1 Shrawan 2089 (2032-07-16) unless the table has been extended by then.

Month lengths are in [lib/nepali_calendar/month_lengths.rb](lib/nepali_calendar/month_lengths.rb). The specs check the first day of every month of 2083 to 2085 against Nepali Patro, and the end of 2081 against dated sources, all as read on 2026-12-22. A correction is a one-line change to that file, plus a spec that cites the published source, and an update to the table digest pinned in the specs.

## Performance

Time per call on Ruby 4.0.10, Apple Silicon:

| Operation | 1.0.1 | 2.0.0 |
| --- | ---: | ---: |
| `BsCalendar.ad_to_bs` | 2656 µs | 1.7 µs |
| `AdCalendar.bs_to_ad` | 91 µs | 1.4 µs |
| `FiscalYear.fiscal_years_list_in_ad` | 10506 µs | 32 µs |
| `require` outside Rails | 523 ms | 2.5 ms |

To rerun it from the repository root:

```sh
ruby -I lib benchmark/conversion.rb
```

## Development

```sh
bundle install
bundle exec rake
```

`bundle exec rake` runs the specs and RuboCop; `rake spec` and `rake rubocop` run them separately. The style is the Shopify Ruby style with one change: single-quoted strings unless the string needs interpolation or an escape. Run `lefthook install` once to lint staged files before each commit and run the specs before each push. Guidance for coding agents is in `AGENTS.md`.

## Releases

A push to `master` that changes `lib/`, `app/` or the gemspec is released by [CI](.github/workflows/release.yml): the next patch version, or the version in `lib/nepali_calendar/version.rb` when a pull request raised it for a minor or major release. Each release is a `v` tag and a GitHub release with the built gem and `SHA256SUMS.txt`. The gem is not published to rubygems.org; the `nepali_calendar` there is the upstream author's. The workflow has not run yet.

## License

MIT

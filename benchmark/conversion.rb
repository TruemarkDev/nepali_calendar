# frozen_string_literal: true

require 'date'

def clock
  Process.clock_gettime(Process::CLOCK_MONOTONIC)
end

started = clock
require 'nepali_calendar'
puts format('%-34s %10.1f ms', 'require', (clock - started) * 1000)

def measure(label, seconds: 1.0)
  yield
  count = 0
  started = clock
  until (elapsed = clock - started) >= seconds
    100.times { yield }
    count += 100
  end
  puts format('%-34s %10.0f /s %12.3f µs', label, count / elapsed, elapsed / count * 1_000_000)
end

ad_date = Date.new(2026, 12, 22)
december_days = (Date.new(2026, 12, 1)..Date.new(2026, 12, 31)).to_a
list_start = Date.new(2015, 8, 1)

measure('BsCalendar.ad_to_bs') { NepaliCalendar::BsCalendar.ad_to_bs(2026, 12, 22) }
measure('AdCalendar.bs_to_ad') { NepaliCalendar::AdCalendar.bs_to_ad(2083, 9, 7) }
measure('a month of ad_to_bs') { december_days.each { |day| NepaliCalendar::BsCalendar.ad_to_bs(day.year, day.month, day.day) } }
measure('FiscalYear.fiscal_years_list_in_ad') { NepaliCalendar::FiscalYear.fiscal_years_list_in_ad(list_start) }

if defined?(NepaliCalendar::BsDate)
  bs = ad_date.to_bs
  measure('Date#to_bs') { ad_date.to_bs }
  measure('BsDate#to_date') { bs.to_date }
  measure('BsDate.new') { NepaliCalendar::BsDate.new(2083, 9, 7) }
  measure('BsDate#strftime') { bs.strftime('%-d %B %Y') }
  measure('BsDate + 1') { bs + 1 }
end

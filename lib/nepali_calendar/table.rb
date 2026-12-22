# frozen_string_literal: true

module NepaliCalendar
  # Lookups between Julian day numbers and BS dates, built from MONTH_LENGTHS.
  module Table
    FIRST_YEAR = MONTH_LENGTHS.keys.min
    LAST_YEAR = MONTH_LENGTHS.keys.max
    YEARS = (FIRST_YEAR..LAST_YEAR)
    EPOCH = ::Date.new(1943, 4, 14).jd

    MONTH_STARTS = YEARS.flat_map { |year| MONTH_LENGTHS.fetch(year) }
                        .each_with_object([EPOCH]) { |length, starts| starts << (starts.last + length) }
                        .freeze

    FIRST_JULIAN_DAY = MONTH_STARTS.first
    LAST_JULIAN_DAY = MONTH_STARTS.last - 1

    module_function

    def year?(year)
      YEARS.cover?(year)
    end

    def julian_day?(julian_day)
      julian_day.between?(FIRST_JULIAN_DAY, LAST_JULIAN_DAY)
    end

    def days_in_month(year, month)
      MONTH_LENGTHS[year]&.[](month - 1) if month.between?(1, 12)
    end

    def julian_day(year, month, day)
      MONTH_STARTS[((year - FIRST_YEAR) * 12) + month - 1] + day - 1
    end

    def civil(julian_day)
      unless julian_day?(julian_day)
        raise OutOfRange, "#{::Date.jd(julian_day)} is outside BS #{FIRST_YEAR}..#{LAST_YEAR}"
      end

      index = MONTH_STARTS.bsearch_index { |month_start| month_start > julian_day } - 1
      [FIRST_YEAR + (index / 12), (index % 12) + 1, julian_day - MONTH_STARTS[index] + 1]
    end
  end
end

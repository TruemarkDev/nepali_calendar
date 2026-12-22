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

    FIRST_JD = MONTH_STARTS.first
    LAST_JD = MONTH_STARTS.last - 1

    module_function

    def year?(year)
      YEARS.cover?(year)
    end

    def jd?(jd)
      jd.between?(FIRST_JD, LAST_JD)
    end

    def days_in_month(year, month)
      MONTH_LENGTHS[year]&.[](month - 1) if month.between?(1, 12)
    end

    def jd(year, month, day)
      MONTH_STARTS[((year - FIRST_YEAR) * 12) + month - 1] + day - 1
    end

    def civil(jd)
      unless jd?(jd)
        raise OutOfRange, "#{::Date.jd(jd)} is outside BS #{FIRST_YEAR}..#{LAST_YEAR}"
      end

      index = MONTH_STARTS.bsearch_index { |start| start > jd } - 1
      [FIRST_YEAR + (index / 12), (index % 12) + 1, jd - MONTH_STARTS[index] + 1]
    end
  end
end

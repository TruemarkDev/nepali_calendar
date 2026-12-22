# frozen_string_literal: true

module NepaliCalendar
  # An immutable Bikram Sambat date, modelled on ::Date.
  class BsDate
    include Comparable
    include Formatting

    MONTHNAMES = [nil, 'Baisakh', 'Jestha', 'Ashad', 'Shrawan', 'Bhadra', 'Ashwin',
                  'Kartik', 'Mangshir', 'Poush', 'Magh', 'Falgun', 'Chaitra'].freeze
    ABBR_MONTHNAMES = [nil, 'Bai', 'Jes', 'Asa', 'Shr', 'Bha', 'Asw',
                       'Kar', 'Man', 'Pou', 'Mag', 'Fal', 'Cha'].freeze
    DAYNAMES = %w[Aaitabar Sombar Mangalbar Budhabar Bihibar Sukrabar Sanibar].freeze
    ABBR_DAYNAMES = %w[Aai Som Man Bud Bih Suk San].freeze

    NEPALI_MONTHNAMES = [nil, 'बैशाख', 'जेठ', 'असार', 'साउन', 'भदौ', 'असोज',
                         'कात्तिक', 'मंसिर', 'पुस', 'माघ', 'फागुन', 'चैत'].freeze
    NEPALI_DAYNAMES = %w[आइतबार सोमबार मंगलबार बुधबार बिहीबार शुक्रबार शनिबार].freeze
    NEPALI_ABBR_DAYNAMES = %w[आइत सोम मंगल बुध बिही शुक्र शनि].freeze
    NEPALI_DIGITS = '०-९'

    FORMAT = /\A\s*(\d{4})[-\/.](\d{1,2})[-\/.](\d{1,2})\s*\z/
    DIRECTIVE = /%(-)?([YymdejBbAaF%])/
    DURATION_UNITS = [:years, :months, :weeks, :days].freeze

    attr_reader :year, :month, :day, :julian_day

    # Ruby's Date calls it jd.
    alias jd julian_day

    class << self
      def julian_day(julian_day)
        new(*Table.civil(julian_day))
      end
      alias jd julian_day

      def today
        julian_day(::Date.today.jd)
      end

      def current
        julian_day((::Date.respond_to?(:current) ? ::Date.current : ::Date.today).jd)
      end

      def parse(string)
        match = match_format(string) or raise InvalidDate, "invalid BS date: #{string.inspect}"
        new(match[1].to_i, match[2].to_i, match[3].to_i)
      end

      def valid_date?(year, month, day)
        return false unless Integer === year && Integer === month && Integer === day

        length = Table.days_in_month(year, month)
        !length.nil? && (day.between?(1, length) || day.between?(-length, -1))
      end

      private

      # A badly encoded string cannot be matched at all, which makes it as unreadable as any other.
      def match_format(string)
        FORMAT.match(string.to_s)
      rescue ArgumentError, EncodingError
        nil
      end
    end

    # Kept as one method: each guard raises its own error, in this order.
    # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
    def initialize(year, month, day)
      unless Integer === year && Integer === month && Integer === day
        raise InvalidDate, "invalid BS date: #{[year, month, day].inspect}"
      end
      raise OutOfRange, "BS #{year} is outside #{Table::FIRST_YEAR}..#{Table::LAST_YEAR}" unless Table.year?(year)

      length = Table.days_in_month(year, month)
      day += length + 1 if length && day.negative?
      raise InvalidDate, "invalid BS date: #{year}-#{month}-#{day}" unless length && day.between?(1, length)

      @year = year
      @month = month
      @day = day
      @julian_day = Table.julian_day(year, month, day)
      freeze
    end
    # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity

    def to_date
      ::Date.jd(julian_day)
    end

    def to_bs
      self
    end

    def wday
      (julian_day + 1) % 7
    end

    def yday
      julian_day - Table.julian_day(year, 1, 1) + 1
    end

    def days_in_month
      Table.days_in_month(year, month)
    end

    def month_name(locale = :en)
      (locale == :ne ? NEPALI_MONTHNAMES : MONTHNAMES)[month]
    end

    def day_name(locale = :en)
      (locale == :ne ? NEPALI_DAYNAMES : DAYNAMES)[wday]
    end

    # Takes a number of days or an Active Support duration.
    def +(other)
      other.respond_to?(:parts) ? advance(other.parts, 1) : self.class.julian_day(julian_day + other)
    end

    def -(other)
      return julian_day - other.julian_day if other.is_a?(BsDate)

      other.respond_to?(:parts) ? advance(other.parts, -1) : self + -other
    end

    def >>(other)
      year, month = ((self.year * 12) + self.month - 1 + other).divmod(12)
      month += 1
      length = Table.days_in_month(year, month) or
        raise OutOfRange, "BS #{year} is outside #{Table::FIRST_YEAR}..#{Table::LAST_YEAR}"
      self.class.new(year, month, [day, length].min)
    end

    def <<(other)
      self >> -other
    end

    def succ
      self + 1
    end
    alias next succ

    def next_day(days = 1)
      self + days
    end

    def prev_day(days = 1)
      self - days
    end

    def next_month(months = 1)
      self >> months
    end

    def prev_month(months = 1)
      self << months
    end

    def next_year(years = 1)
      self >> (years * 12)
    end

    def prev_year(years = 1)
      self << (years * 12)
    end

    def beginning_of_week
      self - wday
    end

    def end_of_week
      self + (6 - wday)
    end

    def beginning_of_month
      self.class.new(year, month, 1)
    end

    def end_of_month
      self.class.new(year, month, -1)
    end

    def beginning_of_year
      self.class.new(year, 1, 1)
    end

    def end_of_year
      self.class.new(year, 12, -1)
    end

    def fiscal_year
      FiscalYear.for(self)
    end

    def <=>(other)
      julian_day <=> other.julian_day if other.is_a?(BsDate)
    end

    def eql?(other)
      other.instance_of?(self.class) && julian_day == other.julian_day
    end

    def hash
      [self.class, julian_day].hash
    end

    def to_s
      format('%<year>04d-%<month>02d-%<day>02d', year: year, month: month, day: day)
    end
    alias iso8601 to_s

    def inspect
      "#<#{self.class.name} #{self}>"
    end

    def as_json(*)
      to_s
    end

    def deconstruct_keys(_keys)
      { year: year, month: month, day: day, wday: wday }
    end

    private

    # Takes the parts of an Active Support duration: years and months first, then weeks and days.
    def advance(parts, sign)
      units = date_units(parts)
      months = (units[:years] * 12) + units[:months]
      days = (units[:weeks] * 7) + units[:days]
      (self >> (sign * months)) + (sign * days)
    end

    def date_units(parts)
      units = parts.each_with_object(Hash.new(0)) { |(unit, count), totals| totals[unit] += count }
      return units if units.all? { |unit, count| DURATION_UNITS.include?(unit) ? count.is_a?(Integer) : count.zero? }

      raise ArgumentError, "a BS date moves by whole years, months, weeks and days, not #{parts.to_h}"
    end
  end
end

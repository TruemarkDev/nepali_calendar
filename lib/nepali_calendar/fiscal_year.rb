# frozen_string_literal: true

module NepaliCalendar
  # A Nepali fiscal year, running from 1 Shrawan to the end of Ashad.
  class FiscalYear
    include Comparable

    FIRST_MONTH = 4

    attr_reader :start_year

    class << self
      def for(date)
        date = date.to_bs
        new(date.month >= FIRST_MONTH ? date.year : date.year - 1)
      end

      def current
        self.for(BsDate.current)
      end

      def current_fiscal_year
        self.for(BsDate.today)
      end

      def fiscal_year_for_bs_date(year, month, day)
        self.for(BsDate.new(year.to_i, month.to_i, day.to_i))
      end

      def fiscal_year_in_bs_for_ad_date(date)
        self.for(date)
      end

      def fiscal_years_list_in_ad(start_date)
        (self.for(start_date)..current_fiscal_year.succ).map(&:period)
      end
    end

    def initialize(start_year, _end_year = nil)
      start_year = Integer(start_year.to_s, 10)
      @start_year = start_year < 100 ? start_year + 2000 : start_year
      freeze
    end

    def end_year
      start_year + 1
    end

    def beginning_of_year
      BsDate.new(start_year, FIRST_MONTH, 1)
    end

    def end_of_year
      BsDate.new(end_year, FIRST_MONTH - 1, -1)
    end

    def dates
      beginning_of_year..end_of_year
    end

    def to_date_range
      beginning_of_year.to_date..end_of_year.to_date
    end

    def days
      end_of_year - beginning_of_year + 1
    end

    def include?(date)
      self.class.for(date) == self
    rescue OutOfRange
      false
    end
    alias cover? include?

    def period
      FiscalYearPeriod.new(start_date: beginning_of_year.to_date, end_date: end_of_year.to_date, name: name)
    end

    def succ
      self.class.new(start_year + 1)
    end
    alias next succ

    def pred
      self.class.new(start_year - 1)
    end
    alias prev pred

    def current?
      self == self.class.current_fiscal_year
    end
    alias is_current_fiscal_year? current?

    def <=>(other)
      start_year <=> other.start_year if other.is_a?(FiscalYear)
    end

    def eql?(other)
      other.instance_of?(self.class) && start_year == other.start_year
    end

    def hash
      [self.class, start_year].hash
    end

    def name
      format('%<start>d/%<finish>02d', start: start_year, finish: end_year % 100)
    end

    def to_s
      format('%<start>02d%<finish>02d', start: start_year % 100, finish: end_year % 100)
    end

    def inspect
      "#<#{self.class.name} #{name}>"
    end
  end
end

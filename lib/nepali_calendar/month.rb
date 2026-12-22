# frozen_string_literal: true

module NepaliCalendar
  # One month of the BS calendar.
  class Month
    include Comparable

    attr_reader :year, :month

    class << self
      def for(date)
        date = date.to_bs
        new(date.year, date.month)
      end

      def current
        self.for(BsDate.current)
      end
    end

    def initialize(year, month)
      @first_day = BsDate.new(year, month, 1)
      @year = year
      @month = month
      freeze
    end

    attr_reader :first_day

    def last_day
      first_day.end_of_month
    end

    def length
      first_day.days_in_month
    end

    def name(locale = :en)
      first_day.month_name(locale)
    end

    def dates
      first_day..last_day
    end

    def to_date_range
      first_day.to_date..last_day.to_date
    end

    def weeks
      from = first_day.jd - first_day.wday
      upto = last_day.jd + 6 - last_day.wday
      (from..upto).map { |jd| BsDate.jd(jd) if Table.jd?(jd) }.each_slice(7).to_a
    end

    def first?
      first_day.jd == Table::FIRST_JD
    end

    def last?
      last_day.jd == Table::LAST_JD
    end

    def include?(date)
      date = date.to_bs
      date.year == year && date.month == month
    rescue OutOfRange
      false
    end
    alias cover? include?

    def +(other)
      self.class.for(first_day >> other)
    end

    def -(other)
      self + -other
    end

    def succ
      self + 1
    end
    alias next succ

    def pred
      self - 1
    end
    alias prev pred

    def <=>(other)
      first_day <=> other.first_day if other.is_a?(Month)
    end

    def eql?(other)
      other.instance_of?(self.class) && first_day.eql?(other.first_day)
    end

    def hash
      [self.class, year, month].hash
    end

    def to_s
      format('%<year>04d-%<month>02d', year: year, month: month)
    end

    def inspect
      "#<#{self.class.name} #{self}>"
    end
  end
end

# frozen_string_literal: true

module NepaliCalendar
  BS = MONTH_LENGTHS.transform_values { |lengths| [0, *lengths].freeze }.freeze

  # Base of the 1.x API, kept for existing callers.
  class Calendar
    InvalidADDateException = InvalidDate
    InvalidBSDateException = InvalidDate
    NilDateFieldsException = InvalidDate

    class << self
      def integers(*fields)
        fields = fields.map(&:to_i)
        raise InvalidDate, "Date fields can't be empty!" if fields.none?(&:positive?)

        fields
      end
    end

    def initialize(_view_context = nil, options = {})
      @date = options[:date] || build(*Calendar.integers(options[:year], options[:month], options[:day]))
    end

    def year
      @date.year
    end

    def month
      @date.month
    end

    def day
      @date.day
    end

    def to_date
      @date.to_date
    end

    def to_bs
      @date.to_bs
    end

    def ==(other)
      other.instance_of?(self.class) && to_date == other.to_date
    end

    def eql?(other)
      self == other
    end

    def hash
      [self.class, to_date].hash
    end

    # String keys, as Active Support gave the 1.x objects.
    def as_json(*)
      {
        'year' => year,
        'month' => month,
        'day' => day,
        'wday' => wday,
        'month_name' => month_name,
        'wday_name' => wday_name,
      }
    end

    def to_s
      "#{wday_name}, #{day} #{month_name}, #{year}"
    end
    alias inspect to_s
    alias readable_inspect to_s
  end

  # A BS date as the 1.x API presents it.
  class BsCalendar < Calendar
    MONTHNAMES = ['nil', *BsDate::MONTHNAMES.compact].freeze
    DAYNAMES = ['nil', *BsDate::DAYNAMES].freeze

    class << self
      def ad_to_bs(year, month, day)
        year, month, day = integers(year, month, day)
        raise InvalidDate, 'Invalid AD Date!' unless ::Date.valid_date?(year, month, day)

        new(nil, date: ::Date.new(year, month, day).to_bs)
      rescue OutOfRange
        nil
      end

      def today
        new(nil, date: BsDate.today)
      end
    end

    def wday
      @date.wday + 1
    end

    def month_name
      @date.month_name
    end

    def wday_name
      @date.day_name
    end

    %i[beginning_of_week end_of_week beginning_of_month end_of_month].each do |name|
      define_method(name) { self.class.new(nil, date: @date.public_send(name)) }
    end

    private

    def build(year, month, day)
      BsDate.new(year, month, day)
    end
  end

  # An AD date as the 1.x API presents it.
  class AdCalendar < Calendar
    class << self
      def bs_to_ad(year, month, day)
        year, month, day = integers(year, month, day)
        return unless Table.year?(year)
        raise InvalidDate, 'Invalid BS Date!' unless BsDate.valid_date?(year, month, day)

        new(nil, date: BsDate.new(year, month, day).to_date)
      end

      def today
        new(nil, date: ::Date.today)
      end
    end

    def wday
      @date.wday
    end

    def month_name
      ::Date::MONTHNAMES[month]
    end

    def wday_name
      ::Date::DAYNAMES[wday]
    end

    def beginning_of_week
      @date - ((wday - 1) % 7)
    end

    def end_of_week
      beginning_of_week + 6
    end

    def beginning_of_month
      ::Date.new(year, month, 1)
    end

    def end_of_month
      ::Date.new(year, month, -1)
    end

    private

    def build(year, month, day)
      raise InvalidDate, 'Invalid AD Date!' unless ::Date.valid_date?(year, month, day)

      ::Date.new(year, month, day)
    end
  end
end

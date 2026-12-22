# frozen_string_literal: true

RSpec.describe NepaliCalendar::BsDate do
  subject(:date) { described_class.new(2082, 9, 7) }

  describe '.new' do
    it 'reads year, month and day' do
      expect([date.year, date.month, date.day]).to eq([2082, 9, 7])
    end

    it 'counts a negative day from the end of the month' do
      expect(described_class.new(2082, 3, -1).day).to eq(32)
      expect(described_class.new(2082, 3, -32).day).to eq(1)
    end

    it 'refuses a day the month does not have' do
      expect { described_class.new(2072, 10, 30) }.to raise_error(NepaliCalendar::InvalidDate, /2072-10-30/)
      expect { described_class.new(2082, 13, 1) }.to raise_error(NepaliCalendar::InvalidDate)
      expect { described_class.new(2082, 0, 1) }.to raise_error(NepaliCalendar::InvalidDate)
      expect { described_class.new(2082, 1, 0) }.to raise_error(NepaliCalendar::InvalidDate)
      expect { described_class.new(2082, 3, -33) }.to raise_error(NepaliCalendar::InvalidDate)
    end

    it 'refuses anything that is not an integer' do
      expect { described_class.new('2082', 9, 7) }.to raise_error(NepaliCalendar::InvalidDate)
      expect { described_class.new(2082, nil, 7) }.to raise_error(NepaliCalendar::InvalidDate)
    end

    it 'raises errors that a rescue of Date::Error or ArgumentError catches' do
      expect(NepaliCalendar::InvalidDate.ancestors).to include(NepaliCalendar::Error, Date::Error, ArgumentError)
      expect(NepaliCalendar::OutOfRange.ancestors).to include(NepaliCalendar::Error, Date::Error)
    end

    it 'is frozen' do
      expect(date).to be_frozen
    end
  end

  describe 'the Julian day number' do
    it 'reads and builds from it, as jd too, the name Ruby gives it' do
      expect([date.julian_day, date.jd]).to all(eq(date.to_date.jd))
      expect(described_class.julian_day(date.julian_day)).to eq(date)
      expect(described_class.jd(date.julian_day)).to eq(date)
    end
  end

  describe '.valid_date?' do
    it 'answers without raising' do
      expect(described_class.valid_date?(2082, 3, 32)).to be(true)
      expect(described_class.valid_date?(2082, 3, -1)).to be(true)
      expect(described_class.valid_date?(2082, 4, 32)).to be(false)
      expect(described_class.valid_date?(2082, 13, 1)).to be(false)
      expect(described_class.valid_date?(2091, 1, 1)).to be(false)
      expect(described_class.valid_date?('2082', 1, 1)).to be(false)
    end
  end

  describe '.parse' do
    it 'reads the common written forms' do
      expect(described_class.parse('2082-09-07')).to eq(date)
      expect(described_class.parse('2082/9/7')).to eq(date)
      expect(described_class.parse(' 2082.09.07 ')).to eq(date)
    end

    it 'refuses anything else' do
      ['', nil, '82-09-07', '2082-09', 'Poush 7', '2082-09-07T10:00', '2082-10-31'].each do |input|
        expect { described_class.parse(input) }.to raise_error(NepaliCalendar::InvalidDate)
      end
    end
  end

  describe '.today and .current' do
    it 'follows Date.today' do
      allow(Date).to receive(:today).and_return(Date.new(2025, 12, 22))
      expect(described_class.today).to eq(date)
      expect(described_class.current).to eq(date)
    end

    it 'follows Date.current when Active Support provides it' do
      allow(Date).to receive(:today).and_return(Date.new(2025, 12, 22))
      Date.define_singleton_method(:current) { Date.new(2025, 12, 23) }
      expect(described_class.current).to eq(date + 1)
      expect(described_class.today).to eq(date)
    ensure
      Date.singleton_class.send(:remove_method, :current)
    end
  end

  describe 'reading' do
    it 'knows the weekday the way Date does, Sunday being 0' do
      expect(date.to_date).to eq(Date.new(2025, 12, 22))
      expect(date.wday).to eq(1)
      expect(date.day_name).to eq('Sombar')
    end

    it 'knows its month' do
      expect(date.month_name).to eq('Poush')
      expect(date.days_in_month).to eq(30)
    end

    it 'counts the day of the year' do
      expect(described_class.new(2082, 1, 1).yday).to eq(1)
      expect(described_class.new(2082, 12, -1).yday).to eq(NepaliCalendar::MONTH_LENGTHS[2082].sum)
    end

    it 'names months and days in Nepali' do
      expect(date.month_name(:ne)).to eq('पुस')
      expect(date.day_name(:ne)).to eq('सोमबार')
    end

    it 'supports pattern matching' do
      matched = case date
                in { year: 2082, month: 9, day: } then day
                end
      expect(matched).to eq(7)
    end
  end

  describe 'arithmetic' do
    it 'adds and subtracts days across months and years' do
      expect(date + 30).to eq(described_class.new(2082, 10, 7))
      expect(date - 7).to eq(described_class.new(2082, 8, 29))
      expect(described_class.new(2082, 12, -1) + 1).to eq(described_class.new(2083, 1, 1))
      expect(described_class.new(2083, 1, 1) - 1).to eq(described_class.new(2082, 12, 30))
    end

    it 'counts the days between two dates' do
      expect(described_class.new(2083, 1, 1) - described_class.new(2082, 1, 1)).to eq(365)
    end

    it 'moves by months and keeps the day when the month has it' do
      expect(date >> 1).to eq(described_class.new(2082, 10, 7))
      expect(date << 9).to eq(described_class.new(2081, 12, 7))
      expect(date.next_month(4)).to eq(described_class.new(2083, 1, 7))
      expect(date.prev_month).to eq(described_class.new(2082, 8, 7))
    end

    it 'falls back to the last day when the target month is shorter' do
      expect(described_class.new(2082, 3, 32) >> 1).to eq(described_class.new(2082, 4, 31))
      expect(described_class.new(2082, 3, 32).next_year).to eq(described_class.new(2083, 3, 32))
      expect(described_class.new(2082, 3, 32).prev_year).to eq(described_class.new(2081, 3, 31))
    end

    it 'steps by day' do
      expect(date.succ).to eq(date + 1)
      expect(date.next_day(2)).to eq(date + 2)
      expect(date.prev_day).to eq(date - 1)
    end

    it 'raises OutOfRange when it leaves the table' do
      expect { described_class.new(2090, 12, 30) + 1 }.to raise_error(NepaliCalendar::OutOfRange)
      expect { described_class.new(2000, 1, 1) - 1 }.to raise_error(NepaliCalendar::OutOfRange)
      expect { described_class.new(2090, 12, 1) >> 1 }.to raise_error(NepaliCalendar::OutOfRange)
      expect { described_class.new(2000, 1, 1) << 1 }.to raise_error(NepaliCalendar::OutOfRange)
    end
  end

  describe 'boundaries' do
    it 'finds the ends of the month and the year' do
      expect(date.beginning_of_month).to eq(described_class.new(2082, 9, 1))
      expect(date.end_of_month).to eq(described_class.new(2082, 9, 30))
      expect(date.beginning_of_year).to eq(described_class.new(2082, 1, 1))
      expect(date.end_of_year).to eq(described_class.new(2082, 12, 30))
    end

    it 'runs the week from Aaitabar to Sanibar' do
      expect(date.beginning_of_week.to_date).to eq(Date.new(2025, 12, 21))
      expect(date.end_of_week.to_date).to eq(Date.new(2025, 12, 27))
      expect(date.beginning_of_week.beginning_of_week).to eq(date.beginning_of_week)
      expect(date.end_of_week.end_of_week).to eq(date.end_of_week)
    end

    it 'knows its fiscal year' do
      expect(date.fiscal_year).to eq(NepaliCalendar::FiscalYear.new(2082))
    end
  end

  describe 'comparison' do
    it 'orders by day' do
      expect(date).to be < described_class.new(2082, 9, 8)
      expect(date).to be > described_class.new(2081, 12, 30)
      expect(date).to be_between(date.beginning_of_month, date.end_of_month)
    end

    it 'is not equal to the Date of the same day' do
      expect(date == date.to_date).to be(false)
      expect(date <=> date.to_date).to be_nil
    end

    it 'works as a hash key' do
      expect({ date => :found }[described_class.new(2082, 9, 7)]).to eq(:found)
    end

    it 'works in a range' do
      range = date.beginning_of_month..date.end_of_month
      expect(range.count).to eq(30)
      expect(range).to cover(date)
      expect(range.map(&:day)).to eq((1..30).to_a)
    end
  end

  describe 'formatting' do
    it 'prints as an ISO-style date' do
      expect(date.to_s).to eq('2082-09-07')
      expect(date.iso8601).to eq('2082-09-07')
      expect(date.as_json).to eq('2082-09-07')
      expect(date.inspect).to eq('#<NepaliCalendar::BsDate 2082-09-07>')
      expect("#{date}").to eq('2082-09-07')
    end

    {
      '%Y-%m-%d' => '2082-09-07',
      '%F' => '2082-09-07',
      '%-d %B %Y' => '7 Poush 2082',
      '%e %B %Y' => ' 7 Poush 2082',
      '%A, %d %b %y' => 'Sombar, 07 Pou 82',
      '%a %-m/%-d' => 'Som 9/7',
      '%j' => '253',
      '100%% %Y' => '100% 2082',
      '%Y %H:%M' => '2082 %H:%M'
    }.each do |format, expected|
      it "formats #{format.inspect}" do
        expect(date.strftime(format)).to eq(expected)
      end
    end

    it 'defaults to the ISO-style date' do
      expect(date.strftime).to eq('2082-09-07')
    end

    it 'formats in Nepali with Devanagari digits' do
      expect(date.strftime('%A, %-d %B %Y', locale: :ne)).to eq('सोमबार, ७ पुस २०८२')
      expect(date.strftime('%F', locale: :ne)).to eq('२०८२-०९-०७')
      expect(date.strftime('%a %b', locale: :ne)).to eq('सोम पुस')
    end

    it 'gives every month a distinct abbreviation' do
      expect(described_class::ABBR_MONTHNAMES.compact.uniq.size).to eq(12)
    end
  end

  describe 'arithmetic with a duration' do
    # Stands in for ActiveSupport::Duration, which the gem only knows by its parts.
    let(:duration) { Struct.new(:parts) }

    it 'moves by months, then days' do
      expect(date + duration.new({ months: 1, days: 3 })).to eq(described_class.new(2082, 10, 10))
      expect(date - duration.new({ months: 1, days: 3 })).to eq(described_class.new(2082, 8, 4))
    end

    it 'moves by years and weeks' do
      expect(date + duration.new({ years: 1, weeks: 2 })).to eq(described_class.new(2083, 9, 21))
      expect(date - duration.new({ years: 1, weeks: 1 })).to eq(described_class.new(2081, 9, 7) - 7)
    end

    it 'reads parts given as pairs' do
      expect(date + duration.new([[:days, 1], [:days, 2]])).to eq(date + 3)
    end

    it 'refuses parts of a day and fractions' do
      [{ hours: 1 }, { minutes: 1 }, { seconds: 1 }, { days: 1.5 }].each do |parts|
        expect { date + duration.new(parts) }.to raise_error(ArgumentError, /whole years/)
        expect { date - duration.new(parts) }.to raise_error(ArgumentError, /whole years/)
      end
    end
  end

  describe '.parse with a badly encoded string' do
    it 'raises InvalidDate' do
      ["\xff2082-01-01", '2082-01-01'.encode(Encoding::UTF_16LE)].each do |input|
        expect { described_class.parse(input) }.to raise_error(NepaliCalendar::InvalidDate)
      end
    end
  end

  it 'writes only the output of directives in Devanagari' do
    expect(date.strftime('Q1 %d', locale: :ne)).to eq('Q1 ०७')
    expect(date.strftime('2 %-d/%Y %% 3', locale: :ne)).to eq('2 ७/२०८२ % 3')
  end
end

# frozen_string_literal: true

RSpec.describe 'the 1.x API' do
  describe NepaliCalendar::BsCalendar do
    subject(:bs_date) { described_class.ad_to_bs('2015', '09', '09') }

    it 'converts an AD date given as strings or integers' do
      expect([bs_date.year, bs_date.month, bs_date.day]).to eq([2072, 5, 23])
      expect(described_class.ad_to_bs(2015, 9, 9)).to eq(bs_date)
    end

    it 'numbers the weekday from 1 for Aaitabar to 7 for Sanibar' do
      expect(bs_date.wday).to eq(4)
      expect(bs_date.wday_name).to eq('Budhabar')
      expect(described_class.ad_to_bs(2015, 9, 12).wday).to eq(7)
      expect(described_class.ad_to_bs(2015, 9, 13).wday).to eq(1)
    end

    it 'prints the way it always has' do
      expect(bs_date.month_name).to eq('Bhadra')
      expect(bs_date.to_s).to eq('Budhabar, 23 Bhadra, 2072')
      expect(bs_date.inspect).to eq('Budhabar, 23 Bhadra, 2072')
    end

    it 'raises on an AD date that does not exist' do
      expect { described_class.ad_to_bs('2072', '2', '30') }
        .to raise_error(NepaliCalendar::Calendar::InvalidADDateException, 'Invalid AD Date!')
    end

    it 'raises on empty fields' do
      expect { described_class.ad_to_bs('', '', '') }
        .to raise_error(NepaliCalendar::Calendar::NilDateFieldsException, "Date fields can't be empty!")
    end

    it 'returns nil outside the table' do
      expect(described_class.ad_to_bs(1943, 4, 13)).to be_nil
      expect(described_class.ad_to_bs(2034, 4, 14)).to be_nil
    end

    it 'returns today' do
      allow(Date).to receive(:today).and_return(Date.new(2015, 9, 9))
      expect(described_class.today).to eq(bs_date)
    end

    it 'finds the ends of the week' do
      expect(described_class.ad_to_bs(2015, 9, 20).beginning_of_week.to_s).to eq('Aaitabar, 3 Ashwin, 2072')
      expect(described_class.ad_to_bs(2015, 9, 19).beginning_of_week.to_s).to eq('Aaitabar, 27 Bhadra, 2072')
      expect(described_class.ad_to_bs(2015, 10, 2).beginning_of_week.to_s).to eq('Aaitabar, 10 Ashwin, 2072')
      expect(described_class.ad_to_bs(2015, 4, 15).beginning_of_week.to_s).to eq('Aaitabar, 29 Chaitra, 2071')
      expect(described_class.ad_to_bs(2015, 9, 20).end_of_week.to_s).to eq('Sanibar, 9 Ashwin, 2072')
      expect(described_class.ad_to_bs(2015, 9, 19).end_of_week.to_s).to eq('Sanibar, 2 Ashwin, 2072')
      expect(described_class.ad_to_bs(2015, 9, 28).end_of_week.to_s).to eq('Sanibar, 16 Ashwin, 2072')
    end

    it 'finds the ends of the month and stays a BsCalendar' do
      expect(described_class.ad_to_bs(2015, 10, 30).beginning_of_month.to_s).to eq('Aaitabar, 1 Kartik, 2072')
      expect(described_class.ad_to_bs(2015, 10, 20).end_of_month.to_s).to eq('Sombar, 30 Kartik, 2072')
      expect(described_class.ad_to_bs(2015, 10, 20).end_of_month).to be_a(described_class)
    end

    it 'builds from a view context and fields, ignoring the weekday it is handed' do
      calendar = described_class.new(nil, year: 2082, month: 3, day: 1, wday: 1)
      expect(calendar.end_of_month.day).to eq(32)
      expect(calendar.wday).to eq(1)
      expect(described_class.new(nil, { year: '2082', month: '9', day: '7' }).wday).to eq(2)
    end

    it 'raises when it is built from a date that does not exist' do
      expect { described_class.new(nil, year: 2072, month: 10, day: 30) }.to raise_error(NepaliCalendar::InvalidDate)
    end

    it 'keeps the month and day name lists with their placeholder' do
      expect(described_class::MONTHNAMES.first).to eq('nil')
      expect(described_class::MONTHNAMES.count { |name| !(name == 'nil') }).to eq(12)
      expect(described_class::DAYNAMES).to eq(%w[nil Aaitabar Sombar Mangalbar Budhabar Bihibar Sukrabar Sanibar])
    end

    it 'hands over the new objects' do
      expect(bs_date.to_bs).to eq(NepaliCalendar::BsDate.new(2072, 5, 23))
      expect(bs_date.to_date).to eq(Date.new(2015, 9, 9))
    end
  end

  describe NepaliCalendar::AdCalendar do
    subject(:ad_date) { described_class.bs_to_ad('2072', '04', '01') }

    it 'converts a BS date given as strings or integers' do
      expect([ad_date.year, ad_date.month, ad_date.day]).to eq([2015, 7, 17])
      expect(described_class.bs_to_ad(2072, 4, 1)).to eq(ad_date)
    end

    it 'numbers the weekday the way Date does' do
      expect(ad_date.wday).to eq(5)
      expect(ad_date.wday_name).to eq('Friday')
      expect(ad_date.month_name).to eq('July')
      expect(ad_date.to_s).to eq('Friday, 17 July, 2015')
    end

    it 'raises on a BS date that does not exist' do
      expect { described_class.bs_to_ad('2072', '10', '30') }
        .to raise_error(NepaliCalendar::Calendar::InvalidBSDateException, 'Invalid BS Date!')
    end

    it 'raises on empty fields' do
      expect { described_class.bs_to_ad('', '', '') }
        .to raise_error(NepaliCalendar::Calendar::NilDateFieldsException)
    end

    it 'raises errors that the usual rescues catch' do
      expect { described_class.bs_to_ad(2072, 10, 30) }.to raise_error(Date::Error)
      expect { described_class.bs_to_ad(2072, 10, 30) }.to raise_error(ArgumentError)
    end

    it 'returns nil outside the table' do
      expect(described_class.bs_to_ad(1999, 12, 30)).to be_nil
      expect(described_class.bs_to_ad(2091, 1, 1)).to be_nil
    end

    it 'converts the first month of the table' do
      first_day = described_class.bs_to_ad(2000, 1, 1)
      expect(first_day.to_date).to eq(Date.new(1943, 4, 14))
    end

    it 'returns today' do
      allow(Date).to receive(:today).and_return(Date.new(2015, 7, 17))
      expect(described_class.today).to eq(ad_date)
    end

    it 'finds the ends of the week, Monday to Sunday, as Dates' do
      expect(described_class.bs_to_ad(2076, 7, 15).beginning_of_week).to eq(Date.new(2019, 10, 28))
      expect(described_class.bs_to_ad(2076, 9, 19).beginning_of_week).to eq(Date.new(2019, 12, 30))
      expect(described_class.bs_to_ad(2076, 10, 2).beginning_of_week).to eq(Date.new(2020, 1, 13))
      expect(described_class.bs_to_ad(2076, 4, 15).beginning_of_week).to eq(Date.new(2019, 7, 29))
      expect(described_class.bs_to_ad(2076, 7, 15).end_of_week).to eq(Date.new(2019, 11, 3))
      expect(described_class.bs_to_ad(2076, 9, 19).end_of_week).to eq(Date.new(2020, 1, 5))
      expect(described_class.bs_to_ad(2076, 10, 2).end_of_week).to eq(Date.new(2020, 1, 19))
    end

    it 'finds the ends of the month as Dates' do
      expect(described_class.bs_to_ad(2076, 7, 15).beginning_of_month).to eq(Date.new(2019, 11, 1))
      expect(described_class.bs_to_ad(2076, 7, 15).end_of_month).to eq(Date.new(2019, 11, 30))
    end

    it 'builds from fields' do
      expect(described_class.new(nil, { year: 2015, month: 7, day: 17 })).to eq(ad_date)
    end
  end

  describe 'dates that do not exist' do
    it 'raises InvalidDate from AdCalendar.new' do
      expect { NepaliCalendar::AdCalendar.new(nil, year: 2022, month: 2, day: 30) }
        .to raise_error(NepaliCalendar::InvalidDate, 'Invalid AD Date!')
    end

    it 'raises InvalidDate for month 0, month 13 and day 0' do
      [[2082, 0, 1], [2082, 13, 1], [2082, 1, 0]].each do |fields|
        expect { NepaliCalendar::AdCalendar.bs_to_ad(*fields) }.to raise_error(NepaliCalendar::InvalidDate)
      end
    end

    it 'raises InvalidDate from BsCalendar.new for a day the month lacks' do
      expect { NepaliCalendar::BsCalendar.new(nil, year: 2082, month: 4, day: 32) }
        .to raise_error(NepaliCalendar::InvalidDate)
    end
  end

  describe 'equality and JSON' do
    let(:bs_date) { NepaliCalendar::BsCalendar.ad_to_bs(2015, 9, 9) }
    let(:ad_date) { NepaliCalendar::AdCalendar.bs_to_ad(2072, 4, 1) }

    it 'treats equal objects as one hash key' do
      [bs_date, ad_date].each do |date|
        twin = date.class.new(nil, year: date.year, month: date.month, day: date.day)
        expect(twin).to eql(date)
        expect([date, twin].uniq).to eq([date])
        expect({ date => :found }[twin]).to eq(:found)
      end
    end

    it 'keeps a BsCalendar and an AdCalendar of one day apart' do
      expect([ad_date, NepaliCalendar::BsCalendar.ad_to_bs(2015, 7, 17)].uniq.size).to eq(2)
    end

    it 'gives a BS date as separate fields' do
      expect(bs_date.as_json).to eq(
        { 'year' => 2072, 'month' => 5, 'day' => 23, 'wday' => 4, 'month_name' => 'Bhadra', 'wday_name' => 'Budhabar' },
      )
    end

    it 'gives an AD date as separate fields' do
      expect(ad_date.as_json).to eq(
        { 'year' => 2015, 'month' => 7, 'day' => 17, 'wday' => 5, 'month_name' => 'July', 'wday_name' => 'Friday' },
      )
    end
  end

  it 'keeps the month length table under its old name' do
    expect(NepaliCalendar::BS[2082]).to eq([0, *NepaliCalendar::MONTH_LENGTHS[2082]])
  end
end

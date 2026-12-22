# frozen_string_literal: true

# FiscalYearPeriod, described at the foot of this file, is only ever produced by FiscalYear.
RSpec.describe NepaliCalendar::FiscalYear do # rubocop:disable RSpec/MultipleDescribes
  subject(:fiscal_year) { described_class.new(2078) }

  it 'runs from 1 Shrawan to the last day of Ashad' do
    expect(fiscal_year.beginning_of_year).to eq(NepaliCalendar::BsDate.new(2078, 4, 1))
    expect(fiscal_year.end_of_year).to eq(NepaliCalendar::BsDate.new(2079, 3, 32))
    expect(fiscal_year.to_date_range).to eq(Date.new(2021, 7, 16)..Date.new(2022, 7, 16))
    expect(fiscal_year.days).to eq(366)
    expect(fiscal_year.dates.count).to eq(366)
  end

  it 'has a written name and the short form' do
    expect(fiscal_year.name).to eq('2078/79')
    expect(fiscal_year.to_s).to eq('7879')
    expect(fiscal_year.inspect).to eq('#<NepaliCalendar::FiscalYear 2078/79>')
    expect(described_class.new(2099).name).to eq('2099/00')
  end

  it 'reads the two-digit and two-argument forms the old API took' do
    expect(described_class.new(78, 79)).to eq(fiscal_year)
    expect(described_class.new('78', '79')).to eq(fiscal_year)
    expect(described_class.new('08', '09')).to eq(described_class.new(2008))
    expect(fiscal_year.start_year).to eq(2078)
    expect(fiscal_year.end_year).to eq(2079)
  end

  it 'finds the fiscal year of a date on either side of 1 Shrawan' do
    expect(described_class.for(NepaliCalendar::BsDate.new(2077, 4, 1)).to_s).to eq('7778')
    expect(described_class.for(NepaliCalendar::BsDate.new(2077, 3, 29)).to_s).to eq('7677')
    expect(described_class.for(Date.new(2021, 3, 22)).to_s).to eq('7778')
    expect(described_class.for(Date.new(2022, 7, 16)).to_s).to eq('7879')
    expect(described_class.for(Date.new(2022, 7, 17)).to_s).to eq('7980')
  end

  it 'knows which dates it holds' do
    expect(fiscal_year).to include(Date.new(2021, 7, 16))
    expect(fiscal_year).to include(NepaliCalendar::BsDate.new(2079, 3, 32))
    expect(fiscal_year).not_to include(Date.new(2021, 7, 15))
  end

  it 'steps, orders and hashes' do
    expect(fiscal_year.succ.to_s).to eq('7980')
    expect(fiscal_year.next).to eq(fiscal_year.succ)
    expect(fiscal_year.pred.to_s).to eq('7778')
    expect(fiscal_year).to be < fiscal_year.succ
    expect((described_class.new(2077)..described_class.new(2079)).map(&:name)).to eq(%w[2077/78 2078/79 2079/80])
    expect({ fiscal_year => :found }[described_class.new(78, 79)]).to eq(:found)
  end

  it 'finds the current fiscal year' do
    allow(Date).to receive(:today).and_return(Date.new(2022, 5, 26))
    expect(described_class.current.to_s).to eq('7879')
    expect(described_class.current_fiscal_year.to_s).to eq('7879')
    expect(fiscal_year).to be_current
    expect(fiscal_year.is_current_fiscal_year?).to be(true)
    expect(fiscal_year.succ).not_to be_current
  end

  it 'answers the old class methods' do
    expect(described_class.fiscal_year_for_bs_date(2077, 4, 1).to_s).to eq('7778')
    expect(described_class.fiscal_year_for_bs_date('2077', '3', '29').to_s).to eq('7677')
    expect(described_class.fiscal_year_in_bs_for_ad_date(Date.new(2021, 3, 22)).to_s).to eq('7778')
  end

  it 'does not hold a date outside_date the table' do
    [Date.new(1900, 1, 1), Date.new(2100, 1, 1)].each do |outside_date|
      expect(fiscal_year.include?(outside_date)).to be(false)
      expect(fiscal_year.cover?(outside_date)).to be(false)
    end
  end

  it 'raises for the parts of a fiscal year that leave the table' do
    expect { described_class.new(2090).end_of_year }.to raise_error(NepaliCalendar::OutOfRange)
    expect { described_class.new(2090).period }.to raise_error(NepaliCalendar::OutOfRange)
    first_fiscal_year = described_class.for(NepaliCalendar::BsDate.new(2000, 1, 1))
    expect { first_fiscal_year.beginning_of_year }.to raise_error(NepaliCalendar::OutOfRange)
  end

  describe '.fiscal_years_list_in_ad' do
    before { allow(Date).to receive(:today).and_return(Date.new(2025, 12, 22)) }

    it 'lists every fiscal year from the one holding the date to the one after the current' do
      periods = described_class.fiscal_years_list_in_ad(Date.new(2020, 8, 1))

      expect(periods.map { |period| [period.name, period.start_date, period.end_date] }).to eq(
        [
          ['2077/78', Date.new(2020, 7, 16), Date.new(2021, 7, 15)],
          ['2078/79', Date.new(2021, 7, 16), Date.new(2022, 7, 16)],
          ['2079/80', Date.new(2022, 7, 17), Date.new(2023, 7, 16)],
          ['2080/81', Date.new(2023, 7, 17), Date.new(2024, 7, 15)],
          ['2081/82', Date.new(2024, 7, 16), Date.new(2025, 7, 16)],
          ['2082/83', Date.new(2025, 7, 17), Date.new(2026, 7, 16)],
          ['2083/84', Date.new(2026, 7, 17), Date.new(2027, 7, 16)]
        ]
      )
    end

    it 'leaves no gap and no overlap between neighbours' do
      periods = described_class.fiscal_years_list_in_ad(Date.new(2001, 1, 1))
      expect(periods.each_cons(2)).to all(satisfy { |earlier, later| later.start_date == earlier.end_date + 1 })
    end

    it 'is empty when the date is after next fiscal year' do
      expect(described_class.fiscal_years_list_in_ad(Date.new(2030, 1, 1))).to eq([])
    end
  end
end

RSpec.describe NepaliCalendar::FiscalYearPeriod do
  subject(:period) do
    described_class.new(start_date: Date.new(2022, 7, 17), end_date: Date.new(2023, 7, 16), name: '2079/80')
  end

  it 'keeps what it was given' do
    expect(period.start_date).to eq(Date.new(2022, 7, 17))
    expect(period.end_date).to eq(Date.new(2023, 7, 16))
    expect(period.name).to eq('2079/80')
  end

  it 'counts its days' do
    expect(period.days_in_year).to eq(365)
  end

  it 'knows whether today falls inside it' do
    allow(Date).to receive(:today).and_return(Date.new(2023, 7, 16))
    expect(period).to be_current
    expect(period.is_current?).to be(true)

    allow(Date).to receive(:today).and_return(Date.new(2023, 7, 17))
    expect(period).not_to be_current
  end
end

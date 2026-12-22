# frozen_string_literal: true

RSpec.describe NepaliCalendar::Month do
  subject(:month) { described_class.new(2082, 9) }

  it 'knows its name, length and ends' do
    expect(month.name).to eq('Poush')
    expect(month.name(:ne)).to eq('पुस')
    expect(month.length).to eq(30)
    expect(month.first_day).to eq(NepaliCalendar::BsDate.new(2082, 9, 1))
    expect(month.last_day).to eq(NepaliCalendar::BsDate.new(2082, 9, 30))
  end

  it 'gives its days in BS and in AD' do
    expect(month.dates.count).to eq(30)
    expect(month.to_date_range).to eq(Date.new(2025, 12, 16)..Date.new(2026, 1, 14))
  end

  it 'lays its days out in full weeks from Aaitabar' do
    weeks = month.weeks
    expect(weeks.map(&:size).uniq).to eq([7])
    expect(weeks.first.first.wday).to eq(0)
    expect(weeks.last.last.wday).to eq(6)
    expect(weeks.first).to include(month.first_day)
    expect(weeks.last).to include(month.last_day)
    expect(weeks.flatten.each_cons(2)).to all(satisfy { |earlier, later| later - earlier == 1 })
  end

  it 'leaves the days outside the table empty in its first and last month' do
    first_month = described_class.new(2000, 1)
    last_month = described_class.new(2090, 12)

    expect(first_month.weeks.first).to eq([nil, nil, nil, *first_month.dates.first(4)])
    expect(first_month.weeks.flatten.compact).to start_with(first_month.first_day)
    expect(last_month.weeks.flatten.compact.last).to eq(last_month.last_day)
    expect(last_month.weeks.map(&:size).uniq).to eq([7])
  end

  it 'knows whether it is the first or the last month of the table' do
    expect(described_class.new(2000, 1)).to be_first
    expect(described_class.new(2090, 12)).to be_last
    expect(month).not_to be_first
    expect(month).not_to be_last
  end

  it 'finds the month of a BS date, a Date or a Time' do
    expect(described_class.for(NepaliCalendar::BsDate.new(2082, 9, 7))).to eq(month)
    expect(described_class.for(Date.new(2025, 12, 22))).to eq(month)
    expect(described_class.for(Time.new(2025, 12, 22, 9))).to eq(month)
  end

  it 'finds the current month' do
    allow(Date).to receive(:today).and_return(Date.new(2025, 12, 22))
    expect(described_class.current).to eq(month)
  end

  it 'knows which dates it holds' do
    expect(month).to include(Date.new(2025, 12, 16))
    expect(month).to include(NepaliCalendar::BsDate.new(2082, 9, 30))
    expect(month).not_to include(Date.new(2025, 12, 15))
  end

  it 'moves across the year boundary' do
    expect(described_class.new(2082, 12).succ).to eq(described_class.new(2083, 1))
    expect(described_class.new(2083, 1).pred).to eq(described_class.new(2082, 12))
    expect(month + 4).to eq(described_class.new(2083, 1))
    expect(month - 9).to eq(described_class.new(2081, 12))
  end

  it 'orders, ranges and hashes' do
    expect(month).to be < month.succ
    expect((described_class.new(2082, 1)..described_class.new(2082, 12)).map(&:month)).to eq((1..12).to_a)
    expect({ month => :found }[described_class.new(2082, 9)]).to eq(:found)
  end

  it 'prints as year and month' do
    expect(month.to_s).to eq('2082-09')
    expect(month.inspect).to eq('#<NepaliCalendar::Month 2082-09>')
  end

  it 'refuses a month that does not exist' do
    expect { described_class.new(2082, 13) }.to raise_error(NepaliCalendar::InvalidDate)
    expect { described_class.new(2091, 1) }.to raise_error(NepaliCalendar::OutOfRange)
  end

  it 'does not hold a date outside the table' do
    [Date.new(1900, 1, 1), Date.new(2100, 1, 1)].each do |outside_date|
      expect(month.include?(outside_date)).to be(false)
      expect(month.cover?(outside_date)).to be(false)
    end
  end
end

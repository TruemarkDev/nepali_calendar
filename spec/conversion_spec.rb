# frozen_string_literal: true

RSpec.describe 'conversion between AD and BS' do
  let(:first_date) { Date.new(1943, 4, 14) }
  let(:last_date) { Date.new(2034, 4, 13) }

  # One walk over the whole table, so that each day is checked against the one before it.
  it 'round-trips every day of the table and never skips or repeats one' do # rubocop:disable RSpec/ExampleLength
    previous = nil
    (first_date..last_date).each do |ad_date|
      bs = ad_date.to_bs
      raise "#{ad_date} did not round-trip through #{bs}" unless bs.to_date == ad_date
      raise "#{bs} has the wrong weekday" unless bs.wday == ad_date.wday

      if previous
        expected = previous.day == previous.days_in_month ? 1 : previous.day + 1
        raise "#{bs} does not follow #{previous}" unless bs.day == expected
      end
      previous = bs
    end
    expect(previous).to eq(NepaliCalendar::BsDate.new(2090, 12, 30))
  end

  it 'gives every month the length the table says' do
    NepaliCalendar::MONTH_LENGTHS.each do |year, lengths|
      lengths.each.with_index(1) do |length, month|
        first_day = NepaliCalendar::BsDate.new(year, month, 1)
        expect(first_day.end_of_month - first_day + 1).to eq(length)
      end
    end
  end

  {
    [2000, 1, 1] => '1943-04-14',
    [2000, 9, 17] => '1944-01-01',
    [2072, 1, 1] => '2015-04-14',
    [2072, 4, 1] => '2015-07-17',
    [2072, 5, 23] => '2015-09-09',
    [2076, 7, 15] => '2019-11-01',
    [2077, 1, 1] => '2020-04-13',
    [2079, 1, 1] => '2022-04-14',
    [2080, 1, 1] => '2023-04-14',
    [2081, 1, 1] => '2024-04-13',
    [2082, 1, 1] => '2025-04-14',
    [2086, 1, 1] => '2029-04-14',
    [2090, 12, 30] => '2034-04-13'
  }.each do |(year, month, day), iso_date|
    it "maps BS #{year}-#{month}-#{day} to #{iso_date} and back" do
      bs = NepaliCalendar::BsDate.new(year, month, day)
      expect(bs.to_date).to eq(Date.iso8601(iso_date))
      expect(Date.iso8601(iso_date).to_bs).to eq(bs)
    end
  end

  # Falgun 2081 has 29 days and Chaitra 31. Read 2026-12-22 on
  # https://www.hamropatro.com/calendar/2081/12, https://www.saralpatro.com/2081 and
  # https://usemiti.com/month-dates/2081. Dated outside calendar sites: Chaitra 7 was 20 March 2025 (SEE routine,
  # https://www.collegesnepal.com/notice/see-exam-schedule-of-2081-published-by-national-examinations-board/) and
  # Chaitra 15 was 28 March 2025 (https://www.pardafas.com/2025/03/28/121064/).
  describe 'the end of BS 2081' do
    {
      [2081, 11, 1] => '2025-02-13',
      [2081, 11, 29] => '2025-03-13',
      [2081, 12, 1] => '2025-03-14',
      [2081, 12, 7] => '2025-03-20',
      [2081, 12, 15] => '2025-03-28',
      [2081, 12, 31] => '2025-04-13',
      [2082, 1, 1] => '2025-04-14',
    }.each do |(year, month, day), iso_date|
      it "maps BS #{year}-#{month}-#{day} to #{iso_date} and back" do
        bs = NepaliCalendar::BsDate.new(year, month, day)
        expect(bs.to_date).to eq(Date.iso8601(iso_date))
        expect(Date.iso8601(iso_date).to_bs).to eq(bs)
      end
    end

    it 'has no Falgun 30' do
      expect(NepaliCalendar::BsDate.valid_date?(2081, 11, 30)).to be(false)
      expect { NepaliCalendar::BsDate.new(2081, 11, 30) }.to raise_error(NepaliCalendar::InvalidDate)
    end
  end

  # The first day of each month as shown on nepalipatro.com.np, read 2026-12-22.
  {
    2083 => %w[2026-04-14 2026-05-15 2026-06-15 2026-07-17 2026-08-17 2026-09-17
               2026-10-18 2026-11-17 2026-12-16 2027-01-15 2027-02-13 2027-03-15],
    2084 => %w[2027-04-14 2027-05-15 2027-06-16 2027-07-17 2027-08-18 2027-09-18
               2027-10-18 2027-11-17 2027-12-17 2028-01-15 2028-02-13 2028-03-14],
    2085 => %w[2028-04-14 2028-05-14 2028-06-15 2028-07-16 2028-08-17 2028-09-17
               2028-10-17 2028-11-16 2028-12-16 2029-01-14 2029-02-13 2029-03-14]
  }.each do |year, first_days|
    it "starts every month of #{year} on the day Nepali Patro publishes" do
      first_days.each.with_index(1) do |iso_date, month|
        expect(NepaliCalendar::BsDate.new(year, month, 1).to_date).to eq(Date.iso8601(iso_date))
        expect(Date.iso8601(iso_date).to_bs).to eq(NepaliCalendar::BsDate.new(year, month, 1))
      end
    end
  end

  it 'raises OutOfRange on either side of the table' do
    expect { (first_date - 1).to_bs }.to raise_error(NepaliCalendar::OutOfRange)
    expect { (last_date + 1).to_bs }.to raise_error(NepaliCalendar::OutOfRange)
    expect { NepaliCalendar::BsDate.new(1999, 12, 30) }.to raise_error(NepaliCalendar::OutOfRange)
    expect { NepaliCalendar::BsDate.new(2091, 1, 1) }.to raise_error(NepaliCalendar::OutOfRange)
  end

  it 'converts a Time and a DateTime through their date' do
    expect(Time.new(2025, 12, 22, 23, 30).to_bs).to eq(NepaliCalendar::BsDate.new(2082, 9, 7))
    expect(DateTime.new(2025, 12, 22, 1, 0).to_bs).to eq(NepaliCalendar::BsDate.new(2082, 9, 7))
  end
end

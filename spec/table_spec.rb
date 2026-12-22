# frozen_string_literal: true

require 'digest'

RSpec.describe NepaliCalendar::Table do
  it 'covers every year from 2000 to 2090 without a gap' do
    expect(NepaliCalendar::MONTH_LENGTHS.keys).to eq((2000..2090).to_a)
  end

  it 'has twelve months of 29 to 32 days in every year' do
    NepaliCalendar::MONTH_LENGTHS.each_value do |lengths|
      expect(lengths.size).to eq(12)
      expect(lengths).to all(be_between(29, 32))
    end
  end

  it 'has 365 or 366 days in every year' do
    expect(NepaliCalendar::MONTH_LENGTHS.values.map(&:sum).uniq).to contain_exactly(365, 366)
  end

  it 'starts on 14 April 1943 and ends on 13 April 2034' do
    expect(Date.jd(described_class::FIRST_JULIAN_DAY)).to eq(Date.new(1943, 4, 14))
    expect(Date.jd(described_class::LAST_JULIAN_DAY)).to eq(Date.new(2034, 4, 13))
  end

  it 'is frozen all the way down' do
    expect(NepaliCalendar::MONTH_LENGTHS).to be_frozen
    expect(NepaliCalendar::MONTH_LENGTHS.values).to all(be_frozen)
    expect(described_class::MONTH_STARTS).to be_frozen
  end

  # At this digest the table differs from version 1.0.1 only in Falgun and Chaitra 2081 (see conversion_spec.rb for the
  # sources). A deliberate data correction updates the digest together with a spec citing its source.
  it 'has not changed in any month' do
    digest = Digest::SHA256.hexdigest(NepaliCalendar::MONTH_LENGTHS.to_a.inspect)
    expect(digest).to eq('dfbac9ff3fbfa131aebbf03864f5b98c7cb72100c3009621f2a70f0fae1a4f59')
  end
end

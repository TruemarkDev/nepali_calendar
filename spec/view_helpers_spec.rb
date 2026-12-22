# frozen_string_literal: true

require 'action_view'
require 'nepali_calendar/view_helpers'

RSpec.describe NepaliCalendar::ViewHelpers do
  let(:params) { {} }
  let(:view) do
    request_params = params
    views = File.expand_path('../app/views', __dir__)
    ActionView::Base.with_empty_template_cache.with_view_paths([views]).tap do |view|
      view.extend(described_class)
      view.define_singleton_method(:params) { request_params }
      view.define_singleton_method(:url_for) { |options| "/calendar?start_date=#{options[:start_date]}" }
    end
  end

  before { allow(Date).to receive(:today).and_return(Date.new(2025, 12, 22)) }

  it 'renders the current month with one cell for each day of its weeks' do
    html = view.bs_calendar { |day| "[#{day.day}]" }

    expect(html).to include('Poush, 2082')
    expect(html.scan('<td>').size).to eq(NepaliCalendar::Month.new(2082, 9).weeks.flatten.size)
    expect(html.scan('<th>').size).to eq(7)
    expect(html).to include('<td>[30]</td>')
  end

  it 'links to the months on either side' do
    html = view.bs_calendar { |day| day.day.to_s }

    expect(html).to include('href="/calendar?start_date=2082-08-01"')
    expect(html).to include('href="/calendar?start_date=2082-10-01"')
  end

  context 'with a start date in the request' do
    let(:params) { { start_date: '2079-01-15' } }

    it 'renders the month that holds it' do
      expect(view.bs_calendar { |day| day.day.to_s }).to include('Baisakh, 2079')
    end
  end

  context 'with a start date that is not a date' do
    let(:params) { { start_date: '<script>' } }

    it 'falls back to the current month' do
      expect(view.bs_calendar { |day| day.day.to_s }).to include('Poush, 2082')
    end
  end

  context 'with the first month of the table' do
    let(:params) { { start_date: '2000-01-01' } }

    it 'renders it without a link to the month before' do
      html = view.bs_calendar { |day| "[#{day.day}]" }

      expect(html).to include('Baisakh, 2000')
      expect(html).not_to include('Previous')
      expect(html).to include('start_date=2000-02-01')
      expect(html.scan('<td></td>').size).to eq(3)
    end
  end

  context 'with the last month of the table' do
    let(:params) { { start_date: '2090-12-01' } }

    it 'renders it without a link to the month after' do
      html = view.bs_calendar { |day| day.day.to_s }

      expect(html).to include('Chaitra, 2090')
      expect(html).not_to include('Next')
      expect(html).to include('start_date=2090-11-01')
    end
  end

  it 'renders the month it is given' do
    html = view.bs_calendar(month: NepaliCalendar::Month.new(2083, 1)) { |day| day.day.to_s }
    expect(html).to include('Baisakh, 2083')
  end

  it 'escapes what the block returns' do
    expect(view.bs_calendar { |_day| '<b>' }).to include('<td>&lt;b&gt;</td>')
  end

  it 'needs a block' do
    expect { view.bs_calendar }.to raise_error(ArgumentError)
  end
end

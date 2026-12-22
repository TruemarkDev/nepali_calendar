# frozen_string_literal: true

require 'json'
require 'open3'
require 'rbconfig'

RSpec.describe 'the Rails engine' do
  # One boot serves every example.
  class << self
    def report
      @report ||= begin
        script = File.expand_path('support/rails_app.rb', __dir__)
        lib_dir = File.expand_path('../lib', __dir__)
        output, errors, status = Open3.capture3(RbConfig.ruby, '-I', lib_dir, script)
        raise errors unless status.success?

        JSON.parse(output)
      end
    end
  end

  let(:seen) { self.class.report }

  it 'registers the engine and gives views the helper and its partial' do
    expect(seen.values_at('engine', 'helper', 'partial')).to eq([true, true, true])
  end

  it 'renders the calendar for a request' do
    expect(seen['status']).to eq(200)
    expect(seen['body']).to include('Baisakh, 2082', '/calendar?start_date=2082-02-01')
  end

  it 'takes real Active Support durations' do
    expect(seen['durations']).to eq(['2082-09-08', '2082-11-07', '2081-09-07', '2082-09-14'])
    expect(seen['hours']).to eq('ArgumentError')
  end

  it 'keeps the fields of a 1.x date in JSON' do
    expect(JSON.parse(seen['legacy'])).to include('year' => 2015, 'month_name' => 'July')
  end
end

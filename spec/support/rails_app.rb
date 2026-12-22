# frozen_string_literal: true

# Run by spec/railtie_spec.rb in a process of its own, so that Rails stays out of the other specs.
# Boots a minimal application the way Bundler.require would, then prints what it saw as JSON.
require 'json'
require 'rails'
require 'action_controller/railtie'
require 'active_support/duration'
require 'nepali_calendar'

class DummyApp < Rails::Application
  config.root = __dir__
  config.eager_load = false
  config.logger = Logger.new(IO::NULL)
  config.secret_key_base = 'secret'
  config.hosts.clear
end

DummyApp.initialize!

# Defined after boot, which is when Rails gives controllers the route helpers.
class CalendarsController < ActionController::Base
  def show
    render(inline: '<%= bs_calendar { |day| day.day } %>')
  end
end

DummyApp.routes.draw { get('calendar' => 'calendars#show') }

view = ActionView::Base.with_empty_template_cache.with_view_paths(CalendarsController.view_paths)
response = Rack::MockRequest.new(DummyApp).get('/calendar?start_date=2082-01-15')
date = NepaliCalendar::BsDate.new(2082, 9, 7)

puts JSON.generate(
  engine: DummyApp.railties.any?(NepaliCalendar::Engine),
  helper: view.respond_to?(:bs_calendar),
  partial: view.lookup_context.exists?('nepali_calendar/bs_calendar', [], true),
  status: response.status,
  body: response.body,
  durations: [date + 1.day, date + 2.months, date - 1.year, date + 1.week].map(&:to_s),
  hours: begin
    date + 1.hour
  rescue ArgumentError => error
    error.class.name
  end,
  legacy: NepaliCalendar::AdCalendar.bs_to_ad(2072, 4, 1).to_json,
)

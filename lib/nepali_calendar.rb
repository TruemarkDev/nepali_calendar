# frozen_string_literal: true

require 'date'

module NepaliCalendar
  class Error < ::Date::Error; end
  class InvalidDate < Error; end
  class OutOfRange < Error; end
end

require 'nepali_calendar/version'
require 'nepali_calendar/month_lengths'
require 'nepali_calendar/table'
require 'nepali_calendar/formatting'
require 'nepali_calendar/bs_date'
require 'nepali_calendar/month'
require 'nepali_calendar/fiscal_year_period'
require 'nepali_calendar/fiscal_year'
require 'nepali_calendar/core_ext'
require 'nepali_calendar/legacy'
require 'nepali_calendar/railtie' if defined?(::Rails::Engine)

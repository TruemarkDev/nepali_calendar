# frozen_string_literal: true

require 'nepali_calendar/view_helpers'

module NepaliCalendar
  # Makes the view helpers and partial available inside Rails.
  class Engine < ::Rails::Engine
    initializer 'nepali_calendar.view_helpers' do
      ActiveSupport.on_load(:action_view) { include NepaliCalendar::ViewHelpers }
    end
  end
end

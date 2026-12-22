# frozen_string_literal: true

module NepaliCalendar
  # The AD start and end dates of a fiscal year, with its name.
  class FiscalYearPeriod
    attr_reader :start_date, :end_date, :name

    def initialize(start_date:, end_date:, name:)
      @start_date = start_date
      @end_date = end_date
      @name = name
    end

    def days_in_year
      (end_date.to_date - start_date.to_date).to_i + 1
    end

    def current?
      today = ::Date.today
      start_date <= today && end_date >= today
    end
    alias is_current? current?
  end
end

# frozen_string_literal: true

module NepaliCalendar
  # Action View helpers for drawing a BS month.
  module ViewHelpers
    def bs_calendar(options = {}, &block)
      raise ArgumentError, 'bs_calendar needs a block' unless block

      render partial: 'nepali_calendar/bs_calendar',
        locals: { month: options[:month] || bs_calendar_month, block: block }
    end

    private

    def bs_calendar_month
      Month.for(BsDate.parse(params[:start_date]))
    rescue NepaliCalendar::Error
      Month.current
    end
  end
end

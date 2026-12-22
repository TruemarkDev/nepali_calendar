# frozen_string_literal: true

# Adds #to_bs to ::Date.
class Date
  def to_bs
    NepaliCalendar::BsDate.julian_day(jd)
  end
end

# Adds #to_bs to ::Time.
class Time
  def to_bs
    to_date.to_bs
  end
end

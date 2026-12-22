# frozen_string_literal: true

module NepaliCalendar
  # strftime for BsDate. With locale: :ne the output of each directive is in Nepali; literal text is left as written.
  module Formatting
    def strftime(format = '%F', locale: :en)
      format.gsub(BsDate::DIRECTIVE) do
        padded = Regexp.last_match(1).nil?
        text = expand(Regexp.last_match(2), padded, locale)
        locale == :ne ? text.tr('0-9', BsDate::NEPALI_DIGITS) : text
      end
    end

    private

    def expand(directive, padded, locale)
      case directive
      when 'B', 'b', 'A', 'a' then expand_name(directive, locale)
      when 'F' then to_s
      when '%' then '%'
      else expand_number(directive, padded)
      end
    end

    def expand_name(directive, locale)
      case directive
      when 'B' then month_name(locale)
      when 'b' then locale == :ne ? month_name(:ne) : BsDate::ABBR_MONTHNAMES[month]
      when 'A' then day_name(locale)
      else (locale == :ne ? BsDate::NEPALI_ABBR_DAYNAMES : BsDate::ABBR_DAYNAMES)[wday]
      end
    end

    def expand_number(directive, padded)
      case directive
      when 'Y' then year.to_s
      when 'y' then pad(year % 100, padded)
      when 'm' then pad(month, padded)
      when 'd' then pad(day, padded)
      when 'e' then pad(day, padded, fill: ' ')
      else pad(yday, padded, width: 3)
      end
    end

    def pad(number, padded, width: 2, fill: '0')
      padded ? number.to_s.rjust(width, fill) : number.to_s
    end
  end
end

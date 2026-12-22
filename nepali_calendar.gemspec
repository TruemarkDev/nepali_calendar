# frozen_string_literal: true

require_relative 'lib/nepali_calendar/version'

Gem::Specification.new do |spec|
  spec.name                   = 'nepali_calendar'
  spec.version                = NepaliCalendar::VERSION
  spec.authors                = ['Lal B. Saud', 'Truemark']
  spec.email                  = ['lalusaud@gmail.com']
  spec.summary                = 'Bikram Sambat dates for Ruby'
  spec.description            = 'Convert between Bikram Sambat (BS) and Gregorian (AD) dates, and work with ' \
                                'Nepali dates, months and fiscal years as ordinary Ruby objects.'
  spec.homepage               = 'https://github.com/TruemarkDev/nepali_calendar'
  spec.license                = 'MIT'
  spec.required_ruby_version  = '>= 3.3'

  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/master/CHANGELOG.md"
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir['lib/**/*.rb', 'app/**/*.erb', 'CHANGELOG.md', 'MIT-LICENSE', 'README.md']
  spec.require_paths = ['lib']
end

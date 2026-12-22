# frozen_string_literal: true

# Decides whether the checked out commit should be released, and as which version.
# Run from the repository root with all tags fetched; used by .github/workflows/release.yml.
#
# Prints KEY=value lines: RELEASE (yes or no), LAST_TAG and, for a release, VERSION.
# Exits 1 with a message when the repository is in a state that must not be released.
module ReleasePlan
  SHIPPED = ['lib', 'app', 'nepali_calendar.gemspec'].freeze
  VERSION_FILE = 'lib/nepali_calendar/version.rb'
  VERSION_TAG = /\Av\d+\.\d+\.\d+\z/

  class << self
    def call
      tag = last_tag
      return { 'RELEASE' => 'no', 'LAST_TAG' => tag } unless shipped_changes?(tag)

      version = next_version(tag.delete_prefix('v'), current_version)
      abort("tag v#{version} already exists") if tag?("v#{version}")

      { 'RELEASE' => 'yes', 'LAST_TAG' => tag, 'VERSION' => version }
    end

    private

    def last_tag
      tags = git('tag', '--list', 'v*', '--merged', 'HEAD').split.grep(VERSION_TAG)
      abort('no vX.Y.Z tag is reachable from HEAD') if tags.empty?

      tags.max_by { |tag| Gem::Version.new(tag.delete_prefix('v')) }
    end

    def shipped_changes?(tag)
      return false if system('git', 'diff', '--quiet', tag, 'HEAD', '--', *SHIPPED)

      # git diff exits 1 for a difference; anything else is a failure, not a reason to release.
      abort("git diff against #{tag} failed") unless Process.last_status.exitstatus == 1

      true
    end

    def current_version
      File.read(VERSION_FILE)[/VERSION = '(\d+\.\d+\.\d+)'/, 1] || abort("no X.Y.Z version in #{VERSION_FILE}")
    end

    # The last tag's patch number plus one, unless a pull request already raised the version.
    def next_version(released, declared)
      if declared == released
        major, minor, patch = released.split('.').map(&:to_i)
        return "#{major}.#{minor}.#{patch + 1}"
      end
      if Gem::Version.new(declared) < Gem::Version.new(released)
        abort("version #{declared} is older than the last tag v#{released}")
      end

      declared
    end

    def tag?(name)
      system('git', 'rev-parse', '--quiet', '--verify', "refs/tags/#{name}", out: File::NULL)
    end

    def git(*arguments)
      output = IO.popen(['git', *arguments], &:read)
      abort("git #{arguments.first} failed") unless Process.last_status.success?

      output
    end
  end
end

ReleasePlan.call.each { |key, value| puts "#{key}=#{value}" }

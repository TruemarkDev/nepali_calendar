# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

RSpec.describe 'script/release_plan.rb' do
  script = File.expand_path('../script/release_plan.rb', __dir__)

  # Keeps the throwaway repository apart from the caller's git configuration and from a surrounding git hook.
  env = {
    'GIT_DIR' => nil,
    'GIT_WORK_TREE' => nil,
    'GIT_INDEX_FILE' => nil,
    'GIT_CONFIG_GLOBAL' => File::NULL,
    'GIT_CONFIG_NOSYSTEM' => '1',
    'GIT_AUTHOR_NAME' => 'spec',
    'GIT_AUTHOR_EMAIL' => 'spec@example.com',
    'GIT_COMMITTER_NAME' => 'spec',
    'GIT_COMMITTER_EMAIL' => 'spec@example.com',
  }

  let(:repository) { Dir.mktmpdir }

  before do
    git('init', '--quiet')
    commit('lib/nepali_calendar/version.rb', "VERSION = '1.0.0'\n")
    git('tag', 'v1.0.0')
  end

  after { FileUtils.remove_entry(repository) }

  define_method(:git) do |*arguments|
    output, status = Open3.capture2e(env, 'git', *arguments, chdir: repository)
    raise output unless status.success?
  end

  define_method(:plan) do
    Open3.capture3(env, RbConfig.ruby, script, chdir: repository)
  end

  def commit(path, content)
    file = File.join(repository, path)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, content)
    git('add', path)
    git('commit', '--quiet', '--message', path)
  end

  it 'releases nothing when no shipped file changed' do
    commit('README.md', 'docs')

    expect(plan.first).to eq("RELEASE=no\nLAST_TAG=v1.0.0\n")
  end

  it 'raises the patch number when a shipped file changed' do
    commit('app/views/a.erb', 'view')

    expect(plan.first).to eq("RELEASE=yes\nLAST_TAG=v1.0.0\nVERSION=1.0.1\n")
  end

  it 'takes a version raised in version.rb' do
    commit('lib/nepali_calendar/version.rb', "VERSION = '2.0.0'\n")

    expect(plan.first).to eq("RELEASE=yes\nLAST_TAG=v1.0.0\nVERSION=2.0.0\n")
  end

  it 'counts from the highest version tag, not the latest by name' do
    git('tag', 'v1.0.9')
    git('tag', 'v1.0.10')
    commit('lib/nepali_calendar/version.rb', "VERSION = '1.0.10'\n")

    expect(plan.first).to include('LAST_TAG=v1.0.10', 'VERSION=1.0.11')
  end

  it 'stops when the tag for the version already exists' do
    git('checkout', '--quiet', '-b', 'other')
    commit('lib/a.rb', 'other')
    git('tag', 'v1.0.1')
    git('checkout', '--quiet', '-')
    commit('lib/b.rb', 'this')

    _, error, status = plan

    expect([status.success?, error]).to eq([false, "tag v1.0.1 already exists\n"])
  end

  it 'stops when version.rb is older than the last tag' do
    commit('lib/a.rb', 'change')
    git('tag', 'v1.1.0')
    commit('lib/b.rb', 'change')

    _, error, status = plan

    expect([status.success?, error]).to eq([false, "version 1.0.0 is older than the last tag v1.1.0\n"])
  end
end

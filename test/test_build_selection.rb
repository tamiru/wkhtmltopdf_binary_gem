require 'minitest/autorun'
require 'tmpdir'

# Which bundled build bin/wkhtmltopdf picks for each os-release, without running it (no Docker).
class BuildSelectionTest < Minitest::Test
  BIN = File.expand_path('../bin/wkhtmltopdf', __dir__)

  CASES = {
    ['ID=ubuntu', 'VERSION_ID="18.04"'] => 'ubuntu_18.04',
    ['ID=ubuntu', 'VERSION_ID="19.10"'] => 'ubuntu_18.04',
    ['ID=ubuntu', 'VERSION_ID="20.04"'] => 'ubuntu_20.04',
    ['ID=ubuntu', 'VERSION_ID="21.10"'] => 'ubuntu_20.04',
    ['ID=ubuntu', 'VERSION_ID="22.04"'] => 'ubuntu_22.04',
    ['ID=ubuntu', 'VERSION_ID="24.04"'] => 'ubuntu_22.04',
    ['ID=ubuntu', 'VERSION_ID="26.04"'] => 'ubuntu_22.04',
    ['ID=linuxmint', 'VERSION_ID="21.3"', 'UBUNTU_CODENAME=jammy'] => 'ubuntu_22.04',
    ['ID=pop', 'VERSION_ID="20.04"', 'UBUNTU_CODENAME=focal'] => 'ubuntu_20.04',
    ['ID=zorin', 'VERSION_ID="18"', 'UBUNTU_CODENAME=some-future-release'] => 'ubuntu_22.04'
  }.freeze

  def test_picks_the_build_for_each_ubuntu_release
    CASES.each do |lines, build|
      assert_equal "wkhtmltopdf_#{build}_amd64", pick(lines, cpu: 'amd64'), lines.inspect
    end
  end

  def test_refuses_what_it_has_no_build_for
    [['ID=ubuntu', 'VERSION_ID="16.04"'], ['ID=debian', 'VERSION_ID="12"'], ['ID=fedora', 'VERSION_ID=40']].each do |lines|
      out, ok = run_bin(lines)
      refute ok, lines.inspect
      assert_match(/no build for/, out)
    end
  end

  def test_has_every_build_it_can_pick
    %w[ubuntu_18.04_amd64 ubuntu_20.04_amd64 ubuntu_20.04_arm64 ubuntu_22.04_amd64 ubuntu_22.04_arm64].each do |build|
      assert File.exist?("#{BIN}_#{build}.gz"), build
    end
  end

  private

  def pick(lines, cpu:)
    out, ok = run_bin(lines, 'WKHTMLTOPDF_HOST_SUFFIX' => nil)
    assert ok, out
    out.strip.sub(/_(amd64|arm64)\z/, "_#{cpu}")
  end

  def run_bin(lines, env = {})
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'os-release')
      File.write(path, lines.join("\n"))
      env = { 'WKHTMLTOPDF_OS_RELEASE' => path, 'WKHTMLTOPDF_PRINT_BINARY' => '1' }.merge(env)
      out = IO.popen(env, [RbConfig.ruby, BIN], err: %i[child out], &:read)
      [out, $?.success?]
    end
  end
end

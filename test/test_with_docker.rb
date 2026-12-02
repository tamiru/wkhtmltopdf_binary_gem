require 'minitest/autorun'

def arm?
  ENV['ARM']
end

# Runs bin/wkhtmltopdf --version inside each supported Ubuntu release (needs docker-compose).
class WithDockerTest < Minitest::Test
  SETUP = `docker-compose build --no-cache`

  def test_with_ubuntu_18
    test_on_x86 with: 'ubuntu_18.04'
  end

  def test_with_ubuntu_20
    test_on_x86_and_arm with: 'ubuntu_20.04'
  end

  def test_with_ubuntu_22
    test_on_x86_and_arm with: 'ubuntu_22.04'
  end

  def test_with_ubuntu_24
    test_on_x86_and_arm with: 'ubuntu_24.04'
  end

  def test_with_ubuntu_26
    test_on_x86_and_arm with: 'ubuntu_26.04'
  end

  private

  def test_on_x86(with:)
    test_on_docker(with: with) unless arm?
  end

  def test_on_x86_and_arm(with:)
    test_on_docker(with: with)
  end

  def test_on_docker(with:)
    assert_match(/wkhtmltopdf 0\.12\.6(\.1)? \(with patched qt\)/, `docker-compose run --rm #{with}`.strip)
  end
end

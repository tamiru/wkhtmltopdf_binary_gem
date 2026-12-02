# coding: utf-8

Gem::Specification.new do |s|
  s.name = "wkhtmltopdf-binary"
  s.version = "0.12.6.11"
  s.license = "Apache-2.0"
  s.author = "Zakir Durumeric"
  s.email = "zakird@gmail.com"
  s.platform = Gem::Platform::RUBY
  s.summary = "wkhtmltopdf (with patched Qt) for Ubuntu 18.04 to 26.04 and Ubuntu-based distributions."
  s.files = Dir['bin/wkhtmltopdf', 'bin/wkhtmltopdf-binary.rb', 'bin/wkhtmltopdf_*.gz']
  s.executables << "wkhtmltopdf"
  s.require_path = '.'
  s.homepage = 'https://github.com/tamiru/wkhtmltopdf_binary_gem'

  s.metadata['source_code_uri'] = s.homepage
  s.metadata['changelog_uri'] = "#{s.homepage}/blob/master/CHANGELOG.md"

  s.add_development_dependency "minitest"
  s.add_development_dependency "rake"
end

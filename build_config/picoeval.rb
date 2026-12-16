# The build for the machine that builds: macOS or Linux.
require_relative "common"

MRuby::Build.new do |conf|
  conf.toolchain RUBY_PLATFORM.include?("darwin") ? :clang : :gcc
  picoeval_build(conf)
end

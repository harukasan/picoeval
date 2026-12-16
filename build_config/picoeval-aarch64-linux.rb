# A cross build for Linux on arm64, with the cross compiler of the
# distribution (gcc-aarch64-linux-gnu on Debian and Ubuntu).
require_relative "common"

# The host build comes first: it makes the mrbc that compiles mrblib/.
MRuby::Build.new do |conf|
  conf.toolchain RUBY_PLATFORM.include?("darwin") ? :clang : :gcc
  picoeval_build(conf)
end

MRuby::CrossBuild.new("aarch64-linux") do |conf|
  conf.toolchain :gcc
  conf.cc.command = "aarch64-linux-gnu-gcc"
  conf.linker.command = "aarch64-linux-gnu-gcc"
  conf.archiver.command = "aarch64-linux-gnu-ar"
  # A cross build names the platform ports of the gems itself.
  conf.ports :posix
  picoeval_build(conf)
end

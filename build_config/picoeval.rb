# The build configuration of the picoeval command.

# The build for the machine that builds: macOS or Linux.
MRuby::Build.new do |conf|
  conf.toolchain RUBY_PLATFORM.include?("darwin") ? :clang : :gcc
  conf.cc.defines.concat %w[PICORB_PLATFORM_POSIX MRB_INT64 MRB_NO_BOXING MRB_UTF8_STRING]

  # PicoRuby on the mruby VM, with the allocator of libc.
  conf.picoruby(alloc_estalloc: false)
  conf.gembox File.expand_path("picoeval", __dir__)
  conf.gem File.expand_path("../mrbgems/picoeval", __dir__)
end

# A cross build for Linux on arm64, which `rake aarch64-linux` turns on. It
# needs the cross compiler of the distribution (gcc-aarch64-linux-gnu on
# Debian and Ubuntu).
if ENV["PICOEVAL_CROSS"] == "aarch64-linux"
  MRuby::CrossBuild.new("aarch64-linux") do |conf|
    conf.toolchain :gcc
    conf.cc.command = "aarch64-linux-gnu-gcc"
    conf.linker.command = "aarch64-linux-gnu-gcc"
    conf.archiver.command = "aarch64-linux-gnu-ar"
    conf.cc.defines.concat %w[PICORB_PLATFORM_POSIX MRB_INT64 MRB_NO_BOXING MRB_UTF8_STRING]
    # A cross build names the platform ports of the gems itself.
    conf.ports :posix

    conf.picoruby(alloc_estalloc: false)
    conf.gembox File.expand_path("picoeval", __dir__)
    conf.gem File.expand_path("../mrbgems/picoeval", __dir__)
  end
end

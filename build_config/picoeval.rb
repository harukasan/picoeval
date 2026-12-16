# The build configuration of the picoeval command.
#
# It always builds for the machine that builds (macOS or Linux). With
# PICOEVAL_CROSS=aarch64-linux, which `rake aarch64-linux` sets, it also
# cross-builds for Linux on arm64.

# What every build has: the VM, the compiler, the library, and the gem of the
# command.
picoeval = lambda do |conf|
  conf.cc.defines << "PICORB_PLATFORM_POSIX"
  conf.cc.defines << "MRB_INT64"
  conf.cc.defines << "MRB_NO_BOXING"
  conf.cc.defines << "MRB_UTF8_STRING"

  # PicoRuby on the mruby VM, with the allocator of libc.
  conf.picoruby(alloc_estalloc: false)

  # The compiler, so that the command compiles Ruby source when it runs.
  conf.gem core: "mruby-compiler"

  # The library that an expression can use, from the mruby that PicoRuby pins.
  # The binary holds these gems and nothing else.
  %w[
    mruby-compar-ext
    mruby-enum-ext
    mruby-string-ext
    mruby-numeric-ext
    mruby-array-ext
    mruby-hash-ext
    mruby-range-ext
    mruby-proc-ext
    mruby-symbol-ext
    mruby-object-ext
    mruby-kernel-ext
    mruby-class-ext
    mruby-toplevel-ext
    mruby-fiber
    mruby-enumerator
    mruby-enum-lazy
    mruby-set
    mruby-sprintf
    mruby-struct
    mruby-data
    mruby-math
    mruby-rational
    mruby-complex
    mruby-bigint
    mruby-random
    mruby-time
    mruby-metaprog
    mruby-method
  ].each do |name|
    conf.gem gemdir: "#{MRUBY_ROOT}/mrbgems/picoruby-mruby/lib/mruby/mrbgems/#{name}"
  end

  conf.gem File.expand_path("../mrbgems/picoeval", __dir__)
end

# The build for the machine that builds. A cross build also needs it, for the
# mrbc that compiles mrblib/.
MRuby::Build.new do |conf|
  conf.toolchain RUBY_PLATFORM.include?("darwin") ? :clang : :gcc
  picoeval.call(conf)
end

# A cross build for Linux on arm64, with the cross compiler of the
# distribution (gcc-aarch64-linux-gnu on Debian and Ubuntu).
if ENV["PICOEVAL_CROSS"] == "aarch64-linux"
  MRuby::CrossBuild.new("aarch64-linux") do |conf|
    conf.toolchain :gcc
    conf.cc.command = "aarch64-linux-gnu-gcc"
    conf.linker.command = "aarch64-linux-gnu-gcc"
    conf.archiver.command = "aarch64-linux-gnu-ar"
    # A cross build names the platform ports of the gems itself.
    conf.ports :posix
    picoeval.call(conf)
  end
end

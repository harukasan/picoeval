# What every build of picoeval has: the VM, the compiler, the library, and the
# gem of the command. The build configurations call it with their `conf`.
def picoeval_build(conf)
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

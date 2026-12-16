# Builds the picoeval command with the build system of PicoRuby (mruby).
#
#   rake                  build build/host/bin/picoeval for this machine
#   rake aarch64-linux    also cross-build build/aarch64-linux/bin/picoeval
#   rake clean            remove build/
#
# Needs git, a C toolchain, and CRuby, which runs the build.

ROOT = File.realpath(__dir__)
PICORUBY = "#{ROOT}/lib/picoruby".freeze
BUILD_CONFIG = "#{ROOT}/build_config/picoeval.rb".freeze
BUILD_DIR = "#{ROOT}/build".freeze

# Runs the build of PicoRuby with build_config/picoeval.rb. `cross` names a
# target to cross-build as well.
def build(cross: nil)
  require "etc"
  env = cross ? { "PICOEVAL_CROSS" => cross } : {}
  # The PicoRuby Rakefile reads git metadata from the current directory, so run
  # it from inside the checkout.
  Dir.chdir(PICORUBY) do
    sh env, RbConfig.ruby, "-S", "rake", "-j#{Etc.nprocessors}",
       "MRUBY_CONFIG=#{BUILD_CONFIG}", "MRUBY_BUILD_DIR=#{BUILD_DIR}"
  end
end

task default: :build

desc "Fetch PicoRuby and the nested submodules that the build needs"
task :submodules do
  # A recursive update would also fetch the Raspberry Pi Pico SDK and other
  # dependencies of the microcontroller builds.
  sh "git", "-C", ROOT, "submodule", "update", "-q", "--init", "--depth", "1", "lib/picoruby"
  sh "git", "-C", PICORUBY, "submodule", "update", "-q", "--init", "--depth", "1",
     "mrbgems/picoruby-mruby/lib/mruby",
     "mrbgems/mruby-compiler",
     "mrbgems/mruby-bin-mrbc"
  sh "git", "-C", "#{PICORUBY}/mrbgems/mruby-compiler", "submodule", "update", "-q", "--init", "--depth", "1"
end

desc "Build the picoeval command for this machine into build/host/bin/"
task build: :submodules do
  build
end

desc "Cross-build the picoeval command for Linux on arm64 into build/aarch64-linux/bin/"
task "aarch64-linux": :submodules do
  build cross: "aarch64-linux"
end

desc "Remove build/"
task :clean do
  rm_rf BUILD_DIR
end

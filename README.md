# picoeval

A small command that evaluates its arguments as a Ruby expression and prints the result.

```console
$ picoeval 1 + 1
2
$ picoeval '(1..10).sum'
55
$ picoeval '2 ** 100'
1267650600228229401496703205376
```

picoeval is a sample of building a single native binary from a Ruby application with the build system of mruby. The binary holds the [PicoRuby](https://github.com/picoruby/picoruby) VM (mruby), the compiler, and the application, and does not need CRuby to run.

## Build

Needs git, a C toolchain (clang on macOS, gcc on Linux), and CRuby, which runs the build.

```console
$ git clone https://github.com/harukasan/picoeval.git
$ cd picoeval
$ rake
$ build/host/bin/picoeval 1 + 1
2
```

`rake` fetches PicoRuby and the submodules that the build needs.

### Cross build

`rake aarch64-linux` also builds `build/aarch64-linux/bin/picoeval` for Linux on arm64. It needs the cross compiler `aarch64-linux-gnu-gcc` (the package `gcc-aarch64-linux-gnu` on Debian and Ubuntu).

## How it works

| Path | What it is |
| --- | --- |
| `mrbgems/picoeval/mrbgem.rake` | The gem of the command. `spec.bins = %w[picoeval]` makes the build link `tools/picoeval/*.c` with the VM. |
| `mrbgems/picoeval/mrblib/picoeval.rb` | The application, in Ruby. The build compiles it to bytecode and puts it in the binary. |
| `mrbgems/picoeval/tools/picoeval/picoeval.c` | `main`: opens the VM and calls `Picoeval.run`. |
| `build_config/picoeval.rb` | The build configuration: the toolchain, the VM, and the cross build. |
| `build_config/picoeval.gembox` | The gems that go in the binary besides the VM and the command. |
| `lib/picoruby` | PicoRuby, as a git submodule. |

## Test

```console
$ test/run.sh
```

## License

MIT

MRuby::Gem::Specification.new("picoeval") do |spec|
  spec.license = "MIT"
  spec.author  = "Shunsuke Michii"
  spec.summary = "Evaluates its arguments as a Ruby expression and prints the result"

  spec.add_dependency "picoruby-mruby"
  # Kernel#eval, which compiles with mruby-compiler inside the binary.
  spec.add_dependency "picoruby-eval"

  spec.bins = %w[picoeval]
end

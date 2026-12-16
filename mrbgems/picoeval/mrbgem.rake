MRuby::Gem::Specification.new("picoeval") do |spec|
  spec.license = "MIT"
  spec.author  = "Shunsuke Michii"
  spec.add_dependency "picoruby-eval"
  spec.bins = %w[picoeval]
end

module Picoeval
  # Evaluates the arguments, joined with spaces, as one Ruby expression at the
  # top level, and prints the result. Returns the exit status of the command.
  def self.run(argv)
    if argv.empty?
      puts "usage: picoeval EXPRESSION"
      return 1
    end
    puts TOPLEVEL_BINDING.eval(argv.join(" ")).inspect
    0
  rescue Exception => e
    puts "#{e.class}: #{e.message}"
    1
  end
end

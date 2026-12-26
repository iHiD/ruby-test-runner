puts "Printed while the file loads"

module Printer
  def self.print_all(value)
    puts "puts #{value}"
    print "print #{value}\n"
    debug "debug #{value}"
    printf("printf %s\n", value)
    $stdout.write("write #{value}\n")
    pp({ pp: value })
    p value
  end

  def self.print_elsewhere
    STDOUT.puts "To the STDOUT constant" # rubocop:disable Style/GlobalStdStream
    warn "To standard error"
    system("echo From a child process")
    :done
  end
end

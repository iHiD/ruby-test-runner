# Sends each function call down the calls pipe and returns its reply.
module Interop
  CALLS = File.open(ENV.fetch("INTEROP_CALLS"), "w")
  REPLIES = File.open(ENV.fetch("INTEROP_REPLIES"), "r")

  def self.exec(name, *args)
    line = caller_locations.find { |location| File.basename(location.path) == "main.rb" }&.lineno || 0
    CALLS.puts([name, line, *args].join("\t"))
    CALLS.flush

    status, value = REPLIES.gets.to_s.chomp.split("\t", 2)
    exit 1 unless status == "ok"
    value
  end

  exec("program_started")
end

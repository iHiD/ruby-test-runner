# Sends each function call down the calls pipe and returns its reply.
module Interop
  CALLS = File.open(ENV.fetch("INTEROP_CALLS"), "w")
  REPLIES = File.open(ENV.fetch("INTEROP_REPLIES"), "r")

  # A tab or a new line inside a field would end the field or the line.
  ESCAPES = { "\\" => "\\\\", "\t" => "\\t", "\n" => "\\n", "\r" => "\\r" }.freeze

  def self.exec(name, *args)
    line = caller_locations.find { |location| File.basename(location.path) == "main.rb" }&.lineno || 0
    CALLS.puts([name, line, *args.map { |arg| arg.to_s.gsub(/[\\\t\n\r]/, ESCAPES) }].join("\t"))
    CALLS.flush

    status, value = REPLIES.gets.to_s.chomp.split("\t", 2)
    exit 0 if status == "done"
    exit 1 unless status == "ok"
    value&.gsub(/\\[\\tnr]/, ESCAPES.invert)
  end

  exec("program_started")
end

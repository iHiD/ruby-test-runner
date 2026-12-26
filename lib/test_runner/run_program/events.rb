module TestRunner
  class RunProgram
    class Events
      ESCAPES = { "\\" => "\\\\", "\t" => "\\t", "\n" => "\\n", "\r" => "\\r" }.freeze

      # The caller waits for both pipes to be opened, and a program that
      # never loads the library would leave it waiting.
      def initialize
        @calls = File.open(ENV.fetch("INTEROP_CALLS"), "w")
        @calls.sync = true
        @replies = File.open(ENV.fetch("INTEROP_REPLIES"), "r")
      end

      def record(name, *fields)
        @calls.puts(["@#{name}", *fields.map { |field| escape(field) }].join("\t"))
      end

      private
      def escape(field) = field.to_s.scrub.gsub(/[\\\t\n\r]/, ESCAPES)
    end
  end
end

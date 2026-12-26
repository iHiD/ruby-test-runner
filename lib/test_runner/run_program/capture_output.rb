module TestRunner
  class RunProgram
    class CaptureOutput
      include Mandate

      FEATURE = :stdout_per_line

      initialize_with :path, :events

      def call
        record = method(:record!)
        $stdout.singleton_class.prepend(Module.new do
          define_method(:write) do |*texts|
            record.(texts.join)
            super(*texts)
          end
        end)
      end

      private
      def record!(text)
        line = caller_locations.find { |location| location.absolute_path == path }&.lineno
        events.record("stdout_written", line, text)
      end
    end
  end
end

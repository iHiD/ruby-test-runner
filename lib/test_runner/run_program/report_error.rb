require "error_highlight"

module TestRunner
  class RunProgram
    class ReportError
      include Mandate

      FEATURE = :structured_errors

      RUNNER_PATH = File.expand_path("../..", __dir__).freeze

      initialize_with :exception, :path, :events

      def call
        raise exception if exception.is_a?(SystemExit)

        report_timeout!
        report_syntax_error!
        report_runtime_error!

        exit 1
      end

      private
      def report_timeout!
        return unless exception.is_a?(SignalException)

        record!("timeout", stack.first&.fetch(:line))
        raise exception
      end

      def report_syntax_error!
        return unless syntax_error?

        warn exception.message
        record!(
          "syntax", syntax_error&.location&.start_line, exception.class.name,
          syntax_error&.message || exception.message,
          start_column: syntax_error && (syntax_error.location.start_column + 1),
          end_line: syntax_error&.location&.end_line,
          end_column: syntax_error && (syntax_error.location.end_column + 1),
          raw: exception.message
        )
      end

      def report_runtime_error!
        return if syntax_error?

        warn raw
        record!("runtime", stack.first&.fetch(:line), exception.class.name, exception.message, **span, raw:)
        stack.each { |frame| events.record("error_frame_added", frame[:line], file, frame[:function]) }
      end

      def record!(kind, line, type = nil, message = nil, **details)
        events.record("error_raised", kind, line, type, message, *{ file:, **details }.compact.flatten)
      end

      memoize
      def stack
        locations = exception.backtrace_locations.to_a
        locations.each_with_index.
          reject { |location, index| built_in?(location, locations[index + 1]) }.
          map(&:first).
          select { |location| location.absolute_path == path }.
          map { |location| { line: location.lineno, function: function_for(location) } }
      end

      # A method written in C has no place of its own in the backtrace.
      # Ruby gives it the place of the code that called it.
      def built_in?(location, caller)
        return false unless caller
        return false if location.label == caller.label

        [location.absolute_path, location.lineno, node_id(location)] ==
          [caller.absolute_path, caller.lineno, node_id(caller)]
      end

      # ErrorHighlight finds the span of the innermost frame, so this
      # only uses it when that frame is in the student's file.
      memoize
      def span
        return {} unless exception.backtrace_locations&.first&.absolute_path == path

        spot = ErrorHighlight.spot(exception)
        return {} unless spot && spot[:first_lineno] == stack.first[:line]

        {
          start_column: spot[:first_column] + 1,
          end_line: spot[:last_lineno],
          end_column: spot[:last_column] + 1
        }
      rescue StandardError
        {}
      end

      # Setting the backtrace clears its locations, so read them first.
      memoize
      def raw
        stack
        span
        exception.set_backtrace(exception.backtrace.reject { |line| line.start_with?(RUNNER_PATH) })
        exception.full_message(highlight: false)
      end

      # Every run loads this file to list its feature. Loading Prism adds
      # about 60 ms, so we load it here, when a syntax error is reported.
      memoize
      def syntax_error
        require "prism"
        Prism.parse_file(path).errors.min_by { |error| [error.location.start_line, error.location.start_column] }
      end

      def node_id(location) = RubyVM::AbstractSyntaxTree.node_id_for_backtrace_location(location)
      def function_for(location) = location.base_label.start_with?("<") ? nil : location.base_label
      def syntax_error? = exception.is_a?(SyntaxError) && exception.path == path
      def file = File.basename(path)
    end
  end
end

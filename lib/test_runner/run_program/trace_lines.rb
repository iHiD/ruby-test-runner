require "English"

module TestRunner
  class RunProgram
    class TraceLines
      include Mandate

      FEATURE = :executed_lines

      LINE_LIMIT = 10_000
      VALUE_LIMIT = 100

      # A scope is one method call or one run of a block. It remembers the
      # line it is on and the variables as they were when it last looked,
      # so the next look can tell what that line changed.
      Scope = Struct.new(:method_id, :outer, :variables, :line, :on_opening_line, :binding)

      initialize_with :program, :events

      def call
        trace.enable(target: program)
        at_exit { finish! }
      end

      private
      def start_line!(trace_point)
        record_changes!(scopes.last, trace_point.binding)

        @lines = @lines.to_i + 1
        return stop!(trace_point) if @lines > LINE_LIMIT

        record_line!(scopes.last, trace_point.lineno)
        scopes.last.binding = trace_point.binding
      end

      # A block written on one line, such as `2.times { Maze.move }`, runs as
      # part of the line that is already running, so it starts no new line.
      def record_line!(scope, line)
        events.record("line_started", line) unless scope.on_opening_line && scope.line == line
        scope.on_opening_line = false
        scope.line = line
      end

      def enter_method!(trace_point)
        scopes.push(Scope.new(trace_point.method_id, nil, {}))
        record_parameters!(trace_point)
        scopes.last.variables = variables_in(trace_point.binding)
      end

      # A block sees the variables of the code around it, so it starts
      # from that code's scope and hands its changes back when it ends.
      def enter_block!(trace_point)
        outer = scopes.reverse.find { |scope| scope.method_id == trace_point.method_id }
        variables = outer ? outer.variables.dup : variables_in(trace_point.binding)
        scopes.push(Scope.new(trace_point.method_id, outer, variables, outer&.line, true))
        record_parameters!(trace_point)
      end

      def leave!(trace_point)
        return if scopes.size == 1

        scope = scopes.pop
        record_changes!(scope, trace_point.binding)
        scope.outer&.variables&.each_key do |name|
          scope.outer.variables[name] = scope.variables[name] if scope.variables.key?(name)
        end
      end

      def record_parameters!(trace_point)
        values = variables_in(trace_point.binding)
        trace_point.parameters.map(&:last).each do |name|
          next unless values.key?(name)

          events.record("variable_changed", trace_point.lineno, name, values[name])
          scopes.last.variables[name] = values[name]
        end
      end

      def record_changes!(scope, binding)
        variables = variables_in(binding)
        variables.each do |name, value|
          next if scope.variables.fetch(name, "nil") == value

          events.record("variable_changed", scope.line, name, value)
        end
        scope.variables.merge!(variables)
      end

      def stop!(trace_point)
        trace.disable
        events.record("lines_stopped", trace_point.lineno)
      end

      # The last line of the program has no line after it, so its
      # changes are sent when the program ends without an error.
      def finish!
        return unless trace.enabled?
        return unless $ERROR_INFO.nil? || ($ERROR_INFO.is_a?(SystemExit) && $ERROR_INFO.success?)

        trace.disable
        record_changes!(scopes.first, scopes.first.binding) if scopes.first.binding
      end

      def variables_in(binding)
        binding.local_variables.to_h do |name|
          [name, binding.local_variable_get(name).inspect.scrub[0, VALUE_LIMIT]]
        rescue StandardError
          [name, "?"]
        end
      end

      memoize
      def trace
        TracePoint.new(:line, :call, :return, :b_call, :b_return) do |trace_point|
          case trace_point.event
          when :line then start_line!(trace_point)
          when :call then enter_method!(trace_point)
          when :b_call then enter_block!(trace_point)
          else leave!(trace_point)
          end
        end
      end

      memoize
      def scopes = [Scope.new(nil, nil, {})]
    end
  end
end

require "prism"

class ExtractStructuredErrors
  include Mandate

  initialize_with :exception, :input_path

  def call
    syntax_error? ? syntax_errors : [load_error]
  end

  private
  def syntax_errors
    errors = student_file?(exception.path) ? Prism.parse_file(exception.path).errors : []
    return [{ kind: :syntax, type:, message: exception.message, start_line: nil }] if errors.empty?

    sorted = errors.each_with_index.sort_by do |error, index|
      [error.location.start_line, error.location.start_column, index]
    end

    sorted.map(&:first).map do |error|
      location = error.location
      {
        kind: :syntax,
        type:,
        message: error.message,
        file: relative_path(exception.path),
        start_line: location.start_line,
        start_column: location.start_character_column + 1,
        end_line: location.end_line,
        end_column: location.end_character_column + 1
      }
    end
  end

  def load_error
    {
      kind: :runtime,
      type:,
      message: exception.message,
      file: stack.first&.fetch(:file),
      start_line: stack.first&.fetch(:start_line),
      stack:
    }
  end

  memoize
  def stack
    locations = exception.backtrace_locations.to_a
    locations.each_with_index.
      reject { |location, index| built_in?(location, locations[index + 1]) }.
      map(&:first).
      select { |location| student_file?(location.absolute_path) }.
      map do |location|
        {
          file: relative_path(location.absolute_path),
          start_line: location.lineno,
          function: location.base_label.start_with?("<") ? nil : location.base_label
        }
      end
  end

  # A method written in C has no place of its own in the backtrace.
  # Ruby gives it the place of the code that called it.
  def built_in?(location, caller)
    return false unless caller
    return false if location.label == caller.label

    [location.absolute_path, location.lineno, node_id(location)] ==
      [caller.absolute_path, caller.lineno, node_id(caller)]
  end

  def student_file?(path)
    path && File.expand_path(path).start_with?(File.join(root, ""))
  end

  def relative_path(path)
    File.expand_path(path).delete_prefix(File.join(root, ""))
  end

  memoize
  def root
    File.expand_path(input_path)
  end

  def node_id(location) = RubyVM::AbstractSyntaxTree.node_id_for_backtrace_location(location)
  def syntax_error? = exception.is_a?(SyntaxError)
  def type = exception.class.name
end

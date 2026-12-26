module TestRunner
  class ExtractFailureErrorMessage
    include Mandate

    initialize_with :failure

    def call
      "#{error_message}\n\nTraceback (most recent call first):\n#{trace}"
    end

    private
    def trace
      message_lines.drop(1).
        select { |line| line.include?(solution_filepath) }.
        map { |line| line.gsub("#{solution_filepath}:", "Line ") }.
        join("\n")
    end

    # Minitest removes the working directory from the paths in the
    # backtrace, but not from the failure's location, so remove it here too.
    memoize
    def solution_filepath
      failure.location.split(":").first.delete_prefix("#{Dir.pwd}/")
    end

    def error_message = message_lines.first

    memoize
    def message_lines = failure.message.split("\n")
  end
end

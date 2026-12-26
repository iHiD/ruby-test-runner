# Ruby 4.0 ships Minitest 6, which would otherwise be loaded here.
# Students run their tests with Minitest 5, as the Ruby track does,
# so keep this in step with the version in the Gemfile.
gem 'minitest', '~> 5.27'

# Minitest auto-loads plugins from every installed gem. Minitest 6's
# plugins would load Minitest 6 on top of Minitest 5, so turn this off.
# The runner registers the two plugins it uses (exercism and pride) itself.
ENV["MT_NO_PLUGINS"] = "1"

require "minitest/autorun"
require "minitest/pride_plugin"

require_relative "write_report"
require_relative "extract_metadata"
require_relative "extract_test_metadata"
require_relative "extract_standard_exception_error_message"
require_relative "extract_syntax_exception_error_message"
require_relative "extract_failure_error_message"

require_relative "../minitest_ext/exercism_plugin"
require_relative "../minitest_ext/exercism_reporter"
require_relative "../minitest_ext/minitest"

require_relative "../ext/kernel"

module TestRunner
  # This loads the test files. Minitest runs them when the process exits.
  class RunTests
    include Mandate

    initialize_with :exercise, :input_path, :output_path

    def call
      create_reporter!
      configure_minitest!
      load_test_files!
    end

    private
    def create_reporter!
      Minitest::ExercismReporter.init(exercise, output_path)
    end

    def configure_minitest!
      Minitest.extensions << "exercism"
      Minitest.extensions << "pride"
      Minitest::Test.use_order_dependent_tests!
      Minitest::PrideIO.pride!
    end

    def load_test_files!
      test_files.each do |test_file|
        load_test_file!(test_file)
      end
    end

    def load_test_file!(test_file)
      reporter.set_metadata(test_file, ExtractMetadata.(test_file))

      begin
        require test_file
      rescue StandardError, SyntaxError => e
        reporter.exception_raised!(e)
      end
    end

    memoize
    def test_files
      Dir.glob(File.join(input_path, "*_test.rb")).sort.
        reject { |test_file| test_file.end_with?("_benchmark_test.rb") }
    end

    def reporter = Minitest::ExercismReporter.instance
  end
end

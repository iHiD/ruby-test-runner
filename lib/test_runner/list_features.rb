module TestRunner
  class ListFeatures
    include Mandate

    TESTS = %i[results_per_test stdout stdout_per_test].freeze

    def call
      { tests: TESTS, programs: }
    end

    private
    def programs
      [RunProgram, *program_commands].filter_map do |command|
        command::FEATURE if command.const_defined?(:FEATURE, false)
      end
    end

    def program_commands
      RunProgram.constants(false).sort.map { |name| RunProgram.const_get(name) }.grep(Class)
    end
  end
end

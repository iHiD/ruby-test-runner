module TestRunner
  class RunProgram
    include Mandate

    TestRunner.autoload_commands(self, "#{__dir__}/run_program")

    ENTRY_FILE = "main.rb".freeze
    FEATURE = :stdout

    initialize_with :input_path

    def call
      enter_program_directory!
      CaptureOutput.(path, events)
      announce_features!
      TraceLines.(program, events)
      run_program!
    rescue Exception => e # rubocop:disable Lint/RescueException
      ReportError.(e, path, events)
    end

    private
    def enter_program_directory!
      $PROGRAM_NAME = path
      Dir.chdir(File.dirname(path))
    end

    def announce_features!
      features = ListFeatures.().flat_map { |group, names| names.map { |name| "#{group}.#{name}" } }
      events.record("launched", *features)
    end

    def run_program! = program.eval

    memoize
    def path = File.expand_path(ENTRY_FILE, input_path)

    memoize
    def events = Events.new

    memoize
    def program = RubyVM::InstructionSequence.compile_file(path)
  end
end

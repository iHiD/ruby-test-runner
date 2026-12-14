class ProjectRunner
  class RunScenario
    include Mandate

    ENTRY_FILE = "main.rb".freeze

    initialize_with :input_path, :scenario_file

    def call
      Dir.mktmpdir do |dir|
        @dir = dir
        exit_code = run_program

        {
          slug: File.basename(scenario_file, ".json"),
          exit_code:,
          timed_out: exit_code.nil?,
          stdout: read("stdout"),
          stderr: read("stderr"),
          commands:
        }
      end
    end

    private
    attr_reader :dir

    def run_program
      pid = Process.spawn(env, "ruby", ENTRY_FILE, chdir: input_path, out: "#{dir}/stdout", err: "#{dir}/stderr")
      Timeout.timeout(timeout_seconds) { Process.wait2(pid).last.exitstatus }
    rescue Timeout::Error
      Process.kill("KILL", pid)
      Process.wait(pid)
      nil
    end

    # The program was killed if it timed out, so its last line may be incomplete.
    def commands
      read("commands").lines.filter_map do |line|
        JSON.parse(line)
      rescue JSON::ParserError
        nil
      end
    end

    def env
      {
        "PROJECT_SCENARIO_FILE" => File.expand_path(scenario_file),
        "PROJECT_COMMANDS_FILE" => "#{dir}/commands"
      }
    end

    def read(name) = File.exist?("#{dir}/#{name}") ? File.read("#{dir}/#{name}") : ""
    def timeout_seconds = 5
  end
end

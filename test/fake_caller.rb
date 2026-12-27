require "timeout"

# Stands in for the caller of bin/run-program.sh: it makes the two pipes,
# starts the program, and answers each call as the test asks it to.
class FakeCaller
  Run = Struct.new(:lines, :stdout, :stderr, :exit_code) do
    def calls
      lines.reject { |line| line.start_with?("@") }.map do |line|
        name, number, *args = fields(line)
        [name, number.to_i, *args]
      end
    end

    def events(*names) = all_events.select { |event| names.empty? || names.include?(event[0]) }
    def features = events("launched").first.drop(1)
    def lines_with(*names) = lines.select { |line| !line.start_with?("@") || names.include?(line[/\A@(\w+)/, 1]) }

    private
    def all_events
      lines.select { |line| line.start_with?("@") }.map do |line|
        name, *rest = fields(line)
        [name.delete_prefix("@"), *rest]
      end
    end

    def fields(line)
      line.split("\t", -1).map do |field|
        field.gsub(/\\[\\tnr]/, "\\\\" => "\\", "\\t" => "\t", "\\n" => "\n", "\\r" => "\r")
      end
    end
  end

  def self.run(...) = new(...).run

  def self.run_code(code = nil, **)
    Dir.mktmpdir do |dir|
      FileUtils.copy_entry("#{__dir__}/fixtures/program_maze/input", dir)
      File.write("#{dir}/main.rb", code) if code

      run(dir, **)
    end
  end

  # stop_after_call names a call. Half a second after the caller
  # receives it, the caller sends the program TERM.
  def initialize(input_path, replies: {}, stop_after_call: nil)
    @input_path = input_path
    @replies = replies.transform_values { |reply| Array(reply) }
    @stop_after_call = stop_after_call
  end

  def run
    Dir.mktmpdir do |dir|
      @dir = dir
      File.mkfifo(calls_path)
      File.mkfifo(replies_path)

      @pid = Process.spawn(env, "bin/run-program.sh", input_path.to_s, out: "#{dir}/stdout", err: "#{dir}/stderr")
      lines = Timeout.timeout(30) { serve }
      exit_code = Process.wait2(pid).last.exitstatus

      Run.new(lines, File.read("#{dir}/stdout"), File.read("#{dir}/stderr"), exit_code)
    end
  end

  private
  attr_reader :input_path, :replies, :stop_after_call, :dir, :pid

  def serve
    lines = []
    File.open(calls_path, "r") do |calls|
      File.open(replies_path, "w") do |out|
        out.sync = true
        calls.each_line(chomp: true) do |line|
          lines << line
          out.puts(reply_to(line)) unless line.start_with?("@")
          stop_later! if line.split("\t").first == stop_after_call
        end
      rescue Errno::EPIPE
        nil
      end
    end
    lines
  end

  def stop_later!
    Thread.new do
      sleep 0.5
      Process.kill("TERM", pid)
    end
  end

  def reply_to(line)
    queue = replies[line.split("\t").first]
    return "ok\t" unless queue

    queue.size > 1 ? queue.shift : queue.first
  end

  def env = { "INTEROP_CALLS" => calls_path, "INTEROP_REPLIES" => replies_path }
  def calls_path = "#{dir}/calls"
  def replies_path = "#{dir}/replies"
end

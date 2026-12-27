require "test_helper"
require "fake_caller"
require "test_runner"

class RunProgramTest < Minitest::Test
  def test_calls_reach_the_caller_with_their_lines
    run = FakeCaller.run_code
    assert_equal 0, run.exit_code
    assert_equal [["program_started", 1], ["move", 3], ["move", 4], ["turn_left", 5], ["move", 6]], run.calls
  end

  def test_announces_its_features_first
    run = FakeCaller.run_code
    assert run.lines.first.start_with?("@launched\t")
    assert_includes run.features, "tests.results_per_test"
    assert_includes run.features, "programs.stdout"
  end

  def test_event_fields_are_escaped
    Dir.mktmpdir do |dir|
      FileUtils.touch("#{dir}/replies")
      env = { "INTEROP_CALLS" => "#{dir}/calls", "INTEROP_REPLIES" => "#{dir}/replies" }
      code = 'TestRunner::RunProgram::Events.new.record("printed", 3, nil, "a\tb\nc\\\\d\r")'
      system(env, "ruby", "-Ilib", "-rtest_runner", "-e", code)

      assert_equal "@printed\t3\t\ta\\tb\\nc\\\\d\\r\n", File.read("#{dir}/calls")
    end
  end

  def test_replies_reach_the_program
    run = FakeCaller.run_code(<<~RUBY, replies: { "can_move" => %W[ok\ttrue ok\ttrue ok\tfalse] })
      require_relative "maze"

      Maze.move while Maze.can_move?
      puts "Done"
    RUBY
    assert_equal 0, run.exit_code
    assert_equal(
      [["program_started", 1], ["can_move", 3], ["move", 3], ["can_move", 3], ["move", 3], ["can_move", 3]],
      run.calls
    )
    assert_equal "Done\n", run.stdout
  end

  def test_failed_call_stops_the_program
    run = FakeCaller.run_code(%(require_relative "maze"\n\nMaze.move\nMaze.move\n), replies: { "move" => "error\thit_wall" })
    assert_equal 1, run.exit_code
    assert_equal [["program_started", 1], ["move", 3]], run.calls
  end

  def test_program_that_never_loads_the_library
    run = FakeCaller.run_code(%(puts "Hello"\n))
    assert_equal 0, run.exit_code
    assert_equal "Hello\n", run.stdout
    assert_empty run.calls
  end

  def test_minitest_is_not_loaded
    run = FakeCaller.run_code(%(puts defined?(Minitest).inspect\n))
    assert_equal "nil\n", run.stdout
  end

  def test_the_students_own_method_leaves_the_librarys_alone
    run = FakeCaller.run_code(%(require_relative "maze"\n\ndef move = puts("Mine")\n\nmove\nMaze.move\n))
    assert_equal "Mine\n", run.stdout
    assert_equal [["program_started", 1], ["move", 6]], run.calls
  end

  def test_program_name
    run = FakeCaller.run_code(%(puts "main" if __FILE__ == $PROGRAM_NAME\n))
    assert_equal "main\n", run.stdout
  end

  def test_syntax_error
    run = FakeCaller.run_code(%(require_relative "maze"\n\nif true\n  Maze.move\n))
    assert_equal 1, run.exit_code
    assert_includes run.stderr, "main.rb:4: syntax error"
    assert_empty run.calls
  end
end

require "test_helper"
require "fake_caller"

class ReportErrorTest < Minitest::Test
  def test_feature
    assert_includes FakeCaller.run_code.features, "programs.structured_errors"
  end

  def test_prism_is_not_loaded_without_a_syntax_error
    run = FakeCaller.run_code(%(puts defined?(Prism).inspect\n))
    assert_equal "nil\n", run.stdout
  end

  def test_syntax_error
    run = FakeCaller.run_code(%(require_relative "maze"\n\nif true\n  Maze.move\n))
    assert_equal 1, run.exit_code
    assert_includes run.stderr, "main.rb:4: syntax error"
    assert_empty run.calls

    error = run.events("error_raised").first
    assert_equal(
      [
        "error_raised", "syntax", "3", "SyntaxError", "expected an `end` to close the conditional clause",
        "file", "main.rb", "start_column", "1", "end_line", "3", "end_column", "3", "raw"
      ],
      error[0..-2]
    )
    assert_includes error.last, "main.rb:4: syntax error"
    assert_empty run.events("error_frame_added")
  end

  def test_runtime_error
    run = FakeCaller.run_code(<<~RUBY)
      require_relative "maze"

      def average(total, count)
        total / count
      end

      Maze.move
      average(10, 0)
      Maze.move
    RUBY
    assert_equal 1, run.exit_code
    assert_equal [["program_started", 1], ["move", 7]], run.calls

    error = run.events("error_raised").first
    assert_equal(
      [
        "error_raised", "runtime", "4", "ZeroDivisionError", "divided by 0",
        "file", "main.rb", "start_column", "9", "end_line", "4", "end_column", "10", "raw"
      ],
      error[0..-2]
    )
    assert_equal error.last, run.stderr
    assert_includes error.last, "divided by 0 (ZeroDivisionError)"
    refute_includes error.last, "lib/test_runner"
    assert_equal(
      [["error_frame_added", "4", "main.rb", "average"], ["error_frame_added", "8", "main.rb", ""]],
      run.events("error_frame_added")
    )
  end

  def test_error_is_one_line_on_the_pipe
    run = FakeCaller.run_code(%(raise "Two\\nlines\\tand a tab"\n))
    assert_equal 1, run.lines_with("error_raised").grep(/\A@/).size
    assert_equal "Two\nlines\tand a tab", run.events("error_raised").first[4]
  end

  def test_error_comes_after_the_calls_before_it
    run = FakeCaller.run_code(%(require_relative "maze"\n\nMaze.move\nraise "Oops"\n))
    lines = run.lines_with("error_raised", "error_frame_added")
    assert_equal %W[program_started\t1 move\t3], lines.first(2)
    assert lines[2].start_with?("@error_raised\truntime\t4\tRuntimeError\tOops\t")
    assert_equal "@error_frame_added\t4\tmain.rb\t", lines[3]
  end

  def test_exit_is_not_an_error
    run = FakeCaller.run_code(%(require_relative "maze"\n\nMaze.move\nexit 3\n))
    assert_equal 3, run.exit_code
    assert_empty run.events("error_raised")
  end

  def test_failed_call_is_not_an_error
    run = FakeCaller.run_code(%(require_relative "maze"\n\nMaze.move\n), replies: { "move" => "error\thit_wall" })
    assert_equal 1, run.exit_code
    assert_empty run.events("error_raised")
  end

  def test_error_in_a_block_and_a_recursive_method
    run = FakeCaller.run_code(<<~RUBY)
      def count_down(number)
        raise ArgumentError, "Too low" if number.zero?

        count_down(number - 1)
      end

      [2].each { |number| count_down(number) }
    RUBY

    assert_equal %w[error_raised runtime 2 ArgumentError], run.events("error_raised").first.first(4)
    assert_equal(
      [
        ["error_frame_added", "2", "main.rb", "count_down"],
        ["error_frame_added", "4", "main.rb", "count_down"],
        ["error_frame_added", "4", "main.rb", "count_down"],
        ["error_frame_added", "7", "main.rb", ""],
        ["error_frame_added", "7", "main.rb", ""]
      ],
      run.events("error_frame_added")
    )
  end

  def test_error_raised_outside_the_students_file
    run = FakeCaller.run_code(%(require_relative "maze"\n\nInteger("x")\n))

    assert_equal %w[error_raised runtime 3 ArgumentError], run.events("error_raised").first.first(4)
    assert_equal [["error_frame_added", "3", "main.rb", ""]], run.events("error_frame_added")
  end

  def test_timeout
    run = FakeCaller.run_code(%(require_relative "maze"\n\nMaze.move\nloop {}\n), stop_after_call: "move")
    assert_nil run.exit_code
    assert_equal [["error_raised", "timeout", "4", "", "", "file", "main.rb"]], run.events("error_raised")
    assert_empty run.events("error_frame_added")
  end
end

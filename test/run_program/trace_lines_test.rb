require "test_helper"
require "fake_caller"

class TraceLinesTest < Minitest::Test
  def test_feature
    assert_includes FakeCaller.run_code.features, "programs.executed_lines"
  end

  def test_lines_and_the_changes_each_one_made
    run = trace(<<~RUBY)
      require_relative "maze"

      steps = 0
      while steps < 2
        Maze.move
        steps += 1
      end
      puts steps
    RUBY
    assert_equal(
      [
        "@line_started\t1",
        "program_started\t1",
        "@line_started\t3",
        "@variable_changed\t3\tsteps\t0",
        "@line_started\t4",
        "@line_started\t5",
        "move\t5",
        "@line_started\t6",
        "@variable_changed\t6\tsteps\t1",
        "@line_started\t5",
        "move\t5",
        "@line_started\t6",
        "@variable_changed\t6\tsteps\t2",
        "@line_started\t8"
      ],
      run
    )
  end

  def test_block_on_one_line_stays_on_its_line
    run = trace(%(require_relative "maze"\n\n2.times { Maze.move }\nMaze.move\n))
    assert_equal ["@line_started\t3", "move\t3", "move\t3", "@line_started\t4", "move\t4"], run.drop(2)
  end

  def test_method_result_names_the_calling_line
    run = trace(<<~RUBY)
      def walk(steps)
        total = steps * 2
        total += 1
      end

      x = walk(2)
      x.succ
    RUBY
    assert_equal(
      [
        "@line_started\t1",
        "@line_started\t6",
        "@variable_changed\t1\tsteps\t2",
        "@line_started\t2",
        "@variable_changed\t2\ttotal\t4",
        "@line_started\t3",
        "@variable_changed\t3\ttotal\t5",
        "@variable_changed\t6\tx\t5",
        "@line_started\t7"
      ],
      run
    )
  end

  def test_last_line_of_the_program
    assert_equal ["@line_started\t1", "@variable_changed\t1\tx\t1"], trace("x = 1\n")
  end

  def test_last_line_before_an_error_or_a_failed_exit
    assert_equal ["@line_started\t1", "@variable_changed\t1\tx\t1", "@line_started\t2"], trace(%(x = 1\ny = 2; raise "Oops"\n))
    assert_equal ["@line_started\t1"], trace("x = 1; exit 1\n")
  end

  def test_block_with_a_parameter_and_its_own_variable
    run = trace(<<~RUBY)
      total = 0
      [5, 5].each do |number|
        double = number * 2
        total += double
      end
    RUBY
    assert_equal(
      [
        "@line_started\t1",
        "@variable_changed\t1\ttotal\t0",
        "@line_started\t2",
        "@variable_changed\t2\tnumber\t5",
        "@line_started\t3",
        "@variable_changed\t3\tdouble\t10",
        "@line_started\t4",
        "@variable_changed\t4\ttotal\t10",
        "@variable_changed\t2\tnumber\t5",
        "@line_started\t3",
        "@variable_changed\t3\tdouble\t10",
        "@line_started\t4",
        "@variable_changed\t4\ttotal\t20"
      ],
      run
    )
  end

  def test_block_run_by_one_of_the_students_methods
    run = trace(<<~RUBY)
      def each_step
        yield 7
      end

      x = 1
      each_step { |n| x += n }
      x.succ
    RUBY
    assert_equal(
      [
        "@line_started\t1",
        "@line_started\t5",
        "@variable_changed\t5\tx\t1",
        "@line_started\t6",
        "@line_started\t2",
        "@variable_changed\t6\tn\t7",
        "@variable_changed\t6\tx\t8",
        "@line_started\t7"
      ],
      run
    )
  end

  def test_lines_stop_at_the_limit
    run = FakeCaller.run_code(<<~RUBY)
      require_relative "maze"

      total = 0
      20_000.times do |number|
        total += number
      end
      Maze.move
    RUBY
    assert_equal 0, run.exit_code
    assert_equal 10_000, run.events("line_started").size
    assert_equal ["@lines_stopped\t5", "move\t7"], run.lines.last(2)
  end

  def test_long_values_are_cut
    assert_equal 100, FakeCaller.run_code(%(text = "a" * 500\n)).events("variable_changed").last[3].size
  end

  def test_values_with_new_lines_stay_on_one_line
    assert_equal ["@line_started\t1", "@variable_changed\t1\ttext\t\"a\\\\nb\\\\tc\""], trace(%(text = "a\\nb\\tc"\n))
  end

  private
  def trace(code)
    FakeCaller.run_code(code).lines_with("line_started", "variable_changed")
  end
end

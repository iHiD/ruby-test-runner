require "test_helper"
require "fake_caller"

class CaptureOutputTest < Minitest::Test
  def test_feature
    assert_includes FakeCaller.run_code.features, "programs.stdout_per_line"
  end

  def test_stdout_events
    run = FakeCaller.run_code(<<~RUBY)
      require_relative "maze"

      def report(text)
        $stdout.puts text
      end

      puts "Hello"
      Maze.move
      print "ab"
      report "Done"
    RUBY
    assert_equal "Hello\nabDone\n", run.stdout
    assert_equal(
      [
        "program_started\t1",
        "@stdout_written\t7\tHello\\n",
        "move\t8",
        "@stdout_written\t9\tab",
        "@stdout_written\t4\tDone\\n"
      ],
      run.lines_with("stdout_written")
    )
  end

  def test_output_that_is_not_valid_text
    run = FakeCaller.run_code(%($stdout.write("a\\xFFb")\n))
    assert_equal [["stdout_written", "1", "a\uFFFDb"]], run.events("stdout_written")
  end

  def test_output_with_tabs_and_several_lines_is_one_event
    run = FakeCaller.run_code(%(print "a\\tb\\nc\\\\d\\n"\n))
    assert_equal ["@stdout_written\t1\ta\\tb\\nc\\\\d\\n"], run.lines_with("stdout_written").grep(/\A@/)
    assert_equal [["stdout_written", "1", "a\tb\nc\\d\n"]], run.events("stdout_written")
  end
end

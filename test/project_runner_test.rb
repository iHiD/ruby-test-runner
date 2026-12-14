require "test_helper"
require "project_runner"

class ProjectRunnerTest < Minitest::Test
  def test_solved
    scenario = run_maze
    assert_equal "maze-1", scenario["slug"]
    assert_equal 0, scenario["exit_code"]
    refute scenario["timed_out"]
    assert_equal(
      [
        { "name" => "move", "line" => 3 },
        { "name" => "move", "line" => 4 },
        { "name" => "turn_left", "line" => 5 },
        { "name" => "move", "line" => 6 },
        { "name" => "move", "line" => 7 }
      ],
      scenario["commands"]
    )
  end

  def test_illegal_move
    scenario = run_maze(%(require_relative "maze"\n\nmove\nturn_left\nmove\nmove\n))
    assert_equal 1, scenario["exit_code"]
    assert_equal(
      [
        { "name" => "move", "line" => 3 },
        { "name" => "turn_left", "line" => 4 },
        { "name" => "move", "line" => 5, "error" => "hit_wall" }
      ],
      scenario["commands"]
    )
  end

  def test_output
    scenario = run_maze(%(require_relative "maze"\n\nputs "Hello"\nmove\n))
    assert_equal "Hello\n", scenario["stdout"]
    assert_equal [{ "name" => "move", "line" => 4 }], scenario["commands"]
  end

  def test_syntax_error
    scenario = run_maze("move(\n")
    assert_equal 1, scenario["exit_code"]
    assert_includes scenario["stderr"], "main.rb:1: syntax error"
    assert_empty scenario["commands"]
  end

  def test_timeout
    ProjectRunner::RunScenario.any_instance.stubs(:timeout_seconds).returns(0.5)

    scenario = run_maze(%(require_relative "maze"\n\nmove\nloop {}\n))
    assert_nil scenario["exit_code"]
    assert scenario["timed_out"]
    assert_equal [{ "name" => "move", "line" => 3 }], scenario["commands"]
  end

  private
  def run_maze(code = nil)
    Dir.mktmpdir do |dir|
      FileUtils.copy_entry("#{__dir__}/fixtures/project_maze/input", dir)
      File.write("#{dir}/main.rb", code) if code

      ProjectRunner.(dir, dir)
      results = JSON.parse(File.read("#{dir}/results.json"))
      assert_equal 1, results["version"]
      assert_equal 1, results["scenarios"].size
      results["scenarios"].first
    end
  end
end

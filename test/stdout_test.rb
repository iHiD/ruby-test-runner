require "test_helper"

class StdoutTest < Minitest::Test
  def test_printing_is_reported_per_test
    tests = run_fixture(:stdout)["tests"].to_h { |test| [test["name"], test] }

    assert_equal(
      %(puts hello\nprint hello\ndebug hello\nprintf hello\nwrite hello\n{pp: "hello"}\n"hello"\n),
      tests["Printing"]["output"]
    )
    refute tests["No printing"].key?("output")
    assert_equal "Before the failure\n", tests["Printing before a failure"]["output"]
    assert_equal "fail", tests["Printing before a failure"]["status"]
  end

  def test_assert_output_still_works
    test = run_fixture(:stdout)["tests"].find { |t| t["name"] == "Assert output" }
    assert_equal "pass", test["status"]
    assert_equal "debug hi\n", test["output"]
  end

  def test_printing_elsewhere_is_not_reported
    results = run_fixture(:stdout)
    refute results["tests"].find { |t| t["name"] == "Printing elsewhere" }.key?("output")
    refute_includes results.to_json, "STDOUT constant"
    refute_includes results.to_json, "standard error"
    refute_includes results.to_json, "child process"
  end

  def test_the_whole_run_is_reported_as_one_block
    stdout = run_fixture(:stdout)["stdout"]
    assert stdout.start_with?("Printed while the file loads\ndebug hi\naaaa")
    assert stdout.end_with?("a\n\n...Output was truncated. Please limit to 500 chars...")
  end

  def test_a_run_that_prints_nothing_has_no_block
    refute run_fixture(:pass).key?("stdout")
  end

  def test_printing_before_an_error_is_reported
    results = run_code("puts 'Loading'\nundefined_thing\n")
    assert_equal "error", results["status"]
    assert_equal "Loading\n", results["stdout"]
  end

  def test_long_output_is_cut
    test = run_fixture(:stdout)["tests"].find { |t| t["name"] == "Long output" }
    assert_equal %(#{'a' * 500}\n\n...Output was truncated. Please limit to 500 chars...), test["output"]
  end

  private
  def run_code(test_code)
    Dir.mktmpdir do |dir|
      File.write("#{dir}/some_test.rb", test_code)
      system("bin/run.sh some #{dir} #{dir}", out: File::NULL, err: File::NULL)
      JSON.parse(File.read("#{dir}/results.json"))
    end
  end
end

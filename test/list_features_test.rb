require "test_helper"
require "test_runner"

class ListFeaturesTest < Minitest::Test
  def test_tests
    assert_equal %i[results_per_test stdout stdout_per_test], TestRunner::ListFeatures.()[:tests]
  end

  def test_programs
    assert_includes TestRunner::ListFeatures.()[:programs], :stdout
  end

  def test_a_test_run_reports_them
    expected = JSON.parse(TestRunner::ListFeatures.().to_json)
    assert_equal expected, run_fixture(:pass)["features"]
  end
end

require 'mandate'
require 'json'
require 'timeout'
require 'tmpdir'

require_relative "project_runner/run_scenario"

class ProjectRunner
  include Mandate

  initialize_with :input_path, :output_path

  def call
    File.write("#{output_path}/results.json", "#{json}\n")
  end

  private
  def json
    { version: 1, scenarios: }.to_json
  end

  def scenarios
    Dir.glob(File.join(input_path, "scenarios", "*.json")).map do |scenario_file|
      RunScenario.(input_path, scenario_file)
    end
  end
end

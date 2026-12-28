class TestRunner
  class WriteReport
    include Mandate

    FEATURES = { tests: %w[results_per_test structured_errors] }.freeze

    def initialize(path, status, tests: [], message: nil, errors: nil)
      @path = path
      @status = status
      @tests = tests
      @message = message
      @errors = errors
    end

    def call
      File.write("#{path}/results.json", "#{json}\n")
    end

    private
    attr_reader :path, :status, :message, :errors, :tests

    def json
      {
        features: FEATURES,
        status:,
        message:,
        errors:,
        tests:
      }.reject { |key, value| key == :errors && value.nil? }.to_json
    end
  end
end

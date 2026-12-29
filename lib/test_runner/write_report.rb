module TestRunner
  class WriteReport
    include Mandate

    def initialize(path, status, tests: [], message: nil, stdout: "")
      @path = path
      @status = status
      @tests = tests
      @message = message
      @stdout = stdout
    end

    def call
      File.write("#{path}/results.json", "#{json}\n")
    end

    private
    attr_reader :path, :status, :message, :tests, :stdout

    def json
      {
        features: ListFeatures.(),
        status:,
        message:,
        tests:
      }.merge(printed).to_json
    end

    def printed = stdout.empty? ? {} : { stdout: TruncateOutput.(stdout) }
  end
end

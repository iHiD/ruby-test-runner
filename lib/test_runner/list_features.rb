module TestRunner
  class ListFeatures
    include Mandate

    TESTS = %i[results_per_test stdout stdout_per_test].freeze

    def call
      { tests: TESTS, programs: }
    end

    private
    def programs = []
  end
end

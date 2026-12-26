module TestRunner
  class TruncateOutput
    include Mandate

    LIMIT = 500

    initialize_with :output

    def call
      return output if output.length <= LIMIT

      %(#{output[0, LIMIT]}\n\n...Output was truncated. Please limit to #{LIMIT} chars...)
    end
  end
end

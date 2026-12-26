require 'mandate'
require 'json'

module TestRunner
  def self.autoload_commands(namespace, dir)
    Dir["#{dir}/*.rb"].each do |file|
      namespace.autoload(File.basename(file, ".rb").split("_").map(&:capitalize).join.to_sym, file)
    end
  end

  autoload_commands(self, "#{__dir__}/test_runner")
end

require "rake/extensiontask"
require "rspec/core/rake_task"

Rake::ExtensionTask.new("pdqhash") do |ext|
  ext.lib_dir = "lib/pdqhash"
end

RSpec::Core::RakeTask.new(:spec)

task spec: :compile
task default: :spec

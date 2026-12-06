require_relative "lib/pdqhash/version"

Gem::Specification.new do |spec|
  spec.name = "pdqhash"
  spec.version = PdqHash::VERSION
  spec.authors = ["Hardcover"]
  spec.summary = "PDQ perceptual image hashes, wrapping Meta's reference C++"
  spec.homepage = "https://github.com/hardcoverapp/pdqhash-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.files = Dir["lib/**/*.rb", "ext/**/*.{rb,cpp,h}", "ext/**/{LICENSE,REVISION}", "LICENSE", "NOTICE", "README.md"]
  spec.extensions = ["ext/pdqhash/extconf.rb"]
  spec.require_paths = ["lib"]
  spec.metadata["rubygems_mfa_required"] = "true"
end

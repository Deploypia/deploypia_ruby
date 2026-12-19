require_relative "lib/deploypia/version"

Gem::Specification.new do |s|
  s.name = "deploypia"
  s.version = Deploypia::VERSION
  s.summary = "Deploypia Storage SDK for Ruby"
  s.description = "Upload, list, move and delete files, build resized picture links and make browser upload tokens. Standard library only."
  s.authors = ["Deploypia"]
  s.license = "MIT"
  s.homepage = "https://docs.deploypia.com"
  s.required_ruby_version = ">= 2.7"
  s.files = Dir["lib/**/*.rb"] + ["LICENSE", "README.md", "CHANGELOG.md"]
  s.metadata["source_code_uri"] = "https://github.com/Deploypia/deploypia_ruby"
end

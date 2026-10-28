# frozen_string_literal: true

require "spec_helper"
require "open3"
require "tmpdir"
require "rubygems/package"
require "rubygems/user_interaction"

RSpec.describe "installed package verification" do
  let(:directory) { Dir.mktmpdir("browser-package-identity-") }
  let(:artifact) { File.join(directory, "fixture.gem") }
  let(:verifier) { File.expand_path("../../bin/verify-package", __dir__) }

  after { FileUtils.remove_entry(directory) }

  def build_artifact(name:, version:)
    specification = Gem::Specification.new do |spec|
      spec.name = name
      spec.version = version
      spec.summary = "Offline identity fixture"
      spec.authors = [ "Fixture" ]
      spec.license = "MIT"
    end
    Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) do
      Gem::Package.build(specification, false, false, artifact)
    end
  end

  def verify
    Open3.capture3(RbConfig.ruby, verifier, artifact)
  end

  it "rejects another gem before attempting installation" do
    build_artifact(name: "other-browser-fixture", version: RubyLLM::Browser::VERSION)
    stdout, stderr, status = verify

    expect(status).not_to be_success
    expect(stderr).to include("Artifact name does not match ruby_llm-browser")
    expect(stdout).not_to include("SHA256=", "PACKAGE_PASS")
  end

  it "rejects an older release rather than qualifying it as the current candidate" do
    build_artifact(name: "ruby_llm-browser", version: "0.4.4")
    stdout, stderr, status = verify

    expect(status).not_to be_success
    expect(stderr).to include("Artifact version does not match #{RubyLLM::Browser::VERSION}")
    expect(stdout).not_to include("SHA256=", "PACKAGE_PASS")
  end

  it "rejects a corrupt archive without attempting installation" do
    File.write(artifact, "not a gem")
    stdout, stderr, status = verify

    expect(status).not_to be_success
    expect(stderr).to include("Artifact is not a readable gem")
    expect(stdout).not_to include("SHA256=", "PACKAGE_PASS")
  end
end

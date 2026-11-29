# frozen_string_literal: true

require "yaml"

RSpec.describe "Release workflow" do # rubocop:disable RSpec/DescribeClass
  workflow_path = File.expand_path("../.github/workflows/release.yml", __dir__)

  let(:job) { YAML.safe_load_file(workflow_path).dig("jobs", "release") }

  it "installs and runs the bundle frozen to the lockfile in every step" do
    expect(job.dig("env", "BUNDLE_FROZEN")).to eq("true")
    expect(job["steps"].filter_map { |step| step.dig("env", "BUNDLE_FROZEN") }).to all(eq("true"))
  end
end

# frozen_string_literal: true

require "fileutils"
require "open3"
require "openssl"
require "tmpdir"
require "yaml"

RSpec.describe "Bundler Audit workflow" do # rubocop:disable RSpec/DescribeClass
  workflow_path = File.expand_path("../.github/workflows/bundler-audit.yml", __dir__)
  step_name = "Check that certs/kpumuk.pem is valid for at least 30 more days"

  def run_step(script, not_after)
    key = OpenSSL::PKey::RSA.new(2048)
    cert = OpenSSL::X509::Certificate.new
    cert.version = 2
    cert.serial = 1
    cert.subject = cert.issuer = OpenSSL::X509::Name.parse("/CN=kpumuk/DC=kpumuk/DC=info")
    cert.public_key = key.public_key
    cert.not_before = Time.now.utc - 86_400
    cert.not_after = not_after
    cert.sign(key, OpenSSL::Digest.new("SHA256"))

    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, "certs"))
      File.write(File.join(dir, "certs", "kpumuk.pem"), cert.to_pem)
      stdout, status = Open3.capture2e("bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", script, chdir: dir)
      {status: status, output: stdout}
    end
  end

  let(:script) do
    steps = YAML.safe_load_file(workflow_path).dig("jobs", "signing-certificate", "steps")
    steps.find { |step| step["name"] == step_name }.fetch("run")
  end

  it "passes for a certificate valid for more than 30 days" do
    result = run_step(script, Time.now.utc + (31 * 86_400))

    expect(result[:status]).to be_success
  end

  {"expires within 30 days" => 29 * 86_400, "has already expired" => -86_400}.each do |description, offset|
    it "fails with an annotation when the certificate #{description}" do
      result = run_step(script, Time.now.utc + offset)

      expect(result[:status]).not_to be_success
      expect(result[:output]).to include("::error file=certs/kpumuk.pem::Gem signing certificate expires within 30 days")
    end
  end
end

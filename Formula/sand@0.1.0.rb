class SandAT010 < Formula
  desc "Ephemeral GitHub Actions runners in Tart virtual machines"
  homepage "https://github.com/sebdroid/sand"
  url "https://github.com/sebdroid/sand/releases/download/v0.1.0/sand-macos-arm64"
  version "0.1.0"
  sha256 "4f5d3cf8d23b386c0f1ca8e1079f3ee30a2fdee5d7f55d2988f06ac284665343"
  license "MIT"

  keg_only :versioned_formula

  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on "openai/tools/tart"

  def install
    bin.install "sand-macos-arm64" => "sand"
  end

  test do
    key = testpath/"github-app.pem"
    key.write "placeholder"
    chmod 0600, key
    (testpath/"sand.yml").write <<~YAML
      github:
        - clientId: Iv23liExampleClient0
          privateKeyPath: #{key}
          organizations: [example-org]
      runnerTypes:
        - name: macos-26
          vm:
            source: { type: oci, image: ghcr.io/cirruslabs/macos-tahoe-base:latest }
            guest: macos
    YAML
    assert_match "Config is valid", shell_output("#{bin}/sand validate --config #{testpath}/sand.yml")

    rm key
    assert_match "Private key not found", shell_output("#{bin}/sand validate --config #{testpath}/sand.yml", 1)
  end
end

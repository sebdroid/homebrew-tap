class SandAT011 < Formula
  desc "Ephemeral GitHub Actions runners in Tart virtual machines"
  homepage "https://github.com/sebdroid/sand"
  url "https://github.com/sebdroid/sand/releases/download/v0.1.1/sand-macos-arm64"
  sha256 "bc3d74baa17139bd46af4ab529e03e8ecd48ffa7d67a2747f595db0e9fc25439"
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

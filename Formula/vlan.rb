# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.13.0"
  license "MIT"

  # "vlan update" checks the programs with these before it gives them to the service.
  resource "sums" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/SHA256SUMS"
    sha256 "b9896109e20d41cecc3e1bd7bdc448eed9ec44c3435f7b6251d2007f7fadf265"
  end

  resource "signature" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/SHA256SUMS.sig"
    sha256 "1b5869e8c2c9e2ec2fbe3b2b1abe44a6ab5765903bb931d8d24a0dd6d9c55aa7"
  end

  on_macos do
    resource "vlan-app" do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-app-darwin.tar.gz"
      sha256 "388a1837ae6e1e605fa452244024ac815840804fa0bb03b1c6f4c19546b41cf4"
    end

    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-darwin-arm64"
      sha256 "15a16fc6baf39a7ba3bdfb308d2853bd633221aada794fa33fa5972b6c171217"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-ui-darwin-arm64"
        sha256 "f954cd94aa257cb974457e2c8b87e889bb85da3a4dac94cd6a7ebcc9b6798f73"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-darwin-amd64"
      sha256 "449ba0adeb3135a745c7713e24c1c69a9582421c9ba150c320133b7ba40d4f99"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-ui-darwin-amd64"
        sha256 "4c00c40cc8dd8e23fc41a051dd51d535b8b99494b505113ec9324a7dca46e758"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-linux-arm64"
      sha256 "496de08bf4e4efab80181b74063ca3dc30206386afbf6e58749161145a604dd0"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.0/vlan-linux-amd64"
      sha256 "4157fb1e68a541285bfa101cd886207be91aad379b8a868e8d90f30ab0e8e015"
    end
  end

  def install
    bin.install Dir["vlan-*"].first => "vlan"
    resource("sums").stage { pkgshare.install "SHA256SUMS" }
    resource("signature").stage { pkgshare.install "SHA256SUMS.sig" }
    return unless OS.mac?

    resource("vlan-ui").stage { bin.install Dir["vlan-ui-*"].first => "vlan-ui" }
    # Homebrew enters the only directory of an archive.
    resource("vlan-app").stage { (prefix/"VLAN.app").install "Contents" }
  end

  def caveats
    # On Linux, sudo does not look for commands in the directory of Homebrew.
    command = OS.mac? ? "vlan" : "#{opt_bin}/vlan"
    text = <<~EOS
      To add this device to a virtual LAN, run this in an empty directory:
        vlan init node SERVER-KEY@ADDRESS
        sudo #{command} service install

      The background service runs a copy of its own, which only administrators can
      change. "brew upgrade" does not update that one. This updates everything:
        brew upgrade vlan && sudo #{command} update
    EOS
    return text unless OS.mac?

    text + <<~EOS

      To have VLAN.app, which shows the connections, among your applications:
        ln -s #{opt_prefix}/VLAN.app /Applications/
    EOS
  end

  test do
    assert_match "vlan v#{version}, commit", shell_output("#{bin}/vlan version")
  end
end

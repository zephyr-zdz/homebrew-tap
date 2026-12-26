# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.9.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.9.0/vlan-darwin-arm64"
      sha256 "b6df1234a8d559fb052284b28effda902250b68e3eb2f8be7ed3f060b8c49054"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.9.0/vlan-ui-darwin-arm64"
        sha256 "7007b5fd560c535bce1e47251f2b992becaee82316c7fe4d30f1f0c3d6820844"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.9.0/vlan-darwin-amd64"
      sha256 "5fa9d14f73de00fd0f2ec81aac43a5ce7aba47967d98e540117c3a62242139b7"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.9.0/vlan-ui-darwin-amd64"
        sha256 "0106303ac7a014d5662e4892d2a72cdcc6c586c790f3d3734056562b891622c9"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.9.0/vlan-linux-arm64"
      sha256 "f2f0148c4d8fa2986568b8305e7c70a72f6b3eb0702ca3c4d151025cd407571e"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.9.0/vlan-linux-amd64"
      sha256 "b166fd434dd1f2c0da2d7f3ab8cd0ea3ff15f39e9a18cf6d11a564c561aae982"
    end
  end

  def install
    bin.install Dir["vlan-*"].first => "vlan"
    return unless OS.mac?

    resource("vlan-ui").stage { bin.install Dir["vlan-ui-*"].first => "vlan-ui" }
  end

  def caveats
    <<~EOS
      To add this device to a virtual LAN, run this in an empty directory:
        vlan init node SERVER-KEY@ADDRESS
        sudo vlan service install

      The background service runs a copy of its own, which only administrators can
      change. "brew upgrade" does not update that one. This does:
        sudo vlan update
    EOS
  end

  test do
    assert_match "vlan v#{version}, commit", shell_output("#{bin}/vlan version")
  end
end

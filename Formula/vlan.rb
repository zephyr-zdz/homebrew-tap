# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.8.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.8.0/vlan-darwin-arm64"
      sha256 "5d308e9e35ee4009e3af6af5d219708e6b9452a5f657b64caae0479252ff53fd"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.8.0/vlan-ui-darwin-arm64"
        sha256 "bfc69b2fe0474925d548615b2edf8c5402c281ef155a01ebadb5407f163b4054"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.8.0/vlan-darwin-amd64"
      sha256 "cfe160b401e824743780a5b6a10625152ae5d16259e5fd1f0386370cfde17154"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.8.0/vlan-ui-darwin-amd64"
        sha256 "d9d374d3e69b5067fbe4e6434ea9571aa300d6d11138fd2f7dcf6abfce004ce3"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.8.0/vlan-linux-arm64"
      sha256 "95cd55eafd9863bb9b171d76797df705aa3c7929c71c350fc6e71fae97b341e4"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.8.0/vlan-linux-amd64"
      sha256 "51f154b41b35270977a8889bf6ec5ef348630cfad0306eb6760a0609f7e1ac42"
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

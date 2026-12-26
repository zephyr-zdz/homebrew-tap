# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.5.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.5.0/vlan-darwin-arm64"
      sha256 "653eeff59630256b06833cfab54a824b6bbe597b4669a75a37558b3815fe6991"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.5.0/vlan-ui-darwin-arm64"
        sha256 "69ab04bfced35f0db15af3c41e6accbd9edec1372fc84193c8aeda7f934153e6"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.5.0/vlan-darwin-amd64"
      sha256 "99f16110ca4551aa56b3bae79bf533e37712aef1758945092cee96f4196c69b5"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.5.0/vlan-ui-darwin-amd64"
        sha256 "0773911b316c921f56ccd0391ead4c250cba12aa9fa568996a36146d7bf6ef94"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.5.0/vlan-linux-arm64"
      sha256 "8db568cbe97ff77a5b8ec7761d79dccf52433099dbf96c4ceee78868f598dd9b"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.5.0/vlan-linux-amd64"
      sha256 "12745c4893d994e4c43593707860b856777e090a25d5f2de170cebcc646662e6"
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
    assert_match "vlan, commit", shell_output("#{bin}/vlan version")
  end
end

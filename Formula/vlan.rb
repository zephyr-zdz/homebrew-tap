# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.4.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.4.0/vlan-darwin-arm64"
      sha256 "455f5c80614bdab6e66381d92b1e0a98b170cb92461a34d48ce6cccfcf01182a"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.4.0/vlan-ui-darwin-arm64"
        sha256 "e62614c86896784f24d1f35f00e6d011dcd3afe1f6552de4b1c3382ced696d51"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.4.0/vlan-darwin-amd64"
      sha256 "cc4f89693366456a5911272a1c3e15d605faec548d54a48a153804be35f11fba"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.4.0/vlan-ui-darwin-amd64"
        sha256 "ac6c8d21bdf283a42dfa131f704367b0cc450c3fa4ed74094e1c22625473c1c5"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.4.0/vlan-linux-arm64"
      sha256 "98cbc7408c796893dfd91af658ebba53f1fbd1ff379c68ee817423f9f45e9548"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.4.0/vlan-linux-amd64"
      sha256 "894aeb8694672b327c0d90e628d0655869523276da2e4236954ca948f4fc6981"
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

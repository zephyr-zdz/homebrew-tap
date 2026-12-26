# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.7.1"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.7.1/vlan-darwin-arm64"
      sha256 "c7f161125dd6e9c0e597f356aaffb58876173bda0e5cdbe017b086d0f1d82c16"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.7.1/vlan-ui-darwin-arm64"
        sha256 "ed8edc380f295174490c09a0cce570f33753d1ffb0d3eedafe548c0707a01eee"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.7.1/vlan-darwin-amd64"
      sha256 "96754d06bd6ca69d435fe361366f161d071fbf10b6ca3c078650d6b19e5b9b3b"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.7.1/vlan-ui-darwin-amd64"
        sha256 "425ff9044a09d0cacaa1c7bab30f9f5a18c638951e5d1239475845c62912178a"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.7.1/vlan-linux-arm64"
      sha256 "d6136b8230fff75717c42afcda031e0c3bdbe28e3b170632cc110d301a8c03ae"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.7.1/vlan-linux-amd64"
      sha256 "026f12349a1b396f7905eaff080c62ae3ad43cd55b5d79f6704a963a8901b929"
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

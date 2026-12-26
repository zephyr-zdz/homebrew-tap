# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.6.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.6.0/vlan-darwin-arm64"
      sha256 "5c174cdc0fe11e9e601dbd5ac3ff289ef503478bfb7e09e19ccfb440eacc545d"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.6.0/vlan-ui-darwin-arm64"
        sha256 "7a3e0d23e40d638492bfa9b1a3cee9433f2171c249ae98fcb2990c6aa810d25a"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.6.0/vlan-darwin-amd64"
      sha256 "7af2559f55b8992afb7631de3e8ba18b43d9c5246d6b26a191618a410620b082"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.6.0/vlan-ui-darwin-amd64"
        sha256 "8fbb11f19f8359a1ce46a885af6244c25ed740601231ed3abbd18b3df42784fb"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.6.0/vlan-linux-arm64"
      sha256 "9394e94e948e0dabf17590ba327fe2fb7dc7c51c217460ef5e054d4fa7efaac9"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.6.0/vlan-linux-amd64"
      sha256 "756dd27a82e4c5dbf116c57d870ccc5b569a6dd98ecb85c43cf84a406e046e1c"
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

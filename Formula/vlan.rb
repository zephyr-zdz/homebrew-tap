# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.11.0"
  license "MIT"

  # "vlan update" checks the programs with these before it gives them to the service.
  resource "sums" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/SHA256SUMS"
    sha256 "6e66028da9ef5425abc7be5967722886a60beeb139897b9b976f682d744c819e"
  end

  resource "signature" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/SHA256SUMS.sig"
    sha256 "8db1e178815016cef9d26c766a5681f97ac8bff65707df93d38ca564e195b077"
  end

  on_macos do
    resource "vlan-app" do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-app-darwin.tar.gz"
      sha256 "ce090fc2ee78912a3986c8810b1b41b61551e2c2c48d6ceaf47f1bd281a6d2f3"
    end

    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-darwin-arm64"
      sha256 "06efe5bc77b568ed24478b48938f1779d2b651bc7eb938dc0ba036b0838dee6c"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-ui-darwin-arm64"
        sha256 "316f6a05413d14ed50fa81a609ee63a31fa8822ae6fd87513da8389612d98c79"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-darwin-amd64"
      sha256 "dddbd842bdbdcf6a3780c9b20db6c9af9847ea264ee3a3746350c490f9e9ee8f"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-ui-darwin-amd64"
        sha256 "8e1526ae3fc1f49badfaf329b6241b2deb24b926b9ca5090105da70b99b1cd9e"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-linux-arm64"
      sha256 "e193bb90a042802d92f0291d818dd68726c27032a515c6a058e451b468f269af"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.11.0/vlan-linux-amd64"
      sha256 "0a4b536799e5aaabe2d1731f6c846db0f7b4d1ebf2ac87171325830bc033c5d6"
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
        sudo vlan service install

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

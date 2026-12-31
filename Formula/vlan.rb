# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.13.1"
  license "MIT"

  # "vlan update" checks the programs with these before it gives them to the service.
  resource "sums" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/SHA256SUMS"
    sha256 "11770ac08a539483db90f7acdca7b12623dcd74fdff8e11d5ba9fd83bfccc1a8"
  end

  resource "signature" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/SHA256SUMS.sig"
    sha256 "4de34a37dd079da969d8a833a70152e43670604f9e380fa688154c774f9dcbea"
  end

  on_macos do
    resource "vlan-app" do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-app-darwin.tar.gz"
      sha256 "feddf75494b7cb4c25d4ea92c886043863e5a32a9008811baf4c9d6337ed732d"
    end

    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-darwin-arm64"
      sha256 "25bc9ff5d8e6b31895b5321ae55eb3649bcfe30d212488aa745e7d3450759495"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-ui-darwin-arm64"
        sha256 "8409b06a74bf625daa7ca720e64d959b7db0d360992aea92240bf4b5eee5b14a"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-darwin-amd64"
      sha256 "827507df4132874119232a5e99134a4372eb0cd99d971184aab65a86d71d825d"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-ui-darwin-amd64"
        sha256 "b611fccfc98390192168b02e59ed78a8e1796ec5b1e7e1746bd4840acb756f75"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-linux-arm64"
      sha256 "bff76cf510fc87ce8554f6d59ce5e8117f668c501869987e288936ae1a77cd1d"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.13.1/vlan-linux-amd64"
      sha256 "ef2dd4ce8670b95f83427bdb499406005aff593d3447a82d8ead87f50aff8b49"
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

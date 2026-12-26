# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.10.0"
  license "MIT"

  # "vlan update" checks the programs with these before it gives them to the service.
  resource "sums" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/SHA256SUMS"
    sha256 "f0abbcf47c2ba9af519744c60e803fbb1bd12abcc7b42e986bffa5f0e4a08104"
  end

  resource "signature" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/SHA256SUMS.sig"
    sha256 "aa7c54e2e5603536b218e244403fc34249ccf1898a8589680e831024b9a81f7c"
  end

  on_macos do
    resource "vlan-app" do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-app-darwin.tar.gz"
      sha256 "528c6cbbff0725427bdcb50dae764a906e5aed881a4dab26f94f7f08f00a5b07"
    end

    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-darwin-arm64"
      sha256 "4d4968a4cab1f13e2ce9cf7f3ffdb1247ccbaa134eebe1ef6dd091beb4284f2e"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-ui-darwin-arm64"
        sha256 "595bb5ee748804bc27410b0de1de0d8eeb17a8a0eceb571846558b75678561aa"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-darwin-amd64"
      sha256 "89880ed3bfa8b67c9b08de95b944affd6aabf54a7a95fa2b6108866de2f922b2"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-ui-darwin-amd64"
        sha256 "3ef6598b8e8851f0f62e2d9fab9b754c57146902bebd696931b4e7607c2003cd"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-linux-arm64"
      sha256 "a6be955481c1be7f37fe327395d6807781e794f05e45c6d6603a5df467f29e35"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.10.0/vlan-linux-amd64"
      sha256 "cf1c85933af20321716ee1f721f087762bb375839a17e3e282c84767ee9acb4b"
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

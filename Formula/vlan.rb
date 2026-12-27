# Written by scripts/formula.sh; do not edit.
class Vlan < Formula
  desc "Self-hosted virtual LAN with direct connections between devices"
  homepage "https://github.com/zephyr-zdz/vlan-releases"
  version "0.12.0"
  license "MIT"

  # "vlan update" checks the programs with these before it gives them to the service.
  resource "sums" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/SHA256SUMS"
    sha256 "a02448d8875632f2b284d3bfb6677873d5add343ea2fda3be9ab5ec03a3f61b6"
  end

  resource "signature" do
    url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/SHA256SUMS.sig"
    sha256 "4e32f9f6fb31881a55cdce5065da2e4bd9181877141b50c33c984e38d2cbeefc"
  end

  on_macos do
    resource "vlan-app" do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-app-darwin.tar.gz"
      sha256 "515c0c858fd107fe97bb6871d8a3d469992c473a0c48c2dbc6ad16c228a356a7"
    end

    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-darwin-arm64"
      sha256 "bdcb137f6feffcdf0f674609aaeb29cc267772a77a9dd0b043e40a845cb84017"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-ui-darwin-arm64"
        sha256 "6625f916d9d949a5ab535ede0b4a9ccd6dfb0bdf131d5bd31762a62b68c1508f"
      end
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-darwin-amd64"
      sha256 "445a76c9ac3fa68a5ee027344c440a4e13aa95a4a12d3aba448b20c42e5b1c71"

      resource "vlan-ui" do
        url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-ui-darwin-amd64"
        sha256 "e7c4752bda11bec266836fa332d690d0e889cd58f5ecb9bdcc62c2e304b868ff"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-linux-arm64"
      sha256 "8b7a6a1a93d79d7c6248829388fd9d546a053c6ca9a64264890a01f16a47a0e4"
    end
    on_intel do
      url "https://github.com/zephyr-zdz/vlan-releases/releases/download/v0.12.0/vlan-linux-amd64"
      sha256 "c197cf4865488191868cf4324cf98ad7f8221c8130912f25a7cc12931f6efd8e"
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

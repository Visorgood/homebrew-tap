# Copyright 2026 Viacheslav Inozemtsev
# SPDX-License-Identifier: Apache-2.0

# The Homebrew formula for txd. The release workflow (.github/workflows/release.yml) fills in the
# version and each platform's checksum and writes it to Formula/txd.rb in Visorgood/homebrew-tap:
# edit it here, not there.
#
# Each archive carries its own Java runtime, so the formula depends on nothing: nothing is built,
# and it installs where Homebrew has no bottles any more – macOS 14, Intel Macs.
class Txd < Formula
  desc "Explore and diagnose Apache Iceberg tables in the terminal"
  homepage "https://github.com/Visorgood/txd"
  version "0.4.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.4.0/txd-0.4.0-macos-arm64.zip"
      sha256 "7f29746556998090cf6492964db0350682294bdf1784db1aeb768792a74494e2"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.4.0/txd-0.4.0-macos-x64.zip"
      sha256 "b540ac438ae6d0a80786da230cbed6dc0b7ddd7ae52002141dfde89afc086f28"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.4.0/txd-0.4.0-linux-arm64.zip"
      sha256 "f8c8065a08f48030b9e7e9cf93a27061da909fbee52601317d6159547dfd68b7"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.4.0/txd-0.4.0-linux-x64.zip"
      sha256 "0aa13f844ec1698c36c20739ad6f431c52b52ab31864a4b4d5197d971533cd44"
    end
  end

  def install
    libexec.install "bin", "lib", "jre"
    rm libexec/"bin/txd.bat"
    # The launcher finds jre/ beside its own directory, and prefers it to any JAVA_HOME.
    bin.write_exec_script libexec/"bin/txd"
  end

  test do
    assert_match "txd #{version}", shell_output("#{bin}/txd --version")
    # A catalog of the catalogs file, listed: the launcher on its own Java, the file, and Iceberg's
    # Hadoop catalog, all at once. An empty warehouse lists nothing, and that is a success.
    (testpath/"warehouse").mkpath
    (testpath/"catalogs.yaml").write "catalogs:\n  local:\n    warehouse: #{testpath}/warehouse\n"
    with_env(TXD_CONFIG: (testpath/"catalogs.yaml").to_s) do
      system bin/"txd", "ls"
    end
  end
end

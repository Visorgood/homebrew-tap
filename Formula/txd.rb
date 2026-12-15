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
  version "0.2.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.2.0/txd-0.2.0-macos-arm64.zip"
      sha256 "6fc6515b4d3f93467e41c31936eca44dc40630ecba2f3dd430646f2c12c15885"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.2.0/txd-0.2.0-macos-x64.zip"
      sha256 "137b0fb01f7a182d32acf87210c2b82ba6ca4dbd99208826c1d3dbe0de216938"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.2.0/txd-0.2.0-linux-arm64.zip"
      sha256 "122764201d84e20c35664b5a33a7a0919c82defed307448a0dd956463b2c39aa"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.2.0/txd-0.2.0-linux-x64.zip"
      sha256 "a2f9ca9625282190b7d5d12e66e801b17db2d99758d9b9ef3e8499b440a4cecb"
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

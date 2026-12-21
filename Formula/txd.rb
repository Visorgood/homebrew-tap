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
  version "0.6.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.2/txd-0.6.2-macos-arm64.zip"
      sha256 "08f91e459f90d0f6088b3ada3158096f6e6761a309f5c6f49ac1ac5a4fd6e5e7"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.2/txd-0.6.2-macos-x64.zip"
      sha256 "93f426b23574b8a87748be8512a5bcb3d97e989e452f59484668863c71ce819a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.2/txd-0.6.2-linux-arm64.zip"
      sha256 "a3e71da0661fffe56e09605e452ae635794a917fe7330a8f4f92b8412dd38d8c"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.2/txd-0.6.2-linux-x64.zip"
      sha256 "75115d1a8762101a3324586f501503124c44c690b1194d5254e4222168deb257"
    end
  end

  def install
    libexec.install "bin", "lib", "jre"
    rm libexec/"bin/txd.bat"
    # LICENSE and NOTICE Homebrew keeps on its own; the libraries' licences go beside them.
    prefix.install "THIRD-PARTY-LICENSES.md", "licenses"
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

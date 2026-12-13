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
  version "0.1.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.2/txd-0.1.2-macos-arm64.zip"
      sha256 "439d5405dbd761e9e1c4f77f6bea6a4ee895f4d7bc71aadc7c4c6abef0df20a7"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.2/txd-0.1.2-macos-x64.zip"
      sha256 "b6446e3ad87926f17f7b9b30f1c1b14d1fa429ef1f836145cc002fc28998249c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.2/txd-0.1.2-linux-arm64.zip"
      sha256 "7c1f3729cbd25bf614ab89fd4f034d272ddc2dd3d3bc605a1df5a8c6579400cd"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.2/txd-0.1.2-linux-x64.zip"
      sha256 "24f9da32163e5a4e3a1894c0e9dfd35e3f9a459056480204c15672386823d42e"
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

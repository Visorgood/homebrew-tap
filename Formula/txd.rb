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
  version "0.5.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.5.0/txd-0.5.0-macos-arm64.zip"
      sha256 "482d823940a51ce71d31fdcf5ff7a4ec48df107ee251e7a63b388ed47abe3b93"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.5.0/txd-0.5.0-macos-x64.zip"
      sha256 "628f2fa087f85d3407b25ce80ffd15f14209b6dd619433503ce6725bd4873707"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.5.0/txd-0.5.0-linux-arm64.zip"
      sha256 "d65efddab8777298c7b55131d5c37a158a27611c3830e1a4c5a67c2d66d2ebd9"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.5.0/txd-0.5.0-linux-x64.zip"
      sha256 "4d1212eec8228966d6ced32d6d342e4feefc1a4f084d026d0fff246aeaa90be4"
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

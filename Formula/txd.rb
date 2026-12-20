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
  version "0.6.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.0/txd-0.6.0-macos-arm64.zip"
      sha256 "da3b80f63bb2eb8ab9dc34c0fa39fc98b43a4211cb69a16282d64165cca0e2fe"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.0/txd-0.6.0-macos-x64.zip"
      sha256 "413e4a33da9089f91c9dcf4eee261b61ae5aa0555a5c85757023b7babf2effad"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.0/txd-0.6.0-linux-arm64.zip"
      sha256 "8d34381452b36fbee3a012be03cbcc120a7c7f9a8917f1b0d0bcd2e38a0af342"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.0/txd-0.6.0-linux-x64.zip"
      sha256 "08afc44a15e99d90ad43db59670508c6fef5f1c7a73c23dc3eaef5c5f22add8e"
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

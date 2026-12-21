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
  version "0.6.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.1/txd-0.6.1-macos-arm64.zip"
      sha256 "f458da4d2a10f1d217293962a3c266c63460df9ea06d469a9fc3cee7aa96522a"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.1/txd-0.6.1-macos-x64.zip"
      sha256 "c4bf5cc08777f614886980311f1a1ba5a959a289e255a989f510ed39ae61e3c7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.1/txd-0.6.1-linux-arm64.zip"
      sha256 "f65bc5922e0550ece57f61c4c6a88812dfa424625b258ca89e30ef04026ba08e"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.6.1/txd-0.6.1-linux-x64.zip"
      sha256 "da37e7cf5e1e40b37b53a240f651e92cb6dfc591bf6601c6a7f27dbe3f972ac7"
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

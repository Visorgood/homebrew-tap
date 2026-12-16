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
  version "0.3.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.3.0/txd-0.3.0-macos-arm64.zip"
      sha256 "b3a4e7692aea8b8905b418c654dc90bd60341d6a2d45cb12442877d4de048276"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.3.0/txd-0.3.0-macos-x64.zip"
      sha256 "11ef33bf91daf01e13a209dcf1002b78bbd9508c104d6ed0c073764284ba965e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.3.0/txd-0.3.0-linux-arm64.zip"
      sha256 "aeb5ebaa738fb88229e5b08fd73a0d8c01aa40015b7e87d527617dbe56597593"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.3.0/txd-0.3.0-linux-x64.zip"
      sha256 "db194947eacd66ff8f4830189c6304a3245b66a65365900168bb8b886a57fa88"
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

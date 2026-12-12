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
  version "0.1.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.1/txd-0.1.1-macos-arm64.zip"
      sha256 "a0e3162e478bff21d91a5607d4f2188410122e4dd22bd296517a77f37691246e"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.1/txd-0.1.1-macos-x64.zip"
      sha256 "0bbbf29faf00b10cff48a5a54c120997abc298b79babe64f828f8e5e141a44f3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.1/txd-0.1.1-linux-arm64.zip"
      sha256 "17295dcb3d181aee39ea4e5b858b3e11902d287153ba4f31e7c68e8499628bbb"
    end
    on_intel do
      url "https://github.com/Visorgood/txd/releases/download/v0.1.1/txd-0.1.1-linux-x64.zip"
      sha256 "acac57310079bb584d3be2e7b0ca0a441e1b46e3be4875e4347f8c07c0fece23"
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

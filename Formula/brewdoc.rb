# Source: 0966d21cc5489d516492c7ef96503bfeb5874e4c
require "json"

class Brewdoc < Formula
  desc "Deterministic document-to-Markdown conversion"
  homepage "https://github.com/kochetkov-ma/brewdoc"
  if OS.mac?
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.12.0/brewdoc-0.12.0-macos-arm64.tar.gz"
    sha256 "05eaf2d5b892c1a1ebdfa4345a141a6a6f8e9e9841f8ef2f0ba30487d425fd5f"
  else
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.12.0/brewdoc-0.12.0-linux-x64.tar.gz"
    sha256 "6ed14501cf0c8b5de7016c7f99ae4fdd32b860c2573c5528df77b38702ca12fd"
  end
  version "0.12.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
  end

  on_linux do
    depends_on arch: :x86_64
  end

  preserve_rpath
  skip_clean "libexec"

  def install
    supported = (OS.mac? && Hardware::CPU.arm? && Hardware::CPU.is_64_bit?) ||
                (OS.linux? && Hardware::CPU.intel? && Hardware::CPU.is_64_bit?)
    odie "Brewdoc supports macOS ARM64 and Linux x64" unless supported
    odie "Brewdoc requires macOS 15 or newer" if OS.mac? && MacOS.version < :sequoia
    if OS.linux?
      glibc = Utils.safe_popen_read("/usr/bin/getconf", "GNU_LIBC_VERSION").strip
      parsed = /\Aglibc (\d+)\.(\d+)\z/.match(glibc)
      glibc_ok = parsed && (parsed.captures.map(&:to_i) <=> [2, 28]) >= 0
      odie "Brewdoc requires system glibc 2.28 or newer" unless glibc_ok
    end
    layout_ok = File.executable?("brewdoc") && File.directory?("_internal") &&
                File.directory?("licenses") && File.file?("version.json")
    odie "Unexpected Brewdoc archive layout" unless layout_ok
    libexec.install Dir.children(".") - [".brew_home"]
    libexec.chmod 0755
    bin.install_symlink libexec/"brewdoc"
  end

  test do
    assert_match "self-check: ok", shell_output("#{bin}/brewdoc --self-check")
    (testpath/"probe.html").write("<html><body><p>Homebrew probe</p></body></html>")
    output = shell_output("#{bin}/brewdoc #{testpath}/probe.html")
    receipt, markdown = output.split("\n", 2)
    status = JSON.parse(receipt)
    assert_equal true, status.fetch("file_ok"), "The offline HTML probe must render"
    assert_equal "html", status.fetch("route"), "The local input must use the HTML route"
    assert_match "\nHomebrew probe\n", markdown
  end
end

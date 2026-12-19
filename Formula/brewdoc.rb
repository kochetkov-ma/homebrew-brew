# Source: 18d2cb3271ebaba536e4d7512330430e02536b8f
require "json"

class Brewdoc < Formula
  desc "Deterministic document-to-Markdown conversion"
  homepage "https://github.com/kochetkov-ma/brewdoc"
  if OS.mac?
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.11.0/brewdoc-0.11.0-macos-arm64.tar.gz"
    sha256 "97ca9ee4f46e265edf18ba7f7dcd46ea3e962dd1eee75e15016cea0084206a8c"
  else
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.11.0/brewdoc-0.11.0-linux-x64.tar.gz"
    sha256 "36037572b2368ebcd3ab4e13b17726b1fb7d13eaaf185f8f27b701ff7243313c"
  end
  version "0.11.0"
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
      glibc_ok = parsed && (parsed.captures.map(&:to_i) <=> [2, 35]) >= 0
      odie "Brewdoc requires system glibc 2.35 or newer" unless glibc_ok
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

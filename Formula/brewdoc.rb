# Source: 64b3526b0b7b0ddbcf20846c3648d42a5589a1c7
require "json"

class Brewdoc < Formula
  desc "Deterministic document-to-Markdown conversion"
  homepage "https://github.com/kochetkov-ma/brewdoc"
  if OS.mac?
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.9.2/brewdoc-0.9.2-macos-arm64.tar.gz"
    sha256 "36d5a98907e9104325a199368d6dc407a0c128c8f713f8f49e303118662d5d99"
  else
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.9.2/brewdoc-0.9.2-linux-x64.tar.gz"
    sha256 "afbe4732ea8a373498283c1de7d6514c540de1ac4363cdb505ab635a544dc269"
  end
  version "0.9.2"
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

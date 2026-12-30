# Source: 0ad24a99ac40bec9cc46ddf26ac5f8578c44d320
require "json"

class Brewdoc < Formula
  desc "Deterministic document-to-Markdown conversion"
  homepage "https://github.com/kochetkov-ma/brewdoc"
  if OS.mac?
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.17.0/brewdoc-0.17.0-macos-arm64.tar.gz"
    sha256 "a19f11817bc22cb8886aa254f8a0c4289b29ab30472d78d0bd614c314612e76b"
  else
    url "https://github.com/kochetkov-ma/brewdoc/releases/download/v0.17.0/brewdoc-0.17.0-linux-x64.tar.gz"
    sha256 "cc01cd81f912fbd08d4699b389a6f2bb25b6b09eb16e1f6d19e1d9dc8a48795d"
  end
  version "0.17.0"
  license :cannot_represent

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

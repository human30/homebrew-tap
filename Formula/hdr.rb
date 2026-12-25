class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/hdr.rodeo-in-mac-terminal"
  url "https://github.com/human30/hdr.rodeo-in-mac-terminal/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "52f200f6dc8056ab591d496087cde8da15c93be39816b642c7774a2016acf423"
  head "https://github.com/human30/hdr.rodeo-in-mac-terminal.git", branch: "main"

  depends_on :macos

  def install
    system "make", "install", "PREFIX=#{prefix}", "CC=#{ENV.cc}"
  end

  test do
    assert_path_exists lib/"libhdr.dylib"
    assert_match "TTY", shell_output("#{bin}/hdr -- true 2>&1", 2)
  end
end

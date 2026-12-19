class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "f5bcb2e92dee9daaa9f770d96554f76e7dfdedcc0f1e9b1ff783886ed4fc8fe3"
  head "https://github.com/human30/rodeo-in-mac-terminal.git", branch: "main"

  depends_on :macos

  def install
    system "make", "install", "PREFIX=#{prefix}", "CC=#{ENV.cc}"
    pkgshare.install "hdr-fast.zsh"
  end

  test do
    assert_path_exists lib/"libhdr.dylib"
    assert_match "TTY", shell_output("#{bin}/hdr -- true 2>&1", 2)
  end
end

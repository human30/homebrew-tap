class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "41e8d399d2d58256a9f2558c35467944806d509f891a5c5aebc184ad0ebecc88"
  head "https://github.com/human30/rodeo-in-mac-terminal.git", branch: "main"

  depends_on :macos

  def install
    system ENV.cc, "-O3", "-dynamiclib", "-o", "libhdr.dylib", "libhdr.c",
           "-framework", "ApplicationServices", "-framework", "CoreFoundation"
    lib.install "libhdr.dylib"
    bin.install "hdr"
  end

  test do
    assert_path_exists lib/"libhdr.dylib"
    assert_match "TTY", shell_output("#{bin}/hdr -- true 2>&1", 2)
  end
end

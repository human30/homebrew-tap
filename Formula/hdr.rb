class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "85bd5655ab82acca21a4ced493799e60d56b9d7b4291c119fd30d0c90fbfcb7e"
  head "https://github.com/human30/rodeo-in-mac-terminal.git", branch: "main"

  depends_on :macos

  def install
    system ENV.cc, "-O3", "-dynamiclib", "-o", "libhdr.dylib", "libhdr.c", "-lpthread"
    lib.install "libhdr.dylib"
    bin.install "hdr"
  end

  test do
    assert_path_exists lib/"libhdr.dylib"
    assert_match "TTY", shell_output("#{bin}/hdr -- true 2>&1", 2)
  end
end

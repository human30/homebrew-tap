class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "5d4b21fcd370690137d08fd385d2e07da6fc3fe2ee34e6b63b41c6cf2f5e14c1"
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

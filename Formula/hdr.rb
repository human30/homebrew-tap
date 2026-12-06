class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.1.3.tar.gz"
  sha256 "85ae8c7a3d2495a9b743e167281bf6a24bfdc732aa1c366edf8cb124b9fad1a5"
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

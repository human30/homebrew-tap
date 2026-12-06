class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "db6ba1b61c4c87dcb7168e8e0e928b49379ce4981fff9ed84ef9aef82925c88e"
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

class Hdr < Formula
  desc "Zero-PTY OSC 52 clipboard interposer for rodeo in macOS Terminal.app"
  homepage "https://github.com/human30/rodeo-in-mac-terminal"
  url "https://github.com/human30/rodeo-in-mac-terminal/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "a0935c68be9912c8d67b6ed1a718a17020f71ac8e724fe82f954c728f7f7a7be"
  head "https://github.com/human30/rodeo-in-mac-terminal.git", branch: "main"

  def install
    if OS.mac?
      system ENV.cc, "-O3", "-dynamiclib", "-o", "libhdr.dylib", "libhdr.c", "-lpthread"
      lib.install "libhdr.dylib"
    else
      system ENV.cc, "-O3", "-shared", "-fPIC", "-o", "libhdr.so", "libhdr.c", "-ldl", "-lpthread"
      lib.install "libhdr.so"
    end
    bin.install "hdr"
  end

  test do
    assert_path_exists lib/shared_library("libhdr")
    assert_match "TTY", shell_output("#{bin}/hdr -- true 2>&1", 2)
  end
end

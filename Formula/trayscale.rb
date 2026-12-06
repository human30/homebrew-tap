class Trayscale < Formula
  desc "Native macOS menu bar helper for open-source tailscale CLI and tailscaled"
  homepage "https://github.com/human30/trayscale"
  license "MIT"
  url "https://github.com/human30/trayscale/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "2b6c7a5c2d90712c9ecea876e7d8c39362c6243f6967b5fc96b4c55aaadae204"
  head "https://github.com/human30/trayscale.git", branch: "main"

  depends_on macos: :ventura
  depends_on "tailscale"

  def install
    sdk = MacOS.sdk_path || Utils.safe_popen_read("/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-path").chomp
    arch = Hardware::CPU.arm? ? "arm64" : "x86_64"

    app = buildpath/"Trayscale.app"
    contents = app/"Contents"
    (contents/"MacOS").mkpath

    system "/usr/bin/xcrun", "swiftc",
           "-swift-version", "5", "-parse-as-library", "-O",
           "-sdk", sdk.to_s, "-target", "#{arch}-apple-macosx13.0",
           "-framework", "Cocoa", "-framework", "UserNotifications",
           "Trayscale.swift", "TrayscaleCore.swift",
           "-o", contents/"MacOS/Trayscale"

    (contents/"Info.plist").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleDisplayName</key>
        <string>Trayscale</string>
        <key>CFBundleExecutable</key>
        <string>Trayscale</string>
        <key>CFBundleIdentifier</key>
        <string>local.trayscale.app</string>
        <key>CFBundleName</key>
        <string>Trayscale</string>
        <key>CFBundlePackageType</key>
        <string>APPL</string>
        <key>CFBundleShortVersionString</key>
        <string>#{version}</string>
        <key>CFBundleVersion</key>
        <string>#{version}</string>
        <key>LSMinimumSystemVersion</key>
        <string>13.0</string>
        <key>LSUIElement</key>
        <true/>
        <key>NSDownloadsFolderUsageDescription</key>
        <string>Save files received via Taildrop to your Downloads folder.</string>
        <key>NSPrincipalClass</key>
        <string>NSApplication</string>
        <key>TSSocketPath</key>
        <string>/var/run/tailscaled.socket</string>
        <key>TSTailscaleBinary</key>
        <string>#{HOMEBREW_PREFIX}/bin/tailscale</string>
      </dict>
      </plist>
    XML

    system "/usr/bin/plutil", "-lint", contents/"Info.plist"

    app.chmod 0755
    contents.chmod 0755
    (contents/"MacOS").chmod 0755
    (contents/"MacOS/Trayscale").chmod 0755
    (contents/"Info.plist").chmod 0644

    system "/usr/bin/codesign", "--force", "--sign", "-", app
    prefix.install app

    bin.mkpath
    (bin/"trayscale").write <<~SH
      #!/bin/bash
      exec /usr/bin/open -g "#{opt_prefix}/Trayscale.app" "$@"
    SH
    (bin/"trayscale").chmod 0755
  end

  service do
    run [opt_prefix/"Trayscale.app/Contents/MacOS/Trayscale"]
    keep_alive crashed: true
    process_type :interactive
  end

  def caveats
    <<~EOS
      Trayscale.app has been installed to:
        #{opt_prefix}/Trayscale.app

      To launch once from the terminal:
        trayscale

      To start Trayscale automatically at login:
        brew services start trayscale

      Trayscale requires the open-source tailscaled daemon to be running:
        sudo brew services start tailscale
        sudo tailscale set --operator=$USER
    EOS
  end

  test do
    assert_path_exists prefix/"Trayscale.app/Contents/MacOS/Trayscale"
    assert_path_exists prefix/"Trayscale.app/Contents/Info.plist"
    system "/usr/bin/plutil", "-lint", prefix/"Trayscale.app/Contents/Info.plist"
    bundle_id = Utils.safe_popen_read(
      "/usr/bin/plutil", "-extract", "CFBundleIdentifier", "raw", "-o", "-",
      prefix/"Trayscale.app/Contents/Info.plist",
    ).chomp
    assert_equal "local.trayscale.app", bundle_id
  end
end

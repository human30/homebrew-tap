class Trayscale < Formula
  desc "Native macOS menu bar helper for open-source tailscale CLI and tailscaled"
  homepage "https://github.com/human30/trayscale"
  url "https://github.com/human30/trayscale/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "a26e6316175d4c03c6c2f4e6cebfc8a03f5924318e0f560c80a6b091b3f1ee87"
  head "https://github.com/human30/trayscale.git", branch: "main"

  depends_on macos: :ventura
  depends_on "tailscale"

  def install
    sdk = MacOS.sdk_path || Utils.safe_popen_read("/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-path").chomp
    arch = Hardware::CPU.arm? ? "arm64" : "x86_64"

    app = buildpath/"TailscaleTray.app"
    contents = app/"Contents"
    (contents/"MacOS").mkpath

    system "/usr/bin/xcrun", "swiftc",
           "-swift-version", "5", "-parse-as-library", "-O",
           "-sdk", sdk.to_s, "-target", "#{arch}-apple-macosx13.0",
           "-framework", "Cocoa", "-framework", "UserNotifications",
           "TailscaleTray.swift", "TailscaleCore.swift",
           "-o", contents/"MacOS/TailscaleTray"

    (contents/"Info.plist").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleDisplayName</key>
        <string>TailscaleTray</string>
        <key>CFBundleExecutable</key>
        <string>TailscaleTray</string>
        <key>CFBundleIdentifier</key>
        <string>local.tailscaletray.app</string>
        <key>CFBundleName</key>
        <string>TailscaleTray</string>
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
    (contents/"MacOS/TailscaleTray").chmod 0755
    (contents/"Info.plist").chmod 0644

    system "/usr/bin/codesign", "--force", "--sign", "-", app
    prefix.install app

    bin.mkpath
    (bin/"trayscale").write <<~SH
      #!/bin/bash
      exec /usr/bin/open -g "#{opt_prefix}/TailscaleTray.app" "$@"
    SH
    (bin/"trayscale").chmod 0755
  end

  service do
    run [opt_prefix/"TailscaleTray.app/Contents/MacOS/TailscaleTray"]
    keep_alive crashed: true
    process_type :interactive
  end

  def caveats
    <<~EOS
      TailscaleTray.app has been installed to:
        #{opt_prefix}/TailscaleTray.app

      To launch once from the terminal:
        trayscale

      To start TailscaleTray automatically at login:
        brew services start trayscale

      TailscaleTray requires the open-source tailscaled daemon to be running:
        sudo brew services start tailscale
        sudo tailscale set --operator=$USER
    EOS
  end

  test do
    assert_path_exists prefix/"TailscaleTray.app/Contents/MacOS/TailscaleTray"
    assert_path_exists prefix/"TailscaleTray.app/Contents/Info.plist"
    system "/usr/bin/plutil", "-lint", prefix/"TailscaleTray.app/Contents/Info.plist"
    bundle_id = Utils.safe_popen_read(
      "/usr/bin/plutil", "-extract", "CFBundleIdentifier", "raw", "-o", "-",
      prefix/"TailscaleTray.app/Contents/Info.plist",
    ).chomp
    assert_equal "local.tailscaletray.app", bundle_id
  end
end

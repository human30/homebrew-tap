class Trayscale < Formula
  desc "Native macOS menu bar helper for open-source tailscale CLI and tailscaled"
  homepage "https://github.com/human30/trayscale"
  license "MIT"
  url "https://github.com/human30/trayscale/archive/refs/tags/v3.2.0.tar.gz"
  sha256 "eee64871dd6177014046f9c5dbab98a2ae5912e75be48646b735909e33c80919"
  head "https://github.com/human30/trayscale.git", branch: "main"

  depends_on macos: :ventura
  depends_on "tailscale"

  def install
    sdk = MacOS.sdk_path || Utils.safe_popen_read("/usr/bin/xcrun", "--sdk", "macosx", "--show-sdk-path").chomp
    arch = Hardware::CPU.arm? ? "arm64" : "x86_64"

    app = buildpath/"Trayscale.app"
    contents = app/"Contents"
    (contents/"MacOS").mkpath
    (contents/"Resources").mkpath

    system "/usr/bin/xcrun", "swiftc",
           "-swift-version", "5", "-parse-as-library", "-O",
           "-sdk", sdk.to_s, "-target", "#{arch}-apple-macosx13.0",
           "-framework", "Cocoa", "-framework", "UserNotifications",
           "Trayscale.swift", "TrayscaleCore.swift", "FileDrawer.swift",
           "RouteHelperProtocol.swift", "RouteHelperClient.swift",
           "-o", contents/"MacOS/Trayscale"

    system "/usr/bin/xcrun", "swiftc",
           "-swift-version", "5", "-parse-as-library", "-O",
           "-sdk", sdk.to_s, "-target", "#{arch}-apple-macosx13.0",
           "-framework", "SystemConfiguration", "-framework", "IOKit",
           "RoutePolicy.swift", "RouteHelperProtocol.swift",
           "TrayscaleCore.swift", "TrayscaleRouteHelper.swift",
           "-o", contents/"Resources/TrayscaleRouteHelper"

    cp "script/install_route_helper.sh", contents/"Resources/install_route_helper.sh"
    cp "script/uninstall_route_helper.sh", contents/"Resources/uninstall_route_helper.sh"

    iconset = buildpath/"AppIcon.iconset"
    system "/usr/bin/swift", "script/generate_icon.swift", iconset.to_s
    system "/usr/bin/iconutil", "-c", "icns", iconset.to_s, "-o", (contents/"Resources/AppIcon.icns").to_s
    (contents/"Resources/AppIcon.icns").chmod 0644

    (contents/"Info.plist").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleDisplayName</key>
        <string>Trayscale</string>
        <key>CFBundleExecutable</key>
        <string>Trayscale</string>
        <key>CFBundleIconFile</key>
        <string>AppIcon</string>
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
    (contents/"Resources").chmod 0755
    (contents/"Resources/TrayscaleRouteHelper").chmod 0755
    (contents/"Resources/install_route_helper.sh").chmod 0755
    (contents/"Resources/uninstall_route_helper.sh").chmod 0755
    (contents/"Info.plist").chmod 0644

    system "/usr/bin/codesign", "--force", "--sign", "-", contents/"Resources/TrayscaleRouteHelper"
    system "/usr/bin/codesign", "--verify", "--strict", contents/"Resources/TrayscaleRouteHelper"
    system "/usr/bin/codesign", "--force", "--sign", "-", app
    system "/usr/bin/codesign", "--verify", "--strict", app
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

      Optional: to install the privileged Managed Exit Routing helper (for using
      another device as an Exit Node with stock macOS tailscaled):
        sudo /bin/bash "#{opt_prefix}/Trayscale.app/Contents/Resources/install_route_helper.sh" --uid "$(id -u)" --socket /var/run/tailscaled.socket
    EOS
  end

  test do
    app = prefix/"Trayscale.app"
    helper = app/"Contents/Resources/TrayscaleRouteHelper"
    install_script = app/"Contents/Resources/install_route_helper.sh"
    uninstall_script = app/"Contents/Resources/uninstall_route_helper.sh"

    assert_path_exists app/"Contents/MacOS/Trayscale"
    assert_path_exists app/"Contents/Info.plist"
    assert_path_exists app/"Contents/Resources/AppIcon.icns"
    assert_path_exists helper
    assert_predicate install_script, :executable?
    assert_predicate uninstall_script, :executable?

    system "/usr/bin/plutil", "-lint", app/"Contents/Info.plist"
    bundle_id = Utils.safe_popen_read(
      "/usr/bin/plutil", "-extract", "CFBundleIdentifier", "raw", "-o", "-",
      app/"Contents/Info.plist",
    ).chomp
    assert_equal "local.trayscale.app", bundle_id

    system "/usr/bin/codesign", "--verify", "--strict", helper
    system "/usr/bin/codesign", "--verify", "--strict", app
    assert_match "PASS:", shell_output("#{helper} --self-test")
  end
end

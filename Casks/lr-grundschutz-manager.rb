cask "lr-grundschutz-manager" do
  version "3.11.0"

  on_arm do
    sha256 "aebc2b1659b4b6fe5ceb500bef08142f2753f4cfc86c795215ed290c6174f7a3"

    url "https://grundschutz.leuchtraketen.dev/files/grundschutz/lr-Grundschutz-Manager-#{version}-arm64.dmg"
  end
  on_intel do
    sha256 "d635a3f55f2d8eba173c0a31de17377889291ce8cf94d865465c9191916d4c92"

    url "https://grundschutz.leuchtraketen.dev/files/grundschutz/lr-Grundschutz-Manager-#{version}-x64.dmg"
  end

  name "lr Grundschutz Manager"
  desc "Information security management tool"
  homepage "https://grundschutz.leuchtraketen.dev/"

  livecheck do
    url "https://grundschutz.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  auto_updates true
  depends_on macos: :sonoma

  app "lr Grundschutz Manager.app"

  uninstall quit: "com.leuchtraketen.grundschutz-editor"

  zap trash: [
    "~/Library/Application Support/lr Grundschutz-Editor",
    "~/Library/Preferences/com.leuchtraketen.grundschutz-editor.plist",
  ]
end

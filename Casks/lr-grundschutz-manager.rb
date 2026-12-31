cask "lr-grundschutz-manager" do
  version "3.10.0"

  on_arm do
    sha256 "32aa4a3df176d9ff06150eef74f604bbc507351d0846fae508351568138d5758"

    url "https://grundschutz.leuchtraketen.dev/files/grundschutz/lr-Grundschutz-Manager-#{version}-arm64.dmg"
  end

  on_intel do
    sha256 "895637553141ae924d793c8e430182c029140d526e9675b73c5abf99b524598d"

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

  depends_on macos: :sonoma

  app "lr Grundschutz Manager.app"

  uninstall quit: "com.leuchtraketen.grundschutz-editor"

  zap trash: [
    "~/Library/Application Support/lr Grundschutz-Editor",
    "~/Library/Preferences/com.leuchtraketen.grundschutz-editor.plist",
  ]
end

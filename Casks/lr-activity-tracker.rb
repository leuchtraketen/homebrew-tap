cask "lr-activity-tracker" do
  version "2.9.0"
  sha256 "61de2e940b2152f6bc2b89970e4cbe8fbe3ab1a6f022cf5f469d37f01bc520a3"

  url "https://activity.leuchtraketen.dev/files/activity/lr-Activity-Tracker-#{version}.dmg"
  name "lr Activity Tracker"
  desc "Local activity timeline"
  homepage "https://activity.leuchtraketen.dev/"

  livecheck do
    url "https://activity.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "lr Activity Tracker.app"

  uninstall quit: "com.leuchtraketen.recall"

  zap trash: [
    "~/Library/Application Support/lr_recall",
    "~/Library/Caches/com.leuchtraketen.recall",
    "~/Library/Preferences/com.leuchtraketen.recall.plist",
  ]
end

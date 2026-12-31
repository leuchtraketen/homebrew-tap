cask "lr-activity-tracker" do
  version "2.8.0"
  sha256 "5f120e99516ae84807e5a19c14eacd4a54f70b0a41ffc2f0cbe87a178400fbb4"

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

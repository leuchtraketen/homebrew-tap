cask "lr-fluchtplan-studio@2" do
  version "2.14.0"
  sha256 "42dce88f174844394d9aedf8d03534e305eb9e5f86233f731b569a727fee70d1"

  url "https://fluchtplan.leuchtraketen.dev/files/fluchtplan/lr_fluchtplan-#{version}.dmg"
  name "lr Fluchtplan Studio"
  desc "Editor for evacuation plans"
  homepage "https://fluchtplan.leuchtraketen.dev/"

  livecheck do
    url "https://fluchtplan.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("2.")
    end
  end

  auto_updates true
  conflicts_with cask: "lr-fluchtplan-studio"
  depends_on macos: :sonoma

  app "lr_fluchtplan.app"

  uninstall quit: "com.leuchtraketen.fluchtplan"

  zap trash: [
    "~/Library/Application Support/com.leuchtraketen.fluchtplan",
    "~/Library/Preferences/com.leuchtraketen.fluchtplan.plist",
  ]
end

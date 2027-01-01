cask "lr-wedge@1" do
  version "1.11.1"
  sha256 "0b2088493d3d7f8ce5acc962857133ab82b9502340dfa7325d8cc7a87f3321eb"

  url "https://wedge.leuchtraketen.dev/files/wedge/lr-Wedge-#{version}.dmg"
  name "lr Wedge"
  desc "Serial device input as keystrokes"
  homepage "https://wedge.leuchtraketen.dev/"

  livecheck do
    url "https://wedge.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("1.")
    end
  end

  auto_updates true
  conflicts_with cask: "lr-wedge"
  depends_on macos: :sequoia

  app "lr Wedge.app"

  uninstall quit: "com.leuchtraketen.wedge"

  zap trash: [
    "~/Library/Application Support/lr Wedge",
    "~/Library/Preferences/com.leuchtraketen.wedge.plist",
  ]
end

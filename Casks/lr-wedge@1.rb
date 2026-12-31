cask "lr-wedge@1" do
  version "1.10.0"
  sha256 "0c46cbe647b620ab69d5cce52d2a6628b7937a5651ae47724f31893516155f13"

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

  conflicts_with cask: "lr-wedge"
  depends_on macos: :sequoia

  app "lr Wedge.app"

  uninstall quit: "com.leuchtraketen.wedge"

  zap trash: [
    "~/Library/Application Support/lr Wedge",
    "~/Library/Preferences/com.leuchtraketen.wedge.plist",
  ]
end

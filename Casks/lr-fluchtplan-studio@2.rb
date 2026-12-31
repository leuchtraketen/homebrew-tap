cask "lr-fluchtplan-studio@2" do
  version "2.13.0"
  sha256 "6c0aeaffbca4ea8a06f4842080bc1645b9f2b59b98b588dd88fa4c5c75a04050"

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

  conflicts_with cask: "lr-fluchtplan-studio"
  depends_on macos: :sonoma

  app "lr_fluchtplan.app"

  uninstall quit: "com.leuchtraketen.fluchtplan"

  zap trash: [
    "~/Library/Application Support/com.leuchtraketen.fluchtplan",
    "~/Library/Preferences/com.leuchtraketen.fluchtplan.plist",
  ]
end

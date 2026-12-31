cask "lr-sound-mixer@2" do
  version "2.17.0"
  sha256 "8aff177343e2f2a5409880fb3b8f674c13d07be7e3804a4d58ffe697f2753975"

  url "https://sound-mixer.leuchtraketen.dev/files/soundmixer/lr-Sound-Mixer-#{version}.dmg"
  name "lr Sound Mixer"
  desc "Per-application volume control"
  homepage "https://sound-mixer.leuchtraketen.dev/"

  livecheck do
    url "https://sound-mixer.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("2.")
    end
  end

  auto_updates true
  conflicts_with cask: "lr-sound-mixer"
  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "lr Sound Mixer.app"

  uninstall quit: "com.leuchtraketen.soundmixer"

  zap trash: [
    "~/Library/Application Support/com.leuchtraketen.soundmixer",
    "~/Library/Preferences/com.leuchtraketen.soundmixer.plist",
  ]
end

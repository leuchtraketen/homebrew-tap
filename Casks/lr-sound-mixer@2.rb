cask "lr-sound-mixer@2" do
  version "2.18.0"
  sha256 "d82553c9aa039154a877ff518bfb55d09a677e8a398bc270223897f7f0b41feb"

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

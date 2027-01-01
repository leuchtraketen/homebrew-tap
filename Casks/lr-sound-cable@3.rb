cask "lr-sound-cable@3" do
  version "3.13.0"
  sha256 "5ed3aef139ae05a54dbd4212fa833bf54ab8b77eb5a93e76e49cc9d1411b5f8c"

  url "https://sound-cable.leuchtraketen.dev/files/soundcable/lr-Sound-Cable-#{version}.dmg"
  name "lr Sound Cable"
  desc "Virtual audio routing driver"
  homepage "https://sound-cable.leuchtraketen.dev/"

  livecheck do
    url "https://sound-cable.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("3.")
    end
  end

  auto_updates true
  conflicts_with cask: "lr-sound-cable"
  depends_on arch: :arm64
  depends_on macos: :sequoia

  pkg "lr Sound Cable.pkg"

  uninstall quit:    "com.leuchtraketen.soundcable",
            pkgutil: "com.leuchtraketen.soundcable.pkg"

  zap trash: [
    "~/Library/Application Support/com.leuchtraketen.soundcable",
    "~/Library/Application Support/lr Sound Cable",
    "~/Library/Preferences/com.leuchtraketen.soundcable.plist",
  ]
end

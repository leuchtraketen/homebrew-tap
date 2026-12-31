cask "lr-e-akte-viewer@1" do
  version "1.12.0"
  sha256 "676b4b8aa254ba007bb5d67609c39718be13cec98d916eb5107ce32d6e8739e5"

  url "https://e-akte.leuchtraketen.dev/files/eakte/lr-E-Akte-Viewer-#{version}.dmg"
  name "lr E-Akte Viewer"
  desc "Viewer for electronic case files"
  homepage "https://e-akte.leuchtraketen.dev/"

  livecheck do
    url "https://e-akte.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("1.")
    end
  end

  conflicts_with cask: "lr-e-akte-viewer"
  depends_on macos: :sequoia

  app "lr E-Akte Viewer.app"

  uninstall quit: "com.leuchtraketen.eakte"

  zap trash: [
    "~/Library/Application Support/com.leuchtraketen.eakte",
    "~/Library/Application Support/lr E-Akte Viewer",
    "~/Library/Caches/com.leuchtraketen.eakte",
    "~/Library/Preferences/com.leuchtraketen.eakte.plist",
  ]
end

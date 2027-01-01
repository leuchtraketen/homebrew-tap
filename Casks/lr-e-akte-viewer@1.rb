cask "lr-e-akte-viewer@1" do
  version "1.13.0"
  sha256 "ea0ec1a46155809bd8e10cc882c3d64a411dc1c97f5ea9d08d8e90fe4cd90791"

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

  auto_updates true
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

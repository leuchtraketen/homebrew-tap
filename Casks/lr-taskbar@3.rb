cask "lr-taskbar@3" do
  version "3.7.0"
  sha256 "a016b59a69fc3d1ef696f30296eeb7a7a0d336f53ea7fca877f40cb3977c4dd8"

  url "https://taskbar.leuchtraketen.dev/files/taskbar/lr-Taskbar-#{version}.dmg"
  name "lr Taskbar"
  desc "Desktop panel for switching between windows"
  homepage "https://taskbar.leuchtraketen.dev/"

  livecheck do
    url "https://taskbar.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("3.")
    end
  end

  auto_updates true
  conflicts_with cask: "lr-taskbar"
  depends_on macos: :sequoia

  app "lr Taskbar.app"

  uninstall quit: "com.leuchtraketen.taskbar"

  zap trash: [
    "~/Library/Application Support/lr_taskbar",
    "~/Library/Caches/com.leuchtraketen.taskbar",
    "~/Library/Preferences/com.leuchtraketen.taskbar.plist",
  ]
end

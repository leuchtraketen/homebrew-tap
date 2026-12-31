cask "lr-taskbar@3" do
  version "3.6.0"
  sha256 "258327b4d78a98871bb4223115554c3aa28ab456d16d2263e4df3490e2c1f4e8"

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

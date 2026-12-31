cask "lr-redactor@2" do
  version "2.8.0"
  sha256 "c280be46c47b312e2fe2c33bbf839040be1f65a2cd478b3f46a5758f125dfbeb"

  url "https://redactor.leuchtraketen.dev/files/redactor/lr-Redactor-#{version}-arm64.dmg"
  name "lr Redactor"
  desc "Document redaction tool"
  homepage "https://redactor.leuchtraketen.dev/"

  livecheck do
    url "https://redactor.leuchtraketen.dev/latest.json"
    strategy :json do |json|
      json["version"] if json["version"]&.start_with?("2.")
    end
  end

  conflicts_with cask: "lr-redactor"
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "lr Redactor.app"

  uninstall quit: "com.leuchtraketen.redactor"

  zap trash: [
    "~/Library/Application Support/lr Redactor",
    "~/Library/Preferences/com.leuchtraketen.redactor.plist",
  ]
end

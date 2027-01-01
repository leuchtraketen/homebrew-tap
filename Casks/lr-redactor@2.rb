cask "lr-redactor@2" do
  version "2.9.0"
  sha256 "065fb944247612ad1680ca35453d7b6fc4fcb6eb966761f8e43ca55cdd09a42e"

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

  auto_updates true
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

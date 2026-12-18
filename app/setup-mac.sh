#!/bin/bash
# Pay Buddy: get the iPhone app project ready on a Mac and open it in Xcode.
# Run it again any time to update to the newest version.
#   curl -fsSL https://raw.githubusercontent.com/kungkotz/icsbuddy/main/app/setup-mac.sh | bash
set -e
DIR="$HOME/PayBuddy"
say() { printf "\n\033[1;34m▸ %s\033[0m\n" "$1"; }
fail() { printf "\n\033[1;31m✗ %s\033[0m\n" "$1"; exit 1; }

# 1. checks
[ "$(uname)" = "Darwin" ] || fail "This needs a Mac."
[ -d /Applications/Xcode.app ] || fail "Install Xcode from the App Store first, open it once, then run this again."
command -v node >/dev/null || fail "Install Node.js from nodejs.org (the LTS button) first, then run this again."
NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]')
[ "$NODE_MAJOR" -ge 22 ] || fail "Node.js is too old ($(node -v)). Install the newest LTS from nodejs.org."
sudo -n true 2>/dev/null && sudo xcode-select -s /Applications/Xcode.app 2>/dev/null || true

# 2. get or update the code
say "Getting the newest Pay Buddy"
if [ -d "$DIR/.git" ]; then
  git -C "$DIR" fetch -q --depth 1 origin main && git -C "$DIR" reset -q --hard origin/main
else
  rm -rf "$DIR"
  git clone -q --depth 1 https://github.com/kungkotz/icsbuddy.git "$DIR"
fi
cd "$DIR/app"

# 3. packages + web app
say "Installing app packages (first time takes a minute)"
npm install --no-audit --no-fund --silent
npm run -s www

# 4. iPhone project
if [ ! -d ios ]; then
  say "Creating the iPhone project"
  npx cap add ios --packagemanager SPM >/dev/null
fi
npx cap sync ios >/dev/null

# 5. icon, name, calendar permission texts
P=ios/App/App/Info.plist
cp icon-1024.png ios/App/App/Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName Pay Buddy" $P 2>/dev/null || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string Pay Buddy" $P
for K in NSCalendarsUsageDescription NSCalendarsFullAccessUsageDescription NSCalendarsWriteOnlyAccessUsageDescription; do
  /usr/libexec/PlistBuddy -c "Delete :$K" $P 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :$K string Pay Buddy puts your shifts in your calendar and can replace them when your roster changes." $P
done

say "Done. Opening Xcode…"
open ios/App/App.xcodeproj
printf "\nIn Xcode: pick your iPhone at the top, then press ▶.\n"

#!/bin/zsh
# Compila o Switch em release, monta /Applications/Switch.app e abre.
set -e
cd "$(dirname "$0")"

swift build -c release
APP=/Applications/Switch.app

pkill -x Switch 2>/dev/null || true
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/Switch "$APP/Contents/MacOS/Switch"
cp Info.plist "$APP/Contents/Info.plist"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Assinar com o certificado de desenvolvedor mantém as permissões
# (Acessibilidade / Gravação de tela) entre recompilações. Sem ele, assina ad-hoc.
IDENTITY=$(security find-identity -v -p codesigning | awk -F'"' '/Apple Development/ {print $2; exit}')
codesign --force --sign "${IDENTITY:--}" "$APP"

# Mostra a tela de boas-vindas de novo depois de cada instalação.
defaults delete com.miguelrocha.switch onboardingDone 2>/dev/null || true

open "$APP"
echo "Switch instalado em $APP"

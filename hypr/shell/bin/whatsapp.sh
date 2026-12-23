#!/usr/bin/env bash
# WhatsApp Web en un perfil propio de LibreWolf: los chats no quedan en el
# navegador de siempre, ni en su historial ni en su sesión.
set -euo pipefail
perfil="${XDG_DATA_HOME:-$HOME/.local/share}/whatsapp-web"
mkdir -p "$perfil"
chmod 700 "$perfil"
# LibreWolf borra las cookies al cerrar: aquí obligaría a vincular el teléfono cada vez.
cat >"$perfil/user.js" <<'JS'
user_pref("privacy.sanitize.sanitizeOnShutdown", false);
user_pref("privacy.clearOnShutdown_v2.cookiesAndStorage", false);
user_pref("privacy.clearOnShutdown.cookies", false);
user_pref("privacy.clearOnShutdown.offlineApps", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.shell.checkDefaultBrowser", false);
JS
# Permite enfocar el buscador por AT-SPI solo en esta instancia de LibreWolf.
GNOME_ACCESSIBILITY=1 MOZ_APP_REMOTINGNAME=whatsapp exec librewolf --no-remote --name whatsapp --profile "$perfil" "${1:-https://web.whatsapp.com}"

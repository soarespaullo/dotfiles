#!/usr/bin/env bash

THEME="$HOME/.config/rofi/themes/powermenu.rasi"

# Opções com rótulo + ícone do tema do sistema (Papirus)
LOCK="Bloquear"
SUSPEND="Suspender"
LOGOUT="Sair"
REBOOT="Reiniciar"
SHUTDOWN="Desligar"

# Opções de confirmação
YES="Sim"
NO="Não"

# Menu Principal (5 colunas)
rofi_cmd() {
    rofi -dmenu \
        -show-icons \
        -p "Gestão de Energia" \
        -theme "$THEME" \
        -me-select-entry "" \
        -me-accept-entry "MousePrimary"
}

# Menu de Confirmação (2 colunas centralizadas)
confirm_cmd() {
    rofi -dmenu \
        -show-icons \
        -p "Confirmar?" \
        -theme "$THEME" \
        -me-select-entry "" \
        -me-accept-entry "MousePrimary" \
        -theme-str 'window { width: 340px; }' \
        -theme-str 'listview { columns: 2; lines: 1; }'
}

confirm_exit() {
    sleep 0.15
    CHOICE=$(printf "%s\0icon\x1fdialog-ok\n%s\0icon\x1fdialog-cancel\n" "$YES" "$NO" | confirm_cmd)
    [[ "$CHOICE" == "$YES" ]]
}

# Loop para voltar ao menu se clicar em "Não"
while true; do
    SELECTED=$(printf "%s\0icon\x1fsystem-lock-screen\n%s\0icon\x1fsystem-suspend\n%s\0icon\x1fsystem-log-out\n%s\0icon\x1fsystem-reboot\n%s\0icon\x1fsystem-shutdown\n" \
        "$LOCK" "$SUSPEND" "$LOGOUT" "$REBOOT" "$SHUTDOWN" | rofi_cmd)

    case "$SELECTED" in
        "$SHUTDOWN")
            confirm_exit && { systemctl poweroff; break; }
            ;;
        "$REBOOT")
            confirm_exit && { systemctl reboot; break; }
            ;;
        "$SUSPEND")
            systemctl suspend
            break
            ;;
        "$LOGOUT")
            confirm_exit && { i3-msg exit; break; }
            ;;
        "$LOCK")
            "$HOME/.local/bin/lockscreen.sh"
            break
            ;;
        *)
            # Se apertar Esc ou clicar fora, encerra o loop
            break
            ;;
    esac
done

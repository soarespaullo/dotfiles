#!/usr/bin/env bash

NOTIFY_ICON=/usr/share/icons/Papirus/32x32/apps/system-software-update.svg
STATE_FILE=/tmp/polybar-yay-updates-last

# Busca atualizações apenas de pacotes do AUR (-Qum)
UPDATES=$(yay -Qum 2>/dev/null | wc -l)

# Saída para o Polybar
if (( UPDATES > 0 )); then
    echo "$UPDATES"
else
    echo "0"
fi

# Lê o último valor salvo
LAST_UPDATES=0
[[ -f "$STATE_FILE" ]] && LAST_UPDATES=$(cat "$STATE_FILE")

# Só notifica se o número de atualizações mudou
if (( UPDATES != LAST_UPDATES )); then
    echo "$UPDATES" > "$STATE_FILE"
    if (( UPDATES > 0 )); then
        # Nota: Limites ajustados para o AUR, pois costuma ter menos pacotes que os repositórios oficiais
        if (( UPDATES > 20 )); then
            notify-send -u critical -i "$NOTIFY_ICON" \
                "Atualizações AUR Críticas" "$UPDATES pacotes do AUR pendentes"
        elif (( UPDATES > 10 )); then
            notify-send -u normal -i "$NOTIFY_ICON" \
                "Atualizações AUR Recomendadas" "$UPDATES pacotes do AUR pendentes"
        else
            notify-send -u low -i "$NOTIFY_ICON" \
                "$UPDATES atualizações do AUR disponíveis"
        fi
    fi
fi

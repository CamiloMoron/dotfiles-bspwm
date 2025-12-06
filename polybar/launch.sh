#!/bin/bash

# Terminar instancias actuales de polybar
killall -q polybar

# Esperar a que los procesos se cierren
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done

# 3. Detectar monitores y lanzar una barra en cada uno
if type "xrandr"; then
  # Bucle: Por cada monitor conectado detectado por xrandr...
  for m in $(xrandr --query | grep " connected" | cut -d" " -f1); do
    
    # Define la variable MONITOR para que config.ini la lea
    export MONITOR=$m
    
    # TRUCO DEL TRAY (Bandeja de sistema):
    # La bandeja de iconos (donde sale el wifi, volumen, etc) SOLO puede estar en una barra a la vez.
    # Aquí decimos: Si es el monitor principal, activa el tray. Si no, desactívalo.
    # (Asegúrate de cambiar 'eDP-1' por TU monitor principal si es diferente)
    if [[ "$m" == "eDP-1" ]]; then
        export TRAY_POSITION=right
    else
        export TRAY_POSITION=none
    fi

    # Lanza la barra (asegúrate de que el nombre 'mybar' coincida con tu config.ini: [bar/mybar])
    polybar --reload example &
  done
else
  # Fallback por si xrandr no funciona
  polybar --reload mybar &
fi

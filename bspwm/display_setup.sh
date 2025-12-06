#!/bin/sh

# --- CONFIGURACIÓN ---
INTERNAL="eDP-1"
EXTERNAL="HDMI-2"
LID_STATE_FILE="/proc/acpi/button/lid/LID/state"

# --- DETECCIÓN ---
HDMI_CONNECTED=$(cat /sys/class/drm/card*-HDMI-A-2/status 2>/dev/null | grep -c "connected")
if [ "$HDMI_CONNECTED" -eq 0 ]; then
    HDMI_CONNECTED=$(xrandr | grep "$EXTERNAL connected" -c)
fi

if [ -f "$LID_STATE_FILE" ]; then
    LID_CLOSED=$(grep -c "closed" "$LID_STATE_FILE")
else
    LID_CLOSED=0 
fi

# --- LÓGICA DE LOS 3 ESTADOS ---

if [ "$HDMI_CONNECTED" -eq 1 ] && [ "$LID_CLOSED" -eq 1 ]; then
    # ESTADO 1: DOCKED (Tapa cerrada + HDMI)
    echo "Modo: Docked (Solo Externo)"
    xrandr --output $EXTERNAL --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output $INTERNAL --off
    
    sleep 1
    
    # REINICIALIZAR MONITORES (La solución al error)
    # Definimos que el HDMI tiene del I al X.
    bspc monitor $EXTERNAL -d I II III IV V VI VII VIII IX X
    
    # Eliminamos el interno de la memoria de bspwm
    bspc monitor $INTERNAL -r 2>/dev/null

elif [ "$HDMI_CONNECTED" -eq 1 ] && [ "$LID_CLOSED" -eq 0 ]; then
    # ESTADO 2: DUAL SCREEN (Tapa abierta + HDMI)
    echo "Modo: Dual Screen (HDMI Principal)"
    xrandr --output $EXTERNAL --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output $INTERNAL --mode 1920x1080 --pos 1920x0 --rotate normal --right-of $EXTERNAL
    
    sleep 1
    
    # REINICIALIZAR MONITORES
    # Aquí es donde fallaba antes. Ahora le decimos explícitamente:
    # "HDMI, tú eres dueño del I al V".
    # "Laptop, tú eres dueña del VI al X".
    bspc monitor $EXTERNAL -d I II III IV V
    bspc monitor $INTERNAL -d VI VII VIII IX X
    
    # Nota: bspwm se encarga solo de mover las ventanas si ya estaban abiertas.

else
    # ESTADO 3: LAPTOP (Desconectado)
    echo "Modo: Laptop"
    xrandr --output $INTERNAL --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output $EXTERNAL --off
    
    sleep 1
    
    # Definimos que la Laptop tiene TODOS
    bspc monitor $INTERNAL -d I II III IV V VI VII VIII IX X
    
    # Eliminamos el externo
    bspc monitor $EXTERNAL -r 2>/dev/null
fi

# --- REACTIVAR VISUALES ---
sleep 0.5 
killall -q polybar

# Fondo y Barra
feh --bg-fill /home/thinkpadx13/Pictures/coffee.jpg &
$HOME/.config/polybar/launch.sh &

echo "Configuración aplicada."

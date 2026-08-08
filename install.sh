#!/data/data/com.termux/files/usr/bin/bash

echo -e "\033[1;36m[+] Instalando dependencias base...\033[0m"
pkg update -y
pkg install -y figlet ncurses-utils lolcat wget

# 1. Instalar la fuente ANSI Shadow en la ruta del sistema y en ~/.figlet
FIGLET_SYS_DIR="/data/data/com.termux/files/usr/share/figlet"
FIGLET_USER_DIR="$HOME/.figlet"

mkdir -p "$FIGLET_SYS_DIR" "$FIGLET_USER_DIR"

echo -e "\033[1;36m[+] Descargando fuente ANSI Shadow...\033[0m"
wget -q -O "$FIGLET_SYS_DIR/ANSI_Shadow.flf" "https://raw.githubusercontent.com/xero/figlet-fonts/master/ANSI%20Shadow.flf"
cp "$FIGLET_SYS_DIR/ANSI_Shadow.flf" "$FIGLET_USER_DIR/ansi-shadow.flf"

# 2. Guardar el script del banner en la raíz del usuario
cat << 'BANNER_EOF' > "$HOME/.banner.sh"
clear

# 1. Obtener dimensiones y datos de almacenamiento
COLS=$(tput cols)
DISK_USAGE=$(df -h /data | awk 'NR==2 {print $5}')
DISK_USED=$(df -h /data | awk 'NR==2 {print $3}')
DISK_TOTAL=$(df -h /data | awk 'NR==2 {print $2}')

# 2. Disk Usage ARRIBA del marco
DISK_TEXT="[X] Disk usage: ${DISK_USAGE} | U${DISK_USED} of T${DISK_TOTAL}"
DISK_LEN=${#DISK_TEXT}
PAD_DISK=$(( (COLS - DISK_LEN) / 2 ))
[ $PAD_DISK -lt 0 ] && PAD_DISK=0
SPACES_DISK=$(printf '%*s' "$PAD_DISK" "")

echo -e "${SPACES_DISK}\033[1;32m${DISK_TEXT}\033[0m"

# 3. Borde Superior Limpio
TOP_DASHES_LEN=$(( COLS - 2 ))
[ $TOP_DASHES_LEN -lt 0 ] && TOP_DASHES_LEN=0
TOP_DASHES=$(printf '─%.0s' $(seq 1 $TOP_DASHES_LEN))

echo -e "\033[1;36m┌${TOP_DASHES}┐\033[0m"

# 4. Banner MORTE CHAPIN
TMP_BANNER=$(mktemp)
FONT_PATH="$HOME/.figlet/ansi-shadow.flf"

if [ -f "$FONT_PATH" ]; then
    figlet -w 200 -f "$FONT_PATH" "MORTE CHAPIN" > "$TMP_BANNER"
else
    figlet -w 200 -f ANSI_Shadow "MORTE CHAPIN" > "$TMP_BANNER"
fi

INNER_WIDTH=$(( COLS - 4 ))
TMP_CENTERED=$(mktemp)

while IFS= read -r line || [ -n "$line" ]; do
    LINE_LEN=${#line}
    PAD_TOTAL=$(( INNER_WIDTH - LINE_LEN ))
    if [ $PAD_TOTAL -gt 0 ]; then
        PAD_LEFT=$(( PAD_TOTAL / 2 ))
        PAD_RIGHT=$(( PAD_TOTAL - PAD_LEFT ))
    else
        PAD_LEFT=0
        PAD_RIGHT=0
    fi

    SPACES_L=$(printf '%*s' "$PAD_LEFT" "")
    SPACES_R=$(printf '%*s' "$PAD_RIGHT" "")

    echo "${SPACES_L}${line}${SPACES_R}" >> "$TMP_CENTERED"
done < "$TMP_BANNER"

COLOR_BLOCK=$(lolcat -f -p 1.5 -s 20 "$TMP_CENTERED")

while IFS= read -r line; do
    echo -e "\033[1;36m│ \033[0m${line}\033[1;36m │\033[0m"
done <<< "$COLOR_BLOCK"

rm -f "$TMP_BANNER" "$TMP_CENTERED"

# 5. Borde Inferior Limpio
BOT_DASHES_LEN=$(( COLS - 2 ))
[ $BOT_DASHES_LEN -lt 0 ] && BOT_DASHES_LEN=0
BOT_DASHES=$(printf '─%.0s' $(seq 1 $BOT_DASHES_LEN))

echo -e "\033[1;36m└${BOT_DASHES}┘\033[0m"

# 6. Fecha y Hora en Español
DIAS_ESP=("Domingo" "Lunes" "Martes" "Miércoles" "Jueves" "Viernes" "Sábado")
MESES_ESP=("Enero" "Febrero" "Marzo" "Abril" "Mayo" "Junio" "Julio" "Agosto" "Septiembre" "Octubre" "Noviembre" "Diciembre")

N_DIA=$(date +%w)
N_MES=$((10#$(date +%m) - 1))

DIA_TXT="${DIAS_ESP[$N_DIA]}"
MES_TXT="${MESES_ESP[$N_MES]}"
NUM_DIA=$(date +%d)
ANIO=$(date +%Y)
HORA=$(date +"%I:%M:%S %p")

DATE_LEFT="${DIA_TXT} ${NUM_DIA}-${MES_TXT} - ${ANIO} - ${HORA}"

echo -e "\033[1;36m[\033[1;32mX\033[1;36m] \033[1;32m${DATE_LEFT}\033[0m"

# 7. Prompt
export PS1='\[\033[1;36m\]┌──[\033[1;34mMORTE\033[1;33m⚡\033[1;32mCHAPIN\033[1;36m]──[\[\033[1;37m\]\w\[\033[1;36m\]]\n  \[\033[1;33m\]❯\[\033[1;31m\]❯\[\033[1;32m\]❯ \[\033[0m\]'
BANNER_EOF

chmod +x "$HOME/.banner.sh"

# 3. Enlazar en ~/.bashrc
if ! grep -q "source ~/.banner.sh" "$HOME/.bashrc" 2>/devnull; then
    echo "" >> "$HOME/.bashrc"
    echo "source ~/.banner.sh" >> "$HOME/.bashrc"
fi

echo -e "\033[1;32m[✓] Instalación completa sin errores. Ejecuta 'source ~/.bashrc' o reinicia Termux.\033[0m"

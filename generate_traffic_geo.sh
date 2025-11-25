#!/bin/bash

# Script para generar tráfico desde diferentes países
# Simula usuarios de todo el mundo navegando la aplicación

BASE_URL="http://localhost:3000"
COLORS=('\033[0;32m' '\033[0;33m' '\033[0;34m' '\033[0;35m' '\033[0;36m')
NC='\033[0m' # No Color

echo "=========================================="
echo "  Generador de Tráfico Global"
echo "  Shoe Store - Multi-Country Traffic"
echo "=========================================="
echo ""

# IPs públicas de diferentes países (rangos reales)
# Fuente: Regional Internet Registries (RIRs)
declare -A COUNTRIES
COUNTRIES["🇺🇸 USA"]="8.8.8.8"
COUNTRIES["🇲🇽 Mexico"]="187.190.255.1"
COUNTRIES["🇧🇷 Brasil"]="200.160.2.3"
COUNTRIES["🇦🇷 Argentina"]="190.210.50.1"
COUNTRIES["🇨🇱 Chile"]="190.98.255.1"
COUNTRIES["🇨🇴 Colombia"]="181.129.255.1"
COUNTRIES["🇪🇸 España"]="83.36.255.1"
COUNTRIES["🇬🇧 UK"]="80.169.255.1"
COUNTRIES["🇩🇪 Alemania"]="85.25.255.1"
COUNTRIES["🇫🇷 Francia"]="80.12.255.1"
COUNTRIES["🇮🇹 Italia"]="151.11.255.1"
COUNTRIES["🇯🇵 Japón"]="133.1.255.1"
COUNTRIES["🇨🇳 China"]="121.48.255.1"
COUNTRIES["🇮🇳 India"]="106.51.255.1"
COUNTRIES["🇦🇺 Australia"]="1.128.255.1"
COUNTRIES["🇿🇦 Sudáfrica"]="41.0.255.1"
COUNTRIES["🇷🇺 Rusia"]="5.9.255.1"
COUNTRIES["🇰🇷 Corea"]="1.201.255.1"
COUNTRIES["🇨🇦 Canada"]="24.156.255.1"
COUNTRIES["🇳🇱 Holanda"]="145.53.255.1"

# User agents típicos por región
declare -A USER_AGENTS
USER_AGENTS["Americas"]="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
USER_AGENTS["Europe"]="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
USER_AGENTS["Asia"]="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
USER_AGENTS["Mobile"]="Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

# Idiomas por región
declare -A LANGUAGES
LANGUAGES["Americas"]="es-MX,es;q=0.9,en;q=0.8"
LANGUAGES["Europe"]="en-GB,en;q=0.9,es;q=0.8"
LANGUAGES["Asia"]="ja,en;q=0.9"
LANGUAGES["Mobile"]="en-US,en;q=0.9"

# Función para imprimir con color
print_action() {
    local color=${COLORS[$RANDOM % ${#COLORS[@]}]}
    echo -e "${color}[Usuario $1 - $2]${NC} $3"
}

# Función para hacer una pausa aleatoria
random_pause() {
    sleep $(awk -v min=0.3 -v max=1.5 'BEGIN{srand(); print min+rand()*(max-min)}')
}

# Función para seleccionar país aleatorio
get_random_country() {
    local countries_array=(${!COUNTRIES[@]})
    local random_index=$((RANDOM % ${#countries_array[@]}))
    echo "${countries_array[$random_index]}"
}

# Función para obtener región por país
get_region() {
    local country=$1
    case $country in
        *USA*|*Mexico*|*Brasil*|*Argentina*|*Chile*|*Colombia*|*Canada*)
            echo "Americas"
            ;;
        *España*|*UK*|*Alemania*|*Francia*|*Italia*|*Holanda*|*Rusia*)
            echo "Europe"
            ;;
        *Japón*|*China*|*India*|*Corea*)
            echo "Asia"
            ;;
        *Australia*|*Sudáfrica*)
            echo "Mobile"
            ;;
        *)
            echo "Americas"
            ;;
    esac
}

# Función para simular un usuario desde un país específico
simulate_user_from_country() {
    local user_num=$1
    local country=$2
    local ip=${COUNTRIES[$country]}
    local region=$(get_region "$country")
    local user_agent=${USER_AGENTS[$region]}
    local language=${LANGUAGES[$region]}
    local session_cookie="session_geo_${user_num}_$(date +%s).txt"

    print_action $user_num "$country" "Iniciando navegación (IP: $ip)"

    # Headers para simular origen geográfico
    local curl_headers=(
        -H "X-Forwarded-For: $ip"
        -H "X-Real-IP: $ip"
        -H "User-Agent: $user_agent"
        -H "Accept-Language: $language"
    )

    print_action $user_num "$country" "Visitando página principal..."
    curl -s -c $session_cookie "${curl_headers[@]}" "$BASE_URL/" > /dev/null
    random_pause

    print_action $user_num "$country" "Navegando al catálogo..."
    curl -s -b $session_cookie "${curl_headers[@]}" "$BASE_URL/shoes" > /dev/null
    random_pause

    # Ver 2-4 zapatos aleatorios
    local num_views=$((RANDOM % 3 + 2))
    for i in $(seq 1 $num_views); do
        local shoe_id=$((RANDOM % 16 + 1))
        print_action $user_num "$country" "Viendo zapato ID: $shoe_id"
        curl -s -b $session_cookie "${curl_headers[@]}" "$BASE_URL/shoes/$shoe_id" > /dev/null
        random_pause
    done

    # 65% probabilidad de agregar al carrito (varía por región)
    local cart_probability=6
    if [[ $region == "Asia" ]]; then
        cart_probability=7  # Asia compra más
    elif [[ $region == "Europe" ]]; then
        cart_probability=5  # Europa más conservadora
    fi

    if [ $((RANDOM % 10)) -lt $cart_probability ]; then
        local num_items=$((RANDOM % 3 + 1))
        for i in $(seq 1 $num_items); do
            local shoe_id=$((RANDOM % 16 + 1))
            print_action $user_num "$country" "Agregando zapato ID: $shoe_id al carrito"
            curl -s -b $session_cookie -c $session_cookie "${curl_headers[@]}" -X POST "$BASE_URL/cart/add/$shoe_id" > /dev/null
            random_pause
        done

        print_action $user_num "$country" "Viendo carrito..."
        curl -s -b $session_cookie "${curl_headers[@]}" "$BASE_URL/cart" > /dev/null
        random_pause

        # 55% probabilidad de completar pedido
        if [ $((RANDOM % 10)) -lt 5 ]; then
            print_action $user_num "$country" "Yendo al checkout..."
            curl -s -b $session_cookie "${curl_headers[@]}" "$BASE_URL/orders/new" > /dev/null
            random_pause

            # Obtener CSRF token
            csrf_token=$(curl -s -b $session_cookie "${curl_headers[@]}" "$BASE_URL/orders/new" | grep -o 'csrf-token" content="[^"]*' | sed 's/csrf-token" content="//')

            # Nombres según región
            local names
            if [[ $region == "Americas" ]]; then
                names=("Juan García" "María López" "Carlos Rodríguez" "Ana Martínez" "Luis Hernández")
            elif [[ $region == "Europe" ]]; then
                names=("John Smith" "Emma Johnson" "Oliver Brown" "Sophie Wilson" "James Davis")
            elif [[ $region == "Asia" ]]; then
                names=("Yuki Tanaka" "Hiroshi Sato" "Mei Chen" "Wei Liu" "Raj Kumar")
            else
                names=("Michael Jones" "Sarah Williams" "David Taylor" "Emily Anderson" "Chris Martin")
            fi

            local name=${names[$RANDOM % ${#names[@]}]}
            local email=$(echo $name | tr ' ' '.' | tr '[:upper:]' '[:lower:]')@test.com

            print_action $user_num "$country" "Creando pedido para: $name"
            curl -s -b $session_cookie "${curl_headers[@]}" \
                -X POST "$BASE_URL/orders" \
                -H "Content-Type: application/x-www-form-urlencoded" \
                -d "order[customer_name]=$name&order[customer_email]=$email&authenticity_token=$csrf_token" \
                > /dev/null

            print_action $user_num "$country" "✓ Pedido completado!"
        else
            print_action $user_num "$country" "❌ Abandonó el carrito"
        fi
    else
        print_action $user_num "$country" "👀 Solo navegó, no compró"
    fi

    # Limpiar cookie
    rm -f $session_cookie
    echo ""
}

# Número de usuarios a simular (default: 20)
NUM_USERS=${1:-20}

echo "Simulando $NUM_USERS usuarios desde diferentes países..."
echo ""

# Simular usuarios desde países aleatorios
for i in $(seq 1 $NUM_USERS); do
    # Seleccionar país aleatorio
    country=$(get_random_country)

    # Simular usuario en background
    simulate_user_from_country $i "$country" &

    # Limitar a 4 usuarios concurrentes
    if [ $((i % 4)) -eq 0 ]; then
        wait
    fi

    # Pausa entre usuarios
    sleep 0.3
done

# Esperar a que todos terminen
wait

echo ""
echo "=========================================="
echo "  Tráfico global generado exitosamente!"
echo "=========================================="
echo ""
echo "📊 Verifica los datos en Kibana:"
echo ""
echo "  1. APM Backend:"
echo "     http://localhost:5601/app/apm/services/shoe_store"
echo ""
echo "  2. Discover con KQL geográfico:"
echo "     service.name: \"shoe_store\""
echo "     Agrega campo: client.geo.country_name"
echo ""
echo "  3. Crear mapa de calor:"
echo "     Dashboard → Create → Maps"
echo "     Usa campo: client.ip"
echo ""
echo "📍 Países simulados:"
for country in "${!COUNTRIES[@]}"; do
    echo "   - $country (${COUNTRIES[$country]})"
done | sort
echo ""

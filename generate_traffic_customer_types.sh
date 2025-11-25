#!/bin/bash

# Script para generar tráfico con diferentes tipos de clientes
# Simula comportamientos distintos según el perfil del cliente

BASE_URL="http://localhost:3000"
COLORS=('\033[0;32m' '\033[0;33m' '\033[0;34m' '\033[0;35m' '\033[0;36m')
NC='\033[0m' # No Color

echo "=========================================="
echo "  Generador de Tráfico por Tipo de Cliente"
echo "  Shoe Store - Customer Segmentation"
echo "=========================================="
echo ""

# Función para imprimir con color
print_action() {
    local color=${COLORS[$RANDOM % ${#COLORS[@]}]}
    echo -e "${color}[$1 - $2]${NC} $3"
}

# Función para hacer una pausa aleatoria
random_pause() {
    sleep $(awk -v min=$1 -v max=$2 'BEGIN{srand(); print min+rand()*(max-min)}')
}

# Simular cliente VIP/Premium
# - Ve muchos productos
# - Compra items caros
# - Alta probabilidad de conversión (80%)
# - Compra múltiples items
simulate_vip_customer() {
    local user_num=$1
    local session_cookie="session_vip_${user_num}_$(date +%s).txt"

    local vip_names=("Elizabeth Windsor" "Robert Vanderbilt" "Catherine Rothschild" "William Morgan" "Victoria Sterling")
    local name=${vip_names[$RANDOM % ${#vip_names[@]}]}
    local email=$(echo $name | tr ' ' '.' | tr '[:upper:]' '[:lower:]')@premium.com

    print_action "Cliente VIP #$user_num" "💎 $name" "Iniciando sesión premium..."

    curl -s -c $session_cookie -H "X-Customer-Type: VIP" -H "X-Customer-Tier: Premium" "$BASE_URL/" > /dev/null
    random_pause 0.5 1.0

    print_action "Cliente VIP #$user_num" "💎 $name" "Navegando al catálogo..."
    curl -s -b $session_cookie "$BASE_URL/shoes" > /dev/null
    random_pause 0.3 0.8

    # VIPs ven 5-8 productos (muy activos)
    local num_views=$((RANDOM % 4 + 5))
    print_action "Cliente VIP #$user_num" "💎 $name" "Revisando $num_views productos cuidadosamente..."
    for i in $(seq 1 $num_views); do
        local shoe_id=$((RANDOM % 16 + 1))
        curl -s -b $session_cookie "$BASE_URL/shoes/$shoe_id" > /dev/null
        random_pause 0.2 0.5
    done

    # VIPs compran 3-5 items (alta probabilidad: 80%)
    if [ $((RANDOM % 10)) -lt 8 ]; then
        local num_items=$((RANDOM % 3 + 3))
        print_action "Cliente VIP #$user_num" "💎 $name" "Agregando $num_items items al carrito..."
        for i in $(seq 1 $num_items); do
            # Preferencia por items caros (IDs 10-16 son más caros)
            local shoe_id=$((RANDOM % 7 + 10))
            curl -s -b $session_cookie -c $session_cookie -X POST "$BASE_URL/cart/add/$shoe_id" > /dev/null
            random_pause 0.2 0.4
        done

        curl -s -b $session_cookie "$BASE_URL/cart" > /dev/null
        random_pause 0.5 1.0

        # 90% de VIPs completan la compra
        if [ $((RANDOM % 10)) -lt 9 ]; then
            curl -s -b $session_cookie "$BASE_URL/orders/new" > /dev/null
            csrf_token=$(curl -s -b $session_cookie "$BASE_URL/orders/new" | grep -o 'csrf-token" content="[^"]*' | sed 's/csrf-token" content="//')

            print_action "Cliente VIP #$user_num" "💎 $name" "✓ Completando pedido premium..."
            curl -s -b $session_cookie -X POST "$BASE_URL/orders" \
                -H "Content-Type: application/x-www-form-urlencoded" \
                -H "X-Customer-Type: VIP" \
                -d "order[customer_name]=$name&order[customer_email]=$email&authenticity_token=$csrf_token" > /dev/null
            print_action "Cliente VIP #$user_num" "💎 $name" "✨ Pedido VIP completado!"
        fi
    fi

    rm -f $session_cookie
    echo ""
}

# Simular cliente regular/frecuente
# - Ve varios productos
# - Probabilidad media de conversión (60%)
# - Compra 1-3 items
simulate_regular_customer() {
    local user_num=$1
    local session_cookie="session_regular_${user_num}_$(date +%s).txt"

    local names=("John Smith" "Mary Johnson" "James Williams" "Patricia Brown" "Michael Jones")
    local name=${names[$RANDOM % ${#names[@]}]}
    local email=$(echo $name | tr ' ' '.' | tr '[:upper:]' '[:lower:]')@email.com

    print_action "Cliente Regular #$user_num" "👤 $name" "Iniciando sesión..."

    curl -s -c $session_cookie -H "X-Customer-Type: Regular" "$BASE_URL/" > /dev/null
    random_pause 0.8 1.5

    curl -s -b $session_cookie "$BASE_URL/shoes" > /dev/null
    random_pause 0.5 1.0

    # Clientes regulares ven 3-5 productos
    local num_views=$((RANDOM % 3 + 3))
    for i in $(seq 1 $num_views); do
        local shoe_id=$((RANDOM % 16 + 1))
        print_action "Cliente Regular #$user_num" "👤 $name" "Viendo zapato #$shoe_id"
        curl -s -b $session_cookie "$BASE_URL/shoes/$shoe_id" > /dev/null
        random_pause 0.5 1.0
    done

    # 60% de conversión
    if [ $((RANDOM % 10)) -lt 6 ]; then
        local num_items=$((RANDOM % 3 + 1))
        for i in $(seq 1 $num_items); do
            local shoe_id=$((RANDOM % 16 + 1))
            print_action "Cliente Regular #$user_num" "👤 $name" "Agregando item al carrito"
            curl -s -b $session_cookie -c $session_cookie -X POST "$BASE_URL/cart/add/$shoe_id" > /dev/null
            random_pause 0.3 0.7
        done

        curl -s -b $session_cookie "$BASE_URL/cart" > /dev/null
        random_pause 0.8 1.5

        # 70% completan
        if [ $((RANDOM % 10)) -lt 7 ]; then
            curl -s -b $session_cookie "$BASE_URL/orders/new" > /dev/null
            csrf_token=$(curl -s -b $session_cookie "$BASE_URL/orders/new" | grep -o 'csrf-token" content="[^"]*' | sed 's/csrf-token" content="//')

            print_action "Cliente Regular #$user_num" "👤 $name" "Creando pedido..."
            curl -s -b $session_cookie -X POST "$BASE_URL/orders" \
                -H "Content-Type: application/x-www-form-urlencoded" \
                -d "order[customer_name]=$name&order[customer_email]=$email&authenticity_token=$csrf_token" > /dev/null
            print_action "Cliente Regular #$user_num" "👤 $name" "✓ Pedido completado"
        else
            print_action "Cliente Regular #$user_num" "👤 $name" "❌ Abandonó en checkout"
        fi
    else
        print_action "Cliente Regular #$user_num" "👤 $name" "👀 Solo navegó"
    fi

    rm -f $session_cookie
    echo ""
}

# Simular cliente nuevo/primerizo
# - Ve pocos productos
# - Baja conversión (30%)
# - Compra 1 item si compra
simulate_new_customer() {
    local user_num=$1
    local session_cookie="session_new_${user_num}_$(date +%s).txt"

    local names=("Alex Turner" "Sam Morgan" "Taylor Reed" "Jordan Lee" "Casey Park")
    local name=${names[$RANDOM % ${#names[@]}]}
    local email=$(echo $name | tr ' ' '.' | tr '[:upper:]' '[:lower:]')@newuser.com

    print_action "Cliente Nuevo #$user_num" "🆕 $name" "Primera visita al sitio..."

    curl -s -c $session_cookie -H "X-Customer-Type: New" "$BASE_URL/" > /dev/null
    random_pause 1.0 2.0  # Nuevos son más lentos

    curl -s -b $session_cookie "$BASE_URL/shoes" > /dev/null
    random_pause 1.0 1.5

    # Nuevos solo ven 2-3 productos
    local num_views=$((RANDOM % 2 + 2))
    for i in $(seq 1 $num_views); do
        local shoe_id=$((RANDOM % 16 + 1))
        print_action "Cliente Nuevo #$user_num" "🆕 $name" "Explorando zapato #$shoe_id"
        curl -s -b $session_cookie "$BASE_URL/shoes/$shoe_id" > /dev/null
        random_pause 0.8 1.5
    done

    # Solo 30% agregan al carrito
    if [ $((RANDOM % 10)) -lt 3 ]; then
        local shoe_id=$((RANDOM % 16 + 1))
        print_action "Cliente Nuevo #$user_num" "🆕 $name" "Agregando primer item"
        curl -s -b $session_cookie -c $session_cookie -X POST "$BASE_URL/cart/add/$shoe_id" > /dev/null
        random_pause 0.5 1.0

        curl -s -b $session_cookie "$BASE_URL/cart" > /dev/null
        random_pause 1.0 2.0

        # Solo 40% de los que agregan completan (muy bajo)
        if [ $((RANDOM % 10)) -lt 4 ]; then
            curl -s -b $session_cookie "$BASE_URL/orders/new" > /dev/null
            csrf_token=$(curl -s -b $session_cookie "$BASE_URL/orders/new" | grep -o 'csrf-token" content="[^"]*' | sed 's/csrf-token" content="//')

            print_action "Cliente Nuevo #$user_num" "🆕 $name" "Primera compra..."
            curl -s -b $session_cookie -X POST "$BASE_URL/orders" \
                -H "Content-Type: application/x-www-form-urlencoded" \
                -d "order[customer_name]=$name&order[customer_email]=$email&authenticity_token=$csrf_token" > /dev/null
            print_action "Cliente Nuevo #$user_num" "🆕 $name" "🎉 Primera compra exitosa!"
        else
            print_action "Cliente Nuevo #$user_num" "🆕 $name" "❌ Abandonó carrito (inseguro)"
        fi
    else
        print_action "Cliente Nuevo #$user_num" "🆕 $name" "👀 Solo exploró (no confía aún)"
    fi

    rm -f $session_cookie
    echo ""
}

# Simular window shopper (mirón)
# - Ve muchos productos pero no compra
# - 5% de conversión
simulate_window_shopper() {
    local user_num=$1
    local session_cookie="session_shopper_${user_num}_$(date +%s).txt"

    print_action "Window Shopper #$user_num" "👁️ Visitor" "Curioseando..."

    curl -s -c $session_cookie -H "X-Customer-Type: Browser" "$BASE_URL/" > /dev/null
    random_pause 0.5 1.0

    curl -s -b $session_cookie "$BASE_URL/shoes" > /dev/null
    random_pause 0.3 0.7

    # Ven muchos productos rápidamente
    local num_views=$((RANDOM % 6 + 4))
    for i in $(seq 1 $num_views); do
        local shoe_id=$((RANDOM % 16 + 1))
        curl -s -b $session_cookie "$BASE_URL/shoes/$shoe_id" > /dev/null
        random_pause 0.2 0.5
    done

    # Solo 5% compran
    if [ $((RANDOM % 20)) -eq 0 ]; then
        print_action "Window Shopper #$user_num" "👁️ Visitor" "¡Sorpresa! Decidió comprar"
        local shoe_id=$((RANDOM % 16 + 1))
        curl -s -b $session_cookie -c $session_cookie -X POST "$BASE_URL/cart/add/$shoe_id" > /dev/null
        curl -s -b $session_cookie "$BASE_URL/cart" > /dev/null

        curl -s -b $session_cookie "$BASE_URL/orders/new" > /dev/null
        csrf_token=$(curl -s -b $session_cookie "$BASE_URL/orders/new" | grep -o 'csrf-token" content="[^"]*' | sed 's/csrf-token" content="//')

        curl -s -b $session_cookie -X POST "$BASE_URL/orders" \
            -H "Content-Type: application/x-www-form-urlencoded" \
            -d "order[customer_name]=Impulse Buyer&order[customer_email]=impulse@shopper.com&authenticity_token=$csrf_token" > /dev/null
        print_action "Window Shopper #$user_num" "👁️ Visitor" "✓ Compra impulsiva!"
    else
        print_action "Window Shopper #$user_num" "👁️ Visitor" "👀 Solo miró y se fue"
    fi

    rm -f $session_cookie
    echo ""
}

# Main: Simular mix de tipos de clientes
NUM_CUSTOMERS=${1:-30}

echo "Simulando $NUM_CUSTOMERS clientes de diferentes tipos..."
echo ""
echo "📊 Distribución de tipos:"
echo "   💎 VIP/Premium: ~20%"
echo "   👤 Regular: ~40%"
echo "   🆕 Nuevo: ~25%"
echo "   👁️  Window Shoppers: ~15%"
echo ""

for i in $(seq 1 $NUM_CUSTOMERS); do
    # Distribuir tipos de clientes según porcentajes
    rand=$((RANDOM % 100))

    if [ $rand -lt 20 ]; then
        # 20% VIP
        simulate_vip_customer $i &
    elif [ $rand -lt 60 ]; then
        # 40% Regular
        simulate_regular_customer $i &
    elif [ $rand -lt 85 ]; then
        # 25% Nuevo
        simulate_new_customer $i &
    else
        # 15% Window Shopper
        simulate_window_shopper $i &
    fi

    # Limitar concurrencia
    if [ $((i % 5)) -eq 0 ]; then
        wait
    fi

    sleep 0.2
done

wait

echo ""
echo "=========================================="
echo "  Simulación de tipos de cliente completa!"
echo "=========================================="
echo ""
echo "📊 Analiza los datos en Kibana usando:"
echo ""
echo "  KQL por tipo de cliente:"
echo "  service.name: \"shoe_store\" AND labels.customer_type: \"VIP\""
echo "  service.name: \"shoe_store\" AND labels.customer_type: \"Regular\""
echo "  service.name: \"shoe_store\" AND labels.customer_type: \"New\""
echo ""
echo "  Tasa de conversión por segmento:"
echo "  Dashboard → Lens → Agregar filtros por customer_type"
echo ""

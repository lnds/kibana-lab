#!/bin/bash

# Script para generar tráfico en la aplicación de zapatos
# Simula usuarios navegando, agregando al carrito y creando pedidos

BASE_URL="http://localhost:3000"
COLORS=('\033[0;32m' '\033[0;33m' '\033[0;34m' '\033[0;35m' '\033[0;36m')
NC='\033[0m' # No Color

echo "======================================"
echo "  Generador de Tráfico - Shoe Store"
echo "======================================"
echo ""

# Función para imprimir con color
print_action() {
    local color=${COLORS[$RANDOM % ${#COLORS[@]}]}
    echo -e "${color}[Usuario $1]${NC} $2"
}

# Función para hacer una pausa aleatoria (simula tiempo de navegación)
random_pause() {
    sleep $(awk -v min=0.5 -v max=2 'BEGIN{srand(); print min+rand()*(max-min)}')
}

# Función para simular un usuario navegando
simulate_user() {
    local user_num=$1
    local session_cookie="session_${user_num}_$(date +%s).txt"

    print_action $user_num "Visitando página principal..."
    curl -s -c $session_cookie "$BASE_URL/" > /dev/null
    random_pause

    print_action $user_num "Navegando al catálogo de zapatos..."
    curl -s -b $session_cookie "$BASE_URL/shoes" > /dev/null
    random_pause

    # Ver detalles de 2-4 zapatos aleatorios
    local num_views=$((RANDOM % 3 + 2))
    for i in $(seq 1 $num_views); do
        local shoe_id=$((RANDOM % 16 + 1))
        print_action $user_num "Viendo detalles del zapato ID: $shoe_id"
        curl -s -b $session_cookie "$BASE_URL/shoes/$shoe_id" > /dev/null
        random_pause
    done

    # 70% de probabilidad de agregar al carrito
    if [ $((RANDOM % 10)) -lt 7 ]; then
        local num_items=$((RANDOM % 3 + 1))
        for i in $(seq 1 $num_items); do
            local shoe_id=$((RANDOM % 16 + 1))
            print_action $user_num "Agregando zapato ID: $shoe_id al carrito"
            curl -s -b $session_cookie -c $session_cookie -X POST "$BASE_URL/cart/add/$shoe_id" > /dev/null
            random_pause
        done

        print_action $user_num "Viendo carrito..."
        curl -s -b $session_cookie "$BASE_URL/cart" > /dev/null
        random_pause

        # 60% de probabilidad de completar el pedido
        if [ $((RANDOM % 10)) -lt 6 ]; then
            print_action $user_num "Navegando al formulario de pedido..."
            curl -s -b $session_cookie "$BASE_URL/orders/new" > /dev/null
            random_pause

            # Obtener el CSRF token
            csrf_token=$(curl -s -b $session_cookie "$BASE_URL/orders/new" | grep -o 'csrf-token" content="[^"]*' | sed 's/csrf-token" content="//')

            # Crear pedido
            local names=("Juan Pérez" "María García" "Carlos López" "Ana Martínez" "Luis Rodríguez")
            local name=${names[$RANDOM % ${#names[@]}]}
            local email=$(echo $name | tr ' ' '.' | tr '[:upper:]' '[:lower:]')@test.com

            print_action $user_num "Creando pedido para: $name"
            curl -s -b $session_cookie \
                -X POST "$BASE_URL/orders" \
                -H "Content-Type: application/x-www-form-urlencoded" \
                -d "order[customer_name]=$name&order[customer_email]=$email&authenticity_token=$csrf_token" \
                > /dev/null

            print_action $user_num "✓ Pedido completado!"
        else
            print_action $user_num "Abandonó el carrito"
        fi
    else
        print_action $user_num "Salió sin agregar nada al carrito"
    fi

    # Limpiar cookie
    rm -f $session_cookie
    echo ""
}

# Número de usuarios a simular (default: 10)
NUM_USERS=${1:-10}

echo "Simulando $NUM_USERS usuarios navegando la aplicación..."
echo ""

# Simular usuarios en paralelo (máximo 3 a la vez)
for i in $(seq 1 $NUM_USERS); do
    simulate_user $i &

    # Limitar a 3 usuarios concurrentes
    if [ $((i % 3)) -eq 0 ]; then
        wait
    fi

    # Pequeña pausa entre usuarios
    sleep 0.5
done

# Esperar a que todos terminen
wait

echo ""
echo "======================================"
echo "  Tráfico generado exitosamente!"
echo "======================================"
echo ""
echo "Ahora puedes ver los datos en Kibana:"
echo "  - APM Backend: http://localhost:5601/app/apm/services/shoe_store"
echo "  - APM Frontend: http://localhost:5601/app/apm/services/shoe_store_frontend"
echo "  - Discover: http://localhost:5601/app/discover"
echo ""

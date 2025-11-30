#!/bin/bash

# FRESCO Demonstration Script
# Privacy Preservation in Distributed Databases

set -e

echo "=========================================="
echo "FRESCO Framework Demonstration"
echo "Privacy Preservation in Distributed Databases"
echo "=========================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "Error: Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

echo "✓ Docker and Docker Compose are available"
echo ""

# Ask user which compose file to use
echo "Select protocol suite:"
echo "1) Dummy Arithmetic (default - for demonstration)"
echo "2) SPDZ Protocol (secure - requires preprocessing)"
read -p "Enter choice [1]: " choice
choice=${choice:-1}

if [ "$choice" == "2" ]; then
    echo ""
    echo "Using SPDZ protocol suite..."
    COMPOSE_FILE="docker-compose-spdz.yml"
    
    # Check if SPDZ compose file exists, if not create it
    if [ ! -f "$COMPOSE_FILE" ]; then
        echo "Creating SPDZ docker-compose file..."
        cat > "$COMPOSE_FILE" << 'EOF'
version: '3.8'
services:
  alice:
    build: ../..
    container_name: fresco_alice
    hostname: alice
    networks:
      - fresco-network
    expose:
      - "8080"
    entrypoint:
      - java
      - -jar
      - /home/fresco/demos/sum/target/fresco-demo-sum.jar
      - -i
      - "1"
      - -s
      - spdz
      - -Dspdz.preprocessingStrategy=DUMMY
      - -p
      - "1:alice:8080"
      - -p
      - "2:bob:8080"
      - -l
      - "INFO"
    labels:
      - "role=party1"
      - "name=alice"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  bob:
    build: ../..
    container_name: fresco_bob
    hostname: bob
    networks:
      - fresco-network
    expose:
      - "8080"
    entrypoint:
      - java
      - -jar
      - /home/fresco/demos/sum/target/fresco-demo-sum.jar
      - -i
      - "2"
      - -s
      - spdz
      - -Dspdz.preprocessingStrategy=DUMMY
      - -p
      - "1:alice:8080"
      - -p
      - "2:bob:8080"
      - -l
      - "INFO"
    labels:
      - "role=party2"
      - "name=bob"
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
    depends_on:
      - alice

networks:
  fresco-network:
    driver: bridge
    name: fresco-demo-network
EOF
    fi
else
    echo ""
    echo "Using Dummy Arithmetic protocol suite..."
    COMPOSE_FILE="docker-compose-demo.yml"
fi

echo ""
echo "Building and starting containers..."
echo "This may take several minutes on first run..."
echo ""

# Build and run
docker-compose -f "$COMPOSE_FILE" up --build

echo ""
echo "=========================================="
echo "Demonstration completed!"
echo "=========================================="
echo ""
echo "To view logs:"
echo "  docker-compose -f $COMPOSE_FILE logs"
echo ""
echo "To stop containers:"
echo "  docker-compose -f $COMPOSE_FILE down"
echo ""




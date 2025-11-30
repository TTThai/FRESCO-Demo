# FRESCO Demonstration Script for Windows PowerShell
# Privacy Preservation in Distributed Databases

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "FRESCO Framework Demonstration" -ForegroundColor Cyan
Write-Host "Privacy Preservation in Distributed Databases" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is installed
try {
    $dockerVersion = docker --version
    Write-Host "✓ Docker is available: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "Error: Docker is not installed. Please install Docker Desktop first." -ForegroundColor Red
    exit 1
}

# Check if Docker Compose is installed
try {
    $composeVersion = docker-compose --version
    Write-Host "✓ Docker Compose is available: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "Error: Docker Compose is not installed. Please install Docker Compose first." -ForegroundColor Red
    exit 1
}

# Check if Docker is running
try {
    docker info | Out-Null
    Write-Host "✓ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "Error: Docker is not running. Please start Docker Desktop first." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Ask user which compose file to use
Write-Host "Select protocol suite:" -ForegroundColor Yellow
Write-Host "1) Dummy Arithmetic (default - for demonstration)"
Write-Host "2) SPDZ Protocol (secure - requires preprocessing)"
$choice = Read-Host "Enter choice [1]"
if ([string]::IsNullOrWhiteSpace($choice)) { $choice = "1" }

if ($choice -eq "2") {
    Write-Host ""
    Write-Host "Using SPDZ protocol suite..." -ForegroundColor Yellow
    $COMPOSE_FILE = "docker-compose-spdz.yml"
    
    # Check if SPDZ compose file exists, if not create it
    if (-not (Test-Path $COMPOSE_FILE)) {
        Write-Host "Creating SPDZ docker-compose file..." -ForegroundColor Yellow
        @"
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
"@ | Out-File -FilePath $COMPOSE_FILE -Encoding UTF8
    }
} else {
    Write-Host ""
    Write-Host "Using Dummy Arithmetic protocol suite..." -ForegroundColor Yellow
    $COMPOSE_FILE = "docker-compose-demo.yml"
}

Write-Host ""
Write-Host "Building and starting containers..." -ForegroundColor Yellow
Write-Host "This may take several minutes on first run..." -ForegroundColor Yellow
Write-Host ""

# Build and run
docker-compose -f $COMPOSE_FILE up --build

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Demonstration completed!" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "To view logs:" -ForegroundColor Yellow
Write-Host "  docker-compose -f $COMPOSE_FILE logs"
Write-Host ""
Write-Host "To stop containers:" -ForegroundColor Yellow
Write-Host "  docker-compose -f $COMPOSE_FILE down"
Write-Host ""




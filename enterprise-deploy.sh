#!/bin/bash

# Enterprise Voice AI Telecaller - Enterprise Deployment Manager
# A comprehensive deployment tool for production environments

set -e  # Exit on error

# ANSI color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Banner
display_banner() {
    clear
    echo -e "${BLUE}${BOLD}"
    echo "╔══════════════════════════════════════════════════════════════════════════╗"
    echo "║                   ENTERPRISE VOICE AI TELECALLER                         ║"
    echo "║                                                                          ║"
    echo "║             Production-Grade Deployment for Indian Markets               ║"
    echo "╚══════════════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo
}

# Variables to store configuration
DEPLOYMENT_MODE=""
ENVIRONMENT=""
HA_MODE=""
PROVIDER_TYPE=""
PRIMARY_REGION=""
DR_REGION=""
ENABLE_DR=""
NUM_CONCURRENT_CALLS=""
LOG_RETENTION_DAYS=""
DATA_RETENTION_DAYS=""
TRAI_COMPLIANCE=""
DATA_RESIDENCY_LOCATION=""
LANGUAGES=()
RESOURCE_ALLOCATION=""
MONITORING_LEVEL=""
NETWORK_QOS=""
CLUSTER_TYPE=""
CLUSTER_SIZE=""
REDIS_CLUSTER_SIZE=""
MONGO_CLUSTER_SIZE=""
SIP_PROVIDER=""
SIP_CREDENTIALS_FILE=""
SSL_CERT_TYPE=""
BACKUP_STRATEGY=""
AUTH_METHOD=""
TELEMETRY_CONSENT=""
DATABASE_OPTIONS=""
EXTERNAL_INTEGRATIONS=()
DEPLOY_TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
DEPLOYMENT_ID=$(uuidgen 2>/dev/null || cat /proc/sys/kernel/random/uuid 2>/dev/null || echo "deploy-${DEPLOY_TIMESTAMP}")
CONFIG_DIR="./deployment-configs/${DEPLOYMENT_ID}"
LOG_FILE="${CONFIG_DIR}/deployment.log"

# Initialize directory structure and logging
initialize_deployment() {
    mkdir -p "${CONFIG_DIR}"
    mkdir -p "${CONFIG_DIR}/diagnostics"
    mkdir -p "${CONFIG_DIR}/configs"
    mkdir -p "${CONFIG_DIR}/certificates"
    mkdir -p "${CONFIG_DIR}/secrets"
    mkdir -p "${CONFIG_DIR}/backups"
    
    # Start logging
    exec > >(tee -a "${LOG_FILE}") 2>&1
    
    echo "===================================================================="
    echo "Deployment ID: ${DEPLOYMENT_ID}"
    echo "Started at: $(date)"
    echo "===================================================================="
    echo
}

# Show deployment modes
select_deployment_mode() {
    display_banner
    echo -e "${CYAN}${BOLD}DEPLOYMENT MODE SELECTION${NC}"
    echo -e "Please select your desired deployment architecture:\n"
    
    echo -e "  ${BOLD}1) Enterprise Kubernetes (Recommended)${NC}"
    echo -e "     Production-grade, highly available, auto-scaling deployment"
    echo -e "     Requires: Kubernetes cluster, Helm, kubectl\n"
    
    echo -e "  ${BOLD}2) High-Availability Docker${NC}"
    echo -e "     Multi-node Docker Swarm deployment with redundancy"
    echo -e "     Requires: Multiple servers with Docker Swarm configured\n"
    
    echo -e "  ${BOLD}3) Single Node Deployment${NC}"
    echo -e "     All components on a single powerful server"
    echo -e "     Requires: One server with adequate resources\n"
    
    echo -e "  ${BOLD}4) Development/Testing${NC}"
    echo -e "     Minimal deployment for development and testing"
    echo -e "     Requires: Development environment with Docker\n"
    
    echo -e "  ${BOLD}5) Cloud Provider Managed${NC}"
    echo -e "     Deployment to AWS, Azure or GCP with managed services"
    echo -e "     Requires: Cloud provider credentials\n"
    
    read -p "Enter your choice [1]: " deployment_choice
    deployment_choice=${deployment_choice:-1}
    
    case $deployment_choice in
        1)
            DEPLOYMENT_MODE="kubernetes"
            echo -e "${GREEN}Selected: Enterprise Kubernetes Deployment${NC}"
            ;;
        2)
            DEPLOYMENT_MODE="docker-ha"
            echo -e "${GREEN}Selected: High-Availability Docker Deployment${NC}"
            ;;
        3)
            DEPLOYMENT_MODE="single-node"
            echo -e "${GREEN}Selected: Single Node Deployment${NC}"
            ;;
        4)
            DEPLOYMENT_MODE="development"
            echo -e "${GREEN}Selected: Development/Testing Deployment${NC}"
            ;;
        5)
            DEPLOYMENT_MODE="cloud-managed"
            select_cloud_provider
            ;;
        *)
            echo -e "${RED}Invalid choice. Defaulting to Enterprise Kubernetes Deployment.${NC}"
            DEPLOYMENT_MODE="kubernetes"
            ;;
    esac
    
    # Save to config
    echo "DEPLOYMENT_MODE=${DEPLOYMENT_MODE}" >> "${CONFIG_DIR}/deployment.conf"
    
    # Select environment
    if [ "$DEPLOYMENT_MODE" != "development" ]; then
        echo -e "\n${CYAN}Select deployment environment:${NC}"
        echo -e "1) Production"
        echo -e "2) Staging"
        echo -e "3) QA"
        read -p "Enter your choice [1]: " env_choice
        env_choice=${env_choice:-1}
        
        case $env_choice in
            1) ENVIRONMENT="production" ;;
            2) ENVIRONMENT="staging" ;;
            3) ENVIRONMENT="qa" ;;
            *) ENVIRONMENT="production" ;;
        esac
        
        echo "ENVIRONMENT=${ENVIRONMENT}" >> "${CONFIG_DIR}/deployment.conf"
        echo -e "${GREEN}Environment: ${ENVIRONMENT}${NC}"
    else
        ENVIRONMENT="development"
        echo "ENVIRONMENT=${ENVIRONMENT}" >> "${CONFIG_DIR}/deployment.conf"
    fi
    
    echo
}

# Cloud provider selection
select_cloud_provider() {
    echo -e "\n${CYAN}Select cloud provider:${NC}"
    echo -e "1) Amazon Web Services (AWS)"
    echo -e "2) Microsoft Azure"
    echo -e "3) Google Cloud Platform (GCP)"
    read -p "Enter your choice [1]: " provider_choice
    provider_choice=${provider_choice:-1}
    
    case $provider_choice in
        1) PROVIDER_TYPE="aws" ;;
        2) PROVIDER_TYPE="azure" ;;
        3) PROVIDER_TYPE="gcp" ;;
        *) PROVIDER_TYPE="aws" ;;
    esac
    
    echo "PROVIDER_TYPE=${PROVIDER_TYPE}" >> "${CONFIG_DIR}/deployment.conf"
    echo -e "${GREEN}Selected cloud provider: ${PROVIDER_TYPE}${NC}"
    
    # Region selection for the selected cloud provider
    if [ "$PROVIDER_TYPE" == "aws" ]; then
        echo -e "\n${CYAN}Select primary AWS region:${NC}"
        echo -e "1) ap-south-1 (Mumbai)"
        echo -e "2) ap-south-2 (Hyderabad)"
        read -p "Enter your choice [1]: " region_choice
        region_choice=${region_choice:-1}
        
        case $region_choice in
            1) PRIMARY_REGION="ap-south-1" ;;
            2) PRIMARY_REGION="ap-south-2" ;;
            *) PRIMARY_REGION="ap-south-1" ;;
        esac
    elif [ "$PROVIDER_TYPE" == "azure" ]; then
        echo -e "\n${CYAN}Select primary Azure region:${NC}"
        echo -e "1) centralindia (Pune)"
        echo -e "2) southindia (Chennai)"
        read -p "Enter your choice [1]: " region_choice
        region_choice=${region_choice:-1}
        
        case $region_choice in
            1) PRIMARY_REGION="centralindia" ;;
            2) PRIMARY_REGION="southindia" ;;
            *) PRIMARY_REGION="centralindia" ;;
        esac
    elif [ "$PROVIDER_TYPE" == "gcp" ]; then
        echo -e "\n${CYAN}Select primary GCP region:${NC}"
        echo -e "1) asia-south1 (Mumbai)"
        echo -e "2) asia-south2 (Delhi)"
        read -p "Enter your choice [1]: " region_choice
        region_choice=${region_choice:-1}
        
        case $region_choice in
            1) PRIMARY_REGION="asia-south1" ;;
            2) PRIMARY_REGION="asia-south2" ;;
            *) PRIMARY_REGION="asia-south1" ;;
        esac
    fi
    
    echo "PRIMARY_REGION=${PRIMARY_REGION}" >> "${CONFIG_DIR}/deployment.conf"
    echo -e "${GREEN}Selected primary region: ${PRIMARY_REGION}${NC}"
    
    # Disaster recovery setup
    read -p "Do you want to configure disaster recovery in a secondary region? (y/n) [y]: " enable_dr
    enable_dr=${enable_dr:-y}
    
    if [ "$enable_dr" == "y" ] || [ "$enable_dr" == "Y" ]; then
        ENABLE_DR="true"
        
        # Secondary region selection
        if [ "$PROVIDER_TYPE" == "aws" ]; then
            echo -e "\n${CYAN}Select disaster recovery AWS region:${NC}"
            if [ "$PRIMARY_REGION" == "ap-south-1" ]; then
                echo -e "1) ap-south-2 (Hyderabad)"
                DR_REGION="ap-south-2"
            else
                echo -e "1) ap-south-1 (Mumbai)"
                DR_REGION="ap-south-1"
            fi
        elif [ "$PROVIDER_TYPE" == "azure" ]; then
            echo -e "\n${CYAN}Select disaster recovery Azure region:${NC}"
            if [ "$PRIMARY_REGION" == "centralindia" ]; then
                echo -e "1) southindia (Chennai)"
                DR_REGION="southindia"
            else
                echo -e "1) centralindia (Pune)"
                DR_REGION="centralindia"
            fi
        elif [ "$PROVIDER_TYPE" == "gcp" ]; then
            echo -e "\n${CYAN}Select disaster recovery GCP region:${NC}"
            if [ "$PRIMARY_REGION" == "asia-south1" ]; then
                echo -e "1) asia-south2 (Delhi)"
                DR_REGION="asia-south2"
            else
                echo -e "1) asia-south1 (Mumbai)"
                DR_REGION="asia-south1"
            fi
        fi
        
        echo "ENABLE_DR=${ENABLE_DR}" >> "${CONFIG_DIR}/deployment.conf"
        echo "DR_REGION=${DR_REGION}" >> "${CONFIG_DIR}/deployment.conf"
        echo -e "${GREEN}Disaster recovery enabled in region: ${DR_REGION}${NC}"
    else
        ENABLE_DR="false"
        echo "ENABLE_DR=${ENABLE_DR}" >> "${CONFIG_DIR}/deployment.conf"
        echo -e "${YELLOW}Disaster recovery not configured${NC}"
    fi
}

# Perform comprehensive infrastructure assessment
assess_infrastructure() {
    echo -e "\n${CYAN}${BOLD}INFRASTRUCTURE ASSESSMENT${NC}"
    echo -e "Performing comprehensive system verification...\n"
    
    # Create diagnostic file
    DIAG_FILE="${CONFIG_DIR}/diagnostics/infrastructure_assessment.log"
    touch $DIAG_FILE
    
    # Header
    echo "===== INFRASTRUCTURE ASSESSMENT =====" > $DIAG_FILE
    echo "Date: $(date)" >> $DIAG_FILE
    echo "Deployment ID: ${DEPLOYMENT_ID}" >> $DIAG_FILE
    echo "Deployment Mode: ${DEPLOYMENT_MODE}" >> $DIAG_FILE
    echo "Environment: ${ENVIRONMENT}" >> $DIAG_FILE
    echo "===================================" >> $DIAG_FILE
    echo >> $DIAG_FILE
    
    echo -e "${YELLOW}Checking CPU resources...${NC}"
    echo "--- CPU INFORMATION ---" >> $DIAG_FILE
    
    # Check CPU
    CPU_CORES=$(grep -c ^processor /proc/cpuinfo)
    CPU_MODEL=$(grep "model name" /proc/cpuinfo | head -1 | cut -d':' -f2 | sed 's/^ *//')
    
    echo "CPU Model: $CPU_MODEL" >> $DIAG_FILE
    echo "CPU Cores: $CPU_CORES" >> $DIAG_FILE
    
    if [ "$DEPLOYMENT_MODE" == "kubernetes" ] || [ "$DEPLOYMENT_MODE" == "docker-ha" ]; then
        if [ "$CPU_CORES" -lt 8 ]; then
            echo -e "${RED}Warning: Only $CPU_CORES CPU cores detected. Production deployment recommends 8+ cores per node.${NC}"
            echo "WARNING: Insufficient CPU cores for production ($CPU_CORES detected, 8+ recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}CPU: $CPU_CORES cores - Sufficient for deployment${NC}"
            echo "CPU cores: $CPU_CORES - PASSED" >> $DIAG_FILE
        fi
    elif [ "$DEPLOYMENT_MODE" == "single-node" ]; then
        if [ "$CPU_CORES" -lt 16 ]; then
            echo -e "${RED}Warning: Only $CPU_CORES CPU cores detected. Single-node deployment recommends 16+ cores.${NC}"
            echo "WARNING: Insufficient CPU cores for single-node deployment ($CPU_CORES detected, 16+ recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}CPU: $CPU_CORES cores - Sufficient for single-node deployment${NC}"
            echo "CPU cores: $CPU_CORES - PASSED" >> $DIAG_FILE
        fi
    else
        if [ "$CPU_CORES" -lt 4 ]; then
            echo -e "${YELLOW}Warning: Only $CPU_CORES CPU cores detected. Development deployment recommends 4+ cores.${NC}"
            echo "WARNING: Low CPU cores for development ($CPU_CORES detected, 4+ recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}CPU: $CPU_CORES cores - Sufficient for development deployment${NC}"
            echo "CPU cores: $CPU_CORES - PASSED" >> $DIAG_FILE
        fi
    fi
    
    # Check RAM
    echo -e "${YELLOW}Checking memory resources...${NC}"
    echo -e "\n--- MEMORY INFORMATION ---" >> $DIAG_FILE
    
    TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
    TOTAL_RAM_GB=$(echo "scale=1; $TOTAL_RAM/1024" | bc)
    
    echo "Total RAM: $TOTAL_RAM MB ($TOTAL_RAM_GB GB)" >> $DIAG_FILE
    
    if [ "$DEPLOYMENT_MODE" == "kubernetes" ] || [ "$DEPLOYMENT_MODE" == "docker-ha" ]; then
        if [ "$TOTAL_RAM" -lt 32000 ]; then
            echo -e "${RED}Warning: Only $TOTAL_RAM_GB GB RAM detected. Production deployment recommends 32+ GB per node.${NC}"
            echo "WARNING: Insufficient RAM for production ($TOTAL_RAM_GB GB detected, 32+ GB recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}RAM: $TOTAL_RAM_GB GB - Sufficient for deployment${NC}"
            echo "RAM: $TOTAL_RAM_GB GB - PASSED" >> $DIAG_FILE
        fi
    elif [ "$DEPLOYMENT_MODE" == "single-node" ]; then
        if [ "$TOTAL_RAM" -lt 64000 ]; then
            echo -e "${RED}Warning: Only $TOTAL_RAM_GB GB RAM detected. Single-node deployment recommends 64+ GB.${NC}"
            echo "WARNING: Insufficient RAM for single-node deployment ($TOTAL_RAM_GB GB detected, 64+ GB recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}RAM: $TOTAL_RAM_GB GB - Sufficient for single-node deployment${NC}"
            echo "RAM: $TOTAL_RAM_GB GB - PASSED" >> $DIAG_FILE
        fi
    else
        if [ "$TOTAL_RAM" -lt 16000 ]; then
            echo -e "${YELLOW}Warning: Only $TOTAL_RAM_GB GB RAM detected. Development deployment recommends 16+ GB.${NC}"
            echo "WARNING: Low RAM for development ($TOTAL_RAM_GB GB detected, 16+ GB recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}RAM: $TOTAL_RAM_GB GB - Sufficient for development deployment${NC}"
            echo "RAM: $TOTAL_RAM_GB GB - PASSED" >> $DIAG_FILE
        fi
    fi
    
    # Check disk space
    echo -e "${YELLOW}Checking storage resources...${NC}"
    echo -e "\n--- STORAGE INFORMATION ---" >> $DIAG_FILE
    
    ROOT_DISK=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
    echo "Available disk space (root): $ROOT_DISK GB" >> $DIAG_FILE
    
    if [ "$DEPLOYMENT_MODE" == "kubernetes" ] || [ "$DEPLOYMENT_MODE" == "docker-ha" ]; then
        if [ "$ROOT_DISK" -lt 100 ]; then
            echo -e "${RED}Warning: Only $ROOT_DISK GB free disk space. Production deployment recommends 100+ GB per node.${NC}"
            echo "WARNING: Insufficient disk space for production ($ROOT_DISK GB detected, 100+ GB recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}Disk: $ROOT_DISK GB free - Sufficient for deployment${NC}"
            echo "Disk space: $ROOT_DISK GB - PASSED" >> $DIAG_FILE
        fi
    elif [ "$DEPLOYMENT_MODE" == "single-node" ]; then
        if [ "$ROOT_DISK" -lt 500 ]; then
            echo -e "${RED}Warning: Only $ROOT_DISK GB free disk space. Single-node deployment recommends 500+ GB.${NC}"
            echo "WARNING: Insufficient disk space for single-node deployment ($ROOT_DISK GB detected, 500+ GB recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}Disk: $ROOT_DISK GB free - Sufficient for single-node deployment${NC}"
            echo "Disk space: $ROOT_DISK GB - PASSED" >> $DIAG_FILE
        fi
    else
        if [ "$ROOT_DISK" -lt 50 ]; then
            echo -e "${YELLOW}Warning: Only $ROOT_DISK GB free disk space. Development deployment recommends 50+ GB.${NC}"
            echo "WARNING: Low disk space for development ($ROOT_DISK GB detected, 50+ GB recommended)" >> $DIAG_FILE
        else
            echo -e "${GREEN}Disk: $ROOT_DISK GB free - Sufficient for development deployment${NC}"
            echo "Disk space: $ROOT_DISK GB - PASSED" >> $DIAG_FILE
        fi
    fi
    
    # Check network connectivity
    echo -e "${YELLOW}Assessing network quality for Voice traffic...${NC}"
    echo -e "\n--- NETWORK ASSESSMENT ---" >> $DIAG_FILE
    
    # Get external IP
    EXTERNAL_IP=$(curl -s https://api.ipify.org)
    echo "External IP: $EXTERNAL_IP" >> $DIAG_FILE
    
    # Check if ports needed for SIP traffic are open
    echo "Testing SIP ports..." >> $DIAG_FILE
    if nc -zv -w 5 sip.example.com 5060 &>/dev/null; then
        echo -e "${GREEN}SIP port 5060 is accessible${NC}"
        echo "SIP port 5060: ACCESSIBLE" >> $DIAG_FILE
    else
        echo -e "${RED}Warning: SIP port 5060 appears to be blocked. Voice traffic may be affected.${NC}"
        echo "SIP port 5060: BLOCKED" >> $DIAG_FILE
    fi
    
    # Network latency check
    echo "Measuring network latency..." >> $DIAG_FILE
    
    # List of hosts to test (Indian telecom and CDN endpoints)
    TEST_HOSTS=(
        "sip.airtelvoice.in"
        "sip.knowlarity.com"
        "sip.exotel.in"
        "content.cloudfront.net"
        "cdn.azure-api.net"
    )
    
    # Check latency to each host
    AVG_LATENCY=0
    COUNT=0
    
    for host in "${TEST_HOSTS[@]}"; do
        if ping -c 3 $host &>/dev/null; then
            LATENCY=$(ping -c 3 $host | tail -1 | awk '{print $4}' | cut -d '/' -f 2)
            echo "Latency to $host: ${LATENCY}ms" >> $DIAG_FILE
            
            AVG_LATENCY=$(echo "$AVG_LATENCY + $LATENCY" | bc)
            COUNT=$((COUNT + 1))
        fi
    done
    
    if [ $COUNT -gt 0 ]; then
        AVG_LATENCY=$(echo "scale=1; $AVG_LATENCY / $COUNT" | bc)
        echo "Average latency: ${AVG_LATENCY}ms" >> $DIAG_FILE
        
        if (( $(echo "$AVG_LATENCY > 200" | bc -l) )); then
            echo -e "${RED}Warning: High network latency (${AVG_LATENCY}ms). Voice quality may be degraded.${NC}"
            echo "Network latency: HIGH (${AVG_LATENCY}ms) - Voice quality may be affected" >> $DIAG_FILE
            NETWORK_QOS="optimized"
        elif (( $(echo "$AVG_LATENCY > 100" | bc -l) )); then
            echo -e "${YELLOW}Network latency (${AVG_LATENCY}ms) is elevated. QoS optimization recommended.${NC}"
            echo "Network latency: ELEVATED (${AVG_LATENCY}ms) - QoS optimization recommended" >> $DIAG_FILE
            NETWORK_QOS="optimized"
        else
            echo -e "${GREEN}Network latency (${AVG_LATENCY}ms) is good for voice traffic.${NC}"
            echo "Network latency: GOOD (${AVG_LATENCY}ms)" >> $DIAG_FILE
            NETWORK_QOS="standard"
        fi
    else
        echo -e "${RED}Warning: Could not measure network latency to test hosts.${NC}"
        echo "Network latency: UNMEASURABLE - Network connectivity issues detected" >> $DIAG_FILE
        NETWORK_QOS="aggressive"
    fi
    
    echo "NETWORK_QOS=${NETWORK_QOS}" >> "${CONFIG_DIR}/deployment.conf"
    
    # Check for Docker if not using Kubernetes
    if [ "$DEPLOYMENT_MODE" != "kubernetes" ]; then
        echo -e "${YELLOW}Checking Docker installation...${NC}"
        echo -e "\n--- DOCKER ASSESSMENT ---" >> $DIAG_FILE
        
        if command -v docker >/dev/null 2>&1; then
            DOCKER_VERSION=$(docker --version | awk '{print $3}' | sed 's/,//')
            echo "Docker installed: Version $DOCKER_VERSION" >> $DIAG_FILE
            echo -e "${GREEN}Docker installed: Version $DOCKER_VERSION${NC}"
            
            # Check Docker Compose if needed
            if [ "$DEPLOYMENT_MODE" == "single-node" ] || [ "$DEPLOYMENT_MODE" == "development" ]; then
                if command -v docker-compose >/dev/null 2>&1; then
                    COMPOSE_VERSION=$(docker-compose --version | awk '{print $4}' | sed 's/,//')
                    echo "Docker Compose installed: Version $COMPOSE_VERSION" >> $DIAG_FILE
                    echo -e "${GREEN}Docker Compose installed: Version $COMPOSE_VERSION${NC}"
                else
                    echo -e "${RED}Docker Compose not found. It is required for ${DEPLOYMENT_MODE} deployment.${NC}"
                    echo "Docker Compose: NOT INSTALLED" >> $DIAG_FILE
                    
                    # Offer to install Docker Compose
                    read -p "Would you like to install Docker Compose? (y/n) [y]: " install_compose
                    install_compose=${install_compose:-y}
                    
                    if [ "$install_compose" == "y" ] || [ "$install_compose" == "Y" ]; then
                        echo -e "${YELLOW}Installing Docker Compose...${NC}"
                        sudo curl -L "https://github.com/docker/compose/releases/download/v2.18.1/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
                        sudo chmod +x /usr/local/bin/docker-compose
                        echo -e "${GREEN}Docker Compose installed successfully.${NC}"
                        echo "Docker Compose: INSTALLED by deployment script" >> $DIAG_FILE
                    fi
                fi
            fi
            
            # Check Docker Swarm if needed
            if [ "$DEPLOYMENT_MODE" == "docker-ha" ]; then
                SWARM_STATUS=$(docker info 2>/dev/null | grep -c "Swarm: active")
                if [ "$SWARM_STATUS" -eq 1 ]; then
                    echo "Docker Swarm: ACTIVE" >> $DIAG_FILE
                    echo -e "${GREEN}Docker Swarm is active${NC}"
                    
                    # Get node count
                    NODE_COUNT=$(docker node ls 2>/dev/null | grep -c "Ready")
                    echo "Swarm Nodes: $NODE_COUNT" >> $DIAG_FILE
                    
                    if [ "$NODE_COUNT" -lt 3 ] && [ "$ENVIRONMENT" == "production" ]; then
                        echo -e "${RED}Warning: Only $NODE_COUNT Swarm nodes detected. Production HA deployment recommends at least 3 nodes.${NC}"
                        echo "WARNING: Insufficient Swarm nodes for HA ($NODE_COUNT detected, 3+ recommended)" >> $DIAG_FILE
                    else
                        echo -e "${GREEN}Swarm: $NODE_COUNT nodes available${NC}"
                    fi
                else
                    echo "Docker Swarm: INACTIVE" >> $DIAG_FILE
                    echo -e "${RED}Docker Swarm is not active. It is required for docker-ha deployment.${NC}"
                    
                    # Offer to initialize Swarm
                    read -p "Would you like to initialize Docker Swarm on this node? (y/n) [y]: " init_swarm
                    init_swarm=${init_swarm:-y}
                    
                    if [ "$init_swarm" == "y" ] || [ "$init_swarm" == "Y" ]; then
                        echo -e "${YELLOW}Initializing Docker Swarm...${NC}"
                        docker swarm init
                        echo -e "${GREEN}Docker Swarm initialized successfully.${NC}"
                        echo "Docker Swarm: INITIALIZED by deployment script" >> $DIAG_FILE
                        
                        # Display join command for other nodes
                        JOIN_TOKEN=$(docker swarm join-token worker -q)
                        NODE_IP=$(hostname -I | awk '{print $1}')
                        
                        echo -e "\n${YELLOW}Use the following command to join other nodes to this swarm:${NC}"
                        echo -e "${CYAN}docker swarm join --token $JOIN_TOKEN $NODE_IP:2377${NC}"
                        echo
                        echo "Join token generated for additional nodes" >> $DIAG_FILE
                    fi
                fi
            fi
            
        else
            echo "Docker: NOT INSTALLED" >> $DIAG_FILE
            echo -e "${RED}Docker is not installed. It is required for deployment.${NC}"
            
            # Offer to install Docker
            read -p "Would you like to install Docker? (y/n) [y]: " install_docker
            install_docker=${install_docker:-y}
            
            if [ "$install_docker" == "y" ] || [ "$install_docker" == "Y" ]; then
                echo -e "${YELLOW}Installing Docker...${NC}"
                curl -fsSL https://get.docker.com -o get-docker.sh
                sudo sh get-docker.sh
                rm get-docker.sh
                sudo usermod -aG docker $USER
                echo -e "${GREEN}Docker installed successfully. You may need to log out and back in.${NC}"
                echo "Docker: INSTALLED by deployment script" >> $DIAG_FILE
            fi
        fi
    fi
    
    # Check for Kubernetes if using Kubernetes deployment
    if [ "$DEPLOYMENT_MODE" == "kubernetes" ]; then
        echo -e "${YELLOW}Checking Kubernetes configuration...${NC}"
        echo -e "\n--- KUBERNETES ASSESSMENT ---" >> $DIAG_FILE
        
        if command -v kubectl >/dev/null 2>&1; then
            KUBE_VERSION=$(kubectl version --client -o json | grep -oP '(?<="gitVersion": ")[^"]*')
            echo "kubectl installed: Version $KUBE_VERSION" >> $DIAG_FILE
            echo -e "${GREEN}kubectl installed: Version $KUBE_VERSION${NC}"
            
            # Check cluster connectivity
            if kubectl cluster-info >/dev/null 2>&1; then
                echo "Kubernetes cluster: ACCESSIBLE" >> $DIAG_FILE
                echo -e "${GREEN}Kubernetes cluster is accessible${NC}"
                
                # Get node count
                NODE_COUNT=$(kubectl get nodes -o name | wc -l)
                echo "Kubernetes Nodes: $NODE_COUNT" >> $DIAG_FILE
                
                if [ "$NODE_COUNT" -lt 3 ] && [ "$ENVIRONMENT" == "production" ]; then
                    echo -e "${RED}Warning: Only $NODE_COUNT Kubernetes nodes detected. Production deployment recommends at least 3 nodes.${NC}"
                    echo "WARNING: Insufficient Kubernetes nodes ($NODE_COUNT detected, 3+ recommended)" >> $DIAG_FILE
                else
                    echo -e "${GREEN}Kubernetes: $NODE_COUNT nodes available${NC}"
                    
                    # Get node details
                    echo -e "\nKubernetes Nodes:" >> $DIAG_FILE
                    kubectl get nodes -o wide >> $DIAG_FILE
                    
                    # Get available resources
                    echo -e "\nCluster Resources:" >> $DIAG_FILE
                    kubectl describe nodes | grep -A 5 "Allocated resources" >> $DIAG_FILE
                fi
                
                # Check Helm
                if command -v helm >/dev/null 2>&1; then
                    HELM_VERSION=$(helm version --short)
                    echo "Helm installed: $HELM_VERSION" >> $DIAG_FILE
                    echo -e "${GREEN}Helm installed: $HELM_VERSION${NC}"
                else
                    echo "Helm: NOT INSTALLED" >> $DIAG_FILE
                    echo -e "${RED}Helm is not installed. It is required for Kubernetes deployment.${NC}"
                    
                    # Offer to install Helm
                    read -p "Would you like to install Helm? (y/n) [y]: " install_helm
                    install_helm=${install_helm:-y}
                    
                    if [ "$install_helm" == "y" ] || [ "$install_helm" == "Y" ]; then
                        echo -e "${YELLOW}Installing Helm...${NC}"
                        curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
                        chmod 700 get_helm.sh
                        ./get_helm.sh
                        rm get_helm.sh
                        echo -e "${GREEN}Helm installed successfully.${NC}"
                        echo "Helm: INSTALLED by deployment script" >> $DIAG_FILE
                    fi
                fi
                
                # Check for storage classes
                STORAGE_CLASSES=$(kubectl get storageclasses -o name 2>/dev/null | wc -l)
                echo "Storage Classes: $STORAGE_CLASSES available" >> $DIAG_FILE
                
                if [ "$STORAGE_CLASSES" -eq 0 ]; then
                    echo -e "${RED}Warning: No storage classes found in the cluster. Persistent storage may not work.${NC}"
                    echo "WARNING: No storage classes available" >> $DIAG_FILE
                else
                    echo -e "${GREEN}Storage: $STORAGE_CLASSES storage classes available${NC}"
                    echo -e "\nStorage Classes:" >> $DIAG_FILE
                    kubectl get storageclasses >> $DIAG_FILE
                fi
                
            else
                echo "Kubernetes cluster: NOT ACCESSIBLE" >> $DIAG_FILE
                echo -e "${RED}Cannot connect to Kubernetes cluster. Check your kubeconfig.${NC}"
            fi
        else
            echo "kubectl: NOT INSTALLED" >> $DIAG_FILE
            echo -e "${RED}kubectl is not installed. It is required for Kubernetes deployment.${NC}"
            
            # Offer to install kubectl
            read -p "Would you like to install kubectl? (y/n) [y]: " install_kubectl
            install_kubectl=${install_kubectl:-y}
            
            if [ "$install_kubectl" == "y" ] || [ "$install_kubectl" == "Y" ]; then
                echo -e "${YELLOW}Installing kubectl...${NC}"
                curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
                sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
                rm kubectl
                echo -e "${GREEN}kubectl installed successfully.${NC}"
                echo "kubectl: INSTALLED by deployment script" >> $DIAG_FILE
            fi
        fi
    fi
    
    echo -e "\n${GREEN}Infrastructure assessment completed.${NC}"
    echo -e "Detailed results saved to: ${DIAG_FILE}\n"
    
    # Sleep to let user read the output
    sleep 2
}

# Configure SIP provider
configure_sip_provider() {
    display_banner
    echo -e "${CYAN}${BOLD}SIP PROVIDER CONFIGURATION${NC}"
    echo -e "Select your Indian SIP provider:\n"
    
    echo -e "  ${BOLD}1) Airtel Business${NC} - Premium quality, enterprise-grade"
    echo -e "  ${BOLD}2) Tata Communications${NC} - High quality, global reach"
    echo -e "  ${BOLD}3) Vodafone-Idea Business${NC} - Good quality, nationwide coverage"
    echo -e "  ${BOLD}4) Reliance Jio Business${NC} - Good quality, growing network"
    echo -e "  ${BOLD}5) Exotel${NC} - Cloud communication platform"
    echo -e "  ${BOLD}6) Knowlarity${NC} - Cloud telephony services"
    echo -e "  ${BOLD}7) Ozonetel${NC} - Cloud contact center platform"
    echo -e "  ${BOLD}8) Other${NC} - Custom SIP provider configuration"
    
    read -p "Enter your choice [5]: " sip_provider_choice
    sip_provider_choice=${sip_provider_choice:-5}
    
    case $sip_provider_choice in
        1)
            SIP_PROVIDER="airtel"
            SIP_DOMAIN="sip.airtelvoice.in"
            echo -e "${GREEN}Selected: Airtel Business${NC}"
            echo -e "${YELLOW}Note: Airtel Business requires PRI or SIP trunk subscription${NC}"
            ;;
        2)
            SIP_PROVIDER="tata"
            SIP_DOMAIN="sip.tatacommunications.com"
            echo -e "${GREEN}Selected: Tata Communications${NC}"
            echo -e "${YELLOW}Note: Tata Communications requires enterprise SIP Connect subscription${NC}"
            ;;
        3)
            SIP_PROVIDER="vodafone"
            SIP_DOMAIN="sip.vodafoneidea.com"
            echo -e "${GREEN}Selected: Vodafone-Idea Business${NC}"
            echo -e "${YELLOW}Note: Vodafone-Idea requires business SIP trunk subscription${NC}"
            ;;
        4)
            SIP_PROVIDER="jio"
            SIP_DOMAIN="sip.jiobusiness.com"
            echo -e "${GREEN}Selected: Reliance Jio Business${NC}"
            echo -e "${YELLOW}Note: Jio Business requires enterprise subscription${NC}"
            ;;
        5)
            SIP_PROVIDER="exotel"
            SIP_DOMAIN="sip.exotel.in"
            echo -e "${GREEN}Selected: Exotel${NC}"
            ;;
        6)
            SIP_PROVIDER="knowlarity"
            SIP_DOMAIN="sip.knowlarity.com"
            echo -e "${GREEN}Selected: Knowlarity${NC}"
            ;;
        7)
            SIP_PROVIDER="ozonetel"
            SIP_DOMAIN="sip.ozonetel.com"
            echo -e "${GREEN}Selected: Ozonetel${NC}"
            ;;
        8)
            read -p "Enter SIP provider name: " SIP_PROVIDER
            read -p "Enter SIP domain (e.g., sip.provider.com): " SIP_DOMAIN
            echo -e "${GREEN}Selected: Custom provider - ${SIP_PROVIDER}${NC}"
            ;;
        *)
            echo -e "${RED}Invalid choice. Using Exotel as default.${NC}"
            SIP_PROVIDER="exotel"
            SIP_DOMAIN="sip.exotel.in"
            ;;
    esac
    
    # Save to config
    echo "SIP_PROVIDER=${SIP_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
    echo "SIP_DOMAIN=${SIP_DOMAIN}" >> "${CONFIG_DIR}/deployment.conf"
    
    # Get SIP credentials securely
    echo -e "\n${CYAN}SIP Authentication${NC}"
    echo -e "How would you like to provide SIP credentials?"
    echo -e "1) Enter interactively (secured in deployment)"
    echo -e "2) Provide a credentials file"
    echo -e "3) Set up later in secure environment"
    
    read -p "Enter your choice [1]: " sip_cred_choice
    sip_cred_choice=${sip_cred_choice:-1}
    
    case $sip_cred_choice in
        1)
            # Interactive credential entry
            read -p "Enter SIP username: " SIP_USERNAME
            read -p "Enter SIP password: " -s SIP_PASSWORD
            echo
            
            # Create a secure credentials file
            echo "SIP_USERNAME=${SIP_USERNAME}" > "${CONFIG_DIR}/secrets/sip_credentials.env"
            echo "SIP_PASSWORD=${SIP_PASSWORD}" >> "${CONFIG_DIR}/secrets/sip_credentials.env"
            chmod 600 "${CONFIG_DIR}/secrets/sip_credentials.env"
            
            echo "SIP_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/sip_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${GREEN}SIP credentials stored securely${NC}"
            ;;
        2)
            # Provide path to existing file
            read -p "Enter path to SIP credentials file: " cred_file_path
            
            if [ -f "$cred_file_path" ]; then
                cp "$cred_file_path" "${CONFIG_DIR}/secrets/sip_credentials.env"
                chmod 600 "${CONFIG_DIR}/secrets/sip_credentials.env"
                echo "SIP_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/sip_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
                echo -e "${GREEN}SIP credentials file copied securely${NC}"
            else
                echo -e "${RED}Error: Credentials file not found. You'll need to set credentials manually later.${NC}"
                echo "SIP_CREDENTIALS_FILE=NOT_SET" >> "${CONFIG_DIR}/deployment.conf"
            fi
            ;;
        3)
            # Set up later
            echo "SIP_CREDENTIALS_FILE=NOT_SET" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${YELLOW}SIP credentials will need to be set up manually later.${NC}"
            ;;
        *)
            echo -e "${RED}Invalid choice. You'll need to set credentials manually later.${NC}"
            echo "SIP_CREDENTIALS_FILE=NOT_SET" >> "${CONFIG_DIR}/deployment.conf"
            ;;
    esac
    
    # Configure advanced SIP settings
    if [ "$ENVIRONMENT" == "production" ]; then
        echo -e "\n${CYAN}Advanced SIP Configuration${NC}"
        
        # NAT traversal strategy
        echo -e "Select NAT traversal strategy:"
        echo -e "1) Auto-detect (recommended)"
        echo -e "2) STUN"
        echo -e "3) TURN"
        echo -e "4) ICE"
        echo -e "5) None (direct SIP)"
        
        read -p "Enter your choice [1]: " nat_choice
        nat_choice=${nat_choice:-1}
        
        case $nat_choice in
            1) NAT_TRAVERSAL="auto" ;;
            2) NAT_TRAVERSAL="stun" ;;
            3) NAT_TRAVERSAL="turn" ;;
            4) NAT_TRAVERSAL="ice" ;;
            5) NAT_TRAVERSAL="none" ;;
            *) NAT_TRAVERSAL="auto" ;;
        esac
        
        echo "SIP_NAT_TRAVERSAL=${NAT_TRAVERSAL}" >> "${CONFIG_DIR}/deployment.conf"
        
        # Codec selection
        echo -e "\nSelect primary voice codec:"
        echo -e "1) G.729 (low bandwidth, good quality)"
        echo -e "2) G.711 (high quality, more bandwidth)"
        echo -e "3) Opus (adaptive quality)"
        echo -e "4) AMR-WB (optimized for mobile networks)"
        
        read -p "Enter your choice [1]: " codec_choice
        codec_choice=${codec_choice:-1}
        
        case $codec_choice in
            1) PRIMARY_CODEC="G729" ;;
            2) PRIMARY_CODEC="PCMA,PCMU" ;;
            3) PRIMARY_CODEC="opus" ;;
            4) PRIMARY_CODEC="AMR-WB" ;;
            *) PRIMARY_CODEC="G729" ;;
        esac
        
        echo "SIP_PRIMARY_CODEC=${PRIMARY_CODEC}" >> "${CONFIG_DIR}/deployment.conf"
        
        # Failover configuration
        read -p "Configure automatic failover to secondary provider? (y/n) [y]: " enable_failover
        enable_failover=${enable_failover:-y}
        
        if [ "$enable_failover" == "y" ] || [ "$enable_failover" == "Y" ]; then
            echo -e "\nSelect secondary failover provider:"
            echo -e "1) Exotel (recommended)"
            echo -e "2) Knowlarity"
            echo -e "3) Ozonetel"
            echo -e "4) None"
            
            read -p "Enter your choice [1]: " failover_choice
            failover_choice=${failover_choice:-1}
            
            case $failover_choice in
                1) 
                    FAILOVER_PROVIDER="exotel"
                    FAILOVER_DOMAIN="sip.exotel.in"
                    ;;
                2) 
                    FAILOVER_PROVIDER="knowlarity"
                    FAILOVER_DOMAIN="sip.knowlarity.com"
                    ;;
                3) 
                    FAILOVER_PROVIDER="ozonetel"
                    FAILOVER_DOMAIN="sip.ozonetel.com"
                    ;;
                4) 
                    FAILOVER_PROVIDER="none"
                    FAILOVER_DOMAIN="none"
                    ;;
                *) 
                    FAILOVER_PROVIDER="exotel"
                    FAILOVER_DOMAIN="sip.exotel.in"
                    ;;
            esac
            
            if [ "$FAILOVER_PROVIDER" != "none" ]; then
                echo "SIP_FAILOVER_ENABLED=true" >> "${CONFIG_DIR}/deployment.conf"
                echo "SIP_FAILOVER_PROVIDER=${FAILOVER_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
                echo "SIP_FAILOVER_DOMAIN=${FAILOVER_DOMAIN}" >> "${CONFIG_DIR}/deployment.conf"
                
                # Get failover credentials
                read -p "Enter failover SIP username: " FAILOVER_USERNAME
                read -p "Enter failover SIP password: " -s FAILOVER_PASSWORD
                echo
                
                # Store failover credentials securely
                echo "SIP_FAILOVER_USERNAME=${FAILOVER_USERNAME}" > "${CONFIG_DIR}/secrets/sip_failover_credentials.env"
                echo "SIP_FAILOVER_PASSWORD=${FAILOVER_PASSWORD}" >> "${CONFIG_DIR}/secrets/sip_failover_credentials.env"
                chmod 600 "${CONFIG_DIR}/secrets/sip_failover_credentials.env"
                
                echo "SIP_FAILOVER_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/sip_failover_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
                echo -e "${GREEN}Failover SIP provider configured${NC}"
            else
                echo "SIP_FAILOVER_ENABLED=false" >> "${CONFIG_DIR}/deployment.conf"
            fi
        else
            echo "SIP_FAILOVER_ENABLED=false" >> "${CONFIG_DIR}/deployment.conf"
        fi
    else
        # Default SIP settings for non-production
        echo "SIP_NAT_TRAVERSAL=auto" >> "${CONFIG_DIR}/deployment.conf"
        echo "SIP_PRIMARY_CODEC=G729" >> "${CONFIG_DIR}/deployment.conf"
        echo "SIP_FAILOVER_ENABLED=false" >> "${CONFIG_DIR}/deployment.conf"
    fi
    
    # Test SIP connectivity if credentials were provided
    if [ "$SIP_CREDENTIALS_FILE" != "NOT_SET" ] && [ -f "${CONFIG_DIR}/secrets/sip_credentials.env" ]; then
        echo -e "\n${CYAN}Testing SIP connectivity...${NC}"
        
        # Source credentials
        source "${CONFIG_DIR}/secrets/sip_credentials.env"
        
        # Simple SIP OPTIONS test
        echo -e "${YELLOW}Sending SIP OPTIONS request to test provider...${NC}"
        echo "Testing SIP connectivity..." >> "${CONFIG_DIR}/diagnostics/sip_test.log"
        echo "Provider: ${SIP_PROVIDER}" >> "${CONFIG_DIR}/diagnostics/sip_test.log"
        echo "Domain: ${SIP_DOMAIN}" >> "${CONFIG_DIR}/diagnostics/sip_test.log"
        echo "Username: ${SIP_USERNAME}" >> "${CONFIG_DIR}/diagnostics/sip_test.log"
        echo "Time: $(date)" >> "${CONFIG_DIR}/diagnostics/sip_test.log"
        
        # Use sipsak if available, otherwise skip
        if command -v sipsak >/dev/null 2>&1; then
            sipsak -U -s sip:${SIP_USERNAME}@${SIP_DOMAIN} -H ${SIP_DOMAIN} >> "${CONFIG_DIR}/diagnostics/sip_test.log" 2>&1
            
            if [ $? -eq 0 ]; then
                echo -e "${GREEN}SIP connectivity test successful${NC}"
                echo "SIP connectivity test: SUCCESSFUL" >> "${CONFIG_DIR}/diagnostics/sip_test.log"
            else
                echo -e "${RED}SIP connectivity test failed. See ${CONFIG_DIR}/diagnostics/sip_test.log for details.${NC}"
                echo "SIP connectivity test: FAILED" >> "${CONFIG_DIR}/diagnostics/sip_test.log"
                echo -e "${YELLOW}Note: This is a preliminary test. The system may still function correctly with proper configuration.${NC}"
            fi
        else
            echo -e "${YELLOW}sipsak not available. Skipping SIP connectivity test.${NC}"
            echo "sipsak not available. Skipping SIP connectivity test." >> "${CONFIG_DIR}/diagnostics/sip_test.log"
            echo -e "${YELLOW}To install sipsak: sudo apt-get install sipsak${NC}"
        fi
    fi
    
    echo
}

# Configure language support
configure_languages() {
    display_banner
    echo -e "${CYAN}${BOLD}LANGUAGE & SPEECH CONFIGURATION${NC}"
    echo -e "Configure regional language support for your deployment.\n"
    
    # Primary language selection with multi-select
    echo -e "${CYAN}Select all languages you want to support:${NC}"
    echo -e "1) Indian English [Recommended]"
    echo -e "2) Hindi [Recommended]"
    echo -e "3) Hinglish (Hindi-English mix) [Recommended]"
    echo -e "4) Bengali"
    echo -e "5) Gujarati"
    echo -e "6) Kannada"
    echo -e "7) Malayalam"
    echo -e "8) Marathi"
    echo -e "9) Punjabi"
    echo -e "10) Tamil"
    echo -e "11) Telugu"
    
    read -p "Enter your choices (comma-separated, e.g., 1,2,3) [1,2,3]: " language_choices
    language_choices=${language_choices:-"1,2,3"}
    
    # Parse choices
    IFS=',' read -ra LANGS <<< "$language_choices"
    
    # Initialize empty array
    LANGUAGES=()
    
    for lang in "${LANGS[@]}"; do
        case $lang in
            1) LANGUAGES+=("indian_english") ;;
            2) LANGUAGES+=("hindi") ;;
            3) LANGUAGES+=("hinglish") ;;
            4) LANGUAGES+=("bengali") ;;
            5) LANGUAGES+=("gujarati") ;;
            6) LANGUAGES+=("kannada") ;;
            7) LANGUAGES+=("malayalam") ;;
            8) LANGUAGES+=("marathi") ;;
            9) LANGUAGES+=("punjabi") ;;
            10) LANGUAGES+=("tamil") ;;
            11) LANGUAGES+=("telugu") ;;
        esac
    done
    
    # Check if at least one language is selected
    if [ ${#LANGUAGES[@]} -eq 0 ]; then
        echo -e "${RED}No languages selected. Defaulting to Indian English, Hindi, and Hinglish.${NC}"
        LANGUAGES=("indian_english" "hindi" "hinglish")
    fi
    
    # Save language choices
    LANGUAGE_LIST=$(IFS=','; echo "${LANGUAGES[*]}")
    echo "LANGUAGES=${LANGUAGE_LIST}" >> "${CONFIG_DIR}/deployment.conf"
    
    echo -e "${GREEN}Selected languages: ${LANGUAGE_LIST}${NC}"
    
    # Model selection
    echo -e "\n${CYAN}Select speech recognition model size:${NC}"
    echo -e "1) Small (faster, lower resource usage)"
    echo -e "2) Medium (balanced performance) [Recommended]"
    echo -e "3) Large (better accuracy, higher resource usage)"
    echo -e "4) Enterprise (highest accuracy, specialized for Indian accents)"
    
    read -p "Enter your choice [2]: " model_size
    model_size=${model_size:-2}
    
    case $model_size in
        1) SPEECH_MODEL_SIZE="small" ;;
        2) SPEECH_MODEL_SIZE="medium" ;;
        3) SPEECH_MODEL_SIZE="large" ;;
        4) SPEECH_MODEL_SIZE="enterprise" ;;
        *) SPEECH_MODEL_SIZE="medium" ;;
    esac
    
    echo "SPEECH_MODEL_SIZE=${SPEECH_MODEL_SIZE}" >> "${CONFIG_DIR}/deployment.conf"
    echo -e "${GREEN}Selected ${SPEECH_MODEL_SIZE} speech model${NC}"
    
    # Domain-specific vocabulary
    echo -e "\n${CYAN}Do you need domain-specific vocabulary enhancement?${NC}"
    echo -e "This improves recognition accuracy for industry terms and business language."
    echo -e "1) Yes, generate from my documents"
    echo -e "2) Yes, I'll provide a custom vocabulary list"
    echo -e "3) No, use standard vocabulary"
    
    read -p "Enter your choice [3]: " vocab_choice
    vocab_choice=${vocab_choice:-3}
    
    case $vocab_choice in
        1) 
            VOCAB_ENHANCEMENT="auto"
            echo "VOCAB_ENHANCEMENT=${VOCAB_ENHANCEMENT}" >> "${CONFIG_DIR}/deployment.conf"
            
            # Get path to documents for vocabulary extraction
            read -p "Enter path to documents for vocabulary extraction: " VOCAB_DOCS_PATH
            
            if [ -d "$VOCAB_DOCS_PATH" ]; then
                mkdir -p "${CONFIG_DIR}/vocab_docs"
                cp -r "$VOCAB_DOCS_PATH"/* "${CONFIG_DIR}/vocab_docs/" 2>/dev/null
                echo "VOCAB_DOCS_PATH=${CONFIG_DIR}/vocab_docs" >> "${CONFIG_DIR}/deployment.conf"
                echo -e "${GREEN}Documents copied for vocabulary analysis${NC}"
            else
                echo -e "${RED}Directory not found. Using standard vocabulary.${NC}"
                VOCAB_ENHANCEMENT="none"
                echo "VOCAB_ENHANCEMENT=${VOCAB_ENHANCEMENT}" >> "${CONFIG_DIR}/deployment.conf"
            fi
            ;;
        2)
            VOCAB_ENHANCEMENT="custom"
            echo "VOCAB_ENHANCEMENT=${VOCAB_ENHANCEMENT}" >> "${CONFIG_DIR}/deployment.conf"
            
            # Get path to custom vocabulary list
            read -p "Enter path to custom vocabulary list: " VOCAB_LIST_PATH
            
            if [ -f "$VOCAB_LIST_PATH" ]; then
                cp "$VOCAB_LIST_PATH" "${CONFIG_DIR}/custom_vocabulary.txt"
                echo "VOCAB_LIST_PATH=${CONFIG_DIR}/custom_vocabulary.txt" >> "${CONFIG_DIR}/deployment.conf"
                echo -e "${GREEN}Custom vocabulary list imported${NC}"
            else
                echo -e "${RED}File not found. Using standard vocabulary.${NC}"
                VOCAB_ENHANCEMENT="none"
                echo "VOCAB_ENHANCEMENT=${VOCAB_ENHANCEMENT}" >> "${CONFIG_DIR}/deployment.conf"
            fi
            ;;
        3|*)
            VOCAB_ENHANCEMENT="none"
            echo "VOCAB_ENHANCEMENT=${VOCAB_ENHANCEMENT}" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${GREEN}Using standard vocabulary${NC}"
            ;;
    esac
    
    # Regional accent adaptation
    if [[ " ${LANGUAGES[*]} " =~ " indian_english " ]]; then
        echo -e "\n${CYAN}Configure regional accent adaptation for Indian English:${NC}"
        echo -e "1) North Indian accent"
        echo -e "2) South Indian accent"
        echo -e "3) East Indian accent"
        echo -e "4) West Indian accent"
        echo -e "5) General Indian English (balanced)"
        
        read -p "Enter your choice [5]: " accent_choice
        accent_choice=${accent_choice:-5}
        
        case $accent_choice in
            1) ACCENT_ADAPTATION="north_indian" ;;
            2) ACCENT_ADAPTATION="south_indian" ;;
            3) ACCENT_ADAPTATION="east_indian" ;;
            4) ACCENT_ADAPTATION="west_indian" ;;
            5|*) ACCENT_ADAPTATION="general_indian" ;;
        esac
        
        echo "ACCENT_ADAPTATION=${ACCENT_ADAPTATION}" >> "${CONFIG_DIR}/deployment.conf"
        echo -e "${GREEN}Accent adaptation: ${ACCENT_ADAPTATION}${NC}"
    fi
    
    echo
}

# Configure system scale and capacity
configure_system_scale() {
    display_banner
    echo -e "${CYAN}${BOLD}SYSTEM SCALE & CAPACITY CONFIGURATION${NC}"
    echo -e "Configure the scale and capacity of your deployment.\n"
    
    # Concurrent call capacity
    echo -e "${CYAN}Expected maximum concurrent calls:${NC}"
    echo -e "1) Small (1-50 concurrent calls)"
    echo -e "2) Medium (51-200 concurrent calls)"
    echo -e "3) Large (201-500 concurrent calls)"
    echo -e "4) Enterprise (501-1000+ concurrent calls)"
    echo -e "5) Custom (specify exact number)"
    
    read -p "Enter your choice [2]: " capacity_choice
    capacity_choice=${capacity_choice:-2}
    
    case $capacity_choice in
        1) NUM_CONCURRENT_CALLS="50" ;;
        2) NUM_CONCURRENT_CALLS="200" ;;
        3) NUM_CONCURRENT_CALLS="500" ;;
        4) NUM_CONCURRENT_CALLS="1000" ;;
        5) 
            read -p "Enter maximum concurrent calls: " custom_capacity
            NUM_CONCURRENT_CALLS=$custom_capacity
            ;;
        *) NUM_CONCURRENT_CALLS="200" ;;
    esac
    
    echo "NUM_CONCURRENT_CALLS=${NUM_CONCURRENT_CALLS}" >> "${CONFIG_DIR}/deployment.conf"
    echo -e "${GREEN}Maximum concurrent calls: ${NUM_CONCURRENT_CALLS}${NC}"
    
    # Resource allocation strategy
    echo -e "\n${CYAN}Resource allocation strategy:${NC}"
    echo -e "1) Balanced (default)"
    echo -e "2) Speech-processing focused"
    echo -e "3) Telephony-focused"
    echo -e "4) Cost-optimized"
    echo -e "5) Performance-optimized"
    
    read -p "Enter your choice [1]: " resource_choice
    resource_choice=${resource_choice:-1}
    
    case $resource_choice in
        1) RESOURCE_ALLOCATION="balanced" ;;
        2) RESOURCE_ALLOCATION="speech" ;;
        3) RESOURCE_ALLOCATION="telephony" ;;
        4) RESOURCE_ALLOCATION="cost" ;;
        5) RESOURCE_ALLOCATION="performance" ;;
        *) RESOURCE_ALLOCATION="balanced" ;;
    esac
    
    echo "RESOURCE_ALLOCATION=${RESOURCE_ALLOCATION}" >> "${CONFIG_DIR}/deployment.conf"
    echo -e "${GREEN}Resource allocation: ${RESOURCE_ALLOCATION}${NC}"
    
    # Cluster configuration for HA deployments
    if [ "$DEPLOYMENT_MODE" == "kubernetes" ] || [ "$DEPLOYMENT_MODE" == "docker-ha" ]; then
        echo -e "\n${CYAN}High Availability Configuration:${NC}"
        
        # Cluster size and topology
        echo -e "Select cluster size:"
        echo -e "1) Minimal HA (3 nodes)"
        echo -e "2) Standard HA (5 nodes)"
        echo -e "3) Enterprise HA (7+ nodes)"
        echo -e "4) Custom"
        
        read -p "Enter your choice [2]: " cluster_choice
        cluster_choice=${cluster_choice:-2}
        
        case $cluster_choice in
            1) 
                CLUSTER_SIZE="minimal"
                TELEPHONY_NODES=2
                SPEECH_NODES=2
                INTEGRATION_NODES=2
                DATABASE_NODES=1
                ;;
            2) 
                CLUSTER_SIZE="standard"
                TELEPHONY_NODES=3
                SPEECH_NODES=3
                INTEGRATION_NODES=2
                DATABASE_NODES=2
                ;;
            3) 
                CLUSTER_SIZE="enterprise"
                TELEPHONY_NODES=4
                SPEECH_NODES=5
                INTEGRATION_NODES=3
                DATABASE_NODES=3
                ;;
            4)
                CLUSTER_SIZE="custom"
                read -p "Number of telephony nodes [3]: " TELEPHONY_NODES
                TELEPHONY_NODES=${TELEPHONY_NODES:-3}
                read -p "Number of speech processing nodes [3]: " SPEECH_NODES
                SPEECH_NODES=${SPEECH_NODES:-3}
                read -p "Number of integration nodes [2]: " INTEGRATION_NODES
                INTEGRATION_NODES=${INTEGRATION_NODES:-2}
                read -p "Number of database nodes [2]: " DATABASE_NODES
                DATABASE_NODES=${DATABASE_NODES:-2}
                ;;
            *)
                CLUSTER_SIZE="standard"
                TELEPHONY_NODES=3
                SPEECH_NODES=3
                INTEGRATION_NODES=2
                DATABASE_NODES=2
                ;;
        esac
        
        echo "CLUSTER_SIZE=${CLUSTER_SIZE}" >> "${CONFIG_DIR}/deployment.conf"
        echo "TELEPHONY_NODES=${TELEPHONY_NODES}" >> "${CONFIG_DIR}/deployment.conf"
        echo "SPEECH_NODES=${SPEECH_NODES}" >> "${CONFIG_DIR}/deployment.conf"
        echo "INTEGRATION_NODES=${INTEGRATION_NODES}" >> "${CONFIG_DIR}/deployment.conf"
        echo "DATABASE_NODES=${DATABASE_NODES}" >> "${CONFIG_DIR}/deployment.conf"
        
        echo -e "${GREEN}Cluster configuration: ${CLUSTER_SIZE} (${TELEPHONY_NODES} telephony, ${SPEECH_NODES} speech, ${INTEGRATION_NODES} integration, ${DATABASE_NODES} database)${NC}"
        
        # Database configuration
        echo -e "\n${CYAN}Database Configuration:${NC}"
        echo -e "Select Redis cluster size:"
        echo -e "1) Single instance (development)"
        echo -e "2) Master-Replica (minimal HA)"
        echo -e "3) Redis Cluster (full HA)"
        
        read -p "Enter your choice [3]: " redis_choice
        redis_choice=${redis_choice:-3}
        
        case $redis_choice in
            1) REDIS_CLUSTER_SIZE="single" ;;
            2) REDIS_CLUSTER_SIZE="master-replica" ;;
            3) REDIS_CLUSTER_SIZE="cluster" ;;
            *) REDIS_CLUSTER_SIZE="cluster" ;;
        esac
        
        echo "REDIS_CLUSTER_SIZE=${REDIS_CLUSTER_SIZE}" >> "${CONFIG_DIR}/deployment.conf"
        
        echo -e "Select MongoDB configuration:"
        echo -e "1) Single instance (development)"
        echo -e "2) Replica Set (production)"
        echo -e "3) Sharded Cluster (large scale)"
        
        read -p "Enter your choice [2]: " mongo_choice
        mongo_choice=${mongo_choice:-2}
        
        case $mongo_choice in
            1) MONGO_CLUSTER_SIZE="single" ;;
            2) MONGO_CLUSTER_SIZE="replica" ;;
            3) MONGO_CLUSTER_SIZE="sharded" ;;
            *) MONGO_CLUSTER_SIZE="replica" ;;
        esac
        
        echo "MONGO_CLUSTER_SIZE=${MONGO_CLUSTER_SIZE}" >> "${CONFIG_DIR}/deployment.conf"
        echo -e "${GREEN}Database configuration: Redis (${REDIS_CLUSTER_SIZE}), MongoDB (${MONGO_CLUSTER_SIZE})${NC}"
    fi
    
    echo
}

# Configure security and compliance
configure_security_compliance() {
    display_banner
    echo -e "${CYAN}${BOLD}SECURITY & COMPLIANCE CONFIGURATION${NC}"
    echo -e "Configure security settings and regulatory compliance features.\n"
    
    # TLS/SSL configuration
    echo -e "${CYAN}TLS/SSL Configuration:${NC}"
    echo -e "1) Let's Encrypt (automated certificates)"
    echo -e "2) Bring your own certificates"
    echo -e "3) Self-signed certificates (development only)"
    
    read -p "Enter your choice [1]: " ssl_choice
    ssl_choice=${ssl_choice:-1}
    
    case $ssl_choice in
        1) 
            SSL_CERT_TYPE="letsencrypt"
            read -p "Enter domain name for certificates: " SSL_DOMAIN
            read -p "Enter email address for Let's Encrypt notifications: " SSL_EMAIL
            
            echo "SSL_CERT_TYPE=${SSL_CERT_TYPE}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SSL_DOMAIN=${SSL_DOMAIN}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SSL_EMAIL=${SSL_EMAIL}" >> "${CONFIG_DIR}/deployment.conf"
            ;;
        2)
            SSL_CERT_TYPE="custom"
            read -p "Enter path to SSL certificate file: " SSL_CERT_PATH
            read -p "Enter path to SSL key file: " SSL_KEY_PATH
            
            if [ -f "$SSL_CERT_PATH" ] && [ -f "$SSL_KEY_PATH" ]; then
                mkdir -p "${CONFIG_DIR}/certificates"
                cp "$SSL_CERT_PATH" "${CONFIG_DIR}/certificates/tls.crt"
                cp "$SSL_KEY_PATH" "${CONFIG_DIR}/certificates/tls.key"
                
                echo "SSL_CERT_TYPE=${SSL_CERT_TYPE}" >> "${CONFIG_DIR}/deployment.conf"
                echo "SSL_CERT_PATH=${CONFIG_DIR}/certificates/tls.crt" >> "${CONFIG_DIR}/deployment.conf"
                echo "SSL_KEY_PATH=${CONFIG_DIR}/certificates/tls.key" >> "${CONFIG_DIR}/deployment.conf"
                
                echo -e "${GREEN}SSL certificates copied successfully${NC}"
            else
                echo -e "${RED}Certificate files not found. Using self-signed certificates.${NC}"
                SSL_CERT_TYPE="self-signed"
                echo "SSL_CERT_TYPE=${SSL_CERT_TYPE}" >> "${CONFIG_DIR}/deployment.conf"
            fi
            ;;
        3|*)
            SSL_CERT_TYPE="self-signed"
            echo "SSL_CERT_TYPE=${SSL_CERT_TYPE}" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${YELLOW}Warning: Self-signed certificates will be used. Not recommended for production.${NC}"
            ;;
    esac
    
    # Authentication method
    echo -e "\n${CYAN}Authentication Method:${NC}"
    echo -e "1) Basic Authentication (username/password)"
    echo -e "2) OAuth2 / OpenID Connect"
    echo -e "3) LDAP / Active Directory"
    echo -e "4) SAML 2.0"
    
    read -p "Enter your choice [1]: " auth_choice
    auth_choice=${auth_choice:-1}
    
    case $auth_choice in
        1) 
            AUTH_METHOD="basic"
            read -p "Enter admin username [admin]: " ADMIN_USERNAME
            ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
            read -p "Enter admin password: " -s ADMIN_PASSWORD
            echo
            
            # Store admin credentials securely
            echo "ADMIN_USERNAME=${ADMIN_USERNAME}" > "${CONFIG_DIR}/secrets/admin_credentials.env"
            echo "ADMIN_PASSWORD=${ADMIN_PASSWORD}" >> "${CONFIG_DIR}/secrets/admin_credentials.env"
            chmod 600 "${CONFIG_DIR}/secrets/admin_credentials.env"
            
            echo "AUTH_METHOD=${AUTH_METHOD}" >> "${CONFIG_DIR}/deployment.conf"
            echo "ADMIN_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/admin_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
            ;;
        2)
            AUTH_METHOD="oauth2"
            read -p "Enter OAuth2 Provider URL: " OAUTH_URL
            read -p "Enter OAuth2 Client ID: " OAUTH_CLIENT_ID
            read -p "Enter OAuth2 Client Secret: " -s OAUTH_CLIENT_SECRET
            echo
            
            # Store OAuth credentials securely
            echo "OAUTH_URL=${OAUTH_URL}" > "${CONFIG_DIR}/secrets/oauth_credentials.env"
            echo "OAUTH_CLIENT_ID=${OAUTH_CLIENT_ID}" >> "${CONFIG_DIR}/secrets/oauth_credentials.env"
            echo "OAUTH_CLIENT_SECRET=${OAUTH_CLIENT_SECRET}" >> "${CONFIG_DIR}/secrets/oauth_credentials.env"
            chmod 600 "${CONFIG_DIR}/secrets/oauth_credentials.env"
            
            echo "AUTH_METHOD=${AUTH_METHOD}" >> "${CONFIG_DIR}/deployment.conf"
            echo "OAUTH_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/oauth_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
            ;;
        3)
            AUTH_METHOD="ldap"
            read -p "Enter LDAP Server URL: " LDAP_URL
            read -p "Enter LDAP Bind DN: " LDAP_BIND_DN
            read -p "Enter LDAP Bind Password: " -s LDAP_BIND_PASSWORD
            echo
            read -p "Enter LDAP Search Base: " LDAP_SEARCH_BASE
            
            # Store LDAP credentials securely
            echo "LDAP_URL=${LDAP_URL}" > "${CONFIG_DIR}/secrets/ldap_credentials.env"
            echo "LDAP_BIND_DN=${LDAP_BIND_DN}" >> "${CONFIG_DIR}/secrets/ldap_credentials.env"
            echo "LDAP_BIND_PASSWORD=${LDAP_BIND_PASSWORD}" >> "${CONFIG_DIR}/secrets/ldap_credentials.env"
            echo "LDAP_SEARCH_BASE=${LDAP_SEARCH_BASE}" >> "${CONFIG_DIR}/secrets/ldap_credentials.env"
            chmod 600 "${CONFIG_DIR}/secrets/ldap_credentials.env"
            
            echo "AUTH_METHOD=${AUTH_METHOD}" >> "${CONFIG_DIR}/deployment.conf"
            echo "LDAP_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/ldap_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
            ;;
        4)
            AUTH_METHOD="saml"
            read -p "Enter SAML Identity Provider URL: " SAML_IDP_URL
            read -p "Enter SAML Entity ID: " SAML_ENTITY_ID
            read -p "Enter path to SAML Certificate: " SAML_CERT_PATH
            
            if [ -f "$SAML_CERT_PATH" ]; then
                cp "$SAML_CERT_PATH" "${CONFIG_DIR}/certificates/saml.crt"
                
                # Store SAML configuration securely
                echo "SAML_IDP_URL=${SAML_IDP_URL}" > "${CONFIG_DIR}/secrets/saml_config.env"
                echo "SAML_ENTITY_ID=${SAML_ENTITY_ID}" >> "${CONFIG_DIR}/secrets/saml_config.env"
                echo "SAML_CERT_PATH=${CONFIG_DIR}/certificates/saml.crt" >> "${CONFIG_DIR}/secrets/saml_config.env"
                chmod 600 "${CONFIG_DIR}/secrets/saml_config.env"
                
                echo "AUTH_METHOD=${AUTH_METHOD}" >> "${CONFIG_DIR}/deployment.conf"
                echo "SAML_CONFIG_FILE=${CONFIG_DIR}/secrets/saml_config.env" >> "${CONFIG_DIR}/deployment.conf"
            else
                echo -e "${RED}SAML certificate file not found. Falling back to basic authentication.${NC}"
                AUTH_METHOD="basic"
                read -p "Enter admin username [admin]: " ADMIN_USERNAME
                ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
                read -p "Enter admin password: " -s ADMIN_PASSWORD
                echo
                
                # Store admin credentials securely
                echo "ADMIN_USERNAME=${ADMIN_USERNAME}" > "${CONFIG_DIR}/secrets/admin_credentials.env"
                echo "ADMIN_PASSWORD=${ADMIN_PASSWORD}" >> "${CONFIG_DIR}/secrets/admin_credentials.env"
                chmod 600 "${CONFIG_DIR}/secrets/admin_credentials.env"
                
                echo "AUTH_METHOD=${AUTH_METHOD}" >> "${CONFIG_DIR}/deployment.conf"
                echo "ADMIN_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/admin_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
            fi
            ;;
        *)
            AUTH_METHOD="basic"
            read -p "Enter admin username [admin]: " ADMIN_USERNAME
            ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
            read -p "Enter admin password: " -s ADMIN_PASSWORD
            echo
            
            # Store admin credentials securely
            echo "ADMIN_USERNAME=${ADMIN_USERNAME}" > "${CONFIG_DIR}/secrets/admin_credentials.env"
            echo "ADMIN_PASSWORD=${ADMIN_PASSWORD}" >> "${CONFIG_DIR}/secrets/admin_credentials.env"
            chmod 600 "${CONFIG_DIR}/secrets/admin_credentials.env"
            
            echo "AUTH_METHOD=${AUTH_METHOD}" >> "${CONFIG_DIR}/deployment.conf"
            echo "ADMIN_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/admin_credentials.env" >> "${CONFIG_DIR}/deployment.conf"
            ;;
    esac
    
    echo -e "${GREEN}Authentication method: ${AUTH_METHOD}${NC}"
    
    # TRAI compliance features
    echo -e "\n${CYAN}TRAI Compliance Features:${NC}"
    echo -e "1) Enable all compliance features (recommended for Indian telecalling)"
    echo -e "2) Basic compliance (call recording consent)"
    echo -e "3) No compliance features"
    
    read -p "Enter your choice [1]: " compliance_choice
    compliance_choice=${compliance_choice:-1}
    
    case $compliance_choice in
        1) 
            TRAI_COMPLIANCE="full"
            echo -e "${GREEN}Full TRAI compliance enabled${NC}"
            
            echo -e "${YELLOW}Configuring DND verification...${NC}"
            read -p "DND verification API endpoint [https://api.trai.gov.in/dnd/check]: " DND_API_ENDPOINT
            DND_API_ENDPOINT=${DND_API_ENDPOINT:-"https://api.trai.gov.in/dnd/check"}
            read -p "DND API key: " DND_API_KEY
            
            # Store DND API configuration securely
            echo "DND_API_ENDPOINT=${DND_API_ENDPOINT}" > "${CONFIG_DIR}/secrets/dnd_config.env"
            echo "DND_API_KEY=${DND_API_KEY}" >> "${CONFIG_DIR}/secrets/dnd_config.env"
            chmod 600 "${CONFIG_DIR}/secrets/dnd_config.env"
            
            echo "DND_CONFIG_FILE=${CONFIG_DIR}/secrets/dnd_config.env" >> "${CONFIG_DIR}/deployment.conf"
            ;;
        2) 
            TRAI_COMPLIANCE="basic"
            echo -e "${GREEN}Basic compliance features enabled${NC}"
            ;;
        3|*) 
            TRAI_COMPLIANCE="none"
            echo -e "${YELLOW}Warning: No compliance features enabled. Not recommended for production in India.${NC}"
            ;;
    esac
    
    echo "TRAI_COMPLIANCE=${TRAI_COMPLIANCE}" >> "${CONFIG_DIR}/deployment.conf"
    
    # Data residency
    echo -e "\n${CYAN}Data Residency:${NC}"
    echo -e "1) India (recommended for Indian operations)"
    echo -e "2) No specific residency requirements"
    
    read -p "Enter your choice [1]: " residency_choice
    residency_choice=${residency_choice:-1}
    
    if [ "$residency_choice" == "1" ]; then
        DATA_RESIDENCY_LOCATION="india"
        echo -e "${GREEN}Data residency: India${NC}"
    else
        DATA_RESIDENCY_LOCATION="none"
        echo -e "${YELLOW}No specific data residency configured${NC}"
    fi
    
    echo "DATA_RESIDENCY_LOCATION=${DATA_RESIDENCY_LOCATION}" >> "${CONFIG_DIR}/deployment.conf"
    
    # Data retention policy
    echo -e "\n${CYAN}Data Retention Policy:${NC}"
    read -p "Call recording retention period in days [90]: " recording_retention
    LOG_RETENTION_DAYS=${recording_retention:-90}
    
    read -p "Call transcript retention period in days [180]: " transcript_retention
    DATA_RETENTION_DAYS=${transcript_retention:-180}
    
    echo "LOG_RETENTION_DAYS=${LOG_RETENTION_DAYS}" >> "${CONFIG_DIR}/deployment.conf"
    echo "DATA_RETENTION_DAYS=${DATA_RETENTION_DAYS}" >> "${CONFIG_DIR}/deployment.conf"
    
    echo -e "${GREEN}Data retention: Call recordings (${LOG_RETENTION_DAYS} days), Transcripts (${DATA_RETENTION_DAYS} days)${NC}"
    
    echo
}

# Configure monitoring and observability
configure_monitoring() {
    display_banner
    echo -e "${CYAN}${BOLD}MONITORING & OBSERVABILITY CONFIGURATION${NC}"
    echo -e "Configure monitoring, logging, and observability features.\n"
    
    # Monitoring level
    echo -e "${CYAN}Select monitoring level:${NC}"
    echo -e "1) Basic (essential metrics and logs)"
    echo -e "2) Standard (comprehensive metrics, logs, and alerts)"
    echo -e "3) Enterprise (full observability with distributed tracing)"
    
    read -p "Enter your choice [2]: " monitoring_choice
    monitoring_choice=${monitoring_choice:-2}
    
    case $monitoring_choice in
        1) MONITORING_LEVEL="basic" ;;
        2) MONITORING_LEVEL="standard" ;;
        3) MONITORING_LEVEL="enterprise" ;;
        *) MONITORING_LEVEL="standard" ;;
    esac
    
    echo "MONITORING_LEVEL=${MONITORING_LEVEL}" >> "${CONFIG_DIR}/deployment.conf"
    echo -e "${GREEN}Monitoring level: ${MONITORING_LEVEL}${NC}"
    
    # Alert notifications
    if [ "$MONITORING_LEVEL" != "basic" ]; then
        echo -e "\n${CYAN}Alert Notification Channels:${NC}"
        echo -e "Select all notification channels (comma-separated):"
        echo -e "1) Email"
        echo -e "2) SMS"
        echo -e "3) Slack"
        echo -e "4) Microsoft Teams"
        echo -e "5) PagerDuty"
        echo -e "6) OpsGenie"
        
        read -p "Enter your choices [1]: " notification_choices
        notification_choices=${notification_choices:-1}
        
        # Parse notification choices
        NOTIFICATION_CHANNELS=""
        IFS=',' read -ra NOTIFY <<< "$notification_choices"
        
        for choice in "${NOTIFY[@]}"; do
            case $choice in
                1) 
                    NOTIFICATION_CHANNELS="${NOTIFICATION_CHANNELS},email"
                    read -p "Enter alert email address: " ALERT_EMAIL
                    echo "ALERT_EMAIL=${ALERT_EMAIL}" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                2) 
                    NOTIFICATION_CHANNELS="${NOTIFICATION_CHANNELS},sms"
                    read -p "Enter alert phone number: " ALERT_PHONE
                    echo "ALERT_PHONE=${ALERT_PHONE}" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                3) 
                    NOTIFICATION_CHANNELS="${NOTIFICATION_CHANNELS},slack"
                    read -p "Enter Slack webhook URL: " SLACK_WEBHOOK
                    echo "SLACK_WEBHOOK=${SLACK_WEBHOOK}" >> "${CONFIG_DIR}/secrets/slack_webhook.env"
                    chmod 600 "${CONFIG_DIR}/secrets/slack_webhook.env"
                    echo "SLACK_WEBHOOK_FILE=${CONFIG_DIR}/secrets/slack_webhook.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                4) 
                    NOTIFICATION_CHANNELS="${NOTIFICATION_CHANNELS},teams"
                    read -p "Enter Microsoft Teams webhook URL: " TEAMS_WEBHOOK
                    echo "TEAMS_WEBHOOK=${TEAMS_WEBHOOK}" >> "${CONFIG_DIR}/secrets/teams_webhook.env"
                    chmod 600 "${CONFIG_DIR}/secrets/teams_webhook.env"
                    echo "TEAMS_WEBHOOK_FILE=${CONFIG_DIR}/secrets/teams_webhook.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                5) 
                    NOTIFICATION_CHANNELS="${NOTIFICATION_CHANNELS},pagerduty"
                    read -p "Enter PagerDuty integration key: " PAGERDUTY_KEY
                    echo "PAGERDUTY_KEY=${PAGERDUTY_KEY}" >> "${CONFIG_DIR}/secrets/pagerduty.env"
                    chmod 600 "${CONFIG_DIR}/secrets/pagerduty.env"
                    echo "PAGERDUTY_KEY_FILE=${CONFIG_DIR}/secrets/pagerduty.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                6) 
                    NOTIFICATION_CHANNELS="${NOTIFICATION_CHANNELS},opsgenie"
                    read -p "Enter OpsGenie API key: " OPSGENIE_KEY
                    echo "OPSGENIE_KEY=${OPSGENIE_KEY}" >> "${CONFIG_DIR}/secrets/opsgenie.env"
                    chmod 600 "${CONFIG_DIR}/secrets/opsgenie.env"
                    echo "OPSGENIE_KEY_FILE=${CONFIG_DIR}/secrets/opsgenie.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
            esac
        done
        
        # Remove leading comma if present
        NOTIFICATION_CHANNELS=${NOTIFICATION_CHANNELS#,}
        
        echo "NOTIFICATION_CHANNELS=${NOTIFICATION_CHANNELS}" >> "${CONFIG_DIR}/deployment.conf"
        echo -e "${GREEN}Alert notification channels: ${NOTIFICATION_CHANNELS}${NC}"
    fi
    
    # Logging configuration
    echo -e "\n${CYAN}Log Aggregation:${NC}"
    echo -e "1) Built-in Elasticsearch, Kibana, Fluentd (EFK)"
    echo -e "2) Send to external logging system"
    echo -e "3) Basic container logs only"
    
    read -p "Enter your choice [1]: " logging_choice
    logging_choice=${logging_choice:-1}
    
    case $logging_choice in
        1) 
            LOG_AGGREGATION="efk"
            echo "LOG_AGGREGATION=${LOG_AGGREGATION}" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${GREEN}Using built-in EFK stack for log aggregation${NC}"
            ;;
        2)
            LOG_AGGREGATION="external"
            echo -e "Select external logging system:"
            echo -e "1) Datadog"
            echo -e "2) New Relic"
            echo -e "3) Splunk"
            echo -e "4) Elastic Cloud"
            echo -e "5) Other (custom HTTP endpoint)"
            
            read -p "Enter your choice [1]: " ext_log_choice
            ext_log_choice=${ext_log_choice:-1}
            
            case $ext_log_choice in
                1) 
                    EXTERNAL_LOGGER="datadog"
                    read -p "Enter Datadog API key: " DATADOG_API_KEY
                    echo "DATADOG_API_KEY=${DATADOG_API_KEY}" >> "${CONFIG_DIR}/secrets/datadog.env"
                    chmod 600 "${CONFIG_DIR}/secrets/datadog.env"
                    echo "LOGGER_CONFIG_FILE=${CONFIG_DIR}/secrets/datadog.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                2) 
                    EXTERNAL_LOGGER="newrelic"
                    read -p "Enter New Relic license key: " NEWRELIC_LICENSE_KEY
                    echo "NEWRELIC_LICENSE_KEY=${NEWRELIC_LICENSE_KEY}" >> "${CONFIG_DIR}/secrets/newrelic.env"
                    chmod 600 "${CONFIG_DIR}/secrets/newrelic.env"
                    echo "LOGGER_CONFIG_FILE=${CONFIG_DIR}/secrets/newrelic.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                3) 
                    EXTERNAL_LOGGER="splunk"
                    read -p "Enter Splunk HEC token: " SPLUNK_TOKEN
                    read -p "Enter Splunk HEC URL: " SPLUNK_URL
                    echo "SPLUNK_TOKEN=${SPLUNK_TOKEN}" >> "${CONFIG_DIR}/secrets/splunk.env"
                    echo "SPLUNK_URL=${SPLUNK_URL}" >> "${CONFIG_DIR}/secrets/splunk.env"
                    chmod 600 "${CONFIG_DIR}/secrets/splunk.env"
                    echo "LOGGER_CONFIG_FILE=${CONFIG_DIR}/secrets/splunk.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                4) 
                    EXTERNAL_LOGGER="elastic_cloud"
                    read -p "Enter Elastic Cloud ID: " ELASTIC_CLOUD_ID
                    read -p "Enter Elastic Cloud username: " ELASTIC_USERNAME
                    read -p "Enter Elastic Cloud password: " -s ELASTIC_PASSWORD
                    echo
                    echo "ELASTIC_CLOUD_ID=${ELASTIC_CLOUD_ID}" >> "${CONFIG_DIR}/secrets/elastic.env"
                    echo "ELASTIC_USERNAME=${ELASTIC_USERNAME}" >> "${CONFIG_DIR}/secrets/elastic.env"
                    echo "ELASTIC_PASSWORD=${ELASTIC_PASSWORD}" >> "${CONFIG_DIR}/secrets/elastic.env"
                    chmod 600 "${CONFIG_DIR}/secrets/elastic.env"
                    echo "LOGGER_CONFIG_FILE=${CONFIG_DIR}/secrets/elastic.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
                5|*) 
                    EXTERNAL_LOGGER="custom"
                    read -p "Enter log endpoint URL: " LOG_ENDPOINT
                    read -p "Enter authorization header (if any): " LOG_AUTH
                    echo "LOG_ENDPOINT=${LOG_ENDPOINT}" >> "${CONFIG_DIR}/secrets/custom_logger.env"
                    echo "LOG_AUTH=${LOG_AUTH}" >> "${CONFIG_DIR}/secrets/custom_logger.env"
                    chmod 600 "${CONFIG_DIR}/secrets/custom_logger.env"
                    echo "LOGGER_CONFIG_FILE=${CONFIG_DIR}/secrets/custom_logger.env" >> "${CONFIG_DIR}/deployment.conf"
                    ;;
            esac
            
            echo "EXTERNAL_LOGGER=${EXTERNAL_LOGGER}" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${GREEN}Using external logging system: ${EXTERNAL_LOGGER}${NC}"
            ;;
        3|*)
            LOG_AGGREGATION="basic"
            echo "LOG_AGGREGATION=${LOG_AGGREGATION}" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${YELLOW}Using basic container logs only${NC}"
            ;;
    esac
    
    # Telemetry consent
    echo -e "\n${CYAN}Telemetry & Usage Analytics:${NC}"
    echo -e "Allow anonymous usage data collection to improve the system?"
    echo -e "No personal or sensitive data will be collected."
    read -p "Allow telemetry? (y/n) [y]: " telemetry_consent
    telemetry_consent=${telemetry_consent:-y}
    
    if [ "$telemetry_consent" == "y" ] || [ "$telemetry_consent" == "Y" ]; then
        TELEMETRY_CONSENT="true"
        echo -e "${GREEN}Telemetry enabled${NC}"
    else
        TELEMETRY_CONSENT="false"
        echo -e "${YELLOW}Telemetry disabled${NC}"
    fi
    
    echo "TELEMETRY_CONSENT=${TELEMETRY_CONSENT}" >> "${CONFIG_DIR}/deployment.conf"
    
    echo
}

# Configure external integrations
configure_integrations() {
    display_banner
    echo -e "${CYAN}${BOLD}EXTERNAL INTEGRATIONS CONFIGURATION${NC}"
    echo -e "Configure integrations with external systems.\n"
    
    # CRM integration
    echo -e "${CYAN}CRM Integration:${NC}"
    echo -e "Select CRM systems to integrate with (comma-separated):"
    echo -e "1) Salesforce"
    echo -e "2) Zoho CRM"
    echo -e "3) HubSpot"
    echo -e "4) Microsoft Dynamics 365"
    echo -e "5) Freshworks CRM"
    echo -e "6) Custom CRM (via API)"
    echo -e "7) None"
    
    read -p "Enter your choices [7]: " crm_choices
    crm_choices=${crm_choices:-7}
    
    # Parse CRM choices
    CRM_INTEGRATIONS=""
    IFS=',' read -ra CRMS <<< "$crm_choices"
    
    for choice in "${CRMS[@]}"; do
        case $choice in
            1) 
                CRM_INTEGRATIONS="${CRM_INTEGRATIONS},salesforce"
                read -p "Enter Salesforce instance URL: " SF_URL
                read -p "Enter Salesforce client ID: " SF_CLIENT_ID
                read -p "Enter Salesforce client secret: " -s SF_CLIENT_SECRET
                echo
                echo "SF_URL=${SF_URL}" >> "${CONFIG_DIR}/secrets/salesforce.env"
                echo "SF_CLIENT_ID=${SF_CLIENT_ID}" >> "${CONFIG_DIR}/secrets/salesforce.env"
                echo "SF_CLIENT_SECRET=${SF_CLIENT_SECRET}" >> "${CONFIG_DIR}/secrets/salesforce.env"
                chmod 600 "${CONFIG_DIR}/secrets/salesforce.env"
                echo "SALESFORCE_CONFIG_FILE=${CONFIG_DIR}/secrets/salesforce.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("salesforce")
                ;;
            2) 
                CRM_INTEGRATIONS="${CRM_INTEGRATIONS},zoho"
                read -p "Enter Zoho client ID: " ZOHO_CLIENT_ID
                read -p "Enter Zoho client secret: " -s ZOHO_CLIENT_SECRET
                echo
                echo "ZOHO_CLIENT_ID=${ZOHO_CLIENT_ID}" >> "${CONFIG_DIR}/secrets/zoho.env"
                echo "ZOHO_CLIENT_SECRET=${ZOHO_CLIENT_SECRET}" >> "${CONFIG_DIR}/secrets/zoho.env"
                chmod 600 "${CONFIG_DIR}/secrets/zoho.env"
                echo "ZOHO_CONFIG_FILE=${CONFIG_DIR}/secrets/zoho.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("zoho")
                ;;
            3) 
                CRM_INTEGRATIONS="${CRM_INTEGRATIONS},hubspot"
                read -p "Enter HubSpot API key: " HUBSPOT_API_KEY
                echo "HUBSPOT_API_KEY=${HUBSPOT_API_KEY}" >> "${CONFIG_DIR}/secrets/hubspot.env"
                chmod 600 "${CONFIG_DIR}/secrets/hubspot.env"
                echo "HUBSPOT_CONFIG_FILE=${CONFIG_DIR}/secrets/hubspot.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("hubspot")
                ;;
            4) 
                CRM_INTEGRATIONS="${CRM_INTEGRATIONS},dynamics"
                read -p "Enter Dynamics 365 tenant ID: " DYNAMICS_TENANT_ID
                read -p "Enter Dynamics 365 client ID: " DYNAMICS_CLIENT_ID
                read -p "Enter Dynamics 365 client secret: " -s DYNAMICS_CLIENT_SECRET
                echo
                echo "DYNAMICS_TENANT_ID=${DYNAMICS_TENANT_ID}" >> "${CONFIG_DIR}/secrets/dynamics.env"
                echo "DYNAMICS_CLIENT_ID=${DYNAMICS_CLIENT_ID}" >> "${CONFIG_DIR}/secrets/dynamics.env"
                echo "DYNAMICS_CLIENT_SECRET=${DYNAMICS_CLIENT_SECRET}" >> "${CONFIG_DIR}/secrets/dynamics.env"
                chmod 600 "${CONFIG_DIR}/secrets/dynamics.env"
                echo "DYNAMICS_CONFIG_FILE=${CONFIG_DIR}/secrets/dynamics.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("dynamics")
                ;;
            5) 
                CRM_INTEGRATIONS="${CRM_INTEGRATIONS},freshworks"
                read -p "Enter Freshworks API key: " FRESHWORKS_API_KEY
                read -p "Enter Freshworks domain: " FRESHWORKS_DOMAIN
                echo "FRESHWORKS_API_KEY=${FRESHWORKS_API_KEY}" >> "${CONFIG_DIR}/secrets/freshworks.env"
                echo "FRESHWORKS_DOMAIN=${FRESHWORKS_DOMAIN}" >> "${CONFIG_DIR}/secrets/freshworks.env"
                chmod 600 "${CONFIG_DIR}/secrets/freshworks.env"
                echo "FRESHWORKS_CONFIG_FILE=${CONFIG_DIR}/secrets/freshworks.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("freshworks")
                ;;
            6) 
                CRM_INTEGRATIONS="${CRM_INTEGRATIONS},custom"
                read -p "Enter custom CRM API endpoint: " CUSTOM_CRM_ENDPOINT
                read -p "Enter authentication header: " CUSTOM_CRM_AUTH
                echo "CUSTOM_CRM_ENDPOINT=${CUSTOM_CRM_ENDPOINT}" >> "${CONFIG_DIR}/secrets/custom_crm.env"
                echo "CUSTOM_CRM_AUTH=${CUSTOM_CRM_AUTH}" >> "${CONFIG_DIR}/secrets/custom_crm.env"
                chmod 600 "${CONFIG_DIR}/secrets/custom_crm.env"
                echo "CUSTOM_CRM_CONFIG_FILE=${CONFIG_DIR}/secrets/custom_crm.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("custom_crm")
                ;;
            7|*) 
                CRM_INTEGRATIONS="none"
                echo -e "${YELLOW}No CRM integration selected${NC}"
                ;;
        esac
    done
    
    # Remove leading comma if present
    CRM_INTEGRATIONS=${CRM_INTEGRATIONS#,}
    
    echo "CRM_INTEGRATIONS=${CRM_INTEGRATIONS}" >> "${CONFIG_DIR}/deployment.conf"
    if [ "$CRM_INTEGRATIONS" != "none" ]; then
        echo -e "${GREEN}CRM integrations: ${CRM_INTEGRATIONS}${NC}"
    fi
    
    # SMS Gateway Integration
    echo -e "\n${CYAN}SMS Gateway Integration:${NC}"
    echo -e "Select SMS provider for notifications (for OTP, alerts, etc.):"
    echo -e "1) Twilio"
    echo -e "2) MessageBird"
    echo -e "3) Exotel"
    echo -e "4) Gupshup"
    echo -e "5) Kaleyra"
    echo -e "6) None"
    
    read -p "Enter your choice [6]: " sms_choice
    sms_choice=${sms_choice:-6}
    
    case $sms_choice in
        1) 
            SMS_PROVIDER="twilio"
            read -p "Enter Twilio account SID: " TWILIO_ACCOUNT_SID
            read -p "Enter Twilio auth token: " -s TWILIO_AUTH_TOKEN
            echo
            read -p "Enter Twilio phone number: " TWILIO_PHONE_NUMBER
            
            echo "TWILIO_ACCOUNT_SID=${TWILIO_ACCOUNT_SID}" >> "${CONFIG_DIR}/secrets/twilio.env"
            echo "TWILIO_AUTH_TOKEN=${TWILIO_AUTH_TOKEN}" >> "${CONFIG_DIR}/secrets/twilio.env"
            echo "TWILIO_PHONE_NUMBER=${TWILIO_PHONE_NUMBER}" >> "${CONFIG_DIR}/secrets/twilio.env"
            chmod 600 "${CONFIG_DIR}/secrets/twilio.env"
            
            echo "SMS_PROVIDER=${SMS_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SMS_CONFIG_FILE=${CONFIG_DIR}/secrets/twilio.env" >> "${CONFIG_DIR}/deployment.conf"
            EXTERNAL_INTEGRATIONS+=("twilio")
            ;;
        2) 
            SMS_PROVIDER="messagebird"
            read -p "Enter MessageBird API key: " MESSAGEBIRD_API_KEY
            read -p "Enter MessageBird originator: " MESSAGEBIRD_ORIGINATOR
            
            echo "MESSAGEBIRD_API_KEY=${MESSAGEBIRD_API_KEY}" >> "${CONFIG_DIR}/secrets/messagebird.env"
            echo "MESSAGEBIRD_ORIGINATOR=${MESSAGEBIRD_ORIGINATOR}" >> "${CONFIG_DIR}/secrets/messagebird.env"
            chmod 600 "${CONFIG_DIR}/secrets/messagebird.env"
            
            echo "SMS_PROVIDER=${SMS_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SMS_CONFIG_FILE=${CONFIG_DIR}/secrets/messagebird.env" >> "${CONFIG_DIR}/deployment.conf"
            EXTERNAL_INTEGRATIONS+=("messagebird")
            ;;
        3) 
            SMS_PROVIDER="exotel"
            read -p "Enter Exotel SID: " EXOTEL_SID
            read -p "Enter Exotel token: " -s EXOTEL_TOKEN
            echo
            read -p "Enter Exotel sender ID: " EXOTEL_SENDER_ID
            
            echo "EXOTEL_SID=${EXOTEL_SID}" >> "${CONFIG_DIR}/secrets/exotel_sms.env"
            echo "EXOTEL_TOKEN=${EXOTEL_TOKEN}" >> "${CONFIG_DIR}/secrets/exotel_sms.env"
            echo "EXOTEL_SENDER_ID=${EXOTEL_SENDER_ID}" >> "${CONFIG_DIR}/secrets/exotel_sms.env"
            chmod 600 "${CONFIG_DIR}/secrets/exotel_sms.env"
            
            echo "SMS_PROVIDER=${SMS_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SMS_CONFIG_FILE=${CONFIG_DIR}/secrets/exotel_sms.env" >> "${CONFIG_DIR}/deployment.conf"
            EXTERNAL_INTEGRATIONS+=("exotel_sms")
            ;;
        4) 
            SMS_PROVIDER="gupshup"
            read -p "Enter Gupshup API key: " GUPSHUP_API_KEY
            read -p "Enter Gupshup sender ID: " GUPSHUP_SENDER_ID
            
            echo "GUPSHUP_API_KEY=${GUPSHUP_API_KEY}" >> "${CONFIG_DIR}/secrets/gupshup.env"
            echo "GUPSHUP_SENDER_ID=${GUPSHUP_SENDER_ID}" >> "${CONFIG_DIR}/secrets/gupshup.env"
            chmod 600 "${CONFIG_DIR}/secrets/gupshup.env"
            
            echo "SMS_PROVIDER=${SMS_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SMS_CONFIG_FILE=${CONFIG_DIR}/secrets/gupshup.env" >> "${CONFIG_DIR}/deployment.conf"
            EXTERNAL_INTEGRATIONS+=("gupshup")
            ;;
        5) 
            SMS_PROVIDER="kaleyra"
            read -p "Enter Kaleyra API key: " KALEYRA_API_KEY
            read -p "Enter Kaleyra sender ID: " KALEYRA_SENDER_ID
            
            echo "KALEYRA_API_KEY=${KALEYRA_API_KEY}" >> "${CONFIG_DIR}/secrets/kaleyra.env"
            echo "KALEYRA_SENDER_ID=${KALEYRA_SENDER_ID}" >> "${CONFIG_DIR}/secrets/kaleyra.env"
            chmod 600 "${CONFIG_DIR}/secrets/kaleyra.env"
            
            echo "SMS_PROVIDER=${SMS_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
            echo "SMS_CONFIG_FILE=${CONFIG_DIR}/secrets/kaleyra.env" >> "${CONFIG_DIR}/deployment.conf"
            EXTERNAL_INTEGRATIONS+=("kaleyra")
            ;;
        6|*) 
            SMS_PROVIDER="none"
            echo "SMS_PROVIDER=${SMS_PROVIDER}" >> "${CONFIG_DIR}/deployment.conf"
            echo -e "${YELLOW}No SMS provider selected${NC}"
            ;;
    esac
    
    if [ "$SMS_PROVIDER" != "none" ]; then
        echo -e "${GREEN}SMS provider: ${SMS_PROVIDER}${NC}"
    fi
    
    # Other integrations
    echo -e "\n${CYAN}Additional Integrations:${NC}"
    echo -e "Select additional integrations to enable (comma-separated):"
    echo -e "1) Payment Gateway (for billing/payments)"
    echo -e "2) Google Calendar (for scheduling callbacks)"
    echo -e "3) Webhook Support (for custom integrations)"
    echo -e "4) WhatsApp Business API"
    echo -e "5) Google Analytics (for user behavior)"
    echo -e "6) None"
    
    read -p "Enter your choices [6]: " other_choices
    other_choices=${other_choices:-6}
    
    # Parse other integration choices
    OTHER_INTEGRATIONS=""
    IFS=',' read -ra OTHERS <<< "$other_choices"
    
    for choice in "${OTHERS[@]}"; do
        case $choice in
            1) 
                OTHER_INTEGRATIONS="${OTHER_INTEGRATIONS},payment"
                echo -e "\nSelect payment gateway:"
                echo -e "1) Razorpay (India)"
                echo -e "2) Stripe"
                echo -e "3) PayPal"
                echo -e "4) Paytm (India)"
                
                read -p "Enter your choice [1]: " payment_choice
                payment_choice=${payment_choice:-1}
                
                case $payment_choice in
                    1) 
                        PAYMENT_GATEWAY="razorpay"
                        read -p "Enter Razorpay key ID: " RAZORPAY_KEY_ID
                        read -p "Enter Razorpay key secret: " -s RAZORPAY_KEY_SECRET
                        echo
                        
                        echo "RAZORPAY_KEY_ID=${RAZORPAY_KEY_ID}" >> "${CONFIG_DIR}/secrets/razorpay.env"
                        echo "RAZORPAY_KEY_SECRET=${RAZORPAY_KEY_SECRET}" >> "${CONFIG_DIR}/secrets/razorpay.env"
                        chmod 600 "${CONFIG_DIR}/secrets/razorpay.env"
                        
                        echo "PAYMENT_GATEWAY=${PAYMENT_GATEWAY}" >> "${CONFIG_DIR}/deployment.conf"
                        echo "PAYMENT_CONFIG_FILE=${CONFIG_DIR}/secrets/razorpay.env" >> "${CONFIG_DIR}/deployment.conf"
                        ;;
                    2) 
                        PAYMENT_GATEWAY="stripe"
                        read -p "Enter Stripe API key: " STRIPE_API_KEY
                        read -p "Enter Stripe webhook secret: " -s STRIPE_WEBHOOK_SECRET
                        echo
                        
                        echo "STRIPE_API_KEY=${STRIPE_API_KEY}" >> "${CONFIG_DIR}/secrets/stripe.env"
                        echo "STRIPE_WEBHOOK_SECRET=${STRIPE_WEBHOOK_SECRET}" >> "${CONFIG_DIR}/secrets/stripe.env"
                        chmod 600 "${CONFIG_DIR}/secrets/stripe.env"
                        
                        echo "PAYMENT_GATEWAY=${PAYMENT_GATEWAY}" >> "${CONFIG_DIR}/deployment.conf"
                        echo "PAYMENT_CONFIG_FILE=${CONFIG_DIR}/secrets/stripe.env" >> "${CONFIG_DIR}/deployment.conf"
                        ;;
                    3) 
                        PAYMENT_GATEWAY="paypal"
                        read -p "Enter PayPal client ID: " PAYPAL_CLIENT_ID
                        read -p "Enter PayPal client secret: " -s PAYPAL_CLIENT_SECRET
                        echo
                        
                        echo "PAYPAL_CLIENT_ID=${PAYPAL_CLIENT_ID}" >> "${CONFIG_DIR}/secrets/paypal.env"
                        echo "PAYPAL_CLIENT_SECRET=${PAYPAL_CLIENT_SECRET}" >> "${CONFIG_DIR}/secrets/paypal.env"
                        chmod 600 "${CONFIG_DIR}/secrets/paypal.env"
                        
                        echo "PAYMENT_GATEWAY=${PAYMENT_GATEWAY}" >> "${CONFIG_DIR}/deployment.conf"
                        echo "PAYMENT_CONFIG_FILE=${CONFIG_DIR}/secrets/paypal.env" >> "${CONFIG_DIR}/deployment.conf"
                        ;;
                    4) 
                        PAYMENT_GATEWAY="paytm"
                        read -p "Enter Paytm merchant ID: " PAYTM_MERCHANT_ID
                        read -p "Enter Paytm merchant key: " -s PAYTM_MERCHANT_KEY
                        echo
                        
                        echo "PAYTM_MERCHANT_ID=${PAYTM_MERCHANT_ID}" >> "${CONFIG_DIR}/secrets/paytm.env"
                        echo "PAYTM_MERCHANT_KEY=${PAYTM_MERCHANT_KEY}" >> "${CONFIG_DIR}/secrets/paytm.env"
                        chmod 600 "${CONFIG_DIR}/secrets/paytm.env"
                        
                        echo "PAYMENT_GATEWAY=${PAYMENT_GATEWAY}" >> "${CONFIG_DIR}/deployment.conf"
                        echo "PAYMENT_CONFIG_FILE=${CONFIG_DIR}/secrets/paytm.env" >> "${CONFIG_DIR}/deployment.conf"
                        ;;
                esac
                
                EXTERNAL_INTEGRATIONS+=("$PAYMENT_GATEWAY")
                ;;
            2) 
                OTHER_INTEGRATIONS="${OTHER_INTEGRATIONS},gcalendar"
                read -p "Enter Google Calendar API credentials file path: " GCAL_CREDS_PATH
                
                if [ -f "$GCAL_CREDS_PATH" ]; then
                    cp "$GCAL_CREDS_PATH" "${CONFIG_DIR}/secrets/gcalendar_credentials.json"
                    chmod 600 "${CONFIG_DIR}/secrets/gcalendar_credentials.json"
                    echo "GCALENDAR_ENABLED=true" >> "${CONFIG_DIR}/deployment.conf"
                    echo "GCALENDAR_CREDENTIALS_FILE=${CONFIG_DIR}/secrets/gcalendar_credentials.json" >> "${CONFIG_DIR}/deployment.conf"
                else
                    echo -e "${RED}Credentials file not found. Google Calendar integration will be disabled.${NC}"
                    echo "GCALENDAR_ENABLED=false" >> "${CONFIG_DIR}/deployment.conf"
                fi
                
                EXTERNAL_INTEGRATIONS+=("gcalendar")
                ;;
            3) 
                OTHER_INTEGRATIONS="${OTHER_INTEGRATIONS},webhook"
                read -p "Enter default webhook endpoint (optional): " DEFAULT_WEBHOOK
                
                if [ -n "$DEFAULT_WEBHOOK" ]; then
                    echo "DEFAULT_WEBHOOK=${DEFAULT_WEBHOOK}" >> "${CONFIG_DIR}/deployment.conf"
                fi
                
                echo "WEBHOOK_SUPPORT_ENABLED=true" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("webhook")
                ;;
            4) 
                OTHER_INTEGRATIONS="${OTHER_INTEGRATIONS},whatsapp"
                read -p "Enter WhatsApp Business API phone number ID: " WHATSAPP_PHONE_ID
                read -p "Enter WhatsApp Business API token: " -s WHATSAPP_TOKEN
                echo
                
                echo "WHATSAPP_PHONE_ID=${WHATSAPP_PHONE_ID}" >> "${CONFIG_DIR}/secrets/whatsapp.env"
                echo "WHATSAPP_TOKEN=${WHATSAPP_TOKEN}" >> "${CONFIG_DIR}/secrets/whatsapp.env"
                chmod 600 "${CONFIG_DIR}/secrets/whatsapp.env"
                
                echo "WHATSAPP_ENABLED=true" >> "${CONFIG_DIR}/deployment.conf"
                echo "WHATSAPP_CONFIG_FILE=${CONFIG_DIR}/secrets/whatsapp.env" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("whatsapp")
                ;;
            5) 
                OTHER_INTEGRATIONS="${OTHER_INTEGRATIONS},analytics"
                read -p "Enter Google Analytics measurement ID: " GA_MEASUREMENT_ID
                
                echo "GA_MEASUREMENT_ID=${GA_MEASUREMENT_ID}" >> "${CONFIG_DIR}/deployment.conf"
                echo "ANALYTICS_ENABLED=true" >> "${CONFIG_DIR}/deployment.conf"
                EXTERNAL_INTEGRATIONS+=("analytics")
                ;;
            6|*) 
                if [ -z "$OTHER_INTEGRATIONS" ]; then
                    OTHER_INTEGRATIONS="none"
                    echo -e "${YELLOW}No additional integrations selected${NC}"
                fi
                ;;
        esac
    done
    
    # Remove leading comma if present
    OTHER_INTEGRATIONS=${OTHER_INTEGRATIONS#,}
    
    echo "OTHER_INTEGRATIONS=${OTHER_INTEGRATIONS}" >> "${CONFIG_DIR}/deployment.conf"
    if [ "$OTHER_INTEGRATIONS" != "none" ]; then
        echo -e "${GREEN}Additional integrations: ${OTHER_INTEGRATIONS}${NC}"
    fi
    
    # Save all external integrations
    INTEGRATION_LIST=$(IFS=','; echo "${EXTERNAL_INTEGRATIONS[*]}")
    echo "EXTERNAL_INTEGRATIONS=${INTEGRATION_LIST}" >> "${CONFIG_DIR}/deployment.conf"
    
    echo
}
# Main script execution
display_banner
initialize_deployment
select_deployment_mode
assess_infrastructure
configure_sip_provider
configure_languages
configure_system_scale
configure_security_compliance
configure_monitoring
configure_integrations

echo -e "${GREEN}${BOLD}Configuration complete!${NC}"
echo -e "Deployment configuration has been saved to: ${CONFIG_DIR}"
echo
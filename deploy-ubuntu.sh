#!/bin/bash

# Ubuntu EC2 Deployment Script for Single IP Verification
# This script sets up the container service on Ubuntu EC2 instance

set -e  # Exit on any error

echo "🚀 Starting Single IP Verification Setup for Ubuntu EC2..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if running as root or with sudo access
if [ "$EUID" -eq 0 ]; then
    DOCKER_CMD="docker"
else
    DOCKER_CMD="sudo docker"
    print_info "Running Docker commands with sudo"
fi

# Check if Docker is installed
print_info "Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    print_warning "Docker not found. Installing Docker..."
    
    # Update package index
    sudo apt update
    
    # Install Docker
    sudo apt install -y docker.io
    
    # Start and enable Docker
    sudo systemctl start docker
    sudo systemctl enable docker
    
    print_status "Docker installed successfully"
else
    print_status "Docker is already installed"
fi

# Check Docker version
docker --version

# Check if DVC file has been updated
print_info "Checking DVC file..."
if grep -q "PLACEHOLDER_DVC_CODE" well-known/pki-validation/gsdv.txt; then
    print_error "DVC file still contains placeholder content!"
    echo -e "${YELLOW}Please update well-known/pki-validation/gsdv.txt with your actual DVC code from the CA${NC}"
    echo "Press Enter to continue anyway, or Ctrl+C to exit and update the file first..."
    read -r
else
    print_status "DVC file appears to be updated"
fi

# Get EC2 instance public IP
print_info "Getting EC2 instance public IP..."
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo "Unable to fetch")
if [ "$PUBLIC_IP" != "Unable to fetch" ]; then
    print_status "EC2 Public IP: $PUBLIC_IP"
else
    print_warning "Could not automatically detect public IP. Please check EC2 console."
fi

# Build the Docker image
print_info "Building Docker image..."
$DOCKER_CMD build -t ip-verification .

if [ $? -eq 0 ]; then
    print_status "Image built successfully!"
else
    print_error "Error building image"
    exit 1
fi

# Stop and remove existing container if it exists
print_info "Cleaning up any existing container..."
$DOCKER_CMD stop ip-verification-service 2>/dev/null || true
$DOCKER_CMD rm ip-verification-service 2>/dev/null || true

# Run the container
print_info "Starting the container..."
$DOCKER_CMD run -d -p 80:80 --name ip-verification-service ip-verification

if [ $? -eq 0 ]; then
    print_status "Container started successfully!"
else
    print_error "Error starting container"
    exit 1
fi

# Wait a moment for container to start
sleep 3

# Test the service locally
print_info "Testing the service locally..."
if curl -s http://localhost/.well-known/pki-validation/gsdv.txt > /dev/null; then
    print_status "Local test passed"
    echo -e "${BLUE}Service is running and responding correctly${NC}"
    
    # Show the DVC content
    echo -e "\n${YELLOW}DVC content that will be served:${NC}"
    curl -s http://localhost/.well-known/pki-validation/gsdv.txt
    echo ""
else
    print_error "Local test failed. Check container logs:"
    echo "$DOCKER_CMD logs ip-verification-service"
fi

# Display important information
echo ""
echo -e "${GREEN}🎉 Setup Complete!${NC}"
echo ""
echo -e "${YELLOW}Important Information:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ "$PUBLIC_IP" != "Unable to fetch" ]; then
    echo -e "📍 Your validation URL: ${BLUE}http://$PUBLIC_IP/.well-known/pki-validation/gsdv.txt${NC}"
else
    echo -e "📍 Your validation URL: ${BLUE}http://YOUR_EC2_PUBLIC_IP/.well-known/pki-validation/gsdv.txt${NC}"
fi
echo ""
echo -e "${YELLOW}Security Group Requirements:${NC}"
echo "• Inbound rule: HTTP (port 80) from 0.0.0.0/0"
echo ""
echo -e "${YELLOW}Useful Commands:${NC}"
echo "• View logs: $DOCKER_CMD logs ip-verification-service"
echo "• Stop service: $DOCKER_CMD stop ip-verification-service"
echo "• Remove container: $DOCKER_CMD rm ip-verification-service"
echo "• Test externally: curl http://YOUR_PUBLIC_IP/.well-known/pki-validation/gsdv.txt"
echo ""

# Check if port 80 is accessible externally (basic check)
print_info "Checking if port 80 is accessible..."
if command -v netstat &> /dev/null; then
    if netstat -tlnp | grep -q ":80 "; then
        print_status "Port 80 is listening"
    else
        print_warning "Port 80 doesn't appear to be listening"
    fi
fi

echo -e "${GREEN}The CA will validate your IP by accessing the URL shown above.${NC}"
echo -e "${YELLOW}Keep this container running until your certificate is issued!${NC}"

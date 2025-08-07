# Single IP Verification Container Service

This guide explains how to set up a container service for single IP address verification where a Certificate Authority (CA) validates domain ownership by checking for a Domain Validation Code (DVC) at `http://IPAddress/.well-known/pki-validation/gsdv.txt`.

## Overview

For IP-based SSL certificate validation, the CA needs to verify that you control the IP address by checking for a specific validation file at a well-known location. This container service serves that validation file.

## How It Works

1. **Certificate Request**: You request an SSL certificate for an IP address
2. **DVC Generation**: The CA provides a Domain Validation Code (DVC)
3. **File Placement**: You place the DVC in a file named `gsdv.txt` 
4. **Container Deployment**: Deploy a container that serves this file at `http://IPAddress/.well-known/pki-validation/gsdv.txt`
5. **CA Verification**: The CA validates by accessing the URL and checking the DVC content

## Quick Start for Ubuntu EC2

### Prerequisites
First, ensure Docker is installed on your Ubuntu EC2 instance:
```bash
# Update package index
sudo apt update

# Install Docker
sudo apt install -y docker.io

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add your user to docker group (optional, to run without sudo)
sudo usermod -aG docker $USER
# Log out and log back in for group changes to take effect
```

### 1. Setup the Project
```bash
# Clone or download the project files to your EC2 instance
# If you're transferring files, ensure the directory structure is maintained

# Make sure you're in the project directory
cd /path/to/Single_IP_Verification
```

### 2. Update the DVC File
Edit `well-known/pki-validation/gsdv.txt` and replace the placeholder with your actual DVC from the CA:
```bash
# Edit the DVC file
nano well-known/pki-validation/gsdv.txt
# or
vim well-known/pki-validation/gsdv.txt
```

### 3. Build the Container
```bash
sudo docker build -t ip-verification .
```

### 4. Run the Container
```bash
sudo docker run -d -p 80:80 --name ip-verification-service ip-verification
```

### 5. Configure EC2 Security Group
Ensure your EC2 security group allows inbound HTTP traffic:
- **Port**: 80
- **Protocol**: TCP
- **Source**: 0.0.0.0/0 (or restrict to CA's IP ranges if known)

### 6. Test the Setup
```bash
# Test locally on EC2
curl http://localhost/.well-known/pki-validation/gsdv.txt

# Test from external (replace with your EC2 public IP)
curl http://YOUR_EC2_PUBLIC_IP/.well-known/pki-validation/gsdv.txt
```

## Kubernetes Deployment

For production environments, use the provided Kubernetes manifests:

```bash
kubectl apply -f k8s-deployment.yaml
kubectl apply -f k8s-service.yaml
```

## Important Notes for EC2

- The container must be accessible on port 80 (HTTP)
- **EC2 Security Group**: Must allow inbound traffic on port 80 from 0.0.0.0/0
- **EC2 Public IP**: Use your instance's public IP address for validation
- The DVC file content must exactly match what the CA expects
- Validation typically happens within 24-48 hours of certificate request
- Consider using an Elastic IP for consistent IP address

## File Structure

```
.
├── Dockerfile              # Container definition
├── nginx.conf              # Web server configuration
├── well-known/
│   └── pki-validation/
│       └── gsdv.txt        # Domain Validation Code file
├── k8s-deployment.yaml     # Kubernetes deployment
├── k8s-service.yaml        # Kubernetes service
└── docker-compose.yml     # Docker Compose setup
```

## Troubleshooting for EC2

1. **404 Error**: Check that the file path is exactly `/.well-known/pki-validation/gsdv.txt`
2. **Connection Refused**: 
   - Ensure the container is running: `sudo docker ps`
   - Check EC2 security group allows port 80 inbound
   - Verify EC2 instance has a public IP
3. **Wrong Content**: Verify the DVC content matches exactly what the CA provided
4. **Security Group Issues**: 
   - Go to EC2 Console → Security Groups
   - Add inbound rule: HTTP (port 80) from 0.0.0.0/0
5. **Docker Permission Issues**: Add user to docker group or use `sudo`

## Security Considerations

- This setup only serves the validation file and returns 404 for all other requests
- Consider using HTTPS redirect after validation is complete
- Remove the validation setup after certificate issuance
- Monitor access logs for any unusual activity

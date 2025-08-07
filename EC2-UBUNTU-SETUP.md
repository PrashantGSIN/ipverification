# EC2 Ubuntu Setup Guide for Single IP Verification

## Prerequisites

### 1. EC2 Instance Requirements
- **OS**: Ubuntu 20.04 LTS or later
- **Instance Type**: t2.micro or larger (sufficient for this lightweight service)
- **Storage**: Default 8GB is sufficient
- **Key Pair**: Ensure you have SSH access

### 2. Security Group Configuration
Create or modify your security group with these inbound rules:

| Type | Protocol | Port Range | Source |
|------|----------|------------|---------|
| SSH | TCP | 22 | Your IP |
| HTTP | TCP | 80 | 0.0.0.0/0 |

⚠️ **Critical**: The HTTP rule on port 80 must allow access from `0.0.0.0/0` for CA validation to work.

### 3. Elastic IP (Recommended)
- Attach an Elastic IP to your EC2 instance for consistent IP address
- This prevents IP changes if the instance restarts

## Quick Setup Steps

### Step 1: Connect to Your EC2 Instance
```bash
ssh -i your-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

### Step 2: Transfer Project Files
Option A - Using SCP:
```bash
# From your local machine
scp -i your-key.pem -r Single_IP_Verification ubuntu@YOUR_EC2_PUBLIC_IP:~/
```

Option B - Using Git (if you have the files in a repository):
```bash
# On EC2 instance
git clone YOUR_REPOSITORY_URL
cd Single_IP_Verification
```

Option C - Manual file creation (copy-paste content):
```bash
# Create directory structure on EC2
mkdir -p ~/Single_IP_Verification/well-known/pki-validation
cd ~/Single_IP_Verification

# Create each file manually and paste content
nano Dockerfile
nano nginx.conf
nano well-known/pki-validation/gsdv.txt
# ... etc
```

### Step 3: Update DVC File
```bash
cd ~/Single_IP_Verification
nano well-known/pki-validation/gsdv.txt
# Replace placeholder with actual DVC from your CA
```

### Step 4: Run Deployment Script
```bash
# Make the script executable
chmod +x deploy-ubuntu.sh

# Run the deployment
./deploy-ubuntu.sh
```

### Step 5: Verify External Access
From another machine or online tool, test:
```bash
curl http://YOUR_EC2_PUBLIC_IP/.well-known/pki-validation/gsdv.txt
```

## Manual Installation (Alternative)

If you prefer manual steps:

### 1. Install Docker
```bash
sudo apt update
sudo apt install -y docker.io
sudo systemctl start docker
sudo systemctl enable docker

# Optional: Add user to docker group
sudo usermod -aG docker $USER
# Log out and back in for group changes
```

### 2. Build and Run Container
```bash
cd ~/Single_IP_Verification
sudo docker build -t ip-verification .
sudo docker run -d -p 80:80 --name ip-verification-service ip-verification
```

### 3. Verify Container Status
```bash
sudo docker ps
sudo docker logs ip-verification-service
```

## Monitoring and Maintenance

### Check Container Status
```bash
# View running containers
sudo docker ps

# View container logs
sudo docker logs ip-verification-service

# View real-time logs
sudo docker logs -f ip-verification-service
```

### Container Management
```bash
# Stop the service
sudo docker stop ip-verification-service

# Start the service
sudo docker start ip-verification-service

# Restart the service
sudo docker restart ip-verification-service

# Remove container (if you need to rebuild)
sudo docker rm ip-verification-service
```

### System Resource Monitoring
```bash
# Check CPU and memory usage
htop
# or
top

# Check Docker resource usage
sudo docker stats ip-verification-service
```

## EC2-Specific Troubleshooting

### Security Group Issues
1. Go to EC2 Console → Security Groups
2. Select your instance's security group
3. Check Inbound Rules tab
4. Ensure HTTP (port 80) is allowed from 0.0.0.0/0

### Network ACL Issues
- Most default VPC Network ACLs allow all traffic
- If using custom NACLs, ensure they allow HTTP traffic

### Instance State
- Ensure EC2 instance is in "running" state
- Check if instance has a public IP assigned
- Verify Elastic IP association (if using)

### Firewall (ufw) Issues
```bash
# Check if ufw is active
sudo ufw status

# If active, allow port 80
sudo ufw allow 80/tcp

# Or disable ufw temporarily for testing
sudo ufw disable
```

### Testing from Different Locations
Use online tools to test HTTP access:
- [httpstatus.io](https://httpstatus.io)
- [downdetector.com](https://downdetector.com)
- Multiple geographic locations

## Cost Optimization

### Instance Management
```bash
# Stop instance when not needed (data persists)
aws ec2 stop-instances --instance-ids i-1234567890abcdef0

# Start instance when needed
aws ec2 start-instances --instance-ids i-1234567890abcdef0
```

### Resource Monitoring
- Use CloudWatch to monitor CPU/memory usage
- t2.micro is usually sufficient for this lightweight service
- Consider scheduled start/stop if validation window is predictable

## Post-Validation Cleanup

After certificate issuance:

1. **Stop and remove container**:
```bash
sudo docker stop ip-verification-service
sudo docker rm ip-verification-service
```

2. **Remove Docker image** (optional):
```bash
sudo docker rmi ip-verification
```

3. **Update security group**:
   - Remove HTTP (port 80) inbound rule if no longer needed

4. **Consider instance shutdown**:
   - Stop EC2 instance if no longer needed
   - Release Elastic IP if no longer needed

## Security Best Practices

- ✅ Use Elastic IP for consistent addressing
- ✅ Restrict SSH access to your IP only
- ✅ Remove HTTP access rule after validation
- ✅ Monitor CloudTrail for API activity
- ✅ Use IAM roles instead of access keys when possible
- ✅ Keep EC2 instance updated: `sudo apt update && sudo apt upgrade`

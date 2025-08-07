# 🚀 Quick Reference: EC2 Ubuntu Single IP Verification

## One-Command Setup
```bash
# After transferring files and updating DVC:
chmod +x deploy-ubuntu.sh && ./deploy-ubuntu.sh
```

## Essential Commands

### Container Management
```bash
# Build and run
sudo docker build -t ip-verification .
sudo docker run -d -p 80:80 --name ip-verification-service ip-verification

# Status and logs
sudo docker ps
sudo docker logs ip-verification-service

# Stop/Start/Restart
sudo docker stop ip-verification-service
sudo docker start ip-verification-service
sudo docker restart ip-verification-service
```

### Testing
```bash
# Local test
curl http://localhost/.well-known/pki-validation/gsdv.txt

# External test (replace YOUR_PUBLIC_IP)
curl http://YOUR_PUBLIC_IP/.well-known/pki-validation/gsdv.txt

# Get your public IP
curl http://169.254.169.254/latest/meta-data/public-ipv4
```

### File Operations
```bash
# Edit DVC file
nano well-known/pki-validation/gsdv.txt

# Check file content
cat well-known/pki-validation/gsdv.txt

# Verify file in container
sudo docker exec ip-verification-service cat /usr/share/nginx/html/.well-known/pki-validation/gsdv.txt
```

## Security Group Quick Setup

### AWS Console
1. EC2 → Security Groups → Select your SG
2. Inbound Rules → Edit
3. Add Rule:
   - Type: HTTP
   - Port: 80
   - Source: 0.0.0.0/0

### AWS CLI
```bash
# Add HTTP rule (replace sg-xxxxxxxxx with your security group ID)
aws ec2 authorize-security-group-ingress \
    --group-id sg-xxxxxxxxx \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0
```

## Troubleshooting Checklist

- [ ] EC2 instance is running
- [ ] Security group allows HTTP (port 80) from 0.0.0.0/0
- [ ] Container is running: `sudo docker ps`
- [ ] DVC file content is correct (no placeholder text)
- [ ] Local test passes: `curl localhost/.well-known/pki-validation/gsdv.txt`
- [ ] External test passes: `curl YOUR_PUBLIC_IP/.well-known/pki-validation/gsdv.txt`
- [ ] No ufw firewall blocking: `sudo ufw status`

## File Transfer Methods

### SCP (from local machine)
```bash
scp -i your-key.pem -r Single_IP_Verification ubuntu@YOUR_EC2_IP:~/
```

### Creating files manually on EC2
```bash
mkdir -p ~/Single_IP_Verification/well-known/pki-validation
cd ~/Single_IP_Verification
nano Dockerfile  # Copy-paste content
nano nginx.conf  # Copy-paste content
nano well-known/pki-validation/gsdv.txt  # Add your DVC
```

## CA Validation URL
Your CA will check: `http://YOUR_EC2_PUBLIC_IP/.well-known/pki-validation/gsdv.txt`

## Post-Validation Cleanup
```bash
# Stop and remove container
sudo docker stop ip-verification-service
sudo docker rm ip-verification-service

# Remove image (optional)
sudo docker rmi ip-verification

# Remove HTTP rule from security group
# (Use AWS Console or CLI)
```

---
💡 **Pro Tip**: Use Elastic IP for consistent IP address across instance restarts!

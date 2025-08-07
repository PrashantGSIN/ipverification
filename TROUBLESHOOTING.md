# Troubleshooting Guide for Single IP Verification

## Common Issues and Solutions

### 1. CA Cannot Access the Validation File

**Problem**: Certificate Authority returns "Cannot validate domain" or similar error.

**Solutions**:
- ✅ Verify the container is running: `docker ps`
- ✅ Check if port 80 is accessible externally (not just localhost)
- ✅ Test from external network: `curl http://YOUR_PUBLIC_IP/.well-known/pki-validation/gsdv.txt`
- ✅ Ensure firewall allows incoming HTTP traffic on port 80
- ✅ Check cloud provider security groups/firewall rules

### 2. 404 Not Found Error

**Problem**: Accessing the URL returns 404 error.

**Solutions**:
- ✅ Verify file path is exactly: `/.well-known/pki-validation/gsdv.txt`
- ✅ Check file exists in container: `docker exec ip-verification-service ls -la /usr/share/nginx/html/.well-known/pki-validation/`
- ✅ Rebuild container after updating DVC file
- ✅ Check nginx configuration is correct

### 3. Wrong Content Returned

**Problem**: File is accessible but CA rejects the validation.

**Solutions**:
- ✅ Verify DVC content exactly matches what CA provided (no extra spaces/newlines)
- ✅ Check file encoding (should be plain text, UTF-8)
- ✅ Ensure no cache headers are interfering
- ✅ Test content: `curl -v http://YOUR_IP/.well-known/pki-validation/gsdv.txt`

### 4. Container Won't Start

**Problem**: Docker container fails to start.

**Solutions**:
- ✅ Check Docker logs: `docker logs ip-verification-service`
- ✅ Verify Dockerfile syntax
- ✅ Ensure all required files exist before building
- ✅ Check port 80 isn't already in use: `netstat -tulpn | grep :80`

### 5. Access Denied / Permission Issues

**Problem**: Container starts but nginx returns permission errors.

**Solutions**:
- ✅ Check file permissions in container
- ✅ Verify nginx user has read access to files
- ✅ Check SELinux settings (if applicable)

## Debugging Commands

### Check Container Status
```powershell
# List running containers
docker ps

# Check container logs
docker logs ip-verification-service

# Access container shell
docker exec -it ip-verification-service sh
```

### Test Validation Endpoint
```powershell
# Local test
Invoke-WebRequest -Uri "http://localhost/.well-known/pki-validation/gsdv.txt"

# External test (replace with your public IP)
Invoke-WebRequest -Uri "http://YOUR_PUBLIC_IP/.well-known/pki-validation/gsdv.txt"

# Test with curl (if available)
curl -v http://YOUR_PUBLIC_IP/.well-known/pki-validation/gsdv.txt
```

### Verify File Content
```powershell
# Check file exists and content
docker exec ip-verification-service cat /usr/share/nginx/html/.well-known/pki-validation/gsdv.txt

# Check file permissions
docker exec ip-verification-service ls -la /usr/share/nginx/html/.well-known/pki-validation/
```

### Network Debugging
```powershell
# Check port binding
docker port ip-verification-service

# Test port accessibility
Test-NetConnection -ComputerName localhost -Port 80

# For Linux/macOS
# netstat -tulpn | grep :80
```

## Validation Timeline

1. **Immediate** (0-5 minutes): Container deployment and local testing
2. **Short-term** (5-30 minutes): DNS propagation and external accessibility
3. **CA Validation** (30 minutes - 24 hours): Certificate Authority performs validation
4. **Certificate Issuance** (1-72 hours): Depends on CA processes

## Best Practices

- ✅ Test the validation URL from multiple external locations
- ✅ Keep the container running until certificate is issued
- ✅ Monitor container logs during validation period
- ✅ Have backup deployment method ready
- ✅ Document your exact setup for future reference

## Emergency Checklist

If validation is failing and you need quick fixes:

1. **Verify DVC content**: Ensure it matches CA-provided code exactly
2. **Test accessibility**: Use online tools to test HTTP access to your IP
3. **Check logs**: Look for any error messages in container logs
4. **Restart container**: Sometimes a fresh restart resolves issues
5. **Contact CA support**: If all else fails, provide them with access logs

## Support Resources

- Check nginx error logs: `docker logs ip-verification-service`
- Online HTTP checker tools
- Your Certificate Authority's support documentation
- Network administrator (for firewall/routing issues)

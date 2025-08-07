# Quick Setup Script for Single IP Verification
# PowerShell script to build and deploy the container service

# Check if Docker is running
Write-Host "Checking Docker status..." -ForegroundColor Green
docker --version
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Docker is not installed or not running" -ForegroundColor Red
    exit 1
}

# Prompt for DVC code
Write-Host "`nIMPORTANT: Before proceeding, make sure you have updated the DVC code in:" -ForegroundColor Yellow
Write-Host "well-known/pki-validation/gsdv.txt" -ForegroundColor Yellow
Write-Host "`nPress Enter to continue or Ctrl+C to exit..."
Read-Host

# Build the Docker image
Write-Host "`nBuilding Docker image..." -ForegroundColor Green
docker build -t ip-verification .

if ($LASTEXITCODE -eq 0) {
    Write-Host "Image built successfully!" -ForegroundColor Green
} else {
    Write-Host "Error building image" -ForegroundColor Red
    exit 1
}

# Stop and remove existing container if it exists
Write-Host "`nStopping any existing container..." -ForegroundColor Green
docker stop ip-verification-service 2>$null
docker rm ip-verification-service 2>$null

# Run the container
Write-Host "`nStarting the container..." -ForegroundColor Green
docker run -d -p 80:80 --name ip-verification-service ip-verification

if ($LASTEXITCODE -eq 0) {
    Write-Host "Container started successfully!" -ForegroundColor Green
    Write-Host "`nYour IP verification service is now running on port 80" -ForegroundColor Green
    Write-Host "The CA will check: http://YOUR_IP_ADDRESS/.well-known/pki-validation/gsdv.txt" -ForegroundColor Cyan
    
    # Test the service locally
    Write-Host "`nTesting the service locally..." -ForegroundColor Green
    Start-Sleep -Seconds 3
    try {
        $response = Invoke-WebRequest -Uri "http://localhost/.well-known/pki-validation/gsdv.txt" -UseBasicParsing
        Write-Host "✓ Service is responding correctly" -ForegroundColor Green
        Write-Host "Response content:" -ForegroundColor Cyan
        Write-Host $response.Content
    }
    catch {
        Write-Host "✗ Local test failed. Check the container logs:" -ForegroundColor Red
        Write-Host "docker logs ip-verification-service" -ForegroundColor Yellow
    }
    
    Write-Host "`nUseful commands:" -ForegroundColor Yellow
    Write-Host "View logs: docker logs ip-verification-service" -ForegroundColor White
    Write-Host "Stop service: docker stop ip-verification-service" -ForegroundColor White
    Write-Host "Remove container: docker rm ip-verification-service" -ForegroundColor White
} else {
    Write-Host "Error starting container" -ForegroundColor Red
    exit 1
}

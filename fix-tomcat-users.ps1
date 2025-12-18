# Script to fix Tomcat Manager authentication
# Run this script as Administrator

$tomcatHome = "C:\Program Files\Apache Software Foundation\Tomcat 10.1"
$tomcatUsersFile = "$tomcatHome\conf\tomcat-users.xml"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tomcat Manager Authentication Fix Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Check if Tomcat directory exists
if (-not (Test-Path $tomcatHome)) {
    Write-Host "ERROR: Tomcat directory not found at: $tomcatHome" -ForegroundColor Red
    Write-Host "Please verify your Tomcat installation path." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "`nFound Tomcat at: $tomcatHome" -ForegroundColor Green

# Backup existing tomcat-users.xml
if (Test-Path $tomcatUsersFile) {
    $backupFile = "$tomcatUsersFile.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
    Copy-Item $tomcatUsersFile $backupFile -Force
    Write-Host "Backed up existing config to: $backupFile" -ForegroundColor Yellow
}

# Create new tomcat-users.xml with admin user
$newContent = @"
<?xml version='1.0' encoding='utf-8'?>
<!--
  Licensed to the Apache Software Foundation (ASF) under one or more
  contributor license agreements.
-->
<tomcat-users xmlns="http://tomcat.apache.org/xml"
              xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
              xsi:schemaLocation="http://tomcat.apache.org/xml tomcat-users.xsd"
              version="1.0">
  
  <!-- Define roles for Tomcat Manager -->
  <role rolename="manager-gui"/>
  <role rolename="manager-script"/>
  <role rolename="manager-jmx"/>
  <role rolename="manager-status"/>
  <role rolename="admin-gui"/>
  
  <!-- Create admin user with all manager privileges -->
  <user username="admin" 
        password="admin" 
        roles="manager-gui,manager-script,manager-jmx,manager-status,admin-gui"/>
  
  <!-- Alternative user for basic management -->
  <user username="tomcat" 
        password="tomcat" 
        roles="manager-gui,manager-script"/>
  
</tomcat-users>
"@

try {
    Set-Content -Path $tomcatUsersFile -Value $newContent -Encoding UTF8 -Force
    Write-Host "`nSUCCESS: tomcat-users.xml has been updated!" -ForegroundColor Green
    Write-Host "`nNew credentials:" -ForegroundColor Cyan
    Write-Host "  Username: admin" -ForegroundColor White
    Write-Host "  Password: admin" -ForegroundColor White
    Write-Host "`nRoles granted: manager-gui, manager-script, manager-jmx, manager-status, admin-gui" -ForegroundColor White
}
catch {
    Write-Host "ERROR: Failed to update tomcat-users.xml" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Display file contents for verification
Write-Host "`n--- Updated tomcat-users.xml content ---" -ForegroundColor Yellow
Get-Content $tomcatUsersFile

# Restart Tomcat service
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Restarting Tomcat Service..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

try {
    $tomcatService = Get-Service -Name "Tomcat10" -ErrorAction SilentlyContinue
    if ($tomcatService) {
        if ($tomcatService.Status -eq "Running") {
            Stop-Service -Name "Tomcat10" -Force
            Write-Host "Stopped Tomcat10 service" -ForegroundColor Yellow
            Start-Sleep -Seconds 3
        }
        Start-Service -Name "Tomcat10"
        Write-Host "Started Tomcat10 service" -ForegroundColor Green
    }
    else {
        Write-Host "Tomcat10 Windows service not found. Using batch scripts..." -ForegroundColor Yellow
        # Try to restart via batch files
        & "$tomcatHome\bin\shutdown.bat" 2>$null
        Start-Sleep -Seconds 3
        & "$tomcatHome\bin\startup.bat"
    }
}
catch {
    Write-Host "Warning: Could not restart Tomcat automatically." -ForegroundColor Yellow
    Write-Host "Please restart Tomcat manually using the Windows Services or startup.bat" -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Configuration Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nYou can now access Tomcat Manager at:" -ForegroundColor Cyan
Write-Host "  http://localhost:8080/manager/html" -ForegroundColor White
Write-Host "  OR http://localhost:9090/manager/html (if configured for 9090)" -ForegroundColor White
Write-Host "`nLogin with:" -ForegroundColor Cyan
Write-Host "  Username: admin" -ForegroundColor White
Write-Host "  Password: admin" -ForegroundColor White
Write-Host "`n"

Read-Host "Press Enter to close this window"

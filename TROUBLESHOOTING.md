# Troubleshooting Guide

## Common Issues and Solutions

### Issue 0: Virtual Machine Platform Not Enabled (CRITICAL - Must Fix First)

**Error Message:**
```
Docker Desktop - Virtual Machine Platform not enabled
Virtual Machine Platform is not enabled.
```

**Why This Happens:**
- Docker Desktop requires Windows virtualization features to run containers
- This is a Windows feature that must be enabled before Docker can work
- Required for WSL 2 backend (which Docker Desktop uses)

**Solution - Step by Step:**

1. **Open PowerShell as Administrator:**
   - Press `Windows Key + X`
   - Select "Windows PowerShell (Admin)" or "Terminal (Admin)"
   - Click "Yes" when prompted by User Account Control

2. **Enable Virtual Machine Platform:**
   ```powershell
   Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
   ```
   - Wait for the command to complete (may take 1-2 minutes)
   - You'll see: "The operation completed successfully"

3. **Also Enable WSL (Windows Subsystem for Linux) - Recommended:**
   ```powershell
   Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
   ```
   - This is also required for Docker Desktop

4. **Restart Your Computer:**
   - **IMPORTANT:** You MUST restart for changes to take effect
   - Save all your work
   - Restart Windows

5. **After Restart, Verify Features are Enabled:**
   ```powershell
   Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
   Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
   ```
   - Both should show "State: Enabled"

6. **Start Docker Desktop:**
   - Open Docker Desktop from Start Menu
   - It should now start without the error

**Alternative: Enable via GUI (if PowerShell doesn't work):**

1. Press `Windows Key + R`
2. Type: `optionalfeatures.exe` and press Enter
3. Check the boxes for:
   - ☑ Virtual Machine Platform
   - ☑ Windows Subsystem for Linux
4. Click OK and restart when prompted

**If You Can't Enable Virtualization:**

If your system doesn't support virtualization (rare on modern Windows):
- Check BIOS settings - ensure virtualization is enabled in BIOS/UEFI
- Some older CPUs don't support virtualization
- Contact your IT department if this is a work computer

### Issue 1: Docker Desktop Not Running

**Error Message:**
```
error during connect: Get "http://%2F%2F.%2Fpipe%2FdockerDesktopLinuxEngine/v1.49/...": 
open //./pipe/dockerDesktopLinuxEngine: The system cannot find the file specified.
```

**Solution:**
1. **Start Docker Desktop**
   - Open Docker Desktop application from Windows Start Menu
   - Wait for Docker to fully start (you'll see "Docker Desktop is running" in the system tray)
   - The Docker icon in the system tray should be green/active

2. **Verify Docker is Running**
   ```powershell
   docker info
   ```
   - If this command works without errors, Docker is running
   - If you still get the pipe error, restart Docker Desktop

3. **Check Docker Desktop Status**
   - Right-click the Docker icon in system tray
   - Select "Troubleshoot" if issues persist
   - Try "Restart Docker Desktop"

### Issue 2: Docker Compose Version Warning

**Warning Message:**
```
the attribute `version` is obsolete, it will be ignored
```

**Solution:**
- This is just a warning and can be ignored
- The docker-compose.yml file has been updated to remove the version field
- The demo will still work with the warning

### Issue 3: Wrong Directory

**If you see errors about missing files:**
- Make sure you're in the correct directory:
  ```powershell
  cd "C:\Users\MSI GL66\Downloads\fresco-master\fresco-master\demos\sum"
  ```
- Or use the full path to docker-compose:
  ```powershell
  docker-compose -f "C:\Users\MSI GL66\Downloads\fresco-master\fresco-master\demos\sum\docker-compose.yml" up --build
  ```

### Issue 4: Port Already in Use

**Error Message:**
```
Error: bind: address already in use
```

**Solution:**
1. Find what's using port 8080:
   ```powershell
   netstat -ano | findstr :8080
   ```
2. Either:
   - Stop the process using port 8080
   - Or change the port in docker-compose.yml

### Issue 5: Build Takes Too Long

**First-time build:**
- First build takes 10-15 minutes (this is normal)
- Docker needs to download base images and compile Java code
- Subsequent builds are much faster

**To speed up:**
- Ensure stable internet connection
- Close other resource-intensive applications
- Be patient - it only happens once

### Issue 6: Out of Disk Space

**Error Message:**
```
no space left on device
```

**Solution:**
1. Clean up Docker:
   ```powershell
   docker system prune -a
   ```
2. Free up disk space (need at least 4GB free)
3. Remove unused Docker images:
   ```powershell
   docker image prune -a
   ```

### Issue 7: Permission Denied

**Error Message:**
```
permission denied
```

**Solution:**
- On Windows, this is usually not an issue
- If you see this, try running PowerShell as Administrator
- Or check Docker Desktop settings for file sharing permissions

### Issue 8: Network Connection Issues

**Error Message:**
```
network error
connection refused
```

**Solution:**
1. Check Docker network:
   ```powershell
   docker network ls
   ```
2. Remove old networks:
   ```powershell
   docker network prune
   ```
3. Restart Docker Desktop

## Step-by-Step Recovery

If nothing works, try this complete reset:

1. **Stop all containers:**
   ```powershell
   docker-compose down
   docker stop $(docker ps -aq)
   ```

2. **Restart Docker Desktop:**
   - Right-click Docker icon → Quit Docker Desktop
   - Wait 10 seconds
   - Start Docker Desktop again
   - Wait until it's fully started

3. **Clean up:**
   ```powershell
   docker system prune -f
   ```

4. **Try again:**
   ```powershell
   cd "C:\Users\MSI GL66\Downloads\fresco-master\fresco-master\demos\sum"
   docker-compose up --build
   ```

## Verification Steps

After starting Docker Desktop, verify everything works:

1. **Check Docker:**
   ```powershell
   docker --version
   docker-compose --version
   docker info
   ```

2. **Test with a simple container:**
   ```powershell
   docker run hello-world
   ```

3. **If all above work, try the demo:**
   ```powershell
   cd "C:\Users\MSI GL66\Downloads\fresco-master\fresco-master\demos\sum"
   docker-compose up --build
   ```

## Getting Help

If issues persist:
1. Check Docker Desktop logs (Settings → Troubleshoot → View logs)
2. Check Windows Event Viewer for Docker-related errors
3. Try restarting your computer
4. Ensure Windows is up to date
5. Check if antivirus is blocking Docker

## Quick Checklist

Before running the demo, ensure:
- Docker Desktop is installed
- Docker Desktop is running (green icon in system tray)
- You're in the correct directory
- You have at least 4GB free disk space
- Internet connection is stable (for first build)
- No other applications are using port 8080



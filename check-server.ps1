Write-Host "=== 1. OS i tip ==="
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, LastBootUpTime
Write-Host "Host: $env:COMPUTERNAME | User: $env:USERNAME"

Write-Host "`n=== 2. Prava administratora ==="
([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

Write-Host "`n=== 3. Diski i RAM ==="
Get-PSDrive -PSProvider FileSystem | Select-Object Name, @{N='FreeGB';E={[math]::Round($_.Free/1GB,1)}}, @{N='UsedGB';E={[math]::Round($_.Used/1GB,1)}}
Write-Host ("RAM total (GB): " + [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB,1))

Write-Host "`n=== 4. Java / PostgreSQL / Caddy / Nginx / IIS ==="
java -version 2>&1
Get-Service | Where-Object { $_.Name -match 'postgres|pgsql|caddy|nginx|w3svc|apache|httpd' } | Format-Table Name, Status, StartType -AutoSize

Write-Host "`n=== 5. Zanyatye porty (80, 443, 5432, 8080, 8081) ==="
Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.LocalPort -in 80,443,5432,8080,8081 } | Select-Object LocalAddress, LocalPort, OwningProcess

Write-Host "`n=== 6. Sessii (query user) ==="
query user 2>&1

Write-Host "`n=== 7. Internet naruzhu ==="
Test-NetConnection github.com -Port 443 | Select-Object ComputerName, TcpTestSucceeded

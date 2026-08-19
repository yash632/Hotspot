$adapter = Get-NetAdapter -Name "Loopback" -ErrorAction SilentlyContinue
if ($null -eq $adapter) {
    Write-Error "Loopback adapter not found! Make sure you created it in Device Manager and renamed it to 'Loopback'."
    exit
}

$adapterId = [guid]::Parse($adapter.InterfaceGuid).ToString().ToLower()
Write-Host "Looking for profile matching Adapter ID: $adapterId"

$profile = [Windows.Networking.Connectivity.NetworkInformation, Windows.Networking.Connectivity, ContentType=WindowsRuntime]::GetConnectionProfiles() | 
           Where-Object { $_.NetworkAdapter.NetworkAdapterId.ToString().ToLower() -eq $adapterId }

if ($null -eq $profile) {
    Write-Error "Could not find a Connection Profile for the Loopback adapter!"
    exit
}

Write-Host "Found profile: $($profile.ProfileName)"
Write-Host "Starting hotspot..."

$tether = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager, Windows.Networking.NetworkOperators, ContentType=WindowsRuntime]::CreateFromConnectionProfile($profile)
$asyncOp = $tether.StartTetheringAsync()

# Wait for async operation to complete
while ($asyncOp.Status -eq 'Started' -or $asyncOp.Status -eq 0) {
    Start-Sleep -Milliseconds 100
}

Write-Host "Hotspot started successfully!"

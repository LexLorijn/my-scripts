# Get a list of all container names (both running and stopped)
$containers = docker ps -a --format "{{.Names}}"

# Create an empty array to store the results
$mountList = @()

Write-Host "Scanning containers for storage mounts...`n" -ForegroundColor Cyan

foreach ($container in $containers) {
    # Inspect each container and convert the JSON output to a PowerShell object
    $inspectInfo = docker inspect $container | ConvertFrom-Json
    $mounts = $inspectInfo.Mounts

    if ($mounts.Count -gt 0) {
        foreach ($mount in $mounts) {
            # Add the details to our list
            $mountList += [PSCustomObject]@{
                ContainerName = $container
                MountType     = $mount.Type
                WindowsPath   = $mount.Source
                ContainerPath = $mount.Destination
            }
        }
    } else {
        # If a container has no mounts, note that as well
        $mountList += [PSCustomObject]@{
            ContainerName = $container
            MountType     = "None"
            WindowsPath   = "N/A"
            ContainerPath = "N/A"
        }
    }
}

# Display the results in a clean table format
$mountList | Format-Table -AutoSize

# OPTIONAL: Uncomment the line below (remove the #) to also save this as a CSV file to your desktop
# $mountList | Export-Csv -Path "$env:USERPROFILE\Desktop\Docker_Mounts.csv" -NoTypeInformation

# Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
# Unblock-File -Path

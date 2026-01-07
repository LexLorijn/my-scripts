# --- Configuration ---
$SourceParent = "D:\Retro"           # Where your actual files are now
$DestParent   = "C:\RetroBat\roms"   # Where program expects them to be

# --- Logic ---
# Check if source exists
if (-not (Test-Path -Path $SourceParent)) {
    Write-Error "Source folder '$SourceParent' not found!"
    exit
}

# Get all subfolders in the source directory
$Folders = Get-ChildItem -Path $SourceParent -Directory

foreach ($Folder in $Folders) {
    $SourcePath = $Folder.FullName
    $FolderName = $Folder.Name
    $DestPath   = Join-Path -Path $DestParent -ChildPath $FolderName

    # Check if the destination already exists
    if (Test-Path -Path $DestPath) {
        Write-Warning "Skipping '$FolderName': A folder or link with this name already exists in '$DestParent'."
        Write-Host "    -> Action required: Manually delete '$DestPath' if you want to replace it with a link." -ForegroundColor Gray
    }
    else {
        # Create the Symbolic Link
        New-Item -ItemType SymbolicLink -Path $DestPath -Target $SourcePath | Out-Null
        Write-Host "Success: Linked '$FolderName'" -ForegroundColor Green
    }
}

Write-Host "`nAll operations complete." -ForegroundColor Cyan
pause
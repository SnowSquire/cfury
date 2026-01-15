# PowerShell script to check required tool versions
# Requirements: clang > 21, cmake > 4, ninja > 1.13

param(
    [switch]$Verbose = $false
)

$script:AllVersionsValid = $true

function Check-ToolVersion {
    param(
        [string]$ToolName,
        [string]$ToolCommand,
        [version]$MinimumVersion,
        [string]$VersionExtractPattern = "(\d+\.\d+)"
    )
    
    try {
        # Get the version output
        $output = Invoke-Expression "$ToolCommand 2>&1" | Out-String
        
        if ($Verbose) {
            Write-Host "  Raw output: $output" -ForegroundColor Gray
        }
        
        # Extract version using regex
        if ($output -match $VersionExtractPattern) {
            $versionString = $matches[1]
            $version = [version]$versionString
            
            Write-Host "[OK] $ToolName : v$version (required: >$MinimumVersion)" -ForegroundColor Green
            
            if ($version -lt $MinimumVersion) {
                Write-Host "  [WARN] Version is below minimum required version $MinimumVersion" -ForegroundColor Yellow
                $script:AllVersionsValid = $false
                return $false
            }
            return $true
        }
        else {
            Write-Host "[FAIL] $ToolName : Could not determine version" -ForegroundColor Red
            if ($Verbose) {
                Write-Host "  Output: $output" -ForegroundColor Gray
            }
            $script:AllVersionsValid = $false
            return $false
        }
    }
    catch {
        Write-Host "[FAIL] $ToolName : Not found or failed to execute" -ForegroundColor Red
        if ($Verbose) {
            Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Gray
        }
        $script:AllVersionsValid = $false
        return $false
    }
}

Write-Host ""
Write-Host "Checking required tool versions..." -ForegroundColor Cyan
Write-Host ""

# Check Clang version (requirement: > 21)
Check-ToolVersion -ToolName "Clang" `
                  -ToolCommand "clang --version" `
                  -MinimumVersion ([version]"21.0") `
                  -VersionExtractPattern "clang version (\d+\.\d+)"

# Check CMake version (requirement: > 4)
Check-ToolVersion -ToolName "CMake" `
                  -ToolCommand "cmake --version" `
                  -MinimumVersion ([version]"4.0") `
                  -VersionExtractPattern "cmake version (\d+\.\d+)"

# Check Ninja version (requirement: > 1.13)
Check-ToolVersion -ToolName "Ninja" `
                  -ToolCommand "ninja --version" `
                  -MinimumVersion ([version]"1.13") `
                  -VersionExtractPattern "(\d+\.\d+)"

# Summary
Write-Host ""
if ($script:AllVersionsValid) {
    Write-Host "[SUCCESS] All tools meet minimum version requirements!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "[FAILURE] One or more tools do not meet minimum version requirements" -ForegroundColor Red
    exit 1
}

Write
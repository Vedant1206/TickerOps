# AZ37: is the Azure stack healthy?  Run from TickerOps/: pwsh scripts/azure/check.ps1
$rg  = "tickerops-dev-rg"                                       # resource group
$aks = "tickerops-dev-aks"                                      # AKS cluster
$ns  = "tickerops-dev"                                          # Kubernetes namespace
$url = "http://tickerops-dev-vp1206.trafficmanager.net/health"  # public URL via Traffic Manager
$failed = 0                                                     # how many checks failed

# print one line per check and count failures
function Show-Result($name, $ok, $detail) {
    if ($ok) {
        Write-Host "PASS  $name ($detail)" -ForegroundColor Green
    } else {
        Write-Host "FAIL  $name ($detail)" -ForegroundColor Red
        $script:failed++  # $script: = change the variable outside this function
    }
}

# 1. resource group exists? (az prints "true" or "false")
$exists = az group exists --name $rg
Show-Result "resource group" ($exists -eq "true") $rg

# 2. AKS cluster running?
$power = az aks show --resource-group $rg --name $aks --query powerState.code -o tsv 2>$null
Show-Result "AKS cluster" ($power -eq "Running") "power: $power"

# 3. all app Pods ready? (JSON text → PowerShell object)
$deploy = kubectl get deployment tickerops -n $ns -o json | ConvertFrom-Json
$want  = $deploy.spec.replicas
$ready = [int]$deploy.status.readyReplicas  # [int] turns "missing" into 0
Show-Result "app Pods" ($ready -eq $want) "$ready/$want ready"

# 4. /health answers 200 through Traffic Manager?
try {
    $resp = Invoke-WebRequest -Uri $url -TimeoutSec 10 -SkipHttpErrorCheck
    Show-Result "/health" ($resp.StatusCode -eq 200) "HTTP $($resp.StatusCode)"
} catch {
    Show-Result "/health" $false "no answer: $($_.Exception.Message)"  # DNS or timeout
}

# exit code: 0 = all good, 1 = something failed (CI reads this)
if ($failed -gt 0) {
    Write-Host "$failed check(s) failed" -ForegroundColor Red
    exit 1
}
Write-Host "all checks passed" -ForegroundColor Green
exit 0
# ============================================================
# Camunda 8 - Manual Job Completer for Assignment Scenarios
# Completes all pending service task jobs with test variables
# Usage: .\complete-jobs.ps1
# ============================================================

$BASE_URL = "http://localhost:8080"

function Write-Step { param($msg) Write-Host "`n>> $msg" -ForegroundColor Cyan }
function Write-OK   { param($msg) Write-Host "  [OK]  $msg" -ForegroundColor Green }
function Write-Skip { param($msg) Write-Host "  [--]  $msg" -ForegroundColor Gray }
function Write-Fail { param($msg) Write-Host "  [ERR] $msg" -ForegroundColor Red }
function Write-Info { param($msg) Write-Host "  [>>]  $msg" -ForegroundColor Yellow }

$JOB_VARIABLES = @{
    # Scenario 1: Leave Approval
    "check-leave-balance"                    = '{"leaveBalance": 15, "requestedDays": 5}'
    "update-leave-balance"                   = '{"leaveBalanceUpdated": true, "newLeaveBalance": 10}'
    "send-approval-notification"             = '{"approvalEmailSent": true}'
    "send-rejection-notification"            = '{"rejectionEmailSent": true}'
    "send-insufficient-balance-notification" = '{"insufficientBalanceEmailSent": true}'

    # Scenario 2: Purchase Order
    "check-availability"         = '{"productAvailable": true, "stockCount": 42}'
    "process-payment"            = '{"paymentStatus": "success", "transactionId": "TXN-98765"}'
    "confirm-order"              = '{"orderConfirmed": true, "orderId": "ORD-20260816"}'
    "prepare-shipment"           = '{"shipmentPrepared": true, "trackingId": "SHIP-11223"}'
    "ship-order"                 = '{"shipped": true, "estimatedDelivery": "2026-08-19"}'
    "send-shipping-confirmation" = '{"shippingEmailSent": true}'
    "notify-out-of-stock"        = '{"outOfStockEmailSent": true}'
    "notify-payment-failure"     = '{"paymentFailureEmailSent": true}'

    # Scenario 3: IT Service Request
    "register-request"            = '{"ticketId": "INC-2026-001", "requestRegistered": true}'
    "check-severity"              = '{"severity": "low", "priorityLevel": 3}'
    "investigate-problem"         = '{"resolvableInternally": true, "rootCause": "Driver outdated"}'
    "fix-problem"                 = '{"problemFixed": true, "fixApplied": "Driver updated to v12.1"}'
    "escalate-to-external"        = '{"escalated": true, "externalTicketId": "EXT-5678"}'
    "update-request-status"       = '{"statusUpdated": true, "finalStatus": "RESOLVED"}'
    "send-resolution-notification" = '{"resolutionEmailSent": true}'
}

function Complete-JobType {
    param([string]$Type, [string]$Variables)
    try {
        $body = "{`"filter`": {`"type`": `"$Type`"}, `"page`": {`"limit`": 20}}"
        $result = Invoke-RestMethod -Uri "$BASE_URL/v2/jobs/search" -Method POST -ContentType "application/json" -Body $body -ErrorAction Stop
        $pending = $result.items | Where-Object { $_.state -in @("CREATED","ACTIVATABLE","ACTIVATED") }
        if ($pending.Count -eq 0) { Write-Skip "No pending jobs for '$Type'"; return 0 }
        $completed = 0
        foreach ($job in $pending) {
            try {
                Invoke-RestMethod -Uri "$BASE_URL/v2/jobs/$($job.jobKey)/completion" -Method POST -ContentType "application/json" -Body "{`"variables`": $Variables}" -ErrorAction Stop | Out-Null
                Write-OK "Job $($job.jobKey) completed  [type=$Type]"
                Write-Host "       vars: $Variables" -ForegroundColor DarkGray
                $completed++
            } catch {
                Write-Fail "Job $($job.jobKey) failed: $($_.Exception.Message)"
            }
        }
        return $completed
    } catch {
        Write-Fail "Search failed for '$Type': $($_.Exception.Message)"; return 0
    }
}

$totalCompleted = 0
$round = 0

Write-Host ""
Write-Host "========================================================" -ForegroundColor Magenta
Write-Host "   Camunda 8 Assignment - Auto Job Completer            " -ForegroundColor Magenta
Write-Host "   Scenarios: Leave Approval, Purchase Order, IT Req    " -ForegroundColor Magenta
Write-Host "========================================================" -ForegroundColor Magenta

do {
    $round++
    Write-Host "`n--------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host " Round $round - Scanning for pending jobs..." -ForegroundColor White
    Write-Host "--------------------------------------------------------" -ForegroundColor DarkGray
    $roundCompleted = 0

    Write-Step "Scenario 1 - Employee Leave Approval"
    foreach ($type in @("check-leave-balance","update-leave-balance","send-approval-notification","send-rejection-notification","send-insufficient-balance-notification")) {
        $vars = if ($JOB_VARIABLES.ContainsKey($type)) { $JOB_VARIABLES[$type] } else { '{}' }
        $roundCompleted += Complete-JobType -Type $type -Variables $vars
        Start-Sleep -Milliseconds 400
    }

    Write-Step "Scenario 2 - Online Purchase Order Processing"
    foreach ($type in @("check-availability","process-payment","confirm-order","prepare-shipment","ship-order","send-shipping-confirmation","notify-out-of-stock","notify-payment-failure")) {
        $vars = if ($JOB_VARIABLES.ContainsKey($type)) { $JOB_VARIABLES[$type] } else { '{}' }
        $roundCompleted += Complete-JobType -Type $type -Variables $vars
        Start-Sleep -Milliseconds 400
    }

    Write-Step "Scenario 3 - IT Service Request"
    foreach ($type in @("register-request","check-severity","investigate-problem","fix-problem","escalate-to-external","update-request-status","send-resolution-notification")) {
        $vars = if ($JOB_VARIABLES.ContainsKey($type)) { $JOB_VARIABLES[$type] } else { '{}' }
        $roundCompleted += Complete-JobType -Type $type -Variables $vars
        Start-Sleep -Milliseconds 400
    }

    $totalCompleted += $roundCompleted
    Write-Host "`n  Round $round done - $roundCompleted job(s) completed." -ForegroundColor White
    if ($roundCompleted -gt 0) { Write-Info "Waiting 2s for Zeebe to unlock next tasks..."; Start-Sleep -Seconds 2 }

} while ($roundCompleted -gt 0 -and $round -lt 8)

Write-Host ""
Write-Host "========================================================" -ForegroundColor Green
Write-Host "  DONE!  Total jobs completed: $totalCompleted" -ForegroundColor Green
Write-Host "========================================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Check results in Operate  -> http://localhost:8080/operate"  -ForegroundColor Cyan
Write-Host "  Check user tasks          -> http://localhost:8080/tasklist" -ForegroundColor Cyan
Write-Host ""

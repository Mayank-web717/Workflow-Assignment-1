# Test helper script to complete Camunda 8 service tasks with sample data
# Usage: .\complete-jobs.ps1

$BASE_URL = "http://localhost:8080"

$JOB_VARIABLES = @{
    "check-leave-balance"                  = '{"leaveBalance": 15, "requestedDays": 5}'
    "update-leave-balance"                 = '{"leaveBalanceUpdated": true, "newLeaveBalance": 10}'
    "send-approval-notification"           = '{"approvalEmailSent": true}'
    "send-rejection-notification"          = '{"rejectionEmailSent": true}'
    "send-insufficient-balance-notification" = '{"insufficientBalanceEmailSent": true}'

    "check-availability"         = '{"productAvailable": true, "stockCount": 42}'
    "process-payment"            = '{"paymentStatus": "success", "transactionId": "TXN-98765"}'
    "confirm-order"              = '{"orderConfirmed": true, "orderId": "ORD-20260816"}'
    "prepare-shipment"           = '{"shipmentPrepared": true, "trackingId": "SHIP-11223"}'
    "ship-order"                 = '{"shipped": true, "estimatedDelivery": "2026-08-19"}'
    "send-shipping-confirmation" = '{"shippingEmailSent": true}'
    "notify-out-of-stock"        = '{"outOfStockEmailSent": true}'
    "notify-payment-failure"     = '{"paymentFailureEmailSent": true}'

    "register-request"            = '{"ticketId": "INC-2026-001", "requestRegistered": true}'
    "check-severity"              = '{"severity": "low", "priorityLevel": 3}'
    "investigate-problem"         = '{"resolvableInternally": true, "rootCause": "Driver outdated"}'
    "fix-problem"                 = '{"problemFixed": true, "fixApplied": "Driver updated"}'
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
        if ($pending.Count -eq 0) { return 0 }
        $completed = 0
        foreach ($job in $pending) {
            try {
                Invoke-RestMethod -Uri "$BASE_URL/v2/jobs/$($job.jobKey)/completion" -Method POST -ContentType "application/json" -Body "{`"variables`": $Variables}" -ErrorAction Stop | Out-Null
                Write-Host "Completed job $($job.jobKey) [$Type]" -ForegroundColor Green
                $completed++
            } catch {
                Write-Host "Failed job $($job.jobKey): $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        return $completed
    } catch {
        return 0
    }
}

$total = 0
for ($i = 1; $i -le 6; $i++) {
    $count = 0
    foreach ($key in $JOB_VARIABLES.Keys) {
        $count += Complete-JobType -Type $key -Variables $JOB_VARIABLES[$key]
    }
    $total += $count
    if ($count -eq 0) { break }
    Start-Sleep -Seconds 1
}

Write-Host "Completed $total job(s)." -ForegroundColor Yellow

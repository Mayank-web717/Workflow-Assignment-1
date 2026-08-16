# Workflow Automation - BPMN 2.0 Process Models (Camunda 8)

This repository contains BPMN 2.0 workflow models for three standard organizational scenarios, designed and tested for deployment on **Camunda 8 (Zeebe engine)**.

---

## 📌 Repository Contents

| File | Scenario Name | Platform | Description |
|---|---|---|---|
| [`scenario1-leave-approval.bpmn`](scenario1-leave-approval.bpmn) | Employee Leave Approval | Camunda 8 | Handles leave requests, balance verification, manager review, and balance updates. |
| [`scenario2-purchase-order.bpmn`](scenario2-purchase-order.bpmn) | Online Purchase Order Processing | Camunda 8 | Automates inventory check, payment processing, order confirmation, fulfillment, and shipping notification. |
| [`scenario3-it-service-request.bpmn`](scenario3-it-service-request.bpmn) | IT Service Request | Camunda 8 | Manages IT ticket submission, severity assessment, technician routing, resolution, and notification. |
| [`complete-jobs.ps1`](complete-jobs.ps1) | Test Helper Script | PowerShell | Auto-completes Zeebe service task jobs with test data for quick validation. |

---

## 📑 Scenario Descriptions & Process Flows

### 1. Scenario 1: Employee Leave Approval Process (`scenario1-leave-approval.bpmn`)
* **Objective**: Automate employee leave applications while maintaining control over leave balances and management approvals.
* **Process Flow**:
  1. **Start Event**: Employee submits a leave request specifying requested days.
  2. **Check Leave Balance** *(Service Task)*: System queries the database for available leave balance.
  3. **Sufficient Balance?** *(Exclusive Gateway)*:
     - **If Insufficient**: Triggers *Send Insufficient-Balance Notification* *(Service Task)* and terminates at *Insufficient Balance* End Event.
     - **If Sufficient**: Routes to *Send to Manager* *(User Task)* for review.
  4. **Manager Decision?** *(Exclusive Gateway)*:
     - **If Approved**: Executes *Update Balance* *(Service Task)* $\rightarrow$ *Send Approval Notification* *(Service Task)* $\rightarrow$ *Approved* End Event.
     - **If Rejected**: Executes *Send Rejection Notification* *(Service Task)* $\rightarrow$ *Rejected* End Event.

---

### 2. Scenario 2: Online Purchase Order Processing (`scenario2-purchase-order.bpmn`)
* **Objective**: Streamline e-commerce order processing from placement through payment to physical shipping.
* **Process Flow**:
  1. **Start Event**: Customer places an order.
  2. **Check Availability** *(Service Task)*: System verifies inventory stock.
  3. **Product Available?** *(Exclusive Gateway)*:
     - **If Unavailable**: Triggers *Notify Out of Stock* *(Service Task)* $\rightarrow$ *Out of Stock* End Event.
     - **If Available**: Proceed to *Process Payment* *(Service Task)*.
  4. **Payment Successful?** *(Exclusive Gateway)*:
     - **If Failed**: Triggers *Notify Payment Failure* *(Service Task)* $\rightarrow$ *Payment Failed* End Event.
     - **If Success**: Executes *Confirm Order* *(Service Task)* $\rightarrow$ *Prepare Shipment* *(Service Task)* $\rightarrow$ *Ship Order* *(Service Task)* $\rightarrow$ *Send Shipping Confirmation* *(Service Task)* $\rightarrow$ *Completed* End Event.

---

### 3. Scenario 3: IT Service Request (`scenario3-it-service-request.bpmn`)
* **Objective**: Classify and route internal IT issues to appropriate support tiers based on severity.
* **Process Flow**:
  1. **Start Event**: Employee reports an IT issue.
  2. **Submit Request** *(User Task)*: Employee completes the ticket form.
  3. **Register Request & Check Severity** *(Service Tasks)*: System logs ticket and assesses severity.
  4. **Severity Level?** *(Exclusive Gateway)*:
     - **Low Severity**: Routes to *Assign Support Technician* *(User Task)*.
     - **High Severity**: Routes to *Assign Senior Technician* *(User Task)*.
  5. **Investigate Problem** *(Service Task)*: Assigned technician evaluates the issue.
  6. **Resolvable Internally?** *(Exclusive Gateway)*:
     - **Yes**: Executes *Fix Problem* *(Service Task)*.
     - **No**: Executes *Escalate to External Provider* *(Service Task)*.
  7. **Wrap-up**: Executes *Update Request Status* *(Service Task)* $\rightarrow$ *Send Resolution Notification* *(Service Task)* $\rightarrow$ *Request Resolved* End Event.

---

## 🛠️ Technical Details & Camunda 8 Compliance

All models comply with Camunda 8 (Zeebe) execution specifications:
* **Execution Platform**: `modeler:executionPlatform="Camunda Cloud"` (Version `8.8.0` / `8.7.0`)
* **Expression Language**: Standard **FEEL** syntax (`= variable = "value"`, `= leaveBalance >= requestedDays`)
* **Task Definitions**: Every service task contains a unique `zeebe:taskDefinition type="..."` binding for Zeebe job workers.
* **User Tasks**: Configured with `zeebe:userTask` and candidate group assignments for Camunda Tasklist integration.
* **XML Schema**: Valid BPMN 2.0 XML schema with full visual layout coordinates (`bpmndi:BPMNDiagram`).

---

## 🚀 How to Run & Test

1. **Open in Camunda Modeler**:
   - Download [Camunda Modeler 5.x+](https://camunda.com/download/modeler/).
   - Open any of the `.bpmn` files.
2. **Deploy to Local Camunda 8**:
   - Start Camunda 8 (e.g., `c8run`).
   - Click the **Deploy** rocket icon 🚀 in Camunda Modeler and set endpoint to `http://localhost:8080`.
3. **Automated Testing**:
   - Run the helper script to auto-complete service tasks with test variables:
     ```powershell
     .\complete-jobs.ps1
     ```
   - Monitor live process execution at **[http://localhost:8080/operate](http://localhost:8080/operate)**.
   - Access user tasks at **[http://localhost:8080/tasklist](http://localhost:8080/tasklist)**.

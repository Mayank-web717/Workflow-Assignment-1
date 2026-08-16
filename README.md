# Workflow Automation - Assignment 1
**Course:** Workflow Automation & Process Modeling  
**Repository:** [Workflow-Assignment-1](https://github.com/Mayank-web717/Workflow-Assignment-1)  
**Platform:** Camunda Modeler / Camunda 8 (Zeebe)

## Overview
This repository contains BPMN 2.0 process models created for Assignment 1. The assignment covers three distinct organizational workflows, designed and configured for Camunda 8 execution:
1. **Employee Leave Approval** (`scenario1-leave-approval.bpmn`)
2. **Online Purchase Order Processing** (`scenario2-purchase-order.bpmn`)
3. **IT Service Request Management** (`scenario3-it-service-request.bpmn`)

---

## Process Scenarios & Diagrams

### Scenario 1: Employee Leave Approval (`scenario1-leave-approval.bpmn`)

![Scenario 1 - Employee Leave Approval BPMN Diagram](images/scenario1-leave-approval.png)

* **Goal:** Handle employee leave applications with automated balance checks and manager approvals.
* **Workflow:**
  1. Employee submits a leave request.
  2. **Check Leave Balance** (Service Task): Queries current leave balance.
  3. **Sufficient Balance?** (Exclusive Gateway):
     - *Insufficient*: Triggers an insufficient balance notification and ends process.
     - *Sufficient*: Sends request to manager for review (User Task).
  4. **Manager Decision?** (Exclusive Gateway):
     - *Approved*: Updates leave balance in DB, sends approval email, and completes.
     - *Rejected*: Sends rejection email and completes.

---

### Scenario 2: Online Purchase Order (`scenario2-purchase-order.bpmn`)

![Scenario 2 - Online Purchase Order BPMN Diagram](images/scenario2-purchase-order.png)

* **Goal:** Automate e-commerce fulfillment from order placement to shipping notification.
* **Workflow:**
  1. Customer places an order.
  2. **Check Availability** (Service Task): Verifies stock level.
  3. **Product Available?** (Exclusive Gateway):
     - *Unavailable*: Sends out-of-stock notification and terminates.
     - *Available*: Initiates payment processing.
  4. **Payment Successful?** (Exclusive Gateway):
     - *Failed*: Sends payment failure notification and terminates.
     - *Success*: Confirms order, prepares shipment, dispatches order, and sends tracking email.

---

### Scenario 3: IT Service Request (`scenario3-it-service-request.bpmn`)

![Scenario 3 - IT Service Request BPMN Diagram](images/scenario3-it-service-request.png)

* **Goal:** Manage internal IT support tickets with tier-based routing and escalation.
* **Workflow:**
  1. Employee submits IT problem report.
  2. System registers ticket and evaluates issue severity.
  3. **Severity Level?** (Exclusive Gateway):
     - *Low*: Assigns to Support Technician (User Task).
     - *High*: Assigns to Senior Technician (User Task).
  4. Technician investigates the issue.
  5. **Resolvable Internally?** (Exclusive Gateway):
     - *Yes*: Technician applies internal fix.
     - *No*: Escalates issue to external service provider.
  6. Updates ticket status, sends resolution notification to employee, and closes ticket.

---

## Technical Setup & Camunda 8 Configuration
* **Target Engine:** Camunda Cloud / Camunda 8 (Zeebe)
* **Expression Language:** FEEL syntax (`= leaveBalance >= requestedDays`, `= managerDecision = "approved"`)
* **Service Tasks:** Configured with specific `zeebe:taskDefinition` worker types.
* **User Tasks:** Configured with `zeebe:userTask` and candidate group assignments.

## How to Open and Run
1. Open [Camunda Modeler](https://camunda.com/download/modeler/) (v5.x or later).
2. Open any `.bpmn` file from the repository.
3. Deploy to local Camunda 8 instance at `http://localhost:8080`.

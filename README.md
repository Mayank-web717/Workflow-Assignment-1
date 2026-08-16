# Workflow Automation Assignment — BPMN Models

This repository contains three BPMN 2.0 process models built in Camunda Modeler, covering leave approval, purchase order processing, and IT service request handling.

## Repository Structure

```
├── scenario1-leave-approval.bpmn
├── scenario2-purchase-order.bpmn
├── scenario3-it-service-request.bpmn
└── README.md
```

---

## Scenario 1: Employee Leave Approval

**File:** `scenario1-leave-approval.bpmn`

**Description:**
An employee submits a leave request through the HR system. The system first checks whether the employee has sufficient leave balance.

- If the balance is **insufficient**, the process ends immediately with an insufficient-balance notification.
- If the balance is **sufficient**, the request is routed to the manager for approval.
  - If the manager **approves**, the system updates the leave balance and sends an approval notification.
  - If the manager **rejects**, the system sends a rejection notification.

**BPMN elements used:**
- 1 Start Event (Leave Request Submitted)
- 5 Tasks (Check Leave Balance, Send to Manager, Update Balance, Send Approval, Send Rejection, Send Insufficient-Balance Notification)
- 2 Exclusive Gateways (Sufficient Balance?, Manager Decision?)
- 3 End Events (Approved, Rejected, Insufficient Balance)

**Why this model fits the process:** Each decision point in the written scenario (balance check, manager approval) is a binary yes/no fork, which maps directly to an Exclusive Gateway. Each distinct outcome described in the requirements terminates in its own End Event, so the process reviewer can immediately see which of the three business outcomes occurred.

---

## Scenario 2: Online Purchase Order Processing

**File:** `scenario2-purchase-order.bpmn`

**Description:**
A customer places an order. The system checks product availability.

- If the product is **unavailable**, the customer is notified and the process ends.
- If **available**, the system processes payment.
  - If payment **fails**, the customer is notified and the process ends.
  - If payment **succeeds**, the order is confirmed, the product is prepared, shipped, and a shipping confirmation is sent to the customer before the process ends successfully.

**BPMN elements used:**
- 1 Start Event (Customer Places Order)
- 8 Tasks (Check Availability, Process Payment, Confirm Order, Prepare Shipment, Ship Order, Send Shipping Confirmation, Notify Out of Stock, Notify Payment Failure)
- 2 Exclusive Gateways (Product Available?, Payment Successful?)
- 3 End Events (Completed, Out of Stock, Payment Failed)

**Why this model fits the process:** The scenario explicitly calls out "multiple process paths" and two early-exit conditions (stock, payment). Modeling these as two sequential Exclusive Gateways keeps the happy path linear and readable while still capturing both failure exits accurately, matching the numbered steps in the brief one-to-one.

---

## Scenario 3: IT Service Request

**File:** `scenario3-it-service-request.bpmn`

**Description:**
An employee reports an IT problem. The help desk registers the request and checks its severity.

- **Low severity** requests are assigned to a support technician.
- **High severity** requests are assigned to a senior technician.

Either technician investigates the problem:
- If it **can be resolved internally**, the technician fixes it.
- If it **cannot**, the technician escalates it to the external service provider.

After resolution (fixed or escalated), the help desk updates the request status and the employee receives a resolution notification.

**BPMN elements used:**
- 1 Start Event (Employee Reports IT Problem)
- 8 Tasks (Submit Request, Register Request, Check Severity, Assign Support Technician, Assign Senior Technician, Fix Problem, Escalate, Update Status, Send Resolution Notification)
- 2 diverging Exclusive Gateways (Severity Level?, Resolvable Internally?) + 2 converging Exclusive Gateways to merge the alternative paths back into a single flow
- 1 End Event (Request Resolved)

**Why this model fits the process:** This scenario has two independent alternative-path forks (severity routing, then resolution routing) that both need to rejoin the main flow before the shared closing steps (update status, notify employee). Using converging Exclusive Gateways after each fork keeps the model logically correct — both branches lead to exactly one End Event — while making the alternative paths explicit and easy to trace, as required by the brief.

---

## Tools Used

- **Camunda Modeler** (desktop) — used to author, validate, and export all `.bpmn` files.
- Each `.bpmn` file is a standard BPMN 2.0 XML file and can be opened directly in Camunda Modeler, Camunda Web Modeler, or any BPMN 2.0–compliant tool.

## How to Review

1. Clone this repository.
2. Open each `.bpmn` file in Camunda Modeler.
3. Use the Modeler's built-in validation (bottom-left status bar) to confirm there are no syntax/model errors.
4. Walk each diagram left to right — the happy path runs along the top row, alternative/failure paths branch below.

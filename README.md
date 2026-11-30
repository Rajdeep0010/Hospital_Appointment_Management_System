# Hospital Appointment Management System

## Project Description

The **Hospital Appointment Management System** is a MySQL database project for managing hospital departments, doctors, patients, appointments, and bills.

It uses relational tables, primary and foreign keys, indexes, triggers, stored procedures, and views to support the appointment workflow. Stored procedures handle booking, confirmation, cancellation, and payment recording. Triggers enforce appointment rules, calculate bills, create bills after confirmation, and apply the configured cancellation refund logic.

## Features

- Manage departments and doctor information.
- Store patient identity and contact details.
- Book appointments through a stored procedure.
- Validate doctor availability, working hours, weekly off, appointment slots, overlapping appointments, and daily limits.
- Confirm and cancel appointments.
- Automatically create bills when appointments are confirmed.
- Apply appointment-type pricing:
  - `REGULAR`: standard consultation fee.
  - `FOLLOW_UP`: 50% discount.
  - `EMERGENCY`: 25% additional charge.
- Record payment mode and payment status.
- Apply cancellation refund/void logic.
- View today's appointment schedule and doctor workload.

## Technology

- Database: MySQL
- Language: SQL

## Database Tables

| Table | Purpose |
|---|---|
| `departments` | Department names and floor numbers. |
| `doctors` | Doctor details, department, consultation fee, shift, slot duration, daily limit, weekly off, and active status. |
| `patients` | Patient identity and contact information. |
| `appointments` | Appointment timing, type, status, and cancellation details. |
| `bills` | Consultation charges, adjustments, payment details, and refunds. |

### Relationships

- One department can have multiple doctors.
- Each doctor belongs to a department.
- A patient can have multiple appointments.
- Each appointment belongs to one patient and one doctor.
- Each bill belongs to one appointment; `bills.appointment_id` is unique.

## Database Objects

### Indexes

- `idx_appt_doctor_status_start`
- `idx_appt_patient_status_start`
- `idx_bills_payment_status`

### Triggers

| Trigger | Purpose |
|---|---|
| `check_appointment` | Validates doctor existence and active status, past dates, weekly off, working hours, slot boundaries, overlapping appointments, and daily appointment limits. It calculates the appointment end time. |
| `trg_appt_before_update` | Prevents changing the patient, doctor, or appointment time and restricts status transitions. |
| `calculate_bill` | Calculates the bill amount and requires the appointment to be confirmed. |
| `trg_appt_after_update` | Creates a bill on confirmation and applies refund/void logic on cancellation. |

### Stored Procedures

| Procedure | Purpose |
|---|---|
| `book_appointment` | Finds an active doctor using department and doctor email, finds or registers the patient using government ID details, and books the appointment. |
| `confirm_appointment` | Confirms a booked appointment. The trigger creates its bill. |
| `cancel_appointment` | Cancels a booked or confirmed appointment and records the reason and cancellation time. |
| `record_payment` | Marks an unpaid bill as paid and records the payment mode. |

### Views

| View | Purpose |
|---|---|
| `v_today_schedule` | Displays appointments scheduled for the current date, including patient, doctor, department, time, and status. |
| `v_doctor_workload` | Displays the total number of appointments associated with each doctor. |

## Setup and Execution

1. Open the SQL script in MySQL Workbench or another MySQL client.
2. Execute the script from the beginning so the database objects are created in the intended order.
3. **Important:** The script begins with `DROP DATABASE IF EXISTS hospital_db;`. This deletes an existing database named `hospital_db` and its data. Back up any data you need before running it.
4. Run the demo statements after the tables, triggers, and procedures have been created.
5. Run the view queries to inspect the schedule and doctor workload.
6. Run error-test statements individually to observe the validation messages.

## Example Usage

### Book an appointment

```sql
CALL book_appointment(
    'Rohan Das', 'DEMO_ID', 'DEMO1001',
    '9000000001', 'rohan@example.com',
    'Cardiology', 'amit@hospital.com',
    '2026-12-01 10:00:00', 'FOLLOW_UP'
);
```

### Confirm an appointment

```sql
CALL confirm_appointment(1);
```

A bill is automatically created when the appointment changes from `BOOKED` to `CONFIRMED`.

### Record payment

```sql
CALL record_payment(1, 'UPI');
```

### Cancel an appointment

```sql
CALL cancel_appointment(1, 'Patient requested cancellation');
```

### Display the views

```sql
SELECT * FROM v_today_schedule;
SELECT * FROM v_doctor_workload;
```

The example appointment ID assumes that the corresponding appointment exists.

## Business Rules

- New bookings through the procedure require an active doctor.
- Appointments cannot be booked in the past.
- Appointments must fit within the doctor's working hours and configured slot boundaries.
- A doctor or patient cannot have overlapping `BOOKED` or `CONFIRMED` appointments.
- The doctor's daily appointment limit and configured weekly off are enforced.
- Appointment time, doctor, and patient cannot be changed through an appointment update; cancel and rebook instead.
- Allowed status transitions are `BOOKED` to `CONFIRMED` or `CANCELLED`, and `CONFIRMED` to `COMPLETED` or `CANCELLED`.
- A bill can be created only for a confirmed appointment.
- On cancellation, a paid bill is marked `REFUNDED` and 50% of its net amount is recorded as the refund. An unpaid bill is marked `VOID`.

## Notes and Limitations

- The booking procedure identifies the doctor using the department name and doctor email; the email is used to find the unique `doctor_id`.
- `v_today_schedule` shows only appointments for the current date and may return no rows if none are scheduled.
- The supplied demo uses fixed sample dates and appointment IDs. These depend on database state and must be adjusted when rerunning the demo.
- Refund handling updates database records; it does not transfer money or connect to a payment gateway.
- The original SQL column names are retained, including `consulatation_fee`, `appoinment_id`, `net_ammount`, and `refund_ammount`.

## Possible Future Improvements

- Select doctors by `doctor_id` in the booking workflow instead of requiring an email address.
- Add appointment search by date, department, doctor, and status.
- Add stronger validation for patient details and payment modes.
- Add user accounts and role-based permissions.
- Build an application interface and integrate a payment gateway.
- Create automated tests that do not depend on fixed IDs or hard-coded dates.

## Project Summary

This project demonstrates relational database design and MySQL features such as constraints, indexes, triggers, stored procedures, and views in a hospital appointment and billing workflow.

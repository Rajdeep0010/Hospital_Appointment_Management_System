-- Deno
USE hospital_db;

-- CASE 1: Follow-up visit (fee 800, 50% off)
CALL book_appointment('Rohan Das','DEMO_ID','DEMO1001','9000000001',
     'rohan@example.com','Cardiology','amit@hospital.com',
     '2026-12-01 10:00:00','FOLLOW_UP');

select * from appointments;

CALL confirm_appointment(1);
select * from appointments;
SELECT * FROM bills;                 -- 800 / -400 / 400 / UNPAID

CALL record_payment(1, 'UPI');

UPDATE appointments
SET appt_status = 'COMPLETED'
WHERE appoinment_id = 1;

select * from patients;
select * from appointments;
select * from bills;
-- CASE 2: Pay, then cancel (fee 900, refund 450)
CALL book_appointment('Priya Roy','DEMO_ID','DEMO1002','9000000002',
     'priya@example.com','Neurology','rahul@hospital.com',
     '2026-12-02 11:00:00','REGULAR');

CALL confirm_appointment(2);
CALL record_payment(2, 'CARD');
CALL cancel_appointment(2, 'Patient requested cancellation');

SELECT * FROM bills WHERE bill_id = 2;   -- REFUNDED, refund 450


-- CASE 3: Emergency (fee 600, +25%)
CALL book_appointment('Amit Sen','DEMO_ID','DEMO1003','9000000003',
     'amit@example.com','Orthopedics','neha@hospital.com',
     '2026-12-02 10:30:00','EMERGENCY');

CALL confirm_appointment(3);
SELECT * FROM bills WHERE bill_id = 3;

select * from v_today_schedule;
select * from v_doctor_workload;

select * from appointments;
CALL book_appointment('Amit Roy','DEMO_ID','DEMO1004','9000000004',
     'amitroy@example.com','Orthopedics','neha@hospital.com',
     '2026-11-30 11:30:00','REGULAR');

UPDATE appointments
SET appt_status = 'BOOKED'
WHERE appoinment_id = 1;

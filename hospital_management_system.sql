
-- DROP TABLES WITH CASCADE CONSTRAINTS
DROP TABLE Bill_Item CASCADE CONSTRAINTS;
DROP TABLE Billing CASCADE CONSTRAINTS;
DROP TABLE Prescription CASCADE CONSTRAINTS;
DROP TABLE Medicine CASCADE CONSTRAINTS;
DROP TABLE Treatment CASCADE CONSTRAINTS;
DROP TABLE Appointment CASCADE CONSTRAINTS;
DROP TABLE Admission CASCADE CONSTRAINTS;
DROP TABLE Room CASCADE CONSTRAINTS;
DROP TABLE Ward CASCADE CONSTRAINTS;
DROP TABLE Department CASCADE CONSTRAINTS;
DROP TABLE Nurse CASCADE CONSTRAINTS;
DROP TABLE Doctor CASCADE CONSTRAINTS;
DROP TABLE Patient CASCADE CONSTRAINTS;
DROP TABLE Employee CASCADE CONSTRAINTS;
DROP TABLE Person CASCADE CONSTRAINTS;


-- Person (Base for Auth)
CREATE TABLE Person (
    person_id NUMBER(5) PRIMARY KEY,
    name VARCHAR2(60) NOT NULL,
    email VARCHAR2(60) UNIQUE NOT NULL,
    phone VARCHAR2(15),
    password VARCHAR2(60) NOT NULL,
    role VARCHAR2(20) DEFAULT 'USER'
);

-- Employee (parent entity for Doctor and Nurse)
CREATE TABLE Employee
(
    emp_id NUMBER(5) PRIMARY KEY,
    name VARCHAR2(60) NOT NULL,
    phone VARCHAR2(15),
    person_id NUMBER(5),
    CONSTRAINT fk_emp_person FOREIGN KEY (person_id) REFERENCES Person(person_id) ON DELETE CASCADE
);

-- Nurse (IS-A Employee)
CREATE TABLE Nurse (
    id NUMBER(5) PRIMARY KEY,
    grade VARCHAR2(20),
    certifications VARCHAR2(100),
    emp_id NUMBER(5) NOT NULL,
    CONSTRAINT fk_nurse_emp FOREIGN KEY (emp_id)
        REFERENCES Employee(emp_id) ON DELETE CASCADE
);

-- Doctor (IS-A Employee)
CREATE TABLE Doctor (
    doc_id NUMBER(5) PRIMARY KEY,
    specialization VARCHAR2(60),
    license_no VARCHAR2(30),
    emp_id NUMBER(5) NOT NULL,
    dept_id NUMBER(5),
    CONSTRAINT fk_doctor_emp FOREIGN KEY (emp_id)
        REFERENCES Employee(emp_id) ON DELETE CASCADE
);

-- Patient
CREATE TABLE Patient
(
    patient_id NUMBER(5) PRIMARY KEY,
    phone VARCHAR2(15),
    blood_type VARCHAR2(5),
    DOB DATE,
    insurance VARCHAR2(40),
    person_id NUMBER(5),
    CONSTRAINT fk_pat_person FOREIGN KEY (person_id) REFERENCES Person(person_id) ON DELETE CASCADE
);

-- Department
CREATE TABLE Department
(
    dept_id NUMBER(5) PRIMARY KEY,
    dept_name VARCHAR2(60) NOT NULL,
    location VARCHAR2(60),
    phone VARCHAR2(15),
    status VARCHAR2(20)
);

-- Add FK on Doctor.dept_id now that Department exists
ALTER TABLE Doctor
    ADD CONSTRAINT fk_doctor_dept FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id) ON DELETE SET NULL;

-- Ward
CREATE TABLE Ward
(
    ward_id NUMBER(5) PRIMARY KEY,
    ward_name VARCHAR2(60) NOT NULL,
    ward_type VARCHAR2(30),
    total_beds NUMBER(4),
    avail_beds NUMBER(4),
    dept_id NUMBER(5),
    CONSTRAINT fk_ward_dept FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id) ON DELETE SET NULL
);

-- Room
CREATE TABLE Room (
    room_id NUMBER(5) PRIMARY KEY,
    room_no VARCHAR2(10) NOT NULL,
    room_type VARCHAR2(30),
    status VARCHAR2(20),
    ward_id NUMBER(5),
    CONSTRAINT fk_room_ward FOREIGN KEY (ward_id)
        REFERENCES Ward(ward_id) ON DELETE CASCADE
);

-- Appointment
CREATE TABLE Appointment (
    appt_id NUMBER(5) PRIMARY KEY,
    appt_date DATE NOT NULL,
    appt_time VARCHAR2(10),
    reason VARCHAR2(100),
    status VARCHAR2(20),
    doc_id NUMBER(5),
    patient_id NUMBER(5),
    CONSTRAINT fk_appt_doc FOREIGN KEY (doc_id)
        REFERENCES Doctor(doc_id) ON DELETE SET NULL,
    CONSTRAINT fk_appt_pat FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON DELETE CASCADE
);

-- Admission
CREATE TABLE Admission (
    admit_id NUMBER(5) PRIMARY KEY,
    admit_date DATE NOT NULL,
    discharge DATE,
    reason VARCHAR2(100),
    status VARCHAR2(20),
    patient_id NUMBER(5),
    room_id NUMBER(5),
    appt_id NUMBER(5),
    CONSTRAINT fk_adm_pat  FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON DELETE CASCADE ,
    CONSTRAINT fk_adm_room FOREIGN KEY
(room_id)
        REFERENCES Room
(room_id) ON DELETE SET NULL
,
    CONSTRAINT fk_adm_appt FOREIGN KEY
(appt_id)
        REFERENCES Appointment
(appt_id) ON DELETE SET NULL
);

-- Treatment
CREATE TABLE Treatment (
    treatment_id NUMBER(5) PRIMARY KEY,
    status VARCHAR2(20),
    admit_id NUMBER(5),
    doc_id NUMBER(5),
    CONSTRAINT fk_treat_adm FOREIGN KEY (admit_id)
        REFERENCES Admission(admit_id) ON DELETE CASCADE,
    CONSTRAINT fk_treat_doc FOREIGN KEY
(doc_id)
        REFERENCES Doctor
(doc_id) ON
DELETE
SET NULL
);

-- Medicine
CREATE TABLE Medicine
(
    med_id NUMBER(5) PRIMARY KEY,
    med_name VARCHAR2(60) NOT NULL,
    unit_price NUMBER(8,2),
    stock NUMBER(6),
    category VARCHAR2(40)
);

-- Prescription
CREATE TABLE Prescription (
    pres_id NUMBER(5) PRIMARY KEY,
    pres_date DATE NOT NULL,
    dosage VARCHAR2(60),
    duration VARCHAR2(30),
    freq VARCHAR2(30),
    treatment_id NUMBER(5),
    med_id NUMBER(5),
    CONSTRAINT fk_pres_treat FOREIGN KEY (treatment_id)
        REFERENCES Treatment(treatment_id) ON DELETE CASCADE,
    CONSTRAINT fk_pres_med FOREIGN KEY
(med_id)
        REFERENCES Medicine
(med_id) ON
DELETE
SET NULL
);

-- Billing
CREATE TABLE Billing (
    bill_id NUMBER(5) PRIMARY KEY,
    total_amt NUMBER(10,2),
    pay_status VARCHAR2(20),
    patient_id NUMBER(5),
    admit_id NUMBER(5),
    CONSTRAINT fk_bill_pat FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_bill_adm FOREIGN KEY
(admit_id)
        REFERENCES Admission
(admit_id) ON
DELETE
SET NULL
);

-- Bill_Item
CREATE TABLE Bill_Item (
    item_id NUMBER(5) PRIMARY KEY,
    item_type VARCHAR2(40),
    description VARCHAR2(100),
    qty NUMBER(4),
    subtotal NUMBER(8,2),
    bill_id NUMBER(5),
    CONSTRAINT fk_bitem_bill FOREIGN KEY (bill_id)
        REFERENCES Billing(bill_id) ON DELETE CASCADE
);


-- ============================================================
-- SECTION 3: INSERT DATA (minimum 15 rows per table)
-- ============================================================

-- --- Person ---
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (1, 'System Admin', 'admin@care.com', '0300-0000000', 'admin', 'ADMIN');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (2, 'Ali Raza', 'ali@care.com', '0301-1111111', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (3, 'Sara Khan', 'sara@care.com', '0302-2222222', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (4, 'Usman Tariq', 'usman@care.com', '0303-3333333', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (5, 'Hina Malik', 'hina@care.com', '0304-4444444', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (6, 'Bilal Ahmed', 'bilal@care.com', '0305-5555555', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (7, 'Amna Iqbal', 'amna@care.com', '0306-6666666', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (8, 'Zain Ul Abideen', 'zain@care.com', '0307-7777777', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (9, 'Farah Naz', 'farah@care.com', '0308-8888888', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (10, 'Kamran Javed', 'kamran@care.com', '0309-9999999', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (11, 'Nadia Hussain', 'nadia@care.com', '0310-1010101', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (12, 'Tariq Mehmood', 'tariq@care.com', '0311-1111222', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (13, 'Sana Baig', 'sana.b@care.com', '0312-1212121', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (14, 'Omer Farooq', 'omer@care.com', '0313-1313131', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (15, 'Rabia Saleem', 'rabia@care.com', '0314-1414141', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (16, 'Faisal Nawaz', 'faisal@care.com', '0315-1515151', 'password', 'EMPLOYEE');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (17, 'Mehwish Arif', 'mehwish@care.com', '0316-1616161', 'password', 'EMPLOYEE');

-- Patients
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (18, 'Patient One', 'patient@care.com', '0320-0000001', 'patient', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (19, 'Patient Two', 'p2@care.com', '0320-0000002', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (20, 'Patient Three', 'p3@care.com', '0320-0000003', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (21, 'Patient Four', 'p4@care.com', '0320-0000004', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (22, 'Patient Five', 'p5@care.com', '0320-0000005', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (23, 'Patient Six', 'p6@care.com', '0320-0000006', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (24, 'Patient Seven', 'p7@care.com', '0320-0000007', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (25, 'Patient Eight', 'p8@care.com', '0320-0000008', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (26, 'Patient Nine', 'p9@care.com', '0320-0000009', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (27, 'Patient Ten', 'p10@care.com', '0320-0000010', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (28, 'Patient Eleven', 'p11@care.com', '0320-0000011', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (29, 'Patient Twelve', 'p12@care.com', '0320-0000012', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (30, 'Patient Thirteen', 'p13@care.com', '0320-0000013', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (31, 'Patient Fourteen', 'p14@care.com', '0320-0000014', 'password', 'USER');
INSERT INTO Person (person_id, name, email, phone, password, role) VALUES (32, 'Patient Fifteen', 'p15@care.com', '0320-0000015', 'password', 'USER');

-- --- Employee ---
INSERT INTO Employee VALUES (1, 'Ali Raza', '0301-1111111', 2);
INSERT INTO Employee VALUES (2, 'Sara Khan', '0302-2222222', 3);
INSERT INTO Employee VALUES (3, 'Usman Tariq', '0303-3333333', 4);
INSERT INTO Employee VALUES (4, 'Hina Malik', '0304-4444444', 5);
INSERT INTO Employee VALUES (5, 'Bilal Ahmed', '0305-5555555', 6);
INSERT INTO Employee VALUES (6, 'Amna Iqbal', '0306-6666666', 7);
INSERT INTO Employee VALUES (7, 'Zain Ul Abideen', '0307-7777777', 8);
INSERT INTO Employee VALUES (8, 'Farah Naz', '0308-8888888', 9);
INSERT INTO Employee VALUES (9, 'Kamran Javed', '0309-9999999', 10);
INSERT INTO Employee VALUES (10, 'Nadia Hussain', '0310-1010101', 11);
INSERT INTO Employee VALUES (11, 'Tariq Mehmood', '0311-1111222', 12);
INSERT INTO Employee VALUES (12, 'Sana Baig', '0312-1212121', 13);
INSERT INTO Employee VALUES (13, 'Omer Farooq', '0313-1313131', 14);
INSERT INTO Employee VALUES (14, 'Rabia Saleem', '0314-1414141', 15);
INSERT INTO Employee VALUES (15, 'Faisal Nawaz', '0315-1515151', 16);
INSERT INTO Employee VALUES (16, 'Mehwish Arif', '0316-1616161', 17);

-- --- Department ---
INSERT INTO Department
VALUES
    (1, 'Cardiology', 'Block A', '042-1000001', 'Active');
INSERT INTO Department
VALUES
    (2, 'Neurology', 'Block B', '042-1000002', 'Active');
INSERT INTO Department
VALUES
    (3, 'Orthopedics', 'Block C', '042-1000003', 'Active');
INSERT INTO Department
VALUES
    (4, 'Pediatrics', 'Block D', '042-1000004', 'Active');
INSERT INTO Department
VALUES
    (5, 'Gynecology', 'Block E', '042-1000005', 'Active');
INSERT INTO Department
VALUES
    (6, 'General Surgery', 'Block F', '042-1000006', 'Active');
INSERT INTO Department
VALUES
    (7, 'Emergency', 'Block G', '042-1000007', 'Active');
INSERT INTO Department
VALUES
    (8, 'Dermatology', 'Block H', '042-1000008', 'Active');
INSERT INTO Department
VALUES
    (9, 'Radiology', 'Block I', '042-1000009', 'Active');
INSERT INTO Department
VALUES
    (10, 'Urology', 'Block J', '042-1000010', 'Active');
INSERT INTO Department
VALUES
    (11, 'ENT', 'Block K', '042-1000011', 'Active');
INSERT INTO Department
VALUES
    (12, 'Psychiatry', 'Block L', '042-1000012', 'Active');
INSERT INTO Department
VALUES
    (13, 'Oncology', 'Block M', '042-1000013', 'Active');
INSERT INTO Department
VALUES
    (14, 'Nephrology', 'Block N', '042-1000014', 'Active');
INSERT INTO Department
VALUES
    (15, 'Pulmonology', 'Block O', '042-1000015', 'Active');

-- --- Doctor (emp_id 1-15, one per department) ---
INSERT INTO Doctor
VALUES
    (1, 'Cardiologist', 'LIC-001', 1, 1);
INSERT INTO Doctor
VALUES
    (2, 'Neurologist', 'LIC-002', 2, 2);
INSERT INTO Doctor
VALUES
    (3, 'Orthopedic', 'LIC-003', 3, 3);
INSERT INTO Doctor
VALUES
    (4, 'Pediatrician', 'LIC-004', 4, 4);
INSERT INTO Doctor
VALUES
    (5, 'Gynecologist', 'LIC-005', 5, 5);
INSERT INTO Doctor
VALUES
    (6, 'Surgeon', 'LIC-006', 6, 6);
INSERT INTO Doctor
VALUES
    (7, 'Emergency Phys', 'LIC-007', 7, 7);
INSERT INTO Doctor
VALUES
    (8, 'Dermatologist', 'LIC-008', 8, 8);
INSERT INTO Doctor
VALUES
    (9, 'Radiologist', 'LIC-009', 9, 9);
INSERT INTO Doctor
VALUES
    (10, 'Urologist', 'LIC-010', 10, 10);
INSERT INTO Doctor
VALUES
    (11, 'ENT Specialist', 'LIC-011', 11, 11);
INSERT INTO Doctor
VALUES
    (12, 'Psychiatrist', 'LIC-012', 12, 12);
INSERT INTO Doctor
VALUES
    (13, 'Oncologist', 'LIC-013', 13, 13);
INSERT INTO Doctor
VALUES
    (14, 'Nephrologist', 'LIC-014', 14, 14);
INSERT INTO Doctor
VALUES
    (15, 'Pulmonologist', 'LIC-015', 15, 15);

-- --- Nurse (emp_id 6-16 become nurses) ---
INSERT INTO Nurse
VALUES
    (1, 'Senior', 'BLS, ACLS', 6);
INSERT INTO Nurse
VALUES
    (2, 'Junior', 'BLS', 7);
INSERT INTO Nurse
VALUES
    (3, 'Senior', 'BLS, PALS', 8);
INSERT INTO Nurse
VALUES
    (4, 'Mid', 'BLS', 9);
INSERT INTO Nurse
VALUES
    (5, 'Junior', 'BLS', 10);
INSERT INTO Nurse
VALUES
    (6, 'Senior', 'ACLS', 11);
INSERT INTO Nurse
VALUES
    (7, 'Mid', 'BLS', 12);
INSERT INTO Nurse
VALUES
    (8, 'Junior', 'BLS', 13);
INSERT INTO Nurse
VALUES
    (9, 'Senior', 'ACLS, BLS', 14);
INSERT INTO Nurse
VALUES
    (10, 'Junior', 'BLS', 15);
INSERT INTO Nurse
VALUES
    (11, 'Mid', 'BLS', 16);
INSERT INTO Nurse
VALUES
    (12, 'Senior', 'BLS, PALS', 6);
INSERT INTO Nurse
VALUES
    (13, 'Junior', 'BLS', 7);
INSERT INTO Nurse
VALUES
    (14, 'Mid', 'ACLS', 8);
INSERT INTO Nurse
VALUES
    (15, 'Senior', 'BLS', 9);

-- --- Patient ---
INSERT INTO Patient VALUES (1, '0320-0000001', 'A+', DATE '1985-03-10', 'EFU Health', 18);
INSERT INTO Patient VALUES (2, '0320-0000002', 'B+', DATE '1990-07-22', 'State Life', 19);
INSERT INTO Patient VALUES (3, '0320-0000003', 'O-', DATE '1978-11-05', 'Jubilee', 20);
INSERT INTO Patient VALUES (4, '0320-0000004', 'AB+', DATE '2000-01-15', 'None', 21);
INSERT INTO Patient VALUES (5, '0320-0000005', 'A-', DATE '1965-06-30', 'EFU Health', 22);
INSERT INTO Patient VALUES (6, '0320-0000006', 'B-', DATE '1995-09-12', 'State Life', 23);
INSERT INTO Patient VALUES (7, '0320-0000007', 'O+', DATE '1988-04-28', 'None', 24);
INSERT INTO Patient VALUES (8, '0320-0000008', 'A+', DATE '1972-12-01', 'Jubilee', 25);
INSERT INTO Patient VALUES (9, '0320-0000009', 'B+', DATE '2005-08-19', 'EFU Health', 26);
INSERT INTO Patient VALUES (10, '0320-0000010', 'AB-', DATE '1993-02-14', 'State Life', 27);
INSERT INTO Patient VALUES (11, '0320-0000011', 'O+', DATE '1980-05-25', 'None', 28);
INSERT INTO Patient VALUES (12, '0320-0000012', 'A+', DATE '1968-10-08', 'EFU Health', 29);
INSERT INTO Patient VALUES (13, '0320-0000013', 'B+', DATE '1998-07-03', 'Jubilee', 30);
INSERT INTO Patient VALUES (14, '0320-0000014', 'O-', DATE '1975-03-17', 'None', 31);
INSERT INTO Patient VALUES (15, '0320-0000015', 'A-', DATE '2003-11-29', 'State Life', 32);

-- --- Ward ---
INSERT INTO Ward
VALUES
    (1, 'Cardiac Ward', 'ICU', 20, 8, 1);
INSERT INTO Ward
VALUES
    (2, 'Neuro Ward', 'General', 30, 15, 2);
INSERT INTO Ward
VALUES
    (3, 'Ortho Ward', 'General', 25, 10, 3);
INSERT INTO Ward
VALUES
    (4, 'Pediatric Ward', 'General', 20, 12, 4);
INSERT INTO Ward
VALUES
    (5, 'Maternity Ward', 'Special', 15, 5, 5);
INSERT INTO Ward
VALUES
    (6, 'Surgical Ward', 'ICU', 20, 7, 6);
INSERT INTO Ward
VALUES
    (7, 'Emergency Ward', 'ICU', 10, 3, 7);
INSERT INTO Ward
VALUES
    (8, 'Derma Ward', 'General', 12, 9, 8);
INSERT INTO Ward
VALUES
    (9, 'Radiology Ward', 'Special', 8, 4, 9);
INSERT INTO Ward
VALUES
    (10, 'Urology Ward', 'General', 15, 11, 10);
INSERT INTO Ward
VALUES
    (11, 'ENT Ward', 'General', 12, 8, 11);
INSERT INTO Ward
VALUES
    (12, 'Psych Ward', 'Special', 18, 10, 12);
INSERT INTO Ward
VALUES
    (13, 'Oncology Ward', 'ICU', 10, 4, 13);
INSERT INTO Ward
VALUES
    (14, 'Nephro Ward', 'General', 14, 9, 14);
INSERT INTO Ward
VALUES
    (15, 'Pulmo Ward', 'General', 16, 11, 15);

-- --- Room ---
INSERT INTO Room
VALUES
    (1, '101', 'Private', 'Available', 1);
INSERT INTO Room
VALUES
    (2, '102', 'Shared', 'Occupied', 1);
INSERT INTO Room
VALUES
    (3, '201', 'Private', 'Available', 2);
INSERT INTO Room
VALUES
    (4, '202', 'Shared', 'Occupied', 2);
INSERT INTO Room
VALUES
    (5, '301', 'Private', 'Available', 3);
INSERT INTO Room
VALUES
    (6, '302', 'ICU', 'Occupied', 3);
INSERT INTO Room
VALUES
    (7, '401', 'Shared', 'Available', 4);
INSERT INTO Room
VALUES
    (8, '402', 'Private', 'Available', 5);
INSERT INTO Room
VALUES
    (9, '501', 'Shared', 'Occupied', 6);
INSERT INTO Room
VALUES
    (10, '502', 'ICU', 'Available', 7);
INSERT INTO Room
VALUES
    (11, '601', 'Private', 'Occupied', 8);
INSERT INTO Room
VALUES
    (12, '602', 'Shared', 'Available', 9);
INSERT INTO Room
VALUES
    (13, '701', 'Private', 'Occupied', 10);
INSERT INTO Room
VALUES
    (14, '702', 'Shared', 'Available', 11);
INSERT INTO Room
VALUES
    (15, '801', 'Private', 'Available', 12);

-- --- Appointment ---
INSERT INTO Appointment
VALUES
    (1, DATE
'2024-01-05', '09:00', 'Chest Pain',    'Completed', 1,  1);
INSERT INTO Appointment
VALUES
    (2, DATE
'2024-01-10', '10:30', 'Headache',      'Completed', 2,  2);
INSERT INTO Appointment
VALUES
    (3, DATE
'2024-01-15', '11:00', 'Knee Pain',     'Completed', 3,  3);
INSERT INTO Appointment
VALUES
    (4, DATE
'2024-01-20', '09:30', 'Fever',         'Completed', 4,  4);
INSERT INTO Appointment
VALUES
    (5, DATE
'2024-02-01', '14:00', 'Pregnancy',     'Completed', 5,  5);
INSERT INTO Appointment
VALUES
    (6, DATE
'2024-02-10', '10:00', 'Appendix Pain', 'Completed', 6,  6);
INSERT INTO Appointment
VALUES
    (7, DATE
'2024-02-15', '08:00', 'Accident',      'Completed', 7,  7);
INSERT INTO Appointment
VALUES
    (8, DATE
'2024-02-20', '13:00', 'Skin Rash',     'Completed', 8,  8);
INSERT INTO Appointment
VALUES
    (9, DATE
'2024-03-01', '11:30', 'X-Ray Needed',  'Completed', 9,  9);
INSERT INTO Appointment
VALUES
    (10, DATE
'2024-03-05', '09:00', 'Kidney Stone',  'Completed', 10, 10);
INSERT INTO Appointment
VALUES
    (11, DATE
'2024-03-10', '10:00', 'Ear Infection', 'Scheduled', 11, 11);
INSERT INTO Appointment
VALUES
    (12, DATE
'2024-03-15', '14:00', 'Anxiety',       'Scheduled', 12, 12);
INSERT INTO Appointment
VALUES
    (13, DATE
'2024-03-20', '09:00', 'Tumor Check',   'Scheduled', 13, 13);
INSERT INTO Appointment
VALUES
    (14, DATE
'2024-03-25', '11:00', 'Dialysis',      'Scheduled', 14, 14);
INSERT INTO Appointment
VALUES
    (15, DATE
'2024-04-01', '10:30', 'Breathing',     'Scheduled', 15, 15);

-- --- Admission ---
INSERT INTO Admission
VALUES
    (1, DATE
'2024-01-06', DATE '2024-01-12', 'Chest Pain',    'Discharged', 1,  1,  1);
INSERT INTO Admission
VALUES
    (2, DATE
'2024-01-11', DATE '2024-01-18', 'Headache',      'Discharged', 2,  2,  2);
INSERT INTO Admission
VALUES
    (3, DATE
'2024-01-16', DATE '2024-01-22', 'Knee Surgery',  'Discharged', 3,  3,  3);
INSERT INTO Admission
VALUES
    (4, DATE
'2024-01-21', DATE '2024-01-25', 'Fever',         'Discharged', 4,  4,  4);
INSERT INTO Admission
VALUES
    (5, DATE
'2024-02-02', DATE '2024-02-10', 'Delivery',      'Discharged', 5,  5,  5);
INSERT INTO Admission
VALUES
    (6, DATE
'2024-02-11', DATE '2024-02-16', 'Appendix Op',   'Discharged', 6,  6,  6);
INSERT INTO Admission
VALUES
    (7, DATE
'2024-02-15', DATE '2024-02-20', 'Fracture',      'Discharged', 7,  7,  7);
INSERT INTO Admission
VALUES
    (8, DATE
'2024-02-21', DATE '2024-02-26', 'Skin Treatment','Discharged', 8,  8,  8);
INSERT INTO Admission
VALUES
    (9, DATE
'2024-03-02', NULL,              'Observation',   'Admitted',   9,  9,  9);
INSERT INTO Admission
VALUES
    (10, DATE
'2024-03-06', NULL,              'Kidney Stone',  'Admitted',   10, 10, 10);
INSERT INTO Admission
VALUES
    (11, DATE
'2024-03-11', NULL,              'Ear Infection', 'Admitted',   11, 11, 11);
INSERT INTO Admission
VALUES
    (12, DATE
'2024-03-16', NULL,              'Anxiety',       'Admitted',   12, 12, 12);
INSERT INTO Admission
VALUES
    (13, DATE
'2024-03-21', NULL,              'Chemo',         'Admitted',   13, 13, 13);
INSERT INTO Admission
VALUES
    (14, DATE
'2024-03-26', NULL,              'Dialysis',      'Admitted',   14, 14, 14);
INSERT INTO Admission
VALUES
    (15, DATE
'2024-04-02', NULL,              'Breathing',     'Admitted',   15, 15, 15);

-- --- Treatment ---
INSERT INTO Treatment
VALUES
    (1, 'Completed', 1, 1);
INSERT INTO Treatment
VALUES
    (2, 'Completed', 2, 2);
INSERT INTO Treatment
VALUES
    (3, 'Completed', 3, 3);
INSERT INTO Treatment
VALUES
    (4, 'Completed', 4, 4);
INSERT INTO Treatment
VALUES
    (5, 'Completed', 5, 5);
INSERT INTO Treatment
VALUES
    (6, 'Completed', 6, 6);
INSERT INTO Treatment
VALUES
    (7, 'Completed', 7, 7);
INSERT INTO Treatment
VALUES
    (8, 'Completed', 8, 8);
INSERT INTO Treatment
VALUES
    (9, 'Ongoing', 9, 9);
INSERT INTO Treatment
VALUES
    (10, 'Ongoing', 10, 10);
INSERT INTO Treatment
VALUES
    (11, 'Ongoing', 11, 11);
INSERT INTO Treatment
VALUES
    (12, 'Ongoing', 12, 12);
INSERT INTO Treatment
VALUES
    (13, 'Ongoing', 13, 13);
INSERT INTO Treatment
VALUES
    (14, 'Ongoing', 14, 14);
INSERT INTO Treatment
VALUES
    (15, 'Ongoing', 15, 15);

-- --- Medicine ---
INSERT INTO Medicine
VALUES
    (1, 'Aspirin', 5.00, 500, 'Analgesic');
INSERT INTO Medicine
VALUES
    (2, 'Paracetamol', 3.50, 800, 'Analgesic');
INSERT INTO Medicine
VALUES
    (3, 'Amoxicillin', 12.00, 300, 'Antibiotic');
INSERT INTO Medicine
VALUES
    (4, 'Metformin', 8.00, 400, 'Antidiabetic');
INSERT INTO Medicine
VALUES
    (5, 'Atorvastatin', 15.00, 250, 'Lipid Lowering');
INSERT INTO Medicine
VALUES
    (6, 'Omeprazole', 10.00, 350, 'GI');
INSERT INTO Medicine
VALUES
    (7, 'Lisinopril', 18.00, 200, 'Antihypertensive');
INSERT INTO Medicine
VALUES
    (8, 'Cetirizine', 6.00, 600, 'Antihistamine');
INSERT INTO Medicine
VALUES
    (9, 'Ibuprofen', 7.00, 450, 'Analgesic');
INSERT INTO Medicine
VALUES
    (10, 'Ciprofloxacin', 20.00, 150, 'Antibiotic');
INSERT INTO Medicine
VALUES
    (11, 'Azithromycin', 25.00, 100, 'Antibiotic');
INSERT INTO Medicine
VALUES
    (12, 'Insulin', 50.00, 80, 'Antidiabetic');
INSERT INTO Medicine
VALUES
    (13, 'Warfarin', 22.00, 120, 'Anticoagulant');
INSERT INTO Medicine
VALUES
    (14, 'Salbutamol', 30.00, 90, 'Bronchodilator');
INSERT INTO Medicine
VALUES
    (15, 'Morphine', 60.00, 50, 'Opioid');

-- --- Prescription ---
INSERT INTO Prescription
VALUES
    (1, DATE
'2024-01-07', '100mg',  '7 days',  'Once daily',  1,  1);
INSERT INTO Prescription
VALUES
    (2, DATE
'2024-01-12', '500mg',  '5 days',  'Twice daily', 2,  2);
INSERT INTO Prescription
VALUES
    (3, DATE
'2024-01-17', '250mg',  '10 days', 'Three times', 3,  3);
INSERT INTO Prescription
VALUES
    (4, DATE
'2024-01-22', '500mg',  '3 days',  'Twice daily', 4,  2);
INSERT INTO Prescription
VALUES
    (5, DATE
'2024-02-03', '500mg',  '5 days',  'Once daily',  5,  6);
INSERT INTO Prescription
VALUES
    (6, DATE
'2024-02-12', '400mg',  '7 days',  'Twice daily', 6,  9);
INSERT INTO Prescription
VALUES
    (7, DATE
'2024-02-16', '200mg',  '5 days',  'Once daily',  7,  9);
INSERT INTO Prescription
VALUES
    (8, DATE
'2024-02-22', '10mg',   '14 days', 'Once daily',  8,  8);
INSERT INTO Prescription
VALUES
    (9, DATE
'2024-03-03', '20mg',   '30 days', 'Once daily',  9,  7);
INSERT INTO Prescription
VALUES
    (10, DATE
'2024-03-07', '500mg',  '7 days',  'Twice daily', 10, 3);
INSERT INTO Prescription
VALUES
    (11, DATE
'2024-03-12', '5mg',    '7 days',  'Once daily',  11, 8);
INSERT INTO Prescription
VALUES
    (12, DATE
'2024-03-17', '10mg',   '30 days', 'Once daily',  12, 7);
INSERT INTO Prescription
VALUES
    (13, DATE
'2024-03-22', '50mg',   '21 days', 'Once daily',  13, 15);
INSERT INTO Prescription
VALUES
    (14, DATE
'2024-03-27', '10mg',   '7 days',  'Twice daily', 14, 13);
INSERT INTO Prescription
VALUES
    (15, DATE
'2024-04-03', '100mcg', '30 days', 'Twice daily', 15, 14);

-- --- Billing ---
INSERT INTO Billing
VALUES
    (1, 8500.00, 'Paid', 1, 1);
INSERT INTO Billing
VALUES
    (2, 6200.00, 'Paid', 2, 2);
INSERT INTO Billing
VALUES
    (3, 12000.00, 'Paid', 3, 3);
INSERT INTO Billing
VALUES
    (4, 4500.00, 'Paid', 4, 4);
INSERT INTO Billing
VALUES
    (5, 15000.00, 'Paid', 5, 5);
INSERT INTO Billing
VALUES
    (6, 18000.00, 'Paid', 6, 6);
INSERT INTO Billing
VALUES
    (7, 9500.00, 'Paid', 7, 7);
INSERT INTO Billing
VALUES
    (8, 5000.00, 'Paid', 8, 8);
INSERT INTO Billing
VALUES
    (9, 7800.00, 'Pending', 9, 9);
INSERT INTO Billing
VALUES
    (10, 11000.00, 'Pending', 10, 10);
INSERT INTO Billing
VALUES
    (11, 3500.00, 'Pending', 11, 11);
INSERT INTO Billing
VALUES
    (12, 6700.00, 'Pending', 12, 12);
INSERT INTO Billing
VALUES
    (13, 22000.00, 'Pending', 13, 13);
INSERT INTO Billing
VALUES
    (14, 13500.00, 'Pending', 14, 14);
INSERT INTO Billing
VALUES
    (15, 9000.00, 'Pending', 15, 15);

-- --- Bill_Item ---
INSERT INTO Bill_Item
VALUES
    (1, 'Consultation', 'Doctor Fee', 1, 1500.00, 1);
INSERT INTO Bill_Item
VALUES
    (2, 'Medicine', 'Aspirin', 2, 10.00, 1);
INSERT INTO Bill_Item
VALUES
    (3, 'Room', 'Private Room', 6, 7000.00, 1);
INSERT INTO Bill_Item
VALUES
    (4, 'Consultation', 'Doctor Fee', 1, 1500.00, 2);
INSERT INTO Bill_Item
VALUES
    (5, 'Room', 'Shared Room', 7, 4200.00, 2);
INSERT INTO Bill_Item
VALUES
    (6, 'Consultation', 'Doctor Fee', 1, 1500.00, 3);
INSERT INTO Bill_Item
VALUES
    (7, 'Surgery', 'Knee Op', 1, 8000.00, 3);
INSERT INTO Bill_Item
VALUES
    (8, 'Room', 'ICU Room', 6, 2500.00, 3);
INSERT INTO Bill_Item
VALUES
    (9, 'Consultation', 'Doctor Fee', 1, 1000.00, 4);
INSERT INTO Bill_Item
VALUES
    (10, 'Medicine', 'Paracetamol', 5, 17.50, 4);
INSERT INTO Bill_Item
VALUES
    (11, 'Room', 'Shared Room', 4, 2800.00, 4);
INSERT INTO Bill_Item
VALUES
    (12, 'Consultation', 'Doctor Fee', 1, 2000.00, 5);
INSERT INTO Bill_Item
VALUES
    (13, 'Room', 'Private Room', 8, 5600.00, 5);
INSERT INTO Bill_Item
VALUES
    (14, 'Lab', 'Blood Test', 1, 500.00, 6);
INSERT INTO Bill_Item
VALUES
    (15, 'Surgery', 'Appendix Op', 1, 12000.00, 6);

COMMIT;

--some views
-- View: All appointments with doctor and patient details
CREATE OR REPLACE VIEW vw_patient_appointments AS
SELECT
    p.patient_id,
    p.phone         AS patient_phone,
    p.blood_type,
    p.insurance,
    a.appt_id,
    a.appt_date,
    a.appt_time,
    a.reason        AS appt_reason,
    a.status        AS appt_status,
    e.name          AS doctor_name,
    d.specialization
FROM Patient p
    JOIN Appointment a ON a.patient_id = p.patient_id
    JOIN Doctor d ON d.doc_id     = a.doc_id
    JOIN Employee e ON e.emp_id     = d.emp_id;

-- View: Currently admitted patients with room and ward
CREATE VIEW vw_admitted_patients
AS
    SELECT
        adm.admit_id,
        adm.patient_id,
        adm.admit_date,
        adm.reason,
        adm.status,
        r.room_no,
        r.room_type,
        w.ward_name
    FROM Admission adm
        JOIN Room r ON r.room_id = adm.room_id
        JOIN Ward w ON w.ward_id = r.ward_id
    WHERE adm.status = 'Admitted';

-- View: Doctor workload - treatments count per doctor
CREATE VIEW vw_doctor_workload
AS
    SELECT
        d.doc_id,
        e.name                AS doctor_name,
        d.specialization,
        dept.dept_name,
        COUNT(t.treatment_id) AS total_treatments
    FROM Doctor d
        JOIN Employee   e ON e.emp_id     = d.emp_id
        JOIN Department dept ON dept.dept_id = d.dept_id
        LEFT JOIN Treatment t ON t.doc_id   = d.doc_id
    GROUP BY d.doc_id, e.name, d.specialization, dept.dept_name;

-- View: Billing summary linked to admissions
CREATE VIEW vw_billing_summary
AS
    SELECT
        b.bill_id,
        b.patient_id,
        b.total_amt,
        b.pay_status,
        adm.reason    AS admission_reason,
        adm.admit_date
    FROM Billing b
        JOIN Admission adm ON adm.admit_id = b.admit_id;


-- Trigger 1: After patient admitted, decrease available beds in the ward
CREATE OR REPLACE TRIGGER trg_reduce_avail_beds
AFTER
INSERT ON
Admission
FOR
EACH
ROW
BEGIN
    UPDATE Ward w
    SET    w
    .avail_beds = w.avail_beds - 1
    WHERE  w.ward_id =
    (
        SELECT r.ward_id
    FROM Room r
    WHERE r.room_id = :NEW.room_id
    );
END;
/

-- Trigger 2: After discharge, mark room Available and restore bed count
CREATE OR REPLACE TRIGGER trg_discharge_room
AFTER
UPDATE OF discharge ON Admission
FOR EACH ROW
BEGIN
    IF :NEW.discharge IS NOT NULL AND :OLD.discharge IS NULL THEN
    UPDATE Room
        SET    status = 'Available'
        WHERE  room_id = :NEW.room_id;

    UPDATE Ward w
    SET    w
    .avail_beds = w.avail_beds + 1
        WHERE  w.ward_id =
    (
            SELECT r.ward_id
    FROM Room r
    WHERE r.room_id = :NEW.room_id
        );
END
IF;
END;
/

-- Trigger 3: After prescription inserted, reduce medicine stock by 1
CREATE OR REPLACE TRIGGER trg_reduce_medicine_stock
AFTER
INSERT ON
Prescription
FOR
EACH
ROW
BEGIN
    UPDATE Medicine
    SET    stock = stock - 1
    WHERE  med_id = :NEW.med_id;
END;
/

-- Trigger 4: Prevent negative billing amount
CREATE OR REPLACE TRIGGER trg_check_bill_amount
BEFORE
INSERT OR
UPDATE ON Billing
FOR EACH ROW
BEGIN
    IF :NEW.total_amt < 0 THEN
        RAISE_APPLICATION_ERROR
    (-20001, 'Billing total cannot be negative.');
END
IF;
END;
/

-- Trigger 5: Log appointment status change to output
CREATE OR REPLACE TRIGGER trg_appt_status_log
AFTER
UPDATE OF status ON Appointment
FOR EACH ROW
BEGIN
    DBMS_OUTPUT.PUT_LINE
('Appointment ' || :NEW.appt_id ||
        ' changed from ' || :OLD.status || ' to ' || :NEW.status);
END;
/

-- ROLES AND USERS

CREATE ROLE hospital_admin;
CREATE ROLE hospital_doctor;
CREATE ROLE hospital_receptionist;

-- Admin: full access to all tables
GRANT SELECT, INSERT, UPDATE, DELETE ON Employee     TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Patient      TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Doctor       TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Nurse        TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Department   TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Ward         TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Room         TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Appointment  TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Admission    TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Treatment    TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Prescription TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Medicine     TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Billing      TO hospital_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Bill_Item    TO hospital_admin;

-- Doctor: can view patients, manage treatments and prescriptions
GRANT SELECT               ON Patient      TO hospital_doctor;
GRANT SELECT               ON Appointment  TO hospital_doctor;
GRANT SELECT, INSERT, UPDATE ON Treatment  TO hospital_doctor;
GRANT SELECT, INSERT, UPDATE ON Prescription TO hospital_doctor;
GRANT SELECT               ON Medicine     TO hospital_doctor;

-- Receptionist: can manage appointments and view billing
GRANT SELECT, INSERT, UPDATE ON Appointment TO hospital_receptionist;
GRANT SELECT, INSERT, UPDATE ON Billing     TO hospital_receptionist;
GRANT SELECT                 ON Patient     TO hospital_receptionist;
GRANT SELECT                 ON Doctor      TO hospital_receptionist;
GRANT SELECT                 ON Department  TO hospital_receptionist;

CREATE USER admin_user
IDENTIFIED BY Admin123;
CREATE USER dr_ali
IDENTIFIED BY Doctor123;
CREATE USER receptionist1
IDENTIFIED BY Recept123;
GRANT hospital_admin        TO admin_user;
GRANT hospital_doctor       TO dr_ali;
GRANT hospital_receptionist TO receptionist1;
GRANT CREATE SESSION TO admin_user, dr_ali, receptionist1;


SELECT patient_id, phone, blood_type, DOB, insurance
FROM Patient
ORDER BY patient_id;
-- Lists all registered patients with their contact, blood group, and insurance details

SELECT med_id, med_name, category, unit_price, stock
FROM Medicine
WHERE stock < 100
ORDER BY stock;
--Identifies medicines that need urgent restocking before they run out

SELECT appt_id, appt_date, appt_time, reason, status, doc_id, patient_id
FROM Appointment
WHERE status = 'Scheduled'
ORDER BY appt_date;
--Shows all pending appointments that doctors need to attend

SELECT room_id, room_no, room_type, status, ward_id
FROM Room
WHERE status = 'Available'
ORDER BY room_no;
--Lists rooms that can be assigned to newly admitted patients

SELECT bill_id, patient_id, total_amt, pay_status
FROM Billing
WHERE pay_status = 'Pending'
ORDER BY total_amt DESC;
--Shows outstanding bills so the billing team can follow up on payments

SELECT
    a.appt_id,
    a.appt_date,
    a.appt_time,
    a.reason,
    a.status         AS appt_status,
    e.name           AS doctor_name,
    d.specialization,
    dept.dept_name
FROM Appointment a
    JOIN Doctor     d ON d.doc_id     = a.doc_id
    JOIN Employee   e ON e.emp_id     = d.emp_id
    JOIN Department dept ON dept.dept_id = d.dept_id
ORDER BY a.appt_date;
-- Shows each appointment together with the doctor's name, field, and department

SELECT
    adm.admit_id,
    adm.patient_id,
    adm.admit_date,
    adm.reason,
    adm.status,
    r.room_no,
    r.room_type,
    w.ward_name,
    w.ward_type
FROM Admission adm
    JOIN Room r ON r.room_id = adm.room_id
    JOIN Ward w ON w.ward_id = r.ward_id
ORDER BY adm.admit_date;
-- Shows exactly which room and ward each admitted patient is occupying

SELECT
    pr.pres_id,
    pr.pres_date,
    pr.dosage,
    pr.duration,
    pr.freq,
    m.med_name,
    m.category,
    m.unit_price,
    t.status AS treatment_status
FROM Prescription pr
    JOIN Medicine  m ON m.med_id       = pr.med_id
    JOIN Treatment t ON t.treatment_id = pr.treatment_id
ORDER BY pr.pres_date;
-- : Shows full prescription details including the medicine used and treatment progress

SELECT
    b.bill_id,
    b.patient_id,
    b.total_amt,
    b.pay_status,
    adm.reason    AS admission_reason,
    adm.admit_date,
    adm.discharge,
    r.room_no,
    r.room_type
FROM Billing b
    JOIN Admission adm ON adm.admit_id = b.admit_id
    JOIN Room      r ON r.room_id    = adm.room_id
ORDER BY b.total_amt DESC;
-- : Connects billing records with the reason for admission and the room the patient used

SELECT
    d.doc_id,
    e.name            AS doctor_name,
    d.specialization,
    dept.dept_name,
    COUNT(a.appt_id)  AS total_appointments
FROM Doctor d
    JOIN Employee   e ON e.emp_id     = d.emp_id
    JOIN Department dept ON dept.dept_id = d.dept_id
    LEFT JOIN Appointment a ON a.doc_id  = d.doc_id
GROUP BY d.doc_id, e.name, d.specialization, dept.dept_name
ORDER BY total_appointments DESC;
-- : Ranks doctors from busiest to least busy based on total appointments assigned


--  SUBQUERY
SELECT patient_id, total_amt, pay_status
FROM Billing
WHERE total_amt > (
    SELECT AVG(total_amt)
FROM Billing
)
ORDER BY total_amt DESC;
-- : Identifies high-cost patients whose bills are above the hospital's average billing amount

SELECT doc_id, specialization, license_no
FROM Doctor
WHERE dept_id = (
    SELECT dept_id
FROM Department
WHERE dept_name = 'Cardiology'
);
-- : Retrieves all doctors who belong to the Cardiology department

SELECT med_id, med_name, category, unit_price, stock
FROM Medicine
WHERE med_id IN (
    SELECT DISTINCT med_id
FROM Prescription
WHERE med_id IS NOT NULL
)
ORDER BY med_name;
-- : Shows only actively prescribed medicines (excludes medicines never used in any prescription)

SELECT patient_id, phone, blood_type, insurance
FROM Patient
WHERE patient_id NOT IN (
    SELECT DISTINCT patient_id
FROM Admission
WHERE patient_id IS NOT NULL
);
-- : Finds patients who came for appointments but were never hospitalized

SELECT ward_id, ward_name, ward_type, total_beds, avail_beds
FROM Ward
WHERE avail_beds < (
    SELECT AVG(avail_beds)
FROM Ward
)
ORDER BY avail_beds;
-- : Highlights wards that are more crowded than average, indicating high occupancy areas

SELECT
    dept.dept_id,
    dept.dept_name,
    COUNT(d.doc_id) AS num_doctors
FROM Department dept
    JOIN Doctor d ON d.dept_id = dept.dept_id
GROUP BY dept.dept_id, dept.dept_name
HAVING COUNT(d.doc_id) > 1
ORDER BY num_doctors DESC;
-- : Shows which departments have multiple doctors assigned (well-staffed departments)

SELECT *
FROM vw_admitted_patients
ORDER BY admit_date;
-- : Uses the view to instantly display all patients currently admitted with room and ward info

SELECT *
FROM vw_doctor_workload
ORDER BY total_treatments DESC;
-- : Uses the doctor workload view to identify which doctors are handling the most treatments

SELECT
    n.id           AS nurse_id,
    e.name         AS nurse_name,
    n.grade,
    n.certifications
FROM Nurse n
    JOIN Employee e ON e.emp_id = n.emp_id
WHERE EXISTS (
    SELECT 1
FROM Ward w
WHERE w.avail_beds < 5
)
ORDER BY n.grade;
-- : Lists all nurses and confirms at least one ward is critically short on available beds

SELECT *
FROM vw_patient_appointments;
-- Viewing all patient appointments with doctor and specialization info

SELECT *
FROM vw_billing_summary;
-- Viewing billing records linked to admission reasons

SELECT *
FROM vw_medicine_stock;
-- Viewing medicine stock with Low / Medium / Sufficient status labels

COMMIT;



-- PROCEDURAL LANGUAGE
-- Procedure 1: Admit a patient manually
CREATE OR REPLACE PROCEDURE sp_admit_patient
(
    p_admit_id   IN NUMBER,
    p_patient_id IN NUMBER,
    p_room_id    IN NUMBER,
    p_reason     IN VARCHAR2,
    p_appt_id    IN NUMBER
) AS
BEGIN
    INSERT INTO Admission
        (admit_id, admit_date, reason, status, patient_id, room_id, appt_id)
    VALUES
        (p_admit_id, SYSDATE, p_reason, 'Admitted', p_patient_id, p_room_id, p_appt_id);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE
    ('Patient ' || p_patient_id || ' admitted successfully.');
END;
/

-- Procedure 2: Discharge a patient by admit_id
CREATE OR REPLACE PROCEDURE sp_discharge_patient
(
    p_admit_id IN NUMBER
) AS
BEGIN
    UPDATE Admission
    SET    discharge = SYSDATE,
           status    = 'Discharged'
    WHERE  admit_id  = p_admit_id;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE
    ('Admission ' || p_admit_id || ' discharged.');
END;
/

-- Procedure 3: Mark a bill as Paid
CREATE OR REPLACE PROCEDURE sp_mark_bill_paid
(
    p_bill_id IN NUMBER
) AS
BEGIN
    UPDATE Billing
    SET    pay_status = 'Paid'
    WHERE  bill_id    = p_bill_id;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE
    ('Bill ' || p_bill_id || ' marked as Paid.');
END;
/

-- Procedure 4: Book a new appointment with a given ID
CREATE OR REPLACE PROCEDURE sp_book_appointment
(
    p_appt_id    IN NUMBER,
    p_appt_date  IN DATE,
    p_appt_time  IN VARCHAR2,
    p_reason     IN VARCHAR2,
    p_doc_id     IN NUMBER,
    p_patient_id IN NUMBER
) AS
BEGIN
    INSERT INTO Appointment
        (appt_id, appt_date, appt_time, reason, status, doc_id, patient_id)
    VALUES
        (p_appt_id, p_appt_date, p_appt_time, p_reason, 'Scheduled', p_doc_id, p_patient_id);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE
    ('Appointment booked for patient ' || p_patient_id);
END;
/

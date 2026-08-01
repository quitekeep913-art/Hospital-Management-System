
CREATE DATABASE HospitalManagementSystem1;
GO
USE HospitalManagementSystem1;
GO
CREATE TABLE Department2 (
    dept_id     INT IDENTITY(1,1) PRIMARY KEY,
    dept_name   VARCHAR(100) NOT NULL UNIQUE,
    location    VARCHAR(100),
    description VARCHAR(255),
    created_at  DATETIME DEFAULT GETDATE()
);
GO


CREATE TABLE Users2 (
    user_id       INT IDENTITY(1,1) PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          VARCHAR(20)  NOT NULL CHECK (role IN ('admin','doctor','nurse','patient','pharmacist')),
    email         VARCHAR(100) UNIQUE,
    is_active     BIT DEFAULT 1,
    created_at    DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE Doctor2 (
    doctor_id      INT IDENTITY(1,1) PRIMARY KEY,
    user_id        INT UNIQUE,
    full_name      VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    qualification  VARCHAR(150),
    dept_id        INT,
    contact_no     VARCHAR(20),
    email          VARCHAR(100),
    salary         DECIMAL(10,2),
    joining_date   DATE,
    FOREIGN KEY (user_id) REFERENCES Users2(user_id)      ON DELETE SET NULL,
    FOREIGN KEY (dept_id) REFERENCES Department2(dept_id) ON DELETE SET NULL
);
GO


CREATE TABLE Patient2 (
    patient_id        INT IDENTITY(1,1) PRIMARY KEY,
    user_id           INT UNIQUE,
    full_name         VARCHAR(100) NOT NULL,
    date_of_birth     DATE,
    gender            VARCHAR(10) CHECK (gender IN ('Male','Female','Other')),
    blood_group       VARCHAR(5),
    contact_no        VARCHAR(20),
    email             VARCHAR(100),
    address           VARCHAR(255),
    emergency_contact VARCHAR(20),
    registration_date DATE DEFAULT CAST(GETDATE() AS DATE),
    FOREIGN KEY (user_id) REFERENCES Users2(user_id) ON DELETE SET NULL
);
GO


CREATE TABLE Nurse2 (
    nurse_id      INT IDENTITY(1,1) PRIMARY KEY,
    user_id       INT UNIQUE,
    full_name     VARCHAR(100) NOT NULL,
    dept_id       INT,
    shift         VARCHAR(10) CHECK (shift IN ('Morning','Evening','Night')),
    contact_no    VARCHAR(20),
    qualification VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES Users2(user_id)      ON DELETE SET NULL,
    FOREIGN KEY (dept_id) REFERENCES Department2(dept_id) ON DELETE SET NULL
);
GO


CREATE TABLE Room2 (
    room_id   INT IDENTITY(1,1) PRIMARY KEY,
    room_no   VARCHAR(20) NOT NULL UNIQUE,
    ward_type VARCHAR(20) CHECK (ward_type IN ('General','ICU','Private','Semi-Private','Emergency')),
    capacity  INT         DEFAULT 1,
    status    VARCHAR(25) DEFAULT 'Available' CHECK (status IN ('Available','Occupied','Under Maintenance')),
    floor_no  INT,
    dept_id   INT,
    FOREIGN KEY (dept_id) REFERENCES Department2(dept_id) ON DELETE SET NULL
);
GO


CREATE TABLE Appointment2 (
    appt_id       INT IDENTITY(1,1) PRIMARY KEY,
    patient_id    INT NOT NULL,
    doctor_id     INT NOT NULL,
    appt_datetime DATETIME NOT NULL,
    status        VARCHAR(15) DEFAULT 'Scheduled' CHECK (status IN ('Scheduled','Completed','Cancelled','No-Show')),
    reason        VARCHAR(255),
    notes         VARCHAR(255),
    created_at    DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (patient_id) REFERENCES Patient2(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id)  REFERENCES Doctor2(doctor_id)   ON DELETE CASCADE
);
GO


CREATE TABLE MedicalRecord2 (
    record_id   INT IDENTITY(1,1) PRIMARY KEY,
    patient_id  INT NOT NULL,
    doctor_id   INT NOT NULL,
    appt_id     INT,
    diagnosis   VARCHAR(255) NOT NULL,
    symptoms    VARCHAR(255),
    treatment   VARCHAR(255),
    notes       VARCHAR(255),
    record_date DATE DEFAULT CAST(GETDATE() AS DATE),
    FOREIGN KEY (patient_id) REFERENCES Patient2(patient_id)  ON DELETE NO ACTION,
    FOREIGN KEY (doctor_id)  REFERENCES Doctor2(doctor_id)    ON DELETE NO ACTION,
    FOREIGN KEY (appt_id)    REFERENCES Appointment2(appt_id) ON DELETE SET NULL
);
GO


CREATE TABLE Medicine2 (
    medicine_id    INT IDENTITY(1,1) PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    generic_name   VARCHAR(150),
    category       VARCHAR(100),
    unit_price     DECIMAL(8,2) NOT NULL,
    quantity_stock INT          DEFAULT 0,
    expiry_date    DATE,
    manufacturer   VARCHAR(100),
    CONSTRAINT chk_stock CHECK (quantity_stock >= 0)
);
GO

CREATE TABLE Prescription2 (
    pres_id     INT IDENTITY(1,1) PRIMARY KEY,
    record_id   INT NOT NULL,
    medicine_id INT NOT NULL,
    dosage      VARCHAR(100),
    frequency   VARCHAR(100),
    duration    VARCHAR(50),
    quantity    INT DEFAULT 1,
    FOREIGN KEY (record_id)   REFERENCES MedicalRecord2(record_id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES Medicine2(medicine_id)    ON DELETE NO ACTION
);
GO

CREATE TABLE LabTest2 (
    test_id      INT IDENTITY(1,1) PRIMARY KEY,
    patient_id   INT NOT NULL,
    doctor_id    INT NOT NULL,
    test_name    VARCHAR(150) NOT NULL,
    test_date    DATE DEFAULT CAST(GETDATE() AS DATE),
    result       VARCHAR(255),
    normal_range VARCHAR(100),
    status       VARCHAR(15) DEFAULT 'Pending' CHECK (status IN ('Pending','Completed','Cancelled')),
    cost         DECIMAL(8,2),
    FOREIGN KEY (patient_id) REFERENCES Patient2(patient_id) ON DELETE NO ACTION,
    FOREIGN KEY (doctor_id)  REFERENCES Doctor2(doctor_id)   ON DELETE NO ACTION
);
GO


CREATE TABLE Admission2 (
    admission_id   INT IDENTITY(1,1) PRIMARY KEY,
    patient_id     INT NOT NULL,
    room_id        INT NOT NULL,
    admit_date     DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    discharge_date DATE,
    reason         VARCHAR(255),
    status         VARCHAR(15) DEFAULT 'Active' CHECK (status IN ('Active','Discharged')),
    FOREIGN KEY (patient_id) REFERENCES Patient2(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id)    REFERENCES Room2(room_id)       ON DELETE NO ACTION
);
GO


CREATE TABLE Bill2 (
    bill_id      INT IDENTITY(1,1) PRIMARY KEY,
    patient_id   INT NOT NULL,
    admission_id INT,
    total_amount DECIMAL(10,2) NOT NULL,
    paid_amount  DECIMAL(10,2) DEFAULT 0.00,
    bill_date    DATE DEFAULT CAST(GETDATE() AS DATE),
    due_date     DATE,
    payment_mode VARCHAR(15) DEFAULT 'Cash' CHECK (payment_mode IN ('Cash','Card','Insurance','Online')),
    status       VARCHAR(10) DEFAULT 'Pending' CHECK (status IN ('Pending','Partial','Paid')),
    FOREIGN KEY (patient_id)   REFERENCES Patient2(patient_id)     ON DELETE CASCADE,
    FOREIGN KEY (admission_id) REFERENCES Admission2(admission_id) ON DELETE SET NULL
);
GO

CREATE INDEX idx_patient_name  ON Patient2(full_name);
CREATE INDEX idx_appt_date     ON Appointment2(appt_datetime);
CREATE INDEX idx_doctor_spec   ON Doctor2(specialization);
CREATE INDEX idx_lab_status    ON LabTest2(status);
CREATE INDEX idx_bill_status   ON Bill2(status);
CREATE INDEX idx_medicine_name ON Medicine2(name);
GO

INSERT INTO Department2 (dept_name, location, description) VALUES
('Cardiology',  'Block A, Floor 2', 'Heart and cardiovascular diseases'),
('Neurology',   'Block B, Floor 3', 'Brain and nervous system disorders'),
('Orthopedics', 'Block C, Floor 1', 'Bone, joint, and muscle treatment'),
('Pediatrics',  'Block D, Floor 2', 'Children healthcare and development'),
('Emergency',   'Block A, Floor 1', '24/7 emergency and trauma care'),
('Pharmacy',    'Block A, Ground',  'Medicine dispensing and stock'),
('Laboratory',  'Block B, Floor 1', 'Diagnostic and pathology testing');
GO

INSERT INTO Users2 (username, password_hash, role, email) VALUES
('admin01',    CONVERT(VARCHAR, HASHBYTES('MD5','Admin@123'),  2), 'admin',      'admin@hospital.com'),
('dr_ali',     CONVERT(VARCHAR, HASHBYTES('MD5','Doc@1234'),   2), 'doctor',     'dr.ali@hospital.com'),
('dr_sara',    CONVERT(VARCHAR, HASHBYTES('MD5','Doc@5678'),   2), 'doctor',     'dr.sara@hospital.com'),
('dr_omar',    CONVERT(VARCHAR, HASHBYTES('MD5','Doc@9999'),   2), 'doctor',     'dr.omar@hospital.com'),
('nurse_riya', CONVERT(VARCHAR, HASHBYTES('MD5','Nurse@123'),  2), 'nurse',      'riya@hospital.com'),
('nurse_amir', CONVERT(VARCHAR, HASHBYTES('MD5','Nurse@456'),  2), 'nurse',      'amir@hospital.com'),
('pat_john',   CONVERT(VARCHAR, HASHBYTES('MD5','John@123'),   2), 'patient',    'john@email.com'),
('pat_maria',  CONVERT(VARCHAR, HASHBYTES('MD5','Maria@123'),  2), 'patient',    'maria@email.com'),
('pat_ahmed',  CONVERT(VARCHAR, HASHBYTES('MD5','Ahmed@123'),  2), 'patient',    'ahmed@email.com'),
('pharma01',   CONVERT(VARCHAR, HASHBYTES('MD5','Pharma@123'), 2), 'pharmacist', 'pharma@hospital.com');
GO

INSERT INTO Doctor2 (user_id, full_name, specialization, qualification, dept_id, contact_no, salary, joining_date) VALUES
(2, 'Dr. Ali Hassan',  'Cardiologist',  'MBBS, MD Cardiology',  1, '0300-1234567', 150000.00, '2018-03-01'),
(3, 'Dr. Sara Khan',   'Neurologist',   'MBBS, MD Neurology',   2, '0301-7654321', 145000.00, '2019-07-15'),
(4, 'Dr. Omar Sheikh', 'Orthopedician', 'MBBS, MS Orthopedics', 3, '0302-9876543', 140000.00, '2020-01-10');
GO

INSERT INTO Patient2 (user_id, full_name, date_of_birth, gender, blood_group, contact_no, address, emergency_contact) VALUES
(7, 'John Williams', '1990-05-15', 'Male',   'O+', '0333-1111111', '12 Oak Street, Lahore',   '0333-9999001'),
(8, 'Maria Gomez',   '1985-11-22', 'Female', 'A+', '0334-2222222', '45 Rose Ave, Karachi',    '0334-9999002'),
(9, 'Ahmed Raza',    '1995-08-10', 'Male',   'B+', '0335-3333333', '78 Pine Road, Islamabad', '0335-9999003');
GO


INSERT INTO Nurse2 (user_id, full_name, dept_id, shift, contact_no, qualification) VALUES
(5, 'Riya Sharma', 1, 'Morning', '0311-4444444', 'BSc Nursing'),
(6, 'Amir Siddiq', 5, 'Night',   '0312-5555555', 'BSc Nursing');
GO


INSERT INTO Room2 (room_no, ward_type, capacity, floor_no, dept_id) VALUES
('R101', 'General',      4, 1, 1),
('R102', 'Private',      1, 1, 1),
('R201', 'Semi-Private', 2, 2, 2),
('R301', 'General',      4, 3, 3),
('ICU1', 'ICU',          2, 2, 5),
('ER01', 'Emergency',    6, 1, 5);
GO


INSERT INTO Appointment2 (patient_id, doctor_id, appt_datetime, status, reason) VALUES
(1, 1, '2025-06-10 09:00:00', 'Completed', 'Chest pain and shortness of breath'),
(2, 2, '2025-06-11 11:00:00', 'Completed', 'Frequent headaches and dizziness'),
(3, 3, '2025-06-12 10:00:00', 'Completed', 'Right knee swelling and pain'),
(1, 2, '2025-06-20 14:00:00', 'Scheduled', 'Follow-up after medication'),
(2, 1, '2025-06-22 09:30:00', 'Scheduled', 'Routine cardiac check'),
(3, 1, '2025-06-25 11:00:00', 'Cancelled', 'Patient request');
GO

INSERT INTO MedicalRecord2 (patient_id, doctor_id, appt_id, diagnosis, symptoms, treatment) VALUES
(1, 1, 1, 'Hypertension Stage 1',
    'Chest tightness, BP 145/95, mild fatigue',
    'Prescribed Amlodipine 5mg, low-sodium diet, daily walking'),
(2, 2, 2, 'Migraine with Aura',
    'Severe headache, light sensitivity, nausea',
    'Prescribed Ibuprofen 400mg, rest in dark room, follow-up in 2 weeks'),
(3, 3, 3, 'Ligament Tear - Right Knee',
    'Swelling, pain on movement, limited range of motion',
    'Physiotherapy, Ibuprofen 400mg, knee brace recommended');
GO


INSERT INTO Medicine2 (name, generic_name, category, unit_price, quantity_stock, expiry_date, manufacturer) VALUES
('Amlodipine 5mg',    'Amlodipine',  'Antihypertensive', 15.00,  500,  '2026-12-31', 'PharmaCo'),
('Paracetamol 500mg', 'Paracetamol', 'Analgesic',         5.00, 1000,  '2027-06-30', 'MediLab'),
('Amoxicillin 500mg', 'Amoxicillin', 'Antibiotic',        25.00,  300,  '2026-09-30', 'BioPharm'),
('Metformin 500mg',   'Metformin',   'Antidiabetic',      10.00,  400,  '2027-01-31', 'PharmaCo'),
('Ibuprofen 400mg',   'Ibuprofen',   'NSAID',              8.00,  600,  '2026-08-31', 'MediLab'),
('Aspirin 75mg',      'Aspirin',     'Antiplatelet',       6.00,  750,  '2027-03-31', 'BioPharm'),
('Omeprazole 20mg',   'Omeprazole',  'Antacid',           12.00,  450,  '2026-11-30', 'MediLab');
GO


INSERT INTO Prescription2 (record_id, medicine_id, dosage, frequency, duration, quantity) VALUES
(1, 1, '5mg',   'Once daily at night',        '30 days', 30),
(1, 6, '75mg',  'Once daily after breakfast', '30 days', 30),
(2, 5, '400mg', 'Twice daily after meals',    '7 days',  14),
(2, 7, '20mg',  'Once daily before meals',    '14 days', 14),
(3, 5, '400mg', 'Three times daily',          '10 days', 30);
GO


INSERT INTO LabTest2 (patient_id, doctor_id, test_name, result, normal_range, status, cost) VALUES
(1, 1, 'Complete Blood Count (CBC)', 'WBC:7.2, RBC:5.0, Hb:14.5',      'WBC:4-11, RBC:4.5-5.5', 'Completed', 500.00),
(1, 1, 'Lipid Profile',              'Total Cholesterol: 210 mg/dL',     'Below 200 mg/dL',        'Completed', 800.00),
(1, 1, 'ECG',                        'Normal sinus rhythm',              'Normal',                 'Completed', 300.00),
(2, 2, 'MRI Brain',                  'No structural abnormality found',  'Normal',                 'Completed', 3500.00),
(2, 2, 'Blood Pressure Monitoring',  'Average 138/88 mmHg over 24 hrs', 'Below 130/80',           'Completed', 200.00),
(3, 3, 'X-Ray Right Knee',           'Soft tissue swelling noted',       'Normal bone structure',  'Completed', 600.00),
(3, 3, 'MRI Right Knee',             'Partial ACL tear identified',      'Normal ligaments',       'Pending',   3200.00);
GO


INSERT INTO Admission2 (patient_id, room_id, admit_date, discharge_date, reason, status) VALUES
(1, 2, '2025-06-10', '2025-06-13', 'Hypertension management & monitoring', 'Discharged'),
(2, 3, '2025-06-11', '2025-06-14', 'Neurological observation for migraine', 'Discharged'),
(3, 4, '2025-06-12', NULL,          'Post-injury orthopedic care',           'Active');
GO


INSERT INTO Bill2 (patient_id, admission_id, total_amount, paid_amount, bill_date, payment_mode, status) VALUES
(1, 1, 15800.00, 15800.00, '2025-06-13', 'Card',      'Paid'),
(2, 2, 12500.00, 10000.00, '2025-06-14', 'Insurance', 'Partial'),
(3, 3, 18000.00,  5000.00, '2025-06-15', 'Cash',      'Partial');
GO
SELECT
    a.appt_id,
    p.full_name      AS Patient_Name,
    d.full_name      AS Doctor_Name,
    d.specialization AS Specialization,
    a.appt_datetime  AS Date_Time,
    a.status         AS Status,
    a.reason         AS Reason
FROM Appointment2 a
JOIN Patient1 p ON a.patient_id = p.patient_id
JOIN Doctor1  d ON a.doctor_id  = d.doctor_id
ORDER BY a.appt_datetime DESC;
GO
SELECT
    p.full_name       AS Patient,
    p.blood_group,
    mr.record_date,
    mr.diagnosis,
    mr.treatment,
    d.full_name       AS Doctor,
    m.name            AS Medicine,
    pr.dosage,
    pr.frequency,
    pr.duration
FROM Patient2 p
JOIN MedicalRecord2 mr    ON p.patient_id   = mr.patient_id
JOIN Doctor1 d            ON mr.doctor_id   = d.doctor_id
LEFT JOIN Prescription2 pr ON mr.record_id  = pr.record_id
LEFT JOIN Medicine1 m      ON pr.medicine_id = m.medicine_id
ORDER BY p.full_name, mr.record_date;
GO
SELECT
    YEAR(bill_date)                 AS Year,
    MONTH(bill_date)                AS Month,
    COUNT(*)                        AS Total_Bills,
    SUM(total_amount)               AS Total_Revenue,
    SUM(paid_amount)                AS Amount_Collected,
    SUM(total_amount - paid_amount) AS Amount_Pending
FROM Bill2
GROUP BY YEAR(bill_date), MONTH(bill_date)
ORDER BY Year DESC, Month DESC;
GO
SELECT
    d.full_name                                                AS Doctor,
    d.specialization,
    COUNT(a.appt_id)                                          AS Total_Appointments,
    SUM(CASE WHEN a.status = 'Completed' THEN 1 ELSE 0 END)  AS Completed,
    SUM(CASE WHEN a.status = 'Cancelled' THEN 1 ELSE 0 END)  AS Cancelled,
    SUM(CASE WHEN a.status = 'Scheduled' THEN 1 ELSE 0 END)  AS Upcoming
FROM Doctor2 d
LEFT JOIN Appointment1 a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.full_name, d.specialization
ORDER BY Total_Appointments DESC;
GO
SELECT
    medicine_id,
    name,
    category,
    quantity_stock AS Stock_Remaining,
    unit_price,
    expiry_date
FROM Medicine2
WHERE quantity_stock < 50
   OR expiry_date < DATEADD(MONTH, 3, GETDATE())
ORDER BY quantity_stock ASC;
GO
SELECT
    lt.test_id,
    p.full_name AS Patient,
    d.full_name AS Ordered_By,
    lt.test_name,
    lt.test_date,
    lt.cost
FROM LabTest2 lt
JOIN Patient1 p ON lt.patient_id = p.patient_id
JOIN Doctor1  d ON lt.doctor_id  = d.doctor_id
WHERE lt.status = 'Pending'
ORDER BY lt.test_date ASC;
GO
SELECT
    adm.admission_id,
    p.full_name  AS Patient,
    r.room_no,
    r.ward_type,
    adm.admit_date,
    adm.reason
FROM Admission2 adm
JOIN Patient1 p ON adm.patient_id = p.patient_id
JOIN Room1    r ON adm.room_id    = r.room_id
WHERE adm.status = 'Active';
GO
SELECT
    p.full_name                      AS Patient,
    b.bill_id,
    b.total_amount,
    b.paid_amount,
    (b.total_amount - b.paid_amount) AS Balance_Due,
    b.payment_mode,
    b.status                         AS Payment_Status
FROM Bill2 b
JOIN Patient1 p ON b.patient_id = p.patient_id
ORDER BY b.bill_date DESC;
GO
SELECT
    dep.dept_name        AS Department,
    dep.location,
    COUNT(d.doctor_id)   AS Total_Doctors
FROM Department2 dep
LEFT JOIN Doctor2 d ON dep.dept_id = d.dept_id
GROUP BY dep.dept_id, dep.dept_name, dep.location
ORDER BY Total_Doctors DESC;
GO
SELECT
    room_id, room_no, ward_type, capacity, floor_no
FROM Room2
WHERE status = 'Available'
ORDER BY ward_type, floor_no;
GO
SELECT
    p.full_name     AS Patient,
    COUNT(lt.test_id) AS Total_Tests,
    SUM(lt.cost)    AS Total_Lab_Cost
FROM LabTest2 lt
JOIN Patient2 p ON lt.patient_id = p.patient_id
GROUP BY p.patient_id, p.full_name
ORDER BY Total_Lab_Cost DESC;
GO
SELECT
    n.nurse_id,
    n.full_name    AS Nurse_Name,
    dep.dept_name  AS Department,
    n.shift,
    n.contact_no,
    n.qualification
FROM Nurse2 n
JOIN Department1 dep ON n.dept_id = dep.dept_id
ORDER BY n.shift, dep.dept_name;
GO
SELECT
    p.full_name                      AS Patient,
    p.contact_no,
    b.bill_id,
    b.paid_amount,
    (b.total_amount - b.paid_amount) AS Balance_Due,
    b.status
FROM Bill2 b
JOIN Patient1 p ON b.patient_id = p.patient_id
WHERE b.status IN ('Pending', 'Partial')
ORDER BY Balance_Due DESC;
GO
SELECT
    r.room_no,
    r.ward_type,
    r.capacity,
    r.status,
    dep.dept_name AS Department,
    r.floor_no
FROM Room2 r
LEFT JOIN Department1 dep ON r.dept_id = dep.dept_id
ORDER BY r.ward_type, r.floor_no;
GO
SELECT
    p.full_name    AS Patient,
    d.full_name    AS Doctor,
    mr.diagnosis,
    m.name         AS Medicine,
    m.category,
    pr.dosage,
    pr.frequency,
    pr.duration,
    pr.quantity,
    m.unit_price,
    (pr.quantity * m.unit_price) AS Total_Cost
FROM Prescription2 pr
JOIN MedicalRecord2 mr ON pr.record_id   = mr.record_id
JOIN Patient2 p        ON mr.patient_id  = p.patient_id
JOIN Doctor2 d         ON mr.doctor_id   = d.doctor_id
JOIN Medicine2 m       ON pr.medicine_id = m.medicine_id
ORDER BY p.full_name;
GO
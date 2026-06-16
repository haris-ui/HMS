const express = require('express');
const cors = require('cors');
const oracledb = require('oracledb');
const path = require('path');

const app = express();
const port = 3000;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// Database connection configuration
const dbConfig = {
  user: "system",
  password: "SYSTEM",
  connectString: "localhost:1521/xe"
};

// Initialize Thick mode for Oracle 11g
try {
  oracledb.initOracleClient();
  console.log('Oracle Thick mode initialized.');
} catch (err) {
  console.error('Error initializing Oracle Thick mode:', err);
}

// Helper to run query
async function runQuery(query, params = [], options = {}) {
  let connection;
  try {
    connection = await oracledb.getConnection(dbConfig);
    const execOptions = {
      outFormat: oracledb.OUT_FORMAT_OBJECT,
      ...options
    };
    const result = await connection.execute(query, params, execOptions);
    return result.rows || result;
  } catch (err) {
    console.error('Database Error:', err);
    throw err;
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error('Error closing connection:', err);
      }
    }
  }
}

// ==========================================
// API Endpoints
// ==========================================

// Dashboard Stats
app.get('/api/stats', async (req, res) => {
  try {
    const patients = await runQuery('SELECT COUNT(*) AS count FROM Patient');
    const doctors = await runQuery('SELECT COUNT(*) AS count FROM Doctor');
    const departments = await runQuery('SELECT COUNT(*) AS count FROM Department');
    const appointments = await runQuery('SELECT COUNT(*) AS count FROM Appointment');

    res.json({
      guests: patients[0].COUNT,
      hotels: departments[0].COUNT,
      rooms: doctors[0].COUNT, // mapping to doctors for stats display
      reservations: appointments[0].COUNT,
    });
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch stats' });
  }
});

// Get Patients (formerly Guests)
app.get('/api/guests', async (req, res) => {
  try {
    const query = `
      SELECT p.patient_id AS "patientID", per.name AS "name", per.email AS "email", per.phone AS "phone"
      FROM Patient p
      JOIN Person per ON p.person_id = per.person_id
    `;
    const patients = await runQuery(query);
    res.json(patients);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch patients' });
  }
});

// Get Departments (formerly Hotels)
app.get('/api/hotels', async (req, res) => {
  try {
    const departments = await runQuery('SELECT dept_id AS "departmentID", dept_name AS "name", location AS "location" FROM Department');
    res.json(departments);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch departments' });
  }
});

// Get Rooms (Wards/Rooms)
app.get('/api/rooms', async (req, res) => {
  try {
    const query = `
      SELECT r.room_id AS "roomID", w.ward_name AS "wardName", r.room_no AS "roomNumber", r.room_type AS "type"
      FROM Room r
      JOIN Ward w ON r.ward_id = w.ward_id
    `;
    const rooms = await runQuery(query);
    res.json(rooms);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch rooms' });
  }
});

// Get Available Doctors (for Patient View)
app.get('/api/available-rooms', async (req, res) => {
  try {
    const query = `
      SELECT doc.doc_id AS "roomID", per.name AS "doctorName", d.dept_name AS "departmentName", 
             doc.specialization AS "qualification", 4.5 AS "doctorRating", 1500 AS "doctorRate"
      FROM Doctor doc
      JOIN Employee e ON doc.emp_id = e.emp_id
      JOIN Person per ON e.person_id = per.person_id
      JOIN Department d ON doc.dept_id = d.dept_id
    `;
    const doctors = await runQuery(query);
    res.json(doctors);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch doctors' });
  }
});

// Get Medicines (formerly Services)
app.get('/api/services', async (req, res) => {
  try {
    const query = 'SELECT med_id AS "medicineID", med_name AS "name", unit_price AS "price" FROM Medicine';
    const medicines = await runQuery(query);
    res.json(medicines);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch medicines' });
  }
});

// Get Appointments (formerly Reservations)
app.get('/api/reservations', async (req, res) => {
  try {
    const query = `
      SELECT a.appt_id AS "reservationID", p_per.name AS "patientName", d.dept_name AS "departmentName", 
             doc_per.name AS "doctorName", a.reason AS "reason", a.appt_date AS "appointmentDate", a.appt_time AS "appointmentTime"
      FROM Appointment a
      JOIN Patient p ON a.patient_id = p.patient_id
      JOIN Person p_per ON p.person_id = p_per.person_id
      JOIN Doctor doc ON a.doc_id = doc.doc_id
      JOIN Department d ON doc.dept_id = d.dept_id
      JOIN Employee e ON doc.emp_id = e.emp_id
      JOIN Person doc_per ON e.person_id = doc_per.person_id
    `;
    const appointments = await runQuery(query);
    res.json(appointments);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch appointments' });
  }
});

// ==========================================
// POST Endpoints (Insert Data)
// ==========================================

// Login
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  try {
    const query = `
      SELECT person_id AS "personID", name AS "name", role AS "role"
      FROM Person 
      WHERE email = :1 AND password = :2
    `;
    const users = await runQuery(query, [email, password]);
    if (users && users.length > 0) {
      // Get patientID if user is a USER
      let patientID = null;
      if (users[0].role === 'USER') {
        const pRows = await runQuery('SELECT patient_id AS "patientID" FROM Patient WHERE person_id = :1', [users[0].personID]);
        if (pRows.length > 0) patientID = pRows[0].patientID;
      }
      res.json({ success: true, user: { ...users[0], ROLE: users[0].role, NAME: users[0].name, PATIENTID: patientID } });
    } else {
      res.status(401).json({ success: false, message: 'Invalid credentials' });
    }
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Login failed' });
  }
});

// Add Patient (Register)
app.post('/api/guests', async (req, res) => {
  const { name, email, phone, password } = req.body;
  try {
    const pRows = await runQuery('SELECT NVL(MAX(person_id), 0) + 1 AS nextId FROM Person');
    const personId = pRows[0].NEXTID;

    const gRows = await runQuery('SELECT NVL(MAX(patient_id), 0) + 1 AS nextId FROM Patient');
    const patientId = gRows[0].NEXTID;

    const plsql = `
      BEGIN
        INSERT INTO Person (person_id, name, email, phone, password, role) 
        VALUES (:1, :2, :3, :4, :5, 'USER');
        
        INSERT INTO Patient (patient_id, phone, person_id) 
        VALUES (:6, :7, :8);
      END;
    `;
    await runQuery(plsql, [personId, name, email, phone, password || 'password123', patientId, phone, personId], { autoCommit: true });
    
    res.status(201).json({ success: true, guestId: patientId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to register patient' });
  }
});

// Add Department (formerly Hotel)
app.post('/api/hotels', async (req, res) => {
  const { name, address } = req.body;
  try {
    const rows = await runQuery('SELECT NVL(MAX(dept_id), 0) + 1 AS nextId FROM Department');
    const deptId = rows[0].NEXTID;

    await runQuery(
      'INSERT INTO Department (dept_id, dept_name, location, status) VALUES (:1, :2, :3, \'Active\')',
      [deptId, name, address],
      { autoCommit: true }
    );
    res.status(201).json({ success: true, hotelId: deptId });
  } catch (err) {
    res.status(500).json({ error: 'Failed to create department' });
  }
});

// Add Room (Ward Room)
app.post('/api/rooms', async (req, res) => {
  const { hotelID, floorNumber, price } = req.body; // hotelID -> wardID
  try {
    const rows = await runQuery('SELECT NVL(MAX(room_id), 0) + 1 AS nextId FROM Room');
    const roomId = rows[0].NEXTID;

    await runQuery(
      'INSERT INTO Room (room_id, ward_id, room_no, room_type, status) VALUES (:1, :2, :3, :4, \'Available\')',
      [roomId, hotelID, floorNumber, price],
      { autoCommit: true }
    );
    res.status(201).json({ success: true, roomId });
  } catch (err) {
    res.status(500).json({ error: 'Failed to create room' });
  }
});

// Add Appointment (formerly Reservation)
app.post('/api/reservations', async (req, res) => {
  const { guestID, roomID, noOfGuests, checkInDate, checkOutDate } = req.body; 
  // roomID in UI is used for Doctor selection in simple mapping
  try {
    const apptRows = await runQuery('SELECT NVL(MAX(appt_id), 0) + 1 AS nextId FROM Appointment');
    const apptId = apptRows[0].NEXTID;

    await runQuery(
      'INSERT INTO Appointment (appt_id, patient_id, doc_id, appt_date, appt_time, reason, status) VALUES (:1, :2, :3, TO_DATE(:4, \'YYYY-MM-DD\'), :5, :6, \'Scheduled\')',
      [apptId, guestID, roomID || 1, checkInDate, checkOutDate || '10:00 AM', noOfGuests || 'General Checkup'],
      { autoCommit: true }
    );
    
    res.status(201).json({ success: true, reservationId: apptId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to create appointment' });
  }
});

// Get Medicines (formerly Services)
app.get('/api/services', async (req, res) => {
  try {
    const medicines = await runQuery('SELECT med_id AS serviceID, med_name AS serviceName, category AS description, unit_price AS servicePrice FROM Medicine');
    res.json(medicines);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch medicines' });
  }
});


app.listen(port, () => {
  console.log(`Server is running at http://localhost:${port}`);
});

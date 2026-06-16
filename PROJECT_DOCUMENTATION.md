# LuxeCare Hospital Management System (HMS) - Project Documentation

## 1. Project Overview
LuxeCare Hospital Management System is a comprehensive web-based application designed to streamline hospital operations. It provides separate interfaces for patients and administrators, allowing for efficient appointment scheduling, patient record management, and hospital resource tracking.

The system transitions from a legacy "Hotel Management" structure to a modern "Hospital Management" system, ensuring all terminology and functionality are tailored for clinical environments.

---

## 2. Technology Stack
The project is built using a modern full-stack architecture:

*   **Frontend**: 
    *   **HTML5 & CSS3**: For structure and premium, responsive styling.
    *   **Vanilla JavaScript**: For dynamic UI updates and API interactions.
    *   **Lucide Icons**: For modern, clean iconography.
*   **Backend**: 
    *   **Node.js**: The runtime environment.
    *   **Express.js**: Web framework for building RESTful API endpoints.
*   **Database**: 
    *   **Oracle Database (11g/XE)**: Robust relational database for data persistence.
    *   **node-oracledb**: The official Oracle Database driver for Node.js.
*   **Middleware**:
    *   **CORS**: To handle cross-origin requests between the frontend and backend.
    *   **express.json()**: To parse incoming JSON payloads.

---

## 3. How It Works
The application follows a typical Client-Server model:

1.  **Authentication**: Users login via `login.html`. The system checks their credentials against the `Person` table and determines their role (`USER` for Patients, `ADMIN` for Administrators).
2.  **Patient Flow**: 
    *   Registered patients can view their dashboard (`user.html`).
    *   They can book appointments by selecting a department and a doctor.
    *   The data is sent via a `POST` request to the backend and stored in the `Appointment` table.
3.  **Admin Flow**: 
    *   Administrators access a comprehensive dashboard (`admin.html`).
    *   They can view real-time statistics (total patients, doctors, departments).
    *   They can manage patients, doctors, departments, and appointments through specialized management tabs.
4.  **Backend Logic**: `server.js` acts as the bridge. It receives HTTP requests, executes the corresponding SQL queries on the Oracle database, and returns the results as JSON.

---

## 4. Oracle Database Integration
The connection to Oracle is established in `server.js` using the `oracledb` package.

### Configuration
The connection settings are defined in the `dbConfig` object:
```javascript
const dbConfig = {
  user: "system",
  password: "SYSTEM",
  connectString: "localhost:1521/xe"
};
```

### Thick Mode
For compatibility with Oracle 11g, the driver is initialized in **Thick Mode**:
```javascript
oracledb.initOracleClient();
```

### Query Execution
A helper function `runQuery` is used to manage connections:
1.  **Get Connection**: `oracledb.getConnection(dbConfig)`
2.  **Execute**: `connection.execute(query, params, options)`
3.  **Release**: `connection.close()` (ensures no memory leaks).

---

## 5. Database Schema Walkthrough
The system uses a highly normalized schema (defined in `hospital_management_system.sql`):

*   **Person**: The base table for all users (Admin, Staff, Patients). Stores email, password, and roles.
*   **Patient**: Linked to `Person`. Stores clinical details like Blood Type and DOB.
*   **Employee / Doctor / Nurse**: Implements an Inheritance pattern. `Doctor` and `Nurse` are types of `Employee`, which is linked to `Person`.
*   **Department**: Represents hospital sections (Cardiology, Neurology, etc.).
*   **Ward & Room**: Tracks physical hospital capacity.
*   **Appointment**: Links Patients to Doctors with a specific date and reason.
*   **Admission & Treatment**: Manages inpatient stays and ongoing clinical care.
*   **Medicine & Prescription**: Tracks pharmacy stock and patient medications.
*   **Billing & Bill_Item**: Handles financial transactions and invoicing.

---

## 6. Codebase Walkthrough

### Backend (`/`)
*   **`server.js`**: The heart of the application. Contains all API routes:
    *   `GET /api/stats`: Fetches counts for the admin dashboard.
    *   `GET /api/guests`: Fetches patient list.
    *   `POST /api/login`: Validates user credentials.
    *   `POST /api/reservations`: Creates new appointments.
*   **`hospital_management_system.sql`**: Contains the full DDL (Data Definition Language) and DML (Data Manipulation Language) for the project.

### Frontend (`/public`)
*   **`index.html`**: The landing page of the system.
*   **`login.js`**: Handles the login form submission and session storage.
*   **`user.html` / `user.js`**: The patient interface. Features a multi-step booking form.
*   **`admin.html` / `app.js`**: The administrative interface. Uses a tabbed navigation system to manage different entities.
*   **`register.html` / `register.js`**: Allows new patients to create an account.

---

## 7. Key Features
*   **Role-Based Access Control**: Secure separation between Patient and Admin functionalities.
*   **Dynamic Dashboards**: Real-time data visualization for hospital stats.
*   **Multi-Step Booking**: A user-friendly, paginated form for scheduling appointments.
*   **Comprehensive Data Management**: Full CRUD (Create, Read, Update, Delete) potential for hospital resources.
*   **Automated ID Generation**: Uses SQL logic to calculate the next available ID for new entries.

# LuxeStay Hotel Management System

A full-stack Hotel Management Dashboard connected to a legacy Oracle 11g database.

## Prerequisites

Before running this project, ensure you have the following installed on your machine:

1. **Oracle Database 11g Express Edition**: Ensure it is running and accessible locally.
2. **Node.js**: (Version 14.x or higher recommended).
3. **Oracle Client Binaries (Thick Mode)**: Because this project connects to Oracle 11g, the `node-oracledb` library runs in **Thick Mode**. If you have Oracle 11g installed locally, the required binaries (e.g., `oci.dll` on Windows) are usually already in your system's `PATH` variable. 

---

## 1. Database Setup

First, you need to initialize the database schema and populate it with the default seed data (Hotels, Rooms, Services, and default Users).

1. Open a terminal or command prompt in the root of the project folder.
2. Run the SQL script using `sqlplus`:
   ```bash
   sqlplus system/SYSTEM @hotel.sql
   ```
   *(Note: Replace `SYSTEM` with your actual system password if it differs).*

This will drop any existing tables, recreate the schema, and insert the sample data.

---

## 2. Backend Setup

Next, install the required Node.js dependencies.

1. Open a terminal in the root of the project folder.
2. Run the following command:
   ```bash
   npm install express cors oracledb
   ```

---

## 3. Running the Application

1. Start the Node.js server:
   ```bash
   node server.js
   ```
2. You should see a message in the console indicating:
   ```text
   Oracle Thick mode initialized.
   Server is running at http://localhost:3000
   ```
3. Open your web browser and navigate to:
   **[http://localhost:3000](http://localhost:3000)**

---

## 4. Default Accounts

The `hotel.sql` script creates two default accounts for testing purposes:

### Admin Account (Full Access)
- **Email:** `admin@luxe.com`
- **Password:** `admin`
- *Use this account to access the Admin Dashboard, view statistics, and manage Guests, Hotels, Rooms, and Reservations.*

### User Account (Booking Access)
- **Email:** `user@luxe.com`
- **Password:** `user`
- *Use this account to access the User Dashboard, view available rooms, select services, and make reservations.*

---

## Troubleshooting

- **Error: ORA-12541: TNS:no listener**
  Ensure that the Oracle Database service and the Oracle TNS Listener service are running in your Windows Services manager (`services.msc`).
- **Error initializing Oracle Thick mode / NJS-045**
  This means Node.js cannot find the Oracle Client libraries. Ensure your Oracle 11g `bin` directory (e.g., `C:\oraclexe\app\oracle\product\11.2.0\server\bin`) is in your system's Environment Variables `PATH`.

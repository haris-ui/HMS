const oracledb = require('oracledb');

async function testConnection() {
  try {
    // Try initializing thick mode. We can pass libDir if needed, but if sqlplus is in PATH, 
    // it might just work if we call it without arguments, or we might need to find the Oracle Home.
    oracledb.initOracleClient();
    console.log("Thick mode initialized.");
  } catch (err) {
    console.log("Thick mode initialization failed. Might not find client libraries.", err.message);
  }

  try {
    const connection = await oracledb.getConnection({
      user: "system",
      password: "SYSTEM",
      connectString: "localhost:1521/xe" // try xe
    });
    console.log("Successfully connected to Oracle Database (XE)!");
    await connection.close();
  } catch (err) {
    console.error("Error connecting:", err.message);
  }
}

testConnection();

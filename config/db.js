const sql = require('mssql');

const config = {
    user: "your_username",
    password: "your_password",
    server: "locahost",
    database: "remmogo",
    options: {
        encrypt: true, // for azure
        trustServerCertificate: true // change to true for local dev / self-signed certs
    }
};

module.exports = sql.connect(config); 
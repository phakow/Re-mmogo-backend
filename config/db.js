const sql = require('mssql');
require('dotenv').config();//loads environment variables from .env file

const config = {
    //for server and database, reads values from environment variables defined in .env file
    //env variables prevent hardcoding sensitive info in code. 
    server: process.env.DB_SERVER,  
    database: process.env.DB_NAME,
    
    // no user and password needed for Windows Authentication

    options: {
        trustedConnection: true,      // tells mssql to use Windows Auth instead of user/password
        trustServerCertificate: true, // required for local development
        instanceName: 'SQLEXPRESS'    // specifies the SQL Server instance name

        // removed "encrypt:true" - not needed for local development with Windows Auth
        //may cause local connection issues
    }
};

const poolPromise = sql.connect(config)//initiate connection pool. Efficient management of multiple DB connections.
    .then(pool => {
        console.log('Connected to SQL Server');
        return pool;
    })
    .catch(err => {
        // added error handling — without this, if DB connection fails the app silently breaks
        console.error('Database connection failed:', err);
        process.exit(1);//exit the app if DB connection fails.
    });

module.exports = { sql, poolPromise };
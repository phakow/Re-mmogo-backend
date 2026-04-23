--RUN THIS FILE ON YOUR SQL SERVER 

create database remmogo
go

use remmogo -- all tables will be created inside the db
go

create table Users(
id INT PRIMARY KEY IDENTITY, 
    name VARCHAR(100) NOT NULL,  
    email VARCHAR(100) NOT NULL UNIQUE, 
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,     -- hashed password, never stored as plain text
    role VARCHAR(20) DEFAULT 'member',  -- role is either 'member' or 'signatory'
    created_at DATETIME DEFAULT GETDATE() -- timestamp of when they registered
);

--created by links go back to the users who created it
CREATE TABLE Groups (
    id INT PRIMARY KEY IDENTITY,
    name VARCHAR(100) NOT NULL, -- name of the motshelo group
    created_by INT FOREIGN KEY REFERENCES Users(id),-- which user registered this group
    created_at DATETIME DEFAULT GETDATE()
);

--LInks users to groups
--user can belong to multiple groups 
CREATE TABLE Members (
    id INT PRIMARY KEY IDENTITY,
    userId INT NOT NULL FOREIGN KEY REFERENCES Users(id), -- must be a real user
    groupId INT NOT NULL FOREIGN KEY REFERENCES Groups(id), -- must be a real group
    role VARCHAR(20) DEFAULT 'member' -- 'member' or 'signatory'
);


--monthly payments of 1000 that each member makes
--must always be appproved by signatory
CREATE TABLE Contributions (
    id INT PRIMARY KEY IDENTITY,
    memberId INT NOT NULL FOREIGN KEY REFERENCES Members(id),-- who made the contribution
    groupId INT NOT NULL FOREIGN KEY REFERENCES Groups(id),-- which group it belongs to
    amount DECIMAL(10,2) DEFAULT 1000.00, -- always P1000, 
    month INT NOT NULL,-- 1-12, which month this contribution is for
    year INT NOT NULL, -- which year
    approved BIT DEFAULT 0,-- 0 for pending, 1 for approved
    approved_by INT FOREIGN KEY REFERENCES Users(id),-- which signatory approved it,
    created_at DATETIME DEFAULT GETDATE()
);

--loan requests made by members
--needs to get approved by 2 signatories, tracked by approved count
--interest rate is 20% monthly
CREATE TABLE Loans (
    id INT PRIMARY KEY IDENTITY,
    memberId INT NOT NULL FOREIGN KEY REFERENCES Members(id),-- who is requesting the loan
    groupId INT NOT NULL FOREIGN KEY REFERENCES Groups(id),-- which group's pool the loan comes from
    amount DECIMAL(10,2) NOT NULL, -- original loan amount
    balance DECIMAL(10,2) NOT NULL, -- remaining balance to be paid back
    interest_rate DECIMAL(5,2) DEFAULT 20.00,-- 20% monthly
    approved_count INT DEFAULT 0,-- starts at 0, needs to reach 2 for approval
    status VARCHAR(20) DEFAULT 'pending', -- 'pending', 'approved', or 'rejected'
    created_at DATETIME DEFAULT GETDATE()
);

--for every row, one signatory approves one loan
-- When this table has 2 rows for the same loanId, the loan is fully approved
--approverId must be a signatory
CREATE TABLE LoanApprovals (
    id INT PRIMARY KEY IDENTITY,
    loanId INT NOT NULL FOREIGN KEY REFERENCES Loans(id),-- which loan is being approved
    approverId INT NOT NULL FOREIGN KEY REFERENCES Users(id),-- which signatory approved it
    approved_at DATETIME DEFAULT GETDATE()-- when they approved it
);


--covered both loan repayments and monthly contributions
CREATE TABLE Payments (
    id INT PRIMARY KEY IDENTITY,
    memberId INT NOT NULL FOREIGN KEY REFERENCES Members(id),-- who made the payment
    loanId INT FOREIGN KEY REFERENCES Loans(id),-- nullable — only filled if type = 'loan'
    amount DECIMAL(10,2) NOT NULL,
    type VARCHAR(20) NOT NULL, -- 'loan' or 'contribution'
    approved BIT DEFAULT 0, -- 0 for pending, 1 for approved by signatory
    approved_by INT FOREIGN KEY REFERENCES Users(id), -- which signatory approved it
    created_at DATETIME DEFAULT GETDATE()
);



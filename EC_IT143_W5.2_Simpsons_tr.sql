/*
=========================================================
ASSIGNMENT 5.2 - SIMPSONS DATABASE SETUP
Author: Tyler Robinson
Community: Simpsons Consumer Financial Transactions
Purpose: Create database, tables, relationships,
and sample financial transaction records.
=========================================================
*/

-- STEP 1: CREATE DATABASE

IF DB_ID('Simpsons') IS NULL
BEGIN
    CREATE DATABASE Simpsons;
END;
GO

USE Simpsons;
GO

-- STEP 2: CREATE FAMILY DATA TABLE

CREATE TABLE dbo.Family_Data
(
    Family_ID INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(100) NOT NULL UNIQUE,
    Department VARCHAR(100) NOT NULL
);
GO

-- STEP 3: CREATE PLANET EXPRESS TRANSACTION TABLE

CREATE TABLE dbo.Planet_Express
(
    Transaction_ID INT IDENTITY(1,1) PRIMARY KEY,
    Card_Member VARCHAR(100) NOT NULL,
    Transaction_Date DATE NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Description VARCHAR(150),
    Amount DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_PlanetExpress_Family
        FOREIGN KEY (Card_Member)
        REFERENCES dbo.Family_Data(Name),

    CONSTRAINT CK_PlanetExpress_Amount
        CHECK (Amount >= 0)
);
GO

-- STEP 4: CREATE FBS VIZA COSTMO TRANSACTION TABLE

CREATE TABLE dbo.FBS_Viza_Costmo
(
    Transaction_ID INT IDENTITY(1,1) PRIMARY KEY,
    Member_Name VARCHAR(100) NOT NULL,
    Transaction_Date DATE NOT NULL,
    Description VARCHAR(150),
    Debit DECIMAL(10,2) NOT NULL DEFAULT 0,
    Credit DECIMAL(10,2) NOT NULL DEFAULT 0,

    CONSTRAINT FK_FBS_Family
        FOREIGN KEY (Member_Name)
        REFERENCES dbo.Family_Data(Name),

    CONSTRAINT CK_FBS_Debit
        CHECK (Debit >= 0),

    CONSTRAINT CK_FBS_Credit
        CHECK (Credit >= 0)
);
GO

-- STEP 5: INSERT FAMILY MEMBERS

INSERT INTO dbo.Family_Data
    (Name, Department)
VALUES
    ('Homer Simpson', 'Nuclear Operations'),
    ('Marge Simpson', 'Household Management'),
    ('Bart Simpson', 'Education'),
    ('Lisa Simpson', 'Education'),
    ('Maggie Simpson', 'Household Management');
GO

-- STEP 6: INSERT PLANET EXPRESS TRANSACTIONS

INSERT INTO dbo.Planet_Express
    (Card_Member, Transaction_Date, Category, Description, Amount)
VALUES
    ('Homer Simpson', '2026-11-01', 'Food', 'Restaurant purchase', 85.50),
    ('Homer Simpson', '2026-11-03', 'Entertainment', 'Movie tickets', 45.00),
    ('Homer Simpson', '2026-11-05', 'Transportation', 'Fuel purchase', 60.00),
    ('Homer Simpson', '2026-11-10', 'Food', 'Grocery shopping', 120.00),

    ('Marge Simpson', '2026-11-02', 'Household', 'Household supplies', 95.00),
    ('Marge Simpson', '2026-11-06', 'Food', 'Grocery shopping', 145.00),
    ('Marge Simpson', '2026-11-12', 'Clothing', 'Clothing purchase', 75.00),

    ('Bart Simpson', '2026-11-04', 'Entertainment', 'Video games', 65.00),
    ('Bart Simpson', '2026-11-08', 'Food', 'Restaurant purchase', 35.00),
    ('Bart Simpson', '2026-11-14', 'Education', 'School supplies', 25.00),

    ('Lisa Simpson', '2026-11-03', 'Education', 'Books', 55.00),
    ('Lisa Simpson', '2026-11-09', 'Food', 'Lunch purchase', 20.00),
    ('Lisa Simpson', '2026-11-15', 'Entertainment', 'Music purchase', 30.00),

    ('Maggie Simpson', '2026-11-07', 'Household', 'Baby supplies', 50.00),
    ('Maggie Simpson', '2026-11-13', 'Clothing', 'Clothing purchase', 40.00);
GO

-- STEP 7: INSERT FBS VIZA COSTMO TRANSACTIONS

INSERT INTO dbo.FBS_Viza_Costmo
    (Member_Name, Transaction_Date, Description, Debit, Credit)
VALUES
    ('Homer Simpson', '2026-11-01', 'Grocery purchase', 150.00, 0),
    ('Homer Simpson', '2026-11-05', 'Card payment', 0, 100.00),
    ('Homer Simpson', '2026-11-10', 'Gas purchase', 65.00, 0),

    ('Marge Simpson', '2026-11-02', 'Household purchase', 80.00, 0),
    ('Marge Simpson', '2026-11-08', 'Card payment', 0, 80.00),

    ('Bart Simpson', '2026-11-03', 'Entertainment purchase', 45.00, 0),
    ('Bart Simpson', '2026-11-12', 'Card payment', 0, 25.00),

    ('Lisa Simpson', '2026-11-04', 'Book purchase', 35.00, 0),
    ('Lisa Simpson', '2026-11-11', 'Card payment', 0, 35.00),

    ('Maggie Simpson', '2026-11-06', 'Household purchase', 25.00, 0),
    ('Maggie Simpson', '2026-11-14', 'Card payment', 0, 10.00);
GO

-- STEP 8: VERIFY DATABASE TABLES

SELECT * FROM dbo.Family_Data;
SELECT * FROM dbo.Planet_Express;
SELECT * FROM dbo.FBS_Viza_Costmo;
GO

/*
=========================================================
END OF SIMPSONS DATABASE SETUP
=========================================================
*/

/*
=========================================================
EC_IT143_W5.2 - MY COMMUNITIES QUESTION AND ANSWER SCRIPT
Author: Tyler Robinson
Community: Simpsons Consumer Financial Transactions
Database: Simpsons
Date: November 26, 2026

Purpose:
Answer four questions about consumer spending,
transaction categories, debit and credit activity,
and department spending.

All records used in this demonstration are fictional
sample data created for this assignment walkthrough.
=========================================================
*/

USE Simpsons;
GO

/*
=========================================================
QUESTION 1: PLANET EXPRESS SPENDING BY MEMBER
Original Author: Tyler Robinson

Question:
Which Simpsons family members have the highest total
spending on the Planet Express credit card, and how
much does each member spend?
=========================================================
*/

SELECT
    fd.Name AS FamilyMember,
    SUM(pe.Amount) AS TotalSpending,
    COUNT(pe.Transaction_ID) AS TransactionCount
FROM dbo.Family_Data AS fd
INNER JOIN dbo.Planet_Express AS pe
    ON fd.Name = pe.Card_Member
GROUP BY
    fd.Name
ORDER BY
    TotalSpending DESC;
GO

/*
=========================================================
QUESTION 2: SPENDING BY TRANSACTION CATEGORY
Original Author: Tyler Robinson

Question:
Which spending categories account for the largest
portion of transactions made by Simpsons family members
using the Planet Express card?
=========================================================
*/

SELECT
    pe.Category,
    SUM(pe.Amount) AS TotalCategorySpending,
    COUNT(pe.Transaction_ID) AS TransactionCount,
    AVG(pe.Amount) AS AverageTransactionAmount
FROM dbo.Planet_Express AS pe
INNER JOIN dbo.Family_Data AS fd
    ON pe.Card_Member = fd.Name
GROUP BY
    pe.Category
ORDER BY
    TotalCategorySpending DESC;
GO

/*
=========================================================
QUESTION 3: DEBIT AND CREDIT ACTIVITY
Original Author: Tyler Robinson

Question:
Which Simpsons family members have the highest total
debit and credit activity through the FBS Viza Costmo
card, and how do their transaction totals compare?
=========================================================
*/

SELECT
    fd.Name AS FamilyMember,
    SUM(f.Debit) AS TotalDebit,
    SUM(f.Credit) AS TotalCredit,
    COUNT(f.Transaction_ID) AS TransactionCount
FROM dbo.Family_Data AS fd
INNER JOIN dbo.FBS_Viza_Costmo AS f
    ON fd.Name = f.Member_Name
GROUP BY
    fd.Name
ORDER BY
    TotalDebit DESC,
    TotalCredit DESC;
GO

/*
=========================================================
QUESTION 4: DEPARTMENT SPENDING
Original Author: Blessing Amos

Question:
Are there particular departments whose employees
account for the highest total spending through the
Planet Express credit card?
=========================================================
*/

SELECT
    fd.Department,
    fd.Name AS FamilyMember,
    SUM(pe.Amount) AS TotalSpending,
    COUNT(pe.Transaction_ID) AS TransactionCount
FROM dbo.Family_Data AS fd
INNER JOIN dbo.Planet_Express AS pe
    ON fd.Name = pe.Card_Member
GROUP BY
    fd.Department,
    fd.Name
ORDER BY
    TotalSpending DESC;
GO

/*
=========================================================
END OF SIMPSONS QUESTION AND ANSWER SCRIPT
=========================================================
*/

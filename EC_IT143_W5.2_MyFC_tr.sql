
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
/*
=========================================================
EC_IT143_W5.2 - MY COMMUNITIES QUESTION AND ANSWER SCRIPT
Author: Tyler Robinson
Community: MyFC Soccer Community
Database: MyFC
Date: November 26, 2026

Purpose:
Answer four questions about soccer teams, players,
salary expenses, and player positions.

All records used in this demonstration are fictional
sample data created for this assignment walkthrough.
=========================================================
*/

USE MyFC;
GO

/*
=========================================================
QUESTION 1: TEAM PLAYER COUNTS
Original Author: Tyler Robinson

Question:
Which soccer teams have the highest number of registered
players, and how many players are assigned to each team?
=========================================================
*/

SELECT
    t.t_code AS TeamCode,
    t.t_name AS TeamName,
    COUNT(p.pl_id) AS PlayerCount
FROM dbo.tblTeamDim AS t
LEFT JOIN dbo.tblPlayerDim AS p
    ON t.t_id = p.t_id
GROUP BY
    t.t_code,
    t.t_name
ORDER BY
    PlayerCount DESC;
GO

/*
=========================================================
QUESTION 2: TEAM AND POSITION SALARY EXPENSES
Original Author: Selorm Yao Junior Ahiabor

Question:
Which soccer teams have the highest total player salary
expenses, and which positions account for the largest
share of those expenses?
=========================================================
*/

WITH LatestSalary AS
(
    SELECT
        pl_id,
        mtd_salary,
        as_of_date,
        ROW_NUMBER() OVER
        (
            PARTITION BY pl_id
            ORDER BY as_of_date DESC, salary_id DESC
        ) AS RowNum
    FROM dbo.tblPlayerFact
)
SELECT
    t.t_code AS TeamCode,
    pos.p_name AS PositionName,
    p.pl_id AS PlayerID,
    ls.mtd_salary AS PlayerSalary,

    SUM(ls.mtd_salary) OVER
    (
        PARTITION BY t.t_code
    ) AS TeamSalaryTotal,

    SUM(ls.mtd_salary) OVER
    (
        PARTITION BY t.t_code, pos.p_name
    ) AS PositionSalaryTotal

FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblTeamDim AS t
    ON p.t_id = t.t_id
INNER JOIN dbo.tblPositionDim AS pos
    ON p.p_id = pos.p_id
INNER JOIN LatestSalary AS ls
    ON p.pl_id = ls.pl_id
WHERE ls.RowNum = 1
ORDER BY
    TeamSalaryTotal DESC,
    PositionSalaryTotal DESC;
GO

/*
=========================================================
QUESTION 3: AVERAGE SALARY BY POSITION
Original Author: Tyler Robinson

Question:
Which player positions have the highest average reported
monthly salaries, and how do salary expenses differ
between positions?
=========================================================
*/

WITH LatestSalary AS
(
    SELECT
        pl_id,
        mtd_salary,
        as_of_date,
        ROW_NUMBER() OVER
        (
            PARTITION BY pl_id
            ORDER BY as_of_date DESC, salary_id DESC
        ) AS RowNum
    FROM dbo.tblPlayerFact
)
SELECT
    pos.p_name AS PositionName,
    COUNT(p.pl_id) AS PlayerCount,
    AVG(ls.mtd_salary) AS AverageMonthlySalary,
    SUM(ls.mtd_salary) AS TotalMonthlySalary
FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblPositionDim AS pos
    ON p.p_id = pos.p_id
INNER JOIN LatestSalary AS ls
    ON p.pl_id = ls.pl_id
WHERE ls.RowNum = 1
GROUP BY
    pos.p_name
ORDER BY
    AverageMonthlySalary DESC;
GO

/*
=========================================================
QUESTION 4: PLAYER DISTRIBUTION BY TEAM AND POSITION
Original Author: Tyler Robinson

Question:
How are players distributed across positions within each
soccer team, and are certain positions more heavily
represented on particular teams?
=========================================================
*/

SELECT
    t.t_code AS TeamCode,
    t.t_name AS TeamName,
    pos.p_name AS PositionName,
    COUNT(p.pl_id) AS PlayerCount
FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblTeamDim AS t
    ON p.t_id = t.t_id
INNER JOIN dbo.tblPositionDim AS pos
    ON p.p_id = pos.p_id
GROUP BY
    t.t_code,
    t.t_name,
    pos.p_name
ORDER BY
    t.t_code,
    PlayerCount DESC;
GO

/*
=========================================================
END OF MYFC QUESTION AND ANSWER SCRIPT
=========================================================
*/

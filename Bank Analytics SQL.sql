use data_analyst;
DESC customers;
DESC loandetails_factable;
DESC otherdata;
DESC bankmasterdata;
alter table loandetails_factable
RENAME COLUMN `Account ID` TO `Account_Id`;

alter table bankmasterdata
RENAME COLUMN`ï»¿Account ID` TO `Account_Id`;
select * from bankmasterdata;
alter table otherdata
RENAME COLUMN`Account ID` TO `Account_Id`;
alter table loan_dashboard_data
RENAME COLUMN`ï»¿Account ID` TO `Account_Id`;
alter table loan_dashboard_final
RENAME COLUMN`ï»¿Account ID` TO `Account_Id`;

#####################  JOIN   #################################3
select * from otherdata;
SELECT
    c.*,
    l.*,
    b.*
FROM customers c
INNER JOIN loandetails_factable l
    ON c.`Client id` = l.`Client id`
INNER JOIN bankmasterdata b
    ON l.`Account_Id` = b.`Account_Id`;
    
   # SELECT COUNT(*) FROM customers;

#SELECT COUNT(*) FROM loandetails_factable;

#SELECT COUNT(*) FROM bankmasterdata;
    ################


##############################################3

CREATE TABLE loan_dashboard_data AS
SELECT
    c.`Client id`,
    c.`Client Name`,
    c.`Age`,
    c.`Age _T`,
    c.`Religion`,
    c.`State Name`,
    c.`Region Name`,
    c.City,
    c.`Gender ID`,
    c.`Home Ownership`,
    c.Caste,
    l.`Account_Id`,
    l.`Loan Amount`,
    l.`Funded Amount`,
    l.`Funded Amount Inv`,
    l.`Loan Status`,
    l.`Grrade`,
    l.`Sub Grade`,
    l.`Product Code`,
    l.`Verification Status`,
    l.`Application Type`,
    l.`Disbursement Date`,
    l.`Closed Date`,
    l.Term,
    l.`Int Rate`,
    l.`Total Pymnt`,
    l.`Total Pymnt Inv`,
    l.`Total Rec Prncp`,
    l.`Total Rrec Int`,
    l.`Total Rec Late fee`,
    l.Recoveries,
    l.`Collection Recovery fee`,
    b.`BH Name`,
    b.`Bank Name`,
    b.`Branch Name`,
    b.`Center Id`,
    b.`Credif Officer Name`,
    b.`Disb By`
FROM customers c
INNER JOIN loandetails_factable l
    ON c.`Client id` = l.`Client id`
INNER JOIN bankmasterdata b
    ON l.`Account_Id` = b.`Account_Id`;
    
    CREATE TABLE loan_dashboard_final AS
SELECT
    l.*,
    o.`Is Delinquent Loan`,
    o.`Is Default Loan`,
    o.`Delinq 2 Yrs`
FROM loan_dashboard_data l
LEFT JOIN otherdata o
ON l.`Account_Id` = o.`Account_Id`;
    
    ####### TOTAL LOAN FUNDED 
SELECT
SUM(`Funded Amount`) AS Total_Loan_Amount_Funded
FROM loandetails_factable;
    #################ttoal loan 
SELECT
COUNT(`Account_Id`) AS Total_Loans
FROM loan_dashboard_data;

################total collection
SELECT
SUM(`Total Pymnt`) AS Total_Collection
FROM loan_dashboard_data;

#############Total Interest
SELECT
SUM(`Total Rrec Int`) AS Total_Interest
FROM loan_dashboard_data;

#################Branch-Wise (Interest, Fees, Total Revenue)


SELECT
`Branch Name`,
SUM(`Total Rrec Int`) AS Interest,
SUM(`Total Rec Late fee`) AS Fees,
SUM(`Total Rrec Int` + `Total Rec Late fee`) AS Total_Revenue
FROM loan_dashboard_data
GROUP BY `Branch Name`
ORDER BY Total_Revenue DESC;

###############. State-Wise Loan

SELECT
`State Name`,
SUM(`Funded Amount`) AS Loan_Amount
FROM loan_dashboard_data
GROUP BY `State Name`
ORDER BY Loan_Amount DESC;

################Religion-wise Loan

SELECT
Religion,
SUM(`Funded Amount`) AS Loan_Amount
FROM loan_dashboard_data
GROUP BY Religion
ORDER BY Loan_Amount DESC;

################8. Product Group-wise Loan
SELECT
`Product Code`,
SUM(`Funded Amount`) AS Loan_Amount
FROM loan_dashboard_data
GROUP BY `Product Code`
ORDER BY Loan_Amount DESC;

######### loan Disbursement Trend
DESC loan_dashboard_data;
SELECT `Disbursement Date`
FROM loan_dashboard_data;

SELECT
    YEAR(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y')) AS Year,
    MONTHNAME(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y')) AS Month,
    SUM(`Funded Amount`) AS Loan_Funded
FROM loan_dashboard_data
GROUP BY
    YEAR(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y')),
    MONTH(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y')),
    MONTHNAME(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y'))
ORDER BY
    YEAR(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y')),
    MONTH(STR_TO_DATE(`Disbursement Date`, '%d-%m-%Y'));



################Grade-wise Loan
SELECT
Grrade,
SUM(`Funded Amount`) AS Loan_Amount
FROM loan_dashboard_data
GROUP BY Grrade
ORDER BY Grrade;




############
#SELECT DISTINCT `Is Default Loan`FROM loan_dashboard_final;

#SELECT DISTINCT `Is Delinquent Loan`FROM loan_dashboard_final;

##########11. Count of Default Loans
SELECT
COUNT(*) AS Default_Loan_Count
FROM loan_dashboard_final
WHERE `Is Default Loan` = 'Y';

############12. Count of Delinquent Clients
SELECT
COUNT(DISTINCT `Client id`) AS Delinquent_Client_Count
FROM loan_dashboard_final
WHERE `Is Delinquent Loan` = 'Y';

############13. Delinquent Loan Rate
SELECT
ROUND(
    COUNT(CASE WHEN `Is Delinquent Loan` = 'Y' THEN 1 END) * 100.0
    / COUNT(*),
    2
) AS Delinquent_Loan_Rate
FROM loan_dashboard_final;

#############14. Default Loan Rate

SELECT
ROUND(
    COUNT(CASE WHEN `Is Default Loan` = 'Y' THEN 1 END) * 100.0
    / COUNT(*),
    2
) AS Default_Loan_Rate
FROM loan_dashboard_final;

########15. Loan Status-wise Loan

SELECT
    `Loan Status`,
    COUNT(`Account_ID`) AS Total_Loans,
    SUM(`Funded Amount`) AS Total_Funded_Amount
FROM loan_dashboard_final
GROUP BY `Loan Status`
ORDER BY Total_Loans DESC;

############16. Age Group-wise Loan
ALTER TABLE loan_dashboard_final
RENAME COLUMN `Age _T` TO `Age_T`;

SELECT
CASE
    WHEN Age_T BETWEEN 18 AND 25 THEN '18-25'
    WHEN Age_T BETWEEN 26 AND 35 THEN '26-35'
    WHEN Age_T BETWEEN 36 AND 45 THEN '36-45'
    WHEN Age_T BETWEEN 46 AND 55 THEN '46-55'
    ELSE '56+'
END AS Age_Group,
COUNT(`Account_ID`) AS Total_Loans,
SUM(`Funded Amount`) AS Total_Funded_Amount
FROM loan_dashboard_final
GROUP BY Age_Group
ORDER BY Age_Group;

#################17. No Verified Loan
SELECT
COUNT(`Account_ID`) AS Not_Verified_Loans
FROM loan_dashboard_final
WHERE `Verification Status` = 'Not Verified';

############18. Loan Maturity (Term-wise)
SELECT
Term,
COUNT(`Account_ID`) AS Total_Loans,
SUM(`Funded Amount`) AS Total_Funded_Amount
FROM loan_dashboard_final
GROUP BY Term
ORDER BY Term;


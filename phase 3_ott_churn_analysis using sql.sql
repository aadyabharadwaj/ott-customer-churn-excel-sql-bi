CREATE DATABASE ott_churn;
USE ott_churn;

IF OBJECT_ID('dbo.Customers_Clean') IS NOT NULL DROP TABLE dbo.Customers_Clean;
IF OBJECT_ID('dbo.Subscription_Clean') IS NOT NULL DROP TABLE dbo.Subscription_Clean;
IF OBJECT_ID('dbo.Usage_Clean') IS NOT NULL DROP TABLE dbo.Usage_Clean;
IF OBJECT_ID('dbo.Support_Clean') IS NOT NULL DROP TABLE dbo.Support_Clean;
IF OBJECT_ID('dbo.Churn_Clean') IS NOT NULL DROP TABLE dbo.Churn_Clean;

SELECT DISTINCT * INTO dbo.Customers_Clean FROM [dbo].[Customers$];
SELECT DISTINCT * INTO dbo.Subscription_Clean FROM [dbo].[Subscription$];
SELECT DISTINCT * INTO dbo.Usage_Clean FROM [dbo].[Usage$];
SELECT DISTINCT * INTO dbo.Support_Clean FROM [dbo].[Support$];
SELECT DISTINCT * INTO dbo.Churn_Clean FROM [dbo].[Churn$];

SELECT s.SubscriptionType, COUNT(s.CustomerID) AS Total_Customers, 
SUM(CASE WHEN ch.Status = 'Churned' THEN 1 ELSE 0 END) AS Churned_Customers,
ROUND((SUM(CASE WHEN ch.Status = 'Churned' THEN 1 ELSE 0 END) * 100.0) / COUNT(s.CustomerID), 2) AS Churn_Rate_Pct 
FROM dbo.Subscription_Clean s 
JOIN dbo.Churn_Clean ch ON s.CustomerID = ch.CustomerID 
GROUP BY s.SubscriptionType;

SELECT c.City, ROUND(AVG(CAST(ch.RevenueGenerated AS FLOAT)), 2) AS Avg_Revenue
FROM dbo.Customers_Clean c
JOIN dbo.Churn_Clean ch ON c.CustomerID = ch.CustomerID
GROUP BY c.City
ORDER BY Avg_Revenue DESC;

SELECT u.CustomerID, u.WatchHoursPerWeek, s.SupportTickets, c.Status
FROM dbo.Usage_Clean u
JOIN dbo.Support_Clean s ON u.CustomerID = s.CustomerID
JOIN dbo.Churn_Clean c ON u.CustomerID = c.CustomerID
WHERE u.WatchHoursPerWeek < 10 
AND s.SupportTickets > 2 
AND c.Status = 'Churned';

SELECT 
    COUNT(CASE WHEN UpgradeOffered = 'Yes' THEN 1 END) AS Total_Offered,
    COUNT(CASE WHEN UpgradeOffered = 'Yes' AND UpgradeAccepted = 'Yes' THEN 1 END) AS Total_Accepted,
    ROUND((COUNT(CASE WHEN UpgradeOffered = 'Yes' AND UpgradeAccepted = 'Yes' THEN 1 END) * 100.0) / NULLIF(COUNT(CASE WHEN UpgradeOffered = 'Yes' THEN 1 END), 0), 2) AS Acceptance_Rate_Pct
FROM dbo.Churn_Clean;

WITH RankedCustomers AS (
    SELECT 
        CustomerID,
        RevenueGenerated,
        RANK() OVER(ORDER BY RevenueGenerated DESC) as Revenue_Rank
    FROM dbo.Churn_Clean
)
SELECT CustomerID, RevenueGenerated, Revenue_Rank
FROM RankedCustomers
WHERE Revenue_Rank <= 10;

SELECT 
    CASE 
        WHEN DATEDIFF(day, c.JoinDate, '2024-01-01') < 365 THEN '0-1 Year'
        WHEN DATEDIFF(day, c.JoinDate, '2024-01-01') BETWEEN 365 AND 730 THEN '1-2 Years'
        ELSE '2+ Years'
    END AS Tenure_Bucket,
    COUNT(c.CustomerID) AS Total_Users,
    SUM(CASE WHEN ch.Status = 'Churned' THEN 1 ELSE 0 END) AS Churned_Users,
    ROUND((SUM(CASE WHEN ch.Status = 'Churned' THEN 1 ELSE 0 END) * 100.0) / COUNT(c.CustomerID), 2) AS Churn_Rate_Pct
FROM dbo.Customers_Clean c
JOIN dbo.Churn_Clean ch ON c.CustomerID = ch.CustomerID
WHERE c.JoinDate <= '2024-01-01'
GROUP BY 
    CASE 
        WHEN DATEDIFF(day, c.JoinDate, '2024-01-01') < 365 THEN '0-1 Year'
        WHEN DATEDIFF(day, c.JoinDate, '2024-01-01') BETWEEN 365 AND 730 THEN '1-2 Years'
        ELSE '2+ Years'
    END
ORDER BY Tenure_Bucket;

SELECT 
    ch.CustomerID,
    s.SupportTickets,
    ch.Status
FROM dbo.Churn_Clean ch
JOIN dbo.Support_Clean s ON ch.CustomerID = s.CustomerID
WHERE s.SupportTickets = 0 
  AND ch.Status = 'Churned';

SELECT 
    YEAR(ChurnDate) AS Churn_Year,
    MONTH(ChurnDate) AS Churn_Month,
    COUNT(CustomerID) AS Total_Churns
FROM dbo.Churn_Clean
WHERE Status = 'Churned' AND ChurnDate IS NOT NULL
GROUP BY YEAR(ChurnDate), MONTH(ChurnDate)
ORDER BY Churn_Year, Churn_Month;

WITH Scored AS (
    SELECT 
        u.CustomerID, 
        u.WatchHoursPerWeek, 
        s.SupportTickets, 
        (CASE WHEN u.WatchHoursPerWeek < 10 THEN 1 ELSE 0 END) + 
        (CASE WHEN s.SupportTickets > 2 THEN 1 ELSE 0 END) + 
        (CASE WHEN DATEDIFF(day, u.LastLoginDate, '2024-01-01') > 30 THEN 1 ELSE 0 END) + 
        (CASE WHEN u.AvgRatingGiven <= 3 THEN 1 ELSE 0 END) AS Risk_Score
    FROM dbo.Usage_Clean u
    JOIN dbo.Support_Clean s ON u.CustomerID = s.CustomerID
)
SELECT 
    CustomerID, 
    WatchHoursPerWeek, 
    SupportTickets, 
    CASE 
        WHEN Risk_Score >= 3 THEN 'High Risk'
        WHEN Risk_Score = 2  THEN 'Medium Risk'
        ELSE 'Low Risk' 
    END AS Risk_Level
FROM Scored;

SELECT 
    c.CustomerID, c.Age, c.Gender, c.City, c.JoinDate,
    s.SubscriptionType, s.MonthlyFee, s.PaymentMethod,
    u.WatchHoursPerWeek, u.AvgRatingGiven, u.LastLoginDate,
    sup.SupportTickets,
    ch.UpgradeOffered, ch.UpgradeAccepted, ch.Status, ch.ChurnDate, ch.RevenueGenerated,
    CASE WHEN c.JoinDate <= '2024-01-01' THEN DATEDIFF(day, c.JoinDate, '2024-01-01') END AS Tenure_Days,
    CASE WHEN u.WatchHoursPerWeek < 10 THEN 'Low' WHEN u.WatchHoursPerWeek <= 20 THEN 'Medium' ELSE 'High' END AS Engagement_Level,
    CASE WHEN ((CASE WHEN u.WatchHoursPerWeek < 10 THEN 1 ELSE 0 END)
             + (CASE WHEN sup.SupportTickets > 2 THEN 1 ELSE 0 END)
             + (CASE WHEN DATEDIFF(day, u.LastLoginDate, '2024-01-01') > 30 THEN 1 ELSE 0 END)
             + (CASE WHEN u.AvgRatingGiven <= 3 THEN 1 ELSE 0 END)) >= 3 THEN 'High Risk'
         WHEN ((CASE WHEN u.WatchHoursPerWeek < 10 THEN 1 ELSE 0 END)
             + (CASE WHEN sup.SupportTickets > 2 THEN 1 ELSE 0 END)
             + (CASE WHEN DATEDIFF(day, u.LastLoginDate, '2024-01-01') > 30 THEN 1 ELSE 0 END)
             + (CASE WHEN u.AvgRatingGiven <= 3 THEN 1 ELSE 0 END)) = 2 THEN 'Medium Risk'
         ELSE 'Low Risk' END AS Risk_Level
FROM dbo.Customers_Clean c
JOIN dbo.Subscription_Clean s ON c.CustomerID = s.CustomerID
JOIN dbo.Usage_Clean u ON c.CustomerID = u.CustomerID
JOIN dbo.Support_Clean sup ON c.CustomerID = sup.CustomerID
JOIN dbo.Churn_Clean ch ON c.CustomerID = ch.CustomerID;
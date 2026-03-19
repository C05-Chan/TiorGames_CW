-- Query 1: Which dimension (location, club, player, coach, promotion or marketeer or event type) impacts ticket sales?
    -- This query allows the business to identify which factors are most strongly associated with higher ticket sales, which can inform marketing strategies and promotional efforts. By understanding which dimensions are most influential in driving ticket sales, the business can focus its resources on those areas to maximize revenue and attendance at events.
-- Query: Individual dimensions’ impact percent across all ticket sales
SELECT
    Dimension,
    TotalSales,
    ROUND(100.0 * TotalSales / NULLIF(TotalSalesAll,0), 2) AS ImpactPercent,
    RANK() OVER (ORDER BY TotalSales DESC) AS ImpactRank,
    DENSE_RANK() OVER (ORDER BY TotalSales DESC) AS DenseRank,
    
    CASE
        WHEN PctRank >= 0.7 THEN 'Very High'
        WHEN PctRank >= 0.5 THEN 'High'
        WHEN PctRank >= 0.3 THEN 'Medium'
        ELSE 'Low'
    END AS "Impact Level"
FROM (
    SELECT
        Dimension,
        SUM(Sales) AS TotalSales,
        TotalSalesAll,
        PERCENT_RANK() OVER (ORDER BY SUM(Sales) ASC) AS PctRank
    FROM (
        -- Individual dimension totals
        SELECT 'Location' AS Dimension, SUM(ef.TicketsSold) AS Sales
        FROM EventFact ef
        JOIN GameFact gf ON ef.EventID = gf.EventID
        JOIN StadiumDim sd ON gf.StadiumID = sd.StadiumID
        JOIN LocationDim ld ON sd.StadiumLocationID = ld.LocationID

        UNION ALL

        SELECT 'Player', SUM(ef.TicketsSold)
        FROM EventFact ef
        JOIN GameFact gf ON ef.EventID = gf.EventID
        JOIN PlayerInGameDim pig ON pig.GameID = gf.GameID
        JOIN PlayerDim pd ON pig.PlayerID = pd.PlayerID

        UNION ALL

        SELECT 'Club', SUM(ef.TicketsSold)
        FROM EventFact ef
        JOIN GameFact gf ON ef.EventID = gf.EventID
        JOIN PlayerInGameDim pig ON pig.GameID = gf.GameID
        JOIN ClubDim cd ON pig.ClubID = cd.ClubID

        UNION ALL

        SELECT 'Stadium', SUM(ef.TicketsSold)
        FROM EventFact ef
        JOIN GameFact gf ON ef.EventID = gf.EventID
        JOIN StadiumDim sd ON gf.StadiumID = sd.StadiumID

        UNION ALL

        SELECT 'Coach', SUM(ef.TicketsSold)
        FROM EventFact ef
        JOIN GameFact gf ON ef.EventID = gf.EventID
        JOIN PlayerInGameDim pig ON pig.GameID = gf.GameID
        JOIN ClubCoachDim ccd ON pig.ClubID = ccd.ClubID
        JOIN CoachDim cd ON ccd.CoachID = cd.CoachID

        UNION ALL

        SELECT 'Marketeer', SUM(ef.TicketsSold)
        FROM EventFact ef
        JOIN PromotionDim pr ON ef.PromotionID = pr.PromotionID
        JOIN MarketeerDim md ON pr.MarketeerID = md.MarketeerID

        UNION ALL

        SELECT 'Promotion', SUM(ef.TicketsSold)
        FROM EventFact ef
        JOIN PromotionDim pr ON ef.PromotionID = pr.PromotionID
    ) AS PerDimension
    CROSS JOIN (
        -- Total ticket sales across all events (computed once)
        SELECT SUM(TicketsSold) AS TotalSalesAll
        FROM EventFact
    ) AS TotalAll
    GROUP BY Dimension, TotalSalesAll
) AS RankedImpact
ORDER BY DenseRank;
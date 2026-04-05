-- Query 1: Which dimension (location, club, player, promotion or marketeer or event type) impacts ticket sales?
    -- This query allows the business to identify which factors are most strongly associated with higher ticket sales, which can inform marketing strategies and promotional efforts. By understanding which dimensions are most influential in driving ticket sales, the business can focus its resources on those areas to maximize revenue and attendance at events.
-- Query: Individual dimensions’ impact percent across all ticket sales

SELECT 
    "Dimension" as "Dimension",
    allDimensions.[Sales Difference] AS "Sales Difference",
    CAST(ROUND(allDimensions.[Sales Difference] * 100.0 / SUM(allDimensions.[Sales Difference]) OVER (), 2) AS decimal(10,2)) AS "Impact On Ticket Sales (%)"
FROM (
    SELECT 
        'Player' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            pd.PlayerGameName AS Player,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
        PlayerInGameDim AS pigd
        LEFT JOIN PlayerDim AS pd ON pigd.PlayerID = pd.PlayerID
        INNER JOIN GameFact AS gf ON pigd.GameID = gf.GameID

        LEFT JOIN (
            SELECT 
                EventID, 
                SUM(TicketsSold) AS TicketsSold
            FROM 
                EventFact
            GROUP BY
                EventID
        ) tickets ON gf.EventID = tickets.EventID

        GROUP BY 
            pd.PlayerGameName
    ) AS player

    UNION ALL

    SELECT 
        'Club' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            cd.ClubName AS Club,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            PlayerInGameDim AS pigd
            LEFT JOIN ClubDim  AS cd ON pigd.ClubID = cd.ClubID
            INNER JOIN GameFact AS gf ON pigd.GameID = gf.GameID

            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON gf.EventID = tickets.EventID

            GROUP BY 
                cd.ClubName
    ) AS club

    UNION ALL

    SELECT 
        'Location' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            ld.Country,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            GameFact AS gf
            LEFT JOIN StadiumDim AS sd ON gf.StadiumID = sd.StadiumID
            LEFT JOIN LocationDim AS ld ON sd.StadiumLocationID = ld.LocationID

            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON gf.EventID = tickets.EventID
            GROUP BY 
                ld.Country
    ) AS location

    UNION ALL

    SELECT 
        'Event (MSI vs Worlds)' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            ed.EventName,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            EventFact AS ef
            LEFT JOIN EventDim AS ed ON ef.EventID = ed.EventID

            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON ef.EventID = tickets.EventID
            GROUP BY 
                ed.EventName
    ) AS event

    UNION ALL

    SELECT 
        'Promotion' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            pr.PromotionID,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            EventFact AS ef
            LEFT JOIN PromotionDim AS pr ON ef.PromotionID = pr.PromotionID

            LEFT JOIN (
                SELECT
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON ef.EventID = tickets.EventID
            GROUP BY 
                pr.PromotionID
        ) AS promotion
) AS allDimensions
ORDER BY [Sales Difference] DESC;


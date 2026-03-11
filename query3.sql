-- Query 3: Rank stadiums by sales as a percentage of capacity efficiency and how many interruptions or pauses on avg do that location have per event (worlds or msi) due to connectivity or equipment failiure.

SELECT
    GF.EventID,

    CONCAT(EventName, ' ', EventYear) AS Event,
    StadiumName,

    MAX(TicketsSold) AS [Tickets Sold],

    CAST((CAST(MAX(TicketsSold) AS FLOAT) / MAX(sd.StadiumCapacity) * 100.0) AS DECIMAL(5, 2))
        AS [Stadium Capacity Efficiency %],

    SUM(GameNumberOfPause) 
        AS [Total Number of Pauses],

    SUM(CASE WHEN GameInterruption = 1 THEN 1 ELSE 0 END) * 100.0
        / COUNT(GameID)
        AS [% Games Interrupted],

    SUM(GameDurationOfPause) 
        AS [Total Minutes Paused],

    AVG(CAST(GameNumberOfPause AS FLOAT)) 
        AS [Avg Pauses per Game]

FROM GameFact GF
JOIN StadiumDim SD ON GF.StadiumID = SD.StadiumID
JOIN EventDim ED ON GF.EventID = ED.EventID
JOIN EventFact EF ON EF.EventID = ED.EventID

GROUP BY
    GF.EventID,
    EventName,
    EventYear,
    StadiumName;





    -- This query allows the business to identify which locations are most efficient at selling tickets relative to their capacity, which can inform decisions about where to host events, how to allocate resources for promotions qne which venues may be taking too much resources when they are underperforming. Additionally, understanding the frequency of interruptions or pauses at different locations can help the business identify potential issues with connectivity or equipment, and take steps to address these issues to improve the overall experience for attendees and players. This information can also be used to inform decisions about which venues to use for future events, and how to allocate resources for technical support and infrastructure improvements.
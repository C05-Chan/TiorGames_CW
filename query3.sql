

-- Query 3: Ranked the Stadiums based on sales as % of capacity efficiency per event, and display how many total pauses the stadium had for that event, and the % were due to connectivity or equipment failure, the avg of duration pause due to connectivity or equipment failure and the severity of frequency.     

-- This query allows the business to identify which locations are most efficient at selling tickets relative to their capacity, which can inform decisions about where to host events, how to allocate resources for promotions qne which venues may be taking too much resources when they are underperforming. Additionally, understanding the frequency of interruptions or pauses at different locations can help the business identify potential issues with connectivity or equipment, and take steps to address these issues to improve the overall experience for attendees and players. This information can also be used to inform decisions about which venues to use for future events, and how to allocate resources for technical support and infrastructure improvements.

SELECT

    COALESCE(ld.Country, 'All Countries') AS Country,

    CASE
        WHEN GROUPING(ld.Country) = 1 AND GROUPING(sd.StadiumName) = 1 THEN 'Grand Total'
        WHEN GROUPING(sd.StadiumName) = 1 THEN CONCAT(ld.Country, ' Overall')
        ELSE sd.StadiumName
    END AS Stadium,

    CONCAT_WS(' ', EventName, EventYear) AS Event,

    CONCAT(CAST((CAST(MAX(es.NumSpectators) AS FLOAT) / MAX(sd.StadiumCapacity)) * 100 AS DECIMAL(6,2)), '%')  AS "Stadium Occupancy (Rate)",

    CONCAT(COUNT(gf.GameNumberOfPause), '/', COUNT(gf.GameID), ' (', CAST((COUNT(gf.GameNumberOfPause) * 100.0 / COUNT(gf.GameID)) AS DECIMAL(6,2)), '%)') AS "Paused Games (Rate)",
    

    CONCAT(SUM(CASE 
                    WHEN pd.PauseType IN ('Connectivity', 'Equipment Failure') 
                    THEN gf.GameNumberOfPause ELSE 0 END), '/',  
    SUM(gf.GameNumberOfPause), ' (',
        CAST((SUM(CASE 
                    WHEN pd.PauseType IN ('Connectivity', 'Equipment Failure') 
                    THEN gf.GameNumberOfPause ELSE 0 END) * 100.0) 
                /(SUM(gf.GameNumberOfPause))
        AS DECIMAL(6,2)), '%)'
    ) AS "Technical Pauses/ Total Pauses",

    CONCAT(
        CAST(((COUNT(gf.GameNumberOfPause) * 1.0 / COUNT(gf.GameID)) 
            * CAST(SUM(CASE 
                    WHEN pd.PauseType IN ('Connectivity','Equipment Failure')
                    THEN gf.GameNumberOfPause ELSE 0 
                END) AS FLOAT)
                / (SUM(gf.GameNumberOfPause))
                ) * 100.0
        AS DECIMAL(6,2)),
    '%'
    ) AS "Technical Pause Rate (Games)",

    COALESCE(CAST(
        SUM(gf.GameDurationOfPause) 
            * (CAST(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END) AS FLOAT)
            / NULLIF(SUM(gf.GameNumberOfPause),0))
            / NULLIF(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END),0)
    AS DECIMAL (6,2)),0) AS "Est. Avg. Duration Per Tech Pause (Mins)",

    -- ((((COUNT(gf.GameNumberOfPause) * 1.0 / COUNT(gf.GameID)) 
    --         * CAST(SUM(CASE 
    --                 WHEN pd.PauseType IN ('Connectivity','Equipment Failure')
    --                 THEN gf.GameNumberOfPause ELSE 0 
    --             END) AS FLOAT)
    --             / (SUM(gf.GameNumberOfPause))
    --             )) * (SUM(gf.GameDurationOfPause) 
    --         * (CAST(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END) AS FLOAT)
    --         / NULLIF(SUM(gf.GameNumberOfPause),0))
    --         / NULLIF(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END),0))) AS "Tech Impact Severity mins/game",

    -- ((((COUNT(gf.GameNumberOfPause) * 1.0 / COUNT(gf.GameID)) 
    --         * CAST(SUM(CASE 
    --                 WHEN pd.PauseType IN ('Connectivity','Equipment Failure')
    --                 THEN gf.GameNumberOfPause ELSE 0 
    --             END) AS FLOAT)
    --             / (SUM(gf.GameNumberOfPause))
    --             )) * (SUM(gf.GameDurationOfPause) 
    --         * (CAST(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END) AS FLOAT)
    --         / NULLIF(SUM(gf.GameNumberOfPause),0))
    --         / NULLIF(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END),0)))  / (SUM(gf.GameDuration)/COUNT(gf.GameID)) * 100.0 AS "% Of Game Lost",


(
  (  (
        (
            (
                COUNT(gf.GameNumberOfPause) * 1.0 / COUNT(gf.GameID)
            ) * 
            CAST(SUM(CASE 
                WHEN pd.PauseType IN ('Connectivity','Equipment Failure')
                THEN gf.GameNumberOfPause ELSE 0 
            END) AS FLOAT)
            / SUM(gf.GameNumberOfPause)
        ) * 
        (
            SUM(gf.GameDurationOfPause) * 
            (
                CAST(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END) AS FLOAT)
                / NULLIF(SUM(gf.GameNumberOfPause),0)
            )
            / NULLIF(SUM(CASE WHEN pd.PauseType IN ('Connectivity','Equipment Failure') THEN gf.GameNumberOfPause ELSE 0 END),0)
        )
    ) / (SUM(gf.GameDuration)/COUNT(gf.GameID)) * 100.0
) / ((CAST(MAX(es.NumSpectators) AS FLOAT) / MAX(sd.StadiumCapacity)) * 100)) *100.0 AS "IMPACT %"

FROM 
    GameFact AS gf
    LEFT JOIN StadiumDim AS sd ON gf.StadiumID = sd.StadiumID
    LEFT JOIN (
        SELECT 
            EventID,
            MAX(SpectatorsNumber) AS NumSpectators
        FROM EventFact
        GROUP BY EventID
    ) AS es ON sd.StadiumID = es.EventID
    
    JOIN EventDim AS ed ON ed.EventID = gf.EventID
    JOIN LocationDim AS ld ON sd.StadiumLocationID = ld.LocationID
    LEFT JOIN PauseDim AS pd ON gf.PauseID = pd.PauseID
    
GROUP BY GROUPING SETS
(
    (ed.EventName, ed.EventYear, ld.Country, sd.StadiumName), -- Stadium, Event
    (ld.Country), -- Countries                          
    () -- All Countries Grand Total                                                         
)

HAVING 
    max(es.NumSpectators) > 0;



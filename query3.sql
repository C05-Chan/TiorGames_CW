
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


-- Query 3: Ranked the Stadiums based on sales as % of capacity efficiency per event, and display how many total pauses the stadium had for that event, and the % were due to connectivity or equipment failure, the avg of duration pause due to connectivity or equipment failure and impact on the audicence by amount by time = the severity of frequency.     

-- This query allows the business to identify which locations are most efficient at selling tickets relative to their capacity, which can inform decisions about where to host events, how to allocate resources for promotions qne which venues may be taking too much resources when they are underperforming. Additionally, understanding the frequency of interruptions or pauses at different locations can help the business identify potential issues with connectivity or equipment, and take steps to address these issues to improve the overall experience for attendees and players. This information can also be used to inform decisions about which venues to use for future events, and how to allocate resources for technical support and infrastructure improvements.

SELECT
    COALESCE(ld.Country, 'All Countries') AS "Country",

    CASE
        WHEN ld.Country IS NULL AND sd.StadiumName IS NULL THEN 'Grand Total'
        WHEN sd.StadiumName IS NULL THEN CONCAT(ld.Country, ' Total')
        ELSE sd.StadiumName
    END AS "Stadium",

    CONCAT_WS(' ', ed.EventName, ed.EventYear) AS "Event",

    RANK() OVER ( ORDER BY MAX(es.NumSpectators) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) DESC) AS "Efficiency Rank",

    CAST(MAX(es.NumSpectators) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) * 100 AS DECIMAL(6,2)) AS "Stadium Occupancy (%)",

    CONCAT(COUNT(gf.GameNumberOfPause), '/', COUNT(gf.GameID), ' (',CAST(COUNT(gf.GameNumberOfPause) * 100.0 / NULLIF(COUNT(gf.GameID),0) AS DECIMAL(6,2)),')') AS "Paused Games (%)",

    CONCAT(SUM(gf.GameNumberOfPause * pd.IsTechnical), '/',SUM(gf.GameNumberOfPause), ' (',CAST(SUM(gf.GameNumberOfPause * pd.IsTechnical) * 100.0 / NULLIF(SUM(gf.GameNumberOfPause),0) AS DECIMAL(6,2)),')') AS "Technical Pauses/ Total Pauses (% Rate)",

    CAST((COUNT(gf.GameNumberOfPause) * 1.0 / NULLIF(COUNT(gf.GameID),0) * SUM(gf.GameNumberOfPause * pd.IsTechnical)/ NULLIF(SUM(gf.GameNumberOfPause),0)) * 100.0 AS DECIMAL(6,2)) AS "Technical Pause Rate (% Rate)",

    CAST(SUM(gf.GameDurationOfPause)* (SUM(gf.GameNumberOfPause * pd.IsTechnical) * 1.0 / NULLIF(SUM(gf.GameNumberOfPause),0))/ NULLIF(SUM(gf.GameNumberOfPause * pd.IsTechnical),0) AS DECIMAL(6,2)) AS "Avg. Duration perTech Pause (Mins)",

    CAST(((((COUNT(gf.GameNumberOfPause) * 1.0 / NULLIF(COUNT(gf.GameID),0)  -- Avg pauses per game 
    * 
    SUM(gf.GameNumberOfPause * pd.IsTechnical) / NULLIF(SUM(gf.GameNumberOfPause),0)) --tech pause ratio
    *  
    (SUM(gf.GameDurationOfPause) * (SUM(gf.GameNumberOfPause * pd.IsTechnical) * 1.0 / NULLIF(SUM(gf.GameNumberOfPause),0)) / NULLIF(SUM(gf.GameNumberOfPause * pd.IsTechnical),0))) -- avg tech pause duration
    / 
    (SUM(gf.GameDuration) / NULLIF(COUNT(gf.GameID),0)) * 100.0 --  avg game duration
    / 
    (MAX(es.NumSpectators) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) * 100)) -- relative by stadium utilisation
    * 100.0) AS DECIMAL (10,2)) AS "Technical Pause Impact (%)"

FROM 
    GameFact AS gf
    LEFT JOIN StadiumDim AS sd ON gf.StadiumID = sd.StadiumID

    LEFT JOIN (
        SELECT 
            EventID, MAX(SpectatorsNumber) AS NumSpectators
        FROM 
            EventFact
        GROUP BY 
            EventID
    ) AS es ON sd.StadiumID = es.EventID

    LEFT JOIN EventDim AS ed ON ed.EventID = gf.EventID
    LEFT JOIN LocationDim AS ld ON sd.StadiumLocationID = ld.LocationID

    LEFT JOIN (
        SELECT 
            PauseID,
            CASE 
                WHEN PauseType IN ('Connectivity', 'Equipment Failure') THEN 1 
                ELSE 0 
            END AS IsTechnical
        FROM PauseDim
    ) pd ON gf.PauseID = pd.PauseID

GROUP BY GROUPING SETS
    (
        (ed.EventName, ed.EventYear, ld.Country, sd.StadiumName),
        (ld.Country),
        ()
    )

HAVING 
    MAX(es.NumSpectators) > 0

ORDER BY 
    "Country" ASC,
    "Efficiency Rank";

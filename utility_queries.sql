Select 
    EventName,
    TicketEvent,
    SUM(SpectatorsNumber) AS TotalSpectators,
    SUM(TicketsSold) AS TotalTicketsSold,
    SUM(TicketsSoldPND) AS TotalTicketsSoldPND
from EventFact
JOIN EventDim on EventFact.EventID = EventDim.EventID
Join TicketDim on EventFact.TicketID = TicketDim.TicketID
GROUP BY EventName, TicketEvent;

SELECT * FROM Event


SELECT * FROM EVENTFACT JOIN EVENTDIM ON EVENTFACT.EVENTID = EVENTDIM.EVENTID;

WHERE EventYear = 2018 OR EventYear = 2016;
SELECT DISTINCT TicketEvent FROM TicketDim;
-- Datatype of a column
SELECT 
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'YourTableName'
AND COLUMN_NAME = 'YourColumnName';

-- Find Which Table Contains a Column
SELECT 
    TABLE_SCHEMA,
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMN
WHERE COLUMN_NAME = 'YourColumnName';

SELECT SCHEMA_NAME();

SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME = 'ClubCoachDim';

SELECT 
    dp.name AS UserName,
    dp.type_desc AS UserType,
    o.name AS ObjectName,
    p.permission_name,
    p.state_desc
FROM sys.database_permissions p
JOIN sys.objects o ON p.major_id = o.object_id
JOIN sys.database_principals dp ON p.grantee_principal_id = dp.principal_id
WHERE dp.name = USER_NAME();

SELECT * FROM MerchandiseDim join providerDim on MerchandiseDim.MerchandiseProviderID = ProviderDim.ProviderID ORDER BY MerchandiseType;
SELECT * FROM ProviderDim;
SELECT * FROM OnlineSalesFact;
SELECT * FROM RefundFact;


SELECT 
    EventName, StadiumID, DateValue, TimeValue, GameID, SUM(ef.TicketsSold) AS TotalTicketsSold
FROM GameFact JOIN DateDim ON GameFact.DateID = DateDim.DateID
JOIN EventDim ON GameFact.EventID = EventDim.EventID
JOIN EventFact ef ON GameFact.EventID = ef.EventID

JOIN TimeDim ON GameFact.TimeID = TimeDim.TimeID
GROUP BY
    EventName, StadiumID, DateValue, TimeValue, GameID, TicketEvent
ORDER BY StadiumID, DateValue, TimeValue;

SELECT
    ed.EventName,
    SUM(ef.TicketsSold) AS TotalTicketsSold
FROM EventFact ef
JOIN EventDim ed ON ef.EventID = ed.EventID
GROUP BY ed.EventName
ORDER BY TotalTicketsSold DESC;

SELECT * FROM DateDim;
Select * FROM StadiumDim;
Select * from LocationDim;


SELECT * FROM TicketDim;
SELECT * FROM EventDim;
SELECT * FROM GameFact JOIN DateDim ON GameFact.DateID = DateDim.DateID;
SELECT * FROM GameDim;

Select * from PlayerInGameDim WHERE GameID = 86;
SELECT * FROM PlayerInGameDim;
Select * from HighlightDim;

SELECT * FROM GameFact;
Select * from EventDim;
SELECT * FROM ClubDim;

select * from EventFact;
select EVENTID, SUM(SpectatorsNumber) from EventFact GROUP BY EventID;
select * from TimeDim;
SELECT * FROM DateDim;

select * from TicketDim;
Select * from StadiumDim;
Select StadiumName, MAX(StadiumCapacity) from StadiumDim group by StadiumName;

select * from PauseDim;




SELECT
    GameStage,
    EventName,
    EventYear,
    DateValue,
    TicketType,
    TicketEvent
FROM 
    EventFact
    LEFT JOIN EventDim ON EventFact.EventID = EventDim.EventID
    LEFT JOIN TicketDim ON EventFact.TicketID = TicketDim.TicketID
    LEFT JOIN GameFact ON EventFact.EventID = GameFact.EventID
    LEFT JOIN GameDim ON GameFact.GameID = GameDim.GameID
    LEFT JOIN DateDim ON GameFact.DateID = DateDim.DateID
GROUP BY 
    GameStage, EventName, TicketEvent, EventYear, DateValue, TicketType
ORDER BY
    DateValue;

SELECT PlayerGameName, PlayerInGamePositionInGame, ChampionName, GameStage, GameTeam, GameResult, DateValue
FROM PlayerInGameDim pid
JOIN PlayerDim pd ON pid.PlayerID = pd.PlayerID
JOIN ChampionDim cd ON pid.ChampionID = cd.ChampionID
JOIN GameDim gd ON pid.GameID = gd.GameID
JOIN GameFact gf ON pid.GameID = gf.GameID
JOIN DateDim dd ON gf.DateID = dd.DateID
ORDER BY
    GameTeam, DateValue, GameStage;



SELECT * From GameFact;
SELECT * FROM HighlightDim;
SELECT * FROM AwardDim join EventDim on AwardDim.AwardEventID = EventDim.EventID;

select * from ChampionInGameSpecDim join ChampionItemDim on ChampionInGameSpecDim.ChampionItemID = ChampionItemDim.ChampionItemID;

select * from ChampionInGameSpecDim;

select * from PlayerInGameDim;

select  EventName, EventYear, TicketEvent, TicketType, TicketsSold from EventFact JOIN TicketDim ON EventFact.TicketID = TicketDim.TicketID JOIN EventDim ON EventFact.EventID = EventDim.EventID ORDER BY EventName, EventYear, TicketEvent;


WITH Teams AS (
    SELECT 
        EventID,
        StadiumID,
        DateID,
        RefereeID,
        TimeID,
        GameTeam,
        GameResult,
        ROW_NUMBER() OVER (
            PARTITION BY EventID, StadiumID, DateID, TimeID
            ORDER BY GameTeam
        ) AS rn
    FROM GameFact
    WHERE EventID = 1
)
SELECT
    EventID,
    StadiumID,
    DateID,
    RefereeID,
    TimeID,
    MAX(CASE WHEN rn = 1 THEN GameTeam END) AS Team1,
    MAX(CASE WHEN rn = 2 THEN GameTeam END) AS Team2,
    MAX(GameResult) AS Result
FROM Teams
GROUP BY EventID, StadiumID, RefereeID, DateID, TimeID;

Select DateID, DateValue FROM DateDim WHERE DateID IN (243, 268, 137, 33, 108, 173, 285, 18, 9, 130, 12, 23);

WITH MatchTeams AS (
    SELECT 
        EventID,
        GameResult,
        GameTeam,
        ROW_NUMBER() OVER (PARTITION BY EventID, GameResult ORDER BY GameTeam) AS rn
    FROM GameFact
    WHERE EventID = 1
)
SELECT
    EventID,
    MAX(CASE WHEN rn = 1 THEN GameTeam END) AS Team1,
    MAX(CASE WHEN rn = 2 THEN GameTeam END) AS Team2,
    MAX(GameResult) AS Result
FROM MatchTeams
GROUP BY EventID, GameResult
ORDER BY EventID;

SELECT * FROM GameFact WHERE StadiumID = 10;
select * from PauseDim;
SELECT * FROM EventFact;
SELECT * FROM StadiumDim;
SELECT * FROM EventDim;
SELECT * FROM TicketDim;
SELECT * FROM GameDim;
SELECT * FROM PlayerInGameDim;
SELECT * FROM ClubDim;
SELECT * FROM AwardDim;
SELECT * FROM CoachDim;
SELECT * FROM OnlineSalesFact;
SELECT * FROM RefundFact;


SELECT * FROM PlayerDim;

SELECT *
FROM GameFact GF
JOIN EventDim E ON GF.EventID = E.EventID
JOIN DateDim D ON GF.DateID = D.DateID
WHERE D.DateYear <> E.EventYear;

SELECT * From MarketeerDim;
SELECT * FROM PromotionDim;
SELECT 
    e.EventID,
    e.EventName,
    e.EventYear,
    ds.DateValue AS StartDate,
    de.DateValue AS EndDate
FROM EventDim e
JOIN DateDim ds 
    ON e.EventStartDateID = ds.DateID
JOIN DateDim de 
    ON e.EventEndDateID = de.DateID;

SELECT
    CONCAT(EventName, ' ', EventYear) AS Event,
    StadiumName,
    StadiumCapacity,
    LocationCity,
    Country
FROM GameFact GF
JOIN StadiumDim SD ON GF.StadiumID = SD.StadiumID
JOIN EventDim ED ON GF.EventID = ED.EventID 
JOIN LocationDim LD ON SD.StadiumLocationID = LD.LocationID
GROUP BY
    EventName,
    EventYear,
    StadiumName,
    StadiumCapacity,
    LocationCity,
    Country
ORDER BY
    EventYear DESC,
    EventName ASC,
    StadiumName ASC;

    

SELECT TOP 20
    GameID,
    GameDuration,
    GameNumberOfPause,
    GameDurationOfPause
FROM GameFact
WHERE GameNumberOfPause > 0;


SELECT * FROM GameFact;
SELECT * FROM ChampionItemDim;
SELECT * from eventdim;

SELECT * FROM PlayerInGameDim;
SELECT * FROM HighlightDim;

SELECT * FROM ChampionDim;
SELECT * FROM PersonalRecordDim;

SELECT * FROM ChampionItemDim;

SELECT *
FROM ChampionDim
WHERE ChampionType LIKE '%ranged assassin%';


SELECT
    gf.GameID,
    gf.EventID,
    pigd.PlayerInGameID,
    pigd.ChampionID AS PigD_ChampionID,
    cd.ChampionName,
    cd.ChampionReleaseDate,
    hd.HighlightType,
    prd.PRKills,
    prd.PRDeaths,
    prd.PRAssists,
    cid.ChampionItemID
FROM GameFact gf
JOIN PlayerInGameDim pigd ON gf.GameID = pigd.GameID
JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
LEFT JOIN HighlightDim hd ON gf.HighlightID = hd.HighlightID
LEFT JOIN PersonalRecordDim prd ON pigd.PRID = prd.PRID
LEFT JOIN ChampionInGameSpecDim cigsd ON pigd.PlayerInGameID = cigsd.PlayerInGameID
LEFT JOIN ChampionItemDim cid ON cigsd.ChampionItemID = cid.ChampionItemID;


SELECT
    COALESCE(CONCAT(sd.StadiumName, ', ', ld.LocationCity), 'All Venue') "Venue Event",
    COALESCE(CAST(MONTH(dd.DateValue) AS CHAR ), 'All Month') "Month",
    COALESCE(CAST(YEAR(dd.DateValue) AS CHAR), 'All Year') "Year",
    SUM(ef.TicketsSold) "Ticket Sold",
    SUM(ef.PromotionCost) "Promotion Cost",
    SUM(ef.PromotionRevenue) "Promotion Ravenue",
    SUM(ef.PromotionRevenue - ef.PromotionCost) "Profit"
FROM
    EventFact ef
    JOIN EventDim ed ON ef.EventID = ed.EventID
    JOIN DateDim dd ON ed.EventStartDateID = dd.DateID
    JOIN StadiumDim sd ON ef.EventID = ed.EventID 
    JOIN LocationDim ld ON sd.StadiumLocationID = ld.LocationID
GROUP BY CUBE(
    CONCAT(sd.StadiumName, ', ', ld.LocationCity),
    MONTH(dd.DateValue),
    YEAR(dd.DateValue)
)

SELECT
    ed.EventName,
    ed.EventYear,
    gd.GameID,
    gd.GameStage,
    sd.StadiumName,
    ld.LocationCity,
    ld.Country
FROM GameFact gf
JOIN EventDim ed
    ON gf.EventID = ed.EventID
JOIN GameDim gd
    ON gf.GameID = gd.GameID
JOIN StadiumDim sd
    ON gf.StadiumID = sd.StadiumID
JOIN LocationDim ld
    ON sd.StadiumLocationID = ld.LocationID
ORDER BY
    ed.EventYear,
    ed.EventName,
    gd.GameID;

SELECT 
    gf.GameID,
    ed.EventName,
    ed.EventYear
FROM GameFact gf
JOIN EventDim ed
    ON gf.EventID = ed.EventID
WHERE gf.GameID IN (
    SELECT GameID
    FROM GameFact
    GROUP BY GameID
    HAVING COUNT(DISTINCT EventID) > 1
)
ORDER BY gf.GameID, ed.EventYear;

SELECT * FROM PlayerInGameDim;

SELECT * FROM PlayerInGameDim

Select * from PlayerInGameDim pigd
JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
JOIN GameFact gf ON pigd.GameID = gf.GameID
JOIN EventDim ed ON gf.EventID = ed.EventID;

select ed.EventName, ed.EventID, ed.EventYear, gf.GameID from EventDim ed
join GameFact gf on ed.EventID = gf.EventID
GROUP BY ed.EventName, ed.EventID, ed.EventYear, gf.GameID
HAVING 
    ed.eventID = 1 OR ed.eventID = 10;

select * from EventDim JOIN GameFact ON EventDim.EventID = GameFact.EventID
WHERE EventYear = 2018 OR EventYear = 2016;

SELECT 
    ed.EventYear,
    COUNT(DISTINCT gf.GameID) AS TotalGames
FROM GameFact gf
JOIN EventDim ed ON gf.EventID = ed.EventID
GROUP BY ed.EventYear;

SELECT 
    pigd.PlayerInGamePositionInGame AS Role,
    cd.ChampionType
FROM PlayerInGameDim pigd
JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
JOIN GameFact gf ON pigd.GameID = gf.GameID
JOIN EventDim ed ON gf.EventID = ed.EventID
WHERE
    ed.EventYear = (SELECT MAX(EventYear) FROM EventDim)
    OR ed.EventYear = (SELECT MAX(EventYear) - 1 FROM EventDim);


SELECT avg(gf.GameDuration) AS AvgGameDuration
FROM GameFact gf;

SELECT * FROM HighlightDim;

SELECT  
    PlayerInGameDim.PlayerInGamePositionInGame AS Role,
    ChampionDim.ChampionType,
    ChampionItemDim.ChampionItemName
FROM PlayerInGameDim
JOIN ChampionDim ON PlayerInGameDim.ChampionID = ChampionDim.ChampionID
JOIN ChampionInGameSpecDim ON PlayerInGameDim.PlayerInGameID = ChampionInGameSpecDim.PlayerInGameID
JOIN ChampionItemDim ON ChampionInGameSpecDim.ChampionItemID = ChampionItemDim.ChampionItemID
WHERE
    GameID = 1;

select * from PromotionDim JOIN MarketeerDim ON PromotionDim.MarketeerID = MarketeerDim.MarketeerID
JOIN EventFact ON PromotionDim.PromotionID = EventFact.PromotionID
JOIN EventDim ON EventFact.EventID = EventDim.EventID;

SELECT * FROM EVENTFACT ORDER BY EventID, PROMOTIONID;

SELECT *
FROM (
    SELECT DISTINCT EventID, PromotionID, TicketID, TicketsSold
    FROM EventFact
) t
ORDER BY EventID;
SELECT COUNT(*) 
FROM (
    SELECT PromotionID
    FROM EventFact
    GROUP BY PromotionID
) t;

SELECT 
    AVG(TicketsSold) AS AvgTicketsPerPromotion
FROM (
    SELECT PromotionID, MAX(TicketsSold) AS TicketsSold
    FROM EventFact
    GROUP BY PromotionID
) t;

SELECT PromotionID, TicketID, SUM(TicketsSold)
FROM EventFact
GROUP BY PromotionID, TicketID

SELECT 
    MIN(TicketsSold),
    MAX(TicketsSold),
    AVG(TicketsSold)
FROM (
    SELECT PromotionID, TicketID, SUM(TicketsSold) AS TicketsSold
    FROM EventFact
    GROUP BY PromotionID, TicketID
) x;

SELECT 
    TicketsSold
FROM (
    SELECT PromotionID, TicketID, SUM(TicketsSold) AS TicketsSold
    FROM EventFact
    GROUP BY PromotionID, TicketID
) x
ORDER BY TicketsSold DESC;

select * from eventFact join PromotionDim on EventFact.PromotionID = PromotionDim.PromotionID where PromotionType = 'Sales Promotion';

select distinct cd.championType from ChampionDim cd;;

SELECT * FROM ClubDim;
SELECT * FROM CoachDim;
select * from ClubCoachDim JOIN CoachDim ON CoachDim.CoachID = ClubCoachDim.CoachID

select * from CoachDim JOIN AwardDim ON CoachDim.CoachHigherAwardID = AwardDim.AwardID JOIN EventDim ON AwardDim.AwardEventID = EventDim.EventID;


select * from ChampionDim;


SELECT 
    cod.CoachID,
    COUNT(*) AS AwardsWon
FROM CoachDim cod
JOIN AwardDim ad 
    ON cod.CoachHigherAwardID = ad.AwardID
WHERE ad.AwardValueInPND = (
    SELECT MAX(ad2.AwardValueInPND)
    FROM AwardDim ad2
    WHERE ad2.AwardEventID = ad.AwardEventID
)
GROUP BY cod.CoachID;

SELECT * FROM ClubDim;


SELECT 
    ad.AwardEventID
FROM AwardDim ad
WHERE ad.AwardValueInPND = (
    SELECT MAX(ad2.AwardValueInPND)
    FROM AwardDim ad2
    WHERE ad2.AwardEventID = ad.AwardEventID
)
AND NOT EXISTS (
    SELECT 1
    FROM CoachDim cod
    WHERE cod.CoachHigherAwardID = ad.AwardID
);

SELECT * FROM ClubCoachDim;

SELECT 
    ad.AwardID,
    ad.AwardEventID,
    ad.AwardValueInPND,
    CASE
        WHEN CUME_DIST() OVER (
                PARTITION BY ad.AwardEventID
                ORDER BY ad.AwardValueInPND
            ) <= 0.33 THEN 'Small Award'
        WHEN CUME_DIST() OVER (
                PARTITION BY ad.AwardEventID
                ORDER BY ad.AwardValueInPND
            ) <= 0.66 THEN 'Medium Award'
        ELSE 'Big Award'
    END AS AwardSize
FROM AwardDim ad
ORDER BY ad.AwardEventID, ad.AwardValueInPND;


SELECT
    cd2.CoachName,
    ac.AwardSize,
    COUNT(*) AS AwardCount
FROM CoachDim cd2
LEFT JOIN AwardDim ad ON cd2.CoachHigherAwardID = ad.AwardID
LEFT JOIN (
    SELECT 
        ad.AwardID,
        CASE
            WHEN CUME_DIST() OVER (
                    PARTITION BY ad.AwardEventID
                    ORDER BY ad.AwardValueInPND
                ) <= 0.33 THEN 'Small Award'
            WHEN CUME_DIST() OVER (
                    PARTITION BY ad.AwardEventID
                    ORDER BY ad.AwardValueInPND
                ) <= 0.66 THEN 'Medium Award'
            ELSE 'Big Award'
        END AS AwardSize
    FROM AwardDim ad
) ac ON cd2.CoachHigherAwardID = ac.AwardID
GROUP BY cd2.CoachName, ac.AwardSize
ORDER BY cd2.CoachName, ac.AwardSize;

SELECT 
    cd.ClubName,
    COUNT(*) AS ActiveCoachCount
FROM ClubDim cd
JOIN ClubCoachDim ccd 
    ON cd.ClubID = ccd.ClubID
    AND ccd.CoachEndDate IS NULL
GROUP BY cd.ClubName
ORDER BY ActiveCoachCount DESC;

SELECT
    cd.ClubName,
    COUNT(DISTINCT cd2.CoachID) AS DistinctCoaches,
    COUNT(DISTINCT ac.AwardID) AS DistinctAwards
FROM PlayerInGameDim pigd
JOIN ClubDim cd ON pigd.ClubID = cd.ClubID
JOIN ClubCoachDim ccd ON cd.ClubID = ccd.ClubID AND ccd.CoachEndDate IS NULL
JOIN CoachDim cd2 ON ccd.CoachID = cd2.CoachID
LEFT JOIN (
    SELECT 
        ad.AwardID,
        CASE
            WHEN CUME_DIST() OVER (
                    PARTITION BY ad.AwardEventID
                    ORDER BY ad.AwardValueInPND
                ) <= 0.33 THEN 'Small Award'
            WHEN CUME_DIST() OVER (
                    PARTITION BY ad.AwardEventID
                    ORDER BY ad.AwardValueInPND
                ) <= 0.66 THEN 'Medium Award'
            ELSE 'Big Award'
        END AS AwardSize
    FROM AwardDim ad
) ac ON cd2.CoachHigherAwardID = ac.AwardID
GROUP BY cd.ClubName;

WITH AwardClass AS (
    SELECT 
        ad.AwardID,
        CASE
            WHEN CUME_DIST() OVER (
                    PARTITION BY ad.AwardEventID
                    ORDER BY ad.AwardValueInPND
                ) <= 0.33 THEN 'Small Award'
            WHEN CUME_DIST() OVER (
                    PARTITION BY ad.AwardEventID
                    ORDER BY ad.AwardValueInPND
                ) <= 0.66 THEN 'Medium Award'
            ELSE 'Big Award'
        END AS AwardSize
    FROM AwardDim ad
)

SELECT
    cd.ClubName,
    cd2.CoachName,
    ac.AwardSize
FROM ClubCoachDim ccd
JOIN ClubDim cd 
    ON ccd.ClubID = cd.ClubID
JOIN CoachDim cd2 
    ON ccd.CoachID = cd2.CoachID
LEFT JOIN AwardClass ac 
    ON cd2.CoachHigherAwardID = ac.AwardID
WHERE ccd.CoachEndDate IS NULL
ORDER BY cd.ClubName, cd2.CoachName;

SELECT 
    cd.ClubName,
    COUNT(*) AS JoinedRows
FROM PlayerInGameDim pigd
JOIN ClubDim cd ON pigd.ClubID = cd.ClubID
JOIN ClubCoachDim ccd ON cd.ClubID = ccd.ClubID AND ccd.CoachEndDate IS NULL
JOIN CoachDim cd2 ON ccd.CoachID = cd2.CoachID
LEFT JOIN AwardDim ac ON cd2.CoachHigherAwardID = ac.AwardID
GROUP BY cd.ClubName
ORDER BY JoinedRows DESC;


SELECT 
    ClubName,
    String_Agg(CoachPosition, ', ') AS CoachPositions
FROM 
    ClubDim cd
    JOIN ClubCoachDim ccd ON cd.ClubID = ccd.ClubID
    JOIN CoachDim cd2 ON ccd.CoachID = cd2.CoachID
WHERE 
    ccd.CoachEndDate IS NOT NULL
GROUP BY cd.ClubName;

WITH player_kd AS (
    SELECT
        pig.ClubID,
        AVG(
            CASE 
                WHEN pr.PRDeaths = 0 THEN pr.PRKills
                ELSE pr.PRKills * 1.0 / pr.PRDeaths
            END
        ) AS avg_kd
    FROM PlayerInGameDim pig
    JOIN PersonalRecordDim pr 
        ON pig.PRID = pr.PRID
    GROUP BY pig.ClubID
),

coach_exp AS (
    SELECT
        cc.ClubID,
        AVG(c.CoachYearsOfExperience) AS avg_exp
    FROM ClubCoachDim cc
    JOIN CoachDim c 
        ON cc.CoachID = c.CoachID
    WHERE cc.CoachEndDate IS NULL   -- only current coaches
    GROUP BY cc.ClubID
),

combined AS (
    SELECT
        cd.ClubID,
        cd.ClubName,
        COALESCE(pk.avg_kd, 0) AS avg_kd,
        COALESCE(ce.avg_exp, 0) AS avg_exp
    FROM ClubDim cd
    LEFT JOIN player_kd pk 
        ON cd.ClubID = pk.ClubID
    LEFT JOIN coach_exp ce 
        ON cd.ClubID = ce.ClubID
),

normalised AS (
    SELECT
        ClubID,
        ClubName,
        avg_kd,
        avg_exp,

        -- Normalised K/D
        (avg_kd - MIN(avg_kd) OVER()) /
        NULLIF(MAX(avg_kd) OVER() - MIN(avg_kd) OVER(), 0) AS kd_norm,

        -- Normalised Experience
        (avg_exp - MIN(avg_exp) OVER()) /
        NULLIF(MAX(avg_exp) OVER() - MIN(avg_exp) OVER(), 0) AS exp_norm

    FROM combined
)

SELECT
    ClubName,
    avg_kd,
    avg_exp,
    kd_norm,
    exp_norm,

    -- 50/50 weighting
    (0.5 * kd_norm + 0.5 * exp_norm) AS team_strength

FROM normalised
ORDER BY team_strength DESC;

SELECT * FROM ClubCoachDim;

select * from awardDim;
select * from eventDim;

SELECT 
    ad.AwardEventID,
    ad.AwardValueInPND,
    cod.CoachID
FROM AwardDim ad
JOIN CoachDim cod ON cod.CoachHigherAwardID = ad.AwardID
WHERE ad.AwardValueInPND = (
    SELECT MAX(ad2.AwardValueInPND)
    FROM AwardDim ad2
    WHERE ad2.AwardEventID = ad.AwardEventID
)
ORDER BY 
    ad.AwardEventID;


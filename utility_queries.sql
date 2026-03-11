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
FROM INFORMATION_SCHEMA.COLUMNS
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
select * from EventFact;

select * from TimeDim;
SELECT * FROM DateDim;

select * from TicketDim;

Select * from StadiumDim;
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



SELECT GameTeam, GameResult From GameFact;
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

SELECT * FROM GameFact;
SELECT * FROM EventFact;
SELECT * FROM EventDim;
SELECT * FROM TicketDim;
SELECT * FROM GameDim;
SELECT * FROM PlayerInGameDim;
SELECT * FROM ClubDim;
SELECT * FROM AwardDim;
SELECT * FROM CoachDim;
SELECT * FROM OnlineSalesFact;
SELECT * FROM RefundFact;
SELECT * FROM StadiumDim;

SELECT * FROM PlayerDim;

SELECT *
FROM GameFact GF
JOIN EventDim E ON GF.EventID = E.EventID
JOIN DateDim D ON GF.DateID = D.DateID
WHERE D.DateYear <> E.EventYear;


SELECT
    CONCAT(EventName, ' ', EventYear) AS Event,
    StadiumName,
    StadiumCapacity,
    
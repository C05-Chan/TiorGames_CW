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
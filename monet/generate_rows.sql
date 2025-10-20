INSERT INTO Customer (cid, subscription, city, timeOfSubs, name, goldCustomer)
SELECT
    g AS cid,
    CASE (g % 4)
        WHEN 0 THEN 'Free'
        WHEN 1 THEN 'Basic'
        WHEN 2 THEN 'Premium'
        ELSE 'Family'
        END,
    CASE (g % 6)
        WHEN 0 THEN 'New York'
        WHEN 1 THEN 'London'
        WHEN 2 THEN 'Berlin'
        WHEN 3 THEN 'Tokyo'
        WHEN 4 THEN 'Sydney'
        ELSE 'Toronto'
        END,
    DATE '2015-01-01' + ((g % 3650) * INTERVAL '1' DAY),
    'Customer_' || CAST(g AS STRING),
    (g % 10 < 3)
FROM (
         WITH RECURSIVE seq(g) AS (
             SELECT CAST(1 AS INTEGER)
             UNION ALL
             SELECT g + 1 FROM seq WHERE g < 10000
         )
         SELECT g FROM seq
     ) AS s;

INSERT INTO "View" (viewID, custID, seriesID, season, episode, startingTime, endingTime)
SELECT
    g AS viewID,
    ((g * 37) % 10000) + 1 AS custID,
    'Series_' || CAST(((g * 13) % 500 + 1) AS STRING),
    ((g * 7) % 10) + 1 AS season,
    ((g * 11) % 20) + 1 AS episode,
    LPAD(CAST(((g * 3) % 24) AS STRING), 2, '0') || ':' ||
    LPAD(CAST(((g * 5) % 60) AS STRING), 2, '0') AS startingTime,
    LPAD(CAST(((g * 17) % 24) AS STRING), 2, '0') || ':' ||
    LPAD(CAST(((g * 19) % 60) AS STRING), 2, '0') AS endingTime
FROM (
         WITH RECURSIVE seq(g) AS (
             SELECT CAST(1 AS INTEGER)
             UNION ALL
             SELECT g + 1 FROM seq WHERE g < 50000
         )
         SELECT g FROM seq
     ) AS s;

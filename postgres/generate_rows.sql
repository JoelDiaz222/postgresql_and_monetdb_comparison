INSERT INTO Customer (cid, subscription, city, timeOfSubs, name, goldCustomer)
SELECT
    g AS cid,
    CASE (g % 4)
        WHEN 0 THEN 'Free'
        WHEN 1 THEN 'Basic'
        WHEN 2 THEN 'Premium'
        ELSE 'Family'
        END AS subscription,
    CASE (g % 6)
        WHEN 0 THEN 'New York'
        WHEN 1 THEN 'London'
        WHEN 2 THEN 'Berlin'
        WHEN 3 THEN 'Tokyo'
        WHEN 4 THEN 'Sydney'
        ELSE 'Toronto'
        END AS city,
    DATE '2015-01-01' + ((g % 3650) * INTERVAL '1 day') AS timeOfSubs,
    'Customer_' || g AS name,
    (g % 10 < 3) AS goldCustomer
FROM generate_series(1, 10000) g;

INSERT INTO View (viewID, custID, seriesID, season, episode, startingTime, endingTime)
SELECT
    g AS viewID,
    ((g * 37) % 10000) + 1 AS custID,
    'Series_' || ((g * 13) % 500 + 1),
    ((g * 7) % 10) + 1 AS season,
    ((g * 11) % 20) + 1 AS episode,
    LPAD(((g * 3) % 24)::TEXT, 2, '0') || ':' || LPAD(((g * 5) % 60)::TEXT, 2, '0'),
    LPAD(((g * 17) % 24)::TEXT, 2, '0') || ':' || LPAD(((g * 19) % 60)::TEXT, 2, '0')
FROM generate_series(1, 50000) g;


-- update table osm_poi_campsites based on members of site relations
--
-- (c) 2021-2026 Sven Geggus <sven-osm@geggus-net>
--
-- Changes made here might also need to be added to gen_poi_campsites.sql
--
-- merge tags from site relation itself into tags from related point or polygon
-- tagged as 'tourism'='camp_site'
-- this will prefer the tags from the site relation over the ones from the point or polygon

UPDATE
  osm_poi_campsites cs
SET
  -- ignore addr:country from site relation
  tags = cs.tags || (sr.site_tags - 'type'::text - 'site'::text - 'addr:country'::text)
FROM (
  SELECT
    member_id,
    member_type,
    site_tags
  FROM
    osm_poi_camp_siterel_extended
  WHERE
    member_tags ->> 'tourism' = 'camp_site') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- telephone in site relations
UPDATE
  osm_poi_campsites cs
SET
  telephone = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'telephone') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- post_box in site relations
UPDATE
  osm_poi_campsites cs
SET
  post_box = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'post_box') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- drinking_water in site relations
UPDATE
  osm_poi_campsites cs
SET
  drinking_water = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'drinking_water') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- any shop (likely convenience) in site relations
UPDATE
  osm_poi_campsites cs
SET
  shop = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND (r.member_tags ? 'shop'
        AND r.member_tags ->> 'shop' != 'laundry')) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- laundry or washing machine in site relations
UPDATE
  osm_poi_campsites cs
SET
  laundry = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND ((r.member_tags ->> 'amenity' = 'washing_machine')
        OR (r.member_tags ->> 'shop' = 'laundry'))) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- sanitary_dump_station in site relations 1(4)
UPDATE
  osm_poi_campsites cs
SET
  sanitary_dump_station = '{}'
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'sanitary_dump_station') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- sanitary_dump_station in site relations 2(4)
UPDATE
  osm_poi_campsites cs
SET
  sanitary_dump_station = array_append(sanitary_dump_station, 'grey_water')
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'sanitary_dump_station'
      AND r.member_tags ->> 'sanitary_dump_station:grey_water' = 'yes') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- sanitary_dump_station in site relations 3(4)
UPDATE
  osm_poi_campsites cs
SET
  sanitary_dump_station = array_append(sanitary_dump_station, 'chemical_toilet')
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'sanitary_dump_station'
      AND r.member_tags ->> 'sanitary_dump_station:chemical_toilet' = 'yes') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- sanitary_dump_station in site relations 4(4)
UPDATE
  osm_poi_campsites cs
SET
  sanitary_dump_station = '{yes}'
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'sanitary_dump_station') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type
  AND cs.sanitary_dump_station = '{}';

-- firepit in site relations
UPDATE
  osm_poi_campsites cs
SET
  firepit = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'firepit') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- bbq in site relations
UPDATE
  osm_poi_campsites cs
SET
  bbq = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND ((r.member_tags ->> 'amenity' = 'bbq')
        OR ((r.member_tags ->> 'leisure' = 'firepit')
          AND (r.member_tags ? 'grate')
          AND (r.member_tags ->> 'grate' = 'yes')))) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- toilets in site relations
UPDATE
  osm_poi_campsites cs
SET
  toilets = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'toilets') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- showers or toilets with shower tag in site relations
UPDATE
  osm_poi_campsites cs
SET
  shower = showertype
FROM (
  SELECT
    s.member_id,
    s.member_type,
    MIN(
      CASE
        WHEN (r.member_tags ->> 'amenity' = 'shower') AND r.member_tags ->> 'hot_water' = 'yes' then 'hot'::showertype
        WHEN (r.member_tags ->> 'amenity' = 'toilets') AND r.member_tags ->> 'shower' = 'hot' then 'hot'::showertype
        WHEN (r.member_tags ->> 'amenity' = 'shower') AND r.member_tags ->> 'hot_water' = 'no' then 'cold'::showertype
        WHEN (r.member_tags ->> 'amenity' = 'toilets') AND r.member_tags ->> 'shower' = 'cold' then 'cold'::showertype    
        WHEN (r.member_tags ->> 'amenity' = 'shower') AND NOT ( r.member_tags ? 'hot_water') then 'yes'::showertype
        WHEN (r.member_tags ->> 'amenity' = 'toilets') AND r.member_tags ->> 'shower' = 'yes' then 'yes'::showertype
        WHEN (s.member_tags ->> 'shower' = 'hot') then 'hot'::showertype
        WHEN (s.member_tags ->> 'shower' = 'cold') then 'cold'::showertype
        WHEN (s.member_tags ->> 'shower' = 'yes') then 'yes'::showertype
        WHEN (s.member_tags ->> 'shower' = 'outdoor') then 'yes'::showertype
        WHEN (s.member_tags ->> 'shower' = 'no') then 'no'::showertype
      ELSE 'untagged'::showertype END
    ) as showertype
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND ((r.member_tags ->> 'amenity' = 'shower')
        OR ((r.member_tags ->> 'amenity' = 'toilets')
          AND (r.member_tags ? 'shower'))) GROUP BY s.member_id,s.member_type) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- playground in site relations
UPDATE
  osm_poi_campsites cs
SET
  playground = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'playground') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- swimming_pool in site relations
UPDATE
  osm_poi_campsites cs
SET
  swimming_pool = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'swimming_pool') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- golf_course in site relations
UPDATE
  osm_poi_campsites cs
SET
  golf_course = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'golf_course') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- miniature_golf in site relations
UPDATE
  osm_poi_campsites cs
SET
  miniature_golf = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'miniature_golf') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- bowling_alley in site relations
UPDATE
  osm_poi_campsites cs
SET
  bowling_alley = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'bowling_alley') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- sauna in site relations
UPDATE
  osm_poi_campsites cs
SET
  sauna = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'leisure' = 'sauna') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- fast_food in site relations
UPDATE
  osm_poi_campsites cs
SET
  fast_food = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'fast_food') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- restaurant in site relations
UPDATE
  osm_poi_campsites cs
SET
  restaurant = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'restaurant') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- pub in site relations
UPDATE
  osm_poi_campsites cs
SET
  pub = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'pub') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- bar in site relations
UPDATE
  osm_poi_campsites cs
SET
  bar = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'bar') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- kitchen in site relations
UPDATE
  osm_poi_campsites cs
SET
  bar = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'kitchen') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;


-- sinks or kitchen with sink != 'no' in site relations
UPDATE
  osm_poi_campsites cs
SET
  sink = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND ((r.member_tags ->> 'amenity' = 'sink')
        OR ((r.member_tags ->> 'amenity' = 'kitchen')
          AND (r.member_tags ? 'sink')
          AND (r.member_tags ->> 'sink' != 'no')))) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- fridges or kitchen with fridge != 'no' in site relations
UPDATE
  osm_poi_campsites cs
SET
  fridge = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND ((r.member_tags ->> 'amenity' = 'fridge')
        OR ((r.member_tags ->> 'amenity' = 'kitchen')
          AND (r.member_tags ? 'fridge')
          AND (r.member_tags ->> 'fridge' != 'no')))) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

UPDATE
  osm_poi_campsites cs
SET
  shelter = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND (((r.member_tags ->> 'amenity' = 'shelter')) AND (r.member_tags ->> 'shelter_type' IN ('basic_hut', 'lean_to'))
          OR (r.member_tags ->> 'tourism' = 'wilderness_hut'))
      ) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- picnic_table in site relations
UPDATE
  osm_poi_campsites cs
SET
  bar = TRUE
FROM (
  SELECT
    s.member_id,
    s.member_type
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ->> 'amenity' = 'picnic_table') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- sports facilities in site relations
UPDATE
  osm_poi_campsites cs
SET
  sport = ARRAY ( SELECT DISTINCT
      UNNEST(cs.sport || sr.sport))
FROM (
  SELECT
    s.member_id,
    s.member_type,
    array_agg(r.member_tags ->> 'sport') AS sport
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND r.member_tags ? 'sport'
  GROUP BY
    s.member_id,
    s.member_type) sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- Add site relation URL to member campsites
UPDATE
  osm_poi_campsites cs
SET
  -- This will overwrite the site_relation value with the latter one,
  -- if the site is a member of more than one site relation
  tags = tags || jsonb_build_object('site_relation', sr.site_id::text)
FROM (
  SELECT
    member_id,
    member_type,
    site_id
  FROM
    osm_poi_camp_siterel_extended
  WHERE
    member_tags ->> 'tourism' = 'camp_site') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- Mark campsites which are members of an invalid site relation
-- with more than one member tagged 'tourism' = 'camp_site'
UPDATE
  osm_poi_campsites cs
SET
  tags = tags || jsonb_build_object('site_relation_state', 'invalid')
FROM (
  SELECT
    member_id,
    member_type
  FROM
    osm_poi_camp_siterel_extended
  WHERE
    site_id IN (
      SELECT
        site_id
      FROM (
        SELECT
          site_id,
          count(*)
        FROM
          osm_poi_camp_siterel_extended
        WHERE
          member_tags ->> 'tourism' = 'camp_site'
        GROUP BY
          site_id) AS c
      WHERE
        COUNT != 1)
      AND member_tags ->> 'tourism' = 'camp_site') sr
WHERE
  cs.osm_id = sr.member_id
  AND cs.osm_type = sr.member_type;

-- Mark campsites which are members of a redundant site relation
-- with all POI objects inside the 'tourism' = 'camp_site' polygon
UPDATE
  osm_poi_campsites cs
SET
  tags = tags || jsonb_build_object('site_relation_state', 'useless')
FROM (
  SELECT
    s.member_id,
    bool_and(st_within (r.geom, s.geom)) AS WITHIN
  FROM
    osm_poi_camp_siterel_extended s
    INNER JOIN osm_poi_camp_siterel_extended r ON s.site_id = r.site_id
      AND s.member_tags ->> 'tourism' = 'camp_site'
      AND ((r.member_tags ->> 'tourism' != 'camp_site')
        OR NOT (r.member_tags ? 'tourism'))
      GROUP BY
        s.member_id) sr
WHERE
  sr.within = TRUE
  AND cs.osm_id = sr.member_id;

-- remove shelters referenced in site relation from shelter table
DELETE FROM osm_poi_shelters ps USING osm_poi_camp_siterel csr where csr.member_id=ps.osm_id;

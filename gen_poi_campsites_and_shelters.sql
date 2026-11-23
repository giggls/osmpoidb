-- Shelter table is currently generated directly from osm2pgsql
-- as we currently need no poi in poi feature

CREATE VIEW osm_poi_campsites_and_shelters AS
SELECT * from osm_poi_campsites
UNION ALL
SELECT
  osm_id,
  geom,
  tags,
  timestamp,
  osm_type,
  'shelter',
  FALSE AS telephone,
  FALSE AS post_box,
  drinking_water AS drinking_water,
  FALSE AS power_supply,
  FALSE AS shop,
  FALSE AS laundry,
  ARRAY[]::text[] AS sanitary_dump_station,
  firepit AS firepit,
  bbq AS bbq,
  toilets AS toilets,
  playground AS playground,
  FALSE AS swimming_pool,
  FALSE AS golf_course,
  FALSE AS miniature_golf,
  FALSE AS bowling_alley,
  FALSE AS sauna,
  FALSE AS fast_food,
  FALSE AS restaurant,
  FALSE AS pub,
  FALSE AS bar,
  FALSE AS cabin,
  FALSE AS static_caravan,
  FALSE AS shelter,
  FALSE AS kitchen,
  FALSE AS sink,
  FALSE AS fridge,
  picnic_table AS picnic_table,
  shower AS shower,
  '{}' AS sport,
  TRUE
FROM osm_poi_shelters;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO public;

-- remove shelters located inside camp_site or caravan_site polygons
-- this also needs to be called in post-update.sql
DELETE from osm_poi_shelters s
WHERE dirty
AND EXISTS (
  SELECT 1
  FROM osm_poi_campsites c
  WHERE c.osm_type != 'N'
  AND ST_Intersects(s.geom, c.geom)
);

-- remove shelters located near camp_site or caravan_site nodes
-- do not do this for shelters which are part of a site relation
-- this also needs to be called in post-update.sql
DELETE from osm_poi_shelters s
WHERE dirty
AND EXISTS (
  SELECT 1
  FROM osm_poi_campsites c
  WHERE osm_type = 'N'
  AND ST_DWithin(c.geom::geography, s.geom::geography, 100.0)
)
AND NOT EXISTS (
  SELECT 1
  FROM osm_poi_camp_siterel r
  WHERE r.member_id = s.osm_id
);


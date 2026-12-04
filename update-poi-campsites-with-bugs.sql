-- update osm_poi_campsites with obvious bugs to display them on Open Camping Map
--
-- (c) 2022-2026 Sven Geggus <sven-osm@geggus-net>
--
-- tourism=camp_site objects inside tourism=camp_site objects
-- are obviously bugs, so both types need to be marked.
-- 
-- We marked the inner objects as invisible and add a list of
-- inner objects to the the outside object.
--
--

BEGIN;
SET LOCAL jit = off;

-- Run spatial join only once for both selects
CREATE TEMP TABLE cs_pairs ON COMMIT DROP AS
SELECT o.osm_id AS id_o, o.osm_type AS type_o,
       i.osm_id AS id_i, i.osm_type AS type_i,
       i.tags ->> 'tourism' AS tourism_i
FROM osm_poi_campsites o
JOIN osm_poi_campsites i
  ON st_contains(o.geom, i.geom)
 AND (o.osm_id, o.osm_type) <> (i.osm_id, i.osm_type)
WHERE o.osm_type IN ('W','R');

WITH outer_agg AS (
  SELECT id_o, type_o,
         string_agg('https://osm.org/' ||
                    CASE type_i WHEN 'W' THEN 'way/' WHEN 'N' THEN 'node/' ELSE 'relation/' END
                    || id_i::text, ' ' ORDER BY type_i, id_i) AS urls
  FROM cs_pairs
  WHERE tourism_i IS DISTINCT FROM 'caravan_site'
  GROUP BY id_o, type_o
),
inner_set AS (
  SELECT DISTINCT id_i, type_i FROM cs_pairs
),
target AS (
  SELECT cs.osm_id, cs.osm_type,
         CASE WHEN oa.urls IS NULL THEN cs.tags - 'contains_sites'
              ELSE cs.tags || jsonb_build_object('contains_sites', oa.urls)
         END AS new_tags,
         (ins.id_i IS NULL) AS new_visible
  FROM osm_poi_campsites cs
  LEFT JOIN outer_agg oa ON oa.id_o = cs.osm_id AND oa.type_o = cs.osm_type
  LEFT JOIN inner_set ins ON ins.id_i = cs.osm_id AND ins.type_i = cs.osm_type
)
UPDATE osm_poi_campsites cs
SET tags = t.new_tags,
    visible = t.new_visible
FROM target t
WHERE cs.osm_id = t.osm_id
  AND cs.osm_type = t.osm_type
  AND (cs.tags IS DISTINCT FROM t.new_tags
       OR cs.visible IS DISTINCT FROM t.new_visible);

COMMIT;

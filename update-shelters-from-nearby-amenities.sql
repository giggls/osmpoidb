


-- Update amenity colums in osm_poi_shelters
-- when amenities are available within a radius of "radius_m"

DO $$
DECLARE
    radius_m double precision := 100.0;
BEGIN
    WITH agg AS (
        SELECT
            ps.osm_id,
            ps.osm_type,
            COALESCE(x.toilets,        false) AS toilets,
            COALESCE(x.drinking_water, false) AS drinking_water,
            COALESCE(x.picnic_table,   'untagged'::picnictype) AS picnic_table,
            COALESCE(x.firepit,        false) AS firepit,
            COALESCE(x.bbq,            false) AS bbq,
            COALESCE(x.playground,     false) AS playground,
            COALESCE(x.shower,         'untagged'::showertype) AS shower
        FROM osm_poi_shelters AS ps
        CROSS JOIN LATERAL (
            SELECT
                bool_or(true) FILTER (WHERE t.amenity = 'toilets') AS toilets,

                bool_or(true) FILTER (WHERE t.amenity IN ('drinking_water', 'water_point')
                                         OR (t.man_made = 'water_tap' AND t.drinking_water = 'yes')) AS drinking_water,

                min(CASE
                        WHEN t.leisure = 'picnic_table' AND t.covered = 'yes'             THEN 'covered'::picnictype
                        WHEN t.amenity = 'shelter' AND t.shelter_type = 'picnic_shelter'  THEN 'covered'::picnictype
                        WHEN t.leisure = 'picnic_table'                                   THEN 'yes'::picnictype
                        WHEN t.tourism = 'picnic_site'                                    THEN 'yes'::picnictype
                        ELSE 'untagged'::picnictype
                    END)
                    FILTER (WHERE t.leisure = 'picnic_table'
                               OR t.tourism = 'picnic_site'
                               OR (t.amenity = 'shelter' AND t.shelter_type = 'picnic_shelter')) AS picnic_table,

                bool_or(true) FILTER (WHERE t.leisure = 'firepit'
                                         OR (t.tourism = 'picnic_site' AND t.fireplace = 'yes')) AS firepit,

                bool_or(true) FILTER (WHERE t.amenity = 'bbq'
                                         OR (t.leisure = 'firepit' AND t.grate = 'yes')) AS bbq,

                bool_or(true) FILTER (WHERE t.leisure = 'playground') AS playground,

                min(CASE
                        WHEN t.amenity = 'shower'  AND t.hot_water = 'yes'  THEN 'hot'::showertype
                        WHEN t.amenity = 'shower'  AND t.hot_water = 'no'   THEN 'cold'::showertype
                        WHEN t.amenity = 'shower'  AND t.hot_water IS NULL  THEN 'yes'::showertype
                        WHEN t.amenity = 'toilets' AND t.shower = 'hot'     THEN 'hot'::showertype
                        WHEN t.amenity = 'toilets' AND t.shower = 'cold'    THEN 'cold'::showertype
                        WHEN t.amenity = 'toilets' AND t.shower = 'yes'     THEN 'yes'::showertype
                        WHEN t.amenity = 'toilets' AND t.shower = 'no'      THEN 'no'::showertype
                        ELSE 'untagged'::showertype
                    END)
                    FILTER (WHERE t.amenity = 'shower'
                               OR (t.amenity = 'toilets' AND t.shower IS NOT NULL)) AS shower
            FROM osm_poi_all AS pa
            CROSS JOIN LATERAL (
                SELECT pa.tags ->> 'amenity'        AS amenity,
                       pa.tags ->> 'leisure'        AS leisure,
                       pa.tags ->> 'tourism'        AS tourism,
                       pa.tags ->> 'man_made'       AS man_made,
                       pa.tags ->> 'drinking_water' AS drinking_water,
                       pa.tags ->> 'covered'        AS covered,
                       pa.tags ->> 'shelter_type'   AS shelter_type,
                       pa.tags ->> 'fireplace'      AS fireplace,
                       pa.tags ->> 'grate'          AS grate,
                       pa.tags ->> 'hot_water'      AS hot_water,
                       pa.tags ->> 'shower'         AS shower
            ) AS t
            WHERE ST_DWithin(pa.geom::geography,
                             ST_Centroid(ps.geom)::geography,
                             radius_m)
              -- optional pre-filter: only relevant POIs
              -- This gives even more speed (less calls to ST_DWithin)
              AND (t.amenity IN ('toilets','drinking_water','water_point','shelter','bbq','shower')
                   OR t.leisure IN ('picnic_table','firepit','playground')
                   OR t.tourism = 'picnic_site'
                   OR t.man_made = 'water_tap')
        ) AS x
        WHERE ps.dirty
    )
    UPDATE osm_poi_shelters AS ps
    SET toilets        = agg.toilets,
        drinking_water = agg.drinking_water,
        picnic_table   = agg.picnic_table,
        firepit        = agg.firepit,
        bbq            = agg.bbq,
        playground     = agg.playground,
        shower         = agg.shower,
        dirty          = false
    FROM agg
    WHERE ps.osm_id  = agg.osm_id AND ps.osm_type  = agg.osm_type;
END;
$$ LANGUAGE plpgsql;




-- Update amenity colums in osm_poi_shelter
-- when amenities are available within a radius of "radius_m"
DO $$
DECLARE
    radius_m double precision := 100.0;
BEGIN
    UPDATE osm_poi_shelter AS ps
    SET toilets = EXISTS (
      SELECT 1
      FROM osm_poi_all AS pa
      WHERE pa.tags ->> 'amenity' = 'toilets'
        AND ST_DWithin(
            pa.geom::geography,
            ST_Centroid(ps.geom)::geography,
            radius_m
        )
    ) WHERE dirty;

    UPDATE osm_poi_shelter AS ps
    SET drinking_water = EXISTS (
      SELECT 1
      FROM osm_poi_all AS pa
      WHERE ((pa.tags ->> 'amenity' = 'drinking_water')
        OR ((pa.tags ->> 'man_made' = 'water_tap') AND (pa.tags ->> 'drinking_water' = 'yes'))
        OR (pa.tags ->> 'amenity' = 'water_point'))
        AND ST_DWithin(
            pa.geom::geography,
            ST_Centroid(ps.geom)::geography,
            radius_m
        )
    ) WHERE dirty;
    
    UPDATE osm_poi_shelter AS ps
    SET picnic_table = COALESCE(
      (
        SELECT MIN(
            CASE
                WHEN (pa.tags ->> 'leisure' = 'picnic_table') AND pa.tags ->> 'covered' = 'yes' then 'covered'::picnictype
                WHEN (pa.tags ->> 'amenity' = 'shelter') AND pa.tags ->> 'shelter_type' = 'picnic_shelter' then 'covered'::picnictype
                WHEN (pa.tags ->> 'amenity' = 'shelter') AND pa.tags ->> 'shelter_type' = 'picnic_shelter' then 'covered'::picnictype
                WHEN (pa.tags ->> 'leisure' = 'picnic_table') then 'yes'::picnictype
                WHEN (pa.tags ->> 'tourism' = 'picnic_site') then 'yes'::picnictype
                ELSE 'untagged'::picnictype
            END
        )
        FROM osm_poi_all AS pa
        WHERE ((pa.tags ->> 'leisure' = 'picnic_table')
          OR (pa.tags ->> 'tourism' = 'picnic_site')
          OR ((pa.tags ->> 'amenity' = 'shelter') AND (pa.tags ->> 'shelter_type' = 'picnic_shelter')))
          AND ST_DWithin(
              pa.geom::geography,
              ST_Centroid(ps.geom)::geography,
              radius_m
          )
          ),
         'untagged'::picnictype
    ) WHERE dirty;
    
    UPDATE osm_poi_shelter AS ps
    SET firepit = EXISTS (
      SELECT 1
      FROM osm_poi_all AS pa
      WHERE (pa.tags ->> 'leisure' = 'firepit'
        OR ((pa.tags ->> 'tourism' = 'picnic_site') AND (pa.tags ->> 'fireplace' = 'yes')))
        AND ST_DWithin(
            pa.geom::geography,
            ST_Centroid(ps.geom)::geography,
            radius_m
        )
    ) WHERE dirty;
    
    UPDATE osm_poi_shelter AS ps
    SET bbq = EXISTS (
      SELECT 1
      FROM osm_poi_all AS pa
      WHERE ((pa.tags ->> 'amenity' = 'bbq')
        OR ((pa.tags ->> 'leisure' = 'firepit') AND (pa.tags ? 'grate') AND (pa.tags ->> 'grate' = 'yes')))
        AND ST_DWithin(
            pa.geom::geography,
            ST_Centroid(ps.geom)::geography,
            radius_m
        )
    ) WHERE dirty;
    
    UPDATE osm_poi_shelter AS ps
    SET playground = EXISTS (
      SELECT 1
      FROM osm_poi_all AS pa
      WHERE pa.tags ->> 'leisure' = 'playground'
        AND ST_DWithin(
            pa.geom::geography,
            ST_Centroid(ps.geom)::geography,
            radius_m
        )
    ) WHERE dirty;
    
    UPDATE osm_poi_shelter AS ps
    SET shower = COALESCE(
      (
        SELECT MIN(
            CASE
                WHEN (pa.tags ->> 'amenity' = 'shower') AND pa.tags ->> 'hot_water' = 'yes' then 'hot'::showertype
                WHEN (pa.tags ->> 'amenity' = 'shower') AND pa.tags ->> 'hot_water' = 'no' then 'cold'::showertype
                WHEN (pa.tags ->> 'amenity' = 'shower') AND NOT ( pa.tags ? 'hot_water') then 'yes'::showertype
                WHEN (pa.tags ->> 'amenity' = 'toilets') AND pa.tags ->> 'shower' = 'hot' then 'hot'::showertype
                WHEN (pa.tags ->> 'amenity' = 'toilets') AND pa.tags ->> 'shower' = 'cold' then 'cold'::showertype
                WHEN (pa.tags ->> 'amenity' = 'toilets') AND pa.tags ->> 'shower' = 'yes' then 'yes'::showertype
                WHEN (pa.tags ->> 'amenity' = 'toilets') AND pa.tags ->> 'shower' = 'no' then 'no'::showertype
                ELSE 'untagged'::showertype
            END
        )
        FROM osm_poi_all AS pa
        WHERE (pa.tags ->> 'amenity' = 'shower'
               OR (pa.tags ->> 'amenity' = 'toilets') AND (pa.tags ? 'shower'))
          AND ST_DWithin(
              pa.geom::geography,
              ST_Centroid(ps.geom)::geography,
              radius_m
          )
          ),
         'untagged'::showertype
    ) WHERE dirty;

    UPDATE osm_poi_shelter SET dirty=false WHERE dirty;

END;
$$ LANGUAGE plpgsql;

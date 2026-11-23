
SET client_min_messages = WARNING;
-- the table we write campsite ids to which need to get refreshed
CREATE TABLE IF NOT EXISTS osm_todo_cs_trigger (osm_type char(1), osm_id bigint);

-- the table we write playground ids to which need to get refreshed
CREATE TABLE IF NOT EXISTS osm_todo_pg_trigger (osm_type char(1), osm_id bigint);

DROP TRIGGER IF EXISTS delete_point_trigger ON osm_poi_point;
DROP TRIGGER IF EXISTS delete_poly_trigger ON osm_poi_poly;
DROP TRIGGER IF EXISTS delete_line_trigger ON osm_poi_line;
SET client_min_messages = NOTICE;

CREATE OR REPLACE FUNCTION delete_object()
  RETURNS TRIGGER 
  LANGUAGE PLPGSQL
  AS
$$
BEGIN
        -- check if object is playground and delete if so
        IF (OLD.tags ->> 'leisure' = 'playground') THEN
          DELETE FROM osm_poi_playgrounds where osm_id=OLD.osm_id AND osm_type=OLD.osm_type;
          RETURN OLD;
        END IF;
        
        IF (OLD.tags ->> 'tourism' IN ('camp_site', 'caravan_site')) THEN
          DELETE FROM osm_poi_campsites where osm_id=OLD.osm_id AND osm_type=OLD.osm_type;
          RETURN OLD;
        END IF;
        
        -- object is neither camp_site nor playground so check for intersections

        -- if object intersected with a polygon shaped playground add playground object to table osm_todo_pg_trigger
        INSERT INTO osm_todo_pg_trigger(osm_id,osm_type)
        SELECT osm_id,osm_type
        FROM osm_poi_poly
        WHERE (tags ->> 'leisure' = 'playground')
        AND ST_Intersects((SELECT geom from osm_poi_all WHERE osm_id=OLD.osm_id AND osm_type=OLD.osm_type limit 1),geom);

        -- if object intersected with a polygon shaped campsite add camp site object to table osm_todo_cs_trigger
        INSERT INTO osm_todo_cs_trigger(osm_id,osm_type)                                   
        SELECT osm_id,osm_type
        FROM osm_poi_poly
        WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site'))
        AND ST_Intersects((SELECT geom from osm_poi_all WHERE osm_id=OLD.osm_id AND osm_type=OLD.osm_type limit 1),geom);
        
        -- check if object is located near a point shaped camp site object and if so also add to osm_todo_cs_trigger
        INSERT INTO osm_todo_cs_trigger(osm_id,osm_type)
        SELECT osm_id,'N'
        FROM osm_poi_point
        WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site'))
        AND ST_DWithin(geom::geography, (SELECT geom from osm_poi_all WHERE osm_id=OLD.osm_id AND osm_type=OLD.osm_type limit 1)::geography, 100.0);
        
        -- if object is not shelter or wilderness_hut but near one of them mark as dirty
        UPDATE osm_poi_shelters
        SET dirty=true
        FROM (
        SELECT osm_id,osm_type FROM osm_poi_all
        WHERE (((tags ->> 'amenity' = 'shelter') AND tags ->> 'shelter_type' IN ('basic_hut', 'lean_to')) OR (tags ->> 'tourism' = 'wilderness_hut'))
        AND ST_DWithin(geom::geography, (SELECT geom from osm_poi_all WHERE osm_id=659 AND osm_type='N' limit 1)::geography, 100.0)
        ) as subquery
        WHERE subquery.osm_id = osm_poi_shelters.osm_id AND subquery.osm_type = osm_poi_shelters.osm_type;

	RETURN OLD;
END;
$$;

CREATE TRIGGER delete_point_trigger BEFORE DELETE ON osm_poi_point FOR EACH ROW EXECUTE PROCEDURE delete_object();
CREATE TRIGGER delete_poly_trigger BEFORE DELETE ON osm_poi_poly FOR EACH ROW EXECUTE PROCEDURE delete_object();
CREATE TRIGGER delete_line_trigger BEFORE DELETE ON osm_poi_line FOR EACH ROW EXECUTE PROCEDURE delete_object();

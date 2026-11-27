-- generate indexes for imported data

-- Indexes 4 jsonb

CREATE INDEX osm_poi_point_tags_index ON osm_poi_point USING GIN (tags);
CREATE INDEX osm_poi_poly_tags_index ON osm_poi_poly USING GIN (tags);

-- Indexes 4 osm_id (this needs an upstream fix)
CREATE INDEX osm_poi_point_osm_id_idx ON osm_poi_point USING btree(osm_id);
CREATE INDEX osm_poi_poly_osm_id_idx ON osm_poi_poly USING btree(osm_id);
CREATE INDEX osm_poi_line_osm_id_idx ON osm_poi_line USING btree(osm_id);

CREATE INDEX osm_poi_camp_siterel_member_id_idx ON osm_poi_camp_siterel USING btree(member_id);

-- Indexes 4 campsites
CREATE INDEX osm_poi_point_campsite_index ON osm_poi_point USING GIST (geom) WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site'));
CREATE INDEX osm_poi_poly_campsite_index ON osm_poi_poly USING GIST (geom) WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site'));
CREATE INDEX osm_poi_point_campsite_geography__index ON osm_poi_point USING GIST ((geom::geography)) WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site'));

CREATE INDEX osm_poi_rels_campsite_index ON osm_poi_poly USING GIST (geom) WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site')) AND osm_type = 'R';
CREATE INDEX osm_poi_ways_campsite_index ON osm_poi_poly USING GIST (geom) WHERE (tags ->> 'tourism' IN ('camp_site', 'caravan_site')) AND osm_type = 'W';

-- Indexes 4 playgrounds
CREATE INDEX osm_poi_point_playground_index ON osm_poi_point USING GIST (geom) WHERE (tags ->> 'leisure') = 'playground';
CREATE INDEX osm_poi_poly_playground_index ON osm_poi_poly USING GIST (geom) WHERE (tags ->> 'leisure') = 'playground';

CREATE INDEX osm_poi_rels_playground_index ON osm_poi_poly USING GIST (geom) WHERE (tags ->> 'leisure') = 'playground' AND osm_type = 'R';
CREATE INDEX osm_poi_ways_playground_index ON osm_poi_poly USING GIST (geom) WHERE (tags ->> 'leisure') = 'playground' AND osm_type = 'W';

-- Indexes 4 geography data type (unfortunately needed for ST_DWithin)
CREATE INDEX osm_poi_point_geography_idx ON osm_poi_point USING GIST ((geom::geography));
CREATE INDEX osm_poi_poly_geography_idx ON osm_poi_poly USING GIST ((geom::geography));
CREATE INDEX osm_poi_line_geography_idx ON osm_poi_line USING GIST ((geom::geography));
CREATE INDEX osm_poi_shelters_geography_idx ON osm_poi_shelters USING GIST ((geom::geography));

-- Partial Index for dirty flag on osm_poi_shelters
CREATE INDEX osm_poi_shelters_geom_dirty_index ON osm_poi_shelters USING gist (geom) WHERE dirty;

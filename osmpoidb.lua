-- lua script for osm2pgsql to import and update osmpoidb
--
-- (c) 2022-2026 Sven Geggus <sven-osm@geggus-net>

-- Unify the following keys in the database
local unified_keys = {
    booking = "reservation",
    phone = "contact:phone",
    fax = "contact:fax",
    website = "contact:website",
    email = "contact:email",
    mobile = "contact:mobile",
    url = "contact:website"
};


local allowed_polygon_tags = {
    amenity='*',
    historic='*',
    leisure='*',
    shop='*',
    tourism='*',
    industrial='*',
    craft='*',
    man_made='*',
    healthcare='*',
    emergency='*',
    playground='*',
    camp_site='*',
    building={'cabin','static_caravan'}
}

local allowed_line_tags = {
    playground='*',
    amenity='*'
}

local allowed_point_tags = {
    amenity='*',
    historic='*',
    leisure='*', 
    shop='*',    
    tourism='*', 
    industrial='*',
    craft='*',
    man_made='*',
    healthcare='*',
    emergency='*',
    highway='*',
    -- It is IMO a bad tagging decision that we need those here :(
    playground='*',
    camp_site='*',
    building={'cabin','static_caravan'}
}

function contains(list, x)
  for _, v in pairs(list) do
    if v == x then return true end
  end
  return false
end

function has_any_of(tags, list)
  for k,v in pairs(tags) do
    if list[k] then
      if (list[k] == '*') then
        return true
      else
        if contains(list[k],v) then
          return true
        end
      end
    end
  end
  return false
end

-- unify_keys and 'addr:country' if set
function unify_keys(tags)
  for k,v in pairs(unified_keys) do
    if (tags[k] ~= nil) then
      tags[unified_keys[k]]=tags[k];
      tags[k]=nil;
    end
  end
end

-- The global variable "osm2pgsql" is used to talk to the main osm2pgsql code.
-- You can, for instance, get the version of osm2pgsql:
print('osm2pgsql version: ' .. osm2pgsql.version)

-- A place to store the SQL tables we will define shortly.
local tables = {}

tables.point = osm2pgsql.define_table{
    name = 'osm_poi_point',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'id', sql_type = 'serial', create_only=true },
        { column = 'timestamp', sql_type = 'timestamp' },
        { column = 'tags',  type = 'jsonb' },
        { column = 'geom',  type = 'point', projection = 'latlong'  }
    }
}

tables.line = osm2pgsql.define_table{
    name = 'osm_poi_line',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'id', sql_type = 'serial', create_only=true },
        { column = 'timestamp', sql_type = 'timestamp' },
        { column = 'tags',  type = 'jsonb' },
        { column = 'geom',  type = 'linestring', projection = 'latlong'  }
    }
}

tables.polygon = osm2pgsql.define_table{
    name = 'osm_poi_poly',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'id', sql_type = 'serial', create_only=true },
        { column = 'timestamp', sql_type = 'timestamp' },
        { column = 'tags',  type = 'jsonb' },
        { column = 'geom',  type = 'multipolygon', projection = 'latlong'  }
    }
}

tables.siterel = osm2pgsql.define_table{
    name = 'osm_poi_camp_siterel',
    ids = { type = 'relation', id_column = 'site_id'},
    columns = {
        { column = 'id', sql_type = 'serial', create_only=true },
        { column = 'timestamp', sql_type = 'timestamp' },
        { column = 'member_id', type = 'bigint' },
        { column = 'member_type', type = 'text' },
        { column = 'site_tags',  type = 'jsonb' }
    }
}

tables.todocs = osm2pgsql.define_table{
    name = 'osm_todo_campsites',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {{ column = 'is_cs', type = 'bool' }}
}

tables.todocsr = osm2pgsql.define_table{
    name = 'osm_todo_camp_siterel',
    ids = { type = 'relation', id_column = 'osm_id'},
    columns = {
        { column = 'id', sql_type = 'serial', create_only=true }
    }
}

tables.todopg = osm2pgsql.define_table{
    name = 'osm_todo_playgrounds',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {{ column = 'is_pg', type = 'bool' }}
}

tables.shelter = osm2pgsql.define_table{
    name = 'osm_poi_shelters',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
    	{ column = 'timestamp', sql_type = 'timestamp' },
        { column = 'tags',  type = 'jsonb' },
        { column = 'geom',  type = 'geometry', projection = 'latlong' },
        { column = 'drinking_water', type = 'bool', create_only=true },
        { column = 'firepit', type = 'bool', create_only=true },
        { column = 'bbq', type = 'bool', create_only=true },
        { column = 'toilets', type = 'bool', create_only=true },
        { column = 'playground', type = 'bool', create_only=true },
        { column = 'picnic_table', sql_type = 'picnictype', create_only=true },
        { column = 'shower', sql_type = 'showertype', create_only=true },
        { column = 'dirty', type = 'bool' }
    }
}

tables.todosh = osm2pgsql.define_table{
    name = 'osm_todo_shelters',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {}
}

-- Debug output: Show definition of tables
for name, table in pairs(tables) do
    print("\ntable '" .. name .. "':")
    print("  name='" .. table:name() .. "'")
--    print("  columns=" .. inspect(table:columns()))
end

-- In append mode add new objects into todo tables to be processed
-- in post-update SQL script
function fill_todo_tables(object)

      local is_cs = false;
      if contains({'caravan_site','camp_site'},object.tags.tourism) then
        is_cs = true;
      end
      tables.todocs:insert({
        osm_id = object.id,
        osm_type = object.type,
        is_cs = is_cs
      })

      local is_pg = false;
      if (object.tags.leisure == 'playground') then
        is_pg = true;
      end
      tables.todopg:insert({
        osm_id = object.id,
        osm_type = object.type,
        is_pg = is_pg
      })
end

-- check if object is a shelter suitable for overnight stay
-- these get their own table
function is_shelter(tags)
  if (tags.tourism == 'wilderness_hut') then
    return true
  end

  if (tags.amenity == 'shelter') then
    if contains({'basic_hut','lean_to'},tags.shelter_type) then
      if (tags.sleeping == nil) or (tags.sleeping ~= 'no') then
        return true
      end
    end
  end

  return false
end

-- Called for every node in the input. The `object` argument contains all the
-- attributes of the node like `id`, `version`, etc. as well as all tags as a
-- Lua table (`object.tags`).
function osm2pgsql.process_node(object)

    if not (has_any_of(object.tags, allowed_point_tags)) then
        return
    end

    unify_keys(object.tags)

    if (osm2pgsql.mode == 'append') then
        fill_todo_tables(object)
    end

    tables.point:insert({
        tags = object.tags,
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
        geom = object:as_point()
    })
   
    if is_shelter(object.tags) then
      tables.shelter:insert({
        tags = object.tags,
        timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
        geom = object:as_point(),
        dirty = true
      })
    else
      if (osm2pgsql.mode == 'append') then
        tables.todosh:insert({
          osm_id = object.id,
          osm_type = object.type
        })
      end
    end

end

-- Called for every way in the input. The `object` argument contains the same
-- information as with nodes and additionally a boolean `is_closed` flag and
-- the list of node IDs referenced by the way (`object.nodes`).
function osm2pgsql.process_way(object)

    if not ((has_any_of(object.tags, allowed_polygon_tags)) or has_any_of(object.tags, allowed_line_tags)) then
    	return
    end

    unify_keys(object.tags)

    if (osm2pgsql.mode == 'append') then
        fill_todo_tables(object)
    end

    -- Very simple check to decide whether a way is a polygon or not.
    -- Good enough in this case as we have only a small list of allowed tags
    if object.is_closed then
    	if (has_any_of(object.tags, allowed_polygon_tags)) then
            tables.polygon:insert({
                tags = object.tags,
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
                geom = object:as_multipolygon()
            })
        end
    
        if is_shelter(object.tags) then
          tables.shelter:insert({
            tags = object.tags,
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
            geom = object:as_multipolygon(),
            dirty = true
          })
        else
          if (osm2pgsql.mode == 'append') then
            tables.todosh:insert({
              osm_id = object.id,
              osm_type = object.type
            })
          end
        end
    else
        if (has_any_of(object.tags, allowed_line_tags)) then
            tables.line:insert({
                tags = object.tags,
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
                geom = object:as_linestring()
            })
        end
    end
end

-- Called for every relation in the input. The `object` argument contains the
-- same information as with nodes and additionally an array of members
-- (`object.members`).
function osm2pgsql.process_relation(object)

    if not (has_any_of(object.tags, allowed_polygon_tags)) and not (object.tags.type == 'site') then
        return
    end
    
    unify_keys(object.tags)
    
    if object.tags.type == 'site' then
      if contains({'caravan_site','camp_site'},object.tags.tourism) or
         contains({'caravan_site','camp_site'},object.tags.site) then
         for _,member in ipairs(object.members) do
           tables.siterel:insert({
             member_id = member.ref,
             member_type = string.upper(member.type),
             site_tags = object.tags,
             timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp)
           })
         if (osm2pgsql.mode == 'append') then
           tables.todocsr:insert({osm_id = object.id})
         end
         end
      end
    end

    -- OSM multipolygons
    if object.tags.type == 'multipolygon' then
         if (osm2pgsql.mode == 'append') then
             fill_todo_tables(object)
         end
         tables.polygon:insert({
            tags = object.tags,
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
            geom = object:as_multipolygon()
        })
        if is_shelter(object.tags) then
          tables.shelter:insert({
            tags = object.tags,
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ', object.timestamp),
            geom = object:as_multipolygon(),
            dirty = true
          })
        else
          if (osm2pgsql.mode == 'append') then
            tables.todosh:insert({
              osm_id = object.id,
              osm_type = object.type
            })
          end
        end
    end
end


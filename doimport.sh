#!/bin/bash
#
# Initial database import script for osmpoidb
#
# (c) 2022-2026 Sven Geggus <sven-osm@geggus-net>
#

set -e

case $# in
1)
  DATA_DIR=/opt/osm2pgsql/data
  DBNAME='poi'
  ;;
2)
  DATA_DIR=$2
  DBNAME='poi'
  ;;
3)
  DATA_DIR=$2
  DBNAME=$3
  ;;
*)
  echo "usage: $0 /path/to/planetfile ?data_dir? ?dbname?" >&2
  exit 1
  ;;
esac

CODE_DIR=$(dirname $(realpath "$0"))
. $CODE_DIR/call_sql.sh

cd $DATA_DIR
rm -f flatnode.dat

call_sql_file "." country_osm_grid.sql $DBNAME
call_sql_file $CODE_DIR custom_types.sql $DBNAME
osm2pgsql -x -s -F flatnode.dat -O flex -S $CODE_DIR/osmpoidb.lua --log-progress false -d $DBNAME $1

call_sql_file $CODE_DIR gen_indexes.sql $DBNAME
call_sql_file $CODE_DIR gen_poi_campsites.sql $DBNAME
call_sql_file $CODE_DIR update-poi-campsites-from-siterel.sql $DBNAME
call_sql_file $CODE_DIR update-poi-campsites-with-bugs.sql $DBNAME
call_sql "ALTER TABLE osm_todo_campsites ADD UNIQUE (osm_type,osm_id);" $DBNAME
call_sql_file $CODE_DIR gen_poi_playgrounds.sql $DBNAME
call_sql "ALTER TABLE osm_todo_playgrounds ADD UNIQUE (osm_type,osm_id);" $DBNAME
call_sql_file $CODE_DIR point-poly-trigger.sql $DBNAME
call_sql_file $CODE_DIR camp_siterel_trigger.sql $DBNAME
call_sql_file $CODE_DIR gen_poi_campsites_and_shelters.sql $DBNAME
call_sql_file $CODE_DIR update-shelters-from-nearby-amenities.sql $DBNAME


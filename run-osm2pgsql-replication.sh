#!/bin/sh

case $# in
0)
  DATA_DIR=/opt/osm2pgsql/data
  DBNAME=${DBNAME:-poi}
  ;;
1)
  DATA_DIR=$1
  ;;
*)
  echo "usage: $(basename $0) ?datadir?" >&2
  exit 1
  ;;
esac

CODE_DIR=$(dirname $(realpath "$0"))
export DBNAME
set -e

cd $CODE_DIR
# in case something went wrong in previous cycle delete old stuff
echo "DELETE FROM osm_todo_campsites; DELETE FROM osm_todo_cs_trigger;" |psql -q $DBNAME
echo "DELETE FROM osm_todo_playgrounds; DELETE FROM osm_todo_pg_trigger;" |psql -q $DBNAME
echo "DELETE FROM osm_todo_shelters;" |psql -q $DBNAME
osm2pgsql-replication update -d $DBNAME --post-processing ./post-update.sh

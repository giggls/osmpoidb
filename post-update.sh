#!/bin/bash
#
# Shell-script to be called after each database update using 
# osm2pgsql-replication

set -e

case $# in
0)
  DBNAME=${DBNAME:-poi}
  ;;
1)
  DBNAME=$1
  ;;
# this is the mode when called from osm2pgsql-replication update
# like this: post-update.sh 7355992 2026-11-02 23:01:51+00:00
# We ignore the parameters then and use the database name
# from the environment variable set by run-osm2pgsql-replication.sh
2)
  DBNAME=${DBNAME:-poi}
  ;;
*)
  echo "usage: $0 ?dbname?" >&2
  exit 1
  ;;
esac

CODE_DIR=$(dirname $(realpath "$0"))
. $CODE_DIR/call_sql.sh

call_sql_file $CODE_DIR post-update.sql $DBNAME
call_sql_file $CODE_DIR update-poi-campsites-with-bugs.sql $DBNAME
call_sql_file $CODE_DIR update-shelters-from-nearby-amenities.sql $DBNAME

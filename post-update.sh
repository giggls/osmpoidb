#!/bin/bash
#
# Shell-script to be called after each database update using 
# osm2pgsql-replication

set -e

case $# in
0)
  DBNAME='poi'
  ;;
1)
  DBNAME=$1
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

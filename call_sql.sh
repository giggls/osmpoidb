# simple time measuring wrapper functions for psql command

# args:
# $1 sql-string
# $2 db-name
# $3 psql-flags
# assume $1 and $2 are always set
function call_sql() {
  if [ -n "$3" ]; then
    psql_flags=$3
  else
    psql_flags="-q"
  fi
  echo -n "$(date +'%Y-%m-%d %H:%M:%S')  calling \"$1\"..."
  t1=$(date +%s)
  echo $1 | psql $psql_flags $2
  res=$?
  t2=$(date +%s)
  echo " done in $(expr $t2 - $t1)s."  
  return $res
}

# args:
# $1 code_dir
# $2 sql-file
# $3 db-name
# $4 psql-flags
# assume $1, $2 and $3 are always set
function call_sql_file() {
  if [ -n "$4" ]; then
    psql_flags=$4
  else
    psql_flags="-q"
  fi
  echo -n "$(date +'%Y-%m-%d %H:%M:%S')  calling file \"$2\"..."
  t1=$(date +%s)
  psql $psql_flags -f $1/$2 $3
  res=$?
  t2=$(date +%s)
  echo " done in $(expr $t2 - $t1)s."  
  return $res
}

#!/usr/bin/env bash
# Loads each folder's synthetic fixture into a throwaway MySQL database and diffs every query against its expected output.
# Usage: ./test.sh            (MYSQL="mysql -h 127.0.0.1 -u root -proot" ./test.sh to point elsewhere)
set -euo pipefail
cd "$(dirname "$0")"
MYSQL=${MYSQL:-"mysql -u root"}
fail=0
for dir in */; do
  dir=${dir%/}; [ -f "$dir/test/fixture.sql" ] || continue
  db="waq_test_${dir//-/_}"
  $MYSQL -e "DROP DATABASE IF EXISTS $db; CREATE DATABASE $db;"
  $MYSQL "$db" < "$dir/test/fixture.sql"
  for q in "$dir"/[0-9]*.sql; do
    n=$(basename "$q" | cut -d- -f1)
    if diff -u "$dir/test/expected-$n.tsv" <($MYSQL -B "$db" < "$q"); then echo "ok   $q"; else echo "FAIL $q"; fail=1; fi
  done
  $MYSQL -e "DROP DATABASE $db;"
done
exit $fail

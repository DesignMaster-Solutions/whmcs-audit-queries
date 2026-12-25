#!/usr/bin/env bash
# Loads each folder's synthetic fixture into a throwaway MySQL database and diffs every query against its expected output.
# Usage: ./test.sh [folder]   (MYSQL="mysql -h 127.0.0.1 -u root -proot" ./test.sh to point elsewhere)
set -euo pipefail
cd "$(dirname "$0")"
export MYSQL=${MYSQL:-"mysql -u root"}
fail=0
# A query that only lists rows under another setting gets test/before-N.sql, undone when the session closes.
before() { if [ -f "$dir/test/before-$1.sql" ]; then echo "START TRANSACTION;"; cat "$dir/test/before-$1.sql"; fi; }
test_folder() {
  dir=${1%/}
  db="waq_test_${dir//-/_}"
  $MYSQL -e "DROP DATABASE IF EXISTS $db; CREATE DATABASE $db;"
  $MYSQL "$db" < "$dir/test/fixture.sql"
  counts=$(./build-start-here.sh "$dir"/[0-9]*.sql | $MYSQL -B -N "$db")
  for q in "$dir"/[0-9]*.sql; do
    n=$(basename "$q" | cut -d- -f1)
    # Queries that look back from today keep their expected rows as SQL, so the dates move with the clock.
    if [ -f "$dir/test/expected-$n.sql" ]; then exp=$($MYSQL -B "$db" < "$dir/test/expected-$n.sql")
    else exp=$(cat "$dir/test/expected-$n.tsv"); fi
    if diff -u <(printf '%s\n' "$exp") <({ before "$n"; cat "$q"; } | $MYSQL -B "$db"); then echo "ok   $q"; else echo "FAIL $q"; fail=1; fi
    # start-here.sql must report as many rows as the query itself returns (header line excluded).
    case $q in fake-signups/4-*|before-merging-clients/[12]-*|tax-not-charged/1-*|free-domain-renewals/[23]-*|mrr-and-churn/[12]-*|year-end-accounting/[1-4]-*) continue ;; esac
    [ ! -f "$dir/test/before-$n.sql" ] || counts+=$'\n'$({ before "$n"; ./build-start-here.sh "$q"; } | $MYSQL -B -N "$db")
    rows=$(($(printf '%s\n' "$exp" | wc -l) - 1))
    if ! grep -qxF "$rows"$'\t'"$q" <<< "$counts"; then echo "FAIL start-here.sql: $q should count $rows"; fail=1; fi
  done
  # Queries that read one settings row need a second state to prove they stay quiet on a healthy install.
  if [ -f "$dir/test/healthy.sql" ]; then
    $MYSQL "$db" < "$dir/test/healthy.sql"
    for q in "$dir"/[0-9]*.sql; do
      if [ -z "$($MYSQL -B "$db" < "$q")" ]; then echo "ok   $q (healthy)"; else echo "FAIL $q lists rows on a healthy install"; fail=1; fi
    done
  fi
  $MYSQL -e "DROP DATABASE $db;"
}
if [ $# -gt 0 ]; then test_folder "$1"; exit $fail; fi
# Each folder has its own database, so six run at a time; each one prints its lines together.
for f in */test/fixture.sql; do echo "${f%%/*}"; done |
  xargs -P 6 -n 1 bash -c 'out=$(./test.sh "$1" 2>&1); rc=$?; printf "%s\n" "$out"; [ $rc -eq 0 ] || { echo "FAIL $1"; exit 1; }' _ || fail=1
if ./build-start-here.sh | diff -u start-here.sql -; then echo "ok   start-here.sql"; else echo "FAIL start-here.sql is out of date: ./build-start-here.sh > start-here.sql"; fail=1; fi
# Issue forms: valid YAML with the keys GitHub needs, and every form the README links to exists.
for f in .github/ISSUE_TEMPLATE/*.yml; do
  [ "$(basename "$f")" = config.yml ] && continue
  if ruby -ryaml -e 'y = YAML.load_file(ARGV[0]); abort unless y["name"] && y["description"] && y["body"].is_a?(Array) && y["body"].all? { |e| e["type"] && e["attributes"] }' "$f"; then echo "ok   $f"; else echo "FAIL $f is not a valid issue form"; fail=1; fi
done
for t in $(grep -o 'template=[a-z0-9-]*\.yml' README.md | cut -d= -f2); do
  if [ -f ".github/ISSUE_TEMPLATE/$t" ]; then echo "ok   README links $t"; else echo "FAIL README links missing form $t"; fail=1; fi
done
exit $fail

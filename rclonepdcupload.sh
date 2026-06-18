#!/bin/sh

# set -x
if [ "$1" = "-n" ]; then
  CMD="echo"
  shift
fi
PROG=`basename "$0"`
if [ "$1" = "" -o "$2" = "" ]; then
  echo "Usage: $PROG [-n] (pdc|dcc) <source-dir> [ <dest-dir> ]"
  exit 1
fi
if [ "$1" == "pdc" ]; then
  BASE="pdc-s3:pdc-cdap"
elif [ "$1" == "dcc" ]; then
  BASE="pdc-s3:dcctopdc/CDAP"
else
  echo "Bad s3 target \"$1\"." 1>&2
  exit 1
fi
DIR1="$2"
DIR2="$3"
DIR4="$DIR2/$DIR1"
if [ "$DIR1" = "." ]; then
  DIR4="$DIR2"
fi
if [ "$DIR2" = "" ]; then
  DIR4="$DIR1"
fi
for DIR3 in mzML mzIdentML PSM.tsv; do
  if [ -d "$DIR1/$DIR3" ]; then
    if [ `find "$DIR1/$DIR3" -name "*.cksum" | wc -l` -gt 0 ]; then
      echo ">>Copying $DIR1/$DIR3 $DIR4/$DIR3"
      $CMD rclone copy -v --progress "$DIR1/$DIR3" "$BASE/$DIR4/$DIR3"
    fi
  fi
done
if [ -d "$DIR1/SummaryReports/forportal" ]; then
  echo ">>Copying $DIR1/SummaryReports/forportal to $DIR4/SummaryReports"
  $CMD rclone copy -v --progress "$DIR1/SummaryReports/forportal" "$BASE/$DIR4/SummaryReports"
fi
for FN in "$DIR1"/SummaryReports/*.versions.log "$DIR1"/SummaryReports/*.peptide.tmt[0-9][0-9].tsv; do 
  if [ -f "$FN" ]; then
    FN1=`basename "$FN"`
    echo ">>Copying $FN to $DIR4/$FN1"
    $CMD rclone copyto -v --progress "$FN" "$BASE/$DIR4/$FN1"
  fi
done


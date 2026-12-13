#!/bin/awk -f
BEGIN { FS=" " }
{
gsub(/^file:/, "", $1)
    if ($1 != "" && !seen[$1]++) { print $1 }
}

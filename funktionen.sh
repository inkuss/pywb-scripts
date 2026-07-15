#!/bin/bash
# Autor: I. Kuss, hbz
# eine Funktionssammlung für bash-Skipte
# Anlagedatum: 15.07.2026

function update_collection {
  # Aktualisiert alle neu hinzugekommenen oder kürzlich geänderten Webarchivdateien eines Verzeichnisses (z.B. wpull-data/) in einem pywb-Archiv (u.a. pywb-Index)
  local dataverz=$1;
  local suchmuster=$2;
  local archivename=$3
  local archive=$4;
  # Schleife über alle im Datenverzeichnis angelegten WARC-Dateien
  cd $dataverz
  for warcfile in $suchmuster ; do
    # echo "warcfile=$dataverz/$warcfile" >> $logfile
    if [ "$warcfile" = "$suchmuster" ]; then
      # echo "Sammlung $archivename, Verzeichnis $dataverz: keine WARC-Datei gefunden."
      break
    fi
    warcbase=`basename $warcfile`
    # Gibt es schon eine gleichnamige Datei oder einen gleichnamigen symbolischen Link im Archiv ?
    if [ -f $archive/$warcbase ]; then
      # echo "Archivfile existiert" >> $logfile
      # Wenn es kein symbolischer Link ist, ist es eine echte Datei.
      # In diesem Falle ist noch ein Indexierungsjob bei der Arbeit und es darf kein weiterer angestoßen werden.
      if [ ! -h $archive/$warcbase ]; then
        continue
      fi
      # Ist das Archivfile neuer ?
      if test `find $archive/$warcbase -prune -newer $dataverz/$warcfile`; then
        # echo "Archivfile ist neuer. Nichts zu tun." >> $logfile
        continue
      fi
      echo "Archivfile ist älter" >> $logfile
      # Archivfile (symbolischer Link) löschen
      rm $archive/$warcbase
    fi
    # Archivfile exsitiert noch nicht oder ist älter
    echo "Archivdatei=$dataverz/$warcfile" >> $logfile
    echo "Archivdatei wird hinzugefügt." >> $logfile
    if [[ "$warcbase" =~ ^(.*)\.wacz$ ]]; then
      echo "wacz-Datei gefunden. Wird ausgepackt." >> $logfile
      warcpath=${warcfile%/*}
      cd $dataverz/$warcpath
      unzip $warcbase 2>&1 >> $logfile
      rm $warcbase
      mv archive/*-screenshots-*.warc.gz archive/screenshots.warc.gz.bak
      mv archive/*-text-*.warc.gz archive/text.warc.gz.bak
      cd $dataverz
    else
      /opt/pywb/bin/ks.add_warc.sh $archivename $dataverz/$warcfile >> $logfile
    fi
  done
}

function rename_large_index {
  local coll=$1;
  collection=$collections/$coll
  cd $collection/indexes
  size=0
  if [ -f "index.cdxj" ]; then
    for word in `du -b index.cdxj`; do size=$word; break; done
  fi
  if [ $size -gt $happengroesse ]; then
    echo "Größe des aktuellen Index ($size Byte) überschreitet Portionsgröße ($happengroesse Byte)." >> $logfile
    # Ermittle nächste Happennummer
    last_indexname="index00.cdxj"
    if [ -f "index01.cdxj" ]; then
     for word in `ls index??.cdxj | sort -r`; do last_indexname=$word; break; done
    fi
    echo "Last Indexname: $last_indexname" >> $logfile
    last_index_nr=0
    if [[ "$last_indexname" =~ index(..).cdxj ]]; then
      last_index_nr=${BASH_REMATCH[1]}  	
    fi
    echo "Last index no: $last_index_nr"  >> $logfile
    next_happen_nummer=`echo "$last_index_nr + 1" | bc`
    echo "Next index no: $next_happen_nummer"  >> $logfile
    # Aktuellen Index umbenennen nach printf("index%02d.cdxj", $next_happen_nummer)
    printf -v newIndexName 'index%02d.cdxj' $next_happen_nummer
    mv index.cdxj $newIndexName
    echo "Aktuellen Index index.cdxj umbenannt nach $newIndexName" >> $logfile
  fi
}


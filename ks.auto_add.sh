#!/bin/bash
# ***************************************************************************
# Automatisches Indexieren neuer Webschnitte in PyWB
# Autor: Ingolf Kuss
# Änderungshistorie:
# +------------------+------------+-----------------------------------------+
# | Autor            | Datum      | Beschreibung                            |
# +------------------+------------+-----------------------------------------+
# | Ingolf Kuss      | 16.09.2019 | Neuanlage                               |
# | Ingolf Kuss      | 16.01.2020 | vervollständigt                         |
# | Ingolf Kuss      | 22.05.2020 | Anpassungen für wayback-test im Betrieb mit edoweb-test
# | Ingolf Kuss      | 26.04.2022 | Maximale Häppchengröße für den aktuellen Index index.cdxj eingeführt.
# |                  |            | Bei Überschreiten der max. Größe wird ein neuen Index angefangen.
# +------------------+------------+-----------------------------------------+
# ***************************************************************************
# Aktualisiert index.cdxj. Maximale Indexgröße 10 GB (Größe anpassbar in der Shell-Variable 'happengroesse').
# Die einzelnen Teilindexe werden index01.cdxj, index02.cdxj, ... genannt; der letzte (< 10 GB) index.cdxj

scriptdir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd $scriptdir
source variables.conf

#data_basedir=/data/edoweb-test
#data_basedir=/data2
#data_basedir=/data
data_basedir=/opt/toscience
happengroesse=10000000000 # Dateigröße in Byte
#happengroesse=2000000000 # Dateigröße in Byte
#happengroesse=1000000000 # Dateigröße in Byte
pywb_basedir=/opt/pywb
collections=$pywb_basedir/collections
archive_lesesaal=$collections/$collection_restricted/archive
archive_weltweit=$collections/$collection_public/archive
logfile=$pywb_basedir/logs/ks.auto_add.log
echo "" >> $logfile
echo "********************************************************************************" >> $logfile
echo `date`
echo `date` >> $logfile
echo "START Auto adding new web harvests"
echo "START Auto adding new web harvests" >> $logfile
echo "Max. Indexgröße = $happengroesse Bytes" >> $logfile
echo "********************************************************************************" >> $logfile
actdir=$PWD

source funktionen.sh

# ************************
# Beginn Hauptverarbeitung
# ************************
# I. Lesesaal-Sammlung
# I.1. Ggfs. Umbenennung des aktuellen Index, falls dieser schon zu groß ist
#      Es wird dann automatisch ein neuer Index index.cdxj begonnen.
rename_large_index $collection_restricted

# I.2 Neuindexierung der neu hinzu gekommenen WARC-Archive in der Lesesaal-Sammlung
# i. wpull-data
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new wpull harvests" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/wpull-data "*:*/20*/*.warc.gz" $collection_restricted $archive_lesesaal

# ii. heritrix-data
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new heritrix harvests" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/heritrix-data "*:*/20*/warcs/*.warc.gz" $collection_restricted $archive_lesesaal

# iii. browsertrix-data
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new browsertrix harvests in restricted access collection" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/btrix-data "*:*/20*/*.wacz" $collection_restricted $archive_lesesaal
update_collection $data_basedir/btrix-data "*:*/20*/archive/*.warc.gz" $collection_restricted $archive_lesesaal

# iv. cdn-data
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new cdn harvests in restricted access collection" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/cdn-data "*:*/20*/*-cdn.warc.gz" $collection_restricted $archive_lesesaal

# II. Weltweit-Sammlung
# II.1. Ggfs. Umbenennung des aktuellen Index, falls dieser schon zu groß ist
#       Es wird dann automatisch ein neuer Index index.cdxj begonnen.
rename_large_index $collection_public

# II.2 Neuindexierung der neu hinzu gekommenen WARC-Archive in der Weltweit-Sammlung
# i. cdn-data
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new cdn harvests in public collection" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/cdn-data "*:*/20*/*-cdn.warc.gz" $collection_public $archive_weltweit

# ii. public-data
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new public harvests (soft links)" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/public-data "*:*/20*/*.warc.gz" $collection_public $archive_weltweit
update_collection $data_basedir/public-data "*:*/20*/warcs/*.warc.gz" $collection_public $archive_weltweit
update_collection $data_basedir/public-data "*:*/20*/*.wacz" $collection_public $archive_weltweit
update_collection $data_basedir/public-data "*:*/20*/archive/*.warc.gz" $collection_public $archive_weltweit

echo "********************************************************************************" >> $logfile
echo `date`
echo `date` >> $logfile
echo "ENDE Auto adding new web harvests"
echo "ENDE Auto adding new web harvests" >> $logfile
echo "********************************************************************************" >> $logfile
cd $actdir
exit 0

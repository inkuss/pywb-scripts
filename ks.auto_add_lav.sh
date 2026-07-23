#!/bin/bash
# ***************************************************************************
# Automatisches Indexieren neuer Webschnitte in der Sammlung LAV 
# Autor: Ingolf Kuss
# Änderungshistorie:
# +------------------+------------+-----------------------------------------+
# | Autor            | Datum      | Beschreibung                            |
# +------------------+------------+-----------------------------------------+
# | Ingolf Kuss      | 15.07.2026 | Neuanlage                               |
# +------------------+------------+-----------------------------------------+
# ***************************************************************************
# Aktualisiert index.cdxj. Maximale Indexgröße 10 GB (Größe anpassbar in der Shell-Variable 'happengroesse').
# Die einzelnen Teilindexe werden index01.cdxj, index02.cdxj, ... genannt; der letzte (< 10 GB) index.cdxj

scriptdir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd $scriptdir
source variables.conf

data_basedir=/opt/toscience
happengroesse=10000000000 # Dateigröße in Byte
pywb_basedir=/opt/pywb
collections=$pywb_basedir/collections
archive_lav=$collections/$collection_lav/archive
logfile=$pywb_basedir/logs/ks.auto_add_lav.log
echo "" >> $logfile
echo "********************************************************************************" >> $logfile
echo `date`
echo `date` >> $logfile
echo "START Auto adding new LAV web archives"
echo "START Auto adding new LAV web archives" >> $logfile
echo "Max. Indexgröße = $happengroesse Bytes" >> $logfile
echo "********************************************************************************" >> $logfile
actdir=$PWD

source funktionen.sh

# ************************
# Beginn Hauptverarbeitung
# ************************
# Sammlung LAV
# 1. Ggfs. Umbenennung des aktuellen Index, falls dieser schon zu groß ist
#    Es wird dann automatisch ein neuer Index index.cdxj begonnen.
rename_large_index $collection_lav

# 2 Indexierung der neu hinzu gekommenen WARC-Archive in dieser Sammlung
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
echo "START auto-indexing new LAV arvhives" >> $logfile
echo "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" >> $logfile
update_collection $data_basedir/lav-data "*:*/20*/*.warc.gz" $collection_lav $archive_lav

echo "********************************************************************************" >> $logfile
echo `date`
echo `date` >> $logfile
echo "ENDE Auto adding new LAV archives"
echo "ENDE Auto adding new LAV archives" >> $logfile
echo "********************************************************************************" >> $logfile
cd $actdir
exit 0

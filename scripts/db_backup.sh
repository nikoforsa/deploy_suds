#!/bin/bash

# description: script backup db PostgresQL
# nikolai kuzmich <nikoknv@gmail.com>

# Для работы скрипта необходимо
# серверная часть nfs - backup server-a переменная $backupServer
# 1. необходимо наличие установленого rsync nfs-kernel-server nfs-common пакетов: 
# sudo apt install nfs-kernel-server nfs-common rsync
# 2. Папка куда будут складыватся бэкапы 
# mkdir -p /mnt/data/backup.postgres/
# 3. added in /etc/exports
# переменная $nfsShare
# echo "/mnt/data/backup.postgres/  *(rw,no_root_squash,sync,no_subtree_check)" >> /etc/exports
# 5. применить настройки 
# exportfs -ra
# посмотреть список: exportfs
# просмотреть с удаленной машины доступность:
# showmount -e IPADDRESNFSSERVER
# 6. проверка на клиенте возможности монтирования ресурса
# mount -t nfs IPADDRESNFSSERVER:/mnt/data/backup.postgres/ /mnt/


# для запуска под кроном 
# 00 1 * * *   /home/db/db-backup.sh 

# структура папок
#root@stf-srv:/mnt/data# tree ./backup.postgres/
#./backup.postgres/
#└── st-cc-node1
#    ├── pg_basebackup
#    │   ├── 202511180336
#    │   │   ├── base.tar
#    │   │   └── pg_wal.tar
#    │   ├── 202511180339
#    │   │   ├── base.tar
#    │   │   └── pg_wal.tar
#    │   └── 202511180354
#    │       ├── base.tar
#    │       └── pg_wal.tar
#    └── plain
#        ├── postgres
#        │   ├── postgres_202511040307_pg_backup.sql.gz
#        │   ├── postgres_202511180346_pg_backup.sql.gz
#        │   └── postgres_202511180410_pg_backup.sql.gz
#        ├── siport
#        │   ├── siport_202511030250_pg_backup.sql.gz
#        │   ├── siport_202511040310_pg_backup.sql.gz
#        │   └── siport_202511040313_pg_backup.sql.gz
#        ├── siportso
#        │   ├── siportso_202511040307_pg_backup.sql.gz
#        │   ├── siportso_202511040310_pg_backup.sql.gz
#        │   └── siportso_202511040313_pg_backup.sql.gz
#        └── stf_database
#            ├── stf_database_202511040310_pg_backup.sql.gz
#            ├── stf_database_202511180346_pg_backup.sql.gz
#            └── stf_database_202511180410_pg_backup.sql.gz


# Секция исполнения скрипта
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/bin
export PATH

# debug options if you need uncomment
# set -ex
# set -o errexit
# set -o nounset
# set -o pipefail
# set -o xtrace # Uncomment this line for debugging purposes
debug=false

fullcurHost=`hostname`
shortcurHost=`hostname -s`

#10.1.1.1:/db_backup/   30T   15T   15T  49% /media/backup
OPT_NFS=" -o bg,retry=0,retrans=0 "
#$NFSSHARE $LOCALDATAMOUNT 
# nfs server for backup
backupServer="10.191.45.20"
# folder on nfs server
nfsShare="/mnt/data/backup.postgres/"
NFSSHARE="${backupServer}:${nfsShare}"
# local folder for mount nfs type
backUpDir="/media/backup"
LOCALDATAMOUNT=$backUpDir

FINAL_BACKUP_DIR="$backUpDir/$shortcurHost/"

# holder file for backup check folder
BACKUPDSC="dbbackup"

# Mail setup
# - log   : send only log file
# - files : send log file and sql files as attachments (see docs)
# - stdout : will simply output the log to the screen if run manually.
# - docker : backup docker container db
MAILCONTENT="stdout"

# docker - container
# local - local DB data
# Важно для бэкапов локальной БД(local) необходимо создать пользователя($POSTGRES_USER)/пароль($POSTGRES_PASSWORD) в базе с возможностью делать бэкапы
# и в файле pg_hba.conf разрешить доступ ему к БД
DB_TYPE="docker"

# local - local folder data -> $backUpDir
# nfs - nfsshare mount 
# !!!В случае отсутствия доступа к серверу бэкапы скопируются в локальную папку $LOCALDATAMOUNT
SAVE_TYPE="nfs"

# Переменные какой тип бэкапа делать 
# plain скриптовые файлы
ENABLE_PLAIN_BACKUPS=yes
# бэкап всего инстанса сервера postgres
FULL_BACKUP_CLUSTER=yes

#cat header.txt
mailTo="support-linux@sitronics.com"
mailFrom="$shortcurHost@sitronics.com"

# ротатор файлов удаляет файлы превышающие LimitTime для plain бэкапа 
LimitTime="30"

FIND="$(which find)"
MKDIR="$(which mkdir)"
MOUNT="$(which mount)"
RM="$(which rm)"
RSYNC="$(which rsync)"
MV="$(which mv)"

DBHOST=localhost
DBNAMES=""
#MDBNAMES="template1 $DBNAMES"
# имя контейнера БД
DBNAME_CONTAINER="database"
# список баз для бэкапа разделитель(,) если пусто бэкапит все БД
DBNAME=""
# Пользователь из под которого делаются бэкапы локальной и контейнерной БД если его нет создать 
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres

PGDATA="/var/lib/postgresql/11/main/data"

# type backup pg_dump
#-F <format> or --format=<format>: Specifies the file format for the export. Common values include:
# p or plain: For an SQL-like plain text script (default option).
# c or custom: For a custom format.
# Порт БД по умолчанию 5432 если требуется  можно указать иной -p 5433
# -Fp -p 5433
OPT="-Fp"
# порт БД если отличается от стандартного 
DBPORT="-p 5432"

# Переменная нужно ли сжатие файлов gzip по умолчанию , пусто не сжимаются COMP=""
COMP=gzip
BACKUPFILES=""
SUFFIX=""

DCURRENT=$(date +"%Y%m%d%H%M")
FILE_SUFFIX=_pg_backup.sql
DbFile=${DCURRENT}${FILE_SUFFIX}

# переменная включающая ротацию , работает только совсестно с опцией ENABLE_PLAIN_BACKUPS=yes
BROTATE=yes

OUTPUT_FILE=${backUpDir}/${DbFile}

RESULT=""

LOGFILE=/tmp/$DBHOST-`date +%N`.log

FINAL_BACKUP_DIR="$backUpDir/$shortcurHost/"
# set directory for plain or pg_basebackup
set_output_directory() {
    if [ $1 = "plain" ]
    then
	    FINAL_BACKUP_DIR="$backUpDir/$shortcurHost/plain/"
    elif [ $1 = "full" ]
    then
	    FINAL_BACKUP_DIR="$backUpDir/$shortcurHost/pg_basebackup/"
    fi
}

# set list database all or selected...
set_list_db() {
    if [ ! -z $DBNAME ]
    then
        DBNAMES="and datname in ('$DBNAME')"
    else 
	    DBNAMES=""
    fi
}

# Database dump function
dbdump () {
#PGPASSFILE=~/.pgpass
echo "PGPASSWORD=${POSTGRES_PASSWORD} --username=${POSTGRES_USER} -h $DBHOST $OPT $DBPORT -d $1 > $2"
$(PGPASSWORD=${POSTGRES_PASSWORD} pg_dump --username=${POSTGRES_USER} -h $DBHOST $OPT $DBPORT -d $1 > $2)
#return 0
}

# container list all database dump function
dblist_container () {
	DBNAMES=$(docker exec -ti ${DBNAME_CONTAINER} /bin/bash -c "/usr/bin/psql -U ${POSTGRES_USER} -At -c \"$FULL_BACKUP_QUERY\" postgres" | tr -s '\r\n' ' ')
return 0
}

# container database dump function
dbdump_container () {
    echo "docker exec -ti ${DBNAME_CONTAINER} pg_dump ${OPT} -U ${POSTGRES_USER} $1 > $2"
    # plain 
    docker exec -ti ${DBNAME_CONTAINER} /bin/bash -c "/usr/bin/pg_dump ${OPT} -U ${POSTGRES_USER} $1" > $2
return 0
}

# Database dump function
dbdumpglobal () {
#PGPASSFILE=~/.pgpass
    # echo "PGPASSWORD=${POSTGRES_PASSWORD} pg_dump --username=$USER -h $DBHOST $OPT -d $1 > $2"
    pg_dumpall --globals-only --username=$POSTGRES_USER -h $DBHOST $OPT > $1
#return 0
}

# full backup cluster
db_basebackup () {
    echo "PGPASSWORD=${POSTGRES_PASSWORD} /usr/bin/pg_basebackup -Ft -P -h $DBHOST ${DBPORT} -U ${POSTGRES_USER} -D $1"
    $(PGPASSWORD=${POSTGRES_PASSWORD} pg_basebackup -Ft -P -h $DBHOST ${DBPORT} -U ${POSTGRES_USER} -D $1)
#return 0
}

# full backup cluster container type
db_basebackup_container () {
    echo "docker exec -ti ${DBNAME_CONTAINER} /bin/bash -c /usr/bin/pg_basebackup -Ft -P -U ${POSTGRES_USER} -D $1"
    docker exec -ti ${DBNAME_CONTAINER} /bin/bash -c "/usr/bin/pg_basebackup -Ft -P -U ${POSTGRES_USER} -D $1"
return 0
}

# copy files from container to storage 
dbdump_container_cp () {
    echo "docker cp ${DBNAME_CONTAINER}:$2 $3"
    if [ ! -e $3 ]
    then
        mkdir -p $3
    fi
    docker cp "${DBNAME_CONTAINER}:$2" $3
return 0
}

# docker container clear tmp
clear_tmp_container () {
    echo "docker exec -ti ${DBNAME_CONTAINER} /bin/bash -c rm -rf /tmp/*"
    docker exec -ti ${DBNAME_CONTAINER} /bin/bash -c "rm -rf /tmp/*"
return 0
}

backup_func (){
    TMP_BACKUP_DIR="/tmp"
	if [ $ENABLE_PLAIN_BACKUPS = "yes" ]
    then
	    echo "ENABLE_PLAIN_BACKUPS $ENABLE_PLAIN_BACKUPS backup $DBHOST"
        # Путь для директории бэкапов
        set_output_directory plain
        # получить список БД
        set_list_db
        FULL_BACKUP_QUERY="select datname from pg_database where not datistemplate $DBNAMES order by datname;"
    	for DATABASE in `psql -h "$DBHOST" $DBPORT -U "postgres" password=${POSTGRES_PASSWORD} -At -c "$FULL_BACKUP_QUERY" `
   	    do
            echo -e "Begin backup of Database $DATABASE"
    	    echo -e "----------------------------------------------------------------------\n"
            FINAL_BACKUP_DIR=${FINAL_BACKUP_DIR}${DATABASE}
            FINAL_BACKUP_FILE=${DATABASE}_${DbFile}

            if [ ! -e "$FINAL_BACKUP_DIR" ]
            then
                mkdir -p $FINAL_BACKUP_DIR
            fi
            # дамп
            dbdump "$DATABASE" "$FINAL_BACKUP_DIR/$FINAL_BACKUP_FILE"
            # сжатие
            compression "$FINAL_BACKUP_DIR/$FINAL_BACKUP_FILE"
	        echo -e "End of backup Database $DATABASE"
    	    echo -e "----------------------------------------------------------------------\n"
    	done
	fi
}

backup_func_container (){
    TMP_BACKUP_DIR="/tmp"
    if [ $ENABLE_PLAIN_BACKUPS = "yes" ]
    then
        echo "ENABLE_PLAIN_BACKUPS $ENABLE_PLAIN_BACKUPS backup"
        # Путь для директории бэкапов
	    set_output_directory plain
        # получить список БД
	    set_list_db
        FULL_BACKUP_QUERY="select datname from pg_database where not datistemplate $DBNAMES order by datname;"
	    dblist_container
        for DATABASE in $DBNAMES
        do
            echo -e "Begin backup of Database $DATABASE"
    	    echo -e "----------------------------------------------------------------------\n"
            TMP_FINAL_BACKUP_DIR=${FINAL_BACKUP_DIR}${DATABASE}
            FINAL_BACKUP_FILE=${DATABASE}_${DbFile}

            if [ ! -e "$TMP_FINAL_BACKUP_DIR" ]
            then
                mkdir -p $TMP_FINAL_BACKUP_DIR
            fi
		    echo "dbdump_container $DATABASE $TMP_BACKUP_DIR/$FINAL_BACKUP_FILE $TMP_FINAL_BACKUP_DIR"
            # дамп
        	dbdump_container "$DATABASE" "$TMP_BACKUP_DIR/$FINAL_BACKUP_FILE"
            # сжатие
            compression "$TMP_BACKUP_DIR/$FINAL_BACKUP_FILE"
    		echo "move: $MV $TMP_BACKUP_DIR/$FINAL_BACKUP_FILE${SUFFIX} ${TMP_FINAL_BACKUP_DIR}"
    	    $MV $TMP_BACKUP_DIR/$FINAL_BACKUP_FILE${SUFFIX} ${TMP_FINAL_BACKUP_DIR}
	        echo -e "End of backup Database $DATABASE"
    	    echo -e "----------------------------------------------------------------------\n"
        done
    fi
}

function mount_nfs_storage () {
    echo "Попытка монтирования NFS-ресурса: $NFSSHARE to $1"
    $MOUNT -t nfs -o retry=0,retrans=0 $NFSSHARE $1 2>/dev/null && echo "NFS-ресурс $NFSSHARE успешно смонтирован в $1" || { echo "WARNING! Ошибка монтирования NFS-ресурса. Команда проверки showmount -e $2"; RESULT=false; }
}

function mount_nfs () {
    if ( ! $debug )
    then
        # Create required directories
        if [ ! -e "$LOCALDATAMOUNT" ]
        then
            $MKDIR -p $LOCALDATAMOUNT
        fi
        local NFSS=$(echo $NFSSHARE | awk -F: '{print $1}')
        echo "Проверка доступности сервера: $NFSS"
        if ping -c 4 $NFSS > /dev/null 2>&1; then
            echo "Сервер $NFSS доступен."
            mount_nfs_storage $LOCALDATAMOUNT $NFSS
            if [ "$RESULT" != "false" ]
            then
                check_backup_storage $LOCALDATAMOUNT $NFSS
            fi
        else
            echo "Сервер $NFSS недоступен."
            return
        fi
    else
        echo "Mount share $MOUNT -t nfs $NFSSHARE $LOCALDATAMOUNT"
    fi
}

function check_backup_storage () {
    echo "Попытка проверки метаданных NFS-ресурса: $NFSSHARE"
        if [ $(grep "^$BACKUPDSC$" $1/.backupholder > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then
            echo "WARNING! Не найдены метаданные backupholder ${BACKUPDSC} сторадж для хранения бэкапов."
            umount_nfs
	    echo "Сохранение бэкапов на локальном хранилище -> $LOCALDATAMOUNT"
            return
        else
            echo "Сторадж $NFSSHARE для хранения бэкапов доступен. Метаданные .backupholder ${BACKUPDSC} найдены."
        fi
    return
}

function umount_nfs () {
    if ( ! $debug )
    then
        umount -f $LOCALDATAMOUNT
        echo "Umount share... $NFSSHARE $LOCALDATAMOUNT"
        
    else
        echo "Umount share... $NFSSHARE $LOCALDATAMOUNT"
    fi
}

# Compression function
compression () {
    if [ "$COMP" = "gzip" ]; then
        gzip -f "$1"
        echo
        echo Compression information for "$1"
        gzip -l "$1.gz"
        SUFFIX=".gz"
    elif [ "$COMP" = "bzip2" ]; then
        echo Compression information for "$1.bz2"
        bzip2 -f -v $1 2>&1
        SUFFIX=".bz2"
    else
        echo "No compression option set, check advanced settings"
    #    SUFFIX=".sql"
    fi
return 0
}

# rotate function
rotate_func () {
    if [ $1 = "plain" ]
    then
        echo "----------------------------------------------------------------------"
    	echo "Rotate start $(date) ENABLE_PLAIN_BACKUPS = $ENABLE_PLAIN_BACKUPS"
	    local num=$($FIND ${FINAL_BACKUP_DIR} -type f -name "*${SUFFIX}" -mtime +$LimitTime | wc -l )
        echo "Rotating Backup...Found old backups in ${FINAL_BACKUP_DIR}:" $num
	    echo "$FIND ${FINAL_BACKUP_DIR} -type f -name \"*${SUFFIX}\" -mtime +$LimitTime | wc -l"
        if [[ $num -ne 0 ]]; then
            echo -e "\nDelete backups greater than $LimitTime days old"
            $FIND ${FINAL_BACKUP_DIR} -type f -name "*${SUFFIX}" -mtime +$LimitTime -print -delete
        else
            echo -e "\nNo files to delete"
        fi
	echo "Rotate end $(date)"
	echo "----------------------------------------------------------------------"
    fi
    if [ $1 = "full" ]
    then
        echo "----------------------------------------------------------------------"
    	echo "Rotate start $(date) FULL_BACKUP_CLUSTER = $FULL_BACKUP_CLUSTER"
#	local num=$($FIND ${FINAL_BACKUP_DIR} -type d -name "*${SUFFIX}" -mtime +$LimitTime | wc -l )
#        echo "Rotating Backup...Found old backups in ${FINAL_BACKUP_DIR}:" $num
#	echo "$FIND ${FINAL_BACKUP_DIR} -type f -name \"*${SUFFIX}\" -mtime +$LimitTime | wc -l"
#        if [[ $num -ne 0 ]]; then
#            echo -e "\nDelete backups greater than $LimitTime days old"
#            find ${FINAL_BACKUP_DIR} -type f -name "*${SUFFIX}" -mtime +$LimitTime -print -delete
#        else
#            echo -e "\nNo files to delete"
#        fi

#        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime $LimitTime -exec $ECHO {} \; -print > /var/log/list_deleted_files.log 
        echo "Бэкапы не старше $LimitTime дней"
        $FIND ${FINAL_BACKUP_DIR} -maxdepth 1 -type d -mtime -$LimitTime -print 
        echo "Бэкапы старше $LimitTime дней - на удаление"
        $FIND ${FINAL_BACKUP_DIR} -maxdepth 1 -type d -mtime $LimitTime -print | tee /var/log/db_list_deleted_files.log 
        #$FIND ${FINAL_BACKUP_DIR} -maxdepth 1 -type d -mtime $LimitTime -exec $ECHO {} \

        default="N"
        read -p "Вы уверены в том, что желаете Удалить бэкапы старше $LimitTime дней (y/n)?  [default=$default] " answer
        : ${answer:=$default}
        case "$answer" in
            [yY])
                echo "remove old backup from ${FINAL_BACKUP_DIR} $FIND ${FINAL_BACKUP_DIR} -maxdepth 1 -type d -mtime $LimitTime -exec $ECHO {} \;"
#-print -delete
#            $FIND ${FINAL_BACKUP_DIR} -maxdepth 1 -type d -mtime $LimitTime -exec $RM -rfv {} \;
            ;;
    	    *)
        	echo "Отмена";;
        esac
	echo "Rotate end $(date)"
	echo "----------------------------------------------------------------------"
    fi
}

# Run command before we begin
if [ "$PREBACKUP" ]
    then
    echo ======================================================================
    echo "Prebackup command output."
    echo
    eval $PREBACKUP
    echo
    echo ======================================================================
    echo
fi

main (){
    echo
    echo -e "Performing full backups $DB_TYPE"
    echo -e "======================================================================"
    echo -e "Backup Start Time $(date)\n"
    echo -e "----------------------------------------------------------------------\n"
    mount_nfs

    if [ "${DB_TYPE}" = "local" ]; then
        backup_func
        if [ $FULL_BACKUP_CLUSTER = "yes" ]
        then
            set_output_directory full
            FINAL_STORAGE_BACKUP_DIR=${FINAL_BACKUP_DIR}"/${DCURRENT}/"
            mkdir -p $FINAL_STORAGE_BACKUP_DIR
            db_basebackup "$FINAL_STORAGE_BACKUP_DIR"
        fi
    elif [ "${DB_TYPE}" = "docker" ]; then
        backup_func_container
        clear_tmp_container
        if [ $FULL_BACKUP_CLUSTER = "yes" ]
        then
            set_output_directory full
            TMP_BACKUP_DIR="/tmp/${DCURRENT}"
            FINAL_STORAGE_BACKUP_DIR=${FINAL_BACKUP_DIR}
            mkdir -p $FINAL_STORAGE_BACKUP_DIR
            db_basebackup_container "${TMP_BACKUP_DIR}"
            dbdump_container_cp "database" "/tmp/${DCURRENT}" "$FINAL_STORAGE_BACKUP_DIR"
            clear_tmp_container
        fi
    else
        echo $(date) "Не определены цели бэкапа"
    fi

    if [ "${BROTATE}" = "yes" ] && [ $ENABLE_PLAIN_BACKUPS = "yes" ]
    then
        set_output_directory plain
	    rotate_func plain
    fi
    if [ "${BROTATE}" = "yes" ] && [ $FULL_BACKUP_CLUSTER = "yes" ]
    then
        set_output_directory full
	    rotate_func full
    fi

	umount_nfs

    echo -e "\nAll database backups complete!"
    echo "----------------------------------------------------------------------"
    echo "Backup End $(date)"
    echo "======================================================================"
}

if [ "$POSTBACKUP" ]
    then
    echo ======================================================================
    echo "Postbackup command output."
    echo
    eval $POSTBACKUP
    echo
    echo ======================================================================
fi

main

#exit 0

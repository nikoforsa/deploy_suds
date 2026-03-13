#!/bin/bash

# Секция исполнения скрипта
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/bin
export PATH

#set -ex
# environment
cd /srv/deploy/
export ENVFILE=".env-astra"
export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')

# Для добавления задания в крон 
# sudo crontab -e 
# Добавить строку пути
#PATH=$PATH:/srv/deploy/:/srv/deploy/scripts/:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
# Добавить строку расписания
# Скрипту передать параметр cron - пример скрипт запускается в 0:10 каждую среду и субботу:
#10 0 * * 3,6 /srv/deploy/scripts/db_backup_restore.sh cron >> /var/log/db_backup_restore.log 2>&1

debug=false

# nfs шара куда будут копироваться бэкапы
NFSSHARE="192.168.10.14:/home/stfadmin/distr/backup.postgres/"
# локальная папка на ноде куда монтируется nfs шара
LOCALDATAMOUNT="/mnt/mnt_db_backup/"
# backupholder file имя(метка) для проверки правильности папки в которую бэкапятся данные 
BACKUPDSC="db_backup"

BASEBACKUPPATH="/mnt/mnt_db_backup/pg_basebackup/"
BASEBACKUPDATE=""

MOUNT="$(which mount)"
MKDIR="$(which mkdir)"
DOCKER="$(which docker)"
DOCKERCOMPOSE="$(which docker-compose)"

DBNAME_CONTAINER="database"
DBNAME="stf_database"
POSTGRES_USER=postgres
POSTGRES_PASSWORD=
PGDATA="/var/lib/postgresql/11/main/data"

FILE_SUFFIX=_pg_backup.sql
DbFile=`date +"%Y%m%d%H%M"`${FILE_SUFFIX}
backUpDir="/tmp/"
fullcurHost=`hostname`
shortcurHost=`hostname -s`
FINAL_BACKUP_DIR="$backUpDir/$shortcurHost/"

# Путь хранения вольюма БД контейнера на сторадже 
DBPATH="/srv_data/stf-db"

DCURRENT=$(date +"%Y%m%d%H%M")
TYPE_BACKUP="nfs"

function __mount_nfs () {
    if ( ! $debug )
    then
        # Create required directories
        if [ ! -d "$LOCALDATAMOUNT" ]
        then
            $MKDIR -p $LOCALDATAMOUNT
        fi

        echo "Mount share $NFSSHARE to $LOCALDATAMOUNT"
        $MOUNT -t nfs $NFSSHARE $LOCALDATAMOUNT

        # Check Backup Directory exists.
        echo "checking backup destination: $LOCALDATAMOUNT"
        (cat $LOCALDATAMOUNT/.backupholder | grep -x $BACKUPDSC) >/dev/null 2>&1  || { echo "wrong backupdir=$LOCALDATAMOUNT" ; exit 1 ; }
    else
        echo "Mount share $MOUNT -t nfs $NFSSHARE $LOCALDATAMOUNT"
    fi
}

function __umount_nfs () {
    if ( ! $debug )
    then
        echo "Umount share..."
        umount -lf $LOCALDATAMOUNT
    else
        echo "Umount share..." "$NFSSHARE" "$LOCALDATAMOUNT"
    fi
}

# проверка выбора архива для восстановления БД
function check_choice_backupdir {

    if [[ ${TYPE_BACKUP} = "nfs" ]]; 
    then
	    BASEBACKUPPATH=${LOCALDATAMOUNT}"/pg_basebackup/"
        __mount_nfs
        if ! [[ ${BASEBACKUPDATE} ]]; then
    	    echo -e "Укажите в переменной BASEBACKUPDATE папку с требуемым архивом или передайте первым параметром скрипту \nScript name: $0 BASEBACKUPDATE "
	    ls ${BASEBACKUPPATH} | xargs -d ' '
	    __umount_nfs
    	    exit 1
        elif [[ `ls ${BASEBACKUPPATH}${BASEBACKUPDATE}/*.tar | wc -l` -eq 0 ]]; then
    #    echo ${BASEBACKUPPATH}
    	    echo "Не существует директория или архивы с данными"
    	    __umount_nfs
	    exit 1
	    else 
	    ls ${BASEBACKUPPATH}${BASEBACKUPDATE}/*.tar
	    __umount_nfs
        fi
    else
        if ! [[ ${BASEBACKUPDATE} ]]; then
    	    echo -e "Укажите в переменной BASEBACKUPDATE папку с требуемым архивом или передайте первым параметром скрипту \nScript name: $0 BASEBACKUPDATE "
	    ls ${BASEBACKUPPATH} | xargs -d ' '
	    exit 1
        elif [[ `ls ${BASEBACKUPPATH}${BASEBACKUPDATE}/*.tar | wc -l` -eq 0 ]]; then
	    echo "Не существует директория или архивы с данными"
	    exit 1
	    else 
	        ls ${BASEBACKUPPATH}${BASEBACKUPDATE}/*.tar
	    fi
    fi
}

function backup {
        FINAL_BACKUP_DIR="$backUpDir"
        FINAL_BACKUP_FILE=${DBNAME}_${DbFile}

    echo -e "Performing full backups"
    echo -e "-------------------------------------------------------------------\n"
    echo -e "Backup Start Time `date`\n"
    echo "======================================================================"

    echo "pg_basebackup full backup"

        db_basebackup_container "$FINAL_BACKUP_DIR/${DCURRENT}/" "$FINAL_BACKUP_DIR$FINAL_BACKUP_FILE"

	    if [ $TYPE_BACKUP = "nfs" ]
	    then
	        __mount_nfs
            BASEBACKUPPATH=${LOCALDATAMOUNT}"/pg_basebackup/"
		    FINAL_STORAGE_BACKUP_DIR=${BASEBACKUPPATH}
	    	mkdir -p $FINAL_STORAGE_BACKUP_DIR
            echo "dbdump_container_cp $DATABASE ${FINAL_BACKUP_DIR}/${DCURRENT}/ $FINAL_STORAGE_BACKUP_DIR"
            db_dump_container_cp "${DATABASE}" "${FINAL_BACKUP_DIR}/${DCURRENT}/" "$FINAL_STORAGE_BACKUP_DIR"
            __umount_nfs
	    else
            FINAL_STORAGE_BACKUP_DIR="/tmp/pg_basebackup/"
	        mkdir -p $FINAL_STORAGE_BACKUP_DIR
            echo "dbdump_container_cp $DATABASE ${FINAL_BACKUP_DIR}/${DCURRENT}/ $FINAL_STORAGE_BACKUP_DIR"
            db_dump_container_cp "${DATABASE}" "${FINAL_BACKUP_DIR}/${DCURRENT}/" "$FINAL_STORAGE_BACKUP_DIR"
        fi
    echo -e "\nClear data from container /tmp"
    clear_tmp_container
    echo "======================================================================"
    echo -e "\nAll database backups complete!"
    echo "----------------------------------------------------------------------"
    echo "Backup End `date`"
    echo "======================================================================"
}

# full backup cluster
function db_basebackup_container () {
    echo "$DOCKER exec -t ${DBNAME_CONTAINER} /bin/bash -c /usr/bin/pg_basebackup -Ft -P -U ${POSTGRES_USER} -D $1"
    $DOCKER exec -t ${DBNAME_CONTAINER} /bin/bash -c "/usr/bin/pg_basebackup -Ft -P -U ${POSTGRES_USER} -D $1"
return 0
}

# copy files from container to storage 
function db_dump_container_cp () {
echo "$DOCKER cp ${DBNAME_CONTAINER}:$2 $3"
if [ ! -e $3 ]
then
    mkdir -p $3
fi
$DOCKER cp ${DBNAME_CONTAINER}:$2 $3
return 0
}

# docker container clear tmp
function clear_tmp_container () {
    echo "$DOCKER exec -t ${DBNAME_CONTAINER} /bin/bash -c rm -rf /tmp/*"
    $DOCKER exec -t ${DBNAME_CONTAINER} /bin/bash -c "rm -rf /tmp/*"
return 0
}

# запуск контейнеров
function start_containers {
    if [[ $1 ]]; then
        echo "запуск $1 сервиса..."
	echo "$DOCKER-compose --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d $1"
	$DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d $1
    else
        echo "запуск всех сервисов..."
	$DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d
    fi
}

# остановка контейнера
function stop_containers {
    if [[ $1 ]]; then
        echo "остановка $1 контейнеров... "
	echo "$DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} stop $1 "
        $DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} stop $1 
    else
        echo "остановка всех контейнеров... "
        $DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} down
    fi
}

# get_name_database
function get_name_database {
#    $DOCKER ps --format "{{.Names}}" | grep database | tr '\n' '' | sed -e 's/-container//g'
    $DOCKER ps --format '{{.Label "com.docker.compose.service"}}' | grep db
#    $DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} restart $($DOCKER ps --format "{{.Names}}" | grep database | tr '\n' ' ' | sed -e 's/-container//g')
}

# запуск
function up {
    start_containers ${DBNAME:-"database"}
    sleep 3
    status 
}

#stop
function down {
    stop_containers ${DBNAME:-"database"}
}

# status
function status {
    $DOCKER-COMPOSE --env-file ${ENVFILE} --project-name ${NAME_PROJECT} ps
}

# восстановление БД
function restore {

    echo -e "WARNING!!! Выбран режим восстановления БД "
    check_choice_backupdir
default="N"
read -p "Вы совершенно уверены в том, что желаете провести восстановление (y/n)?  [default=$default] " answer
: ${answer:=$default}
case "$answer" in
    [yY]) echo "восстановление"

    if ( ! $debug )
    then
	down
        echo "Перемещение файловой структуры PGDATA контейнера mv ${DBPATH} -> ${DBPATH}.${DCURRENT} после успешного восстановления удалить в ручном режиме"
	sleep 3
	__mount_nfs
    echo "Заглушка от восстановления раскоментировать строки скрипта ниже"
    # mv ${DBPATH} ${DBPATH}.${DCURRENT}
    # mkdir -p ${DBPATH}
    # tar xvf ${BASEBACKUPPATH}${BASEBACKUPDATE}/base.tar -C  ${DBPATH}
    # tar xvf ${BASEBACKUPPATH}${BASEBACKUPDATE}/pg_wal.tar -C ${DBPATH}/pg_wal
	__umount_nfs
        up
    else
	echo "down"
        echo "Перемещение файловой структуры PGDATA контейнера mv ${DBPATH} -> ${DBPATH}.${DCURRENT} после успешного восстановления удалить в ручном режиме"
	sleep 3
	echo "__mount_nfs"
	echo "Заглушка от восстановления раскоментировать строки скрипта ниже"
    # mv ${DBPATH} ${DBPATH}.${DCURRENT}
    # mkdir -p ${DBPATH}
    # tar xvf ${BASEBACKUPPATH}${BASEBACKUPDATE}/base.tar -C  ${DBPATH}
    # tar xvf ${BASEBACKUPPATH}${BASEBACKUPDATE}/pg_wal.tar -C ${DBPATH}/pg_wal
	echo "__umount_nfs"
        echo "up"
	
    fi
      ;;
    *)    echo "Отмена";;
esac

}

function _help(){
    echo
    echo -e "\tСкрипт резервного копирования/восстановления БД "
    echo

}

# main
function main {
    _help
    echo "Backup/Restore выберите опцию:"
    DBNAME=$(get_name_database)
    options=("Backup DB" "Restore DB" "Выход")
    select opt in "${options[@]}"
    do
        case $opt in
            "Backup DB")
		backup
                break
                ;;
            "Restore DB")
		restore
                break
                ;;
            "Выход")
                break
                ;;
            *) echo "Досвидос выбор неверный";;
        esac
    done
}

if [ "$1" == "cron" ]
then
    echo "crontab backup"
    backup

elif [ -n "$1" ]
then
    echo "Скрипту передан параметр дата восстановления бэкапа $1"
    BASEBACKUPDATE="$1"
else
    BASEBACKUPDATE=""
    main
fi

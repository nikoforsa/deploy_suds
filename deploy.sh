#!/bin/bash

# Секция исполнения скрипта
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/bin
export PATH

# set -ex
# set -o errexit
# set -o nounset
# set -o pipefail
# set -o xtrace # Uncomment this line for debugging purposes

if [ -z $PROJECTFOLDER ]; then
    # " Установить папку проекта вручную для исполнения через судо команды "
    PROJECTFOLDER="/srv/deploy/"
    echo "Установлена директория проекта: $PROJECTFOLDER"
else 
    echo "Текущая директоряи проекта: $PROJECTFOLDER"
fi 
    cd $PROJECTFOLDER

# environment
export ENVFILE=".env-astra"
export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')

debug=false
FIND="$(which find)"
MKDIR="$(which mkdir)"
ECHO="$(which echo)"
RM="$(which rm)"
DU="$(which du)"
RSYNC="$(which rsync)"
MOUNT="$(which mount)"
UMOUNT="$(which umount)"

# указать сетевой путь NFS к базовым образам проекта находится в файле .env-astra
#NFSSHARE="192.168.10.14:/home/stfadmin/distr/image"
OPT_NFS=" -o bg,retry=0,retrans=0 "
# локальная папка на ноде куда монтируется nfs шара image
LOCALDATAMOUNT="/mnt/data_mount/"

IMAGE_PATH=$(pwd)"/image/"
# elkozmon_zoonavigator.tar
# kafka_2.8.1.tar
# provectuslabs_kafka-ui.tar
# zookeeper_3.6.4.tar

# backupholder file for image
BACKUPDSC="image"

#NFSSHAREKAFKA="192.168.16.12:/srv_data/"
## локальная папка на ноде куда монтируется nfs шара kafka
LOCALDATAMOUNTKAFKA="/srv_data/"
# backupholder file for kafka
BACKUPDSCKAFKA="kafka"
LOCKFILE=".lock"

RESULT=""
# --verbose параметр для вывода подробного вывода сборки 
VERBOSE=""

function check_root (){
# Ensure the script is run as root
if [ "$(id -u)" != "0" ]; then
    echo "Внимание для запуска сборки/проверки страджа используйте sudo deploy"
    echo "This script must be run as root" 1>&2
#   set_current_user_envfile
    exit 1
else
    echo "Настройка среды для сборки текущая папка проекта: $1"
    export ENVFILE="$1/.env-astra"
    export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')
fi
}

function set_current_hostname_envfile {
#setup current hostname to .envfile
echo "Removed if exist to ${ENVFILE} -> ${HOSTNAME} "
RESULT=$(sed -i '/HOSTNAME/d' ${ENVFILE})

local HOSTNAME=$(hostname -s)
#HOSTNAME=$(hostname -s)
if [  $(grep ${HOSTNAME} ${ENVFILE} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then
    echo "Added to ${ENVFILE} = ${HOSTNAME} "
    echo "HOSTNAME="${HOSTNAME} >> ${ENVFILE}
    export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')
fi
}

function set_projectfolder_envfile {
#setup projectfolder to .envfile
echo "Removed if exist to ${ENVFILE} -> ${PROJECTFOLDER} "
RESULT=$(sed -i '/PROJECTFOLDER/d' ${ENVFILE})

#local PROJECTFOLDER=$(pwd)
if [  $(grep ${PROJECTFOLDER} ${ENVFILE} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then
    echo "Added to ${ENVFILE} = ${PROJECTFOLDER} "
    echo "PROJECTFOLDER="${PROJECTFOLDER} >> ${ENVFILE}
    export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')
fi
}

# запуск контейнеров
function start_containers {
    if [ $REMOTENAS = "true" ]; then
        echo REMOTENAS $REMOTENAS
        if [ -s ${LOCALDATAMOUNTKAFKA}${LOCKFILE} ]; then
        echo ${LOCALDATAMOUNTKAFKA}${LOCKFILE}
            if [ "${HOSTNAME}" != "$(cat ${LOCALDATAMOUNTKAFKA}${LOCKFILE})" ]; then
                echo "not equal" && cat ${LOCALDATAMOUNTKAFKA}${LOCKFILE}
                echo "Внимание!!! Запуск невозможен, хранилище кафки подключено к другому серверу и уже используется. Остановите проект и запустите процедру миграции"
                exit
            fi
        else
            echo $HOSTNAME > ${LOCALDATAMOUNTKAFKA}${LOCKFILE}
        fi
    fi

    if [[ $1 ]]; then
        echo "запуск $1 сервиса..."
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} up -d $1
    else
        echo "запуск всех сервисов..."
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans
    fi
    status
}

# остановка контейнера
function stop_containers {
    if [[ $1 ]]; then
        echo "остановка $1 контейнеров... "
        docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} stop $1
    else
        echo "остановка всех контейнеров... "
        docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} down --remove-orphans
    fi
    if [ $REMOTENAS = "true" ]; then
        cat /dev/null > ${LOCALDATAMOUNTKAFKA}${LOCKFILE}
    fi
}

# сборка образа
function build_image {
    echo "Сборка образов: "
    if [[ $1 ]]; then
        echo "сборка указанного сервиса "
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --verbose --project-name ${NAME_PROJECT} build $1 
    else
        echo "сборка production..."
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} ${VERBOSE} --project-name ${NAME_PROJECT} build
    fi
}

function mount_nfs () {
    if ( ! $debug )
    then
        # Create required directories
        if [ ! -e "$LOCALDATAMOUNT" ]
        then
            $MKDIR -p $LOCALDATAMOUNT
        fi

        echo "Mount share $NFSSHARE to $LOCALDATAMOUNT"
        $MOUNT -t nfs ${OPT_NFS} $NFSSHARE $LOCALDATAMOUNT || { echo "Use local storage image"; echo ${IMAGE_PATH}; return; }
        
        # Check Backup Directory exists.
        echo "checking backup destination: $LOCALDATAMOUNT"

        {(cat $LOCALDATAMOUNT/.backupholder | grep -x $BACKUPDSC >/dev/null 2>&1) && IMAGE_PATH=$LOCALDATAMOUNT;} \
	    || { echo "mount local folder with image"; echo ${IMAGE_PATH};}
    else
        echo "Mount share $MOUNT -t nfs $NFSSHARE $LOCALDATAMOUNT"
    fi
}

function umount_nfs () {
    if ( ! $debug )
    then
        echo "Umount share..."
        umount $LOCALDATAMOUNT
    else
        echo "Umount share... $NFSSHARE $LOCALDATAMOUNT"
    fi
}

function mount_nfs_storage () {
    echo "Попытка монтирования NFS-ресурса: $NFSSHAREKAFKA to $1"
    $MOUNT -t nfs -o retry=0,retrans=0 $NFSSHAREKAFKA $1 2>/dev/null && echo "NFS-ресурс $NFSSHAREKAFKA успешно смонтирован в $1" || { echo "WARNING! Ошибка монтирования NFS-ресурса. Команда проверки showmount -e $2"; RESULT=false; }
}

function mount_nfs_kafka () {

    if ( ! $debug )
    then
        local NFSS=$(echo $NFSSHAREKAFKA | awk -F: '{print $1}')
        if [[ $1 = "check" ]]; then
            echo "Проверка доступности сервера: $NFSS"
            if ping -c 4 $NFSS > /dev/null 2>&1; then
                echo "Сервер $NFSS доступен."
                mount_nfs_storage $LOCALDATAMOUNT $NFSS $1
                if [ "$RESULT" != "false" ]
                then
                    check_kafka_storage $LOCALDATAMOUNT $NFSS 
                fi
            else
                echo "Сервер $NFSS недоступен."
                return
            fi
        else
            # Create required directories
            if [ ! -e "$LOCALDATAMOUNTKAFKA" ]
            then
                $MKDIR -p $LOCALDATAMOUNTKAFKA
            fi
            if [ $REMOTENAS == "true" ]; then
                mount_nfs_storage $LOCALDATAMOUNTKAFKA $NFSS
                if [ "$RESULT" != "false" ]
                then
                    check_kafka_storage $LOCALDATAMOUNTKAFKA $NFSS
                fi
            else
                echo "Запуск кафки на локальном хранилище $LOCALDATAMOUNTKAFKA"
            fi
        fi
    else
        echo "Mount share $MOUNT -t nfs $NFSSHAREKAFKA $LOCALDATAMOUNTKAFKA"
    fi
}

function check_kafka_storage () {
    echo "Попытка проверки метаданных NFS-ресурса: $NFSSHAREKAFKA"
        if [ $(grep "^$BACKUPDSCKAFKA$" $1/.backupholder > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then
            echo "WARNING! Не найдены метаданные backupholder ${BACKUPDSCKAFKA} сторадж для хранения кафки."
            umount_nfs
            return;
        else
            echo "Сторадж $NFSSHAREKAFKA для хранения кафки доступен. Метаданные .backupholder ${BACKUPDSCKAFKA} найдены."
            if [ -s ${LOCALDATAMOUNTKAFKA}${LOCKFILE} ]; then
                echo "Сторадж используется сервером: $(cat ${LOCALDATAMOUNTKAFKA}${LOCKFILE})"
            fi
            echo "NFS-ресурсы доступные на сервере: showmount -e $2" && showmount -e $2
            if [[ $3 = "check" ]]; then
                umount_nfs
            fi
        fi
    return
}

# проверка/загрузка базовых образов
function check_images_and_load {
    mount_nfs
    echo "Импорт образов из архива..."

    for l in $(find ${IMAGE_PATH}/*.tar -maxdepth 0 -type f); do
        echo "Загрузка архива образа ${l} "
        i=$(basename $l)
        docker load -i $l
    done
    umount_nfs
}

# restart
function restart {
    echo "Перезапуск"
    up
}

# stf_restart
function stf_restart {
    # docker-compose -f [COMPOSE_FILE_NAME].yml restart [SERVICE_NAME]
    # echo "Перезапуск $(docker ps --format "{{.Names}}" | grep stf | tr '\n' ' ' | sed -e 's/-container//g' ) сервиса..."
    # docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} restart $(docker ps --format "{{.Names}}" | grep stf | tr '\n' ' ' | sed -e 's/-container//g')
    echo "Перезапуск $(docker-compose -f ${DOCKERYAML} config --no-interpolate --service | grep stf | tr '\n' ' ' ) "
    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} restart $(docker-compose -f ${DOCKERYAML} config --no-interpolate --service | grep stf | tr '\n' ' ')
    status
}

# stf_restart_update
function stf_restart_update {

    docker-compose -f ${DOCKERYAML} config --no-interpolate --service | grep stf
    local LISTSTF=""

    default="N"
        read -p "Укажите список сервисов для перезапуска (в случае нескольких через пробел)... [default=$default] " LISTSTF
        : ${LISTSTF:=$default}
        case "$LISTSTF" in
            ""|[nN]) echo "отмена"
                main
                return
                ;;
            [stf]*)  echo "Перезапуск сервиса(ов) с обновлением конфигурации..."
            # echo -en "$LISTSTF"
            docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans $LISTSTF
            exit;;
        esac

    status
}

# stf_build_update
function stf_build_update {

    docker-compose -f ${DOCKERYAML} config --no-interpolate --service | grep stf
    local LISTSTF=""

    default="N"
        read -p "Укажите список сервисов для сборки (в случае нескольких через пробел)... [default=$default] " LISTSTF
        : ${LISTSTF:=$default}
        case "$LISTSTF" in
            ""|[nN]) echo "отмена"
                main
                return
                ;;
            [stf]*)  echo "Собрать и запустить сервис(ы) с обновлением конфигурации..."
            # echo -en "$LISTSTF"
            docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} build $LISTSTF
            docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans $LISTSTF
            exit;;
        esac

    status
}

# запуск
function up {
    stop_containers
    mount_nfs_kafka
    start_containers
}

#stop
function down {
    stop_containers
}

#clean
function clean {
    chmod +x ./scripts/dcleanup.sh && ./scripts/dcleanup.sh
}

# сборка
function build {
    stop_containers
    check_images_and_load
    cd ./scripts
    chmod +x ./pre_req.sh && ./pre_req.sh
    cd ..
    mount_nfs_kafka
    build_image $1
}

# status
function status {
    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} ps
}

function _help(){
    cat help.txt
    # cat README.Docker.md
}

# main
function main {
#    _help
    echo "Развертывание проекта SITRAFFIC, выберите опцию:"
    options=("Сборка проекта(инженеры)" "Запуск проекта" "Остановка проекта" "Очистка системы от образов и кэша" "Перезапуск STF сервисов" "Статус контейнеров" "Статус стораджа" "Перезапуск STF сервиса(ов) с обновлением конфигурации" "Сборка и запуск STF сервиса(ов) с обновлением конфигурации" "Помощь" "Выход")
    select opt in "${options[@]}"
    do
        case $opt in
            "Сборка проекта(инженеры)")
		        check_root $PROJECTFOLDER
                set_current_hostname_envfile
                set_projectfolder_envfile
		        build
                break
                ;;
            "Запуск проекта")
		        up
                break
                ;;
            "Остановка проекта")
		        down
                break
                ;;
            "Очистка системы от образов и кэша")
		        clean
                break
                ;;
            "Перезапуск STF сервисов")
                stf_restart
                break
                ;;
            "Статус контейнеров")
                status
                break
                ;;
            "Статус стораджа")
                check_root $PROJECTFOLDER
                mount_nfs_kafka check
                break
                ;;
            "Перезапуск STF сервиса(ов) с обновлением конфигурации")
                stf_restart_update
                break
                ;;
            "Сборка и запуск STF сервиса(ов) с обновлением конфигурации")
                stf_build_update
                break
                ;;
            "Помощь")
                _help
                ;;
            "Выход")
                break
                ;;
            *) echo "Досвидос выбор неверный";;
        esac
    done
}

main

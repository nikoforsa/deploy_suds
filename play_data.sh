#!/bin/bash
# set -ex
# set -o errexit
# set -o nounset
# set -o pipefail
# set -o xtrace # Uncomment this line for debugging purposes

# environment
export ENVFILE=".env-astra-play"
#NAME_PROJECT="stage"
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

# указать сетевой путь NFS к базовым образам проекта находится в файле .env-astra-play
# NFSSHARE="192.168.16.12:/home/stfadmin/deploy/image"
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

function set_current_hostname_envfile {
#setup current hostname to .envfile
echo "Removed if exist to ${ENVFILE} = ${HOSTNAME}"
RESULT=$(sed -i '/HOSTNAME/d' ${ENVFILE})

local HOSTNAME=$(hostname -s)
#HOSTNAME=$(hostname -s)
if [  $(grep ${HOSTNAME} ${ENVFILE} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then
    echo "Added to ${ENVFILE} = ${HOSTNAME} "
    echo "HOSTNAME="${HOSTNAME} >> ${ENVFILE}
fi
echo "Removed if exist in ${ENVFILE} = DATEBACKUP"
RESULT=$(sed -i '/DATEBACKUP/d' ${ENVFILE})
echo "DATEBACKUP=$(echo "$(pwd)"| awk -F"/" '{print $(NF-1)}')"  >> ${ENVFILE}
}

function set_projectfolder_envfile {
#setup projectfolder to .envfile
echo "Removed if exist to ${ENVFILE} = ${PROJECTFOLDER} "
RESULT=$(sed -i '/PROJECTFOLDER/d' ${ENVFILE})

local PROJECTFOLDER=$(pwd)
if [  $(grep ${PROJECTFOLDER} ${ENVFILE} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then
    echo "Added to ${ENVFILE} = ${PROJECTFOLDER} "
    echo "PROJECTFOLDER="${PROJECTFOLDER} >> ${ENVFILE}
fi
}

# запуск контейнеров
function start_containers {
    if [[ $1 ]]; then
        echo "запуск $1 сервиса..."
        docker-compose -f $1 --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans
    else
        echo "запуск всех сервисов..."
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans
    fi
    status
}

# остановка контейнера
function stop_containers {
    if [[ $1 ]]; then
        echo "остановка $1 контейнеров..."
        docker-compose -f $1 --env-file ${ENVFILE} --project-name ${NAME_PROJECT} stop --remove-orphans
    else
        echo "остановка всех контейнеров..."
        docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} down --remove-orphans
    fi
}

# сборка образа
function build_image {
    echo "Сборка образов: "
    if [[ $1 ]]; then
        echo "сборка указанного сервиса "
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --verbose --project-name ${NAME_PROJECT} build  
    else
        echo "сборка production..."
	    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --verbose --project-name ${NAME_PROJECT} build 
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
    stop_containers
    start_containers
}

# stf_restart
function stf_restart {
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
            return
                ;;
            [stf]*)  echo "Перезапуск сервиса(ов) с обновлением конфигурации..."
            docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans "$LISTSTF"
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
            docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} build $LISTSTF
            docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} up -d --remove-orphans $LISTSTF
            exit;;
        esac

    status
}

# запуск
function up {
    stop_containers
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

# запуск pre контейнеров setup zoo
function start_zoo_containers {
    if [[ $1 ]]; then
        echo "запуск $1 сервиса..."
            docker-compose --env-file ${ENVFILE} --project-name ${NAME_PROJECT} -f $1 up -d
    else
        echo "запуск всех сервисов..."
            docker-compose --env-file ${ENVFILE} --project-name ${NAME_PROJECT} -f docker-compose-zookeeper.yaml up -d
    fi
    status
}

# остановка pre контейнера setup zoo
function stop_zoo_containers {
    if [[ $1 ]]; then
        echo "остановка $1 контейнеров... "
        docker-compose --env-file ${ENVFILE} --project-name ${NAME_PROJECT} -f $1 stop
    else
        echo "остановка всех контейнеров... "
        docker-compose --env-file ${ENVFILE} --project-name ${NAME_PROJECT} -f docker-compose-zookeeper.yaml down
    fi
}

# сборка
function build {
    stop_containers
    check_images_and_load
    cd ./scripts
    chmod +x ./pre_req.sh && ./pre_req.sh
    cd ..
    build_image $1
    start_containers docker-compose-zookeeper.yaml
    sleep 10
    docker exec zk1 zkCli.sh -server zk1:2181 delete /config/brokers/0
    stop_containers
}

# status
function status {
    docker-compose -f ${DOCKERYAML} --env-file ${ENVFILE} --project-name ${NAME_PROJECT} ps
}

function _help(){
cat README.Docker-play.md
}

# main
function main {
    _help
    set_current_hostname_envfile
    set_projectfolder_envfile
    echo "Проигрывание архива SITRAFFIC, выберите опцию:"
    options=("Сборка проекта(инженеры)" "Запуск проекта" "Остановка проекта" "Очистка системы от образов и кэша" "Перезапуск STF сервисов" "Status Container" "Перезапуск STF сервиса(ов) с обновлением конфигурации" "Сборка и запуск STF сервиса(ов) с обновлением конфигурации" "Выход")
    select opt in "${options[@]}"
    do
        case $opt in
            "Сборка проекта(инженеры)")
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
            "Status Container")
                status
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
            "Выход")
                break
                ;;
            *) echo "Досвидос выбор неверный";;
        esac
    done
}

main

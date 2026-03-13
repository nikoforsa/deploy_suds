#!/bin/bash
#set -ex
# для запуска скрипта через расписание cron передать скрипту параметр ./lvm-backup-restore.sh cron 
# 0 1 * * * /home/stfadmin/lvm-backup-restore.sh cron

# debug - если true, то скрипт выведет только список исполняемых действий
debug=false

# переменная указывающая где хранится бэкап файлы для восстановления 
BASEBACKUPDATE=""

## nas version ##
# Кратко о работе скрипта:
# скрипт монтирует nfs папку бэкап сервера NFSSHARE 
# в папке должен присутствовать файл .backupholder c меткой которая проверяет корректноcть подключенной nfs шары
# создает снэпшот lvm раздела, монтирует его, копирует данные на nfs шару
# в разработке - проводит ротацию ахивных данных за период LIMITTIME
# удаляет снэпшоты
# размонтирует lvm и nfsshare

# настройка клиента где будет развертываeтся стэк приложений 
# для работы скрипта необходимо наличие установленого lvm и rsync пакета: sudo apt install lvm2 rsync nfs-common
# если на дисках которые будет использоваться для lvm резделов присутсвуют файловые системы, зачистить диск командой wipefs --all --backup /dev/sdX 
# настройка раздела lvm 
# KAFKAFSDATAVOLUME=/dev/vg_data_kafka/lv_data_kafka
# example: 
# pvcreate /dev/sdb
# просмотр pvs or pvdisplay
# vgcreate vg_data_kafka /dev/sdb
# просмотр vgs or vgdisplay vg_data_kafka
# lvcreate -l 70%FREE -n lv_data_kafka vg_data_kafka
# просмотр lvs or lvdisplay
# mkfs.ext4 /dev/vg_data_kafka/lv_data_kafka

# Для раздельного хранения конфигурации и данных кафки создать второй lvm 
# CONFIGFSDATAVOLUME="/dev/vg_stf_cfg/lv_stf_cfg"
# sudo pvcreate /dev/sdd
# sudo pvs or pvdisplay
# sudo vgcreate vg_stf_cfg /dev/sdd
# sudo vgs or vgdisplay vg_stf_cfg
# sudo lvcreate -l 70%FREE -n lv_stf_cfg vg_stf_cfg
# sudo lvs or lvdisplay
# sudo mkfs.ext4 /dev/vg_stf_cfg/lv_stf_cfg

# в конфигурацию lvm добавить или исправить следующие настройки
# /etc/lvm/lvm.conf:
# snapshot_autoextend_threshold = 70
# snapshot_autoextend_percent = 20

# найти UUID созданных томов командой lsblk -lf 
# прописать в fstab mount example 
# UUID=081c54ee-5d9f-4add-aae2-9b8ecaa9c199 /srv               ext4    errors=remount-ro 0       1
# UUID=081c54ee-5d9f-4add-aae2-9b8ecaa9c200 /srv_data               ext4    errors=remount-ro 0       1
# mount -a

# серверная часть nfs - backup server-a 
# 1. необходимо наличие установленого rsync nfs-kernel-server nfs-common пакетов: 
# sudo apt install nfs-kernel-server nfs-common rsync
# 2. Папка куда будут складыватся бэкапы 
# mkdir -p /srv/backup/
# Папка где расположены базовые образы для сборки и запуска проекта 
# mkdir -p /srv/image/
# 3. в папке должен лежать файл .backupholder с содержимым внутри имя(метка) для проверки правильности папки в которую бэкапятся данные
# cd /srv/backup/ && touch .backupholder && echo node > .backupholder
# cd /srv/image/ && touch .backupholder && echo image > .backupholder
# скопировать в /srv/image/ базовые образа
# 4. added in /etc/exports
# echo "/srv/backup/  *(rw,no_root_squash,sync,no_subtree_check)" >> /etc/exports
# echo "/srv/image/  *(rw,no_root_squash,sync,no_subtree_check)" >> /etc/exports
# 5. применить настройки 
# exportfs -ra
# посмотреть список: exportfs
# просмотреть с удаленной машины доступность:
# showmount -e IPADDRESNFSSERVER
# 6. проверка на клиенте возможности монтирования ресурса
# mount -t nfs IPADDRESNFSSERVER:/srv/backup/ /mnt/
# umount /mnt/
# при отсутствии чтение\записи в папку, назначить на сервере права chmod ugo+rwx /srv/{backup,image}


# Секция исполнения скрипта
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/bin
export PATH
# environment
# export ENVFILE=".env-astra"
# export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')

# supressed LVM LEAKED WARNING
# echo "export LVM_SUPPRESS_FD_WARNINGS=1" >> /etc/environment
# echo "export LVM_SUPPRESS_FD_WARNINGS=1" >> /etc/profile
export LVM_SUPPRESS_FD_WARNINGS=1

bandwidth=250000
LIMITTIME="30"

FIND="$(which find)"
MKDIR="$(which mkdir)"
ECHO="$(which echo)"
RM="$(which rm)"
DU="$(which du)"
RSYNC="$(which rsync)"
MOUNT="$(which mount)"
UMOUNT="$(which umount)"
bsnapshot=false

# option for rsync verbose для детального просмотра процедуры копирования добавить опции :
# OPT="--progress -v"
OPT=""

# if true backup only configuration deploy without kafka data when KAFKAFSDATAVOLUME=CONFIGFSDATAVOLUME
# if false config + kafka 
bconfigonly=true

# DCURRENT=$(date +"%Y%m%d") текущая дата без минут секунд
DCURRENT=$(date +"%Y%m%d%H%M")
# net share имя(ип) сервера для копирования бэкапов 
# Указать ип адрес сервера и путь в папке
NFSSHARE="localhost:/srv/backup/"

# локальная папка на ноде куда монтируется nfs шара
LOCALDATAMOUNT="/mnt/backup_lvm_data_mount/"

# lvm volume for backup configuration deploy without kafka data
# полный путь в тому lvm можно узнать командой lvdisplay
CONFIGFSDATAVOLUME="/dev/vg_stf_cfg/lv_stf_cfg"
# lvm volume for data kafka
# полный путь в тому lvm можно узнать командой lvdisplay
KAFKAFSDATAVOLUME="/dev/vg_data_kafka/lv_data_kafka"
# переменная для бэкапа кафка+конфиг
FSDATAVOLUME=""
ROOTSNAPDATAVOLUME=""

# name of snapshot volume 
SNAPNAME="snap_"$DCURRENT

# каталог для монтирования snapshot lvm тома
SOURCEBACKUP="/mnt/data_lvm_snapshot/"

# name folder lvm backup in remote source
BACKUPFINAL=lvm_${DCURRENT}

# backupholder file имя(метка) для проверки правильности папки в каоторую бэкапятся данные 
BACKUPDSC="node"

# путь восстановления проекта из бэкапа
RESTOREBACKUPFOLDER="/srv/"

# function logger
function __log () {
        # 0 = info, 1 = warn, 2 = error, 3 = debug
        if [ $1 -eq 0 ]
        then
                printf "%b\n" "\033[1;32m[info] :\033[0m $2 \033[1;32m$3\033[0m"
        elif [ $1 -eq 1 ]
        then
                printf "%b\n" "\033[1;33;40m[warn] :\033[0m $2 \033[1;32m$3\033[0m"
        elif [ $1 -eq 2 ]
        then
                printf "%b\n" "\033[1;31;40m[error]:\033[0m $2 \033[1;32m$3\033[0m"
        elif [ $1 -eq 3 ]
        then
                printf "%b\n" "\033[1;34;40m[debug]:\033[0m $2 \033[1;32m$3\033[0m"
        fi
}

# проверка выбора архивных данных для восстановления 
function __check_choice_backupdir {
    if ! [[ ${BASEBACKUPDATE} ]]; then
        echo "Укажите в переменной BASEBACKUPDATE папку с требуемыми архивными данными"
        __mount_nfs
        __log 0 "Список бэкапов:\n" "$(ls ${LOCALDATAMOUNT} | xargs -d ' ')"
        __umount_nfs
        exit 1
#    elif [[ `ls ${BASEBACKUPPATH}${BASEBACKUPDATE}/ | wc -l` -eq 0 ]]; then
#	    __log 0 "Не существует директория или архивы с данными"
#	    exit 1
    fi
}

function __check_size () {
    __log 0 "Size pool:" `$DU -shLc $1` $1
}

function __brotate () {
    if (  ! $debug )
    then
        __mount_nfs
#        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime $LIMITTIME -exec $ECHO {} \; -print > /var/log/list_deleted_files.log ;
        __log 0 "Бэкапы не старше $LIMITTIME дней";
        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime -$LIMITTIME -print ;
        __log 0 "Бэкапы старше $LIMITTIME дней - на удаление";
        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime +$LIMITTIME -print | tee /var/log/list_deleted_files.log ;
        #$FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime $LIMITTIME -exec $ECHO {} \;
        
    default="N"
    read -p "Вы уверены в том, что желаете Удалить бэкапы старше $LIMITTIME дней (y/n)?  [default=$default] " answer
    : ${answer:=$default}
    case "$answer" in
        [yY])
            __log 0 "remove old backup from $LOCALDATAMOUNT" "$FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime +$LIMITTIME -exec $ECHO {} \;"
#            $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime +$LIMITTIME -exec $RM -rfv {} \;
            __umount_nfs
            ;;
        *)
            __umount_nfs
            echo "Отмена";;
        esac
    
    else
        __mount_nfs
        __log 3 "Бэкапы не старше $LIMITTIME дней";
        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime -$LIMITTIME -print ;
        __log 3 "Бэкапы старше $LIMITTIME дней - на удаление";
        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime +$LIMITTIME -print ;
#        $FIND $LOCALDATAMOUNT -maxdepth 1 -type d -mtime $LIMITTIME -exec $ECHO {} \;
        __umount_nfs
    fi
}

function __check_backup_type () {
    if (  $bconfigonly )
    then
        __log 0 "backup type: bconfigonly=$bconfigonly"
        BACKUPFINAL=lvm_cfg_${DCURRENT}
        FSDATAVOLUME=$CONFIGFSDATAVOLUME
        true
        return 
    else
        __log 3 "backup type:$bconfigonly";
        BACKUPFINAL=lvm_data_${DCURRENT}
        false
        return 
    fi
}

function __create_lvm_snap () {
if ( ! $debug )
then
    __log 0 "create lvm snapshot" "$SNAPNAME ${FSDATAVOLUME}"
    lvcreate -L 3G -s -n $SNAPNAME ${FSDATAVOLUME}
    if [ $? -ne 0 ]; then
        bsnapshot=false
    else
        bsnapshot=true
    fi
else
    __log 3 "create lvm snapshpot:" "lvcreate -L 3G -s -n $SNAPNAME ${FSDATAVOLUME}" 
fi
sync
}

function __delete_lvm_snap () {
    if ( ! $debug )
    then
        __log 0 "delete lvm snapshot: lvremove -y ${ROOTSNAPDATAVOLUME}"
	    lvremove -y ${ROOTSNAPDATAVOLUME}
    else
        __log 3 "delete lvm snapshot:" "lvremove -y ${ROOTSNAPDATAVOLUME}"
    fi
}

function __create_mount_lvm_snap () {
    # Create required directories
    if [ ! -e "$SOURCEBACKUP" ]                # Check Backup Directory exists.
    then
        $MKDIR -p ${SOURCEBACKUP}
    fi
    if ( ! $debug )
    then
        ROOTSNAPDATAVOLUME=$(lvdisplay | grep "LV Path" | grep $SNAPNAME | awk '{print $3}')
	    __log 0 "mount lvm snapshot:" "$SNAPNAME $MOUNT ${ROOTSNAPDATAVOLUME} ${SOURCEBACKUP}"
        $MOUNT ${ROOTSNAPDATAVOLUME} ${SOURCEBACKUP}
    else
	    __log 3 "mount lvm snapshot:" "$MOUNT ${ROOTSNAPDATAVOLUME} ${SOURCEBACKUP}"
    fi

}

function __umount_lvm_snap () {
    if ( ! $debug )
    then
#        ROOTSNAPDATAVOLUME=$(lvdisplay | grep "LV Path" | grep $SNAPNAME | awk '{print $3}')
	    __log 0 "umount lvm snapshot:" "$SNAPNAME $UMOUNT ${SOURCEBACKUP} or $UMOUNT ${ROOTSNAPDATAVOLUME}"
        $UMOUNT -f ${SOURCEBACKUP}
    else
	    __log 3 "umount lvm snapshot:" "$UMOUNT ${SOURCEBACKUP}"
    fi
}

function __mount_nfs () {
    if ( ! $debug )
    then
        # Create required directories
        if [ ! -e "$LOCALDATAMOUNT" ]
        then
            $MKDIR -p $LOCALDATAMOUNT
        fi

        __log 0 "Mount share " "$NFSSHARE to $LOCALDATAMOUNT"
        $MOUNT -t nfs $NFSSHARE $LOCALDATAMOUNT

        # Check Backup Directory exists.
        __log 0 "checking backup destination:" "$LOCALDATAMOUNT"
        (cat $LOCALDATAMOUNT/.backupholder | grep -x $BACKUPDSC) >/dev/null 2>&1  || { __log 2 "wrong backupdir=$LOCALDATAMOUNT" ; exit 1 ; }
    else
	    __log 3 "Mount share" "$MOUNT -t nfs $NFSSHARE $LOCALDATAMOUNT"
    fi
}

function __umount_nfs () {
    if ( ! $debug )
    then
        __log 0 "Umount share..."
        sleep 3
        umount $LOCALDATAMOUNT
    else
	    __log 3 "Umount share..." "$NFSSHARE" "$LOCALDATAMOUNT"
    fi
}

function __backup () {

    echo -e "Performing LVM backups"
    echo -e "-------------------------------------------------------------------\n"
    echo -e "Backup Start Time $(date)\n"
    echo "======================================================================"


    __mount_nfs

    if ( ! $debug )
    then
        if __check_backup_type;
        then
        sync
        __create_lvm_snap
        __create_mount_lvm_snap
        __log 0 "copying:" "$RSYNC -av --inplace --progress --bwlimit=$bandwidth ${SOURCEBACKUP} ${LOCALDATAMOUNT}${BACKUPFINAL}"
        $RSYNC -a --inplace $OPT --bwlimit=$bandwidth --exclude "*.tar" ${SOURCEBACKUP} ${LOCALDATAMOUNT}${BACKUPFINAL}
        SERVER_KAFKA1_DATA=${LOCALDATAMOUNT}${BACKUPFINAL}/server_kafka1/data/
        mkdir -p ${SERVER_KAFKA1_DATA}
        $RSYNC -av --progress $OPT --bwlimit=$bandwidth --exclude "*.tar" --exclude "*/" /srv_data/server_kafka1/data/ ${SERVER_KAFKA1_DATA}

        # $RSYNC -av --inplace --progress --bwlimit=$bandwidth  --exclude "*.tar" ../deploy ${LOCALDATAMOUNT}${BACKUPFINAL}
        sync
        __umount_lvm_snap
        __delete_lvm_snap
        else
            ## declare an array variable
            declare -a arr=("cfg" "kafka")
            #"lvm_cfg_${DCURRENT}" "lvm_data_${DCURRENT}"
            ## now loop through the above array
            for i in "${arr[@]}"
            do
                if [ "$i" == "cfg" ]; then
                #echo BACKUPFINAL="lvm_cfg_${DCURRENT}"
                #BACKUPFINAL=lvm_cfg_${DCURRENT}
                FSDATAVOLUME=$CONFIGFSDATAVOLUME
                fi
                if [ "$i" == "kafka" ]; then
                #echo BACKUPFINAL="lvm_data_${DCURRENT}"
                #BACKUPFINAL=lvm_data_${DCURRENT}
                FSDATAVOLUME=$KAFKAFSDATAVOLUME
                fi
                sync
                __create_lvm_snap
                __create_mount_lvm_snap
                __log 0 "copying:" "$RSYNC -av --inplace --progress --bwlimit=$bandwidth ${SOURCEBACKUP} ${LOCALDATAMOUNT}${BACKUPFINAL}"
                $RSYNC -a --inplace $OPT --bwlimit=$bandwidth --exclude "*.tar" ${SOURCEBACKUP} ${LOCALDATAMOUNT}${BACKUPFINAL}
            # or do whatever with individual element of the array
                sync
                __umount_lvm_snap
                __delete_lvm_snap
            done
        fi
    else
        __check_backup_type
        __create_lvm_snap
        __create_mount_lvm_snap
        __log 3 "copying:" "$RSYNC -av --inplace --progress --bwlimit=$bandwidth --exclude "*.tar" ${SOURCEBACKUP} ${LOCALDATAMOUNT}${BACKUPFINAL}"
        __umount_lvm_snap
        __delete_lvm_snap
    fi
    # __brotate
    __umount_nfs
    echo "======================================================================"
    echo -e "\nLVM backups complete!"
    echo "----------------------------------------------------------------------"
    echo "Backup End $(date)"
    echo "======================================================================"

}

# восстановление 
function __restore {
__mount_nfs
__log 0 "Копирование данных: " "${BASEBACKUPDATE} to ${RESTOREBACKUPFOLDER}"
    default="N"
    read -p "Вы совершенно уверены в том, что желаете провести восстановление (y/n)?  [default=$default] " answer
    : ${answer:=$default}
    case "$answer" in
        [yY]) 
            $RSYNC -a --inplace $OPT --bwlimit=$bandwidth --exclude "*.tar" ${LOCALDATAMOUNT}${BASEBACKUPDATE}"//" ${RESTOREBACKUPFOLDER}
            $RSYNC -a --inplace $OPT --bwlimit=$bandwidth --exclude "*.tar" ${LOCALDATAMOUNT}${BASEBACKUPDATE}"/server_kafka1" /srv_data
            sleep 3
            __log 0 "Копирование завершено"
        ;;
        *) echo "Отмена";;
    esac
__umount_nfs
}

function __help(){
    echo
    echo -e "\tСкрипт резервного копирования/восстановления LVM method"
    echo
    echo "Backup/Restore LVM method выберите опцию:"

}

# main
function main {
    __help
    options=("Backup" "Restore" "Rotate backup" "Выход")
    select opt in "${options[@]}"
    do
        case $opt in
            "Backup")
		        __backup
                break
                ;;
            "Restore")
                __check_choice_backupdir
                __restore
                break
                ;;
            "Rotate backup")
                __brotate $LOCALDATAMOUNT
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
    __log 0 "crontab backup"
    __backup
elif [ -n "$1" ]
then
    echo "Скрипту передан параметр дата восстановления бэкапа $1"
    BASEBACKUPDATE="$1"
    main
else
    main
fi

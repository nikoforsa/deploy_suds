#!/bin/bash
# Секция исполнения скрипта
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/bin
export PATH

#set -ex
if [ -z $PROJECTFOLDER ]; then
# Установить папку проекта вручную для исполнения через судо команды
    PROJECTFOLDER=/srv/deploy/
fi
    cd $PROJECTFOLDER
# environment
export ENVFILE=".env-astra"
export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')

set_project_folder_system(){
# Создаем конфигурационный файл с настройками переменных проекта для пользователей
# Имя файла настроек профилей
local DPATH=deploy-path.sh
# Имя линка для запуска проекта
local NAMELINK=deploy
if [[ ! -f /etc/profile.d/${DPATH} ]]; then
    echo "export PROJECTFOLDER=${PROJECTFOLDER}" | tee /etc/profile.d/${DPATH}
else
    echo "файл настроек профиля пользователей существует /etc/profile.d/${DPATH}"
fi
    echo "Перезайдите в терминальную сессию для применения настроек профиля пользователя"
    echo "или примените настройки профиля для текущей сессии командой: source /etc/profile"
    echo "--------------------------------------------------------------------------------"

if [[ ! -L "/usr/local/bin/${NAMELINK}" ]]; then
    ln -sf $PROJECTFOLDER/deploy.sh /usr/local/bin/${NAMELINK}
    echo "Создана символическая ссылка ln -sf $PROJECTFOLDER/deploy.sh /usr/local/bin/${NAMELINK}"
else
    echo "Линк для запуска проекта существует /usr/local/bin/${NAMELINK}"

fi
    echo "Запуск проекта командой в терминале: ${NAMELINK}"
    echo "--------------------------------------------------------------------------------"
}


function check_root (){
# Ensure the script is run as root
if [ "$(id -u)" != "0" ]; then
   echo "This script must be run as root" 1>&2
   set_current_user_envfile 
   exit 1
else 
    echo "Внимание для установки имени пользователя в envfile ПЕРВЫЙ ЗАПУСК СКРИПТА УСТАНОВКИ СДЕЛАЙТЕ БЕЗ sudo"
fi
}

function set_current_user_envfile (){
#setup current user to .envfile 
echo "Removed if exist to ${ENVFILE} = ${USERNAME} ="
RESULT=$(sed -i '/USERNAME/d' ${ENVFILE})

USERNAME=$(whoami)
if [  $(grep "USERNAME=${USERNAME}" ${ENVFILE} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then 
    echo  "Added to ${ENVFILE} = ${USERNAME} "
    echo "USERNAME="${USERNAME} >> ${ENVFILE}
fi
}

# проверка наличия пакетов
function check_packages {
    echo "Проверка наличия пакетов: "
    if ! [ -x "$(command -v docker)" ]; then
        echo "Docker не установлен"
        echo "Установка Docker"
        sudo apt update
        sudo apt install docker.io docker-compose -y
        sudo groupadd docker
        sudo systemctl enable docker.service
        sudo systemctl enable containerd.service
        sudo service docker restart
        echo "--------------------------------------------------------------------------------"
    else
        echo "Docker установлен"
        echo "--------------------------------------------------------------------------------"
    fi

    if ! [ -x "$(command -v docker-compose )" ]; then
        echo "Docker-compose не установлен"
        echo "Установка Docker-compose"
        sudo apt update
        sudo apt install docker-compose -y
        sudo service docker restart
        echo "--------------------------------------------------------------------------------"
    else
        echo "Docker-compose установлен"
        echo "--------------------------------------------------------------------------------"
    fi
    if  [ ! -f "/etc/docker/daemon.json" ]; then
        sudo mkdir -p /etc/docker/; cp ./scripts/daemon.json /etc/docker/daemon.json
        sudo service docker restart
        echo "Файл настроек докер демона создан /etc/docker/daemon.json"
    else
        echo "Файл настроек докер демона существует /etc/docker/daemon.json"
        echo "--------------------------------------------------------------------------------"
    fi

    sudo usermod -aG docker $USERNAME
    sudo usermod -aG sudo $USERNAME

    chmod +x ./scripts/*.sh
    echo "Права на запуск скриптов назначены chmod +x ./scripts/*.sh"
}

# сборка
function install {
    check_root
    set_project_folder_system
    check_packages
    chmod +x ./scripts/install-clean.sh && cd ./scripts && ./install-clean.sh
    
}

function _help(){
echo
echo -e "\tУстановка и настройка Docker пакетов\tустановка необходимого софта для запуска контейнеров,"
echo -e "\t\t\t\tнастройка прав доступа"
echo -e "\t\t\t\t\t..."
}

# main
function main {
    _help
    options=("Установка и настройка Docker пакетов" "Выход")
#"Очистка системы от образов и кэша" 
    select opt in "${options[@]}"
    do
        case $opt in
            "Установка и настройка Docker пакетов")
		        install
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

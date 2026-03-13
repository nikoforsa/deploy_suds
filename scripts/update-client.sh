#!/usr/bin/bash
#shopt -s extglob

# расзадача прав на файлы и папки 
CHUSER="stfadmin"
CHGROUP="users"

SCRIPT_DIR=$(pwd)
# список файлов и папок исключаемых на удаление 
EXCLUDE_LIST="*.ini|stf-client.ini|stf-playback.ini|VarpGM1.json|themes|assurelog|debuglog"

PROJECT_DIR="/opt/"
PROJECT="stf-client"

if [ "${SCRIPT_DIR}" = "${PROJECT_DIR}${PROJECT}" ]; then
    echo "Скрипт обновления клиента не должен запускаться из папки клиента ${PROJECT_DIR}${PROJECT} "
    exit 1
fi

__update_stf-client () {
tmp_dir=$(mktemp -d -t ${PROJECT}-XXXXX)
echo "created: $tmp_dir"

if [[ -d "${PROJECT_DIR}${PROJECT}" ]]; then 
    cd ${PROJECT_DIR}${PROJECT}
    ls | grep -Ev "${EXCLUDE_LIST}" | xargs -I{} rm -rv {}
    # rm -v !("*.ini" | "stf-client.ini" | "stf-playback.ini" | "VarpGM1.json" | "themes" | "assurelog" | "debuglog")
    # find . -type f -not \( -name 'debuglog' -or -name 'stf-playback.ini' \) -delete
    echo "move file to $tmp_dir"
    sleep 5
    mv * $tmp_dir
fi
cd ${SCRIPT_DIR}
if [[ "$(ls *.7z > /dev/null 2>&1 && echo 0 || echo 1)" == "0" ]]; then 
    i=$(ls *.7z)
#    export DEBIAN_FRONTEND=noninteractive && apt-get install p7zip-full -y --no-install-recommends
    echo "Разархивация файла 7z x -o ${PROJECT_DIR}${PROJECT} ${i}"
    7z x -y -o${PROJECT_DIR}${PROJECT} ${i}
fi

sleep 5

if [ -d "${PROJECT_DIR}${PROJECT}" ] && [ "$(ls -A "${PROJECT_DIR}${PROJECT}")" ]; then
    echo "Directory exist and not empty"
    echo "copy back file to ${PROJECT_DIR}${PROJECT}"
    cp -rv $tmp_dir/* ${PROJECT_DIR}${PROJECT}/
else
    echo "Directory not exist and empty"
fi

sudo chown -R ${CHUSER}:${CHGROUP} ${PROJECT_DIR}${PROJECT}
sudo chmod 774 -R  ${PROJECT_DIR}${PROJECT}/debuglog
sudo chmod 774 -R  ${PROJECT_DIR}${PROJECT}/assurelog
}

default="N"
echo "WARNING! This will remove:"
echo "        - ${PROJECT_DIR}${PROJECT}"
echo "This will copy to tmp_dir and restore:"
echo "        - ${EXCLUDE_LIST}"
read -p "Вы уверены в том, что хотите обновить ${PROJECT_DIR}${PROJECT} (y/n)?  [default=$default] " answer
: ${answer:=$default}
case "$answer" in
[yY]) echo "Обновление"
    __update_stf-client
      ;;
*)    echo "Отмена";;
esac


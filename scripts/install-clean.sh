#!/bin/bash

# Запуск под sudo 

# Путь для сервиса и таймера 
PATHSYSTEMD="/lib/systemd/system/"
# Путь для конфигурационного файла 
PATHCONFFILE="/etc/tmpfiles.d/"

# Путь директории для очистки 
PATHINCONFFILE="/usr/share/docker.io/reports"
# Имя файла конфигурации
CONFFILE="docker-reports-clean.conf"
# Имя файла сервиса
SERVICEFILE="systemd-docker-reports-clean.service"
# Имя файла таймера
TIMERFILE="systemd-docker-reports-clean.timer"

echo "==============================================================="
echo "create ${SERVICEFILE}"
RESULT=$(sed -e 's|PATHCONFFILE|'${PATHCONFFILE}'|g' \
    -e 's|CONFFILE|'${CONFFILE}'|g' service.template \
    > ${SERVICEFILE} )

echo "copy ${SERVICEFILE}"
cp -rf ${SERVICEFILE} ${PATHSYSTEMD}${SERVICEFILE}

echo "==============================================================="
echo "create ${CONFFILE} with path ${PATHCONFFILE}"

RESULT=$(sed -e 's|PATHINCONFFILE|'${PATHINCONFFILE}'|g' conf.template \
    > ${CONFFILE} )

echo "copy ${CONFFILE}"
cp -rf  ${CONFFILE} ${PATHCONFFILE}${CONFFILE}

echo "==============================================================="
echo "create ${TIMERFILE}"

RESULT=$(sed -n 'p' timer.template \
    > ${TIMERFILE} )

echo "copy ${TIMERFILE}"
cp -rf ${TIMERFILE} ${PATHSYSTEMD}${TIMERFILE}

systemctl daemon-reload
#systemctl enable ${SERVICEFILE}
#systemctl enable ${TIMERFILE}
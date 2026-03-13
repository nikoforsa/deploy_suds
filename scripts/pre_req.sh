#!/bin/bash

echo "Настройка проектной среды"
# передайте первый параметр скрипту для задания файла енвайронмента ENVFILE"
if [[ -f "../.env-astra" ]]; then
	if [[ -z $1 ]]; then
		export ENVFILE=${1:-"../.env-astra"}
	else
		export ENVFILE=${1:-"../.env-astra-play"}
	fi
else	
	echo "Не найден файл переменных проекта по пути ../.env-astra"
fi

if [[ -z "${DOCKERYAML}" ]]; then 
	export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')
fi

echo "use env file ${ENVFILE}"

if [ "${NAME_PROJECT}" == "play" ]; then
	echo "running play mode..."
	KAFKAIPOLD=$(cat ${ENVFILE:-".env-astra"} | grep KAFKA | awk -F"=" '{print $2}')

	FILEHOSTS="/etc/hosts"
	FILETEMPLATESERVICECOMPOSE="docker-compose.template"
	KAFKAIP=$(grep -iE 'KAFKAIP' ${ENVFILE:-".env-astra-play"} | cut -d '=' -f2 )
	#echo ${KAFKAIP}
	HOSTNAME=$(hostname -s)
	HOSTS="${KAFKAIP} ${HOSTNAME} kafka1 zk1 db kafka-gui zoonavigator"

	RESULT=$(sed -i '/kafka1/d' ${FILEHOSTS})

	#grep ${KAFKAIP} ${FILEHOSTS} > /dev/null 2>&1 && echo 0 || echo 1
	#> /dev/null 2>&1 && echo 0 || echo 1)" == "0"
	if [  $(grep ${KAFKAIP} ${FILEHOSTS} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then 
        echo  "Added to ${FILEHOSTS}"
        echo  "└─ ${HOSTS}"
	fi

        RESULT=$(sed -e 's|KAFKAIP|'${KAFKAIP}'|g' ../zookeeper/startup_play/zoo_stf.config.template \
                > ../zookeeper/startup_play/zoo_stf.config )

else
    echo "--------------------------------------------------------------------------------"
	echo "running product mode..."
	FILEHOSTS="/etc/hosts"
	FILETEMPLATESERVICECOMPOSE="docker-compose.template"
	KAFKAIP=$(grep -iE 'KAFKAIP' ${ENVFILE:-".env-astra"} | cut -d '=' -f2 )
	#echo ${KAFKAIP}
	HOSTNAME=$(hostname -s)
	HOSTS="${KAFKAIP} ${HOSTNAME} kafka1 zk1 db kafka-gui zoonavigator"

	RESULT=$(sed -i '/kafka1/d' ${FILEHOSTS})
	#grep ${KAFKAIP} ${FILEHOSTS} > /dev/null 2>&1 && echo 0 || echo 1
	#> /dev/null 2>&1 && echo 0 || echo 1)" == "0"
	if [  $(grep ${KAFKAIP} ${FILEHOSTS} > /dev/null 2>&1 && echo 0 || echo 1) == "1" ]; then 
        echo  "Added to ${FILEHOSTS}"
        echo  "└─ ${HOSTS}"
	fi

	echo "create docker-compose.service"
    echo "--------------------------------------------------------------------------------"
	echo $USERNAME
    TMPBASEENV=$(basename ${ENVFILE})
    RESULT=$(sed -e 's|PATH_ENV|'$PROJECTFOLDER'/'$TMPBASEENV'|g' \
            -e 's|PATH_WORK|'$PROJECTFOLDER'|g' \
            -e 's|USERNAME|'$USERNAME'|g' \
            -e 's|ENVFILE|'$TMPBASEENV'|g' ./${FILETEMPLATESERVICECOMPOSE} \
            >  docker-compose.service )
	
	#($(sed 's|PATH_ENV|'$(pwd)'/'${ENVFILE:-".env-astra"}'|g' ${FILETEMPLATESERVICECOMPOSE}) | $(sed 's|PATH_WORK|'$(pwd)'|g' ${FILETEMPLATESERVICECOMPOSE}) | $(sed 's|ENVFILE|'${ENVFILE:-".env-astra"}'|g' ${FILETEMPLATESERVICECOMPOSE})) | tee docker-compose.service

	echo "copy docker-compose.service to systemd"
	cp -rf docker-compose.service /etc/systemd/system/docker-compose.service

	systemctl daemon-reload
	systemctl enable docker-compose.service
	#systemctl start docker-compose.service
    echo "--------------------------------------------------------------------------------"

	chmod +x set_dir.sh && ./set_dir.sh
fi
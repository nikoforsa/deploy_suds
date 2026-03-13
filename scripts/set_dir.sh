#!/bin/bash
echo "Настройка директорий проекта, передайте первый параметр скрипту для задания файла енвайронмента ENVFILE"
if [[ -z $1 ]]; then
	export ENVFILE=${1:-"../.env-astra"}
else
	export ENVFILE=${1:-"../.env-astra-play"}
fi

if [[ -z "${DOCKERYAML}" ]]; then 
	export $(grep -v '^#' ${ENVFILE} | xargs -d '\n')
fi

echo "use env file ${ENVFILE}"

# Create directory for stf-service
declare -a LISTSRV=$(docker-compose -f ../${DOCKERYAML} config --no-interpolate --service | grep stf | tr '\n' ',' | sed 's/,$//' )

if [ "${NAME_PROJECT}" == "play" ]; then
	echo "set environment directory for play project"
	#export ENVFILE=".env-astra-play"
    # Create directory for Kafka/zookeeper data
    mkdir -p /srv_data/server_kafka1/{data,config,logs}
    mkdir -p /srv/server_zookeper1/{data,config,logs}
    # Make sure the user has read and write permissions
    chmod -R 0777 /srv/server_*
    chmod -R 0777 /srv_data/server_*    
    eval mkdir -vp ${LOGSTFFOLDER}/{$LISTSRV}/{debuglog,assurelog}/
    chmod -R 0777 ${LOGSTFFOLDER}
	# Define an array with directory names
	#declare -a directories=("3" "2" "1")
	# Create directories using the array
	#mkdir -p "${directories[@]}"
    #mkdir -p ../stf-targets-server/{debuglog,assurelog}/
    #chmod -R 0777 ../stf-targets-server/{debuglog,assurelog}/
	
else
	echo "set environment directory for production project"
	#export ENVFILE=".env-astra"
    # Create directory for Kafka/zookeeper data
    mkdir -p /srv_data/server_kafka1/{data,config,logs}
    mkdir -p /srv/server_zookeper1/{data,config,logs}
    # Make sure the user has read and write permissions
    chmod -R 0777 /srv_data/server_*
    chmod -R 0777 /srv/server_*
    # Create directory for stf-service
	# declare -a LISTSRV=$(docker-compose -f docker-compose.yaml config --no-interpolate --service | grep stf | tr '\n' ',' | sed 's/,$//' )
    #echo "${LISTSRV}"
    eval mkdir -vp ${LOGSTFFOLDER}/{$LISTSRV}/{debuglog,assurelog}/
    chmod -R 0777 ${LOGSTFFOLDER}
fi
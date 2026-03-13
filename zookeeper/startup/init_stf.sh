#!/bin/sh
# environment
CONFIG_FILE="/setup/zoo_stf.config"
ZOOKEEPER_HOST="zk1:2181"

if [ -f ${CONFIG_FILE} ]; then
    while read -r line
    do

    echo  "${line}" | /opt/bitnami/zookeeper/bin/zkCli.sh -server ${ZOOKEEPER_HOST} 2>/dev/null

    done < "${CONFIG_FILE}"
    mv ${CONFIG_FILE} ${CONFIG_FILE}_
else
    echo "file ${CONFIG_FILE} not found"
fi

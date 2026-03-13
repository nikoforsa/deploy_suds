#!/bin/sh
# environment
CONFIG_FILE="/setup/zoo_stf.config"
ZOOKEEPER_HOST="zk1:2181"

while read -r line
do
    /opt/bitnami/zookeeper/bin/zkCli.sh -server $ZOOKEEPER_HOST $line 

done < "$CONFIG_FILE"
# DETAIL=`zkCli -server "$ZK_HOST:$ZK_PORT" get $i 2>/dev/null | tail -n 1`
#    echo $DETAIL
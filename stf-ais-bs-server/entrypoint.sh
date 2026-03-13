#!/bin/bash

stf_pid=0

function stop_script(){
    # kill stf with SIGTERM
    kill $stf_pid
    # wait for stf to finish it shutdown
    wait $stf_pid
    exit 143
}

trap stop_script SIGTERM SIGINT
# SIGINT SIGQUIT

#--- send sleep into the background, then wait for it
cd /opt/${PROJECT}/
./${PROJECT} &
stf_pid=$!

#--- "wait" will wait until the command you sent to the background terminates, which will be never
#--- "wait" is a bash built-in, so bash can now handle the signals sent by "docker stop"
wait $stf_pid

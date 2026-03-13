#!/usr/bin/bash

if [[ "$(ls *.7z > /dev/null 2>&1 && echo 0 || echo 1)" == "0" ]]; then 
    i=$(ls *.7z)
    export DEBIAN_FRONTEND=noninteractive && apt-get install p7zip-full -y --no-install-recommends
    echo "Разархивация файла 7z x -o /opt/${PROJECT} ${i}"
    7z x -y -o/opt/${PROJECT} ${i}
elif [[ "$(ls *.deb > /dev/null 2>&1 && echo 0 || echo 1)" == "0" ]]; then
    i=$(ls *.deb)
    echo "run dpkg -i ${i}"
    dpkg -i ${i}
fi

# mkdir -p /opt/${PROJECT}/{debuglog,assurelog}/
chown -R ${USERNAME}:${USERNAME} /opt/${PROJECT}/

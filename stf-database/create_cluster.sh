#!/bin/bash

sed -i "s|# ru_RU.UTF-8 UTF-8|ru_RU.UTF-8 UTF-8|g" /etc/locale.gen
locale-gen ru_RU.UTF-8
#localedef -i ru_RU -c -f UTF-8 -A /usr/share/locale/locale.alias ru_RU.UTF-8
#ENV LANG ru_RU.utf8
#pg_dropcluster --stop 11 main
pg_createcluster --locale ru_RU.utf8 --start 11 main

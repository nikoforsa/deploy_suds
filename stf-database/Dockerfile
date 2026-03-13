#FROM postgres:11-bullseye AS base_image
FROM astra_postgres
#ARG POSTGRES_INITDB_ARGS

#COPY ./create_cluster.sh .

#RUN localedef -i ru_RU -c -f UTF-8 -A /usr/share/locale/locale.alias ru_RU.UTF-8
#ENV LANG ru_RU.utf8
#RUN chmod +x ./create_cluster.sh && ./create_cluster.sh 
COPY ./dbscript/ /docker-entrypoint-initdb.d/


#CMD ["/bin/bash" ]
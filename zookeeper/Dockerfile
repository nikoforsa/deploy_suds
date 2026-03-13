FROM zookeeper:3.6.4
USER root
#--no-install-recommends locales ; rm -rf /var/lib/apt/lists/* \
RUN export DEBIAN_FRONTEND=noninteractive && apt-get update; apt-get install -y locales ; rm -rf /var/lib/apt/lists/* \
    && apt-get clean 
#    && export LANG=ru_RU.UTF-8; localedef -i ru_RU -c -f UTF-8 -A /usr/share/locale/locale.alias ru_RU.UTF-8;
#locale-gen ru_RU.UTF-8 && dpkg-reconfigure locales
#RUN localedef -i ru_RU -c -f UTF-8 -A /usr/share/locale/locale.alias ru_RU.UTF-8
# Locale
RUN sed -i -e \
  's/# ru_RU.UTF-8 UTF-8/ru_RU.UTF-8 UTF-8/' /etc/locale.gen \
   && locale-gen

ENV LANG ru_RU.UTF-8
ENV LANGUAGE ru_RU:ru
ENV LC_LANG ru_RU.UTF-8
ENV LC_ALL ru_RU.UTF-8
ENV LANG ru_RU.UTF-8
RUN whoami
WORKDIR /
COPY ./startup/init_stf.sh .
#RUN chmod +x init_stf.sh
#CMD ["/startup/init_stf.sh"]
CMD ["./init_stf.sh"]

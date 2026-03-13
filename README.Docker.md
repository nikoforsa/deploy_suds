# .env-astra

# имя проекта для изоляции запуска проектов друг от друга 
# NAME_PROJECT="stage"
# директория хранения файлов логов 
# LOGSTFFOLDER=/var/log/stf

# файл описания и запуска проекта 
# DOCKERYAML=docker-compose.yaml

# диретория проекта заполняется автоматически при сборке проекта 
# PROJECTFOLDER=/srv/deploy

# указать сетевой путь NFS к базовым образам проекта находится в файле .env-astra
# NFSSHARE=192.168.16.11:/home/stfadmin/deploy/image

# переменная указывающая типа хранения данных кафки 
# REMOTENAS=false
# nfs шара kafka если REMOTENAS=true
# NFSSHAREKAFKA=192.168.16.11:/srv_data/

###### stage1
# Building and running your application
# Скачать систему развертывания из гит репозитория 
# Назначить права для папок и файлов скриптов в директории проекта 
find . -type d -exec chmod 755 {} \;
find . -type f -exec chmod 644 {} \;
find . -type f -name "*.sh" -exec chmod 755 {} \;
# в случае необходимости назначить права на файлы текущему пользователю, имя подсмотреть можно whoami(!!!не root!!!)
chown -R currentuser:currentuser ./

###### stage2
# скрипт установки и настройки докер системы
# первый запуск без sudo устанавливает в файл env пользователя системы
./install.sh 
# второй запуск 
sudo ./install.sh 
# ожидаем установку , перезагружаем ОС

###### stage3
# установить переменные среды NAME_PROJECT в файле .env-astra 
# переменная NAME_PROJECT="stage" задает префикс этапа сборки для образов [stage]_stf-ais-server
# независимо от текущей папки образа при сборке будут именоваться префиксом
# эта переменная используется для создания файла сервиса docker-compose.service
# при необходимости установить переменную USERNAME текущее имя пользователя whoami
# запустить скрипт, выбрать - Сборка проекта(инженеры) 
# сборка - собирает образа для запуска приложений, шаблоны образов должны лежать в папке image ввиде архивов tar, архивы или deb пакеты приложений в соответствующих папках сервисов
./deploy.sh 

# Для обновления образа сборки проекта нужно:
# 1. забрать образ с хранилища в примеру build-astra-product.tar и положить в папку проекта image/
# 2. в файле .env-astra прописать переменные(если образ тегированый - указать тэг BASE_IMAGE=build-astra-product:1.0.0)
# BASE_IMAGE=build-astra-product
# IMAGE_APP=build-astra-product
# 3. build
# 4. start

###### stage4
# после успешной сборки шаг - запуск проекта 
./deploy.sh 

# Добавлен параметр REMOTENAS=true в файл .env-astra
# true - использовать внешнее сетевое хранилище для кафки 
# false - использовать локальныедиск для кафки 

###### stage4
# перезагрузить ОС, проверить автостарт запущеныхх приложений 

# сервис типа oneshot создается из шаблона скриптом deploy на этапе сборки, привязан в докер сервису, для контроля запуска всего стека приложений 
# sudo systemctl enable docker-compose.service
# sudo systemctl start docker-compose.service

# sudo astra-mic-control disable
# /usr/share/docker.io/db-oval.xml

# docker run --name my-postgres-container -e POSTGRES_USER=myuser -e POSTGRES_PASSWORD=mypassword -e POSTGRES_DB=mydatabase -d postgres

# dump container 
# privileged: true
# file /entrypoint.sh added 
# echo '/tmp/core.%h.%e.%t' > /proc/sys/kernel/core_pattern
# ulimit -c unlimited
# volume:
# - ./stf-targets-server/coredumps:/tmp

# на всех серверах где запускается docker нужно настроить очистку папки /usr/share/docker.io/reports/
# по той же инструкции с дампами 

# deb file:///media/cdrom 1.7_x86-64 contrib main non-free


#        KAFKA_KRAFT_CLUSTER_ID: 'xxx'
#    healthcheck:
#        test: kafka-topics.sh --bootstrap-server kafka-broker:29092 --list
#    healthcheck:
#      test: ["CMD-SHELL", "echo 'test-message' | kafka-console-producer.sh --broker-list localhost:9092 --topic health-check-topic && kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic health-check-topic --from-beginning --max-messages 1 | grep 'test-message'"]
#      interval: 15s
#      timeout: 10s
#      retries: 3

# Для максимально быстрого восстановления кафки после падения выставить в yaml для кафки параметр 
# KAFKA_CFG_NUM_RECOVERY_THREADS_PER_DATA_DIR: 10
# где число - это количество потоков, обычно ставят 1 еденица один процессор 

# перезапуск сервиса(ов) с обновлением конфигурации через командную строку
# docker-compose --env-file .env-astra --project-name NAME-PROJECT up -d SERVICE-NAME
# где SERVICE-NAME имя сервиса описанного в yaml файле

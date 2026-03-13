echo
echo -e "Проигрывание архива SITRAFFIC"
echo -e "Перед запуском проекта обязательная сборка"
echo -e "Сборка запускает zookeeper и удаляет параметр log.retention.ms для брокера кафки"
echo -e "и после запуска проекта применяет KAFKA_CFG_LOG_RETENTION_MS указанный в docker-compose-play.yaml"
echo -e ""

# файлы необходимые проекту для запуска плэйбэка
# ./zookeeper/startup_play/zoo_stf.config.template
# ./.env-astra-play
# ./pre_req.sh
# ./play_data.sh
# ./docker-compose-zookeeper.yaml
# ./docker-compose-play.yaml

# контейнеры запуска
# stf-targets-server
# database
# zookeeper
# zookeeper-setup
# kafka
# kafka-gui
# zoonavigator

1. 
# Запуск плэйбека архива
# выбрать нужную дату архива пример
# ├── 202509160000
# ├── 202509170000
# ├── 202509260000
# ├── 202509280000
# └── 202509290000
2.
# в файл .env-astra-play добавить NFSSHARE 
# сетевой путь NFS к базовым образам проекта пример
# NFSSHARE=192.168.10.14:/home/stfadmin/distr/image
# проверить доступ к ресурсу можно командой 
# showmount -e 192.168.10.14 

# указать ип адрес сервера на котором будет запускаться плэйбэк 
# KAFKAIP=10.191.41.65
# ZKIP=10.191.41.65
3. 
# Обязательно запустить ./play_data.sh в режиме 1) Сборка проекта(инженеры)
# если не произвести сборку то параметр log.retention хранящийся в zookeeper для брокера удалит архивные данные 
# set  /config/brokers/0 '{"version":1,"config":{"log.retention.ms":"157680000000"}}'
# 
4. 
# Запустить проект с архивом ./play_data.sh 2) Запуск проекта
5. 
# Настроить клиента для проигрывания архивных данных

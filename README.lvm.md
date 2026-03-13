# umount /dev/VolGroup/LogVol01

Выполняем проверку файловой системы тома:

# fsck.ext4 /dev/VolGroup/LogVol01

Команда должна пройти без ошибок.

Выполняем проверку на наличие ошибок (-f - force):

# e2fsck -f /dev/VolGroup/LogVol01

Сначала уменьшаем размер файловой системы тома:

resize2fs -p /dev/VolGroup/LogVol01 30G

Внимание: здесь "30G" - это размер, который мы хотим задать для файловой системы, а не на который мы хотим уменьшить файловую систему.

И только после этого изменяем размер тома LVM:

# lvreduce -L 30G /dev/VolGroup/LogVol01

lvextend -l +10%FREE /dev/mapper/vg_data_kafka-lv_data_kafka
e2fsck -f /dev/mapper/vg_data_kafka-lv_data_kafka
fsck.ext4 -fv /dev/mapper/vg_data_kafka-lv_data_kafka

#!/bin/bash

pvcreate /dev/sdc
# просмотр pvs or pvdisplay
vgcreate vg_data_kafka /dev/sdc
# просмотр vgs or vgdisplay vg_data_kafka
lvcreate -l 70%FREE -n lv_data_kafka vg_data_kafka
# просмотр lvs or lvdisplay
mkfs.ext4 /dev/vg_data_kafka/lv_data_kafka

# Для раздельного хранения конфигурации и данных кафки создать второй lvm 
# CONFIGFSDATAVOLUME="/dev/vg_stf_cfg/lv_stf_cfg"
sudo pvcreate /dev/sdb
# sudo pvs or pvdisplay
sudo vgcreate vg_stf_cfg /dev/sdb
# sudo vgs or vgdisplay vg_stf_cfg
sudo lvcreate -l 70%FREE -n lv_stf_cfg vg_stf_cfg
# sudo lvs or lvdisplay
sudo mkfs.ext4 /dev/vg_stf_cfg/lv_stf_cfg


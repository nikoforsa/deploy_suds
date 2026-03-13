#!/bin/sh

dcleanup(){
    # docker buildx prune -f --filter since=24h
    # docker buildx prune -f --keep-storage=5gb
    # docker rm $(docker ps --filter status=exited -q )
    # docker rmi $(docker images --filter dangling=true -q )
    # WARNING! This will remove all images without at least one container associated to them.
    # Are you sure you want to continue? [y/N] y
    #docker rmi $(docker images --filter "dangling=true" -q --no-trunc)
    docker image prune -af
    docker system df 
}

dcleanup_more24h(){
    # docker buildx prune -f --filter since=24h
    # docker buildx prune -f --keep-storage=5gb
    # docker rm $(docker ps --filter status=exited -q )
    # docker rmi $(docker images --filter dangling=true -q )
    docker system prune --filter "until=24h"
    # WARNING! This will remove all images without at least one container associated to them.
    # Are you sure you want to continue? [y/N] y
    # docker image prune -af
    docker system df 
}

default="N"
echo "WARNING! This will remove:"
echo "        - all stopped containers"
echo "        - all networks not used by at least one container"
echo "        - all volumes not used by at least one container"
echo "        - all dangling images"
echo "        - all build cache"
read -p "Вы совершенно уверены в том, что желаете провести очистку (y/n)?  [default=$default] " answer
: ${answer:=$default}
case "$answer" in
[yY]) echo "Удаление"
	dcleanup
      ;;
*)    echo "Отмена";;
esac

dcleanup(){
    docker system df 
    docker ps -qa --no-trunc --filter "status=exited" | ForEach-Object -Process {docker rm -f $_}
    docker images --filter "dangling=true" -q --no-trunc | ForEach-Object -process {docker rmi -f $_}
    docker buildx prune -f --filter since=24h
    docker buildx prune -f --keep-storage=15gb
}

dcleanup
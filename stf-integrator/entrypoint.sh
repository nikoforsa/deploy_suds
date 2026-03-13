#!/usr/bin/bash
# uncomment for enable coredump example: 
# echo '/tmp/core.%h.%e.%t' > /proc/sys/kernel/core_pattern
# ulimit -c unlimited

cd /opt/${PROJECT}/
./${PROJECT} c

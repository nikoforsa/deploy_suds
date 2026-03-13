ARG BASE_IMAGE=build-astra-gtk
FROM ${BASE_IMAGE} AS base_image

ARG DISTROS
ARG PROJECT
ENV PROJECT=${PROJECT}
COPY ./${DISTROS}/ .
COPY ./install.sh .
#RUN dpkg -i *.deb
RUN chmod +x install.sh &&  ./install.sh
WORKDIR /
COPY ./entrypoint.sh .
RUN chmod +x ./entrypoint.sh
ENTRYPOINT [ "./entrypoint.sh" ]
#CMD ["/bin/bash" ]
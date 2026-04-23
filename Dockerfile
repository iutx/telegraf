FROM registry.erda.cloud/erda-x/golang:1.17-buster-archive AS build
 
RUN apt-get update && apt-get -y install libpcap-dev

COPY . /root/build
WORKDIR /root/build

RUN make telegraf

FROM registry.erda.cloud/retag/kylin:v10-sp3-2403

WORKDIR /app
RUN mkdir -p /app/conf && dnf -y install sysstat ntp libpcap libpcap-devel
RUN useradd -U -m -s /bin/bash dice

COPY --from=build /root/build/telegraf /app/
COPY --from=build /root/build/conf /app/conf
COPY --from=build /root/build/exec_scripts /app/exec_scripts
COPY --from=build /root/build/entrypoint.sh /app/

CMD ["./entrypoint.sh"]

FROM alpine:latest@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS base

RUN apk upgrade --no-cache \
&& apk add --no-cache ca-certificates-bundle \
&& addgroup -g 30523 -S app \
&& adduser -u 30523 -D -S -G app -s /sbin/nologin app

# final image does not contain busybox/shell, only the binary and CA certificates
FROM scratch

WORKDIR /app/

COPY --from=base /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=base /etc/passwd /etc/passwd
COPY --from=base /etc/group /etc/group
COPY ./aks-node-termination-handler /app/aks-node-termination-handler

USER 30523

ENTRYPOINT [ "/app/aks-node-termination-handler" ]

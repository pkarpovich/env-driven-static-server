FROM joseluisq/static-web-server:2.44.4-alpine

# Images built on this one COPY the app into /public as root, and inject-env-vars.sh edits index.html there,
# so it cannot run as the upstream non-root sws user.
USER root

ENV SERVER_ROOT=/public
ENV SERVER_CONFIG_FILE=/etc/sws.toml

COPY ./sws.toml /etc/sws.toml
COPY ./inject-env-vars.sh /inject-env-vars.sh
RUN chmod +x /inject-env-vars.sh

ENTRYPOINT ["/inject-env-vars.sh"]
CMD ["static-web-server"]
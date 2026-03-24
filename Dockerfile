FROM codership/mysql-galera:8.0.42

USER root

RUN dnf install -y keepalived gettext && dnf clean all

RUN mkdir -p /run/keepalived && chmod 777 /run/keepalived && chmod 777 /run

COPY keepalived.conf.tpl /etc/keepalived/keepalived.conf.tpl
RUN chown mysql:mysql /etc/keepalived/keepalived.conf.tpl

COPY --chmod=755 docker-entrypoint.sh /docker-entrypoint-vrrp.sh

ENTRYPOINT ["/docker-entrypoint-vrrp.sh"]
CMD ["mysqld"]

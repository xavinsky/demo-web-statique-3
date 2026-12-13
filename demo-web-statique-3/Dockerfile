FROM nginxinc/nginx-unprivileged:1.29-alpine
# Reconnaît les images du projet, pour que uninstall.sh ne retire qu'elles.
LABEL xmdevseed.project="demo-web-statique-3"
COPY site /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=10s CMD wget -q -O /dev/null http://127.0.0.1:8080/health

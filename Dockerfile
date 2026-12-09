FROM nginx:latest

RUN apt update
RUN apt -y install iputils-ping curl

RUN cat <<'EOF' > /etc/nginx/nginx.conf
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log notice;
pid /var/run/nginx.pid;

events {
    worker_connections 1024;
}

stream {
    upstream wordpress_backend {
        server webserver:80;
    }

    server {
        listen 8080;
        proxy_pass wordpress_backend;
    }
}
EOF

EXPOSE 8080
ENTRYPOINT ["nginx", "-g", "daemon off;"]
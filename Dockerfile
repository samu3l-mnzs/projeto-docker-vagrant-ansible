FROM nginx:latest

RUN apt-get update && \
    apt-get install -y --no-install-recommends iputils-ping curl && \
    rm -rf /var/lib/apt/lists/*

RUN printf 'user nginx;\nworker_processes auto;\nerror_log /var/log/nginx/error.log notice;\npid /var/run/nginx.pid;\n\nevents {\n    worker_connections 1024;\n}\n\nstream {\n    upstream wordpress_backend {\n        server webserver:80;\n    }\n\n    server {\n        listen 8080;\n        proxy_pass wordpress_backend;\n    }\n}\n' > /etc/nginx/nginx.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
ARG version="latest"
FROM nginx:${version}

LABEL maintainer="Peterson MOUANDA"

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

RUN rm -rf /usr/share/nginx/html/* \
    && git clone --depth 1 https://github.com/diranetafen/static-website-example.git /tmp/site \
    && cp -r /tmp/site/. /usr/share/nginx/html/ \
    && rm -rf /tmp/site /usr/share/nginx/html/.git

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
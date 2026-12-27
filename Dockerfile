# Person Controller
# Base image: Ubuntu 22.04, Java 8 (headless JRE), mitmproxy and the RESTgym infrastructure (see infrastructure/api/Dockerfile)
FROM restgym/api-base:java8

# MongoDB 7.0 (started by entrypoint.sh), from the repository of MongoDB. Every package is pinned
# to its version, since the repository serves all of them and mongodb-org would install the latest otherwise
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl gnupg \
    && curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg \
    && echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" > /etc/apt/sources.list.d/mongodb-org-7.0.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        mongodb-org=7.0.43 mongodb-org-database=7.0.43 mongodb-org-server=7.0.43 mongodb-org-mongos=7.0.43 \
        mongodb-org-shell=7.0.43 mongodb-org-tools=7.0.43 mongodb-org-database-tools-extra=7.0.43 \
        mongodb-mongosh=2.13.0 mongodb-database-tools=100.19.1 \
    && rm -rf /var/lib/apt/lists/*

# The API: its executable, its specifications and scripts
COPY ./apis/person-controller/ /api/

# The classes of the API, extracted from its executable to compute the code coverage
RUN python3 /infrastructure/api/extract-classes.py com.mongodb.starter

# Data directory of MongoDB
RUN mkdir -p /database

# Startup script (in /api): starts the API, the collection of code coverage and the proxy (see infrastructure/api/restgym-api.sh)
ENTRYPOINT ["bash", "/api/entrypoint.sh"]

#!/usr/bin/env bash
# Starts Person Controller in RESTgym: see /infrastructure/api/restgym-api.sh

source /infrastructure/api/restgym-api.sh

# MongoDB, as a replica set with one node: the operations on several persons (POST, PUT and DELETE /api/persons, and
# DELETE /api/persons/{ids}) use transactions, which a standalone MongoDB does not support (they would always answer 500)
restgym_start_service MongoDB mongod --dbpath /database --replSet rs0 --bind_ip 127.0.0.1
restgym_wait_for_port MongoDB 27017
mongosh --quiet --eval 'rs.initiate({_id: "rs0", members: [{_id: 0, host: "127.0.0.1:27017"}]})' \
    || restgym_fail "Could not initialize the replica set of MongoDB."
restgym_wait_until MongoDB mongosh --quiet --eval 'if (!db.hello().isWritablePrimary) quit(1)'

# OmitStackTraceInFastThrow is disabled, since Java omits the message and the stack trace of an exception thrown many times: the
# same failure would look different during a run
restgym_run_api 8080 \
    java -javaagent:/infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar=includes=*,output=tcpserver,port=12345,address=127.0.0.1 \
        -XX:-OmitStackTraceInFastThrow \
        -Dfile.encoding=UTF-8 \
        -jar /api/person-controller-api.jar

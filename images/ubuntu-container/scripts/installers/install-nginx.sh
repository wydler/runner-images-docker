#!/bin/bash -e

apt-get install nginx
invoke_tests "WebServers" "Nginx"

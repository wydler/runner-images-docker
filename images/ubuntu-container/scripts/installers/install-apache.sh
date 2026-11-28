#!/bin/bash -e

apt-get install apache2
invoke_tests "WebServers" "Apache"

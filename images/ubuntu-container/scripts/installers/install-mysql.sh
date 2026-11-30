#!/bin/bash -e

MYSQL_ROOT_PASSWORD=root
echo "mysql-server mysql-server/root_password password $MYSQL_ROOT_PASSWORD" | debconf-set-selections
echo "mysql-server mysql-server/root_password_again password $MYSQL_ROOT_PASSWORD" | debconf-set-selections

export ACCEPT_EULA=Y
apt-get install mysql-client
apt-get install mysql-server
apt-get install libmysqlclient-dev

invoke_tests "Databases" "MySQL"

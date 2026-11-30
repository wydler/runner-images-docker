#!/bin/bash
set -euo pipefail

database="${1:?Specify mysql or postgresql}"

case "$database" in
    postgresql)
        read -r pg_version pg_cluster pg_port < <(pg_lsclusters --no-header | awk 'NR == 1 { print $1, $2, $3 }')
        if [[ -z "${pg_version:-}" || -z "${pg_cluster:-}" || -z "${pg_port:-}" ]]; then
            echo "No PostgreSQL cluster was initialized" >&2
            exit 1
        fi

        pg_ctlcluster --skip-systemctl-redirect "$pg_version" "$pg_cluster" start
        cleanup() {
            pg_ctlcluster --skip-systemctl-redirect "$pg_version" "$pg_cluster" stop
        }
        trap cleanup EXIT

        for attempt in $(seq 1 30); do
            if pg_isready -h /var/run/postgresql -p "$pg_port" >/dev/null; then
                runuser -u postgres -- psql -h /var/run/postgresql -p "$pg_port" -d postgres -tAc 'SELECT 1' | grep -qx 1
                echo "PostgreSQL accepted a query"
                exit 0
            fi
            sleep 1
        done
        echo "PostgreSQL did not become ready" >&2
        exit 1
        ;;
    mysql)
        mkdir -p /run/mysqld
        chown mysql:mysql /run/mysqld
        mysqld --user=mysql --daemonize --pid-file=/run/mysqld/mysqld.pid

        cleanup() {
            if mysqladmin --user=root --password=root ping >/dev/null 2>&1; then
                mysqladmin --user=root --password=root shutdown
            elif [[ -s /run/mysqld/mysqld.pid ]]; then
                kill "$(cat /run/mysqld/mysqld.pid)" 2>/dev/null || true
            fi
        }
        trap cleanup EXIT

        mysql_ready=false
        for attempt in $(seq 1 30); do
            if mysqladmin --user=root --password=root ping >/dev/null 2>&1; then
                mysql_ready=true
                break
            fi
            sleep 1
        done
        if [[ "$mysql_ready" != "true" ]]; then
            if [[ -f /var/log/mysql/error.log ]]; then
                cat /var/log/mysql/error.log >&2
            fi
            echo "MySQL did not become ready" >&2
            exit 1
        fi

        root_passwordless=$(mysql --silent --skip-column-names --host=localhost --user=root --password=root \
            --execute="SELECT COUNT(*) FROM mysql.user WHERE user='root' AND authentication_string IS NULL;")
        [[ "$root_passwordless" -eq 0 ]]
        mysql --user=root --password=root --execute='CREATE DATABASE smoke_test'
        mysql --user=root --password=root --execute='DROP DATABASE smoke_test'
        echo "MySQL accepted queries and database create/drop"
        ;;
    *)
        echo "Unsupported database: ${database}" >&2
        exit 2
        ;;
esac

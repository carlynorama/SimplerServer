# SimplerServer
Hummingbird server framework project

Based on tutorial found here: https://docs.hummingbird.codes/2.0/tutorials/todos/


TODO:
Persistence
- https://docs.hummingbird.codes/2.0/tutorials/hummingbird/todos-4-postgres

brew install postgresql
brew services restart postgresql

https://stackoverflow.com/questions/69754628/psql-error-connection-to-server-on-socket-tmp-s-pgsql-5432-failed-no-such

pgrep -l postgres
brew services start postgresql
pgrep -l postgres

```bash
psql postgres
#psql (14.10 (Homebrew))
#Type "help" for help.


postgres=# create database hummingbird;
#CREATE DATABASE
postgres=# \c hummingbird
# You are now connected to database "hummingbird" as user $USER.
hummingbird=# create role todos createrole login password 'todos';
# CREATE ROLE
hummingbird=# \q
```

TODO: https://swiftpackageindex.com/swift-server/swift-service-lifecycle/main/documentation/servicelifecycle
# SimplerServer
Hummingbird server framework project

Based on tutorial(s) found here: 
- https://docs.hummingbird.codes/2.0/tutorials/todos/
- https://docs.hummingbird.codes/2.0/tutorials/hummingbird/todos-4-postgres
- https://swiftonserver.com/using-openapi-with-hummingbird/


## Postgres Notes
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


## Testing Notes

curl --header "Content-Type: application/json" \
  --request POST \
  --data '{"x":"12","y":"55"}' \
  http://localhost:8080/tile

curl -i -X POST localhost:8080/tile -d'{"x":12,"y":55}'
curl -i 'http://localhost:8080/tile?x=36&y=78'

curl -i -X POST 'localhost:8080/mosaic?x=12&y=50'
curl -i -X POST localhost:8080/mosaic -d'{"x":12,"y":55}' -H 'Content-Type: application/json'

curl -i -X POST 'http://localhost:8080/mosaic?x=36&y=78' -H 'Content-Type: application/x-www-form-urlencoded'

curl -i -X POST 'http://localhost:8080/mosaic' -H 'Content-Type: application/x-www-form-urlencoded' --data-raw 'x=36&y=78'

curl -i -X POST localhost:8080/todos -d'{"title": "Read chapter on testing applications"}'

curl -i -X POST localhost:8080/turnips/poke

curl -i http://localhost:8080/turnips/meditate
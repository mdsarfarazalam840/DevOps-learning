# build & run
docker compose up --build -d

# view logs
docker compose logs -f app

# test endpoints (from host)
curl http://localhost:3000/health
curl -X POST -H "Content-Type: application/json" -d '{"name":"Alice","email":"a@ex.com"}' http://localhost:3000/users
curl http://localhost:3000/users

# stop & remove
docker compose down


#Build Image locally
docker build -t yourdockerhubuser/node-docker-app:1.0.0 .

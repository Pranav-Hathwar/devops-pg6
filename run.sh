(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg6" ]; then
  [ -d devops-pg6 ] || git clone https://github.com/Pranav-Hathwar/devops-pg6.git
  cd devops-pg6
fi
docker build -t p6 .
owner=${GHCR_USER:-pranav-hathwar}
docker tag p6 "ghcr.io/$owner/p6:latest"
if [ -n "$GHCR_TOKEN" ]; then
  echo "$GHCR_TOKEN" | docker login ghcr.io -u "$owner" --password-stdin
  docker push "ghcr.io/$owner/p6:latest"
else
  echo "Skipping the push to ghcr.io because GHCR_TOKEN is not set"
fi
docker rm -f devops-pg6 >/dev/null 2>&1 || true
port=3000
while ss -ltn | grep -q ":$port "; do port=$((port+1)); done
docker run -d --name devops-pg6 -p "$port:3000" p6 node index.js
docker ps --filter name=devops-pg6
echo
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "http://localhost:$port" 2>/dev/null
echo
echo "Program 6 is running at http://localhost:$port"
echo "Stop it with: docker rm -f devops-pg6"
)

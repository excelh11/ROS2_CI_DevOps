#!/bin/bash
# Ubuntu 24.04에 Docker Engine + Compose + NVIDIA Container Toolkit을 설치합니다.
# 실행: bash tools/install_docker.sh   (중간에 sudo 비밀번호를 물어봅니다)
set -e

echo "== 1/4 Docker 공식 저장소 등록 =="
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

echo "== 2/4 Docker 설치 =="
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker "$USER"          # sudo 없이 docker 명령을 쓰기 위해 docker 그룹에 추가

if command -v nvidia-smi > /dev/null; then
  echo "== 3/4 NVIDIA Container Toolkit 설치 (GPU를 컨테이너에서 쓰기) =="
  curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor --yes -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
  curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list > /dev/null
  sudo apt-get update
  sudo apt-get install -y nvidia-container-toolkit
  sudo nvidia-ctk runtime configure --runtime=docker
  sudo systemctl restart docker
else
  echo "== 3/4 NVIDIA GPU가 없어 GPU 도구는 건너뜁니다 =="
fi

echo "== 4/4 확인 =="
sudo docker --version
sudo docker compose version
echo
echo "설치 완료. 현재 터미널에서 newgrp docker 를 실행한 뒤 docker run hello-world 로 확인하세요."

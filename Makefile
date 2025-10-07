NAME = inception

COMPOSE_FILE = ./srcs/docker-compose.yml

DOCKER_COMPOSE = docker compose -f $(COMPOSE_FILE)


# ----------------------------------------------------------------------------------------------------------------------------------- #


all : up

up :
	mkdir -p /home/jchen/data/html /home/jchen/data/mysql
	$(DOCKER_COMPOSE) up -d --build

down :
	$(DOCKER_COMPOSE) down

clean :
	$(DOCKER_COMPOSE) down -v --rmi all --remove-orphans

fclean : clean
	sudo rm -rf /home/jchen/data/html /home/jchen/data/mysql

logs :
	$(DOCKER_COMPOSE) logs

re : fclean
	mkdir -p /home/jchen/data/html /home/jchen/data/mysql
	$(DOCKER_COMPOSE) build --no-cache
	$(DOCKER_COMPOSE) up -d


.PHONY : all up down clean fclean logs re
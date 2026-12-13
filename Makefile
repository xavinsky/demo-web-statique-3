# Commandes du projet demo-web-statique-3.
-include .env
export

PYTHON ?= python3

.DEFAULT_GOAL := help

WORD_TARGETS :=
# « make run-local -- sayhello » : les mots qui suivent ces cibles sont leurs paramètres.
RUN_MODE := $(filter $(firstword $(MAKECMDGOALS)),$(WORD_TARGETS))
ifneq ($(RUN_MODE),)
MAKEFLAGS += --silent --no-builtin-rules
# Sans ce contrôle, « --name=Ada » serait lu comme une variable et disparaîtrait sans rien dire.
ifneq ($(origin ARGS),command line)
ifneq ($(filter -%,$(MAKEOVERRIDES)),)
$(error écrire « --option valeur » et non « --option=valeur »)
endif
endif
# Chaque mot est mis entre apostrophes pour le shell ; sans mot, l'aide s'affiche.
ARGS ?= $(or $(foreach word,$(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS)),'$(subst ','\'',$(word))'),--help)
# Ces mots ne sont pas des cibles.
%:
	@:
endif

# Absentes pendant un appel à paramètres, pour qu'un mot comme « test » ne les exécute pas.
ifeq ($(RUN_MODE),)
.PHONY: help deps-install test-all test-lint test-unit test-func

help: ## afficher cette liste
	@echo "Commandes de demo-web-statique-3 :"
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { group = $$1; sub(/-.*/, "", group); \
		if (!(group in lines)) order[++count] = group; \
		lines[group] = lines[group] sprintf("  make %-28s %s\n", $$1, $$2) } \
		END { for (i = 1; i <= count; i++) printf "%s%s", (i > 1 ? "\n" : ""), lines[order[i]] }' Makefile

deps-install:   ## installer les dépendances
	@echo "Rien à installer : bibliothèque standard seule."

test-all: test-lint test-unit test-func ## tout vérifier : contrôle, tests unitaires et fonctionnels

test-lint:   ## contrôler le code
	cd demo-web-statique-3 && $(PYTHON) check.py

test-unit:    ## lancer les tests unitaires
	cd demo-web-statique-3 && $(PYTHON) -m unittest discover -s tests -t .

test-func:    ## lancer les tests fonctionnels
	cd demo-web-statique-3 && $(PYTHON) -m unittest discover -s tests_func -t .
endif


.PHONY: run-local

run-local:   ## lancer l'application en local, sur le port PORT (8000 par défaut)
	cd demo-web-statique-3 && $(PYTHON) -m http.server "$${PORT:-8000}" --bind 127.0.0.1 --directory site

.PHONY: image-build

image-build:  ## construire l'image
	docker build -t demo-web-statique-3 demo-web-statique-3

.PHONY: run-docker

run-docker: image-build ## lancer l'application dans un conteneur, sur le port PORT (8000 par défaut)
	docker run --rm --init -p "127.0.0.1:$${PORT:-8000}:8080" demo-web-statique-3

ifeq ($(RUN_MODE),)
.PHONY: gh-pages-status gh-pages-enable gh-pages-disable

gh-pages-status: ## donner l'adresse du site publié sur GitHub Pages
	deploy/publish/pages.sh status

gh-pages-enable: ## publier le site sur GitHub Pages, après confirmation
	deploy/publish/pages.sh enable

gh-pages-disable: ## retirer le site de GitHub Pages, après confirmation
	deploy/publish/pages.sh disable
endif

ifeq ($(RUN_MODE),)
.PHONY: gh-auth gh-access-check gh-access-grant

gh-auth: ## se connecter à GitHub, ou montrer le compte connecté
	deploy/github/access.sh auth

gh-access-check: ## vérifier les droits de gh sur GitHub
	deploy/github/access.sh check

gh-access-grant: ## accorder les droits de gh qui manquent
	deploy/github/access.sh grant
endif

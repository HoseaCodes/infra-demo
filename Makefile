IMAGE ?= infra-demo:local
PORT  ?= 8080

.PHONY: run test package docker-build docker-run k8s-apply k8s-delete tf-fmt tf-validate

run:
	mvn spring-boot:run

test:
	mvn -B test

package:
	mvn -B clean package

docker-build:
	docker build -t $(IMAGE) .

docker-run:
	docker run --rm -p $(PORT):8080 $(IMAGE)

k8s-apply:
	kubectl apply -f k8s/

k8s-delete:
	kubectl delete -f k8s/

tf-fmt:
	cd terraform && terraform fmt -recursive

tf-validate:
	cd terraform && terraform init -backend=false && terraform validate

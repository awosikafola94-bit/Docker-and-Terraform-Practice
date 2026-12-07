# Terraform to Docker Lab

A local infrastructure-as-code lab. Terraform builds a Docker image from a `Dockerfile`, runs it as a container, and serves a web page on `localhost:8080`. No cloud account needed.

## What gets built

| Resource | Name | Notes |
|---|---|---|
| `docker_image.local_web` | `my-local-web:latest` | Built from the `Dockerfile` in this folder |
| `docker_container.web_server` | `terraform-local-web` | Maps host port 8080 to container port 8000 |

The image is `python:3.12-alpine`. It writes an `index.html` saying "Hello from my local Docker container!" and serves it with `python3 -m http.server 8000`.

## Prerequisites

- Docker
- Terraform
- Windows with WSL (where this was run)

## Project structure

- `main.tf`: Terraform config (docker provider, image, container)
- `Dockerfile`: the image definition
- `.gitignore`: keeps generated files out of Git (`.terraform/`, `*.tfstate`, `*.tfstate.*`). State files can contain sensitive data, so they are never committed.
- `.terraform.lock.hcl`: provider version lock, committed so runs are reproducible
- `screenshots/`: proof images used below

## How to run

```
terraform init
terraform fmt && terraform validate && terraform plan
terraform apply
```

## Verification

**1. Container is running**

```
docker ps
```

Shows `terraform-local-web`, status Up, port `0.0.0.0:8080->8000/tcp`.

**2. Reachable in the browser**

Opened `http://localhost:8080` and got the page.

![Browser check](screenshots/Browser-check.png)

**3. Container logs**

```
docker logs terraform-local-web
```

Each page load appears as a `GET / HTTP/1.1" 200` line. The `favicon.ico` 404 is the browser automatically asking for a tab icon, which this simple server doesn't have. It is harmless.

![Docker logs](screenshots/docker-logs.png)

## Cleanup

```
terraform destroy
```

Terraform destroyed both resources (`Destroy complete! Resources: 2 destroyed.`). `docker ps -a` afterwards showed no containers.

![Terraform destroy](screenshots/Terraform%20destroy.png)

I used `terraform destroy` rather than `docker rm` because Terraform owns these resources, so its state stays in sync with what actually exists.

## What I learned

- `docker logs` takes the **container** name (`terraform-local-web`) or its ID, not the image name (`my-local-web`) or Terraform's internal label (`docker_container.web_server`).
- A simple web server logs nothing until someone makes a request.
- `.gitignore` is for generated files (state, `.terraform/`), not source code. I accidentally ignored `Dockerfile` and `main.tf` at first, so Git never tracked them, and fixed it.
- Terraform state lists resources by their Terraform labels, while Docker knows them by their real names.
- Clean up with the tool that created the resources.

## Workflow summary

`terraform init` → write `main.tf` and `Dockerfile` → `plan` → `apply` → verify (`docker ps`, browser, `docker logs`) → `destroy` → document and commit.

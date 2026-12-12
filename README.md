# LocalStack AWS Lab

This project runs LocalStack in Docker and uses Terraform to create AWS-like
resources locally. It currently enables **S3**, **IAM**, and **EC2**.

> LocalStack is an emulator for local development and testing, not a replacement
> for AWS. Service coverage and behavior can differ from real AWS.

## What you need

- Windows with Docker Desktop installed and running (Linux containers).
- Docker Compose v2 (`docker compose`).
- A LocalStack auth token. Get one from your LocalStack account.
- Terraform, if you want to create the resources defined in this project.

## 1. Configure your LocalStack token

The Compose file reads `LOCALSTACK_AUTH_TOKEN` from a `.env` file in this
directory. Create or edit `.env` and add your token:

```dotenv
LOCALSTACK_AUTH_TOKEN=your-localstack-auth-token
```

Replace the example value with your token. Keep `.env` private; it is excluded
from Git by `.gitignore`. Do not paste the token into this README or commit it.

## 2. Start LocalStack

Open PowerShell in this project directory:

```powershell
cd C:\terraform-lab\04-aws-localstack
docker compose up -d
```

The first start downloads the LocalStack image if it is not already present.
The AWS-compatible gateway is available at `http://localhost:4566`.

## LocalStack endpoints

LocalStack uses one gateway endpoint for its AWS services. The endpoint depends
on where the client is running:

| Client location | Endpoint |
| --- | --- |
| Windows host, including a browser, Terraform, or AWS CLI | `http://localhost:4566` |
| Another container on the same Docker Compose network | `http://localstack:4566` |
| Container using the configured container-name alias on that network | `http://localstack-aws-lab:4566` |

Use `http://localhost:4566` from Windows. The Compose port mapping is bound to
`127.0.0.1`, so the gateway is available on this computer only. The hostname
`localstack-aws-lab` is a Docker-network name; it normally will not resolve
directly from Windows. For another container, prefer the Compose service name
`localstack`, and make sure that container shares a Docker network with this
Compose project.

All enabled AWS services use the same gateway URL; you do not need a different
port for S3, IAM, or EC2. For example, the S3 endpoint from Windows is
`http://localhost:4566`, and from a container on the Compose network it is
`http://localstack:4566`. Configure the AWS SDK/CLI with the relevant service
and this endpoint. For S3, path-style URLs such as
`http://localhost:4566/my-bucket/my-object` are useful for local testing.

To make the endpoint accessible from other computers, change the Compose port
mapping from:

```yaml
- "127.0.0.1:4566:4566"
```

to:

```yaml
- "4566:4566"
```

Then recreate the service with `docker compose up -d`. This publishes the port
on the host's network interfaces; only do this on a trusted network and apply
appropriate firewall rules. A remote client must use the Windows computer's
reachable IP address (for example, `http://192.168.1.20:4566`), not
`localhost` or the Docker container name.

Check that the container is running:

```powershell
docker compose ps
```

Check LocalStack's health endpoint in a browser:

```text
http://localhost:4566/_localstack/health
```

It returns JSON showing the status of the LocalStack gateway and services.
You can also inspect startup and service logs with:

```powershell
docker compose logs -f localstack
```

Press `Ctrl+C` to stop following logs; this does not stop the container.

## 3. Browse it with Docker Desktop

1. Open **Docker Desktop**.
2. Select **Containers**.
3. Find `localstack-aws-lab` (the Compose service is named `localstack`).
4. Open it to see its status, mapped port (`4566`), and logs.
5. To see the persistent volume, open **Volumes** and find the Compose volume
   named `04-aws-localstack_localstack_data` (the exact project prefix can vary).

Docker Desktop is for managing the container and volume. It does not provide an
AWS Console-style browser for listing LocalStack resources. To inspect AWS
resources, use the AWS CLI with `--endpoint-url`, an AWS SDK configured for
LocalStack, or Terraform state/configuration.

For example, with AWS CLI installed, list local S3 buckets:

```powershell
aws --endpoint-url=http://localhost:4566 s3 ls
```

LocalStack accepts dummy credentials for local API requests. If your AWS CLI
does not already have credentials configured, set these in the current
PowerShell session:

```powershell
$env:AWS_ACCESS_KEY_ID = "test"
$env:AWS_SECRET_ACCESS_KEY = "test"
$env:AWS_DEFAULT_REGION = "us-east-1"
```

## 4. Create this project's Terraform resources (optional)

The Terraform AWS provider is configured to send S3, IAM, and EC2 requests to
LocalStack at `http://localhost:4566`, using dummy credentials. From the project
directory, run:

```powershell
terraform init
terraform validate
terraform plan
terraform apply
```

Review the plan before applying. To remove resources managed by this Terraform
configuration, run `terraform destroy`. This removes the Terraform-managed AWS
resources; it does not delete the Docker volume.

## 5. Enable more AWS services

The `SERVICES` setting in `docker-compose.yml` controls which LocalStack
services are started. It currently contains:

```yaml
SERVICES: s3,iam,ec2
```

To enable another service, add its AWS service code as a comma-separated value.
For example, to also enable SQS and DynamoDB:

```yaml
SERVICES: s3,iam,ec2,sqs,dynamodb
```

Save the file and recreate the service:

```powershell
docker compose up -d
```

Check the logs or health endpoint to confirm it started. If you use Terraform
for a newly enabled service, configure that service's endpoint in the Terraform
AWS provider as well; enabling it in Compose alone does not add Terraform
resources or provider endpoints.

For example, after enabling SQS and DynamoDB, add their endpoints to the
provider's `endpoints` block in `providers.tf`:

```hcl
endpoints {
  s3       = "http://localhost:4566"
  iam      = "http://localhost:4566"
  ec2      = "http://localhost:4566"
  sqs      = "http://localhost:4566"
  dynamodb = "http://localhost:4566"
}
```

Use `localhost` here because Terraform in this project runs on the Windows host.
If Terraform runs inside a container on the same Compose network, use
`http://localstack:4566` instead. Service endpoint names in Terraform are
provider-specific; consult the provider documentation for the endpoint field
name when adding other AWS services.

Not every AWS service is fully emulated, and some services need additional
configuration. For example, Lambda commonly needs Docker socket access and
additional ports. Check the LocalStack documentation for the service before
using it; do not assume that adding a name to `SERVICES` is sufficient for all
services.

## 6. Stop and restart without losing data

Stop the container while retaining its data:

```powershell
docker compose stop
```

Start it again:

```powershell
docker compose start
```

Or stop and remove the container and recreate it later:

```powershell
docker compose down
docker compose up -d
```

This Compose setup enables LocalStack persistence (`PERSISTENCE: "1"`) and
stores its data in the named `localstack_data` Docker volume mounted at
`/var/lib/localstack`. The volume survives normal container stops and
recreation. Persistence uses snapshots, so allow a short time after making
changes before stopping LocalStack cleanly.

**Do not run `docker compose down -v` or delete the LocalStack volume in Docker
Desktop** if you want to keep the data. Those actions remove the stored state.
Persistence protects against normal restarts; it is not a substitute for
backing up important data.
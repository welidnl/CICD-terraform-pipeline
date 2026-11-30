## Terraform CI/CD Pipeline

This project uses GitHub Actions to automatically validate and deploy AWS infrastructure defined with Terraform. It creates a VPC with a public subnet and an EC2 web server running Apache.

### Pipeline Overview

| Stage | Description |
|-------|--------------|
| CI | Lints, validates and plans the Terraform code on every push |
| CD | Applies the configuration to AWS with `terraform apply` |

### How It Works

The workflow lives at `.github/workflows/terraform.yml` and runs as a single `terraform` job on an `ubuntu-latest` runner.

**Triggers**
- Every push to the repository

**Steps**

*Setup*

1. **Checkout code** (`actions/checkout@v7`) clones the repository onto the runner.
2. **Configure AWS credentials** (`aws-actions/configure-aws-credentials@v4`) authenticates to AWS by assuming an IAM role through OIDC, so no access keys are stored in GitHub.
3. **Setup Terraform** (`hashicorp/setup-terraform@v3`) installs Terraform 1.11.0.

*Continuous Integration (CI)*

4. **TFLint** (`devops-infra/action-tflint`) checks the Terraform files for errors and bad practices.
5. **Terraform init** downloads the AWS provider and initialises the working directory.
6. **Terraform validate** checks that the configuration is syntactically valid.
7. **Terraform plan** previews the changes Terraform would make without applying them.

*Continuous Deployment (CD)*

8. **Terraform apply** (`-auto-approve`) creates or updates the infrastructure in AWS.

**Authentication (OIDC)**

Instead of storing AWS passwords in GitHub, the workflow asks AWS for temporary access. It does this by logging in as the `github-actions-terraform` IAM role in `eu-west-2`. The role is set up to trust GitHub, so only this repository can use it.

### Remote State (S3 Backend)

Terraform's state file is stored remotely in an **S3 bucket** (`terraform-state-welid`, key `terraform.tfstate`) instead of on the GitHub Actions runner. The runner is destroyed after every run, so without remote state each push would start with no record of existing resources and create duplicates. With the S3 backend, every run reads the current state, works out only what has changed, and saves the updated state back.

The `github-actions-terraform` IAM role has been granted the `AmazonS3fullAccess` permission to allow for this.

### Infrastructure

| Resource | Purpose |
|----------|---------|
| `aws_vpc` | Private network (`10.0.0.0/16`) |
| `aws_subnet` | Public subnet (`10.0.0.0/24`) in `eu-west-2a` |
| `aws_internet_gateway` | Gives the VPC internet access |
| `aws_route_table` | Routes outbound traffic from the subnet to the internet gateway |
| `aws_security_group` | Allows inbound HTTP (port 80) from anywhere and all outbound traffic |
| `aws_instance` | `t3.micro` EC2 instance that installs and starts Apache on boot |

The instance's `user_data` script installs `httpd` and serves a page that reads `Hello Welid from <hostname>`.

**File structure**

```text
.
├── .github/
│   └── workflows/
│       └── terraform.yml        # CI/CD workflow
└── infrastructure/
    ├── main.tf                  # Module calls (vpc, ecs) wiring inputs and outputs
    ├── providers.tf             # AWS provider configuration including S3 backend for remote state
    ├── variables.tf             # Root input variables
    ├── outputs.tf               # Root outputs (EC2_ID)
    ├── terraform.tfvars.example # Example variable values (copy to terraform.tfvars)
    ├── .terraform.lock.hcl      # Provider version lock file
    └── modules/
        ├── ecs/
        │   ├── main.tf          # EC2 instance and security group
        │   ├── variables.tf     # Module input variables (including vpc_id, subnet_id)
        │   └── outputs.tf       # Module outputs (e.g. instance ID)
        └── vpc/
            ├── main.tf          # VPC, subnet, internet gateway, routing
            ├── variables.tf     # Module input variables
            └── outputs.tf       # Module outputs (vpc_id, subnet_id)
```

### Variables

Non-sensitive settings such as the region, instance type, CIDR blocks and availability zone have default values in `variables.tf`, so the workflow runs without any extra setup.

The real `terraform.tfvars` file is gitignored and not committed. A `terraform.tfvars.example` file with placeholder values is included instead. To run the project locally, copy it to `terraform.tfvars` and fill in your own values. Terraform ignores the `.example` file, so it is for documentation only.

Any sensitive value should have no default and be stored as a GitHub secret named `TF_VAR_<variable_name>`, which Terraform reads automatically in the workflow.

### Testing the Deployment

Once the workflow succeeds, find the instance's public IP in the AWS console and open it in a browser:

```text
<//http://18.170.227.162/>
```

### Screenshots

**Successful GitHub Actions run**

![GitHub Actions run](images/terraform-run.png)

**VPC Routemap**

![VPC Routemap in AWS](images/vpc-routemap.png)

**EC2 Instance**
![EC2 instance in AWS](images/ec2-instance.png)

**Web server response**

![Apache page](images/web-page.png)

## Technologies used:

Terraform, TFLint, AWS, GitHub Actions
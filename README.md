# Flask CI/CD Assignment — Part 1: Jenkins Pipeline

This repository contains a Flask student-registration application and the Jenkins CI/CD pipeline required for Assignment Part 1.

Repository: [saurav-raj07/CICD-pipeline-assignment](https://github.com/saurav-raj07/CICD-pipeline-assignment)

## Objective

Automate the following process with Jenkins:

```text
GitHub source code → Build → Unit tests → Deploy to staging → Email notification
```

## Application

The application is a Flask student-registration system backed by MongoDB. It supports:

- Viewing students
- Adding students
- Updating students
- Deleting students

The deployed staging application runs on:

```text
http://16.178.208.155:5000
```

If the EC2 public IP changes, update the URL in `Jenkinsfile` and in this README.

## Work completed

### 1. Source repository

- Created/pushed the assignment repository to GitHub.
- Added `Jenkinsfile` to the repository root.
- Added `scripts/deploy_staging.sh` for deployment.
- Added the required Python dependency `gunicorn`.
- Updated this README with setup and verification details.

### 2. EC2 staging/Jenkins server

One Amazon Linux EC2 instance is used for both Jenkins and the staging environment.

Installed on the EC2 instance:

- Python 3
- Git
- Java 21
- Jenkins
- Docker
- MongoDB running as a Docker container

MongoDB is started with:

```bash
sudo docker run -d \
  --name mongodb \
  --restart unless-stopped \
  -p 27017:27017 \
  mongo:7
```

### 3. EC2 security group

The security group allows:

| Port | Purpose | Source |
|---:|---|---|
| 22 | SSH access | My IP |
| 8080 | Jenkins and GitHub webhook | Required GitHub access |
| 5000 | Flask staging application | My IP |

SSH access is restricted to the administrator's IP address.

### 4. Jenkins configuration

The Jenkins job is configured as a Pipeline job using **Pipeline script from SCM**:

- SCM: Git
- Repository: `https://github.com/saurav-raj07/CICD-pipeline-assignment`
- Branch: `*/main`
- Script path: `Jenkinsfile`

Required Jenkins credentials:

| Credential ID | Type | Purpose |
|---|---|---|
| `staging-mongo-uri` | Secret text | MongoDB connection string |
| `staging-secret-key` | Secret text | Flask secret key |
| `aws-ses-smtp` | Username/password | SES SMTP authentication |

The Jenkins Python tool is named `python3`. The Amazon Linux build uses `python3` explicitly.

## Pipeline stages

The `Jenkinsfile` defines these stages:

### Checkout

Checks out the current `main` branch from GitHub.

### Build

Creates a Python virtual environment and installs all dependencies:

```bash
python3 -m venv .venv
python3 -m pip install --upgrade pip
pip install -r requirements.txt
```

### Test

Runs the Flask unit tests and publishes JUnit results:

```bash
pytest -q --junitxml=test-results.xml
```

The verified Jenkins run completed with:

```text
4 passed
```

### Deploy to staging

The deployment runs for the `main` branch using:

```bash
./scripts/deploy_staging.sh /var/lib/jenkins/staging 5000
```

The deployment script:

1. Copies the Flask application and templates to the staging directory.
2. Creates a staging virtual environment.
3. Installs application dependencies.
4. Starts Gunicorn on `0.0.0.0:5000`.
5. Keeps Gunicorn running after Jenkins finishes by setting `JENKINS_NODE_COOKIE=dontKillMe`.

The deployment directory is outside the Jenkins workspace so the `cleanWs` post-build action does not delete the running application.

The Jenkins console prints a clickable staging URL:

```text
Application URL: http://16.178.208.155:5000
```

## Email notifications

Amazon SES is used instead of Gmail SMTP authentication.

SES configuration:

```text
Region: ap-southeast-2
SMTP server: email-smtp.ap-southeast-2.amazonaws.com
SMTP port: 587
Security: TLS
```

The sending email identity was verified in Amazon SES. The SES SMTP IAM user was granted permission to call:

```text
ses:SendRawEmail
```

Jenkins sends success and failure notifications using the Email Extension plugin. A successful pipeline notification was received by email for Jenkins build #11.

Never commit SES SMTP usernames, passwords, AWS access keys, or private SSH keys to this repository.

## GitHub webhook trigger

The Jenkins job is configured with:

```text
GitHub hook trigger for GITScm polling
```

The GitHub webhook URL is:

```text
http://16.178.208.155:8080/github-webhook/
```

To verify the trigger, push a commit to `main` without clicking **Build Now** and confirm that GitHub reports a successful webhook delivery and Jenkins starts a new build automatically.

## Verification checklist

- [x] Jenkins is installed and accessible on EC2.
- [x] GitHub repository is connected to Jenkins.
- [x] Dependencies install successfully.
- [x] Unit tests pass: `4 passed`.
- [x] Flask application deploys to staging.
- [x] Staging application is accessible on port 5000.
- [x] Jenkins success email is received.
- [ ] Confirm a GitHub push automatically triggers Jenkins through the webhook.
- [ ] Capture final Jenkins Stage View screenshot.
- [ ] Capture final Jenkins Console Output screenshot.

## Required submission screenshots

Capture and submit these screenshots with the assignment:

1. Jenkins Stage View showing Checkout, Build, Test, and Deploy to staging as successful.
2. Jenkins Console Output showing `4 passed`, deployment success, and the application URL.
3. Jenkins success email notification.
4. GitHub Webhook Recent Deliveries showing a successful push delivery.

## License

MIT License.

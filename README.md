# Flask Student Registration System — CI/CD Assignment

This repository demonstrates two CI/CD pipelines for the Flask student-registration application:

1. Jenkins: build, test, and deploy the `main` branch to staging.
2. GitHub Actions: build and test every change, deploy the `staging` branch to staging, and deploy version tags to production.

## Application setup

The application uses Flask and MongoDB. Python 3.10+ and a reachable MongoDB instance are required for local execution.

```bash
git clone <your-fork-url>
cd CICDPipelineAssignment
python -m venv .venv
source .venv/bin/activate                 # Windows: .venv\Scripts\activate
pip install -r requirements.txt
export MONGO_URI='mongodb://localhost:27017/student_db'
export SECRET_KEY='local-development-secret'
python app.py
```

Open `http://localhost:5000`. Never commit `.env`, passwords, API tokens, or private keys.

## Jenkins pipeline

`Jenkinsfile` contains these stages:

| Stage | Purpose |
|---|---|
| Checkout | Checks out the branch selected by Jenkins. |
| Build | Creates `.venv` and installs `requirements.txt`. |
| Test | Runs pytest and publishes JUnit results. |
| Deploy to staging | Runs only on `main` and starts Gunicorn using `scripts/deploy_staging.sh`. |

### Jenkins prerequisites

1. Install Jenkins on a VM or use a managed Jenkins service.
2. Install Python 3, Git, and MongoDB on the Jenkins agent. Configure a Jenkins tool named `python3`, or change the name in `Jenkinsfile`.
3. Install the Pipeline, Git, JUnit, Workspace Cleanup, and Email Extension plugins.
4. Add secret-text credentials named `staging-mongo-uri` and `staging-secret-key`.
5. Create a Pipeline job pointing at this repository and Jenkinsfile.
6. Enable “GitHub hook trigger for GITScm polling” and add a GitHub webhook pointing to `https://<jenkins-host>/github-webhook/`.
7. Configure SMTP under **Manage Jenkins → System → Extended E-mail Notification**.

The `post` block sends success and failure emails. Set the recipient using the build user or change the fallback `devops@example.com` to the assignment recipient.

## GitHub Actions pipeline

The workflow is `.github/workflows/ci-cd.yml`.

- Pull requests and pushes to `main` or `staging` install dependencies, run pytest against a MongoDB service container, and build an artifact.
- A push to `staging` runs the staging deployment job.
- A tag matching `v*.*.*` runs the production deployment job.
- GitHub environment approvals can be enabled for `staging` and `production` in repository settings.

Create both branches before submitting:

```bash
git checkout -b staging
git push -u origin staging
git checkout main
```

### GitHub secrets

Add these as repository or environment secrets under **Settings → Secrets and variables → Actions**:

| Secret | Used by |
|---|---|
| `STAGING_DEPLOY_KEY` | Staging SSH/private deployment key |
| `STAGING_HOST` | Staging server hostname |
| `STAGING_USER` | Staging SSH user |
| `PRODUCTION_DEPLOY_KEY` | Production SSH/private deployment key |
| `PRODUCTION_HOST` | Production server hostname |
| `PRODUCTION_USER` | Production SSH user |

The workflow validates and uploads the deployment artifact. To connect it to a real server, replace the deployment step's two informational `echo` lines with the organization's approved `scp`/`ssh` deployment command. Secrets remain masked and are never written to the repository.

## Verification and screenshots

Run locally before pushing:

```bash
pytest -q
```

For the submission screenshots, capture:

1. Jenkins **Stage View** showing Checkout, Build, Test, and Deploy to staging as successful.
2. Jenkins **Console Output** showing the pytest result and staging deployment message.
3. GitHub **Actions** run for `main` showing Install, test and build steps successful.
4. GitHub **Actions** run for `staging` showing the Deploy to staging job.
5. GitHub **Actions** run for a `v1.0.0` tag showing Deploy to production.

Add the images under `docs/screenshots/` and link them here before submission. Do not claim a run is successful until it has actually been executed in the student's Jenkins/GitHub account.

## Submission checklist

- [ ] Fork or copy the repository into your GitHub account.
- [ ] Push `main`, `staging`, `Jenkinsfile`, `.github/workflows/ci-cd.yml`, and `README.md`.
- [ ] Configure Jenkins credentials, webhook, SMTP, and run the pipeline.
- [ ] Configure GitHub environment secrets and run `main`, `staging`, and a `v1.0.0` tag.
- [ ] Add real screenshots to `docs/screenshots/`.
- [ ] Submit the GitHub repository URL in a text, Word, or PDF file through Vlearn.

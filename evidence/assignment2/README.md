# Assignment 2 Evidence

Store screenshots of the GitHub Actions workflow runs in this folder.

Recommended evidence:

1. GitHub Environments page showing `staging` and `production`.
2. Production environment secrets with secret values hidden.
3. Staging environment secrets with secret values hidden.
4. Workflow file showing the install, test, build, staging, and production jobs.
5. Successful run from the `main` branch showing dependency installation, tests, and artifact creation.
6. Successful run from the `staging` branch showing the staging deployment job.
7. Successful run from a version tag such as `v1.0.0` showing the production deployment job.
8. GitHub repository branches showing both `main` and `staging`.

Current screenshots:

- `Image1.png` — GitHub Environments page showing the `staging` and `production` environments.
- `Image2.png` — production environment containing the three deployment secrets, with values hidden.
- `Image3.png` — staging environment containing the three deployment secrets, with values hidden.
- `github-actions-staging-success.png` — successful install, test, build, and staging deployment run from the `staging` branch.
- `github-actions-production-success.png` — successful install, test, build, and production deployment run from the `v1.0.0` tag.

The successful `main` run and the branch-list screenshot are not currently stored in this folder. Add them before submission if the assignment requires those two screenshots as separate evidence.

Do not add private keys, API tokens, passwords, database URLs, or other secret values to this folder.

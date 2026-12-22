pipeline {
    agent any

    tools {
        // Configure this name under Manage Jenkins > Tools.
        python 'python3'
    }

    environment {
        PYTHONUNBUFFERED = '1'
        PIP_DISABLE_PIP_VERSION_CHECK = '1'
        // Keep the deployed application outside the workspace because the
        // post-build cleanWs step removes the workspace after every build.
        STAGING_DIR = '/var/lib/jenkins/staging'
        STAGING_URL = 'http://16.178.208.155:5000'
        FLASK_ENV = 'staging'
        MONGO_URI = credentials('staging-mongo-uri')
        SECRET_KEY = credentials('staging-secret-key')
    }

    stages {
        stage('Checkout') {
            steps { checkout scm }
        }

        stage('Build') {
            steps {
                sh '''
                    python3 -m venv .venv
                    . .venv/bin/activate
                    python3 -m pip install --upgrade pip
                    pip install -r requirements.txt
                '''
            }
        }

        stage('Test') {
            steps {
                sh '. .venv/bin/activate && pytest -q --junitxml=test-results.xml'
            }
            post {
                always { junit 'test-results.xml' }
            }
        }

        stage('Deploy to staging') {
            when {
                expression {
                    env.BRANCH_NAME == 'main' ||
                    env.GIT_BRANCH == 'main' ||
                    env.GIT_BRANCH == 'origin/main'
                }
            }
            steps {
                sh '''
                    . .venv/bin/activate
                    ./scripts/deploy_staging.sh "$STAGING_DIR" 5000
                    echo "[INFO] Application can be accessed using URL: $STAGING_URL"
                '''
            }
        }
    }

    post {
        success {
            emailext(
                to: "${env.CHANGE_AUTHOR_EMAIL ?: env.BUILD_USER_EMAIL ?: 'saurav.raj5338@gmail.com'}",
                subject: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: "Build ${env.BUILD_URL} completed successfully."
            )
        }
        failure {
            emailext(
                to: "${env.CHANGE_AUTHOR_EMAIL ?: env.BUILD_USER_EMAIL ?: 'saurav.raj5338@gmail.com'}",
                subject: "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: "Build ${env.BUILD_URL} failed. Check the Jenkins console output."
            )
        }
        always {
            archiveArtifacts artifacts: 'test-results.xml', allowEmptyArchive: true
            cleanWs(deleteDirs: true, notFailBuild: true)
        }
    }
}

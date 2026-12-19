pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        timestamps()
    }

    environment {
        // Change this to the document root for your local Apache or Nginx setup.
        DEPLOY_DIR = 'C:\\xampp\\htdocs\\0040'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Validate') {
            steps {
                bat 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\\validate.ps1"'
            }
        }

        stage('Deploy to local web root') {
            when {
                branch 'main'
            }
            steps {
                bat 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\\deploy.ps1" -Destination "%DEPLOY_DIR%"'
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully.'
        }
        failure {
            echo 'Pipeline failed. Review the stage output above.'
        }
    }
}

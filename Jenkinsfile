pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install API Dependencies') {
            steps {
                sh 'npm ci --prefix api'
            }
        }

        stage('API Tests') {
            steps {
                sh 'npm --prefix api test'
            }
        }

        stage('Install Frontend Dependencies') {
            steps {
                sh 'npm ci'
            }
        }

        stage('Frontend Build') {
            steps {
                sh 'npm run build'
            }
        }
    }
}

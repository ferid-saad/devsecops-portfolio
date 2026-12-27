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

        stage('Build Docker Images') {
            steps {
                sh '''
                    docker build -t devsecops-api:ci ./api
                    docker build -t devsecops-portfolio:ci .
                '''
            }
        }

        stage('Prepare Security Reports') {
            steps {
                sh 'mkdir -p reports'
            }
        }


        stage('Trivy API Scan') {
            steps {
                sh '''
                    docker run --rm \
                      -v /var/run/docker.sock:/var/run/docker.sock \
                      -v "$WORKSPACE/reports:/reports" \
                      -v devsecops-trivy-cache:/root/.cache/ \
                      aquasec/trivy:0.77.0 image \
                      --timeout 15m \
                      --no-progress \
                      --scanners vuln \
                      --format json \
                      --output /reports/api-trivy-ci.json \
                      devsecops-api:ci

                    docker run --rm \
                      -v /var/run/docker.sock:/var/run/docker.sock \
                      -v devsecops-trivy-cache:/root/.cache/ \
                      aquasec/trivy:0.77.0 image \
                      --timeout 15m \
                      --no-progress \
                      --scanners vuln \
                      --exit-code 1 \
                      --severity HIGH,CRITICAL \
                      devsecops-api:ci
                '''
            }
        }

        stage('Trivy Frontend Scan') {
            steps {
                sh '''
                    docker run --rm \
                      -v /var/run/docker.sock:/var/run/docker.sock \
                      -v "$WORKSPACE/reports:/reports" \
                      -v devsecops-trivy-cache:/root/.cache/ \
                      aquasec/trivy:0.77.0 image \
                      --timeout 15m \
                      --no-progress \
                      --scanners vuln \
                      --format json \
                      --output /reports/frontend-trivy-ci.json \
                      devsecops-portfolio:ci

                    docker run --rm \
                      -v /var/run/docker.sock:/var/run/docker.sock \
                      -v devsecops-trivy-cache:/root/.cache/ \
                      aquasec/trivy:0.77.0 image \
                      --timeout 15m \
                      --no-progress \
                      --scanners vuln \
                      --exit-code 1 \
                      --severity HIGH,CRITICAL \
                      devsecops-portfolio:ci
                '''
            }
        }

        stage('Publish to Harbor') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'harbor-robot-devsecops',
                        usernameVariable: 'HARBOR_USERNAME',
                        passwordVariable: 'HARBOR_PASSWORD'
                    )
                ]) {
                    sh '''
                        set +x

                        REGISTRY="harbor.devsecops.local:8443"
                        PROJECT="devsecops"

                        trap 'docker logout "$REGISTRY" >/dev/null 2>&1 || true' EXIT

                        echo "$HARBOR_PASSWORD" | docker login "$REGISTRY" \
                          --username "$HARBOR_USERNAME" \
                          --password-stdin

                        echo "===== TAG DES IMAGES ====="

                        docker tag devsecops-api:ci \
                          "$REGISTRY/$PROJECT/devsecops-api:$BUILD_NUMBER"

                        docker tag devsecops-portfolio:ci \
                          "$REGISTRY/$PROJECT/devsecops-portfolio:$BUILD_NUMBER"

                        echo "===== PUSH API ====="
                        docker push "$REGISTRY/$PROJECT/devsecops-api:$BUILD_NUMBER"

                        echo "===== PUSH FRONTEND ====="
                        docker push "$REGISTRY/$PROJECT/devsecops-portfolio:$BUILD_NUMBER"

                        echo "Publication Harbor terminee."
                    '''
                }
            }
        }




    }

    post {
        always {
            archiveArtifacts artifacts: 'reports/*-trivy-ci.json',
                             allowEmptyArchive: true
        }
    }
}

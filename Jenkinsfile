pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 90, unit: 'MINUTES')
    }

    parameters {
        booleanParam(name: 'RUN_DEPENDENCY_CHECK', defaultValue: false,
                     description: 'Lancer OWASP Dependency-Check (long, demande le credential nvd-api-key)')
        booleanParam(name: 'PUBLISH_HARBOR', defaultValue: false,
                     description: 'Publier les images dans Harbor (demande le serveur admin-ansible)')
    }

    environment {
        GITLEAKS_IMAGE   = 'zricethezav/gitleaks:v8.30.1'
        SEMGREP_IMAGE    = 'semgrep/semgrep:1.190.0'
        DEPCHECK_IMAGE   = 'owasp/dependency-check:latest'
        TRIVY_IMAGE      = 'aquasec/trivy:0.77.0'
        COMPOSE_CI       = 'docker compose -p portfolio-ci -f docker-compose.yml -f docker-compose.test.yml'
        HARBOR_REGISTRY  = 'harbor.devsecops.local:8443'
        HARBOR_PROJECT   = 'devsecops'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    // Étape 63 : le SHA court du commit sert de tag aux images
                    env.IMAGE_TAG = sh(script: 'git rev-parse --short=7 HEAD', returnStdout: true).trim()
                    currentBuild.displayName = "#${env.BUILD_NUMBER} ${env.IMAGE_TAG}"
                }
                sh 'rm -rf reports && mkdir -p -m 777 reports'
            }
        }

        // Étape 64 : un secret trouvé dans l'historique Git arrête le pipeline
        stage('Secrets - Gitleaks') {
            steps {
                sh '''
                    docker run --rm \
                      -e GIT_CONFIG_COUNT=1 \
                      -e GIT_CONFIG_KEY_0=safe.directory \
                      -e GIT_CONFIG_VALUE_0='*' \
                      -v "$WORKSPACE:/repo:ro" \
                      -v "$WORKSPACE/reports:/reports" \
                      "$GITLEAKS_IMAGE" git /repo \
                      --redact \
                      --report-format json \
                      --report-path /reports/gitleaks-ci.json \
                      --exit-code 1
                '''
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm ci --prefix api'
                sh 'npm ci'
            }
        }

        // Étape 61
        stage('API Tests') {
            steps {
                sh 'npm --prefix api test'
            }
        }

        stage('Frontend Tests') {
            steps {
                sh 'npm test'
            }
        }

        // Étape 65 : seules les alertes ERROR bloquent
        stage('SAST - Semgrep') {
            steps {
                sh '''
                    docker run --rm \
                      -e GIT_CONFIG_COUNT=1 \
                      -e GIT_CONFIG_KEY_0=safe.directory \
                      -e GIT_CONFIG_VALUE_0='*' \
                      -v "$WORKSPACE:/src:ro" \
                      -v "$WORKSPACE/reports:/reports" \
                      -w /src \
                      "$SEMGREP_IMAGE" semgrep scan \
                      --config p/javascript \
                      --config p/typescript \
                      --config p/owasp-top-ten \
                      --metrics=off \
                      --severity ERROR \
                      --error \
                      --json-output=/reports/semgrep-ci.json \
                      app components lib api
                '''
            }
        }

        // Étape 66
        stage('Dependencies - npm audit') {
            steps {
                sh '''
                    npm audit --json > reports/npm-audit-frontend-ci.json || true
                    npm audit --prefix api --json > reports/npm-audit-api-ci.json || true

                    npm audit --audit-level=critical
                    npm audit --prefix api --audit-level=critical
                '''
            }
        }

        // Étape 67 : CVSS >= 9 correspond au niveau critique
        stage('Dependencies - OWASP Dependency-Check') {
            when { expression { params.RUN_DEPENDENCY_CHECK } }
            steps {
                withCredentials([string(credentialsId: 'nvd-api-key', variable: 'NVD_API_KEY')]) {
                    sh '''
                        docker run --rm -u 0 \
                          -e NVD_API_KEY \
                          -v "$WORKSPACE:/src:ro" \
                          -v "$WORKSPACE/reports:/report" \
                          -v dependency-check-data:/usr/share/dependency-check/data \
                          --entrypoint /bin/sh \
                          "$DEPCHECK_IMAGE" -c '
                            /usr/share/dependency-check/bin/dependency-check.sh \
                              --project devsecops-portfolio \
                              --scan /src/package-lock.json \
                              --scan /src/api/package-lock.json \
                              --format HTML --format JSON \
                              --out /report \
                              --nvdApiKey "$NVD_API_KEY" \
                              --disableYarnAudit --disablePnpmAudit \
                              --failOnCVSS 9'
                    '''
                }
            }
        }

        stage('Frontend Build') {
            steps {
                sh 'npm run build'
            }
        }

        // Étapes 62 et 63
        stage('Build Docker Images') {
            steps {
                sh '''
                    docker build -t "devsecops-api:$IMAGE_TAG" ./api
                    docker build -t "devsecops-portfolio:$IMAGE_TAG" .
                    docker image ls | grep "$IMAGE_TAG"
                '''
            }
        }

        // Étape 60 : la chaîne complète, avec les images qui seront publiées
        stage('Integration Tests') {
            steps {
                sh '''
                    set +x
                    export POSTGRES_DB=portfolio_ci POSTGRES_USER=ci
                    export POSTGRES_PASSWORD="$(openssl rand -hex 16)"
                    trap '$COMPOSE_CI down -v --remove-orphans' EXIT

                    $COMPOSE_CI up -d
                    for essai in $(seq 1 30); do
                      curl -fsS -o /dev/null http://127.0.0.1:3100/projects && break
                      sleep 2
                    done

                    FRONTEND_URL=http://127.0.0.1:3100 \
                    DATABASE_URL="postgresql://$POSTGRES_USER:$POSTGRES_PASSWORD@127.0.0.1:5433/$POSTGRES_DB" \
                    npm --prefix api run test:integration
                '''
            }
        }

        // Étapes 68 et 69 : HIGH et CRITICAL bloquent la livraison
        stage('Image Scan - Trivy') {
            steps {
                sh '''
                    for image in devsecops-api devsecops-portfolio; do
                      docker run --rm \
                        -v /var/run/docker.sock:/var/run/docker.sock \
                        -v "$WORKSPACE/reports:/reports" \
                        -v devsecops-trivy-cache:/root/.cache/ \
                        "$TRIVY_IMAGE" image \
                        --timeout 15m --no-progress --scanners vuln \
                        --format json --output "/reports/$image-trivy-ci.json" \
                        "$image:$IMAGE_TAG"

                      docker run --rm \
                        -v /var/run/docker.sock:/var/run/docker.sock \
                        -v devsecops-trivy-cache:/root/.cache/ \
                        "$TRIVY_IMAGE" image \
                        --timeout 15m --no-progress --scanners vuln \
                        --severity HIGH,CRITICAL --exit-code 1 \
                        "$image:$IMAGE_TAG"
                    done
                '''
            }
        }

        stage('Publish to Harbor') {
            when { expression { params.PUBLISH_HARBOR } }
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
                        trap 'docker logout "$HARBOR_REGISTRY" >/dev/null 2>&1 || true' EXIT

                        echo "$HARBOR_PASSWORD" | docker login "$HARBOR_REGISTRY" \
                          --username "$HARBOR_USERNAME" --password-stdin

                        for image in devsecops-api devsecops-portfolio; do
                          cible="$HARBOR_REGISTRY/$HARBOR_PROJECT/$image:$IMAGE_TAG"
                          docker tag "$image:$IMAGE_TAG" "$cible"
                          docker push "$cible"
                        done
                    '''
                }
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'reports/*-ci.json, reports/dependency-check-report.*',
                             allowEmptyArchive: true
        }
    }
}

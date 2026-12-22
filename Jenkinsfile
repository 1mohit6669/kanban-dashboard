pipeline {
    agent any

    environment {
        DOCKER_IMAGE = "mohit2398/kanban-dashboard"
        CONTAINER_NAME = "kanban-dashboard"
        APP_SERVER = "ubuntu@10.0.1.148"
        APP_PORT = "8081"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                echo 'GitHub code checkout successful'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t ${DOCKER_IMAGE}:build-${BUILD_NUMBER} .
                '''
            }
        }

        stage('Docker Hub Login') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASS" | docker login \
                        -u "$DOCKER_USER" --password-stdin
                    '''
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                sh '''
                    docker push ${DOCKER_IMAGE}:build-${BUILD_NUMBER}
                '''
            }
        }

        stage('Deploy Application') {
            steps {
                sshagent(['app-server-ssh']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=no ${APP_SERVER} "
                            sudo docker pull ${DOCKER_IMAGE}:build-${BUILD_NUMBER}

                            sudo docker rm -f ${CONTAINER_NAME} || true

                            sudo docker run -d \
                            --name ${CONTAINER_NAME} \
                            --restart unless-stopped \
                            -p ${APP_PORT}:8080 \
                            ${DOCKER_IMAGE}:build-${BUILD_NUMBER}
                        "
                    '''
                }
            }
        }

        stage('Health Check & Validation') {
            steps {
                sshagent(['app-server-ssh']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=no ${APP_SERVER} "
                            echo 'Checking container status...'

                            RUNNING=\\$(sudo docker inspect \
                            -f '{{.State.Running}}' ${CONTAINER_NAME})

                            if [ \\"\\$RUNNING\\" != 'true' ]; then
                                echo 'ERROR: Container is not running'
                                exit 1
                            fi

                            echo 'Container is running'

                            echo 'Waiting for Docker health check...'

                            for i in \\$(seq 1 20); do
                                HEALTH=\\$(sudo docker inspect \
                                -f '{{.State.Health.Status}}' ${CONTAINER_NAME})

                                if [ \\"\\$HEALTH\\" = 'healthy' ]; then
                                    break
                                fi

                                if [ \\"\\$HEALTH\\" = 'unhealthy' ]; then
                                    echo 'ERROR: Container is unhealthy'
                                    exit 1
                                fi

                                sleep 3
                            done

                            if [ \\"\\$HEALTH\\" != 'healthy' ]; then
                                echo 'ERROR: Health check timeout'
                                exit 1
                            fi

                            echo 'Docker HEALTHCHECK PASSED'

                            echo 'Testing application HTTP response...'

                            curl -f --retry 5 --retry-delay 3 \
                            --retry-connrefused \
                            http://localhost:${APP_PORT}/

                            echo 'APPLICATION HTTP CHECK PASSED'

                            echo 'ALL VALIDATION CHECKS PASSED'
                        "
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Deployment and all health checks passed!'
        }

        failure {
            echo 'FAILED: Deployment or health validation failed!'
        }
    }
}

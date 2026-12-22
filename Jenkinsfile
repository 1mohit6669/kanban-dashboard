pipeline {
    agent any

    environment {
        DOCKER_IMAGE = "mohit2398/kanban-dashboard"
        APP_SERVER = "10.0.1.148"
        CONTAINER_NAME = "kanban-dashboard"
        APP_PORT = "8081"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t ${DOCKER_IMAGE}:build-${BUILD_NUMBER} .
                '''
            }
        }

        stage('Docker Hub Login & Push') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'docker_hub',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASS" | docker login \
                        -u "$DOCKER_USER" --password-stdin

                        docker push ${DOCKER_IMAGE}:build-${BUILD_NUMBER}

                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to Application EC2') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {

                    withCredentials([
                        usernamePassword(
                            credentialsId: 'docker_hub',
                            usernameVariable: 'DOCKER_USER',
                            passwordVariable: 'DOCKER_PASS'
                        )
                    ]) {
                        sh '''
                            set -e

                            ssh -o StrictHostKeyChecking=no ubuntu@${APP_SERVER} "
                                echo '${DOCKER_PASS}' | sudo docker login \
                                -u '${DOCKER_USER}' --password-stdin

                                sudo docker pull ${DOCKER_IMAGE}:build-${BUILD_NUMBER}

                                sudo docker rm -f ${CONTAINER_NAME} || true

                                sudo docker run -d \
                                --name ${CONTAINER_NAME} \
                                --restart unless-stopped \
                                -p ${APP_PORT}:8080 \
                                ${DOCKER_IMAGE}:build-${BUILD_NUMBER}

                                sudo docker logout
                            "
                        '''
                    }
                }
            }
        }

        stage('Application Health Check') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {

                    sh '''
                        set -e

                        echo "Checking application on Application EC2..."

                        ssh -o StrictHostKeyChecking=no ubuntu@${APP_SERVER} "
                            curl -f --retry 10 \
                            --retry-delay 3 \
                            --retry-connrefused \
                            http://localhost:${APP_PORT}/
                        "

                        echo "Application Health Check SUCCESS!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CI/CD Pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed! Check Console Output.'
        }
    }
}

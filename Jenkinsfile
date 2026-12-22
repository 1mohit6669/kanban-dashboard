pipeline {
    agent any

    environment {
        DOCKERHUB_REPO = 'mohit2398/kanban-dashboard'
        APP_SERVER = 'ubuntu@10.0.1.148'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'GitHub code is available'
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    env.GIT_SHA = sh(
                        script: 'git rev-parse --short=7 HEAD',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = "build-${BUILD_NUMBER}"

                    sh """
                        docker build \
                        -t ${DOCKERHUB_REPO}:${IMAGE_TAG} \
                        -t ${DOCKERHUB_REPO}:${GIT_SHA} .
                    """

                    echo "Docker image built successfully"
                    echo "Build Tag: ${IMAGE_TAG}"
                    echo "Git SHA: ${GIT_SHA}"
                }
            }
        }

        stage('Verify Docker Image') {
            steps {
                sh 'docker images'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'docker_hub',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {

                    sh '''
                        echo "$DOCKER_PASS" | docker login \
                        -u "$DOCKER_USER" --password-stdin

                        docker push "$DOCKERHUB_REPO:$IMAGE_TAG"

                        docker push "$DOCKERHUB_REPO:$GIT_SHA"

                        docker logout
                    '''
                }
            }
        }

        stage('Test Application EC2 Connection') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=no $APP_SERVER \
                        "hostname && sudo docker --version"
                    '''
                }
            }
        }

        stage('Deploy to Application EC2') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {

                    sh '''
                        ssh -o StrictHostKeyChecking=no $APP_SERVER "
                            sudo docker pull $DOCKERHUB_REPO:$IMAGE_TAG

                            sudo docker rm -f kanban-dashboard || true

                            sudo docker run -d \
                            --name kanban-dashboard \
                            --restart unless-stopped \
                            -p 8081:8080 \
                            $DOCKERHUB_REPO:$IMAGE_TAG

                            sleep 10

                            sudo docker ps
                        "
                    '''
                }
            }
        }

    }
}

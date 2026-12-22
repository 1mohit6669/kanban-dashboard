pipeline {
    agent any

    environment {
        DOCKERHUB_REPO = 'mohit2398/kanban-dashboard'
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
                    credentialsId: 'dockerhub-credentials',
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
                sshagent(credentials: ['app-ec2-ssh-key']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=no ubuntu@10.0.1.148 \
                        "hostname && sudo docker --version"
                    '''
                }
            }
        }
    }
}
}

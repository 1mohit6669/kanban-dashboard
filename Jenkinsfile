pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                echo 'GitHub code is available'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t kanban-dashboard:v1 .'
            }
        }

        stage('Verify Docker Image') {
            steps {
                sh 'docker images'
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

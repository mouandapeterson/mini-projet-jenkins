@Library('Peterson-shared-library')_

def deployApp() {
    withCredentials([usernamePassword(
        credentialsId: env.DOCKER_CREDS_ID,
        usernameVariable: 'DOCKER_USERNAME',
        passwordVariable: 'DOCKER_PASSWORD'
    )]) {
        sshagent([env.SSH_KEY_ID]) {
            sh '''
                SSH="ssh -o StrictHostKeyChecking=no $SERVER_USERNAME@$SERVER_IP"
                IMAGE="$DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG"

                echo "$DOCKER_PASSWORD" | $SSH "docker login -u $DOCKER_USERNAME --password-stdin"
                $SSH "docker pull $IMAGE"
                $SSH "docker rm -f $IMAGE_NAME || true"
                $SSH "docker run -d --restart unless-stopped -p $HOST_PORT:$CONTAINER_PORT --name $IMAGE_NAME $IMAGE"
                $SSH "docker logout"
                sleep 5
                curl -f -I http://$SERVER_IP:$HOST_PORT
            '''
        }
    }
}

pipeline {
    environment {
        IMAGE_NAME = 'webapp'
        IMAGE_TAG = 'v1'
        DOCKER_CREDS_ID = 'docker-password'
        SSH_KEY_ID = 'key-pair'
        HOST_PORT = 80
        CONTAINER_PORT = 80
        IP_DOCKER = '172.17.0.1'
    }
    agent any
    stages {
        stage('Build') {
            steps {
                script {
                    sh '''
                        docker build --no-cache -t $IMAGE_NAME:$IMAGE_TAG .
                    '''
                }
            }
        }
        stage('Test') {
            steps {
                script {
                    sh '''
                        docker rm -f $IMAGE_NAME || true
                        docker run --rm -dp $HOST_PORT:$CONTAINER_PORT --name $IMAGE_NAME $IMAGE_NAME:$IMAGE_TAG
                        sleep 5
                        curl -f -I http://$IP_DOCKER
                        EXIT_CODE=$?
                        docker stop $IMAGE_NAME || true
                        exit $EXIT_CODE
                    '''
                }
            }
        }
        stage('Release') {
            steps {
                script {
                    withCredentials([usernamePassword(
                        credentialsId: env.DOCKER_CREDS_ID,
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )]) {
                        sh '''
                            docker tag $IMAGE_NAME:$IMAGE_TAG $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG
                            echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
                            docker push $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG
                        '''
                    }
                }
            }
        }
        stage('Deploy Review') {
            environment {
                SERVER_IP = '16.170.245.162'
                SERVER_USERNAME = 'ubuntu'
            }
            steps {
                script {
                    timeout(time: 30, unit: "MINUTES") {
                        input message: "Voulez vous réaliser un deploiement sur l'environnement de review ?", ok: 'Yes'
                    }
                    deployApp()
                }
            }
        }
        stage('Deploy staging') {
            environment {
                SERVER_IP = '13.60.170.173'
                SERVER_USERNAME = 'ubuntu'
            }
            steps {
                script {
                    timeout(time: 30, unit: "MINUTES") {
                        input message: "Voulez vous réaliser un deploiement sur l'environnement de staging ?", ok: 'Yes'
                    }
                    deployApp()
                }
            }
        }
        stage('Deploy Prod') {
            //when{expression {GIT_BRANCH == 'origin/prod'}}
            environment {
                SERVER_IP = '16.171.140.146'
                SERVER_USERNAME = 'ubuntu'
            }
            steps {
                script {
                    timeout(time: 30, unit: "MINUTES") {
                        input message: "Voulez vous réaliser un deploiement sur l'environnement de Prod ?", ok: 'Yes'
                    }
                    deployApp()
                }
            }
        }
    }
    post {
        always {
            script {
                slackNotifier currentBuild.result
            }
        }
    }
}
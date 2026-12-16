@Library('Peterson-shared-library')_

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
                    withCredentials([usernamePassword(
                        credentialsId: env.DOCKER_CREDS_ID,
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )]) {
                        sshagent([env.SSH_KEY_ID]) {
                            sh '''
                                echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker rm -f $IMAGE_NAME || echo 'All Image Container Deleted'"
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker pull $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG || echo 'Image Download Successfully'"
                                sleep 30
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker run --rm -dp $HOST_PORT:$CONTAINER_PORT --name $IMAGE_NAME $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG"
                                sleep 5
                                curl -I http://$SERVER_IP:$HOST_PORT
                            '''
                        }
                    }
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
                    withCredentials([usernamePassword(
                        credentialsId: env.DOCKER_CREDS_ID,
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )]) {
                        sshagent([env.SSH_KEY_ID]) {
                            sh '''
                                echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker rm -f $IMAGE_NAME || echo 'All Image Container Deleted'"
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker pull $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG || echo 'Image Download Successfully'"
                                sleep 30
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker run --rm -dp $HOST_PORT:$CONTAINER_PORT --name $IMAGE_NAME $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG"
                                sleep 5
                                curl -I http://$SERVER_IP:$HOST_PORT
                            '''
                        }
                    }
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
                    withCredentials([usernamePassword(
                        credentialsId: env.DOCKER_CREDS_ID,
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )]) {
                        sshagent([env.SSH_KEY_ID]) {
                            sh '''
                                echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker rm -f $IMAGE_NAME || echo 'All Image Container Deleted'"
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker pull $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG || echo 'Image Download Successfully'"
                                sleep 30
                                ssh -o StrictHostKeyChecking=no -l $SERVER_USERNAME $SERVER_IP "docker run --rm -dp $HOST_PORT:$CONTAINER_PORT --name $IMAGE_NAME $DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG"
                                sleep 5
                                curl -I http://$SERVER_IP:$HOST_PORT
                            '''
                        }
                    }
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
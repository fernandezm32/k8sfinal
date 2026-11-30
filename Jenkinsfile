pipeline {
    agent any
    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/fernandezm32/k8sfinal.git'
            }
        }
        stage('Build JAR') {
            steps {
                sh 'chmod +x mvnw'
                sh './mvnw clean package -DskipTests'
            }
        }
        stage('Archive') {
            steps {
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }
        stage('Push to Nexus') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'nexus-creds', usernameVariable: 'NEXUS_USER', passwordVariable: 'NEXUS_PASS')]) {
                    sh '''
                        JAR=$(ls target/*.jar | grep -v original | head -n 1)
                        curl -v -u $NEXUS_USER:$NEXUS_PASS \
                          --upload-file $JAR \
                          http://nexus-service:8081/repository/maven-snapshots/com/example/hello/0.0.1-SNAPSHOT/hello-0.0.1-SNAPSHOT.jar
                    '''
                }
            }
        }
    }
}

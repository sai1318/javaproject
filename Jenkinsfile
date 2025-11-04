pipeline {
    agent any

    stages {
        stage('Build') {
            steps {
                echo 'Starting Hello World build...'
            }
        }

        stage('Run Script') {
            steps {
                sh './hello.sh'
            }
        }

        stage('Complete') {
            steps {
                echo '✅ Build completed successfully!'
            }
        }
    }
}

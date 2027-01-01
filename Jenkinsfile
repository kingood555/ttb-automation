// Before running: start the Android emulator and Appium on this machine
pipeline {
    agent any
    stages {
        stage('Checkout Code From Git') {
            steps {
                checkout scm
            }
        }
        stage('Run Test Automate') {
            steps {
                catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') {
                    bat 'python -m pip install -r requirements.txt'
                    bat 'curl -fsSL -o q4_mobile\\app-release.apk https://raw.githubusercontent.com/avjinder/Minimal-Todo/master/app/app-release.apk'
                    bat 'python -m robot --outputdir results q2_web q3_api q4_mobile'
                }
            }
        }
        stage('Send Result To Jenkins') {
            steps {
                robot outputPath: 'results'
                archiveArtifacts artifacts: 'results/**', allowEmptyArchive: true
            }
        }
    }
}
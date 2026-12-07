pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    environment {
        MWS_SERVICE_ACCOUNT_AUTHORIZED_KEY_PATH = credentials('mws-key')
        ANSIBLE_HOST_KEY_CHECKING = 'False'
    }

    stages {
        stage('Terraform') {
            steps {
                // создаю виртуалки в мтс
                sh 'terraform -chdir=terraform init'
                sh 'terraform -chdir=terraform apply -auto-approve'
            }
        }

        stage('Inventory') {
            steps {
                // записываю ip виртуалок в hosts
                sh '''
                    echo "[build]" > ansible/hosts
                    terraform -chdir=terraform output -raw build_ip >> ansible/hosts
                    echo "" >> ansible/hosts

                    echo "[stage]" >> ansible/hosts
                    terraform -chdir=terraform output -raw stage_ip >> ansible/hosts
                    echo "" >> ansible/hosts

                    cat ansible/hosts
                '''
            }
        }

        stage('Wait') {
            steps {
                // жду когда мои виртуалочки загрузятся
                sh 'ansible all -i ansible/hosts -u ramires -m wait_for_connection -a "timeout=300"'
            }
        }

        stage('Build') {
            steps {
                // собираю само приложение
                sh 'ansible-playbook -i ansible/hosts ansible/build.yml -u ramires'
            }
        }

        stage('Deploy') {
            steps {
                // разворачиваю приложение на stage
                sh 'ansible-playbook -i ansible/hosts ansible/stage.yml -u ramires'
            }
        }

        stage('Check') {
            steps {
                // проверю что приложение работает
                sh '''
                    STAGE_IP=$(terraform -chdir=terraform output -raw stage_ip)
                    curl --fail http://$STAGE_IP:8080
                '''
            }
        }
    }
}

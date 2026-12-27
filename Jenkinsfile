pipeline {                        // start of the Jenkins pipeline
    agent any                     // run on any available Jenkins machine

    parameters {                  // options on the "Build with Parameters" form
        booleanParam(name: 'autoApprove', defaultValue: false, description: 'Automatically run apply after generating plan?')   // checkbox, unticked by default
        choice(name: 'action', choices: ['apply', 'destroy'], description: 'Select the action to perform')   // dropdown, apply by default
    }

    environment {                 // values available to all stages
        AWS_ACCESS_KEY_ID     = credentials('aws-access-key-id')       // AWS key ID from Jenkins' secret store
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')   // AWS secret key from the same store
        AWS_DEFAULT_REGION    = 'ap-south-1'                           // Mumbai region
    }

    stages {                      // the list of major steps, run in order
        stage('Checkout') {       // step 1: get the code
            steps {               // commands for this stage
                git branch: 'main', url: 'https://github.com/CodeSagarOfficial/jenkins-scripts.git'   // download the main branch
            }
        }
        stage('Terraform init') { // step 2: prepare Terraform
            steps {
                sh 'terraform init'   // download providers and modules, set up state storage
            }
        }
        stage('Plan') {           // step 3: preview the changes
            steps {
                sh 'terraform plan -out tfplan'                      // work out the changes and save them
                sh 'terraform show -no-color tfplan > tfplan.txt'    // make a readable copy
            }
        }
        stage('Apply / Destroy') {    // step 4: make or delete resources
            steps {
                script {              // allows if/else logic
                    if (params.action == 'apply') {      // chose apply?
                        if (!params.autoApprove) {       // box not ticked?
                            def plan = readFile 'tfplan.txt'     // load the readable plan
                            input message: "Do you want to apply the plan?",   // pause and ask
                            parameters: [text(name: 'Plan', description: 'Please review the plan', defaultValue: plan)]   // show the plan
                        }

                        sh 'terraform ${action} -input=false tfplan'     // apply the saved plan
                    } else if (params.action == 'destroy') {             // chose destroy?
                        sh 'terraform ${action} --auto-approve'          // delete without asking
                    } else {                                             // anything else
                        error "Invalid action selected. Please choose either 'apply' or 'destroy'."   // fail the build
                    }
                }
            }
        }

    }
}

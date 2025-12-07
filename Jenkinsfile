pipeline {
  agent {
    dockerfile {
      filename 'ci/Dockerfile'
      // билд агента из Dockerfile в репо (в нём установим qemu, python, node, playwright, locust)
    }
  }

  options {
    timestamps()
    ansiColor('xterm')
    buildDiscarder(logRotator(numToKeepStr: '20'))
    timeout(time: 60, unit: 'MINUTES')
  }

  environment {
    OOBMC_HTTPS = 'https://127.0.0.1:2443'
    OOBMC_SSH   = '127.0.0.1'
    OOBMC_SSH_PORT = '2222'
    OOBMC_USER  = 'root'
    OOBMC_PASS  = '0penBmc'  // при необходимости замени на свои
    REPORTS_DIR = 'reports'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
        sh 'mkdir -p reports'
        sh 'python3 --version && node --version && npm --version && qemu-system-arm --version'
      }
    }

    stage('Prepare Playwright') {
      steps {
        sh '''
          npx playwright install --with-deps
        '''
      }
    }

    stage('Launch QEMU with OpenBMC') {
      steps {
        sh '''
          bash scripts/run_qemu.sh > reports/qemu.log 2>&1 &
          echo $! > reports/qemu.pid
        '''
        sh 'bash scripts/wait_for_bmc.sh "$OOBMC_HTTPS" 420'
      }
      post {
        always {
          archiveArtifacts artifacts: 'reports/qemu.log', allowEmptyArchive: true
        }
      }
    }

    stage('API Smoke Tests') {
      steps {
        sh '''
          python3 -m pip install --break-system-packages --upgrade pip pytest requests junit-xml
          pytest -q tests/api_smoke_test.py --junitxml=reports/junit_api.xml
        '''
      }
      post {
        always {
          junit 'reports/junit_api.xml'
          archiveArtifacts artifacts: 'reports/junit_api.xml', allowEmptyArchive: true
        }
      }
    }

    stage('WebUI Tests (Playwright)') {
      steps {
        sh '''
          npm init -y >/dev/null 2>&1 || true
          npm i --no-audit --no-fund @playwright/test
          npx playwright test tests/webui.spec.ts --reporter=line
        '''
      }
      post {
        always {
          archiveArtifacts artifacts: 'reports/webui-*.png', allowEmptyArchive: true
        }
      }
    }

    stage('Load Testing (Locust)') {
      steps {
        sh '''
          python3 -m pip install --break-system-packages locust
          locust -f load/locustfile.py \
            --headless -u 50 -r 10 -t 30s \
            --host "$OOBMC_HTTPS" \
            --csv=reports/locust --only-summary || true
        '''
      }
      post {
        always {
          archiveArtifacts artifacts: 'reports/locust*', allowEmptyArchive: true
        }
      }
    }
  }

  post {
    always {
      sh 'bash scripts/stop_qemu.sh || true'
      archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
    }
  }
}

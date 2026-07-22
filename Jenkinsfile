// IMPORTANT:
// The CI script expects:
//  - `WORKSPACE` to be set to the directory that contains both repositories.
//    Fortunately, this is already set by Jenkins.

def get_ci_path = { target ->
 // Build unique destination path
    def branch = "${env.BRANCH_NAME}"
    // GIT_COMMIT is set in env when checkout is done in declaritive pipelines
    def git_short_hash = "${env.GIT_COMMIT.substring(0,8)}"
    if (env.CHANGE_ID) {
        // Pull request build
        branch = "PR-${env.CHANGE_ID}"
    }

    def ci_path = "${env.ARTIFACT_DEST}/${env.GH_HOST}/${env.GH_REPO}/${branch}/${git_short_hash}/${target}"

    return ci_path
}

def check_artifacts_exist = { target ->
    // Check if artifacts already exist in NFS for the given target
    // Returns 0 if artifacts exist, non-zero otherwise
    def images = get_ci_path(target)
    def result = sh(
        label: "Check for previous CI images",
        returnStatus: true,
        script: "find ${images} -name *.ext4.mmc.tar -type f"
    )
    return result
}

pipeline
{
    agent none
    environment
    {
        // build in /tmp to reduce build path sizes
        build_dir = '/tmp/openbmc'

        // permission issues with files in 24.04
        img_tag = '22.04'

        // CI images path
        ARTIFACT_DEST = '/esw/rch/san5/fspcibld'

        // Utilize a https mirror to support microzone (http blocked)
        // Default value, will be overridden based on architecture in build stage
        UBUNTU_MIRROR = ''

        // gh configuration
        // all gh calls will use this repo
        GH_HOST = 'github.ibm.com'
        GH_REPO = 'openbmc/openbmc'
    }
    options
    {
        timeout(time: 4, unit: 'HOURS')
        timestamps()
        ansiColor('xterm')

        checkoutToSubdirectory("openbmc")

        buildDiscarder(
            logRotator(
                daysToKeepStr: '5', numToKeepStr: '10', // console
                artifactDaysToKeepStr: '5', artifactNumToKeepStr: '10' // archive
        ))

        // Aborts previous running builds of this job when a new one is triggered
        disableConcurrentBuilds(abortPrevious: true)
    }
    stages
    {
        stage('openbmc-ci')
        {
            matrix
            {
                agent
                {
                    // Allow each axis job to grab an executor
                    node { label 'general-docker-builder' }
                }
                when
                {
                    changeRequest() // only on pull requests
                }
                axes
                {
                    axis
                    {
                        name 'target'
                        values 'huygens', 'skiboards', 'rbmc-prototype'
                    }
                }
                stages
                {
                    stage('Build OpenBMC Flash Image')
                    {
                        steps
                        {
                            script
                            {
                                // show available env
                                //echo sh(script: 'env|sort', returnStdout: true)

                                currentBuild.displayName = "#${env.BUILD_NUMBER} ${env.BRANCH_NAME}"

                                // Check if artifacts already exist in NFS before doing any work
                                def do_build = check_artifacts_exist(target)

                                // do work in a axis subdir
                                dir("${target}")
                                {
                                    dir('openbmc-build-scripts')
                                    {
                                        checkout scmGit(
                                            extensions: [ cloneOption(shallow: true, depth: 1, noTags: true) ],
                                            userRemoteConfigs: [[
                                                url: 'https://github.com/openbmc/openbmc-build-scripts.git',
                                            ]]
                                        )
                                    }
                                    script
                                    {
                                        if (do_build != 0) {
                                            sh  label: "build",
                                                script: '''
                                                set -e  # Exit on error
                                                set -x  # Print commands

                                                # Set UBUNTU_MIRROR based on architecture
                                                if [ "$(uname -m)" = "ppc64le" ]; then
                                                    export UBUNTU_MIRROR="https://ports.ubuntu.com/ubuntu-ports/"
                                                else
                                                    export UBUNTU_MIRROR="https://mirrors.edge.kernel.org/ubuntu/"
                                                fi
                                                echo "Architecture: $(uname -m), Using mirror: ${UBUNTU_MIRROR}"

                                                echo "Starting build with $((`nproc` / 4)) CPUs..."
                                                num_cpu=$((`nproc` / 4)) openbmc-build-scripts/build-setup.sh
                                            '''
                                        } else {
                                            def images = get_ci_path(target)
                                            echo "=== Artifacts already exist in NFS at ${images} ==="
                                            echo "Skipping build stage"
                                        }
                                    }
                                }
                            }
                        }
                    }
                    stage('Copy Artifacts to Network Share')
                    {
                        steps
                        {
                            script
                            {
                                dir("${target}")
                                {
                                    def do_copy = check_artifacts_exist(target)
                                    def destPath = get_ci_path(target)

                                    if (do_copy == 0) {
                                        echo "=== Artifacts already exist in NFS at ${destPath} ==="
                                        echo "Skipping artifact copy stage"
                                    } else {
                                        sh """
                                            set -e
                                            set -x

                                            # Define build output directory
                                            BUILD_OUTPUT_DIR="${WORKSPACE}/deploy/images/${target}"

                                            echo "=== Searching for artifacts in \${BUILD_OUTPUT_DIR} ==="

                                            if [ ! -d "\${BUILD_OUTPUT_DIR}" ]; then
                                                echo "ERROR: Build output directory not found: \${BUILD_OUTPUT_DIR}"
                                                exit 1
                                            fi

                                        # List all files for debugging
                                        echo "All files in build output:"
                                        ls -lah "\${BUILD_OUTPUT_DIR}"

                                        # Find required artifacts
                                        echo "=== Finding *.ext4.mmc.tar files ==="
                                        EXT4_FILES=\$(find "\${BUILD_OUTPUT_DIR}" -name "*.ext4.mmc.tar" -type f)

                                        echo "=== Finding *.wic.xz files ==="
                                        WIC_FILES=\$(find "\${BUILD_OUTPUT_DIR}" -name "*.wic.xz" -type f)

                                        # Check if we found the required files
                                        if [ -z "\${EXT4_FILES}" ] && [ -z "\${WIC_FILES}" ]; then
                                            echo "ERROR: No *.ext4.mmc.tar or *.wic.xz files found!"
                                            echo "Available files:"
                                            find "\${BUILD_OUTPUT_DIR}" -type f -name "*.tar" -o -name "*.xz" -o -name "*.gz"
                                            exit 1
                                        fi

                                        # Create unique destination directory structure
                                        DEST_DIR="${destPath}"
                                        echo "=== Creating destination directory: \${DEST_DIR} ==="
                                        mkdir -p "\${DEST_DIR}"

                                        # Copy ext4.mmc.tar files with standardized naming
                                        if [ -n "\${EXT4_FILES}" ]; then
                                            echo "=== Copying *.ext4.mmc.tar files ==="
                                            for file in \${EXT4_FILES}; do
                                                # Use standardized filename
                                                new_filename="obmc-phosphor-image-${target}.ext4.mmc.tar"
                                                echo "Copying: \${file} -> \${DEST_DIR}/\${new_filename}"
                                                cp -v "\${file}" "\${DEST_DIR}/\${new_filename}"
                                            done
                                        else
                                            echo "WARNING: No *.ext4.mmc.tar files found"
                                        fi

                                        # Copy wic.xz files with standardized naming
                                        if [ -n "\${WIC_FILES}" ]; then
                                            echo "=== Copying *.wic.xz files ==="
                                            for file in \${WIC_FILES}; do
                                                # Use standardized filename
                                                new_filename="obmc-phosphor-image-${target}.wic.xz"
                                                echo "Copying: \${file} -> \${DEST_DIR}/\${new_filename}"
                                                cp -v "\${file}" "\${DEST_DIR}/\${new_filename}"
                                            done
                                        else
                                            echo "WARNING: No *.wic.xz files found"
                                        fi

                                        # Create a manifest file with build information
                                        cat > "\${DEST_DIR}/build-info-${BUILD_NUMBER}.txt" <<EOF
Build Information
=================
Target: ${target}
Build Number: ${BUILD_NUMBER}
Git Commit: ${env.GIT_COMMIT}
Branch: ${env.BRANCH_NAME}
PR Number: ${env.CHANGE_ID ?: 'N/A'}
Build Time: \$(date -u +%Y-%m-%dT%H:%M:%SZ)
Jenkins URL: ${BUILD_URL}

Artifacts:
EOF

                                        # List copied files in manifest
                                        ls -lh "\${DEST_DIR}" >> "\${DEST_DIR}/build-info-${BUILD_NUMBER}.txt"

                                        echo "=== Artifacts copied successfully ==="
                                        echo "Destination: \${DEST_DIR}"
                                        echo "Contents:"
                                        ls -lh "\${DEST_DIR}"

                                        # Fix permissions to prevent LDAP issues - apply to PR directory and all subdirectories
                                        echo "=== Setting permissions for LDAP compatibility ==="
                                        if [ -n "${env.CHANGE_ID}" ]; then
                                            # For PR builds, chmod the entire PR directory tree
                                            PR_DIR="${ARTIFACT_DEST}/${GH_HOST}/${GH_REPO}/PR-${env.CHANGE_ID}"
                                            echo "Setting chmod 777 on PR directory: \${PR_DIR}"
                                            chmod -R 777 "\${PR_DIR}" || true
                                        else
                                            # For branch builds, chmod the entire branch directory tree
                                            BRANCH_DIR="${ARTIFACT_DEST}/${GH_HOST}/${GH_REPO}/${env.BRANCH_NAME}"
                                            echo "Setting chmod 777 on branch directory: \${BRANCH_DIR}"
                                            chmod -R 777 "\${BRANCH_DIR}" || true
                                        fi
                                        echo "Permissions updated successfully (chmod 777 recursive)"

                                            # Save artifact path for downstream stages
                                            echo "\${DEST_DIR}" > artifact_path.txt
                                        """
                                    }
                                }
                            }
                        }
                        post
                        {
                            always
                            {
                                cleanWs()
                            }
                        }
                    }
                }
            }
        }
        stage('Simics CI') {
            when
            {
                changeRequest() // only on pull requests
            }
            steps {
                script {
                    // for restart at stage, reset GIT_COMMIT
                    if (! env?.GIT_COMMIT) {
                        node('general-docker-builder') {
                            cleanWs()
                            def scm_info = checkout scm
                            env.GIT_COMMIT = scm_info.GIT_COMMIT
                            cleanWs()
                        }
                    }

                    def targetModelMap = [
                        'huygens': [    model: 'huygens',
                                        release: ['fw1210']]
                    ]

                    // build a map of closures
                    // each runs a simics ci test
                    def jobs = [:]
                    targetModelMap.each { target, options ->
                        def model = options.model
                        def images = get_ci_path(target)
                        options.release.each { release ->
                            def jobName = "${release}-${target}"

                            jobs."${jobName}" = {
                                // ebmc_ci comes from the-groovy-scrolls, a jenkins library
                                // this library is currently provided automatically on this controller

                                // assigns its own agent if not on expected labels
                                // fw_build
                                ebmc_ci(
                                    //fw_build: <build name> ie: 1210.2621.20260513a # to override the default
                                    // sys-openbmc-dev-team-generic-local/github.ibm.com/openbmc/openbmc/PR-1234/12345678/
                                    artifactory_path: "sys-openbmc-dev-team-generic-local/${env.GH_HOST}/${env.GH_REPO}/${env.BRANCH_NAME}/${env.GIT_COMMIT.substring(0,8)}",
                                    release: release,
                                    ebmc_pkg: true,
                                    bmc_build: images,
                                    simics_machines: [target],
                                    sim_args: [simics_build: 'pse-jet-power-generic-local/PSE-JET/Simics/simics_published_builds/pst/d4de10b2f734375454e29bd3cda94b8b34b540bf']
                                )
                            }
                        }
                    }
                    parallel jobs
                }
            }
        }
        stage('Build sstate Containers')
        {
            when
            {
                not { changeRequest() }
                branch '1210-ghe'
            }
            agent
            {
                node { label 'general-docker-builder-x86' }
            }
            steps
            {
                script
                {
                    def BRANCH            = '1210-ghe'
                    def MACHINES          = ['huygens', 'rbmc-prototype']
                    def COOLDOWN_SECONDS  = 3600

                    // Pin the cooldown check to the built-in control node so the
                    // time-tracking file has a single, reliable source of truth
                    // regardless of which transient worker nodes are online.
                    def skipBuild = false
                    node('built-in') {
                        lastBuildFile = "${env.HOME}/sstate-last-build-${BRANCH}"
                        def now  = currentBuild.startTimeInMillis.intdiv(1000)
                        def lastBuild = 0
                        if (fileExists(lastBuildFile)) {
                            lastBuild = readFile(lastBuildFile).trim().toLong()
                        }
                        if ((now - lastBuild) < COOLDOWN_SECONDS) {
                            skipBuild = true
                        }
                    }
                    if (skipBuild) {
                        echo "Skipping — last sstate build was less than 1 hour ago"
                        return
                    }

                    def cells   = [:]
                    def results = [:]

                    MACHINES.each { target ->
                        cells[target] = {
                            try {
                                def run = build job: '../../openbmc-build-sstate-container-ibm',
                                    parameters: [
                                        string(name: 'target', value: target),
                                        string(name: 'branch', value: BRANCH)
                                    ],
                                    wait: true,
                                    propagate: false
                                results[target] = run.result
                            } catch (Exception e) {
                                results[target] = 'NOT_LAUNCHED'
                            }
                        }
                    }

                    parallel cells

                    echo '=== Container Build Results ==='
                    results.each { target, result -> echo "  ${target}: ${result}" }

                    def failures = results.findAll { t, r -> r != 'SUCCESS' }.collect { it.key }
                    if (failures) {
                        error "Failed targets: ${failures.join(', ')}"
                    }

                    // Write the cooldown timestamp back to the control node after
                    // all cells complete so the next triggered build can check it.
                    node('built-in') {
                        writeFile file: lastBuildFile,
                                  text: "${currentBuild.startTimeInMillis.intdiv(1000)}"
                    }
                }
            }
        }
    }
    post {
        always {
            script {
                def thisJob = "<${env.BUILD_URL}|#${env.BUILD_NUMBER}>"
                def console = "<${env.BUILD_URL}console|Job Console>"
                def pipeline = "<${env.BUILD_URL}stages|CI Pipeline>"
                def artifact = "<${env.BUILD_URL}artifact|Jenkins Archive>"
                def rebuild = "<${env.BUILD_URL}rebuild/parameterized|Start rebuild>"

                if (env?.CHANGE_ID) {
                    def thisPr = "<${env.CHANGE_URL}|${env.BRANCH_NAME}>"
                    def checks = "<${env.CHANGE_URL}/checks|Github checks>"

                    def message = []
                    message.add("${thisPr} ${env.CHANGE_TITLE}")
                    message.add("${thisJob} `${currentBuild.currentResult}`")
                    message.add("${checks} | ${pipeline} | ${console}")
                    message.add("${artifact} | ${rebuild}")

                    // will message PR author directly with result
                    // uses eBMC CI bot
                    slack(
                        message:    message.join('\n'),
                        email:      env.CHANGE_AUTHOR_EMAIL
                    )
                }
            }
        }
    }
}

// IMPORTANT:
// The CI script expects:
//  - `WORKSPACE` to be set to the directory that contains both repositories.
//    Fortunately, this is already set by Jenkins.

pipeline
{
    agent none
    environment
    {
        // build in /tmp to reduce build path sizes
        build_dir = '/tmp/openbmc'

        // permission issues with files in 24.04
        img_tag = '22.04'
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
                        values 'huygens', 'skiboards', 'rainiest', 'rbmc-prototype'
                    }
                }
                stages
                {
                    stage('Set Display Name')
                    {
                        steps
                        {
                            script
                            {
                                currentBuild.displayName = "#${BUILD_NUMBER}-${BRANCH_NAME}"
                            }
                        }
                    }
                    stage('Build OpenBMC Flash Image')
                    {
                        steps
                        {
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
                                    // Only run 1 build per available node
                                    lock(resource: "node-lock-${env.NODE_NAME}")
                                    {
                                        sh '''
                                            set -e  # Exit on error
                                            set -x  # Print commands

                                            # The phal team is looking into intemittent issues with
                                            # the ecmd-pdbg recipe and its sstate data. For now, clear
                                            # it out on all builds
                                            echo "Cleaning ecmd-pdbg sstate data..."
                                            find ~/bitbake* -name "*ecmd-pdbg*" -type f -delete 2>/dev/null || true

                                            # The phal team did a major refactor and there are conflicts
                                            # with the sstate between 1120 and 1210, for now just need
                                            # to clear out all hostfw related sstate
                                            echo "Cleaning hostfw sstate data..."
                                            find ~/bitbake* -name "*hostfw*" -type f -delete 2>/dev/null || true

                                            echo "Starting build with $((`nproc` / 4)) CPUs..."
                                            num_cpu=$((`nproc` / 4)) openbmc-build-scripts/build-setup.sh
                                        '''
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
    }
}

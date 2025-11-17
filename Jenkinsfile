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
                        // TODO - add rbmc-prototype once it is compiling
                        values 'huygens', 'skiboards', 'rainiest'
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
                                        extensions: [ cloneOption(shallow: true) ],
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
                                            # The phal team is looking into intemittent issues with
                                            # the ecmd-pdbg recipe and its sstate data. For now, clear
                                            # it out on all builds
                                            rm -rf `find ~/bitbake* -name "*ecmd-pdbg*" -print`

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

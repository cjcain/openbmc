// IMPORTANT:
// The CI script expects:
//  - `WORKSPACE` to be set to the directory that contains both repositories.
//    Fortunately, this is already set by Jenkins.

pipeline
{
    agent
    {
        node { label 'general-docker-builder' }
    }
    environment
    {
        // code will be in openbmc subdir
        obmc_dir = "${env.WORKSPACE}/openbmc"

        // build in /tmp to reduce build path sizes
        build_dir = '/tmp/openbmc'

        // permission issues with files in 24.04
        img_tag = '22.04'

        // just build huygens for now
        target = 'huygens'
    }
    options
    {
        timeout(time: 4, unit: 'HOURS')
        ansiColor('xterm')

        checkoutToSubdirectory("openbmc")
    }
    stages
    {
        stage('openbmc-ci')
        {
            when
            {
                changeRequest() // only on pull requests
            }
            steps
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
                // workaround for pdbg recipe issue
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
    post
    {
        always { cleanWs() }
    }
}

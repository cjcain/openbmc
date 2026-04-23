DESCRIPTION = "Debug tools tarball for use with OpenBMC Phosphor"

inherit obmc-phosphor-debug-tarball

# The secure signing process requires network access during the
# image assembly in order to properly sign the image
do_image[network] = "1"
do_image_complete[network] = "1"

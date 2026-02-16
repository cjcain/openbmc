inherit ima-evm-rootfs

DEPENDS:append = " sfclient-native"

IMA_EVM_HASH_JSON = "ima-evm-hash.json"
IMA_EVM_HASH_SIGNED_JSON = "ima-evm-hash-signed.json"

# Keep the same logic as the origina function in
# meta-security/meta-integrity/classes/ima-evm-rootfs.bbclass
# Just modify the evmctl commands and use sfclient for the signing.
ima_evm_sign_rootfs () {
    cd ${IMAGE_ROOTFS}

    # Beware that all operations below must also work when
    # ima_evm_sign_rootfs was already called earlier for the same
    # rootfs. That's because do_image might again run for various
    # reasons (including a change of the signing keys) without also
    # re-running do_rootfs.

    # Fix /etc/fstab: it must include the "i_version" mount option for
    # those file systems where writing files is allowed, otherwise
    # these changes will not get detected at runtime.
    #
    # Note that "i_version" is documented in "man mount" only for ext4,
    # whereas "iversion" is said to be filesystem-independent. In practice,
    # there is only one MS_I_VERSION flag in the syscall and ext2/ext3/ext4
    # all support it.
    #
    # coreutils translates "iversion" into MS_I_VERSION. busybox rejects
    # "iversion" and only understands "i_version". systemd only understands
    # "iversion". We pick "iversion" here for systemd, whereas rootflags
    # for initramfs must use "i_version" for busybox.
    #
    # Deduplicates iversion in case that this gets called more than once.
    if [ -f etc/fstab ]; then
       perl -pi -e 's;(\S+)(\s+)(${@"|".join((d.getVar("IMA_EVM_ROOTFS_IVERSION", True) or "no-such-mount-point").split())})(\s+)(\S+)(\s+)(\S+);\1\2\3\4\5\6\7,iversion;; s/(,iversion)+/,iversion/;' etc/fstab
    fi

    # Optionally install custom policy for loading by systemd.
    # Install the policy before signing the rootfs to avoid having the re-sign.
    if [ "${IMA_EVM_POLICY}" ]; then
        install -d ./${sysconfdir}/ima
        rm -f ./${sysconfdir}/ima/ima-policy
        install "${IMA_EVM_POLICY}" ./${sysconfdir}/ima/ima-policy
    fi

    # The evmhash option of the evmctl command is very verbose. Redirect the output to make the build log cleaner.
    evmctl export_evmhash --evmfile "${WORKDIR}/${IMA_EVM_HASH_JSON}" --portable -a sha512 -r "${IMAGE_ROOTFS}" >/dev/null 2>&1

    # Remove entry 'NetLock_Arany_=Class_Gold=_Főtanúsítvány.crt' since it
    # contains non-ascii characters that are not supported by the signing server
    sed -i "/NetLock_Arany/d" ${WORKDIR}/${IMA_EVM_HASH_JSON}

    # When secureboot signing with a signing server, IMA_EVM_PRIVKEY is the name of the
    # signing server project and not a local private key.
    url=`jq -r '.url' "${SF_PKCS11_CONFIG}"`
    epwd=`jq -r '.epwd' "${SF_PKCS11_CONFIG}"`
    pkey=`jq -r '."private-key"' "${SF_PKCS11_CONFIG}"`
    SSH_AGENT_PID=${SSH_AGENT_PID} SSH_AUTH_SOCK=${SSH_AUTH_SOCK} sf_client \
            -m "sign" \
            -p "${IMA_EVM_PRIVKEY}" \
            -c "RequestToSignBatch" \
            -e "${epwd}" \
            -u "${url}" \
            -k "${pkey}" \
            -i "${WORKDIR}/${IMA_EVM_HASH_JSON}" \
            -o "${WORKDIR}/${IMA_EVM_HASH_SIGNED_JSON}" \
            -b

    evmctl import_evmsig --evmfile "${WORKDIR}/${IMA_EVM_HASH_SIGNED_JSON}" -a sha512 --keyid-from-cert "${IMA_EVM_X509}" >/dev/null 2>&1

    # Clear the signature from the nslcd.conf file. Enabling LDAP requires the
    # ability to change the permissions on this file, which IMA prevents.
    evmctl ima_clear "${IMAGE_ROOTFS}/etc/nslcd.conf"

    # check signature verification key
    evmctl verify     ${evmctl_param} --key "${IMA_EVM_X509}" "${IMAGE_ROOTFS}/lib/libc.so.6" || exit 1

    # Optionally write the file names and ima and evm signatures into files
    if [ "${IMA_FILE_SIGNATURES_FILE}" ]; then
        getfattr -R -m security.ima --e hex --dump ./ 2>/dev/null | \
          sed -n -e 's|# file: |/|p' -e 's|security.ima=|ima:|p' | \
          sed '$!N;s/\n/ /' > ./${IMA_FILE_SIGNATURES_FILE}
    fi
    if [ "${EVM_FILE_SIGNATURES_FILE}" ]; then
        getfattr -R -m security.evm --e hex --dump ./ 2>/dev/null | \
          sed -n -e 's|# file: |/|p' -e 's|security.evm=|evm:|p' | \
          sed '$!N;s/\n/ /' > ./${EVM_FILE_SIGNATURES_FILE}
    fi
}
